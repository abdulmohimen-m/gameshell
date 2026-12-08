class_name MenuCustomButton
extends Resource
## Zero-code custom button entry configured inside MenuConfig (default_menu_config.tres).
## Lets you add Credits, Level Select, Discord, or Steam Wishlist buttons in the Godot Inspector.

@export var text: String = "Credits"
@export_enum("PrimaryButton", "SecondaryButton", "DangerButton") var button_style: String = "SecondaryButton"
@export_file("*.tscn") var target_scene: String = ""
@export_enum("Preset Default", "fade", "bubble_iris", "page_curl", "horror_static", "arcane_wipe", "diagonal_slash") var transition_style: String = "fade"
@export var show_loading_screen: bool = false
@export var external_url: String = ""
@export var show_on_main_menu: bool = true
@export var show_on_pause_menu: bool = false
@export_enum("click", "back", "tab_switch", "error", "silent") var sfx_role: String = "click"
