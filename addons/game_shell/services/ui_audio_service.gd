class_name UIAudioService
extends Node
## Automatically wires UI interaction SFX to controls inside managed menu trees.

signal sfx_triggered(event_id: StringName)

const POOL_SIZE := 6
const MANAGED_GROUP := &"mm_managed_root"

var _players: Array[AudioStreamPlayer] = []
var _next_player_idx: int = 0
var _sfx_bank: MenuSfxBank
var _last_slider_tick_ms: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "UISfxPlayer_%d" % i
		p.bus = &"UI_SFX"
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_players.append(p)
	get_tree().node_added.connect(_on_node_added)


func set_sfx_bank(bank: MenuSfxBank) -> void:
	_sfx_bank = bank


func play_sfx(event_id: StringName) -> void:
	if _sfx_bank == null:
		return
	var stream := _sfx_bank.get_stream(event_id)
	if stream == null:
		return
	sfx_triggered.emit(event_id)
	if DisplayServer.get_name() == "headless":
		return
	var p := _players[_next_player_idx]
	_next_player_idx = (_next_player_idx + 1) % POOL_SIZE
	p.stream = stream
	p.pitch_scale = randf_range(_sfx_bank.pitch_min, _sfx_bank.pitch_max)
	p.volume_db = -3.0
	p.play()


func wire_subtree(root: Node) -> void:
	if root == null:
		return
	_try_wire_control(root)
	for child in root.get_children():
		wire_subtree(child)


func _on_node_added(node: Node) -> void:
	if not (node is Control):
		return
	if _is_inside_managed_tree(node):
		_try_wire_control(node)


func _is_inside_managed_tree(node: Node) -> bool:
	var curr: Node = node
	while curr != null:
		if curr.is_in_group(MANAGED_GROUP):
			return true
		curr = curr.get_parent()
	return false


func _is_silent_node(node: Node) -> bool:
	var curr: Node = node
	while curr != null:
		if curr.has_meta(&"mm_silent") and bool(curr.get_meta(&"mm_silent")):
			return true
		if curr.is_in_group(MANAGED_GROUP):
			break
		curr = curr.get_parent()
	return false


func _is_control_audible(ctrl: Control) -> bool:
	if ctrl == null or not is_instance_valid(ctrl) or not ctrl.is_inside_tree() or not ctrl.is_visible_in_tree():
		return false
	var tree_root := ctrl.get_tree().root
	var p: Node = ctrl.get_parent()
	while p != null:
		if p is CanvasLayer and not (p as CanvasLayer).visible:
			return false
		if p is Window and p != tree_root and not (p as Window).visible:
			return false
		p = p.get_parent()
	return true


func _try_wire_control(node: Node) -> void:
	if node.has_meta(&"mm_sfx_wired"):
		return
	if _is_silent_node(node):
		return

	if node is CheckButton or node is CheckBox:
		node.set_meta(&"mm_sfx_wired", true)
		var btn := node as BaseButton
		btn.mouse_entered.connect(func() -> void: play_sfx(&"hover"))
		btn.focus_entered.connect(func() -> void: play_sfx(&"hover"))
		btn.toggled.connect(func(on: bool) -> void: play_sfx(&"toggle_on" if on else &"toggle_off"))
	elif node is OptionButton:
		node.set_meta(&"mm_sfx_wired", true)
		var opt := node as OptionButton
		opt.mouse_entered.connect(func() -> void: play_sfx(&"hover"))
		opt.focus_entered.connect(func() -> void: play_sfx(&"hover"))
		opt.pressed.connect(func() -> void: play_sfx(&"click"))
		opt.item_selected.connect(func(_idx: int) -> void: play_sfx(&"click"))
	elif node is BaseButton:
		node.set_meta(&"mm_sfx_wired", true)
		var btn := node as BaseButton
		btn.mouse_entered.connect(func() -> void: play_sfx(&"hover"))
		btn.focus_entered.connect(func() -> void: play_sfx(&"hover"))
		btn.pressed.connect(func() -> void:
			var default_role := "tab_switch" if btn.theme_type_variation == &"TabPillButton" else "click"
			var role := str(btn.get_meta(&"mm_sfx_role", default_role))
			play_sfx(StringName(role))
		)
	elif node is Slider:
		node.set_meta(&"mm_sfx_wired", true)
		var sl := node as Slider
		sl.value_changed.connect(_on_slider_value_changed)
	elif node is TabContainer:
		node.set_meta(&"mm_sfx_wired", true)
		var tc := node as TabContainer
		var tb := tc.get_tab_bar()
		if tb != null:
			_try_wire_control(tb)
		else:
			tc.tab_changed.connect(func(_idx: int) -> void:
				if _is_control_audible(tc) and tc.get_tab_count() > 1:
					play_sfx(&"tab_switch")
			)
	elif node is TabBar:
		node.set_meta(&"mm_sfx_wired", true)
		var tb := node as TabBar
		tb.tab_hovered.connect(func(idx: int) -> void:
			if _is_control_audible(tb) and idx >= 0 and idx != tb.current_tab and not tb.is_tab_disabled(idx):
				play_sfx(&"hover")
		)
		tb.tab_changed.connect(func(_idx: int) -> void:
			if _is_control_audible(tb) and tb.tab_count > 1:
				play_sfx(&"tab_switch")
		)


func _on_slider_value_changed(_val: float) -> void:
	var now := Time.get_ticks_msec()
	var cooldown := _sfx_bank.slider_cooldown_ms if _sfx_bank != null else 45
	if now - _last_slider_tick_ms >= cooldown:
		_last_slider_tick_ms = now
		play_sfx(&"slider_tick")
