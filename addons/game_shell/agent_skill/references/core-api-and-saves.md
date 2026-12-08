# Core API, Settings & Save System Reference

## Public Methods on `GameShell`

| Method | Purpose |
| :--- | :--- |
| `GameShell.apply_preset(preset_id: StringName, persist_setting := true, play_bgm := true) -> bool` | Hot-swap active theme (`&"storybook"`, `&"horror"`, `&"fantasy"`, `&"action"`, `&"casual"`). |
| `GameShell.get_active_preset() -> MenuPreset` | Returns the currently active `MenuPreset` resource. |
| `GameShell.get_available_presets() -> Array[MenuPreset]` | Lists all registered presets. |
| `GameShell.get_preset_ids() -> PackedStringArray` | Returns all registered preset IDs. |
| `GameShell.change_scene(target_path: String, transition_id := &"", show_loading_screen := true)` | Async threaded scene switch with transition shader & loading screen. |
| `GameShell.show_main_menu(transition_id := &"")` | Navigates back to `MenuConfig.main_menu_scene` and disables pause menu. |
| `GameShell.start_new_game(gameplay_scene := "")` | Starts gameplay (`MenuConfig.first_gameplay_scene` by default). |
| `GameShell.continue_latest_save() -> bool` | Loads the most recent save slot. |
| `GameShell.set_pause_enabled(enabled: bool)` | Enables/disables `mm_pause` input handling (enable inside gameplay scenes). |
| `GameShell.set_paused(paused: bool)` / `GameShell.toggle_pause()` | Toggles `get_tree().paused` and blurred `PauseMenu`. |
| `GameShell.open_settings()` / `GameShell.close_settings()` | Opens/closes the tabbed `SettingsMenu`. |
| `GameShell.open_save_slots(mode := "LOAD")` / `GameShell.close_save_slots()` | Opens Save/Load slot picker (`"SAVE"` or `"LOAD"`). |
| `GameShell.open_ui_showcase()` / `GameShell.close_ui_showcase()` | Opens interactive UI component gallery. |
| `GameShell.register_game_state_handlers(collector: Callable, restorer: Callable)` | Connects gameplay scene serialization without coupling game nodes to menu UI. |
| `GameShell.save_game(slot_id: String, note := "", capture_thumbnail := true) -> bool` | Captures game state + viewport thumbnail and writes slot atomically. |
| `GameShell.load_game(slot_id: String) -> bool` | Loads slot, restores theme preset & scene, and invokes registered restorer. |
| `GameShell.delete_save(slot_id: String) -> bool` | Deletes slot JSON + thumbnail. |
| `GameShell.has_any_save() -> bool` | Checks if any valid save slot exists. |
| `GameShell.set_language(locale_code: String, persist_setting := true)` | Sets active locale (`"en"`, `"ar"`, `"es"`, `"ja"`) and auto-mirrors RTL. |
| `GameShell.set_screen_orientation(mode: String, persist_setting := true)` | Switches between `"landscape"` (`1920×1080`) and `"portrait"` (`720×1280`) and resizes/reflows UI. |
| `GameShell.toggle_screen_orientation(persist_setting := true)` / `is_portrait()` | Toggles or queries active Portrait (`9:16`) layout state. |
| `GameShell.play_ui_sfx(event_id: StringName)` | Plays a themed UI SFX (`&"hover"`, `&"click"`, `&"back"`, `&"error"`, etc.). |
| `GameShell.stop_bgm(fade_sec := 0.35)` / `GameShell.crossfade_bgm(stream: AudioStream, fade_sec := 0.5)` | Fades out active menu BGM or crossfades smoothly into a level `AudioStream` on the `Music` bus. |
| `GameShell.restart_current_scene(transition_id := &"fade", show_loading_screen := false)` | Unpauses and cleanly reloads `get_tree().current_scene` through `SceneService`. |

## Signals on `GameShell`

