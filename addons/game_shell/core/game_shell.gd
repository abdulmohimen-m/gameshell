extends Node
## Autoload facade for the Godot GameShell addon.
## Coordinates presets, UI SFX, settings, save slots, localization, responsive input, and transitions.

signal preset_changed(preset: MenuPreset)
signal locale_changed(locale: String, is_rtl: bool)
signal input_device_changed(device: int)
signal orientation_changed(is_portrait: bool)
signal pause_toggled(is_paused: bool)
signal save_data_requested(slot_id: String, out_payload: Dictionary)
signal save_data_loaded(slot_id: String, data: Dictionary)
signal scene_transition_started(target_scene: String, transition_id: StringName)
signal scene_transition_completed(target_scene: String)

const USER_CONFIG_OVERRIDE_PATH := "res://menu_config.tres"
const DEFAULT_CONFIG_PATH := "res://addons/game_shell/resources/default_menu_config.tres"
const PRESETS_DIR := "res://addons/game_shell/presets"
const TRANSITION_OVERLAY_PATH := "res://addons/game_shell/screens/transition_overlay.tscn"
const LOADING_SCREEN_PATH := "res://addons/game_shell/screens/loading_screen.tscn"
const SETTINGS_MENU_PATH := "res://addons/game_shell/screens/settings_menu.tscn"
const SAVE_SLOTS_MENU_PATH := "res://addons/game_shell/screens/save_slots_menu.tscn"
const PAUSE_MENU_PATH := "res://addons/game_shell/screens/pause_menu.tscn"
const UI_SHOWCASE_PATH := "res://addons/game_shell/components/ui_showcase_panel.tscn"

var config: MenuConfig
var theme_service: ThemeService
var ui_audio_service: UIAudioService
var settings_service: SettingsService
var save_service: SaveService
var localization_service: LocalizationService
var responsive_input_service: ResponsiveInputService
var scene_service: SceneService

var _transition_overlay: CanvasLayer
var _loading_screen: CanvasLayer
var _settings_menu: CanvasLayer
var _save_slots_menu: CanvasLayer
var _pause_menu: CanvasLayer
var _ui_showcase_overlay: CanvasLayer

var _is_paused: bool = false
var _pause_enabled: bool = false
var _save_collector_cb: Callable
var _save_restorer_cb: Callable
var _pending_load_slot_id: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	_ensure_input_actions()
	_init_services()
	_load_configuration()
	if config != null:
		settings_service.register_extra_actions(config.extra_rebindable_actions)
	_apply_initial_state()
	call_deferred("_init_overlays")


func _unhandled_input(event: InputEvent) -> void:
	if _pause_enabled and event.is_action_pressed(&"mm_pause"):
		if _settings_menu != null and _settings_menu.visible:
			close_settings()
			get_viewport().set_input_as_handled()
			return
		if _save_slots_menu != null and _save_slots_menu.visible:
			close_save_slots()
			get_viewport().set_input_as_handled()
			return
		if _ui_showcase_overlay != null and _ui_showcase_overlay.visible:
			close_ui_showcase()
			get_viewport().set_input_as_handled()
			return
		toggle_pause()
		get_viewport().set_input_as_handled()


# --- Public API ---

func apply_preset(preset_id: StringName, persist_setting: bool = true, play_bgm: bool = true) -> bool:
	var ok := theme_service.apply_preset(preset_id, play_bgm)
	if ok:
		var active := theme_service.get_active_preset()
		ui_audio_service.set_sfx_bank(active.sfx_bank if active != null else null)
		if persist_setting:
			settings_service.set_value("general", "active_preset", String(preset_id))
	return ok


func get_active_preset() -> MenuPreset:
	return theme_service.get_active_preset()


func get_available_presets() -> Array[MenuPreset]:
	return theme_service.get_available_presets()


func get_preset_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for p in theme_service.get_available_presets():
		ids.append(String(p.preset_id))
	return ids


func register_managed_root(root: Control) -> void:
	if root == null:
		return
	if not root.is_in_group(&"mm_managed_root"):
		root.add_to_group(&"mm_managed_root")
	theme_service.register_managed_root(root)
	localization_service.register_managed_root(root)
	ui_audio_service.wire_subtree(root)


