class_name TouchControlsHUD
extends CanvasLayer
## Responsive mobile overlay with left movement joystick, right aim joystick, action button, and pause trigger.

signal move_vector_changed(vec: Vector2)
signal aim_vector_changed(vec: Vector2)
signal primary_action_pressed
signal primary_action_released

@export var auto_manage_visibility: bool = true
@export var inject_movement_actions: bool = true
@export var show_pause_button: bool = true

var left_joystick: MenuVirtualJoystick
var right_joystick: MenuVirtualJoystick
var action_button: Button
var pause_button: Button
var _safe_area: SafeAreaContainer


func _ready() -> void:
	layer = 50
	_build_hud()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(_safe_area)
		mm.orientation_changed.connect(_apply_orientation_layout)
		if mm.responsive_input_service != null:
			mm.responsive_input_service.mobile_hud_visibility_changed.connect(_on_mobile_hud_changed)
		if mm.settings_service != null:
			mm.settings_service.settings_changed.connect(_on_settings_changed)
			mm.settings_service.settings_reloaded.connect(_apply_touch_settings)
		_apply_touch_settings()
		_apply_orientation_layout(mm.is_portrait())
		if auto_manage_visibility and mm.responsive_input_service != null:
			visible = mm.responsive_input_service.should_show_mobile_hud()


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and is_instance_valid(_safe_area):
		mm.unregister_managed_root(_safe_area)


func _build_hud() -> void:
	if _safe_area != null:
		return
	_safe_area = SafeAreaContainer.new()
	_safe_area.name = "SafeArea"
	_safe_area.set_anchors_preset(Control.PRESET_FULL_RECT)
	_safe_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_area.base_margin_horizontal = 36
	_safe_area.base_margin_vertical = 28
	add_child(_safe_area)

	var root_box := Control.new()
	root_box.name = "HudRoot"
	root_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_area.add_child(root_box)

	left_joystick = MenuVirtualJoystick.new()
	left_joystick.name = "LeftMoveJoystick"
	left_joystick.custom_minimum_size = Vector2(276, 276)
	left_joystick.anchor_left = 0.0
	left_joystick.anchor_top = 1.0
	left_joystick.anchor_right = 0.0
	left_joystick.anchor_bottom = 1.0
	left_joystick.offset_left = 14
	left_joystick.offset_top = -284
	left_joystick.offset_right = 290
	left_joystick.offset_bottom = -8
	left_joystick.inject_input_actions = inject_movement_actions
	left_joystick.joystick_updated.connect(func(v: Vector2) -> void: move_vector_changed.emit(v))
	left_joystick.resized.connect(_sync_stick_pivots)
	root_box.add_child(left_joystick)

	right_joystick = MenuVirtualJoystick.new()
	right_joystick.name = "RightAimJoystick"
	right_joystick.custom_minimum_size = Vector2(244, 244)
	right_joystick.anchor_left = 1.0
	right_joystick.anchor_top = 1.0
	right_joystick.anchor_right = 1.0
	right_joystick.anchor_bottom = 1.0
	right_joystick.offset_left = -268
	right_joystick.offset_top = -252
	right_joystick.offset_right = -24
	right_joystick.offset_bottom = -8
	right_joystick.inject_input_actions = false
	right_joystick.joystick_updated.connect(func(v: Vector2) -> void: aim_vector_changed.emit(v))
	right_joystick.resized.connect(_sync_stick_pivots)
	root_box.add_child(right_joystick)

	action_button = Button.new()
	action_button.name = "MobileActionButton"
	action_button.theme_type_variation = &"PrimaryButton"
	action_button.text = "TOUCH_ACTION"
	action_button.custom_minimum_size = Vector2(220, 58)
	action_button.anchor_left = 1.0
	action_button.anchor_top = 1.0
	action_button.anchor_right = 1.0
	action_button.anchor_bottom = 1.0
	action_button.offset_left = -508
	action_button.offset_top = -84
	action_button.offset_right = -288
	action_button.offset_bottom = -26
	action_button.button_down.connect(_on_action_down)
	action_button.button_up.connect(_on_action_up)
	root_box.add_child(action_button)

	pause_button = Button.new()
	pause_button.name = "MobilePauseButton"
	pause_button.visible = show_pause_button
	pause_button.theme_type_variation = &"SecondaryButton"
	pause_button.text = "MENU_PAUSE"
	pause_button.custom_minimum_size = Vector2(164, 48)
	pause_button.anchor_left = 1.0
	pause_button.anchor_top = 0.0
	pause_button.anchor_right = 1.0
	pause_button.anchor_bottom = 0.0
	pause_button.offset_left = -140
	pause_button.offset_top = 64
	pause_button.offset_right = -16
	pause_button.offset_bottom = 116
	pause_button.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null and mm.has_method("toggle_pause"):
			mm.toggle_pause()
	)
	root_box.add_child(pause_button)


