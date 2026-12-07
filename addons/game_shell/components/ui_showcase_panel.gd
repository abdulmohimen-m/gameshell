class_name UIShowcasePanel
extends Control
## Interactive gallery showcasing all themed desktop and mobile UI elements in one view.

signal closed

var _progress_bar: ProgressBar
var _circular_primary: CircularProgressBar
var _circular_accent: CircularProgressBar
var _h_slider: HSlider
var _v_slider: VSlider
var _stick_tester: MenuVirtualJoystick
var _stick_readout: Label
var _circular_stick: CircularProgressBar
var _status_label: Label
var _title_lbl: Label
var _preset_dropdown: OptionButton
var _orient_btn: Button
var _close_btn: Button
var _showcase_rect_btns: Array[Button] = []
var _showcase_icon_btn: Button
var _header: BoxContainer
var _safe: SafeAreaContainer
var _grid: GridContainer
var _c2_split: BoxContainer
var _c3_split: BoxContainer
var _scroll_labels: Array[Label] = []
var _last_stick_vec: Vector2 = Vector2.ZERO


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(self)
		if mm.has_signal("preset_changed") and not mm.preset_changed.is_connected(_on_preset_changed):
			mm.preset_changed.connect(_on_preset_changed)
		if mm.has_signal("locale_changed") and not mm.locale_changed.is_connected(_on_locale_changed):
			mm.locale_changed.connect(_on_locale_changed)
		if mm.has_signal("orientation_changed") and not mm.orientation_changed.is_connected(_apply_orientation_layout):
			mm.orientation_changed.connect(_apply_orientation_layout)
		if mm.get_active_preset() != null:
			_on_preset_changed(mm.get_active_preset())
		_refresh_localized_labels()
		_apply_orientation_layout(mm.is_portrait())


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.unregister_managed_root(self)


