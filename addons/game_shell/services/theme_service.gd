class_name ThemeService
extends Node
## Manages MenuPreset registration, theme application, and BGM crossfading.

signal preset_changed(preset: MenuPreset)

const BGM_FADE_DURATION := 0.5
const AMBIENCE_VOLUME_DB := -14.0
const MANAGED_GROUP := &"mm_managed_root"

var _presets: Dictionary = {}
var _preset_order: Array[StringName] = []
var _active_preset: MenuPreset
var _managed_roots: Array[Control] = []

var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _active_bgm_is_a: bool = true
var _bgm_tween: Tween

var _amb_a: AudioStreamPlayer
var _amb_b: AudioStreamPlayer
var _active_amb_is_a: bool = true
var _amb_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_a = AudioStreamPlayer.new()
	_bgm_a.name = "BGMPlayerA"
	_bgm_a.bus = &"Music"
	_bgm_a.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_bgm_a)

	_bgm_b = AudioStreamPlayer.new()
	_bgm_b.name = "BGMPlayerB"
	_bgm_b.bus = &"Music"
	_bgm_b.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_bgm_b)

	_amb_a = AudioStreamPlayer.new()
	_amb_a.name = "AmbiencePlayerA"
	_amb_a.bus = &"SFX"
	_amb_a.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_amb_a)

	_amb_b = AudioStreamPlayer.new()
	_amb_b.name = "AmbiencePlayerB"
	_amb_b.bus = &"SFX"
	_amb_b.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_amb_b)
	get_tree().node_added.connect(_on_node_added)


func register_presets(presets: Array[MenuPreset]) -> void:
	_presets.clear()
	_preset_order.clear()
	for p in presets:
		if p != null and not p.preset_id.is_empty():
			_presets[p.preset_id] = p
			if not _preset_order.has(p.preset_id):
				_preset_order.append(p.preset_id)


func register_preset(preset: MenuPreset) -> void:
	if preset == null or preset.preset_id.is_empty():
		return
	_presets[preset.preset_id] = preset
	if not _preset_order.has(preset.preset_id):
		_preset_order.append(preset.preset_id)


func get_available_presets() -> Array[MenuPreset]:
	var result: Array[MenuPreset] = []
	for pid in _preset_order:
		result.append(_presets[pid])
	return result


func get_preset(preset_id: StringName) -> MenuPreset:
	return _presets.get(preset_id, null)


func get_active_preset() -> MenuPreset:
	return _active_preset


func register_managed_root(root: Control) -> void:
	if root == null:
		return
	if not _managed_roots.has(root):
		_managed_roots.append(root)
	if _active_preset != null and _active_preset.ui_theme != null:
		root.theme = _active_preset.ui_theme
	_configure_option_popups_in_subtree(root)


func unregister_managed_root(root: Control) -> void:
	_managed_roots.erase(root)


func apply_preset(preset_id: StringName, play_bgm: bool = true) -> bool:
	var preset: MenuPreset = _presets.get(preset_id, null)
	if preset == null:
		return false
	_active_preset = preset
	_cleanup_invalid_roots()
	for root in _managed_roots:
		if preset.ui_theme != null:
			root.theme = preset.ui_theme
		_configure_option_popups_in_subtree(root)
	if play_bgm:
		_crossfade_bgm(preset.bgm_stream)
		_crossfade_ambience(preset.ambience_stream)
	preset_changed.emit(preset)
	return true


func stop_bgm(fade_sec: float = 0.35) -> void:
	stop_ambience(fade_sec)
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if DisplayServer.get_name() == "headless":
		_bgm_a.stop()
		_bgm_b.stop()
		return
	_bgm_tween = create_tween()
	_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if _bgm_a.playing:
		_bgm_tween.parallel().tween_property(_bgm_a, "volume_db", -60.0, fade_sec)
	if _bgm_b.playing:
		_bgm_tween.parallel().tween_property(_bgm_b, "volume_db", -60.0, fade_sec)
	_bgm_tween.tween_callback(func() -> void:
		_bgm_a.stop()
		_bgm_b.stop()
	)


func crossfade_bgm(stream: AudioStream, fade_sec: float = BGM_FADE_DURATION) -> void:
	_crossfade_bgm(stream, fade_sec)


