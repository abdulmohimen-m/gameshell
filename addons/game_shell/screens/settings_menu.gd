extends CanvasLayer
## Tabbed Settings modal covering Audio, Display & Theme, Input & Mobile Touch, and Language.

signal closed

const LOCALES := [
	{"code": "en", "label": "English"},
	{"code": "ar", "label": "العربية"},
	{"code": "es", "label": "Español"},
	{"code": "ja", "label": "日本語"},
]
const FPS_CAPS := [0, 60, 120, 144]

var _root: Control
var _safe: SafeAreaContainer
var _tabs: TabContainer
var _close_btn: Button
var _reset_btn: Button
var _reset_cancel_btn: Button
var _modal_margin: MarginContainer
var _divider_gem: TextureRect
var _mobile_grid: GridContainer
var _labeled_rows: Array[Dictionary] = []
var _audio_labels: Array[Label] = []
var _syncing: bool = false
var _pending_reset: bool = false

# Audio controls
var _master_slider: HSlider
var _music_slider: HSlider
var _ui_sfx_slider: HSlider
var _sfx_slider: HSlider
var _master_mute: CheckBox
var _music_mute: CheckBox
var _ui_sfx_mute: CheckBox
var _sfx_mute: CheckBox

# Display & Theme controls
var _preset_opt: OptionButton
var _preset_row: PanelContainer
var _orient_opt: OptionButton
var _orient_row: PanelContainer
var _win_mode_opt: OptionButton
var _res_opt: OptionButton
var _vsync_toggle: CheckButton
var _fps_opt: OptionButton
var _ui_scale_slider: HSlider
var _ui_scale_val: Label
var _reduce_motion_toggle: CheckButton

# Controls & Mobile Touch controls
var _binds_box: VBoxContainer
var _rendered_rebind_sig: String = ""
var _controls_div_row: HBoxContainer
var _mobile_touch_rows: Array[Control] = []
var _vibration_toggle: CheckButton
var _sim_mobile_toggle: CheckButton
var _stick_mode_opt: OptionButton
var _stick_opacity_slider: HSlider
var _stick_scale_slider: HSlider
var _stick_deadzone_slider: HSlider

# Language controls
var _active_locales: Array[Dictionary] = []
var _locale_opt: OptionButton
var _rtl_badge: Label


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(_root)
		mm.preset_changed.connect(func(_p: MenuPreset) -> void: _sync_from_settings())
		mm.locale_changed.connect(func(_l: String, _rtl: bool) -> void: _sync_from_settings())
		mm.orientation_changed.connect(_on_orientation_changed)
		_on_orientation_changed(mm.is_portrait())


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and is_instance_valid(_root):
		mm.unregister_managed_root(_root)


func open_menu() -> void:
	_pending_reset = false
	_update_reset_buttons()
	refresh_config_visibility()
	_sync_from_settings()
	visible = true
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.responsive_input_service != null:
		mm.responsive_input_service.ensure_focus(_close_btn)


