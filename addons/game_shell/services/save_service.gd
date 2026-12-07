class_name SaveService
extends Node
## Manages save/load slot operations through a pluggable SaveProvider.

signal slots_updated
signal slot_saved(slot_id: String, meta: Dictionary)
signal slot_loaded(slot_id: String, payload: Dictionary)
signal slot_deleted(slot_id: String)

var _provider: SaveProvider = JsonSaveProvider.new()


func set_provider(provider: SaveProvider) -> void:
	if provider != null:
		_provider = provider
		slots_updated.emit()


func get_provider() -> SaveProvider:
	return _provider


func list_slots() -> Array[Dictionary]:
	return _provider.list_slots()


func has_slot(slot_id: String) -> bool:
	return _provider.has_slot(slot_id)


func has_any_save() -> bool:
	return not _provider.list_slots().is_empty()


func get_latest_slot_id() -> String:
	var slots := _provider.list_slots()
	if slots.is_empty():
		return ""
	return str(slots[0].get("slot_id", ""))


func save_slot(slot_id: String, meta: Dictionary, data: Dictionary, thumbnail: Image = null) -> bool:
	var ok := _provider.save_slot(slot_id, meta, data, thumbnail)
	if ok:
		slot_saved.emit(slot_id, _provider.read_slot_meta(slot_id))
		slots_updated.emit()
	return ok


func load_slot(slot_id: String) -> Dictionary:
	var payload := _provider.load_slot(slot_id)
	if not payload.is_empty():
		slot_loaded.emit(slot_id, payload)
	return payload


func delete_slot(slot_id: String) -> bool:
	var ok := _provider.delete_slot(slot_id)
	if ok:
		slot_deleted.emit(slot_id)
		slots_updated.emit()
	return ok
