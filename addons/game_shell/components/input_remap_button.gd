class_name InputRemapButton
extends Button
## Interactive key/gamepad binding button backed by SettingsService.

signal binding_changed(action: StringName, new_label: String)

@export var action_name: StringName = &"action_primary":
	set(v):
		action_name = v
		refresh_label()

var _listening: bool = false


func _ready() -> void:
	toggle_mode = false
	pressed.connect(_on_pressed)
	refresh_label()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.settings_service != null:
		mm.settings_service.settings_reloaded.connect(refresh_label)


func refresh_label() -> void:
	if not is_inside_tree():
		return
	if _listening:
		text = tr("SETTINGS_PRESS_KEY")
		return
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.settings_service != null:
		text = mm.settings_service.get_action_event_label(action_name)
	else:
		text = String(action_name)


func _on_pressed() -> void:
	_listening = true
	refresh_label()
	set_process_input(true)


func _input(event: InputEvent) -> void:
	if not _listening:
		return
	if event is InputEventMouseMotion:
		return
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var k := event as InputEventKey
		get_viewport().set_input_as_handled()
		if k.keycode == KEY_ESCAPE:
			_listening = false
			refresh_label()
			return
		_apply_new_event(k)
	elif event is InputEventJoypadButton and event.is_pressed():
		get_viewport().set_input_as_handled()
		_apply_new_event(event)


func _apply_new_event(ev: InputEvent) -> void:
	_listening = false
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.settings_service != null:
		mm.settings_service.rebind_action(action_name, ev, true)
	refresh_label()
	binding_changed.emit(action_name, text)
