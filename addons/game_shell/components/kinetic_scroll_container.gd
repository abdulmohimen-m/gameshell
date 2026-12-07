class_name KineticScrollContainer
extends ScrollContainer
## ScrollContainer enhanced with mobile single-finger drag and momentum inertia scrolling.

@export var drag_threshold_px: float = 10.0
@export var inertia_decay: float = 6.5

var _dragging: bool = false
var _drag_passed_threshold: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _last_pos: Vector2 = Vector2.ZERO
var _velocity: Vector2 = Vector2.ZERO


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_dragging = true
			_drag_passed_threshold = false
			_press_pos = st.position
			_last_pos = st.position
			_velocity = Vector2.ZERO
		else:
			_dragging = false
	elif event is InputEventScreenDrag and _dragging:
		var sd := event as InputEventScreenDrag
		_apply_drag(sd.position)


func _process(delta: float) -> void:
	if _dragging or _velocity.length_squared() < 1.0:
		return
	scroll_horizontal = maxi(0, scroll_horizontal - roundi(_velocity.x * delta))
	scroll_vertical = maxi(0, scroll_vertical - roundi(_velocity.y * delta))
	_velocity = _velocity.lerp(Vector2.ZERO, clampf(inertia_decay * delta, 0.0, 1.0))


func _apply_drag(pos: Vector2) -> void:
	var delta := pos - _last_pos
	_last_pos = pos
	if not _drag_passed_threshold and pos.distance_to(_press_pos) >= drag_threshold_px:
		_drag_passed_threshold = true
	if _drag_passed_threshold:
		if horizontal_scroll_mode != SCROLL_MODE_DISABLED:
			scroll_horizontal = maxi(0, scroll_horizontal - roundi(delta.x))
		if vertical_scroll_mode != SCROLL_MODE_DISABLED:
			scroll_vertical = maxi(0, scroll_vertical - roundi(delta.y))
		_velocity = delta * 30.0
		accept_event()
