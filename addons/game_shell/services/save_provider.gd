class_name SaveProvider
extends RefCounted
## Abstract storage provider interface for decoupled SaveSlotsMenu integration.


func list_slots() -> Array[Dictionary]:
	return []


func has_slot(_slot_id: String) -> bool:
	return false


func read_slot_meta(_slot_id: String) -> Dictionary:
	return {}


func save_slot(_slot_id: String, _meta: Dictionary, _data: Dictionary, _thumbnail: Image = null) -> bool:
	return false


func load_slot(_slot_id: String) -> Dictionary:
	return {}


func delete_slot(_slot_id: String) -> bool:
	return false
