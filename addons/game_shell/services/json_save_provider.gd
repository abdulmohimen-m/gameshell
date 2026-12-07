class_name JsonSaveProvider
extends SaveProvider
## Default JSON + PNG thumbnail save slot provider using atomic temp-file writes.

var _base_dir: String = "user://saves"


func _init(base_dir: String = "user://saves") -> void:
	_base_dir = base_dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_base_dir))


func set_base_dir(base_dir: String) -> void:
	_base_dir = base_dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_base_dir))


func list_slots() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var abs_dir := ProjectSettings.globalize_path(_base_dir)
	var dir := DirAccess.open(abs_dir)
	if dir == null:
		return results
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".json"):
			var slot_id := fname.get_basename()
			var meta := read_slot_meta(slot_id)
			if not meta.is_empty():
				results.append(meta)
		fname = dir.get_next()
	dir.list_dir_end()
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("timestamp_unix", 0)) > int(b.get("timestamp_unix", 0))
	)
	return results


func has_slot(slot_id: String) -> bool:
	return FileAccess.file_exists(_json_path(slot_id))


func read_slot_meta(slot_id: String) -> Dictionary:
	var payload := load_slot(slot_id)
	if payload.is_empty():
		return {}
	var meta: Dictionary = payload.get("meta", {}).duplicate(true)
	meta["slot_id"] = slot_id
	return meta


func save_slot(slot_id: String, meta: Dictionary, data: Dictionary, thumbnail: Image = null) -> bool:
	var abs_dir := ProjectSettings.globalize_path(_base_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)

	var enriched_meta := meta.duplicate(true)
	var now_unix := int(Time.get_unix_time_from_system())
	enriched_meta["slot_id"] = slot_id
	enriched_meta["timestamp_unix"] = enriched_meta.get("timestamp_unix", now_unix)
	enriched_meta["timestamp_iso"] = enriched_meta.get("timestamp_iso", Time.get_datetime_string_from_unix_time(int(enriched_meta["timestamp_unix"]), true))

	if thumbnail != null and not thumbnail.is_empty():
		var thumb_path := _thumb_path(slot_id)
		var thumb_abs := ProjectSettings.globalize_path(thumb_path)
		if thumbnail.save_png(thumb_abs) == OK:
			enriched_meta["thumbnail_path"] = thumb_path

	var payload := {
		"version": 1,
		"meta": enriched_meta,
		"data": data,
	}
	var json_text := JSON.stringify(payload, "\t")
	var target_path := _json_path(slot_id)
	var tmp_path := target_path + ".tmp"
	var target_abs := ProjectSettings.globalize_path(target_path)
	var tmp_abs := ProjectSettings.globalize_path(tmp_path)

	var f := FileAccess.open(tmp_abs, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(json_text)
	f.flush()
	f.close()

	if FileAccess.file_exists(target_abs):
		DirAccess.remove_absolute(target_abs)
	return DirAccess.rename_absolute(tmp_abs, target_abs) == OK


func load_slot(slot_id: String) -> Dictionary:
	var path := _json_path(slot_id)
	if not FileAccess.file_exists(path):
		return {}
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {}


func delete_slot(slot_id: String) -> bool:
	var ok := true
	var json_abs := ProjectSettings.globalize_path(_json_path(slot_id))
	if FileAccess.file_exists(json_abs):
		ok = DirAccess.remove_absolute(json_abs) == OK
	var thumb_abs := ProjectSettings.globalize_path(_thumb_path(slot_id))
	if FileAccess.file_exists(thumb_abs):
		DirAccess.remove_absolute(thumb_abs)
	return ok


func _json_path(slot_id: String) -> String:
	return _base_dir.path_join(_sanitize_id(slot_id) + ".json")


func _thumb_path(slot_id: String) -> String:
	return _base_dir.path_join(_sanitize_id(slot_id) + ".png")


func _sanitize_id(slot_id: String) -> String:
	return slot_id.replace("/", "_").replace("\\", "_").replace("..", "_")