func on_opened() -> void:
	_sync_preset_dropdown()
	if _close_btn != null:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null and mm.responsive_input_service != null:
			mm.responsive_input_service.ensure_focus(_close_btn)


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.03, 0.04, 0.07, 0.78)
	add_child(backdrop)

	var safe := SafeAreaContainer.new()
	_safe = safe
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.base_margin_horizontal = 56
	safe.base_margin_vertical = 18
	add_child(safe)

	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ModalPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(panel)

	var outer_margin := MarginContainer.new()
	outer_margin.add_theme_constant_override("margin_left", 24)
	outer_margin.add_theme_constant_override("margin_top", 16)
	outer_margin.add_theme_constant_override("margin_right", 24)
	outer_margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(outer_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	outer_margin.add_child(vbox)

	# Header
	_header = BoxContainer.new()
	_header.add_theme_constant_override("separation", 14)
	vbox.add_child(_header)

	_title_lbl = Label.new()
	_title_lbl.text = "SHOWCASE_TITLE"
	_title_lbl.theme_type_variation = &"TitleLabel"
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header.add_child(_title_lbl)

	var hdr_actions := HBoxContainer.new()
	hdr_actions.add_theme_constant_override("separation", 12)
	hdr_actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_header.add_child(hdr_actions)

	_preset_dropdown = OptionButton.new()
	_preset_dropdown.custom_minimum_size = Vector2(220, 48)
	_preset_dropdown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_preset_dropdown.item_selected.connect(_on_preset_selected)
	hdr_actions.add_child(_preset_dropdown)

	_orient_btn = Button.new()
	_orient_btn.text = "MENU_ORIENT_PORTRAIT"
	_orient_btn.theme_type_variation = &"SecondaryButton"
	_orient_btn.custom_minimum_size = Vector2(164, 48)
	_orient_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_orient_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.toggle_screen_orientation()
	)
	hdr_actions.add_child(_orient_btn)

	_close_btn = Button.new()
	_close_btn.text = "COMMON_CLOSE"
	_close_btn.theme_type_variation = &"SecondaryButton"
	_close_btn.set_meta(&"mm_sfx_role", "back")
	_close_btn.custom_minimum_size = Vector2(164, 48)
	_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_close_btn.pressed.connect(_on_close_pressed)
	hdr_actions.add_child(_close_btn)

	_status_label = Label.new()
	_status_label.text = "SHOWCASE_SUBTITLE"
	_status_label.theme_type_variation = &"MutedLabel"
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_status_label)

	# Kinetic Scroller Body
	var scroller := KineticScrollContainer.new()
	scroller.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroller)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 18)
	_grid.add_theme_constant_override("v_separation", 14)
	scroller.add_child(_grid)

	# Card 1: Buttons & Toggles
	var card1 := _make_card("SHOWCASE_BUTTONS_CARD")
	_grid.add_child(card1)
	var c1_body := card1.get_node("Inner/Body") as VBoxContainer

	var btn_row := HFlowContainer.new()
	btn_row.alignment = FlowContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("h_separation", 12)
	btn_row.add_theme_constant_override("v_separation", 10)
	c1_body.add_child(btn_row)

	_showcase_rect_btns.clear()
	_showcase_icon_btn = null
	for pair in [["SHOWCASE_BTN_PRIMARY", &"PrimaryButton"], ["SHOWCASE_BTN_SECONDARY", &"SecondaryButton"], ["SHOWCASE_BTN_DANGER", &"DangerButton"], ["★", &"IconButton"]]:
		var b := Button.new()
		b.text = pair[0]
		b.theme_type_variation = pair[1]
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if pair[0] == "★":
			b.custom_minimum_size = Vector2(62, 62)
			_showcase_icon_btn = b
		else:
			b.custom_minimum_size = Vector2(192, 62)
			_showcase_rect_btns.append(b)
		b.pressed.connect(func() -> void: _status_label.text = tr(pair[0]))
		btn_row.add_child(b)

	var c1_center := CenterContainer.new()
	c1_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c1_body.add_child(c1_center)

	var toggle_row := HBoxContainer.new()
	toggle_row.alignment = BoxContainer.ALIGNMENT_CENTER
	toggle_row.add_theme_constant_override("separation", 24)
	c1_center.add_child(toggle_row)

	var cb1 := CheckBox.new()
	cb1.text = "SHOWCASE_CHECK_1"
	cb1.button_pressed = true
	cb1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	toggle_row.add_child(cb1)

	var cb2 := CheckBox.new()
	cb2.text = "SHOWCASE_CHECK_2"
	cb2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	toggle_row.add_child(cb2)

	var pill := CheckButton.new()
	pill.text = "SHOWCASE_TOGGLE"
	pill.button_pressed = true
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	toggle_row.add_child(pill)

	# Card 2: Sliders & Progress (Horizontal + Circular + Right Full-Height VSlider)
	var card2 := _make_card("SHOWCASE_PROGRESS_CARD")
	_grid.add_child(card2)
	var c2_body := card2.get_node("Inner/Body") as VBoxContainer

	_c2_split = BoxContainer.new()
	_c2_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_c2_split.add_theme_constant_override("separation", 18)
	c2_body.add_child(_c2_split)

	var c2_left := VBoxContainer.new()
	c2_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c2_left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c2_left.add_theme_constant_override("separation", 14)
	_c2_split.add_child(c2_left)

	_h_slider = HSlider.new()
	_h_slider.min_value = 0.0
	_h_slider.max_value = 100.0
	_h_slider.value = 68.0
	_h_slider.value_changed.connect(_on_progress_slider_changed)
	c2_left.add_child(_h_slider)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 68.0
	_progress_bar.custom_minimum_size = Vector2(0, 30)
	c2_left.add_child(_progress_bar)

	var rings_row := HBoxContainer.new()
	rings_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rings_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rings_row.add_theme_constant_override("separation", 40)
	c2_left.add_child(rings_row)

	_circular_primary = CircularProgressBar.new()
	_circular_primary.custom_minimum_size = Vector2(106, 106)
	_circular_primary.value = 68.0
	rings_row.add_child(_circular_primary)

	_circular_accent = CircularProgressBar.new()
	_circular_accent.custom_minimum_size = Vector2(106, 106)
	_circular_accent.sync_with_preset = false
	_circular_accent.fill_color = Color("#38B889")
	_circular_accent.ring_thickness = 0.24
	_circular_accent.value = 68.0
	rings_row.add_child(_circular_accent)

	_v_slider = VSlider.new()
	_v_slider.min_value = 0.0
	_v_slider.max_value = 100.0
	_v_slider.value = 68.0
	_v_slider.custom_minimum_size = Vector2(44, 195)
	_v_slider.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_v_slider.value_changed.connect(_on_progress_slider_changed)
	_c2_split.add_child(_v_slider)

	# Card 3: Dropdown, Text Inputs & Side-by-Side Scroller
	var card3 := _make_card("SHOWCASE_INPUTS_CARD")
	_grid.add_child(card3)
	var c3_body := card3.get_node("Inner/Body") as VBoxContainer

	_c3_split = BoxContainer.new()
	_c3_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_c3_split.add_theme_constant_override("separation", 14)
	c3_body.add_child(_c3_split)

	var c3_left := VBoxContainer.new()
	c3_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c3_left.size_flags_stretch_ratio = 1.35
	c3_left.add_theme_constant_override("separation", 10)
	_c3_split.add_child(c3_left)

	var opt := OptionButton.new()
	opt.name = "DifficultyDropdown"
	opt.custom_minimum_size = Vector2(0, 44)
	opt.add_item("SHOWCASE_OPT_1")
	opt.add_item("SHOWCASE_OPT_2")
	opt.add_item("SHOWCASE_OPT_3")
	c3_left.add_child(opt)

	var line_in := MobileLineEdit.new()
	line_in.name = "ShowcaseLineEdit"
	line_in.placeholder_text = "SHOWCASE_LINE_PLACEHOLDER"
	c3_left.add_child(line_in)

	var text_in := TextEdit.new()
	text_in.placeholder_text = "SHOWCASE_TEXT_PLACEHOLDER"
	text_in.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	text_in.custom_minimum_size = Vector2(0, 82)
	text_in.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c3_left.add_child(text_in)

	var scroll_frame := PanelContainer.new()
	scroll_frame.theme_type_variation = &"CardPanel"
	scroll_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_frame.size_flags_stretch_ratio = 0.95
	_c3_split.add_child(scroll_frame)
	var scroll_margin := MarginContainer.new()
	scroll_margin.add_theme_constant_override("margin_left", 10)
	scroll_margin.add_theme_constant_override("margin_top", 8)
	scroll_margin.add_theme_constant_override("margin_right", 10)
	scroll_margin.add_theme_constant_override("margin_bottom", 8)
	scroll_frame.add_child(scroll_margin)
	var mini_scroll := KineticScrollContainer.new()
	mini_scroll.custom_minimum_size = Vector2(0, 140)
	scroll_margin.add_child(mini_scroll)
	var mini_list := VBoxContainer.new()
	mini_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mini_list.add_theme_constant_override("separation", 6)
	mini_scroll.add_child(mini_list)
	_scroll_labels.clear()
	for i in range(1, 9):
		var item_lbl := Label.new()
		item_lbl.text = tr("SHOWCASE_SCROLL_ITEM") % i
		mini_list.add_child(item_lbl)
		_scroll_labels.append(item_lbl)

	# Card 4: Mobile Virtual Joystick Live Tester
	var card4 := _make_card("SHOWCASE_JOYSTICK_CARD")
	_grid.add_child(card4)
	var c4_body := card4.get_node("Inner/Body") as VBoxContainer

	var stick_row := HBoxContainer.new()
	stick_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stick_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stick_row.add_theme_constant_override("separation", 28)
	c4_body.add_child(stick_row)

	_stick_tester = MenuVirtualJoystick.new()
	_stick_tester.custom_minimum_size = Vector2(228, 228)
	_stick_tester.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stick_tester.clamp_radius = 84.0
	_stick_tester.joystick_updated.connect(_on_stick_updated)
	stick_row.add_child(_stick_tester)

	var stick_info := VBoxContainer.new()
	stick_info.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stick_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stick_info.alignment = BoxContainer.ALIGNMENT_CENTER
	stick_info.add_theme_constant_override("separation", 14)
	stick_row.add_child(stick_info)

	_stick_readout = Label.new()
	_stick_readout.text = tr("SHOWCASE_STICK_VECTOR") % ["0.00", "0.00"]
	_stick_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stick_info.add_child(_stick_readout)

	_circular_stick = CircularProgressBar.new()
	_circular_stick.custom_minimum_size = Vector2(128, 128)
	_circular_stick.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_circular_stick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_circular_stick.value = 0.0
	stick_info.add_child(_circular_stick)