- `preset_changed(preset: MenuPreset)`
- `locale_changed(locale: String, is_rtl: bool)`
- `input_device_changed(device: int)`
- `orientation_changed(is_portrait: bool)`
- `pause_toggled(is_paused: bool)`
- `save_data_requested(slot_id: String, out_payload: Dictionary)`
- `save_data_loaded(slot_id: String, data: Dictionary)`
- `scene_transition_started(target_scene: String, transition_id: StringName)`
- `scene_transition_completed(target_scene: String)`

## Decoupled Host Game Integration Pattern

```gdscript
extends Node2D

func _ready() -> void:
	GameShell.set_pause_enabled(true)
	GameShell.register_game_state_handlers(_collect_save_data, _apply_save_data)

func _exit_tree() -> void:
	GameShell.unregister_game_state_handlers()
	GameShell.set_pause_enabled(false)

func _collect_save_data() -> Dictionary:
	return {
		"player_pos": {"x": $Player.position.x, "y": $Player.position.y},
		"score": score,
		"health": health,
	}

func _apply_save_data(data: Dictionary) -> void:
	var pos: Dictionary = data.get("player_pos", {})
	$Player.position = Vector2(float(pos.get("x", 0.0)), float(pos.get("y", 0.0)))
	score = int(data.get("score", 0))
	health = float(data.get("health", 100.0))
```

## Custom `SaveProvider` Replacement

Subclass `SaveProvider` (`addons/game_shell/services/save_provider.gd`) and swap it at startup:

```gdscript
GameShell.save_service.set_provider(MyCloudOrEncryptedSaveProvider.new())
```

## `SettingsService` Sections (`user://settings.cfg`)

- `audio`: `master_volume`, `music_volume`, `ui_sfx_volume`, `sfx_volume`, `master_mute`, `music_mute`, `ui_sfx_mute`, `sfx_mute`
- `display`: `orientation`, `window_mode`, `resolution_index`, `portrait_resolution_index`, `vsync`, `max_fps`, `ui_scale`
- `input`: `vibration_enabled`, `touch_joystick_mode`, `touch_joystick_opacity`, `touch_joystick_scale`, `touch_deadzone`, `simulate_mobile_hud`
- `general`: `locale`, `active_preset`, `reduce_motion`
- `bindings`: `<action>_key`, `<action>_joy`

## Zero-Code Inspector Options on `MenuConfig` (`res://menu_config.tres` or `default_menu_config.tres`)

GameShell checks `res://menu_config.tres` first (for non-destructive addon updates) before falling back to `res://addons/game_shell/resources/default_menu_config.tres`:

- **Main Menu Layout & Branding**: `main_menu_layout` (`0` Split Left/Right, `1` Split Buttons Left/Title Right, `2` Centered Stack, `3` Left Docked Stack, `4` Right Docked Stack), `main_menu_vertical_align` (`0` Top, `1` Center, `2` Bottom), `main_menu_offset`, `main_menu_panel_width`, `show_main_menu_title_card`, `show_title_card_backdrop`, `main_menu_logo_texture`, `main_menu_logo_max_size`, `hide_text_title_when_logo_set`
- **Menu Buttons & Visibility**: `show_main_menu_demo_bar`, `show_ui_showcase_button`, `show_save_load_buttons`, `show_quit_button`, `show_pause_restart_button`, `custom_menu_buttons` (`Array[MenuCustomButton]`)
- **Pause Menu Layout**: `pause_menu_alignment` (`0` Left, `1` Center, `2` Right), `pause_menu_offset`
- **Audio & Music Handoff**: `stop_menu_bgm_on_gameplay`, `menu_bgm_fade_sec`
- **Settings Menu Tabs & Options**: `show_audio_tab`, `show_display_tab`, `show_theme_selector_in_settings`, `show_orientation_in_settings`, `show_controls_tab`, `show_mobile_touch_settings`, `show_language_tab`, `extra_rebindable_actions` (`PackedStringArray`, e.g. `"jump"` or `"attack:Primary Attack"`)
- **Saves & Localization**: `max_save_slots`, `supported_locales` (filters language dropdowns in `MainMenu` and `SettingsMenu` automatically)
