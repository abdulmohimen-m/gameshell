class_name MenuConfig
extends Resource
## Global configuration resource for GameShell.
## Open default_menu_config.tres (or res://menu_config.tres) in the Godot Inspector to configure
## layout, logos, buttons, audio handoff, key remapping, and tabs with zero code.

@export_group("Scenes & Boot")
@export var default_preset_id: StringName = &"storybook"
@export var presets: Array[MenuPreset] = []
@export_file("*.tscn") var first_gameplay_scene: String = ""
@export_file("*.tscn") var main_menu_scene: String = "res://addons/game_shell/screens/main_menu.tscn"
@export var splash_enabled: bool = true
@export var splash_skippable: bool = true
@export var splash_slides: Array[Dictionary] = []
@export_range(0.0, 5.0, 0.1) var min_loading_time_sec: float = 0.65

@export_group("Main Menu Layout & Branding")
@export_enum("Split (Title Left / Buttons Right):0", "Split (Buttons Left / Title Right):1", "Centered Stack:2", "Left Docked Stack:3", "Right Docked Stack:4") var main_menu_layout: int = 0
@export_enum("Top:0", "Center:1", "Bottom:2") var main_menu_vertical_align: int = 1
@export var main_menu_offset: Vector2 = Vector2.ZERO
@export_range(280.0, 820.0, 2.0) var main_menu_panel_width: float = 446.0
@export var show_main_menu_title_card: bool = true
@export var show_title_card_backdrop: bool = true
@export var main_menu_logo_texture: Texture2D
@export var main_menu_logo_max_size: Vector2 = Vector2(480, 180)
@export var hide_text_title_when_logo_set: bool = false

@export_group("Menu Buttons & Visibility")
@export var show_main_menu_demo_bar: bool = true
@export var show_ui_showcase_button: bool = true
@export var show_save_load_buttons: bool = true
@export var show_quit_button: bool = true
@export var show_pause_restart_button: bool = false
@export var custom_menu_buttons: Array[MenuCustomButton] = []

@export_group("Pause Menu Layout")
@export_enum("Left:0", "Center:1", "Right:2") var pause_menu_alignment: int = 1
@export var pause_menu_offset: Vector2 = Vector2.ZERO

@export_group("Audio & Music Handoff")
@export var stop_menu_bgm_on_gameplay: bool = false
@export_range(0.0, 3.0, 0.05) var menu_bgm_fade_sec: float = 0.5

@export_group("Settings Menu Tabs & Options")
@export var show_audio_tab: bool = true
@export var show_display_tab: bool = true
@export var show_theme_selector_in_settings: bool = true
@export var show_orientation_in_settings: bool = true
@export var show_controls_tab: bool = true
@export var show_mobile_touch_settings: bool = true
@export var show_language_tab: bool = true
@export var extra_rebindable_actions: PackedStringArray = PackedStringArray()

@export_group("Saves & Localization")
@export_range(1, 20, 1) var max_save_slots: int = 6
@export var supported_locales: PackedStringArray = PackedStringArray(["en", "ar", "es", "ja"])
