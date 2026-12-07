extends Control
## Boot splash screen with configurable multi-slide sequence, skippable input, and smooth handoff into MainMenu.

@export var hold_seconds: float = 1.8
@export var skippable: bool = true
@export var extra_slides: Array[Dictionary] = []

var _safe: SafeAreaContainer
var _panel: PanelContainer
var _icon_rect: TextureRect
var _presenter_lbl: Label
var _title_lbl: Label
var _hint_lbl: Label
var _bottom_spacer: Control
var _finished: bool = false
var _slide_tween: Tween


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(self)
		mm.preset_changed.connect(_on_preset_changed)
		mm.orientation_changed.connect(_on_orientation_changed)
		if mm.config != null:
			skippable = mm.config.splash_skippable
		_apply_preset_and_orientation()
		if mm.config != null and not mm.config.splash_enabled:
			call_deferred("_advance_to_main_menu")
			return
	_run_sequence()


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.unregister_managed_root(self)


func _input(event: InputEvent) -> void:
	if _finished or not skippable:
		return
	if event is InputEventKey and event.is_pressed():
		_advance_to_main_menu()
	elif event is InputEventMouseButton and event.is_pressed():
		_advance_to_main_menu()
	elif event is InputEventScreenTouch and event.is_pressed():
		_advance_to_main_menu()
	elif event is InputEventJoypadButton and event.is_pressed():
		_advance_to_main_menu()


func _build_ui() -> void:
	var bg := MenuBackground.new()
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.03, 0.06, 0.45)
	add_child(shade)

	_safe = SafeAreaContainer.new()
	_safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	_safe.base_margin_horizontal = 48
	_safe.base_margin_vertical = 36
	add_child(_safe)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_safe.add_child(center)

	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"ModalPanel"
	_panel.modulate.a = 0.0
	_panel.custom_minimum_size = Vector2(540, 0)
	center.add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_bottom", 38)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	_icon_rect = TextureRect.new()
	_icon_rect.texture = ResourceLoader.load("res://icon.svg") as Texture2D
	_icon_rect.custom_minimum_size = Vector2(116, 116)
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(_icon_rect)

	var presenter := Label.new()
	_presenter_lbl = presenter
	presenter.text = "SPLASH_PRESENTING"
	presenter.theme_type_variation = &"SubtitleLabel"
	presenter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	presenter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(presenter)

	var title := Label.new()
	_title_lbl = title
	title.text = "APP_TITLE"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title)

	_bottom_spacer = Control.new()
	_bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bottom_spacer.visible = false
	vbox.add_child(_bottom_spacer)

	var hint := Label.new()
	_hint_lbl = hint
	hint.text = "SPLASH_SKIP"
	hint.theme_type_variation = &"MutedLabel"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(hint)


func _on_preset_changed(_preset: MenuPreset) -> void:
	_apply_preset_and_orientation()


func _on_orientation_changed(_portrait: bool) -> void:
	_apply_preset_and_orientation()


