@tool
class_name MenuVirtualJoystick
extends Control
## Multi-touch mobile virtual joystick supporting FIXED, DYNAMIC, and FOLLOWING modes plus optional InputMap injection.

enum JoystickMode { FIXED, DYNAMIC, FOLLOWING }

signal joystick_updated(output: Vector2)

@export var joystick_mode: JoystickMode = JoystickMode.FIXED:
	set(v):
		joystick_mode = v
		queue_redraw()

@export_range(0.0, 0.5, 0.01) var deadzone_ratio: float = 0.15:
	set(v):
		deadzone_ratio = v
		queue_redraw()

@export_range(32.0, 180.0, 1.0) var clamp_radius: float = 68.0:
	set(v):
		clamp_radius = v
		queue_redraw()

@export_range(12.0, 64.0, 1.0) var knob_radius: float = 28.0:
	set(v):
		knob_radius = v
		queue_redraw()

@export var emulate_with_mouse: bool = true
@export var inject_input_actions: bool = false
@export var action_left: StringName = &"move_left"
@export var action_right: StringName = &"move_right"
@export var action_up: StringName = &"move_up"
@export var action_down: StringName = &"move_down"
@export var sync_with_preset: bool = true
@export var base_texture: Texture2D:
	set(v):
		base_texture = v
		queue_redraw()

@export var knob_texture: Texture2D:
	set(v):
		knob_texture = v
		queue_redraw()

@export var base_color: Color = Color(0.18, 0.22, 0.30, 0.65):
	set(v):
		base_color = v
		queue_redraw()

@export var ring_color: Color = Color(0.31, 0.56, 0.97, 0.9):
	set(v):
		ring_color = v
		queue_redraw()

@export var knob_color: Color = Color(0.96, 0.97, 0.98, 0.92):
	set(v):
		knob_color = v
		queue_redraw()

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _base_center: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO
var _pressed_actions: Dictionary = {}


func _ready() -> void:
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(180, 180)
	_reset_center()
	if not Engine.is_editor_hint():
		var mm := get_node_or_null("/root/GameShell")
		if mm != null and mm.has_signal("preset_changed"):
			if not mm.preset_changed.is_connected(_on_preset_changed):
				mm.preset_changed.connect(_on_preset_changed)
			var active: MenuPreset = mm.get_active_preset()
			if active != null:
				_on_preset_changed(active)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		if _touch_index == -1:
			_reset_center()


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		var local_pos := get_global_transform_with_canvas().affine_inverse() * st.position
		if st.pressed:
			if _touch_index == -1 and _is_point_in_control(local_pos):
				_start_drag(st.index, local_pos)
		elif st.index == _touch_index:
			_end_drag()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			var local_pos := get_global_transform_with_canvas().affine_inverse() * sd.position
			_update_drag(local_pos)
	elif emulate_with_mouse:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				var local_pos := get_local_mouse_position()
				if mb.pressed:
					if _touch_index == -1 and _is_point_in_control(local_pos):
						_start_drag(999, local_pos)
				elif _touch_index == 999:
					_end_drag()
		elif event is InputEventMouseMotion and _touch_index == 999:
			_update_drag(get_local_mouse_position())


func simulate_drag(local_pos: Vector2) -> void:
	## Deterministic helper used by automated tests to exercise stick output without OS pointer events.
	if _touch_index == -1:
		_start_drag(998, _base_center)
	_update_drag(local_pos)


func release_stick() -> void:
	_end_drag()


func _start_drag(idx: int, local_pos: Vector2) -> void:
	_touch_index = idx
	if joystick_mode == JoystickMode.DYNAMIC or joystick_mode == JoystickMode.FOLLOWING:
		_base_center = local_pos
	else:
		_reset_center()
	_update_drag(local_pos)