func close_menu() -> void:
	_pending_reset = false
	_update_reset_buttons()
	visible = false
	closed.emit()


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "SettingsRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.03, 0.06, 0.78)
	_root.add_child(backdrop)

	var safe := SafeAreaContainer.new()
	_safe = safe
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.base_margin_horizontal = 160
	safe.base_margin_vertical = 24
	_root.add_child(safe)

	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ModalPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(panel)

	_modal_margin = MarginContainer.new()
	_modal_margin.add_theme_constant_override("margin_left", 24)
	_modal_margin.add_theme_constant_override("margin_top", 16)
	_modal_margin.add_theme_constant_override("margin_right", 24)
	_modal_margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(_modal_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_modal_margin.add_child(vbox)

	# Header
	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = "SETTINGS_TITLE"
	title.theme_type_variation = &"TitleLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_close_btn = Button.new()
	_close_btn.text = "COMMON_CLOSE"
	_close_btn.theme_type_variation = &"PrimaryButton"
	_close_btn.set_meta(&"mm_sfx_role", "back")
	_close_btn.custom_minimum_size = Vector2(130, 44)
	_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_close_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.close_settings()
		else:
			close_menu()
	)
	header.add_child(_close_btn)

	# Tabs
	_tabs = TabContainer.new()
	_tabs.tab_alignment = TabBar.ALIGNMENT_CENTER
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tabs.tab_changed.connect(func(_idx: int) -> void:
		if _pending_reset:
			_pending_reset = false
			_update_reset_buttons()
	)
	vbox.add_child(_tabs)

	_build_audio_tab()
	_build_display_tab()
	_build_controls_tab()
	_build_language_tab()
	refresh_config_visibility()

	# Footer
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	_reset_btn = Button.new()
	_reset_btn.text = "COMMON_RESET"
	_reset_btn.theme_type_variation = &"DangerButton"
	_reset_btn.custom_minimum_size = Vector2(180, 44)
	_reset_btn.pressed.connect(_on_reset_pressed)
	footer.add_child(_reset_btn)

	_reset_cancel_btn = Button.new()
	_reset_cancel_btn.text = "COMMON_NO"
	_reset_cancel_btn.theme_type_variation = &"SecondaryButton"
	_reset_cancel_btn.set_meta(&"mm_sfx_role", "back")
	_reset_cancel_btn.custom_minimum_size = Vector2(110, 44)
	_reset_cancel_btn.visible = false
	_reset_cancel_btn.pressed.connect(func() -> void:
		_pending_reset = false
		_update_reset_buttons()
	)
	footer.add_child(_reset_cancel_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)

	var save_close_btn := Button.new()
	save_close_btn.text = "COMMON_BACK"
	save_close_btn.theme_type_variation = &"SecondaryButton"
	save_close_btn.set_meta(&"mm_sfx_role", "back")
	save_close_btn.custom_minimum_size = Vector2(150, 44)
	save_close_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.close_settings()
		else:
			close_menu()
	)
	footer.add_child(save_close_btn)


func _make_tab_scroller(tab_title_key: String) -> VBoxContainer:
	var scroll := KineticScrollContainer.new()
	scroll.name = tab_title_key
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)
	_tabs.set_tab_title(_tabs.get_tab_count() - 1, tab_title_key)

	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_bottom", 8)
	scroll.add_child(m)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	m.add_child(body)
	return body


func _build_audio_tab() -> void:
	var body := _make_tab_scroller("SETTINGS_TAB_AUDIO")
	var pair_m := _add_audio_row(body, "SETTINGS_MASTER_VOL", "master_volume", "master_mute")
	_master_slider = pair_m[0]
	_master_mute = pair_m[1]

	var pair_bgm := _add_audio_row(body, "SETTINGS_MUSIC_VOL", "music_volume", "music_mute")
	_music_slider = pair_bgm[0]
	_music_mute = pair_bgm[1]

	var pair_ui := _add_audio_row(body, "SETTINGS_UI_SFX_VOL", "ui_sfx_volume", "ui_sfx_mute")
	_ui_sfx_slider = pair_ui[0]
	_ui_sfx_mute = pair_ui[1]

	var pair_sfx := _add_audio_row(body, "SETTINGS_SFX_VOL", "sfx_volume", "sfx_mute")
	_sfx_slider = pair_sfx[0]
	_sfx_mute = pair_sfx[1]

	var test_btn := Button.new()
	test_btn.text = "SETTINGS_TEST_SFX"
	test_btn.theme_type_variation = &"SecondaryButton"
	test_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	test_btn.custom_minimum_size = Vector2(200, 44)
	test_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.play_ui_sfx(&"click")
	)
	body.add_child(test_btn)


func _add_audio_row(parent: VBoxContainer, label_key: String, vol_key: String, mute_key: String) -> Array:
	var row_card := PanelContainer.new()
	row_card.theme_type_variation = &"SettingRowPanel"
	row_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row_card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row_card.add_child(row)

	var lbl := Label.new()
	lbl.text = label_key
	lbl.custom_minimum_size = Vector2(240, 0)
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(lbl)
	_audio_labels.append(lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(v: float) -> void:
		if not _syncing:
			_set_setting("audio", vol_key, v)
	)
	row.add_child(slider)

	var mute := CheckBox.new()
	mute.text = "SETTINGS_MUTE"
	mute.toggled.connect(func(on: bool) -> void:
		if not _syncing:
			_set_setting("audio", mute_key, on)
	)
	row.add_child(mute)
	return [slider, mute]