func _on_action_down() -> void:
	primary_action_pressed.emit()
	if InputMap.has_action(&"action_primary"):
		var ev := InputEventAction.new()
		ev.action = &"action_primary"
		ev.pressed = true
		Input.parse_input_event(ev)


func _on_action_up() -> void:
	primary_action_released.emit()
	if InputMap.has_action(&"action_primary"):
		var ev := InputEventAction.new()
		ev.action = &"action_primary"
		ev.pressed = false
		Input.parse_input_event(ev)


func _on_mobile_hud_changed(should_show: bool) -> void:
	if auto_manage_visibility:
		visible = should_show


func _on_settings_changed(section: String, _key: String, _val: Variant) -> void:
	if section == "input":
		_apply_touch_settings()


func _apply_touch_settings() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm == null or mm.settings_service == null:
		return
	var ss: SettingsService = mm.settings_service
	var mode := int(ss.get_value("input", "touch_joystick_mode", 0)) as MenuVirtualJoystick.JoystickMode
	var opacity := clampf(float(ss.get_value("input", "touch_joystick_opacity", 0.78)), 0.25, 1.0)
	var stick_scale := clampf(float(ss.get_value("input", "touch_joystick_scale", 1.0)), 0.7, 1.4)
	var deadzone := clampf(float(ss.get_value("input", "touch_deadzone", 0.15)), 0.05, 0.45)

	_sync_stick_pivots()
	for stick in [left_joystick, right_joystick]:
		if stick != null:
			stick.joystick_mode = mode
			stick.modulate.a = opacity
			stick.scale = Vector2(stick_scale, stick_scale)
			stick.deadzone_ratio = deadzone
	if action_button != null:
		action_button.modulate.a = opacity


func _sync_stick_pivots() -> void:
	for stick_node in [left_joystick, right_joystick]:
		var stick := stick_node as Control
		if stick != null:
			var eff_sz: Vector2 = stick.size if (stick.size.x > 0.0 and stick.size.y > 0.0) else stick.custom_minimum_size
			stick.pivot_offset = eff_sz * 0.5


func _apply_orientation_layout(portrait: bool) -> void:
	if portrait:
		if left_joystick != null:
			left_joystick.custom_minimum_size = Vector2(176, 176)
			left_joystick.clamp_radius = 66.0
			left_joystick.knob_radius = 25.0
			left_joystick.offset_left = 4
			left_joystick.offset_top = -186
			left_joystick.offset_right = 180
			left_joystick.offset_bottom = -10
		if right_joystick != null:
			right_joystick.custom_minimum_size = Vector2(164, 164)
			right_joystick.clamp_radius = 60.0
			right_joystick.knob_radius = 23.0
			right_joystick.offset_left = -168
			right_joystick.offset_top = -174
			right_joystick.offset_right = -4
			right_joystick.offset_bottom = -10
		if action_button != null:
			action_button.custom_minimum_size = Vector2(118, 60)
			action_button.offset_left = -132
			action_button.offset_top = -246
			action_button.offset_right = -14
			action_button.offset_bottom = -186
	else:
		if left_joystick != null:
			left_joystick.custom_minimum_size = Vector2(296, 296)
			left_joystick.clamp_radius = 108.0
			left_joystick.knob_radius = 36.0
			left_joystick.offset_left = 14
			left_joystick.offset_top = -304
			left_joystick.offset_right = 310
			left_joystick.offset_bottom = -8
		if right_joystick != null:
			right_joystick.custom_minimum_size = Vector2(264, 264)
			right_joystick.clamp_radius = 96.0
			right_joystick.knob_radius = 32.0
			right_joystick.offset_left = -288
			right_joystick.offset_top = -272
			right_joystick.offset_right = -24
			right_joystick.offset_bottom = -8
		if action_button != null:
			action_button.custom_minimum_size = Vector2(204, 62)
			action_button.offset_left = -516
			action_button.offset_top = -112
			action_button.offset_right = -312
			action_button.offset_bottom = -50
	_sync_stick_pivots()
