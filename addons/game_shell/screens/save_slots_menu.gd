extends CanvasLayer
## Save/Load Slots modal supporting metadata cards, optional save note, thumbnails, and overwrite/delete confirmation.

signal closed

var _mode: String = "LOAD"
var _root: Control
var _safe: SafeAreaContainer
var _outer_margin: MarginContainer
var _title_label: Label
var _note_input: MobileLineEdit
var _slots_vbox: VBoxContainer
var _close_btn: Button
var _pending_delete_slot: String = ""
var _pending_overwrite_slot: String = ""


func _ready() -> void:
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(_root)
		mm.preset_changed.connect(func(_p: MenuPreset) -> void: _refresh_slots())
		mm.locale_changed.connect(func(_l: String, _rtl: bool) -> void: _refresh_slots())
		mm.orientation_changed.connect(func(_p: bool) -> void: _refresh_slots())


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and is_instance_valid(_root):
		mm.unregister_managed_root(_root)


func open_menu(mode: String = "LOAD") -> void:
	_mode = mode.to_upper()
	_pending_delete_slot = ""
	_pending_overwrite_slot = ""
	_title_label.text = "SAVES_TITLE_SAVE" if _mode == "SAVE" else "SAVES_TITLE_LOAD"
	_note_input.visible = (_mode == "SAVE")
	_refresh_slots()
	visible = true
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.responsive_input_service != null:
		mm.responsive_input_service.ensure_focus(_close_btn)


func close_menu() -> void:
	_pending_delete_slot = ""
	_pending_overwrite_slot = ""
	visible = false
	closed.emit()


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "SaveSlotsRoot"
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
	safe.base_margin_vertical = 36
	_root.add_child(safe)

	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ModalPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(panel)

	_outer_margin = MarginContainer.new()
	_outer_margin.add_theme_constant_override("margin_left", 28)
	_outer_margin.add_theme_constant_override("margin_top", 24)
	_outer_margin.add_theme_constant_override("margin_right", 28)
	_outer_margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(_outer_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	_outer_margin.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	_title_label = Label.new()
	_title_label.text = "SAVES_TITLE_LOAD"
	_title_label.theme_type_variation = &"TitleLabel"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)

	_close_btn = Button.new()
	_close_btn.text = "COMMON_CLOSE"
	_close_btn.theme_type_variation = &"SecondaryButton"
	_close_btn.set_meta(&"mm_sfx_role", "back")
	_close_btn.custom_minimum_size = Vector2(188, 50)
	_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_close_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.close_save_slots()
		else:
			close_menu()
	)
	header.add_child(_close_btn)

	_note_input = MobileLineEdit.new()
	_note_input.placeholder_text = "SAVES_NOTE_PLACEHOLDER"
	_note_input.custom_minimum_size = Vector2(0, 44)
	vbox.add_child(_note_input)

	var scroller := KineticScrollContainer.new()
	scroller.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroller)

	_slots_vbox = VBoxContainer.new()
	_slots_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slots_vbox.add_theme_constant_override("separation", 14)
	scroller.add_child(_slots_vbox)


