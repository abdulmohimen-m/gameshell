extends CanvasLayer
## Pause overlay with live screen-space blur shader, resume, optional restart, save/load, showcase, settings,
## custom MenuConfig buttons, and Left/Center/Right visual alignment.

const BLUR_SHADER_PATH := "res://addons/game_shell/shaders/pause_blur.gdshader"

var _root: Control
var _blur_mat: ShaderMaterial
var _align_margin: MarginContainer
var _panel: PanelContainer
var _vbox: VBoxContainer
var _resume_btn: Button
var _restart_btn: Button
var _save_btn: Button
var _load_btn: Button
var _showcase_btn: Button
var _settings_btn: Button
var _quit_btn: Button
var _buttons: Array[Button] = []
var _custom_buttons: Array[Button] = []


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

	_align_margin = MarginContainer.new()
	_align_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_align_margin)

	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"ModalPanel"
	_panel.custom_minimum_size = Vector2(460, 0)
	_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_align_margin.add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	_vbox = vbox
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

	_restart_btn = _make_btn("MENU_RESTART", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.restart_current_scene(&"fade", false)
	)
	_restart_btn.visible = false
	vbox.add_child(_restart_btn)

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

	_settings_btn = _make_btn("MENU_SETTINGS", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.open_settings()
	)
	vbox.add_child(_settings_btn)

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


func _rebuild_custom_buttons(cfg: MenuConfig) -> void:
	for cb in _custom_buttons:
		_buttons.erase(cb)
		if is_instance_valid(cb):
			if cb.get_parent() != null:
				cb.get_parent().remove_child(cb)
			cb.queue_free()
	_custom_buttons.clear()
	if _vbox == null or cfg == null:
		return

	var insert_idx := _settings_btn.get_index() if (_settings_btn != null and _settings_btn.get_parent() == _vbox) else _vbox.get_child_count()
	for entry in cfg.custom_menu_buttons:
		if entry == null or not entry.show_on_pause_menu:
			continue
		var style_var := StringName(entry.button_style if not entry.button_style.is_empty() else "SecondaryButton")
		var target_sc := entry.target_scene
		var ext_url := entry.external_url
		var trans_str := entry.transition_style
		var show_load := entry.show_loading_screen
		var btn := _make_btn(entry.text, style_var, func() -> void:
			if not ext_url.is_empty():
				OS.shell_open(ext_url)
			elif not target_sc.is_empty():
				var mgr := get_node_or_null("/root/GameShell")
				var tid: StringName = &"" if (trans_str == "Preset Default" or trans_str.is_empty()) else StringName(trans_str)
				if mgr != null:
					mgr.change_scene(target_sc, tid, show_load)
		)
		if entry.sfx_role == "silent":
			btn.set_meta(&"mm_silent", true)
		elif not entry.sfx_role.is_empty() and entry.sfx_role != "click":
			btn.set_meta(&"mm_sfx_role", entry.sfx_role)
		_vbox.add_child(btn)
		_vbox.move_child(btn, insert_idx)
		insert_idx += 1
		_custom_buttons.append(btn)


func _apply_layout_alignment(portrait: bool) -> void:
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var align_mode: int = cfg.pause_menu_alignment if cfg != null else 1
	var offset: Vector2 = cfg.pause_menu_offset if cfg != null else Vector2.ZERO
	if _panel != null:
		if portrait or align_mode == 1:
			_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		elif align_mode == 0:
			_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		else:
			_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
		_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _align_margin != null:
		var side_pad := 0 if (portrait or align_mode == 1) else 72
		var ox := 0 if portrait else roundi(offset.x)
		var oy := 0 if portrait else roundi(offset.y)
		_align_margin.add_theme_constant_override("margin_left", side_pad + ox)
		_align_margin.add_theme_constant_override("margin_right", side_pad - ox)
		_align_margin.add_theme_constant_override("margin_top", oy)
		_align_margin.add_theme_constant_override("margin_bottom", -oy)


func refresh_config_visibility() -> void:
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var show_saves := cfg == null or cfg.show_save_load_buttons
	if _restart_btn != null:
		_restart_btn.visible = cfg != null and cfg.show_pause_restart_button
	if _save_btn != null:
		_save_btn.visible = show_saves
	if _load_btn != null:
		_load_btn.visible = show_saves
	if _showcase_btn != null:
		_showcase_btn.visible = cfg == null or cfg.show_ui_showcase_button
	if _quit_btn != null:
		_quit_btn.visible = not OS.has_feature("web") and (cfg == null or cfg.show_quit_button)
	_rebuild_custom_buttons(cfg)
	_apply_layout_alignment(mm.is_portrait() if mm != null else false)


func _on_preset_changed(preset: MenuPreset) -> void:
	if _blur_mat != null and preset != null:
		_blur_mat.set_shader_parameter("tint_color", preset.pause_tint_color)
	if _panel != null:
		var mm := get_node_or_null("/root/GameShell")
		var portrait: bool = mm != null and mm.is_portrait()
		var base_w := preset.pause_modal_width if preset != null else 460.0
		_panel.custom_minimum_size = Vector2(500.0 if portrait else base_w, 0)
		_apply_layout_alignment(portrait)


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
	_apply_layout_alignment(portrait)
	for b in _buttons:
		if is_instance_valid(b):
			b.custom_minimum_size = Vector2(0, 58 if portrait else 56)
			if portrait:
				b.add_theme_font_size_override("font_size", 26)
			else:
				b.remove_theme_font_size_override("font_size")