func unregister_managed_root(root: Control) -> void:
	theme_service.unregister_managed_root(root)
	localization_service.unregister_managed_root(root)


func set_language(locale_code: String, persist_setting: bool = true) -> void:
	localization_service.set_locale(locale_code)
	if persist_setting:
		settings_service.set_value("general", "locale", locale_code)


func get_language() -> String:
	return localization_service.get_locale()


func is_rtl() -> bool:
	return localization_service.is_rtl()


func is_portrait() -> bool:
	return responsive_input_service.is_portrait()


func set_screen_orientation(mode: String, persist_setting: bool = true) -> void:
	var orient := 1 if mode.to_lower() == "portrait" else 0
	responsive_input_service.set_orientation_preference(orient)
	if persist_setting:
		settings_service.set_value("display", "orientation", orient)


func toggle_screen_orientation(persist_setting: bool = true) -> void:
	set_screen_orientation("landscape" if is_portrait() else "portrait", persist_setting)


func play_ui_sfx(event_id: StringName) -> void:
	ui_audio_service.play_sfx(event_id)


func stop_bgm(fade_sec: float = 0.35) -> void:
	theme_service.stop_bgm(fade_sec)


func crossfade_bgm(stream: AudioStream, fade_sec: float = 0.5) -> void:
	theme_service.crossfade_bgm(stream, fade_sec)


func restart_current_scene(transition_id: StringName = &"fade", show_loading_screen: bool = false) -> void:
	var current := get_tree().current_scene
	if current != null and not current.scene_file_path.is_empty():
		await change_scene(current.scene_file_path, transition_id, show_loading_screen)


func change_scene(target_path: String, transition_id: StringName = &"", show_loading_screen: bool = true) -> void:
	_init_overlays()
	set_paused(false)
	if config != null and config.stop_menu_bgm_on_gameplay:
		var menu_path := config.main_menu_scene if not config.main_menu_scene.is_empty() else "res://addons/game_shell/screens/main_menu.tscn"
		if target_path != menu_path and target_path != "res://addons/game_shell/screens/splash_screen.tscn":
			stop_bgm(config.menu_bgm_fade_sec)
	var chosen := transition_id
	if chosen.is_empty():
		var active := get_active_preset()
		chosen = active.default_transition if active != null else &"fade"
	var reduce_motion := bool(settings_service.get_value("general", "reduce_motion", false))
	await scene_service.change_scene(target_path, chosen, show_loading_screen, reduce_motion)


func show_main_menu(transition_id: StringName = &"") -> void:
	set_pause_enabled(false)
	var target := config.main_menu_scene if config != null else "res://addons/game_shell/screens/main_menu.tscn"
	await change_scene(target, transition_id, false)


func start_new_game(gameplay_scene: String = "") -> void:
	_pending_load_slot_id = ""
	var target := gameplay_scene
	if target.is_empty() and config != null:
		target = config.first_gameplay_scene
	if target.is_empty() and ResourceLoader.exists("res://demo/demo_game.tscn"):
		target = "res://demo/demo_game.tscn"
	if target.is_empty():
		push_warning("GameShell: No first_gameplay_scene configured in MenuConfig.")
		return
	await change_scene(target, &"", true)


func continue_latest_save() -> bool:
	var latest := save_service.get_latest_slot_id()
	if latest.is_empty():
		return false
	return await load_game(latest)


func set_pause_enabled(enabled: bool) -> void:
	_pause_enabled = enabled
	if not enabled and _is_paused:
		set_paused(false)


func is_paused() -> bool:
	return _is_paused


func toggle_pause() -> void:
	set_paused(not _is_paused)


func set_paused(paused: bool) -> void:
	if _is_paused == paused:
		return
	_init_overlays()
	_is_paused = paused
	get_tree().paused = paused
	if _pause_menu != null:
		if paused and _pause_menu.has_method("open_pause"):
			_pause_menu.open_pause()
		elif not paused and _pause_menu.has_method("close_pause"):
			_pause_menu.close_pause()
		else:
			_pause_menu.visible = paused
	play_ui_sfx(&"pause_open" if paused else &"pause_close")
	pause_toggled.emit(paused)