func _build_display_tab() -> void:
	var body := _make_tab_scroller("SETTINGS_TAB_DISPLAY")

	_preset_opt = OptionButton.new()
	_preset_opt.item_selected.connect(func(idx: int) -> void:
		if _syncing:
			return
		var pid := StringName(str(_preset_opt.get_item_metadata(idx)))
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.apply_preset(pid, true, true)
	)
	_preset_row = _add_labeled_control(body, "SETTINGS_PRESET", _preset_opt)

	_orient_opt = OptionButton.new()
	_orient_opt.add_item("SETTINGS_ORIENT_LANDSCAPE", 0)
	_orient_opt.add_item("SETTINGS_ORIENT_PORTRAIT", 1)
	_orient_opt.item_selected.connect(func(idx: int) -> void:
		if _syncing:
			return
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.set_screen_orientation("portrait" if idx == 1 else "landscape")
	)
	_orient_row = _add_labeled_control(body, "SETTINGS_ORIENTATION", _orient_opt)

	_win_mode_opt = OptionButton.new()
	_win_mode_opt.add_item("SETTINGS_WIN_WINDOWED", 0)
	_win_mode_opt.add_item("SETTINGS_WIN_FULLSCREEN", 1)
	_win_mode_opt.add_item("SETTINGS_WIN_EXCLUSIVE", 2)
	_win_mode_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing:
			_set_setting("display", "window_mode", idx)
	)
	_add_labeled_control(body, "SETTINGS_WINDOW_MODE", _win_mode_opt)

	_res_opt = OptionButton.new()
	_res_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing:
			var mm := get_node_or_null("/root/GameShell")
			var key := "portrait_resolution_index" if (mm != null and mm.is_portrait()) else "resolution_index"
			_set_setting("display", key, idx)
	)
	_add_labeled_control(body, "SETTINGS_RESOLUTION", _res_opt)

	_vsync_toggle = CheckButton.new()
	_vsync_toggle.toggled.connect(func(on: bool) -> void:
		if not _syncing:
			_set_setting("display", "vsync", on)
	)
	_add_labeled_control(body, "SETTINGS_VSYNC", _vsync_toggle)

	_fps_opt = OptionButton.new()
	for i in range(FPS_CAPS.size()):
		var cap: int = FPS_CAPS[i]
		_fps_opt.add_item("SETTINGS_FPS_UNLIMITED" if cap == 0 else "%d FPS" % cap, i)
	_fps_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing and idx >= 0 and idx < FPS_CAPS.size():
			_set_setting("display", "max_fps", FPS_CAPS[idx])
	)
	_add_labeled_control(body, "SETTINGS_MAX_FPS", _fps_opt)

	var scale_box := HBoxContainer.new()
	scale_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scale_box.add_theme_constant_override("separation", 12)
	_ui_scale_slider = HSlider.new()
	_ui_scale_slider.min_value = 0.8
	_ui_scale_slider.max_value = 1.35
	_ui_scale_slider.step = 0.05
	_ui_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ui_scale_slider.value_changed.connect(func(v: float) -> void:
		_ui_scale_val.text = "%d%%" % roundi(v * 100.0)
		if not _syncing:
			_set_setting("display", "ui_scale", v)
	)
	scale_box.add_child(_ui_scale_slider)
	_ui_scale_val = Label.new()
	_ui_scale_val.text = "100%"
	_ui_scale_val.custom_minimum_size = Vector2(56, 0)
	scale_box.add_child(_ui_scale_val)
	_add_labeled_control(body, "SETTINGS_UI_SCALE", scale_box)

	_reduce_motion_toggle = CheckButton.new()
	_reduce_motion_toggle.toggled.connect(func(on: bool) -> void:
		if not _syncing:
			_set_setting("general", "reduce_motion", on)
	)
	_add_labeled_control(body, "SETTINGS_REDUCE_MOTION", _reduce_motion_toggle)