func _make_card(title_key: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.theme_type_variation = &"CardPanel"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var margin := MarginContainer.new()
	margin.name = "Inner"
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 14)
	card.add_child(margin)

	var body := VBoxContainer.new()
	body.name = "Body"
	body.add_theme_constant_override("separation", 12)
	margin.add_child(body)

	var hdr := Label.new()
	hdr.text = title_key
	hdr.theme_type_variation = &"SubtitleLabel"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(hdr)
	return card


func _on_progress_slider_changed(val: float) -> void:
	if _h_slider != null and not is_equal_approx(_h_slider.value, val):
		_h_slider.set_value_no_signal(val)
	if _v_slider != null and not is_equal_approx(_v_slider.value, val):
		_v_slider.set_value_no_signal(val)
	if _progress_bar != null:
		_progress_bar.value = val
	if _circular_primary != null:
		_circular_primary.value = val
	if _circular_accent != null:
		_circular_accent.value = val


func _on_stick_updated(vec: Vector2) -> void:
	_last_stick_vec = vec
	if _stick_readout != null:
		_stick_readout.text = tr("SHOWCASE_STICK_VECTOR") % ["%.2f" % vec.x, "%.2f" % vec.y]
	if _circular_stick != null:
		_circular_stick.value = clampf(vec.length() * 100.0, 0.0, 100.0)


