class_name SettingsService
extends Node
## Persists user audio, display, input, mobile touch, and language preferences to user://settings.cfg.

signal settings_changed(section: String, key: String, value: Variant)
signal settings_reloaded

const CONFIG_PATH := "user://settings.cfg"

const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
]

const PORTRAIT_RESOLUTIONS: Array[Vector2i] = [
	Vector2i(450, 800),
	Vector2i(540, 960),
	Vector2i(720, 1280),
	Vector2i(1080, 1920),
]

const REBINDABLE_ACTIONS: Array[StringName] = [
	&"move_up",
	&"move_down",
	&"move_left",
	&"move_right",
	&"action_primary",
	&"mm_pause",
]

const DEFAULTS := {
	"audio": {
		"master_volume": 0.9,
		"music_volume": 0.75,
		"ui_sfx_volume": 0.85,
		"sfx_volume": 0.85,
		"master_mute": false,
		"music_mute": false,
		"ui_sfx_mute": false,
		"sfx_mute": false,
	},
	"display": {
		"orientation": 0, # 0=Landscape (16:9), 1=Portrait (9:16)
		"window_mode": 0, # 0=Windowed, 1=Fullscreen, 2=Exclusive
		"resolution_index": 0,
		"portrait_resolution_index": 1,
		"vsync": true,
		"max_fps": 0, # 0=Unlimited, 60, 120, 144
		"ui_scale": 1.0,
	},
	"input": {
		"vibration_enabled": true,
		"touch_joystick_mode": 0, # 0=FIXED, 1=DYNAMIC, 2=FOLLOWING
		"touch_joystick_opacity": 0.78,
		"touch_joystick_scale": 1.0,
		"touch_deadzone": 0.15,
		"simulate_mobile_hud": false,
	},
	"general": {
		"locale": "en",
		"active_preset": "storybook",
		"reduce_motion": false,
	},
}

var _config := ConfigFile.new()
var _default_bindings: Dictionary = {}
var _settings_path: String = CONFIG_PATH
var _extra_actions: Array[StringName] = []
var _extra_action_labels: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_capture_default_bindings()


func register_extra_actions(entries: PackedStringArray) -> void:
	_extra_actions.clear()
	_extra_action_labels.clear()
	for raw in entries:
		var cleaned := raw.strip_edges()
		if cleaned.is_empty():
			continue
		var act_str := cleaned
		var label_str := ""
		var colon_idx := cleaned.find(":")
		if colon_idx > 0:
			act_str = cleaned.substr(0, colon_idx).strip_edges()
			label_str = cleaned.substr(colon_idx + 1).strip_edges()
		if act_str.is_empty():
			continue
		var act_name := StringName(act_str)
		if not REBINDABLE_ACTIONS.has(act_name) and not _extra_actions.has(act_name):
			_extra_actions.append(act_name)
		if label_str.is_empty():
			label_str = act_str.capitalize()
		_extra_action_labels[act_name] = label_str
		if InputMap.has_action(act_name) and not _default_bindings.has(act_name):
			_default_bindings[act_name] = InputMap.action_get_events(act_name).duplicate()


func get_all_rebindable_actions() -> Array[StringName]:
	var all: Array[StringName] = []
	for a in REBINDABLE_ACTIONS:
		all.append(a)
	for extra in _extra_actions:
		if not all.has(extra):
			all.append(extra)
	return all


func get_extra_action_label(action: StringName) -> String:
	return str(_extra_action_labels.get(action, String(action).capitalize()))


func set_config_path_override(path: String) -> void:
	_settings_path = path


func load_settings(apply_immediately: bool = true) -> void:
	_config = ConfigFile.new()
	var err := _config.load(_settings_path)
	if err != OK:
		_write_defaults_to_config()
		save_settings()
	else:
		_ensure_missing_defaults()

	if apply_immediately:
		apply_all_settings()
	settings_reloaded.emit()


func save_settings() -> int:
	return _config.save(_settings_path)