func _build_controls_tab() -> void:
	var body := _make_tab_scroller("SETTINGS_TAB_CONTROLS")

	_binds_box = VBoxContainer.new()
	_binds_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_binds_box.add_theme_constant_override("separation", 4)
	body.add_child(_binds_box)
	_rebuild_rebind_rows()

	var div_row := HBoxContainer.new()
	_controls_div_row = div_row
	div_row.alignment = BoxContainer.ALIGNMENT_CENTER
	div_row.add_theme_constant_override("separation", 0)
	body.add_child(div_row)

	var sep_l := HSeparator.new()
	sep_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	div_row.add_child(sep_l)

	_divider_gem = TextureRect.new()
	_divider_gem.custom_minimum_size = Vector2(64, 28)
	_divider_gem.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_divider_gem.visible = false
	div_row.add_child(_divider_gem)

	var sep_r := HSeparator.new()
	sep_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	div_row.add_child(sep_r)

	_mobile_grid = GridContainer.new()
	_mobile_grid.columns = 2
	_mobile_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mobile_grid.add_theme_constant_override("h_separation", 20)
	_mobile_grid.add_theme_constant_override("v_separation", 6)
	body.add_child(_mobile_grid)

	_vibration_toggle = CheckButton.new()
	_vibration_toggle.toggled.connect(func(on: bool) -> void:
		if not _syncing:
			_set_setting("input", "vibration_enabled", on)
	)
	_add_labeled_control(_mobile_grid, "SETTINGS_VIBRATION", _vibration_toggle, true)

	_sim_mobile_toggle = CheckButton.new()
	_sim_mobile_toggle.toggled.connect(func(on: bool) -> void:
		if not _syncing:
			_set_setting("input", "simulate_mobile_hud", on)
	)
	_mobile_touch_rows.append(_add_labeled_control(_mobile_grid, "SETTINGS_SIMULATE_MOBILE", _sim_mobile_toggle, true))

	_stick_mode_opt = OptionButton.new()
	_stick_mode_opt.add_item("SETTINGS_STICK_FIXED", 0)
	_stick_mode_opt.add_item("SETTINGS_STICK_DYNAMIC", 1)
	_stick_mode_opt.add_item("SETTINGS_STICK_FOLLOWING", 2)
	_stick_mode_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing:
			_set_setting("input", "touch_joystick_mode", idx)
	)
	_mobile_touch_rows.append(_add_labeled_control(_mobile_grid, "SETTINGS_STICK_MODE", _stick_mode_opt, true))

	_stick_scale_slider = HSlider.new()
	_stick_scale_slider.min_value = 0.7
	_stick_scale_slider.max_value = 1.4
	_stick_scale_slider.step = 0.05
	_stick_scale_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing:
			_set_setting("input", "touch_joystick_scale", v)
	)
	_mobile_touch_rows.append(_add_labeled_control(_mobile_grid, "SETTINGS_STICK_SCALE", _stick_scale_slider, true))

	_stick_opacity_slider = HSlider.new()
	_stick_opacity_slider.min_value = 0.25
	_stick_opacity_slider.max_value = 1.0
	_stick_opacity_slider.step = 0.05
	_stick_opacity_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing:
			_set_setting("input", "touch_joystick_opacity", v)
	)
	_mobile_touch_rows.append(_add_labeled_control(_mobile_grid, "SETTINGS_STICK_OPACITY", _stick_opacity_slider, true))

	_stick_deadzone_slider = HSlider.new()
	_stick_deadzone_slider.min_value = 0.05
	_stick_deadzone_slider.max_value = 0.45
	_stick_deadzone_slider.step = 0.01
	_stick_deadzone_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing:
			_set_setting("input", "touch_deadzone", v)
	)
	_mobile_touch_rows.append(_add_labeled_control(_mobile_grid, "SETTINGS_STICK_DEADZONE", _stick_deadzone_slider, true))


func _build_language_tab() -> void:
	var body := _make_tab_scroller("SETTINGS_TAB_LANGUAGE")

	_locale_opt = OptionButton.new()
	_rebuild_locale_options()
	_locale_opt.item_selected.connect(func(idx: int) -> void:
		if _syncing or idx < 0 or idx >= _active_locales.size():
			return
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.set_language(_active_locales[idx]["code"])
	)
	_add_labeled_control(body, "SETTINGS_LOCALE_SELECT", _locale_opt)

	_rtl_badge = Label.new()
	_rtl_badge.text = "SETTINGS_RTL_BADGE"
	_rtl_badge.theme_type_variation = &"SubtitleLabel"
	body.add_child(_rtl_badge)


