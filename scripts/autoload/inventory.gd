extends Node
## What Derrick carries. Item definitions live in res://data/items/items.json;
## the list of held item ids lives in GameState.inventory so it saves.

signal item_added(id: String)
signal item_removed(id: String)

const ITEMS_PATH := "res://data/items/items.json"

var _db: Dictionary = {}


func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ITEMS_PATH))
	if typeof(parsed) == TYPE_DICTIONARY:
		_db = parsed
	else:
		push_error("Inventory: cannot read %s" % ITEMS_PATH)


func add(id: String) -> bool:
	if not _db.has(id):
		push_error("Inventory: unknown item %s" % id)
		return false
	if has(id):
		return false
	GameState.inventory.append(id)
	item_added.emit(id)
	return true


func remove(id: String) -> bool:
	if not has(id):
		return false
	GameState.inventory.erase(id)
	item_removed.emit(id)
	return true


func has(id: String) -> bool:
	return id in GameState.inventory


func items() -> Array:
	return GameState.inventory.duplicate()


func get_item(id: String) -> Dictionary:
	return _db.get(id, {})
