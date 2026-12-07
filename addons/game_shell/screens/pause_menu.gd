extends CanvasLayer
## Pause overlay with live screen-space blur shader, resume, save/load, showcase, settings, and main menu actions.

const BLUR_SHADER_PATH := "res://addons/game_shell/shaders/pause_blur.gdshader"

var _root: Control
var _blur_mat: ShaderMaterial
var _panel: PanelContainer
var _resume_btn: Button
var _save_btn: Button
var _load_btn: Button
var _showcase_btn: Button
var _quit_btn: Button
var _buttons: Array[Button] = []


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(_root)
		mm.preset_changed.connect(_on_preset_changed)
		mm.orientation_changed.connect(_on_orientation_changed)
		_on_preset_changed(mm.get_active_preset())
		_on_orientation_changed(mm.is_portrait())


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and is_instance_valid(_root):
		mm.unregister_managed_root(_root)


func open_pause() -> void:
	refresh_config_visibility()
	visible = true
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.responsive_input_service != null:
		mm.responsive_input_service.ensure_focus(_resume_btn)


func close_pause() -> void:
	visible = false


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "PauseRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var blur := ColorRect.new()
	blur.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sh := ResourceLoader.load(BLUR_SHADER_PATH) as Shader
	if sh != null:
		var mat := ShaderMaterial.new()
		mat.shader = sh
		_blur_mat = mat
		blur.material = mat
	else:
		blur.color = Color(0.02, 0.03, 0.06, 0.72)
	_root.add_child(blur)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"ModalPanel"
	_panel.custom_minimum_size = Vector2(460, 0)
	center.add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "MENU_PAUSE"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	_resume_btn = _make_btn("MENU_RESUME", &"PrimaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.set_paused(false)
	)
	vbox.add_child(_resume_btn)

	_save_btn = _make_btn("MENU_SAVE_GAME", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.open_save_slots("SAVE")
	)
	vbox.add_child(_save_btn)

	_load_btn = _make_btn("MENU_LOAD", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.open_save_slots("LOAD")
	)
	vbox.add_child(_load_btn)

	_showcase_btn = _make_btn("MENU_SHOWCASE", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.open_ui_showcase()
	)
	vbox.add_child(_showcase_btn)

	vbox.add_child(_make_btn("MENU_SETTINGS", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.open_settings()
	))

	vbox.add_child(_make_btn("MENU_MAIN_MENU", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.show_main_menu()
	))

	if not OS.has_feature("web"):
		_quit_btn = _make_btn("MENU_QUIT", &"DangerButton", func() -> void:
			get_tree().quit()
		)
		_quit_btn.set_meta(&"mm_sfx_role", "back")
		vbox.add_child(_quit_btn)

	refresh_config_visibility()


func refresh_config_visibility() -> void:
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var show_saves := cfg == null or cfg.show_save_load_buttons
	if _save_btn != null:
		_save_btn.visible = show_saves
	if _load_btn != null:
		_load_btn.visible = show_saves
	if _showcase_btn != null:
		_showcase_btn.visible = cfg == null or cfg.show_ui_showcase_button
	if _quit_btn != null:
		_quit_btn.visible = not OS.has_feature("web") and (cfg == null or cfg.show_quit_button)


func _on_preset_changed(preset: MenuPreset) -> void:
	if _blur_mat != null and preset != null:
		_blur_mat.set_shader_parameter("tint_color", preset.pause_tint_color)
	if _panel != null:
		var mm := get_node_or_null("/root/GameShell")
		var portrait: bool = mm != null and mm.is_portrait()
		var base_w := preset.pause_modal_width if preset != null else 460.0
		_panel.custom_minimum_size = Vector2(500.0 if portrait else base_w, 0)


func _make_btn(key: String, variation: StringName, cb: Callable) -> Button:
	var b := Button.new()
	b.text = key
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(0, 56)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	_buttons.append(b)
	return b


func _on_orientation_changed(portrait: bool) -> void:
	var mm := get_node_or_null("/root/GameShell")
	var active: MenuPreset = mm.get_active_preset() if mm != null else null
	var base_w := active.pause_modal_width if active != null else 460.0
	if _panel != null:
		_panel.custom_minimum_size = Vector2(500.0 if portrait else base_w, 0)
	for b in _buttons:
		if is_instance_valid(b):
			b.custom_minimum_size = Vector2(0, 58 if portrait else 56)
			if portrait:
				b.add_theme_font_size_override("font_size", 26)
			else:
				b.remove_theme_font_size_override("font_size")
