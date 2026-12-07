class_name ResponsiveInputService
extends Node
## Detects desktop vs gamepad vs touch input and manages safe focus restoration and mobile HUD visibility.

enum InputDevice { MOUSE_KEYBOARD, GAMEPAD, TOUCH }

signal input_device_changed(device: int)
signal mobile_hud_visibility_changed(visible: bool)
signal safe_area_changed(insets: Rect2i)
signal orientation_changed(is_portrait: bool)

const LANDSCAPE_CANVAS := Vector2i(1920, 1080)
const PORTRAIT_CANVAS := Vector2i(720, 1280)

var _active_device: int = InputDevice.MOUSE_KEYBOARD
var _simulate_mobile: bool = false
var _last_viewport_size: Vector2i = Vector2i.ZERO
var _orientation_pref: int = 0
var _is_portrait: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("mobile"):
		_active_device = InputDevice.TOUCH
	call_deferred("refresh_orientation", false)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_set_device(InputDevice.TOUCH)
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.25):
		_set_device(InputDevice.GAMEPAD)
	elif event is InputEventMouseButton or (event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length_squared() > 4.0):
		_set_device(InputDevice.MOUSE_KEYBOARD)
	elif event is InputEventKey and event.is_pressed():
		_set_device(InputDevice.MOUSE_KEYBOARD)


func _process(_delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var sz := DisplayServer.window_get_size()
	if sz != _last_viewport_size:
		_last_viewport_size = sz
		refresh_orientation()
		safe_area_changed.emit(get_safe_area_insets())


func set_orientation_preference(pref: int) -> void:
	_orientation_pref = clampi(pref, 0, 1)
	refresh_orientation()


func is_portrait() -> bool:
	return _is_portrait


func refresh_orientation(force_emit: bool = false) -> void:
	var headless := DisplayServer.get_name() == "headless"
	var win_size := Vector2i.ZERO if headless else DisplayServer.window_get_size()
	var want_portrait := (_orientation_pref == 1)
	if not headless and win_size.x > 0 and win_size.y > win_size.x:
		want_portrait = true

	var win := get_tree().root if is_inside_tree() else null
	if win != null:
		win.content_scale_size = PORTRAIT_CANVAS if want_portrait else LANDSCAPE_CANVAS
		if not headless:
			if want_portrait and win_size.x > win_size.y:
				win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
			else:
				win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND

	if want_portrait != _is_portrait or force_emit:
		_is_portrait = want_portrait
		orientation_changed.emit(_is_portrait)


func get_active_device() -> int:
	return _active_device


func set_simulate_mobile(enabled: bool) -> void:
	if _simulate_mobile == enabled:
		return
	_simulate_mobile = enabled
	mobile_hud_visibility_changed.emit(should_show_mobile_hud())


func is_mobile_or_simulated() -> bool:
	return OS.has_feature("mobile") or _simulate_mobile or _active_device == InputDevice.TOUCH


func should_show_mobile_hud() -> bool:
	return OS.has_feature("mobile") or _simulate_mobile


func get_safe_area_insets() -> Rect2i:
	if DisplayServer.get_name() == "headless":
		return Rect2i()
	var safe := DisplayServer.get_display_safe_area()
	var win_pos := DisplayServer.window_get_position()
	var win_size := DisplayServer.window_get_size()
	if safe.size.x <= 0 or safe.size.y <= 0 or win_size.x <= 0 or win_size.y <= 0:
		return Rect2i()
	var left := maxi(0, safe.position.x - win_pos.x)
	var top := maxi(0, safe.position.y - win_pos.y)
	var right := maxi(0, (win_pos.x + win_size.x) - (safe.position.x + safe.size.x))
	var bottom := maxi(0, (win_pos.y + win_size.y) - (safe.position.y + safe.size.y))
	return Rect2i(left, top, right, bottom)


func ensure_focus(fallback_control: Control) -> void:
	if fallback_control == null or not is_instance_valid(fallback_control):
		return
	if _active_device == InputDevice.TOUCH:
		return
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not owner.is_visible_in_tree():
		if fallback_control.is_visible_in_tree() and fallback_control.focus_mode != Control.FOCUS_NONE:
			fallback_control.grab_focus()


func _set_device(new_device: int) -> void:
	if _active_device == new_device:
		return
	_active_device = new_device
	input_device_changed.emit(new_device)
	mobile_hud_visibility_changed.emit(should_show_mobile_hud())
