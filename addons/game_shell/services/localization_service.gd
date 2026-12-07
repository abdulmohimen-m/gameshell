class_name LocalizationService
extends Node
## Manages TranslationServer locales, CSV fallback loading, and automatic RTL layout mirroring.

signal locale_changed(locale: String, is_rtl: bool)

const CSV_PATH := "res://addons/game_shell/localization/translations.csv"
const RTL_PREFIXES := ["ar", "he", "fa", "ur"]

var _current_locale: String = "en"
var _managed_roots: Array[Control] = []
var _csv_loaded: bool = false


func ensure_translations_loaded() -> void:
	if _csv_loaded:
		return
	_csv_loaded = true
	if not FileAccess.file_exists(CSV_PATH):
		return
	var file := FileAccess.open(CSV_PATH, FileAccess.READ)
	if file == null:
		return
	var header := file.get_csv_line()
	if header.size() < 2:
		return

	var translations_by_col: Dictionary = {}
	for col in range(1, header.size()):
		var loc := header[col].strip_edges()
		if loc.is_empty():
			continue
		var tr_res := Translation.new()
		tr_res.locale = loc
		translations_by_col[col] = tr_res

	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 2:
			continue
		var key := row[0].strip_edges()
		if key.is_empty():
			continue
		for col in translations_by_col.keys():
			if col < row.size():
				var val := row[col]
				if not val.is_empty():
					(translations_by_col[col] as Translation).add_message(key, val)

	for tr_res in translations_by_col.values():
		TranslationServer.add_translation(tr_res)


func register_managed_root(root: Control) -> void:
	if root == null:
		return
	if not _managed_roots.has(root):
		_managed_roots.append(root)
	_apply_direction_to_control(root, is_locale_rtl(_current_locale))


func unregister_managed_root(root: Control) -> void:
	_managed_roots.erase(root)


func set_locale(locale_code: String) -> void:
	ensure_translations_loaded()
	_current_locale = locale_code if not locale_code.is_empty() else "en"
	TranslationServer.set_locale(_current_locale)
	var rtl := is_locale_rtl(_current_locale)
	_cleanup_invalid_roots()
	for root in _managed_roots:
		_apply_direction_to_control(root, rtl)
	locale_changed.emit(_current_locale, rtl)


func get_locale() -> String:
	return _current_locale


func is_rtl() -> bool:
	return is_locale_rtl(_current_locale)


func is_locale_rtl(locale_code: String) -> bool:
	var lower := locale_code.to_lower()
	for prefix in RTL_PREFIXES:
		if lower == prefix or lower.begins_with(prefix + "_"):
			return true
	return false


func _apply_direction_to_control(ctrl: Control, rtl: bool) -> void:
	ctrl.layout_direction = Control.LAYOUT_DIRECTION_RTL if rtl else Control.LAYOUT_DIRECTION_LTR
	_sync_option_popups_direction(ctrl, rtl)


func _sync_option_popups_direction(node: Node, rtl: bool) -> void:
	if node is OptionButton:
		var popup := (node as OptionButton).get_popup()
		if popup != null:
			popup.set_layout_direction(Window.LAYOUT_DIRECTION_RTL if rtl else Window.LAYOUT_DIRECTION_LTR)
	for child in node.get_children():
		_sync_option_popups_direction(child, rtl)


func _cleanup_invalid_roots() -> void:
	var valid: Array[Control] = []
	for r in _managed_roots:
		if is_instance_valid(r):
			valid.append(r)
	_managed_roots = valid
