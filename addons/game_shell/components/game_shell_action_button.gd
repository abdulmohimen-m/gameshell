@tool
class_name GameShellActionButton
extends Button
## Zero-code visual Button node for Godot's 2D Viewport.
## Drag anywhere in a custom .tscn scene and choose what clicking it does from the Inspector dropdown.

enum Action {
	START_NEW_GAME = 0,
	CONTINUE_LATEST_SAVE = 1,
	OPEN_LOAD_SLOTS = 2,
	OPEN_SAVE_SLOTS = 3,
	OPEN_SETTINGS = 4,
	CHANGE_SCENE = 5,
	RETURN_TO_MAIN_MENU = 6,
	RESUME_GAME = 7,
	TOGGLE_PAUSE = 8,
	RESTART_CURRENT_SCENE = 9,
	OPEN_EXTERNAL_URL = 10,
	OPEN_UI_SHOWCASE = 11,
	QUIT_GAME = 12,
}

@export var action: Action = Action.START_NEW_GAME:
	set(v):
		action = v
		if not Engine.is_editor_hint() and is_inside_tree():
			_refresh_availability()

@export_enum("PrimaryButton", "SecondaryButton", "DangerButton", "IconButton") var button_style: String = "SecondaryButton":
	set(v):
		button_style = v
		theme_type_variation = StringName(v)

@export_file("*.tscn") var target_scene: String = ""
@export_enum("Preset Default", "fade", "bubble_iris", "page_curl", "horror_static", "arcane_wipe", "diagonal_slash") var transition_style: String = "Preset Default"
@export var show_loading_screen: bool = true
@export var external_url: String = ""

@export_enum("Auto", "click", "back", "tab_switch", "error", "Silent") var sfx_role: String = "Auto":
	set(v):
		sfx_role = v
		if not Engine.is_editor_hint():
			_apply_sfx_metadata()

@export var auto_hide_when_unavailable: bool = true


func _ready() -> void:
	theme_type_variation = StringName(button_style)
	if Engine.is_editor_hint():
		return
	_apply_sfx_metadata()
	pressed.connect(_on_action_pressed)
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.save_service != null:
		mm.save_service.slots_updated.connect(_refresh_availability)
	_refresh_availability()


func _apply_sfx_metadata() -> void:
	if sfx_role == "Silent":
		set_meta(&"mm_silent", true)
		if has_meta(&"mm_sfx_role"):
			remove_meta(&"mm_sfx_role")
	else:
		if has_meta(&"mm_silent"):
			remove_meta(&"mm_silent")
		if sfx_role == "Auto":
			if action == Action.QUIT_GAME:
				set_meta(&"mm_sfx_role", "back")
			elif has_meta(&"mm_sfx_role"):
				remove_meta(&"mm_sfx_role")
		else:
			set_meta(&"mm_sfx_role", sfx_role)


func _refresh_availability() -> void:
	if not auto_hide_when_unavailable:
		return
	var mm := get_node_or_null("/root/GameShell")
	if action == Action.QUIT_GAME and OS.has_feature("web"):
		visible = false
	elif action == Action.CONTINUE_LATEST_SAVE and mm != null:
		var has_save: bool = mm.has_any_save()
		disabled = not has_save
		visible = has_save


func _resolve_transition_id() -> StringName:
	if transition_style == "Preset Default" or transition_style.is_empty():
		return &""
	return StringName(transition_style)


func _on_action_pressed() -> void:
	var mm := get_node_or_null("/root/GameShell")
	match action:
		Action.START_NEW_GAME:
			if mm != null:
				mm.start_new_game(target_scene)
		Action.CONTINUE_LATEST_SAVE:
			if mm != null:
				mm.continue_latest_save()
		Action.OPEN_LOAD_SLOTS:
			if mm != null:
				mm.open_save_slots("LOAD")
		Action.OPEN_SAVE_SLOTS:
			if mm != null:
				mm.open_save_slots("SAVE")
		Action.OPEN_SETTINGS:
			if mm != null:
				mm.open_settings()
		Action.CHANGE_SCENE:
			if mm != null and not target_scene.is_empty():
				mm.change_scene(target_scene, _resolve_transition_id(), show_loading_screen)
		Action.RETURN_TO_MAIN_MENU:
			if mm != null:
				get_tree().paused = false
				mm.show_main_menu(_resolve_transition_id())
		Action.RESUME_GAME:
			if mm != null:
				mm.set_paused(false)
			else:
				get_tree().paused = false
		Action.TOGGLE_PAUSE:
			if mm != null:
				mm.toggle_pause()
		Action.RESTART_CURRENT_SCENE:
			get_tree().paused = false
			if mm != null:
				mm.restart_current_scene(_resolve_transition_id(), show_loading_screen)
			elif get_tree().current_scene != null:
				get_tree().reload_current_scene()
		Action.OPEN_EXTERNAL_URL:
			if not external_url.is_empty():
				OS.shell_open(external_url)
		Action.OPEN_UI_SHOWCASE:
			if mm != null:
				mm.open_ui_showcase()
		Action.QUIT_GAME:
			get_tree().quit()