func reset_to_defaults() -> void:
	_config = ConfigFile.new()
	_write_defaults_to_config()
	_restore_default_input_map()
	save_settings()
	apply_all_settings()
	settings_reloaded.emit()


func get_value(section: String, key: String, default_val: Variant = null) -> Variant:
	if default_val == null and DEFAULTS.has(section) and DEFAULTS[section].has(key):
		default_val = DEFAULTS[section][key]
	return _config.get_value(section, key, default_val)


func set_value(section: String, key: String, value: Variant, auto_save: bool = true) -> void:
	_config.set_value(section, key, value)
	_apply_single_setting(section, key, value)
	if auto_save:
		save_settings()
	settings_changed.emit(section, key, value)


func rebind_action(action: StringName, event: InputEvent, auto_save: bool = true) -> bool:
	if not InputMap.has_action(action) or event == null:
		return false
	var serialized := _serialize_event(event)
	if serialized.is_empty():
		return false

	# Keep events of the other device type, replace event of matching device type
	var is_joy := event is InputEventJoypadButton or event is InputEventJoypadMotion
	var existing := InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	for ev in existing:
		var ev_is_joy := ev is InputEventJoypadButton or ev is InputEventJoypadMotion
		if ev_is_joy != is_joy:
			InputMap.action_add_event(action, ev)
	InputMap.action_add_event(action, event)

	var slot_key := "%s_%s" % [String(action), "joy" if is_joy else "key"]
	_config.set_value("bindings", slot_key, serialized)
	if auto_save:
		save_settings()
	settings_changed.emit("bindings", slot_key, serialized)
	return true


func get_action_event_label(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "---"
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "---"
	for ev in events:
		if ev is InputEventKey:
			var k := ev as InputEventKey
			var code := k.keycode if k.keycode != KEY_NONE else k.physical_keycode
			return OS.get_keycode_string(code)
	return events[0].as_text()


func apply_all_settings() -> void:
	_apply_audio_settings()
	_apply_display_settings()
	_apply_bindings_from_config()


func _apply_single_setting(section: String, key: String, _value: Variant) -> void:
	match section:
		"audio":
			_apply_audio_settings()
		"display":
			_apply_display_settings()
		_:
			pass


func _apply_audio_settings() -> void:
	_set_bus_audio(&"Master", float(get_value("audio", "master_volume")), bool(get_value("audio", "master_mute")))
	_set_bus_audio(&"Music", float(get_value("audio", "music_volume")), bool(get_value("audio", "music_mute")))
	_set_bus_audio(&"UI_SFX", float(get_value("audio", "ui_sfx_volume")), bool(get_value("audio", "ui_sfx_mute")))
	_set_bus_audio(&"SFX", float(get_value("audio", "sfx_volume")), bool(get_value("audio", "sfx_mute")))


func _set_bus_audio(bus_name: StringName, linear: float, muted: bool) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped := clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))
	AudioServer.set_bus_mute(idx, muted or clamped <= 0.0001)


func get_resolutions_for_orientation(portrait: bool) -> Array[Vector2i]:
	return PORTRAIT_RESOLUTIONS if portrait else RESOLUTIONS