func _apply_preset_and_orientation() -> void:
	if _icon_rect == null:
		return
	var mm := get_node_or_null("/root/GameShell")
	var preset: MenuPreset = mm.get_active_preset() if mm != null else null
	var portrait: bool = mm != null and mm.is_portrait()

	if _safe != null:
		_safe.base_margin_horizontal = 24 if portrait else 48
		_safe.base_margin_vertical = 24 if portrait else 36

	var has_emblem := preset != null and preset.emblem_texture != null
	if has_emblem:
		_icon_rect.texture = preset.emblem_texture
		var base_panel := preset.splash_panel_min_size
		var max_w := 640.0 if portrait else base_panel.x
		var icon_dim := 188.0 if portrait else 236.0
		_icon_rect.custom_minimum_size = Vector2(icon_dim, icon_dim)
		if _panel != null:
			_panel.custom_minimum_size = Vector2(minf(base_panel.x, max_w), base_panel.y if not portrait else minf(base_panel.y, 680.0))
		if preset.splash_vertical_plaque:
			if _title_lbl != null:
				_title_lbl.custom_minimum_size = Vector2(minf(420.0, max_w - 90.0), 0)
				_title_lbl.add_theme_font_size_override("font_size", 42 if portrait else 48)
				_title_lbl.add_theme_constant_override("line_spacing", -4)
			if _hint_lbl != null:
				_hint_lbl.custom_minimum_size = Vector2(minf(300.0, max_w - 90.0), 0)
				_hint_lbl.add_theme_font_size_override("font_size", 22 if portrait else 25)
			if _bottom_spacer != null:
				_bottom_spacer.visible = true
		else:
			if _title_lbl != null:
				_title_lbl.custom_minimum_size = Vector2(minf(680.0, max_w - 96.0), 0)
				if portrait:
					_title_lbl.add_theme_font_size_override("font_size", preset.portrait_title_font_size)
				else:
					_title_lbl.remove_theme_font_size_override("font_size")
				_title_lbl.remove_theme_constant_override("line_spacing")
			if _hint_lbl != null:
				_hint_lbl.custom_minimum_size = Vector2.ZERO
				_hint_lbl.remove_theme_font_size_override("font_size")
			if _bottom_spacer != null:
				_bottom_spacer.visible = false
	else:
		_icon_rect.texture = ResourceLoader.load("res://icon.svg") as Texture2D
		_icon_rect.custom_minimum_size = Vector2(116, 116)
		if _panel != null:
			_panel.custom_minimum_size = Vector2(minf(540.0, 640.0 if portrait else 540.0), 0)
		if _title_lbl != null:
			_title_lbl.custom_minimum_size = Vector2.ZERO
			_title_lbl.remove_theme_font_size_override("font_size")
			_title_lbl.remove_theme_constant_override("line_spacing")
		if _hint_lbl != null:
			_hint_lbl.custom_minimum_size = Vector2.ZERO
			_hint_lbl.remove_theme_font_size_override("font_size")
		if _bottom_spacer != null:
			_bottom_spacer.visible = false


func _collect_slides() -> Array[Dictionary]:
	var mm := get_node_or_null("/root/GameShell")
	var preset: MenuPreset = mm.get_active_preset() if mm != null else null
	var default_icon: Texture2D = preset.emblem_texture if (preset != null and preset.emblem_texture != null) else (ResourceLoader.load("res://icon.svg") as Texture2D)
	var result: Array[Dictionary] = []
	var cfg_slides: Array[Dictionary] = mm.config.splash_slides if (mm != null and mm.config != null) else []
	var configured := extra_slides if not extra_slides.is_empty() else cfg_slides
	if not configured.is_empty():
		for s in configured:
			result.append(s)
	else:
		result.append({
			"icon": default_icon,
			"subtitle": "SPLASH_PRESENTING",
			"title": "APP_TITLE",
			"hold_seconds": hold_seconds,
		})
	return result


func _apply_slide(slide: Dictionary) -> void:
	if _presenter_lbl != null:
		_presenter_lbl.text = str(slide.get("subtitle", "SPLASH_PRESENTING"))
	if _title_lbl != null:
		_title_lbl.text = str(slide.get("title", "APP_TITLE"))
	if _icon_rect != null and slide.has("icon"):
		var ic: Variant = slide.get("icon")
		if ic is Texture2D:
			_icon_rect.texture = ic
		elif ic is String and not String(ic).is_empty() and ResourceLoader.exists(String(ic)):
			_icon_rect.texture = ResourceLoader.load(String(ic)) as Texture2D


func _run_sequence() -> void:
	var slide_list := _collect_slides()
	if not slide_list.is_empty():
		_apply_slide(slide_list[0])
	if DisplayServer.get_name() == "headless":
		_panel.modulate.a = 1.0
		return
	_slide_tween = create_tween()
	for i in range(slide_list.size()):
		var s := slide_list[i]
		var dur := float(s.get("hold_seconds", hold_seconds))
		if i > 0:
			_slide_tween.tween_callback(_apply_slide.bind(s))
		_slide_tween.tween_property(_panel, "modulate:a", 1.0, 0.50).set_trans(Tween.TRANS_SINE)
		_slide_tween.tween_interval(maxf(0.1, dur))
		if i < slide_list.size() - 1:
			_slide_tween.tween_property(_panel, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_SINE)
	_slide_tween.tween_callback(_advance_to_main_menu)


func _advance_to_main_menu() -> void:
	if _finished:
		return
	_finished = true
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.has_method("show_main_menu"):
		mm.show_main_menu()
