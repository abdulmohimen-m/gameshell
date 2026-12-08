extends Control
## Responsive Main Menu with Continue, New Game, Load, UI Showcase, Settings, Live Theme Switcher, Language Bar,
## and zero-code Inspector layout, offset, PNG logo, and custom button support via MenuConfig.

const LANG_OPTIONS := [
	{"code": "en", "label": "English"},
	{"code": "ar", "label": "العربية"},
	{"code": "es", "label": "Español"},
	{"code": "ja", "label": "日本語"},
]

var _continue_btn: Button
var _new_game_btn: Button
var _load_btn: Button
var _showcase_btn: Button
var _settings_btn: Button
var _quit_btn: Button
var _header_panel: PanelContainer
var _preset_desc_label: Label
var _app_title: Label
var _app_sub: Label
var _logo_rect: TextureRect
var _theme_lbl: Label
var _lang_lbl: Label
var _safe: SafeAreaContainer
var _content_offset_margin: MarginContainer
var _preset_buttons: Dictionary = {}
var _action_buttons: Array[Button] = []
var _custom_buttons: Array[Button] = []
var _active_lang_options: Array[Dictionary] = []
var _lang_dropdown: OptionButton
var _orient_btn: Button
var _top_bar: BoxContainer
var _preset_flow: HFlowContainer
var _tools_group: HBoxContainer
var _content_row: BoxContainer
var _hero_vbox: VBoxContainer
var _title_card: PanelContainer
var _menu_panel: PanelContainer
var _btn_stack: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.set_pause_enabled(false)
		mm.register_managed_root(self)
		mm.preset_changed.connect(_on_preset_changed)
		mm.locale_changed.connect(_on_locale_changed)
		mm.orientation_changed.connect(_apply_orientation_layout)
		if mm.save_service != null:
			mm.save_service.slots_updated.connect(_refresh_continue_state)
		var active: MenuPreset = mm.get_active_preset()
		if active != null:
			_on_preset_changed(active)
		refresh_config_visibility()
		_sync_language_dropdown()
		_apply_orientation_layout(mm.is_portrait())
		if DisplayServer.get_name() != "headless" and active != null:
			mm.apply_preset(active.preset_id, false, true)
		var first_focus := _continue_btn if (_continue_btn != null and _continue_btn.visible and not _continue_btn.disabled) else _new_game_btn
		if mm.responsive_input_service != null:
			mm.responsive_input_service.ensure_focus(first_focus)


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.unregister_managed_root(self)


