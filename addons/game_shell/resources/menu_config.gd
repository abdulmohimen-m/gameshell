class_name MenuConfig
extends Resource
## Global configuration resource for GameShell.
## Open default_menu_config.tres in the Godot Inspector to configure scenes, buttons, and tabs with zero code.

@export_group("Scenes & Boot")
@export var default_preset_id: StringName = &"storybook"
@export var presets: Array[MenuPreset] = []
@export_file("*.tscn") var first_gameplay_scene: String = ""
@export_file("*.tscn") var main_menu_scene: String = "res://addons/game_shell/screens/main_menu.tscn"
@export var splash_enabled: bool = true
@export var splash_skippable: bool = true
@export var splash_slides: Array[Dictionary] = []
@export_range(0.0, 5.0, 0.1) var min_loading_time_sec: float = 0.65

@export_group("Menu Buttons & Visibility")
@export var show_main_menu_demo_bar: bool = true
@export var show_ui_showcase_button: bool = true
@export var show_save_load_buttons: bool = true
@export var show_quit_button: bool = true

@export_group("Settings Menu Tabs & Options")
@export var show_audio_tab: bool = true
@export var show_display_tab: bool = true
@export var show_theme_selector_in_settings: bool = true
@export var show_orientation_in_settings: bool = true
@export var show_controls_tab: bool = true
@export var show_mobile_touch_settings: bool = true
@export var show_language_tab: bool = true

@export_group("Saves & Localization")
@export_range(1, 20, 1) var max_save_slots: int = 6
@export var supported_locales: PackedStringArray = PackedStringArray(["en", "ar", "es", "ja"])