func refresh_config_visibility() -> void:
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	if _tabs != null and _tabs.get_tab_count() >= 4:
		_tabs.set_tab_hidden(0, cfg != null and not cfg.show_audio_tab)
		_tabs.set_tab_hidden(1, cfg != null and not cfg.show_display_tab)
		_tabs.set_tab_hidden(2, cfg != null and not cfg.show_controls_tab)
		_tabs.set_tab_hidden(3, cfg != null and not cfg.show_language_tab)
		var any_visible := false
		for i in range(_tabs.get_tab_count()):
			if not _tabs.is_tab_hidden(i):
				any_visible = true
				break
		_tabs.visible = any_visible
		if any_visible and _tabs.is_tab_hidden(_tabs.current_tab):
			for i in range(_tabs.get_tab_count()):
				if not _tabs.is_tab_hidden(i):
					_tabs.current_tab = i
					break
	if _preset_row != null:
		_preset_row.visible = cfg == null or cfg.show_theme_selector_in_settings
	if _orient_row != null:
		_orient_row.visible = cfg == null or cfg.show_orientation_in_settings
	var show_mobile := cfg == null or cfg.show_mobile_touch_settings
	for r in _mobile_touch_rows:
		if is_instance_valid(r):
			r.visible = show_mobile
	_rebuild_rebind_rows()
	_rebuild_locale_options()


func _rebuild_rebind_rows() -> void:
	if _binds_box == null:
		return
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var ss: SettingsService = mm.settings_service if mm != null else null
	if ss != null and cfg != null:
		ss.register_extra_actions(cfg.extra_rebindable_actions)
	var actions: Array[StringName] = ss.get_all_rebindable_actions() if ss != null else SettingsService.REBINDABLE_ACTIONS
	var sig_parts := PackedStringArray()
	for a in actions:
		var lbl_part := ss.get_extra_action_label(a) if (ss != null and not SettingsService.REBINDABLE_ACTIONS.has(a)) else String(a)
		sig_parts.append("%s=%s" % [String(a), lbl_part])
	var new_sig := "|".join(sig_parts)
	if new_sig == _rendered_rebind_sig and _binds_box.get_child_count() > 0:
		return
	_rendered_rebind_sig = new_sig
	for c in _binds_box.get_children():
		_binds_box.remove_child(c)
		c.queue_free()

	var action_labels := {
		&"move_up": "SETTINGS_ACT_UP",
		&"move_down": "SETTINGS_ACT_DOWN",
		&"move_left": "SETTINGS_ACT_LEFT",
		&"move_right": "SETTINGS_ACT_RIGHT",
		&"action_primary": "SETTINGS_ACT_PRIMARY",
		&"mm_pause": "SETTINGS_ACT_PAUSE",
	}
	for act in actions:
		var remap := InputRemapButton.new()
		remap.action_name = act
		remap.theme_type_variation = &"KeycapButton"
		remap.custom_minimum_size = Vector2(86, 36)
		var row_label: String = str(action_labels[act]) if action_labels.has(act) else (ss.get_extra_action_label(act) if ss != null else String(act).capitalize())
		_add_labeled_control(_binds_box, row_label, remap)


func _rebuild_locale_options() -> void:
	if _locale_opt == null:
		return
	var mm := get_node_or_null("/root/GameShell")
	var cfg: MenuConfig = mm.config if mm != null else null
	var allowed: PackedStringArray = cfg.supported_locales if (cfg != null and not cfg.supported_locales.is_empty()) else PackedStringArray(["en", "ar", "es", "ja"])
	_active_locales.clear()
	_locale_opt.clear()
	for code in allowed:
		var label := code.to_upper()
		for entry in LOCALES:
			if entry["code"] == code:
				label = entry["label"]
				break
		var idx := _active_locales.size()
		_active_locales.append({"code": code, "label": label})
		_locale_opt.add_item(label, idx)