func _build_ui() -> void:
	var bg := MenuBackground.new()
	add_child(bg)

	var safe := SafeAreaContainer.new()
	_safe = safe
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.base_margin_horizontal = 56
	safe.base_margin_vertical = 40
	add_child(safe)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 24)
	safe.add_child(root_vbox)

	# Top Bar: Quick Theme Switcher + Language Dropdown wrapped in a clean header bar
	var header_panel := PanelContainer.new()
	_header_panel = header_panel
	header_panel.theme_type_variation = &"CardPanel"
	root_vbox.add_child(header_panel)

	var header_margin := MarginContainer.new()
	header_margin.add_theme_constant_override("margin_left", 16)
	header_margin.add_theme_constant_override("margin_top", 8)
	header_margin.add_theme_constant_override("margin_right", 16)
	header_margin.add_theme_constant_override("margin_bottom", 8)
	header_panel.add_child(header_margin)

	_top_bar = BoxContainer.new()
	_top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_bar.add_theme_constant_override("separation", 12)
	header_margin.add_child(_top_bar)

	var preset_group := HBoxContainer.new()
	preset_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_group.add_theme_constant_override("separation", 12)
	_top_bar.add_child(preset_group)

	_theme_lbl = Label.new()
	_theme_lbl.text = "MENU_THEME_LABEL"
	_theme_lbl.theme_type_variation = &"MutedLabel"
	_theme_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preset_group.add_child(_theme_lbl)

	_preset_flow = HFlowContainer.new()
	_preset_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_flow.add_theme_constant_override("h_separation", 8)
	_preset_flow.add_theme_constant_override("v_separation", 8)
	preset_group.add_child(_preset_flow)

	var mm := get_node_or_null("/root/GameShell")
	var presets: Array[MenuPreset] = mm.get_available_presets() if mm != null else []
	for p in presets:
		var pb := Button.new()
		pb.text = p.title_translation_key
		pb.toggle_mode = true
		pb.theme_type_variation = &"PresetPillButton"
		pb.custom_minimum_size = Vector2(130, 40)
		var pid := p.preset_id
		pb.pressed.connect(func() -> void:
			var mgr := get_node_or_null("/root/GameShell")
			if mgr != null:
				mgr.apply_preset(pid, true, true)
		)
		_preset_flow.add_child(pb)
		_preset_buttons[pid] = pb

	_tools_group = HBoxContainer.new()
	_tools_group.alignment = BoxContainer.ALIGNMENT_CENTER
	_tools_group.add_theme_constant_override("separation", 12)
	_top_bar.add_child(_tools_group)

	var lang_lbl := Label.new()
	_lang_lbl = lang_lbl
	lang_lbl.text = "MENU_LANGUAGE_LABEL"
	lang_lbl.theme_type_variation = &"MutedLabel"
	lang_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tools_group.add_child(lang_lbl)

	_lang_dropdown = OptionButton.new()
	_lang_dropdown.custom_minimum_size = Vector2(184, 46)
	_rebuild_language_options()
	_lang_dropdown.item_selected.connect(_on_lang_selected)
	_tools_group.add_child(_lang_dropdown)

	_orient_btn = Button.new()
	_orient_btn.text = "MENU_ORIENT_PORTRAIT"
	_orient_btn.theme_type_variation = &"PresetPillButton"
	_orient_btn.custom_minimum_size = Vector2(142, 46)
	_orient_btn.pressed.connect(func() -> void:
		var mgr := get_node_or_null("/root/GameShell")
		if mgr != null:
			mgr.toggle_screen_orientation()
	)
	_tools_group.add_child(_orient_btn)

	# Offset wrapper around Main Content Split (Title Card + Action Buttons Panel)
	_content_offset_margin = MarginContainer.new()
	_content_offset_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_offset_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(_content_offset_margin)

	_content_row = BoxContainer.new()
	_content_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_row.add_theme_constant_override("separation", 40)
	_content_offset_margin.add_child(_content_row)

	# Hero Title / Logo Banner
	_hero_vbox = VBoxContainer.new()
	_hero_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_hero_vbox.add_theme_constant_override("separation", 14)
	_content_row.add_child(_hero_vbox)

	_title_card = PanelContainer.new()
	_title_card.theme_type_variation = &"CardPanel"
	_title_card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_hero_vbox.add_child(_title_card)

	var title_margin := MarginContainer.new()
	title_margin.add_theme_constant_override("margin_left", 32)
	title_margin.add_theme_constant_override("margin_top", 26)
	title_margin.add_theme_constant_override("margin_right", 32)
	title_margin.add_theme_constant_override("margin_bottom", 26)
	_title_card.add_child(title_margin)

	var title_stack := VBoxContainer.new()
	title_stack.add_theme_constant_override("separation", 8)
	title_margin.add_child(title_stack)

	_logo_rect = TextureRect.new()
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.custom_minimum_size = Vector2(480, 180)
	_logo_rect.visible = false
	title_stack.add_child(_logo_rect)

	_app_title = Label.new()
	_app_title.text = "APP_TITLE"
	_app_title.theme_type_variation = &"TitleLabel"
	title_stack.add_child(_app_title)

	_app_sub = Label.new()
	_app_sub.text = "APP_SUBTITLE"
	_app_sub.theme_type_variation = &"SubtitleLabel"
	title_stack.add_child(_app_sub)

	_preset_desc_label = Label.new()
	_preset_desc_label = _preset_desc_label
	_preset_desc_label.text = ""
	_preset_desc_label.theme_type_variation = &"MutedLabel"
	title_stack.add_child(_preset_desc_label)

	# Action Buttons Panel
	_menu_panel = PanelContainer.new()
	_menu_panel.theme_type_variation = &"ModalPanel"
	_menu_panel.custom_minimum_size = Vector2(400, 0)
	_menu_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_content_row.add_child(_menu_panel)

	var panel_margin := MarginContainer.new()
	panel_margin.add_theme_constant_override("margin_left", 28)
	panel_margin.add_theme_constant_override("margin_top", 28)
	panel_margin.add_theme_constant_override("margin_right", 28)
	panel_margin.add_theme_constant_override("margin_bottom", 28)
	_menu_panel.add_child(panel_margin)

	var btn_stack := VBoxContainer.new()
	_btn_stack = btn_stack
	btn_stack.add_theme_constant_override("separation", 14)
	panel_margin.add_child(btn_stack)

	_continue_btn = _make_menu_btn("MENU_CONTINUE", &"PrimaryButton", func() -> void:
		var mgr := get_node_or_null("/root/GameShell")
		if mgr != null:
			mgr.continue_latest_save()
	)
	btn_stack.add_child(_continue_btn)

	_new_game_btn = _make_menu_btn("MENU_PLAY", &"PrimaryButton", func() -> void:
		var mgr := get_node_or_null("/root/GameShell")
		if mgr != null:
			mgr.start_new_game()
	)
	btn_stack.add_child(_new_game_btn)

	_load_btn = _make_menu_btn("MENU_LOAD", &"SecondaryButton", func() -> void:
		var mgr := get_node_or_null("/root/GameShell")
		if mgr != null:
			mgr.open_save_slots("LOAD")
	)
	btn_stack.add_child(_load_btn)

	_showcase_btn = _make_menu_btn("MENU_SHOWCASE", &"SecondaryButton", func() -> void:
		var mgr := get_node_or_null("/root/GameShell")
		if mgr != null:
			mgr.open_ui_showcase()
	)
	btn_stack.add_child(_showcase_btn)

	_settings_btn = _make_menu_btn("MENU_SETTINGS", &"SecondaryButton", func() -> void:
		var mgr := get_node_or_null("/root/GameShell")
		if mgr != null:
			mgr.open_settings()
	)
	btn_stack.add_child(_settings_btn)

	if not OS.has_feature("web"):
		_quit_btn = _make_menu_btn("MENU_QUIT", &"DangerButton", func() -> void:
			get_tree().quit()
		)
		_quit_btn.set_meta(&"mm_sfx_role", "back")
		btn_stack.add_child(_quit_btn)

	refresh_config_visibility()


