class_name Endings
extends RefCounted
## How a playthrough can end. Data: data/story/endings.json, in order; the
## first one whose "requires" / "needs" hold (as in dialogue) is his.
## Which ones have been found is kept apart from the save, so a new game
## doesn't forget them.

const PATH := "res://data/story/endings.json"

## var, not const, so tests can point at a scratch file.
static var found_path := "user://endings.json"


static func all() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return parsed.endings if typeof(parsed) == TYPE_DICTIONARY else []


static func current() -> Dictionary:
	for e in all():
		if DialogueManager.allowed(e):
			return e
	return {}


## Ids of the endings seen so far, on this computer.
static func found() -> Array:
	if not FileAccess.file_exists(found_path):
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(found_path))
	if typeof(parsed) != TYPE_ARRAY:
		return []
	var ids := all().map(func(e): return e.id)
	return (parsed as Array).filter(func(id): return id in ids)


static func mark(id: String) -> void:
	var ids := found()
	if id in ids:
		return
	ids.append(id)
	var f := FileAccess.open(found_path, FileAccess.WRITE)
	if f == null:
		push_error("Endings: cannot write %s" % found_path)
		return
	f.store_string(JSON.stringify(ids))
