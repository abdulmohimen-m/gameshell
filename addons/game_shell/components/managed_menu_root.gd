class_name ManagedMenuRoot
extends Control
## Drop-in root Control for custom visual .tscn menus, credits screens, HUDs, or Game Over popups.
## Automatically wires GameShell's active theme, 10 UI sound effects, Arabic RTL mirroring, and gamepad focus with zero code.

@export_enum("Leave Unchanged:0", "Disable Pause (Title / Cutscene / Game Over):1", "Enable Pause (Gameplay HUD):2") var pause_behavior: int = 0
@export var initial_focus_node: NodePath
@export var pause_tree_when_visible: bool = false
@export var silence_ui_sfx: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS if pause_tree_when_visible else process_mode
	if silence_ui_sfx:
		set_meta(&"mm_silent", true)
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(self)
	visibility_changed.connect(_on_visibility_changed)
	if is_visible_in_tree():
		_apply_active_behavior()


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.unregister_managed_root(self)


func _on_visibility_changed() -> void:
	if not is_inside_tree():
		return
	if is_visible_in_tree():
		_apply_active_behavior()
	elif pause_tree_when_visible:
		get_tree().paused = false


func _apply_active_behavior() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		if pause_behavior == 1:
			mm.set_pause_enabled(false)
		elif pause_behavior == 2:
			mm.set_pause_enabled(true)
	if pause_tree_when_visible:
		get_tree().paused = true
	if not initial_focus_node.is_empty():
		var target := get_node_or_null(initial_focus_node) as Control
		if target != null and target.is_visible_in_tree():
			if mm != null and mm.responsive_input_service != null:
				mm.responsive_input_service.ensure_focus(target)
			else:
				target.call_deferred("grab_focus")