func open_settings() -> void:
	_init_overlays()
	if _settings_menu != null:
		if _settings_menu.has_method("open_menu"):
			_settings_menu.open_menu()
		else:
			_settings_menu.visible = true


func close_settings() -> void:
	if _settings_menu != null:
		if _settings_menu.has_method("close_menu"):
			_settings_menu.close_menu()
		else:
			_settings_menu.visible = false


func open_save_slots(mode: String = "LOAD") -> void:
	_init_overlays()
	if _save_slots_menu != null:
		if _save_slots_menu.has_method("open_menu"):
			_save_slots_menu.open_menu(mode)
		else:
			_save_slots_menu.visible = true


func close_save_slots() -> void:
	if _save_slots_menu != null:
		if _save_slots_menu.has_method("close_menu"):
			_save_slots_menu.close_menu()
		else:
			_save_slots_menu.visible = false


func open_ui_showcase() -> void:
	_init_overlays()
	if _ui_showcase_overlay != null:
		_ui_showcase_overlay.visible = true
		var panel := _ui_showcase_overlay.get_node_or_null("UIShowcasePanel")
		if panel != null and panel.has_method("on_opened"):
			panel.on_opened()


func close_ui_showcase() -> void:
	if _ui_showcase_overlay != null:
		_ui_showcase_overlay.visible = false


func register_game_state_handlers(collector: Callable, restorer: Callable) -> void:
	_save_collector_cb = collector
	_save_restorer_cb = restorer
	if not _pending_load_slot_id.is_empty():
		var slot_to_apply := _pending_load_slot_id
		_pending_load_slot_id = ""
		var payload := save_service.load_slot(slot_to_apply)
		var data: Dictionary = payload.get("data", {})
		if _save_restorer_cb.is_valid():
			_save_restorer_cb.call(data)
		save_data_loaded.emit(slot_to_apply, data)


func unregister_game_state_handlers() -> void:
	_save_collector_cb = Callable()
	_save_restorer_cb = Callable()


func has_any_save() -> bool:
	return save_service.has_any_save()


func save_game(slot_id: String, note: String = "", capture_thumbnail: bool = true) -> bool:
	var out_payload := {
		"meta": {},
		"data": {},
	}
	if _save_collector_cb.is_valid():
		var collected: Variant = _save_collector_cb.call()
		if collected is Dictionary:
			out_payload["data"] = collected
	save_data_requested.emit(slot_id, out_payload)

	var current := get_tree().current_scene
	var scene_path := current.scene_file_path if current != null else (config.first_gameplay_scene if config != null else "")
	var active_preset := get_active_preset()
	var meta: Dictionary = out_payload.get("meta", {}).duplicate(true)
	meta["slot_id"] = slot_id
	meta["note"] = note
	meta["scene_path"] = meta.get("scene_path", scene_path)
	meta["preset_id"] = String(active_preset.preset_id) if active_preset != null else "casual"

	var thumb: Image = null
	if capture_thumbnail and DisplayServer.get_name() != "headless":
		var was_paused := _is_paused
		if _pause_menu != null and was_paused:
			_pause_menu.visible = false
		if _save_slots_menu != null:
			_save_slots_menu.visible = false
		await RenderingServer.frame_post_draw
		var vp_img := get_viewport().get_texture().get_image()
		if vp_img != null and not vp_img.is_empty():
			vp_img.resize(320, 180, Image.INTERPOLATE_BILINEAR)
			thumb = vp_img
		if _pause_menu != null and was_paused:
			_pause_menu.visible = true
		if _save_slots_menu != null:
			_save_slots_menu.visible = true

	return save_service.save_slot(slot_id, meta, out_payload.get("data", {}), thumb)


