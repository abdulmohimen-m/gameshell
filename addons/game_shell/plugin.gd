@tool
extends EditorPlugin

const AUTOLOAD_NAME := "GameShell"
const AUTOLOAD_PATH := "res://addons/game_shell/core/game_shell.gd"
const TOOL_MENU_OPEN_GUIDE := "GameShell: Open User Guide"
const TOOL_MENU_SYNC_SKILL := "GameShell: Sync AI Agent Skill"
const LOCAL_GUIDE_CANDIDATES := [
	"res://USER_GUIDE.html",
	"res://docs/USER_GUIDE.html",
]
const ONLINE_GUIDE_URL := "https://abdulmohimen-m.github.io/gameshell/"
const PORTABLE_SKILL_DIR := "res://addons/game_shell/agent_skill"
const WORKSPACE_SKILL_DIR := "res://.agents/skills/godot-game-shell"
const PORTABLE_UI_UPGRADE_DIR := "res://addons/game_shell/agent_skill_ui_upgrade"
const WORKSPACE_UI_UPGRADE_DIR := "res://.agents/skills/ui-upgrade"


func _enter_tree() -> void:
	add_tool_menu_item(TOOL_MENU_OPEN_GUIDE, _on_open_user_guide_pressed)
	add_tool_menu_item(TOOL_MENU_SYNC_SKILL, _on_sync_ai_skill_pressed)


func _exit_tree() -> void:
	remove_tool_menu_item(TOOL_MENU_OPEN_GUIDE)
	remove_tool_menu_item(TOOL_MENU_SYNC_SKILL)


func _enable_plugin() -> void:
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)
	_ensure_audio_buses()
	_ensure_input_actions()


func _disable_plugin() -> void:
	if ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		remove_autoload_singleton(AUTOLOAD_NAME)


func _on_open_user_guide_pressed() -> void:
	for res_candidate in LOCAL_GUIDE_CANDIDATES:
		var abs_path := ProjectSettings.globalize_path(res_candidate)
		if FileAccess.file_exists(abs_path):
			OS.shell_open(abs_path)
			print("GameShell: Opened local User Guide at %s" % abs_path)
			return
	OS.shell_open(ONLINE_GUIDE_URL)
	print("GameShell: Opened online User Guide at %s" % ONLINE_GUIDE_URL)


func _on_sync_ai_skill_pressed() -> void:
	var src_abs := ProjectSettings.globalize_path(PORTABLE_SKILL_DIR)
	var dst_abs := ProjectSettings.globalize_path(WORKSPACE_SKILL_DIR)
	if not DirAccess.dir_exists_absolute(src_abs):
		push_warning("GameShell: Portable skill directory not found at %s" % src_abs)
		return
	var copied := _copy_dir_recursive(src_abs, dst_abs)
	var ui_src_abs := ProjectSettings.globalize_path(PORTABLE_UI_UPGRADE_DIR)
	var ui_dst_abs := ProjectSettings.globalize_path(WORKSPACE_UI_UPGRADE_DIR)
	if DirAccess.dir_exists_absolute(ui_src_abs):
		copied += _copy_dir_recursive(ui_src_abs, ui_dst_abs)
	print("GameShell: Synced %d AI Agent Skill files to %s" % [copied, WORKSPACE_SKILL_DIR])


func _copy_dir_recursive(src_dir: String, dst_dir: String) -> int:
	DirAccess.make_dir_recursive_absolute(dst_dir)
	var count := 0
	var dir := DirAccess.open(src_dir)
	if dir == null:
		return 0
	dir.list_dir_begin()
	var item := dir.get_next()
	while not item.is_empty():
		if item == "." or item == ".." or item == ".gdignore":
			item = dir.get_next()
			continue
		var src_path := src_dir.path_join(item)
		var dst_path := dst_dir.path_join(item)
		if dir.current_is_dir():
			count += _copy_dir_recursive(src_path, dst_path)
		else:
			var err := DirAccess.copy_absolute(src_path, dst_path)
			if err == OK:
				count += 1
		item = dir.get_next()
	dir.list_dir_end()
	return count


func _ensure_audio_buses() -> void:
	var needed := ["Music", "UI_SFX", "SFX"]
	for bus_name in needed:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")


func _ensure_input_actions() -> void:
	if not InputMap.has_action(&"mm_pause"):
		InputMap.add_action(&"mm_pause")
		var esc := InputEventKey.new()
		esc.keycode = KEY_ESCAPE
		InputMap.action_add_event(&"mm_pause", esc)