func _update_drag(local_pos: Vector2) -> void:
	var delta := local_pos - _base_center
	var dist := delta.length()
	if joystick_mode == JoystickMode.FOLLOWING and dist > clamp_radius:
		_base_center = local_pos - delta.normalized() * clamp_radius
		delta = local_pos - _base_center
		dist = delta.length()

	if dist > clamp_radius:
		_knob_offset = delta.normalized() * clamp_radius
	else:
		_knob_offset = delta

	var raw := _knob_offset / maxf(clamp_radius, 1.0)
	var mag := raw.length()
	if mag < deadzone_ratio:
		output = Vector2.ZERO
	else:
		var rescaled := (mag - deadzone_ratio) / maxf(1.0 - deadzone_ratio, 0.001)
		output = raw.normalized() * clampf(rescaled, 0.0, 1.0)

	if inject_input_actions:
		_sync_input_actions()
	joystick_updated.emit(output)
	queue_redraw()


func _end_drag() -> void:
	_touch_index = -1
	_reset_center()
	_knob_offset = Vector2.ZERO
	output = Vector2.ZERO
	if inject_input_actions:
		_release_all_actions()
	joystick_updated.emit(output)
	queue_redraw()


func _reset_center() -> void:
	_base_center = size * 0.5


func _is_point_in_control(local_pos: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(local_pos)


func _draw() -> void:
	if _base_center == Vector2.ZERO:
		_base_center = size * 0.5
	var knob_pos := _base_center + _knob_offset
	if base_texture != null:
		var br := minf(clamp_radius * 1.30, minf(size.x, size.y) * 0.48)
		var base_rect := Rect2(_base_center - Vector2(br, br), Vector2(br * 2.0, br * 2.0))
		draw_texture_rect(base_texture, base_rect, false)
	else:
		draw_circle(_base_center, clamp_radius, base_color)
		draw_arc(_base_center, clamp_radius, 0.0, TAU, 48, ring_color, 3.0, true)
		draw_arc(_base_center, clamp_radius * deadzone_ratio, 0.0, TAU, 32, Color(ring_color.r, ring_color.g, ring_color.b, 0.35), 1.5, true)

	if knob_texture != null:
		var kr := knob_radius * 1.22
		var knob_rect := Rect2(knob_pos - Vector2(kr, kr), Vector2(kr * 2.0, kr * 2.0))
		draw_texture_rect(knob_texture, knob_rect, false)
	else:
		draw_circle(knob_pos, knob_radius, knob_color)
		draw_arc(knob_pos, knob_radius, 0.0, TAU, 36, ring_color, 2.5, true)


func _sync_input_actions() -> void:
	_send_action(action_left, -output.x if output.x < -0.1 else 0.0)
	_send_action(action_right, output.x if output.x > 0.1 else 0.0)
	_send_action(action_up, -output.y if output.y < -0.1 else 0.0)
	_send_action(action_down, output.y if output.y > 0.1 else 0.0)


func _release_all_actions() -> void:
	for act in [action_left, action_right, action_up, action_down]:
		_send_action(act, 0.0)


func _send_action(action: StringName, strength: float) -> void:
	if action.is_empty() or not InputMap.has_action(action):
		return
	var pressed := strength > 0.05
	var was_pressed := bool(_pressed_actions.get(action, false))
	if pressed == was_pressed and not pressed:
		return
	_pressed_actions[action] = pressed
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = strength
	Input.parse_input_event(ev)


func _on_preset_changed(preset: MenuPreset) -> void:
	if not sync_with_preset or preset == null:
		return
	ring_color = Color(preset.primary_color.r, preset.primary_color.g, preset.primary_color.b, 0.92)
	base_color = Color(preset.surface_color.r, preset.surface_color.g, preset.surface_color.b, 0.65)
	knob_color = Color(preset.text_color.r, preset.text_color.g, preset.text_color.b, 0.92)
	base_texture = preset.joystick_base_texture
	knob_texture = preset.joystick_knob_texture