func load_game(slot_id: String) -> bool:
	var payload := save_service.load_slot(slot_id)
	if payload.is_empty():
		play_ui_sfx(&"error")
		return false
	var meta: Dictionary = payload.get("meta", {})
	var data: Dictionary = payload.get("data", {})
	var saved_preset := str(meta.get("preset_id", ""))
	if not saved_preset.is_empty() and theme_service.get_preset(StringName(saved_preset)) != null:
		apply_preset(StringName(saved_preset))

	var target_scene := str(meta.get("scene_path", ""))
	if target_scene.is_empty():
		target_scene = config.first_gameplay_scene if config != null else "res://demo/demo_game.tscn"

	var current := get_tree().current_scene
	if current != null and current.scene_file_path == target_scene and _save_restorer_cb.is_valid():
		close_save_slots()
		set_paused(false)
		if config != null and config.stop_menu_bgm_on_gameplay:
			stop_bgm(config.menu_bgm_fade_sec)
		_save_restorer_cb.call(data)
		save_data_loaded.emit(slot_id, data)
		return true

	_pending_load_slot_id = slot_id
	close_save_slots()
	await change_scene(target_scene, &"", true)
	if not _pending_load_slot_id.is_empty():
		_pending_load_slot_id = ""
		if _save_restorer_cb.is_valid():
			_save_restorer_cb.call(data)
		save_data_loaded.emit(slot_id, data)
	return true


func delete_save(slot_id: String) -> bool:
	return save_service.delete_slot(slot_id)


# --- Internal Initialization ---

func _init_services() -> void:
	theme_service = ThemeService.new()
	theme_service.name = "ThemeService"
	add_child(theme_service)
	theme_service.preset_changed.connect(func(p: MenuPreset) -> void: preset_changed.emit(p))

	ui_audio_service = UIAudioService.new()
	ui_audio_service.name = "UIAudioService"
	add_child(ui_audio_service)

	settings_service = SettingsService.new()
	settings_service.name = "SettingsService"
	add_child(settings_service)
	settings_service.settings_changed.connect(_on_settings_changed)

	save_service = SaveService.new()
	save_service.name = "SaveService"
	add_child(save_service)

	localization_service = LocalizationService.new()
	localization_service.name = "LocalizationService"
	add_child(localization_service)
	localization_service.locale_changed.connect(func(loc: String, rtl: bool) -> void: locale_changed.emit(loc, rtl))

	responsive_input_service = ResponsiveInputService.new()
	responsive_input_service.name = "ResponsiveInputService"
	add_child(responsive_input_service)
	responsive_input_service.input_device_changed.connect(func(dev: int) -> void: input_device_changed.emit(dev))
	responsive_input_service.orientation_changed.connect(func(portrait: bool) -> void: orientation_changed.emit(portrait))

	scene_service = SceneService.new()
	scene_service.name = "SceneService"
	add_child(scene_service)
	scene_service.scene_transition_started.connect(func(s: String, t: StringName) -> void: scene_transition_started.emit(s, t))
	scene_service.scene_transition_completed.connect(func(s: String) -> void: scene_transition_completed.emit(s))


func _load_configuration() -> void:
	if ResourceLoader.exists(USER_CONFIG_OVERRIDE_PATH):
		config = ResourceLoader.load(USER_CONFIG_OVERRIDE_PATH) as MenuConfig
	elif ResourceLoader.exists(DEFAULT_CONFIG_PATH):
		config = ResourceLoader.load(DEFAULT_CONFIG_PATH) as MenuConfig
	if config == null:
		config = MenuConfig.new()
		config.presets = _discover_presets()
	elif config.presets.is_empty():
		config.presets = _discover_presets()

	if config.presets.is_empty():
		var fallback := MenuPreset.new()
		fallback.preset_id = &"casual"
		fallback.title_translation_key = "THEME_CASUAL"
		config.presets.append(fallback)

	theme_service.register_presets(config.presets)


func _discover_presets() -> Array[MenuPreset]:
	var found: Array[MenuPreset] = []
	var order := ["storybook", "horror", "fantasy", "action", "casual"]
	for pid in order:
		var path := "%s/%s/%s_preset.tres" % [PRESETS_DIR, pid, pid]
		if ResourceLoader.exists(path):
			var p := ResourceLoader.load(path) as MenuPreset
			if p != null:
				found.append(p)
	return found