func _sync_preset_dropdown() -> void:
	if _preset_dropdown == null:
		return
	_preset_dropdown.clear()
	var mm := get_node_or_null("/root/GameShell")
	if mm == null:
		return
	var presets: Array[MenuPreset] = mm.get_available_presets()
	var active: MenuPreset = mm.get_active_preset()
	for i in range(presets.size()):
		var p := presets[i]
		_preset_dropdown.add_item(tr(p.title_translation_key), i)
		_preset_dropdown.set_item_metadata(i, p.preset_id)
		if active != null and p.preset_id == active.preset_id:
			_preset_dropdown.select(i)


func _on_preset_selected(idx: int) -> void:
	var pid := StringName(str(_preset_dropdown.get_item_metadata(idx)))
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.apply_preset(pid)


func _on_preset_changed(preset: MenuPreset) -> void:
	if _circular_accent != null and preset != null:
		_circular_accent.fill_color = preset.showcase_ring_accent_color
	if _circular_stick != null and preset != null:
		_circular_stick.sync_with_preset = preset.showcase_stick_sync_preset
		_circular_stick.fill_color = preset.primary_color if preset.showcase_stick_sync_preset else preset.showcase_stick_ring_color
	var diff_opt := find_child("DifficultyDropdown", true, false) as OptionButton
	if diff_opt != null and preset != null:
		diff_opt.select(clampi(preset.showcase_default_difficulty_idx, 0, maxi(0, diff_opt.item_count - 1)))
	_sync_preset_dropdown()


func _on_locale_changed(_loc: String, _rtl: bool) -> void:
	_sync_preset_dropdown()
	_refresh_localized_labels()


func _refresh_localized_labels() -> void:
	for i in range(_scroll_labels.size()):
		if is_instance_valid(_scroll_labels[i]):
			_scroll_labels[i].text = tr("SHOWCASE_SCROLL_ITEM") % (i + 1)
	if _stick_readout != null:
		_stick_readout.text = tr("SHOWCASE_STICK_VECTOR") % ["%.2f" % _last_stick_vec.x, "%.2f" % _last_stick_vec.y]


func _on_close_pressed() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.close_ui_showcase()
	closed.emit()


func _apply_orientation_layout(portrait: bool) -> void:
	if _safe != null:
		_safe.base_margin_horizontal = 16 if portrait else 56
		_safe.base_margin_vertical = 18 if portrait else 18
	if _header != null:
		_header.vertical = portrait
	if _title_lbl != null:
		_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if portrait else TextServer.AUTOWRAP_OFF
		_title_lbl.custom_minimum_size = Vector2(520, 0) if portrait else Vector2.ZERO
	if _grid != null:
		_grid.columns = 1 if portrait else 2
	if _c2_split != null:
		_c2_split.vertical = portrait
	if _c3_split != null:
		_c3_split.vertical = portrait
	if _v_slider != null:
		_v_slider.custom_minimum_size = Vector2(44, 100 if portrait else 195)
	if _orient_btn != null:
		_orient_btn.text = "MENU_ORIENT_LANDSCAPE" if portrait else "MENU_ORIENT_PORTRAIT"
		_orient_btn.custom_minimum_size = Vector2(148, 44) if portrait else Vector2(164, 48)
	if _close_btn != null:
		_close_btn.custom_minimum_size = Vector2(148, 44) if portrait else Vector2(164, 48)
	for sb in _showcase_rect_btns:
		if is_instance_valid(sb):
			sb.custom_minimum_size = Vector2(156, 54) if portrait else Vector2(192, 62)
	if _showcase_icon_btn != null:
		_showcase_icon_btn.custom_minimum_size = Vector2(54, 54) if portrait else Vector2(62, 62)
