extends CanvasLayer
## Async threaded loading screen featuring localized tips and dual horizontal + circular progress bars.

const TIP_KEYS := ["LOADING_TIP_1", "LOADING_TIP_2", "LOADING_TIP_3"]

var _root: Control
var _safe: SafeAreaContainer
var _card: PanelContainer
var _card_margin: MarginContainer
var _top_row: BoxContainer
var _text_col: VBoxContainer
var _title_lbl: Label
var _progress_bar: ProgressBar
var _circular_bar: CircularProgressBar
var _tip_label: Label
var _pct_label: Label


func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(_root)
		mm.preset_changed.connect(_on_preset_changed)
		mm.orientation_changed.connect(_on_orientation_changed)
		_apply_layout()


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and is_instance_valid(_root):
		mm.unregister_managed_root(_root)


func show_loading() -> void:
	_tip_label.text = TIP_KEYS[randi() % TIP_KEYS.size()]
	set_progress(0.0)
	_apply_layout()
	visible = true


func hide_loading() -> void:
	visible = false


func set_progress(ratio: float) -> void:
	var clamped := clampf(ratio, 0.0, 1.0)
	var pct := clamped * 100.0
	if _progress_bar != null:
		_progress_bar.value = pct
	if _circular_bar != null:
		_circular_bar.value = pct
	if _pct_label != null:
		_pct_label.text = "%d%%" % roundi(pct)


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "LoadingRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var bg := MenuBackground.new()
	_root.add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.03, 0.06, 0.55)
	_root.add_child(shade)

	var safe := SafeAreaContainer.new()
	_safe = safe
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.base_margin_horizontal = 64
	safe.base_margin_vertical = 48
	_root.add_child(safe)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(center)

	var card := PanelContainer.new()
	_card = card
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = Vector2(690, 0)
	center.add_child(card)

	_card_margin = MarginContainer.new()
	_card_margin.add_theme_constant_override("margin_left", 36)
	_card_margin.add_theme_constant_override("margin_top", 32)
	_card_margin.add_theme_constant_override("margin_right", 36)
	_card_margin.add_theme_constant_override("margin_bottom", 32)
	card.add_child(_card_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	_card_margin.add_child(vbox)

	_top_row = BoxContainer.new()
	_top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_row.add_theme_constant_override("separation", 24)
	vbox.add_child(_top_row)

	_circular_bar = CircularProgressBar.new()
	_circular_bar.custom_minimum_size = Vector2(138, 138)
	_circular_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_circular_bar.show_percentage = true
	_top_row.add_child(_circular_bar)

	_text_col = VBoxContainer.new()
	_text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_text_col.add_theme_constant_override("separation", 4)
	_top_row.add_child(_text_col)

	var title := Label.new()
	_title_lbl = title
	title.text = "LOADING_TITLE"
	title.theme_type_variation = &"TitleLabel"
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_text_col.add_child(title)

	_pct_label = Label.new()
	_pct_label.text = "0%"
	_pct_label.theme_type_variation = &"SubtitleLabel"
	_text_col.add_child(_pct_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(_progress_bar)

	_tip_label = Label.new()
	_tip_label.text = "LOADING_TIP_1"
	_tip_label.theme_type_variation = &"MutedLabel"
	_tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_tip_label)


func _on_preset_changed(_preset: MenuPreset) -> void:
	_apply_layout()


func _on_orientation_changed(_portrait: bool) -> void:
	_apply_layout()


func _apply_layout() -> void:
	var mm := get_node_or_null("/root/GameShell")
	var preset: MenuPreset = mm.get_active_preset() if mm != null else null
	var portrait: bool = mm != null and mm.is_portrait()

	var base_card := preset.loading_card_min_size if preset != null else Vector2(690, 0)
	var base_ring := preset.loading_ring_size if preset != null else 138.0

	if _safe != null:
		_safe.base_margin_horizontal = 24 if portrait else 64
		_safe.base_margin_vertical = 28 if portrait else 48
	if _card_margin != null:
		var pad_h := 24 if portrait else 36
		var pad_v := 24 if portrait else 32
		_card_margin.add_theme_constant_override("margin_left", pad_h)
		_card_margin.add_theme_constant_override("margin_top", pad_v)
		_card_margin.add_theme_constant_override("margin_right", pad_h)
		_card_margin.add_theme_constant_override("margin_bottom", pad_v)
	if _top_row != null:
		_top_row.vertical = portrait
		_top_row.add_theme_constant_override("separation", 16 if portrait else 24)
	if _card != null:
		_card.custom_minimum_size = Vector2(minf(base_card.x, 640.0), 0) if portrait else base_card
	if _circular_bar != null:
		var rsz := minf(base_ring, 148.0) if portrait else base_ring
		_circular_bar.custom_minimum_size = Vector2(rsz, rsz)
	if _title_lbl != null:
		_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if portrait else HORIZONTAL_ALIGNMENT_LEFT
		_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if portrait else TextServer.AUTOWRAP_OFF
		if portrait and preset != null:
			_title_lbl.add_theme_font_size_override("font_size", preset.portrait_title_font_size)
		elif base_ring < 160.0:
			_title_lbl.add_theme_font_size_override("font_size", 48)
		else:
			_title_lbl.remove_theme_font_size_override("font_size")
	if _pct_label != null:
		_pct_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if portrait else HORIZONTAL_ALIGNMENT_LEFT