func _crossfade_bgm(stream: AudioStream, fade_sec: float = BGM_FADE_DURATION) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var current := _bgm_a if _active_bgm_is_a else _bgm_b
	var incoming := _bgm_b if _active_bgm_is_a else _bgm_a
	if current.playing and current.stream == stream:
		return

	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		if wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_end = int(wav.get_length() * wav.mix_rate)

	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()

	_active_bgm_is_a = not _active_bgm_is_a
	if stream == null:
		stop_bgm(fade_sec)
		return

	incoming.stream = stream
	incoming.volume_db = -40.0
	incoming.play()

	_bgm_tween = create_tween()
	_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_bgm_tween.parallel().tween_property(incoming, "volume_db", -6.0, fade_sec)
	if current.playing:
		_bgm_tween.parallel().tween_property(current, "volume_db", -60.0, fade_sec)
		_bgm_tween.tween_callback(current.stop)


func stop_ambience(fade_sec: float = 0.35) -> void:
	if _amb_tween != null and _amb_tween.is_valid():
		_amb_tween.kill()
	if DisplayServer.get_name() == "headless":
		_amb_a.stop()
		_amb_b.stop()
		return
	_amb_tween = create_tween()
	_amb_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if _amb_a.playing:
		_amb_tween.parallel().tween_property(_amb_a, "volume_db", -60.0, fade_sec)
	if _amb_b.playing:
		_amb_tween.parallel().tween_property(_amb_b, "volume_db", -60.0, fade_sec)
	_amb_tween.tween_callback(func() -> void:
		_amb_a.stop()
		_amb_b.stop()
	)


func _crossfade_ambience(stream: AudioStream) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var current := _amb_a if _active_amb_is_a else _amb_b
	var incoming := _amb_b if _active_amb_is_a else _amb_a
	if current.playing and current.stream == stream:
		return

	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		if wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_end = int(wav.get_length() * wav.mix_rate)

	if _amb_tween != null and _amb_tween.is_valid():
		_amb_tween.kill()

	_active_amb_is_a = not _active_amb_is_a
	if stream == null:
		stop_ambience(BGM_FADE_DURATION)
		return

	incoming.stream = stream
	incoming.volume_db = -45.0
	incoming.play()

	_amb_tween = create_tween()
	_amb_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_amb_tween.parallel().tween_property(incoming, "volume_db", AMBIENCE_VOLUME_DB, BGM_FADE_DURATION)
	if current.playing:
		_amb_tween.parallel().tween_property(current, "volume_db", -60.0, BGM_FADE_DURATION)
		_amb_tween.tween_callback(current.stop)


func _cleanup_invalid_roots() -> void:
	var valid: Array[Control] = []
	for r in _managed_roots:
		if is_instance_valid(r):
			valid.append(r)
	_managed_roots = valid


func _on_node_added(node: Node) -> void:
	if node is OptionButton and _is_inside_managed_tree(node):
		_configure_option_popup(node as OptionButton)


func _is_inside_managed_tree(node: Node) -> bool:
	var curr: Node = node
	while curr != null:
		if curr.is_in_group(MANAGED_GROUP):
			return true
		curr = curr.get_parent()
	return false


func _configure_option_popups_in_subtree(node: Node) -> void:
	if node == null:
		return
	if node is OptionButton:
		_configure_option_popup(node as OptionButton)
	for child in node.get_children():
		_configure_option_popups_in_subtree(child)


func _configure_option_popup(opt: OptionButton) -> void:
	if opt == null:
		return
	var popup := opt.get_popup()
	if popup == null:
		return
	popup.transparent = true
	popup.transparent_bg = true
	if _active_preset != null and _active_preset.ui_theme != null:
		popup.theme = _active_preset.ui_theme
	popup.set_layout_direction(Window.LAYOUT_DIRECTION_RTL if opt.is_layout_rtl() else Window.LAYOUT_DIRECTION_LTR)
	if popup.has_meta(&"mm_popup_styled"):
		return
	popup.set_meta(&"mm_popup_styled", true)
	popup.about_to_popup.connect(func() -> void:
		if not is_instance_valid(opt) or not is_instance_valid(popup):
			return
		if _active_preset != null and _active_preset.ui_theme != null:
			popup.theme = _active_preset.ui_theme
		popup.transparent = true
		popup.transparent_bg = true
		popup.set_layout_direction(Window.LAYOUT_DIRECTION_RTL if opt.is_layout_rtl() else Window.LAYOUT_DIRECTION_LTR)
		if opt.selected >= 0 and opt.selected < popup.item_count:
			popup.set_focused_item(opt.selected)
			popup.call_deferred("set_focused_item", opt.selected)
	)