func _make_menu_btn(text_key: String, variation: StringName, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text_key
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(0, 54)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(callback)
	_action_buttons.append(b)
	return b


func _rebuild_custom_buttons(cfg: MenuConfig) -> void:
	for cb in _custom_buttons:
		_action_buttons.erase(cb)
		if is_instance_valid(cb):
			if cb.get_parent() != null:
				cb.get_parent().remove_child(cb)
			cb.queue_free()
	_custom_buttons.clear()
	if _btn_stack == null or cfg == null:
		return

	var insert_idx := _settings_btn.get_index() if (_settings_btn != null and _settings_btn.get_parent() == _btn_stack) else _btn_stack.get_child_count()
	for entry in cfg.custom_menu_buttons:
		if entry == null or not entry.show_on_main_menu:
			continue
		var style_var := StringName(entry.button_style if not entry.button_style.is_empty() else "SecondaryButton")
		var target_sc := entry.target_scene
		var ext_url := entry.external_url
		var trans_str := entry.transition_style
		var show_load := entry.show_loading_screen
		var btn := _make_menu_btn(entry.text, style_var, func() -> void:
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
		_btn_stack.add_child(btn)
		_btn_stack.move_child(btn, insert_idx)
		insert_idx += 1
		_custom_buttons.append(btn)


func refresh_config_visibility() -> void:
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	if _header_panel != null:
		_header_panel.visible = cfg == null or cfg.show_main_menu_demo_bar
	if _load_btn != null:
		_load_btn.visible = cfg == null or cfg.show_save_load_buttons
	if _showcase_btn != null:
		_showcase_btn.visible = cfg == null or cfg.show_ui_showcase_button
	if _quit_btn != null:
		_quit_btn.visible = not OS.has_feature("web") and (cfg == null or cfg.show_quit_button)
	if _title_card != null:
		_title_card.visible = cfg == null or cfg.show_main_menu_title_card
		if cfg != null and not cfg.show_title_card_backdrop:
			_title_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			_title_card.remove_theme_stylebox_override("panel")
	if _logo_rect != null:
		var has_logo := cfg != null and cfg.main_menu_logo_texture != null
		_logo_rect.texture = cfg.main_menu_logo_texture if has_logo else null
		_logo_rect.visible = has_logo
		if _app_title != null:
			_app_title.visible = not (has_logo and cfg.hide_text_title_when_logo_set)
	_rebuild_custom_buttons(cfg)
	_rebuild_language_options()
	_sync_language_dropdown()
	_refresh_continue_state()
	_apply_orientation_layout(mm.is_portrait() if mm != null else false)


func _rebuild_language_options() -> void:
	if _lang_dropdown == null:
		return
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var allowed: PackedStringArray = cfg.supported_locales if (cfg != null and not cfg.supported_locales.is_empty()) else PackedStringArray(["en", "ar", "es", "ja"])
	_active_lang_options.clear()
	_lang_dropdown.clear()
	for code in allowed:
		var label := code.to_upper()
		for entry in LANG_OPTIONS:
			if entry["code"] == code:
				label = entry["label"]
				break
		var idx := _active_lang_options.size()
		_active_lang_options.append({"code": code, "label": label})
		_lang_dropdown.add_item(label, idx)


func _refresh_continue_state() -> void:
	if _continue_btn == null:
		return
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var allow_saves: bool = cfg == null or cfg.show_save_load_buttons
	var has_save: bool = allow_saves and mm != null and mm.has_any_save()
	_continue_btn.disabled = not has_save
	_continue_btn.visible = has_save


func _on_preset_changed(preset: MenuPreset) -> void:
	if preset == null:
		return
	if _preset_desc_label != null:
		_preset_desc_label.text = preset.description_translation_key
	for pid in _preset_buttons.keys():
		var btn: Button = _preset_buttons[pid]
		btn.set_pressed_no_signal(pid == preset.preset_id)
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		_apply_orientation_layout(mm.is_portrait())


func _on_lang_selected(idx: int) -> void:
	if idx < 0 or idx >= _active_lang_options.size():
		return
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.set_language(_active_lang_options[idx]["code"])


func _on_locale_changed(_loc: String, _rtl: bool) -> void:
	_sync_language_dropdown()


func _sync_language_dropdown() -> void:
	if _lang_dropdown == null:
		return
	var mm := get_node_or_null("/root/GameShell")
	var current: String = mm.get_language() if mm != null else "en"
	for i in range(_active_lang_options.size()):
		if _active_lang_options[i]["code"] == current:
			_lang_dropdown.select(i)
			break


func _apply_orientation_layout(portrait: bool) -> void:
	var mm_act := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm_act.config if mm_act != null else null
	var layout_mode: int = cfg.main_menu_layout if cfg != null else 0
	var v_align: int = cfg.main_menu_vertical_align if cfg != null else 1
	var offset: Vector2 = cfg.main_menu_offset if cfg != null else Vector2.ZERO
	var panel_w: float = cfg.main_menu_panel_width if cfg != null else 446.0
	var show_title: bool = cfg == null or cfg.show_main_menu_title_card

	if _safe != null:
		_safe.base_margin_horizontal = 24 if portrait else 56
		_safe.base_margin_vertical = 24 if portrait else 40
	if _content_offset_margin != null:
		var ox := 0 if portrait else roundi(offset.x)
		var oy := 0 if portrait else roundi(offset.y)
		_content_offset_margin.add_theme_constant_override("margin_left", ox)
		_content_offset_margin.add_theme_constant_override("margin_right", -ox)
		_content_offset_margin.add_theme_constant_override("margin_top", oy)
		_content_offset_margin.add_theme_constant_override("margin_bottom", -oy)
	if _logo_rect != null and cfg != null:
		var max_logo := cfg.main_menu_logo_max_size
		_logo_rect.custom_minimum_size = Vector2(minf(max_logo.x, 560.0) if portrait else max_logo.x, max_logo.y)

	if _orient_btn != null:
		_orient_btn.text = "MENU_ORIENT_LANDSCAPE" if portrait else "MENU_ORIENT_PORTRAIT"
		if portrait:
			_orient_btn.custom_minimum_size = Vector2(176, 44)
			_orient_btn.add_theme_font_size_override("font_size", 20)
		else:
			_orient_btn.custom_minimum_size = Vector2(146, 46)
			_orient_btn.remove_theme_font_size_override("font_size")
	if _lang_dropdown != null:
		if portrait:
			_lang_dropdown.custom_minimum_size = Vector2(176, 44)
			_lang_dropdown.add_theme_font_size_override("font_size", 20)
		else:
			_lang_dropdown.custom_minimum_size = Vector2(184, 46)
			_lang_dropdown.remove_theme_font_size_override("font_size")
	if _top_bar != null:
		_top_bar.vertical = portrait
	if _theme_lbl != null:
		_theme_lbl.visible = not portrait
	if _lang_lbl != null:
		_lang_lbl.visible = not portrait
	for pid in _preset_buttons.keys():
		var pb := _preset_buttons[pid] as Button
		if pb != null:
			pb.autowrap_mode = TextServer.AUTOWRAP_OFF
			var label_len := tr(String(pb.text)).length()
			var extra_long := label_len >= 14
			if portrait:
				pb.custom_minimum_size = Vector2(206 if extra_long else 94, 44)
				pb.add_theme_font_size_override("font_size", 16)
			else:
				pb.custom_minimum_size = Vector2(262 if extra_long else 146, 46)
				pb.remove_theme_font_size_override("font_size")
	if _preset_flow != null:
		_preset_flow.alignment = FlowContainer.ALIGNMENT_CENTER if portrait else FlowContainer.ALIGNMENT_BEGIN
		_preset_flow.add_theme_constant_override("h_separation", 6 if portrait else 8)
	if _tools_group != null:
		_tools_group.alignment = BoxContainer.ALIGNMENT_CENTER

	var stacked := portrait or layout_mode >= 2
	var box_v_align := BoxContainer.ALIGNMENT_CENTER
	var flag_v_align := Control.SIZE_SHRINK_CENTER
	if not portrait:
		if v_align == 0:
			box_v_align = BoxContainer.ALIGNMENT_BEGIN
			flag_v_align = Control.SIZE_SHRINK_BEGIN
		elif v_align == 2:
			box_v_align = BoxContainer.ALIGNMENT_END
			flag_v_align = Control.SIZE_SHRINK_END

	if _content_row != null:
		_content_row.vertical = stacked
		_content_row.alignment = BoxContainer.ALIGNMENT_CENTER if portrait else (box_v_align if stacked else BoxContainer.ALIGNMENT_BEGIN)
		_content_row.add_theme_constant_override("separation", 24 if stacked else 40)
		if _hero_vbox != null and _menu_panel != null and _hero_vbox.get_parent() == _content_row and _menu_panel.get_parent() == _content_row:
			if not portrait and layout_mode == 1:
				_content_row.move_child(_menu_panel, 0)
				_content_row.move_child(_hero_vbox, 1)
			else:
				_content_row.move_child(_hero_vbox, 0)
				_content_row.move_child(_menu_panel, 1)

	var h_flag := Control.SIZE_SHRINK_BEGIN
	var text_align := HORIZONTAL_ALIGNMENT_LEFT
	if portrait or layout_mode == 2:
		h_flag = Control.SIZE_SHRINK_CENTER
		text_align = HORIZONTAL_ALIGNMENT_CENTER
	elif layout_mode == 1 or layout_mode == 4:
		h_flag = Control.SIZE_SHRINK_END
		text_align = HORIZONTAL_ALIGNMENT_RIGHT

	if _hero_vbox != null:
		_hero_vbox.visible = show_title or not stacked
		if portrait:
			_hero_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
			_hero_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_hero_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		elif stacked:
			_hero_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
			_hero_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_hero_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			_hero_vbox.alignment = BoxContainer.ALIGNMENT_END if v_align == 1 else box_v_align
			_hero_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
			_hero_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if _title_card != null:
		_title_card.visible = show_title
		_title_card.size_flags_horizontal = h_flag
		_title_card.custom_minimum_size = Vector2(620, 0) if portrait else Vector2(520, 0)

	if _menu_panel != null:
		_menu_panel.custom_minimum_size = Vector2(420.0 if portrait else panel_w, 0)
		if portrait:
			_menu_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_menu_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		elif stacked:
			_menu_panel.size_flags_horizontal = h_flag
			_menu_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		else:
			_menu_panel.size_flags_horizontal = Control.SIZE_FILL
			_menu_panel.size_flags_vertical = flag_v_align

	for b in _action_buttons:
		if is_instance_valid(b):
			b.custom_minimum_size = Vector2(0, 54 if portrait else 56)
			if portrait:
				b.add_theme_font_size_override("font_size", 26)
			else:
				b.remove_theme_font_size_override("font_size")

	var wrap := TextServer.AUTOWRAP_WORD_SMART if portrait else TextServer.AUTOWRAP_OFF
	for lbl in [_app_title, _app_sub, _preset_desc_label]:
		if lbl != null:
			lbl.horizontal_alignment = text_align
			lbl.autowrap_mode = wrap

	var active_p: MenuPreset = mm_act.get_active_preset() if mm_act != null else null
	if _app_title != null:
		if portrait:
			_app_title.add_theme_font_size_override("font_size", active_p.portrait_title_font_size if active_p != null else 44)
		else:
			_app_title.remove_theme_font_size_override("font_size")
	if _app_sub != null:
		if portrait:
			_app_sub.add_theme_font_size_override("font_size", active_p.portrait_subtitle_font_size if active_p != null else 23)
		else:
			_app_sub.remove_theme_font_size_override("font_size")
	if _preset_desc_label != null:
		if portrait:
			_preset_desc_label.add_theme_font_size_override("font_size", active_p.portrait_desc_font_size if active_p != null else 19)
		else:
			_preset_desc_label.remove_theme_font_size_override("font_size")