func _apply_initial_state() -> void:
	localization_service.ensure_translations_loaded()
	settings_service.load_settings(true)

	var saved_locale := str(settings_service.get_value("general", "locale", "en"))
	localization_service.set_locale(saved_locale)

	var sim_mobile := bool(settings_service.get_value("input", "simulate_mobile_hud", false))
	responsive_input_service.set_simulate_mobile(sim_mobile)
	var saved_orient := clampi(int(settings_service.get_value("display", "orientation", 0)), 0, 1)
	responsive_input_service.set_orientation_preference(saved_orient)

	var saved_preset := StringName(str(settings_service.get_value("general", "active_preset", String(config.default_preset_id))))
	var play_initial_bgm := DisplayServer.get_name() != "headless"
	if not apply_preset(saved_preset, false, play_initial_bgm):
		if not config.presets.is_empty():
			apply_preset(config.presets[0].preset_id, false, play_initial_bgm)


func _init_overlays() -> void:
	if _transition_overlay == null and ResourceLoader.exists(TRANSITION_OVERLAY_PATH):
		var sc := ResourceLoader.load(TRANSITION_OVERLAY_PATH) as PackedScene
		if sc != null:
			_transition_overlay = sc.instantiate() as CanvasLayer
			add_child(_transition_overlay)

	if _loading_screen == null and ResourceLoader.exists(LOADING_SCREEN_PATH):
		var sc := ResourceLoader.load(LOADING_SCREEN_PATH) as PackedScene
		if sc != null:
			_loading_screen = sc.instantiate() as CanvasLayer
			_loading_screen.visible = false
			add_child(_loading_screen)

	scene_service.configure_overlays(_transition_overlay, _loading_screen, config.min_loading_time_sec if config != null else 0.65)

	if _pause_menu == null and ResourceLoader.exists(PAUSE_MENU_PATH):
		var sc := ResourceLoader.load(PAUSE_MENU_PATH) as PackedScene
		if sc != null:
			_pause_menu = sc.instantiate() as CanvasLayer
			_pause_menu.visible = false
			add_child(_pause_menu)

	if _settings_menu == null and ResourceLoader.exists(SETTINGS_MENU_PATH):
		var sc := ResourceLoader.load(SETTINGS_MENU_PATH) as PackedScene
		if sc != null:
			_settings_menu = sc.instantiate() as CanvasLayer
			_settings_menu.visible = false
			add_child(_settings_menu)

	if _save_slots_menu == null and ResourceLoader.exists(SAVE_SLOTS_MENU_PATH):
		var sc := ResourceLoader.load(SAVE_SLOTS_MENU_PATH) as PackedScene
		if sc != null:
			_save_slots_menu = sc.instantiate() as CanvasLayer
			_save_slots_menu.visible = false
			add_child(_save_slots_menu)

	if _ui_showcase_overlay == null and ResourceLoader.exists(UI_SHOWCASE_PATH):
		var sc := ResourceLoader.load(UI_SHOWCASE_PATH) as PackedScene
		if sc != null:
			var node := sc.instantiate()
			if node is CanvasLayer:
				_ui_showcase_overlay = node as CanvasLayer
			else:
				_ui_showcase_overlay = CanvasLayer.new()
				_ui_showcase_overlay.layer = 98
				_ui_showcase_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
				node.name = "UIShowcasePanel"
				_ui_showcase_overlay.add_child(node)
			_ui_showcase_overlay.visible = false
			add_child(_ui_showcase_overlay)


func _on_settings_changed(section: String, key: String, value: Variant) -> void:
	if section == "input" and key == "simulate_mobile_hud":
		responsive_input_service.set_simulate_mobile(bool(value))


func _ensure_audio_buses() -> void:
	var required := [&"Music", &"UI_SFX", &"SFX"]
	for bus_name in required:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, String(bus_name))
			AudioServer.set_bus_send(idx, &"Master")


func _ensure_input_actions() -> void:
	_ensure_key_action(&"mm_pause", [KEY_ESCAPE])
	_ensure_key_action(&"move_left", [KEY_A, KEY_LEFT])
	_ensure_key_action(&"move_right", [KEY_D, KEY_RIGHT])
	_ensure_key_action(&"move_up", [KEY_W, KEY_UP])
	_ensure_key_action(&"move_down", [KEY_S, KEY_DOWN])
	_ensure_key_action(&"action_primary", [KEY_SPACE])


func _ensure_key_action(action: StringName, keys: Array[Key]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)
	if InputMap.action_get_events(action).is_empty():
		for k in keys:
			var ev := InputEventKey.new()
			ev.keycode = k
			InputMap.action_add_event(action, ev)
