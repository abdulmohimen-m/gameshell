extends CanvasLayer
## High-priority overlay driving genre transition shaders or chroma-keyed Flow video stingers across scene changes.

const TRANSITION_SHADERS := {
	&"fade": "res://addons/game_shell/shaders/transitions/transition_fade.gdshader",
	&"page_curl": "res://addons/game_shell/shaders/transitions/transition_page_curl.gdshader",
	&"horror_static": "res://addons/game_shell/shaders/transitions/transition_horror_static.gdshader",
	&"arcane_wipe": "res://addons/game_shell/shaders/transitions/transition_arcane_wipe.gdshader",
	&"diagonal_slash": "res://addons/game_shell/shaders/transitions/transition_diagonal_slash.gdshader",
	&"bubble_iris": "res://addons/game_shell/shaders/transitions/transition_bubble_iris.gdshader",
}
const VIDEO_CHROMA_SHADER_PATH := "res://addons/game_shell/shaders/transitions/transition_video_chroma.gdshader"

var _rect: ColorRect
var _mat: ShaderMaterial
var _video_clip: Control
var _hold_rect: TextureRect
var _video_player: VideoStreamPlayer
var _video_chroma_mat: ShaderMaterial
var _current_id: StringName = &""


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.name = "TransitionRect"
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	add_child(_rect)

	_video_clip = Control.new()
	_video_clip.name = "TransitionVideoClip"
	_video_clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_video_clip.clip_contents = true
	_video_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video_clip.visible = false
	_video_clip.resized.connect(_layout_video_cover)
	add_child(_video_clip)

	_hold_rect = TextureRect.new()
	_hold_rect.name = "TransitionHoldRect"
	_hold_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hold_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hold_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_hold_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hold_rect.visible = false
	_video_clip.add_child(_hold_rect)

	_video_player = VideoStreamPlayer.new()
	_video_player.name = "TransitionVideoPlayer"
	_video_player.expand = true
	_video_player.loop = false
	_video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video_player.visible = false
	var chroma_sh := ResourceLoader.load(VIDEO_CHROMA_SHADER_PATH) as Shader
	if chroma_sh != null:
		_video_chroma_mat = ShaderMaterial.new()
		_video_chroma_mat.shader = chroma_sh
		_video_player.material = _video_chroma_mat
	_video_clip.add_child(_video_player)

	_set_shader(&"fade")
	visible = false


func _get_active_preset() -> MenuPreset:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.has_method("get_active_preset"):
		return mm.get_active_preset()
	return null


func _can_use_video_stinger(transition_id: StringName, preset: MenuPreset, is_out: bool) -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	if transition_id == &"fade" or preset == null:
		return false
	var stream := preset.transition_video_out if is_out else preset.transition_video_in
	return stream != null


func _layout_video_cover() -> void:
	if _video_player == null or _video_clip == null:
		return
	var eff_size := _video_clip.size
	if eff_size.x <= 0.0 or eff_size.y <= 0.0:
		var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(1920, 1080)
		eff_size = vp if (vp.x > 0.0 and vp.y > 0.0) else Vector2(1920, 1080)
	var vid_tex := _video_player.get_video_texture()
	var vsz := vid_tex.get_size() if vid_tex != null else Vector2(1280, 720)
	if vsz.x <= 0.0 or vsz.y <= 0.0:
		vsz = Vector2(1280, 720)
	var cover := maxf(eff_size.x / vsz.x, eff_size.y / vsz.y)
	var draw_sz := vsz * cover
	_video_player.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_video_player.size = draw_sz
	_video_player.position = (eff_size - draw_sz) * 0.5