func _add_labeled_control(parent: Container, label_key: String, ctrl: Control, compact: bool = false) -> PanelContainer:
	var row_card := PanelContainer.new()
	row_card.theme_type_variation = &"SettingRowPanel"
	row_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row_card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12 if compact else 16)
	row_card.add_child(row)

	var lbl := Label.new()
	lbl.text = label_key
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(lbl)

	ctrl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if ctrl is HSlider or ctrl is HBoxContainer:
		lbl.custom_minimum_size = Vector2(275 if compact else 290, 0)
		ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ctrl.size_flags_horizontal = Control.SIZE_SHRINK_END
		if ctrl is OptionButton:
			var ob_w := 215.0 if compact else 360.0
			ctrl.custom_minimum_size = Vector2(maxf(ctrl.custom_minimum_size.x, ob_w), maxf(ctrl.custom_minimum_size.y, 40.0))
		elif ctrl is InputRemapButton:
			ctrl.custom_minimum_size = Vector2(maxf(ctrl.custom_minimum_size.x, 86.0), maxf(ctrl.custom_minimum_size.y, 36.0))
		elif ctrl is CheckButton:
			ctrl.custom_minimum_size = Vector2(ctrl.custom_minimum_size.x, maxf(ctrl.custom_minimum_size.y, 36.0))
	row.add_child(ctrl)
	_labeled_rows.append({"label": lbl, "ctrl": ctrl, "compact": compact})
	return row_card


func _on_orientation_changed(portrait: bool) -> void:
	if _safe != null:
		_safe.base_margin_horizontal = 20 if portrait else 160
		_safe.base_margin_vertical = 20 if portrait else 24
	if _mobile_grid != null:
		_mobile_grid.columns = 1 if portrait else 2
	if _modal_margin != null:
		var m_lr := 14 if portrait else 24
		var m_tb := 16 if portrait else 16
		_modal_margin.add_theme_constant_override("margin_left", m_lr)
		_modal_margin.add_theme_constant_override("margin_top", m_tb)
		_modal_margin.add_theme_constant_override("margin_right", m_lr)
		_modal_margin.add_theme_constant_override("margin_bottom", m_tb)
	if _tabs != null:
		if portrait:
			_tabs.add_theme_font_size_override("font_size", 18)
		else:
			_tabs.remove_theme_font_size_override("font_size")
	for albl in _audio_labels:
		if is_instance_valid(albl):
			albl.custom_minimum_size = Vector2(145 if portrait else 260, 0)
	for entry in _labeled_rows:
		var lbl: Label = entry["label"]
		var ctrl: Control = entry["ctrl"]
		var compact: bool = bool(entry.get("compact", false))
		if not is_instance_valid(lbl) or not is_instance_valid(ctrl):
			continue
		if ctrl is HSlider or ctrl is HBoxContainer:
			lbl.custom_minimum_size = Vector2(145 if portrait else (275 if compact else 290), 0)
		elif ctrl is OptionButton:
			var ob_w := 215 if compact else 360
			ctrl.custom_minimum_size = Vector2(210 if portrait else ob_w, 46 if portrait else 44)
		elif ctrl is InputRemapButton:
			ctrl.custom_minimum_size = Vector2(92, 42 if portrait else 40)
	_sync_from_settings()


func _set_setting(section: String, key: String, val: Variant) -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.settings_service != null:
		mm.settings_service.set_value(section, key, val)


func _update_reset_buttons() -> void:
	if _reset_btn != null:
		_reset_btn.text = ("%s (%s)" % [tr("COMMON_CONFIRM"), tr("COMMON_YES")]) if _pending_reset else "COMMON_RESET"
	if _reset_cancel_btn != null:
		_reset_cancel_btn.visible = _pending_reset


func _on_reset_pressed() -> void:
	if not _pending_reset:
		_pending_reset = true
		_update_reset_buttons()
		return
	_pending_reset = false
	_update_reset_buttons()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.settings_service != null:
		mm.settings_service.reset_to_defaults()
		mm.set_language(str(mm.settings_service.get_value("general", "locale", "en")), false)
		mm.apply_preset(StringName(str(mm.settings_service.get_value("general", "active_preset", "storybook"))), false, true)
		_sync_from_settings()