func _refresh_slots() -> void:
	if _slots_vbox == null:
		return
	for ch in _slots_vbox.get_children():
		ch.queue_free()

	var mm := get_node_or_null("/root/GameShell")
	var portrait: bool = mm != null and mm.is_portrait()
	if _safe != null:
		_safe.base_margin_horizontal = 20 if portrait else 160
		_safe.base_margin_vertical = 20 if portrait else 36
	if _outer_margin != null:
		_outer_margin.add_theme_constant_override("margin_left", 16 if portrait else 28)
		_outer_margin.add_theme_constant_override("margin_right", 16 if portrait else 28)
	if _close_btn != null:
		_close_btn.custom_minimum_size = Vector2(132, 46) if portrait else Vector2(188, 50)
	_slots_vbox.add_theme_constant_override("separation", 14)
	var max_slots: int = mm.config.max_save_slots if (mm != null and mm.config != null) else 6
	var save_svc: SaveService = mm.save_service if mm != null else null
	var active_preset: MenuPreset = mm.get_active_preset() if mm != null else null

	for idx in range(1, max_slots + 1):
		var slot_id := "slot_%d" % idx
		var meta: Dictionary = {}
		var occupied := false
		if save_svc != null and save_svc.has_slot(slot_id):
			meta = save_svc.get_provider().read_slot_meta(slot_id)
			occupied = not meta.is_empty()

		var card := PanelContainer.new()
		card.theme_type_variation = &"CardPanel"
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_slots_vbox.add_child(card)

		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left", 12 if portrait else 18)
		m.add_theme_constant_override("margin_top", 12 if portrait else 14)
		m.add_theme_constant_override("margin_right", 12 if portrait else 18)
		m.add_theme_constant_override("margin_bottom", 12 if portrait else 14)
		card.add_child(m)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12 if portrait else 18)
		m.add_child(row)

		var thumb_frame := PanelContainer.new()
		thumb_frame.theme_type_variation = &"SaveThumbPanel" if occupied else &"SaveThumbEmptyPanel"
		thumb_frame.custom_minimum_size = Vector2(104, 58) if portrait else Vector2(226, 112)
		thumb_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		thumb_frame.clip_contents = true
		row.add_child(thumb_frame)

		var thumb := TextureRect.new()
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		var thumb_path := str(meta.get("thumbnail_path", ""))
		if occupied:
			if not thumb_path.is_empty() and FileAccess.file_exists(thumb_path):
				var img := Image.load_from_file(ProjectSettings.globalize_path(thumb_path))
				if img != null and not img.is_empty():
					thumb.texture = ImageTexture.create_from_image(img)
			if thumb.texture == null and active_preset != null and active_preset.background_texture != null:
				thumb.texture = active_preset.background_texture
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			thumb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			thumb.size_flags_vertical = Control.SIZE_EXPAND_FILL
			thumb_frame.add_child(thumb)
		else:
			var center_wm := CenterContainer.new()
			center_wm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			center_wm.size_flags_vertical = Control.SIZE_EXPAND_FILL
			thumb_frame.add_child(center_wm)
			if active_preset != null and active_preset.emblem_texture != null:
				thumb.texture = active_preset.emblem_texture
			else:
				thumb.texture = ResourceLoader.load("res://icon.svg") as Texture2D
			var wm_sz := active_preset.empty_slot_watermark_size if active_preset != null else 68.0
			thumb.custom_minimum_size = Vector2(54, 54) if portrait else Vector2(wm_sz, wm_sz)
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var bright_wm := active_preset != null and active_preset.empty_slot_bright_watermark
			thumb.modulate = Color(1.0, 1.0, 1.0, 0.98) if bright_wm else Color(0.92, 0.80, 0.50, 0.50)
			center_wm.add_child(thumb)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.custom_minimum_size = Vector2(140, 0)
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_theme_constant_override("separation", 4)
		row.add_child(info)

		var slot_lbl := Label.new()
		slot_lbl.theme_type_variation = &"SubtitleLabel"
		if not occupied and active_preset != null and active_preset.empty_slot_bright_watermark:
			slot_lbl.add_theme_color_override("font_color", active_preset.text_color)
		slot_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var note := str(meta.get("note", ""))
		if occupied:
			slot_lbl.text = "%s %d%s" % [tr("SAVES_SLOT_PREFIX"), idx, (" — " + note) if not note.is_empty() else ""]
		else:
			slot_lbl.text = "%s %d — %s" % [tr("SAVES_SLOT_PREFIX"), idx, tr("SAVES_EMPTY_SLOT")]
		info.add_child(slot_lbl)

		var sub_lbl := Label.new()
		sub_lbl.theme_type_variation = &"MutedLabel"
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if occupied:
			sub_lbl.text = "%s  |  %s" % [str(meta.get("timestamp_iso", "")), str(meta.get("preset_id", ""))]
		else:
			sub_lbl.text = "---"
		info.add_child(sub_lbl)

		var actions: BoxContainer = VBoxContainer.new() if portrait else HBoxContainer.new()
		actions.alignment = BoxContainer.ALIGNMENT_CENTER
		actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		actions.add_theme_constant_override("separation", 8 if portrait else 10)
		row.add_child(actions)

		var confirming_ow := (_mode == "SAVE" and occupied and _pending_overwrite_slot == slot_id)
		var confirming_del := (occupied and _pending_delete_slot == slot_id)

		if not confirming_del:
			var action_btn := Button.new()
			if confirming_ow:
				action_btn.text = "%s (%s)" % [tr("COMMON_CONFIRM"), tr("COMMON_YES")]
			else:
				action_btn.text = "COMMON_SAVE" if _mode == "SAVE" else "COMMON_LOAD"
			action_btn.theme_type_variation = &"PrimaryButton"
			action_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			action_btn.custom_minimum_size = Vector2(132, 46) if portrait else Vector2(188, 50)
			action_btn.disabled = (_mode == "LOAD" and not occupied)
			action_btn.pressed.connect(_on_slot_action.bind(slot_id, occupied))
			actions.add_child(action_btn)

			if confirming_ow:
				var cancel_ow_btn := Button.new()
				cancel_ow_btn.text = "COMMON_NO"
				cancel_ow_btn.theme_type_variation = &"SecondaryButton"
				cancel_ow_btn.set_meta(&"mm_sfx_role", "back")
				cancel_ow_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				cancel_ow_btn.custom_minimum_size = Vector2(110, 46) if portrait else Vector2(124, 50)
				cancel_ow_btn.pressed.connect(func() -> void:
					_pending_overwrite_slot = ""
					_refresh_slots()
				)
				actions.add_child(cancel_ow_btn)

		if occupied and not confirming_ow:
			var del_btn := Button.new()
			del_btn.text = ("%s (%s)" % [tr("COMMON_CONFIRM"), tr("COMMON_YES")]) if confirming_del else "COMMON_DELETE"
			del_btn.theme_type_variation = &"DangerButton"
			del_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			del_btn.custom_minimum_size = Vector2(132, 46) if portrait else Vector2(188, 50)
			del_btn.pressed.connect(_on_slot_delete.bind(slot_id))
			actions.add_child(del_btn)

			if confirming_del:
				var cancel_del_btn := Button.new()
				cancel_del_btn.text = "COMMON_NO"
				cancel_del_btn.theme_type_variation = &"SecondaryButton"
				cancel_del_btn.set_meta(&"mm_sfx_role", "back")
				cancel_del_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				cancel_del_btn.custom_minimum_size = Vector2(110, 46) if portrait else Vector2(124, 50)
				cancel_del_btn.pressed.connect(func() -> void:
					_pending_delete_slot = ""
					_refresh_slots()
				)
				actions.add_child(cancel_del_btn)


func _on_slot_action(slot_id: String, occupied: bool = false) -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm == null:
		return
	if _mode == "SAVE":
		if occupied and _pending_overwrite_slot != slot_id:
			_pending_overwrite_slot = slot_id
			_pending_delete_slot = ""
			_refresh_slots()
			return
		_pending_overwrite_slot = ""
		var note := _note_input.text.strip_edges() if _note_input != null else ""
		await mm.save_game(slot_id, note, true)
		_refresh_slots()
	else:
		await mm.load_game(slot_id)


func _on_slot_delete(slot_id: String) -> void:
	if _pending_delete_slot != slot_id:
		_pending_delete_slot = slot_id
		_pending_overwrite_slot = ""
		_refresh_slots()
		return
	_pending_delete_slot = ""
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.delete_save(slot_id)
	_refresh_slots()