func transition_in(transition_id: StringName = &"fade", duration: float = 0.4) -> void:
	var preset := _get_active_preset()
	if duration > 0.0 and _can_use_video_stinger(transition_id, preset, false):
		visible = true
		_rect.visible = false
		_video_clip.visible = true
		_video_clip.mouse_filter = Control.MOUSE_FILTER_STOP
		_hold_rect.texture = preset.transition_hold_texture
		_hold_rect.visible = false
		if _video_chroma_mat != null:
			_video_chroma_mat.set_shader_parameter("key_color", preset.transition_chroma_color)
		_video_player.stop()
		_video_player.stream = preset.transition_video_in
		_video_player.visible = true
		_video_player.play()
		_layout_video_cover()
		await _await_video_in(preset.transition_hold_texture)
		return

	_video_player.stop()
	_video_player.visible = false
	_hold_rect.visible = false
	_video_clip.visible = false
	_video_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.visible = true
	_set_shader(transition_id)
	visible = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	if DisplayServer.get_name() == "headless" or duration <= 0.0:
		_mat.set_shader_parameter("progress", 1.0)
		return
	_mat.set_shader_parameter("progress", 0.0)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(func(v: float) -> void: _mat.set_shader_parameter("progress", v), 0.0, 1.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


func transition_out(transition_id: StringName = &"fade", duration: float = 0.4) -> void:
	var preset := _get_active_preset()
	if duration > 0.0 and _can_use_video_stinger(transition_id, preset, true):
		visible = true
		_rect.visible = false
		_video_clip.visible = true
		if _video_chroma_mat != null:
			_video_chroma_mat.set_shader_parameter("key_color", preset.transition_chroma_color)
		_video_player.stop()
		_video_player.stream = preset.transition_video_out
		_video_player.visible = true
		_video_player.play()
		_layout_video_cover()
		# Wait 2 process frames so VideoStreamPlayer decodes frame 0 before hiding the closed hold texture
		await get_tree().process_frame
		await get_tree().process_frame
		_hold_rect.visible = false
		await _await_video_out()
		_video_player.stop()
		_video_player.stream = null
		_video_player.visible = false
		_hold_rect.texture = null
		_hold_rect.visible = false
		_video_clip.visible = false
		_video_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
		return

	_video_player.stop()
	_video_player.stream = null
	_video_player.visible = false
	_hold_rect.texture = null
	_hold_rect.visible = false
	_video_clip.visible = false
	_video_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.visible = true
	_set_shader(transition_id)
	if DisplayServer.get_name() == "headless" or duration <= 0.0:
		_mat.set_shader_parameter("progress", 0.0)
		_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
		return
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(func(v: float) -> void: _mat.set_shader_parameter("progress", v), 1.0, 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _await_video_in(hold_tex: Texture2D) -> void:
	var start_ms := Time.get_ticks_msec()
	var len_sec := _video_player.get_stream_length()
	var max_wait_ms := int(maxf(len_sec, 1.2) * 1000.0) + 400
	while _video_player.is_playing():
		_layout_video_cover()
		var pos := _video_player.stream_position
		if hold_tex != null and len_sec > 0.1 and pos >= len_sec - 0.05:
			_hold_rect.visible = true
		if Time.get_ticks_msec() - start_ms > max_wait_ms:
			break
		await get_tree().process_frame
	if hold_tex != null:
		_hold_rect.visible = true
		_video_player.visible = false


func _await_video_out() -> void:
	var start_ms := Time.get_ticks_msec()
	var len_sec := _video_player.get_stream_length()
	var max_wait_ms := int(maxf(len_sec, 1.2) * 1000.0) + 400
	while _video_player.is_playing():
		_layout_video_cover()
		if Time.get_ticks_msec() - start_ms > max_wait_ms:
			break
		await get_tree().process_frame


func _set_shader(transition_id: StringName) -> void:
	var tid := transition_id if (TRANSITION_SHADERS.has(transition_id) and ResourceLoader.exists(TRANSITION_SHADERS[transition_id])) else &"fade"
	if _mat == null or _current_id != tid:
		_current_id = tid
		var sh := ResourceLoader.load(TRANSITION_SHADERS[tid]) as Shader
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		_rect.material = _mat

	var preset := _get_active_preset()
	if preset != null:
		_mat.set_shader_parameter("fill_color", preset.transition_fill_color)
		_mat.set_shader_parameter("accent_color", preset.accent_color if tid == &"arcane_wipe" else preset.transition_accent_color)
		if tid == &"arcane_wipe":
			_mat.set_shader_parameter("arcane_color", preset.primary_color)