func _apply_display_settings() -> void:
	if not is_inside_tree():
		return
	var orient := clampi(int(get_value("display", "orientation", 0)), 0, 1)
	var want_portrait := (orient == 1)
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.responsive_input_service != null:
		mm.responsive_input_service.set_orientation_preference(orient)

	if DisplayServer.get_name() == "headless":
		return

	var win := get_tree().root
	if win == null:
		return

	var ui_scale := clampf(float(get_value("display", "ui_scale", 1.0)), 0.8, 1.35)
	win.content_scale_factor = ui_scale

	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(
			DisplayServer.SCREEN_PORTRAIT if want_portrait else DisplayServer.SCREEN_SENSOR_LANDSCAPE
		)
		if mm != null and mm.responsive_input_service != null:
			mm.responsive_input_service.refresh_orientation()
		return

	if OS.has_feature("web"):
		var web_mode_idx := int(get_value("display", "window_mode", 0))
		if want_portrait:
			web_mode_idx = 0
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if web_mode_idx >= 1 else DisplayServer.WINDOW_MODE_WINDOWED
		)
		if mm != null and mm.responsive_input_service != null:
			mm.responsive_input_service.refresh_orientation()
		return

	var vsync_on := bool(get_value("display", "vsync", true))
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_on else DisplayServer.VSYNC_DISABLED
	)

	Engine.max_fps = int(get_value("display", "max_fps", 0))

	var mode_idx := int(get_value("display", "window_mode", 0))
	if want_portrait:
		mode_idx = 0
	match mode_idx:
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		2:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var res_list := get_resolutions_for_orientation(want_portrait)
			var res_key := "portrait_resolution_index" if want_portrait else "resolution_index"
			var res_idx := clampi(int(get_value("display", res_key, 1 if want_portrait else 0)), 0, res_list.size() - 1)
			var target_size := res_list[res_idx]
			var usable_rect := DisplayServer.screen_get_usable_rect()
			if usable_rect.size.x > 200 and usable_rect.size.y > 200:
				var max_bounds := Vector2(maxf(320.0, float(usable_rect.size.x - 40)), maxf(320.0, float(usable_rect.size.y - 64)))
				var scale_down := minf(1.0, minf(max_bounds.x / float(target_size.x), max_bounds.y / float(target_size.y)))
				target_size = Vector2i(roundi(float(target_size.x) * scale_down), roundi(float(target_size.y) * scale_down))
			DisplayServer.window_set_size(target_size)
			if usable_rect.size.x > target_size.x and usable_rect.size.y > target_size.y:
				DisplayServer.window_set_position(usable_rect.position + (usable_rect.size - target_size) / 2)

	if mm != null and mm.responsive_input_service != null:
		mm.responsive_input_service.refresh_orientation()


func _capture_default_bindings() -> void:
	_default_bindings.clear()
	for action in get_all_rebindable_actions():
		if InputMap.has_action(action):
			_default_bindings[action] = InputMap.action_get_events(action).duplicate()


func _restore_default_input_map() -> void:
	for action in _default_bindings.keys():
		InputMap.action_erase_events(action)
		for ev in _default_bindings[action]:
			InputMap.action_add_event(action, ev)


func _apply_bindings_from_config() -> void:
	if not _config.has_section("bindings"):
		return
	for action in get_all_rebindable_actions():
		for suffix in ["key", "joy"]:
			var slot_key := "%s_%s" % [String(action), suffix]
			if _config.has_section_key("bindings", slot_key):
				var dict: Variant = _config.get_value("bindings", slot_key, {})
				if dict is Dictionary:
					var ev := _deserialize_event(dict)
					if ev != null:
						rebind_action(action, ev, false)


func _serialize_event(ev: InputEvent) -> Dictionary:
	if ev is InputEventKey:
		var k := ev as InputEventKey
		return {
			"type": "key",
			"keycode": int(k.keycode if k.keycode != KEY_NONE else k.physical_keycode),
		}
	if ev is InputEventJoypadButton:
		var jb := ev as InputEventJoypadButton
		return {
			"type": "joy_button",
			"button_index": int(jb.button_index),
		}
	return {}


func _deserialize_event(dict: Dictionary) -> InputEvent:
	var t := str(dict.get("type", ""))
	if t == "key":
		var k := InputEventKey.new()
		k.keycode = int(dict.get("keycode", 0)) as Key
		return k
	if t == "joy_button":
		var jb := InputEventJoypadButton.new()
		jb.button_index = int(dict.get("button_index", 0)) as JoyButton
		return jb
	return null


func _write_defaults_to_config() -> void:
	for section in DEFAULTS.keys():
		for key in DEFAULTS[section].keys():
			_config.set_value(section, key, DEFAULTS[section][key])


func _ensure_missing_defaults() -> void:
	for section in DEFAULTS.keys():
		for key in DEFAULTS[section].keys():
			if not _config.has_section_key(section, key):
				_config.set_value(section, key, DEFAULTS[section][key])