func _sync_from_settings() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm == null or mm.settings_service == null or _master_slider == null:
		return
	var ss: SettingsService = mm.settings_service
	_syncing = true

	_master_slider.set_value_no_signal(float(ss.get_value("audio", "master_volume", 0.9)))
	_music_slider.set_value_no_signal(float(ss.get_value("audio", "music_volume", 0.75)))
	_ui_sfx_slider.set_value_no_signal(float(ss.get_value("audio", "ui_sfx_volume", 0.85)))
	_sfx_slider.set_value_no_signal(float(ss.get_value("audio", "sfx_volume", 0.85)))
	_master_mute.set_pressed_no_signal(bool(ss.get_value("audio", "master_mute", false)))
	_music_mute.set_pressed_no_signal(bool(ss.get_value("audio", "music_mute", false)))
	_ui_sfx_mute.set_pressed_no_signal(bool(ss.get_value("audio", "ui_sfx_mute", false)))
	_sfx_mute.set_pressed_no_signal(bool(ss.get_value("audio", "sfx_mute", false)))

	_preset_opt.clear()
	var presets: Array[MenuPreset] = mm.get_available_presets()
	var active: MenuPreset = mm.get_active_preset()
	if _divider_gem != null:
		if active != null and active.divider_ornament_texture != null:
			_divider_gem.texture = active.divider_ornament_texture
			_divider_gem.custom_minimum_size = active.divider_ornament_size
			_divider_gem.visible = true
		else:
			_divider_gem.texture = null
			_divider_gem.visible = false
	_update_reset_buttons()
	for i in range(presets.size()):
		var p := presets[i]
		_preset_opt.add_item(tr(p.title_translation_key), i)
		_preset_opt.set_item_metadata(i, p.preset_id)
		if active != null and p.preset_id == active.preset_id:
			_preset_opt.select(i)

	var portrait: bool = mm.is_portrait()
	if _orient_opt != null:
		_orient_opt.select(1 if int(ss.get_value("display", "orientation", 0)) == 1 else 0)
	_win_mode_opt.select(clampi(int(ss.get_value("display", "window_mode", 0)), 0, 2))
	var res_list: Array[Vector2i] = ss.get_resolutions_for_orientation(portrait)
	_res_opt.clear()
	for i in range(res_list.size()):
		var r := res_list[i]
		_res_opt.add_item("%d × %d" % [r.x, r.y], i)
	var res_key := "portrait_resolution_index" if portrait else "resolution_index"
	_res_opt.select(clampi(int(ss.get_value("display", res_key, 1 if portrait else 0)), 0, res_list.size() - 1))
	_vsync_toggle.set_pressed_no_signal(bool(ss.get_value("display", "vsync", true)))
	var max_fps := int(ss.get_value("display", "max_fps", 0))
	var fps_idx := FPS_CAPS.find(max_fps)
	_fps_opt.select(fps_idx if fps_idx >= 0 else 0)
	var ui_sc := float(ss.get_value("display", "ui_scale", 1.0))
	_ui_scale_slider.set_value_no_signal(ui_sc)
	_ui_scale_val.text = "%d%%" % roundi(ui_sc * 100.0)
	_reduce_motion_toggle.set_pressed_no_signal(bool(ss.get_value("general", "reduce_motion", false)))

	_vibration_toggle.set_pressed_no_signal(bool(ss.get_value("input", "vibration_enabled", true)))
	_sim_mobile_toggle.set_pressed_no_signal(bool(ss.get_value("input", "simulate_mobile_hud", false)))
	_stick_mode_opt.select(clampi(int(ss.get_value("input", "touch_joystick_mode", 0)), 0, 2))
	_stick_opacity_slider.set_value_no_signal(float(ss.get_value("input", "touch_joystick_opacity", 0.78)))
	_stick_scale_slider.set_value_no_signal(float(ss.get_value("input", "touch_joystick_scale", 1.0)))
	_stick_deadzone_slider.set_value_no_signal(float(ss.get_value("input", "touch_deadzone", 0.15)))

	var loc: String = mm.get_language()
	for i in range(_active_locales.size()):
		if _active_locales[i]["code"] == loc:
			_locale_opt.select(i)
			break

	_syncing = false
