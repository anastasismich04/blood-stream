class_name Questions
extends RefCounted
## What the player should be able to answer by now, in Derrick's words.
## Data: data/story/questions.json
##   show      when the question is on the page ("requires" / "needs", as in
##             dialogue)
##   answers   his conclusion so far; the last one that applies is used
##   clues     { "text", + requires / needs } once found. Until then, an
##             optional "hint" { "text", + requires / needs } fills the gap
## and data/story/recap.json: "Where was I?", the last entry that applies.
## He writes what he wants to believe, so an answer is not always true.

const PATH := "res://data/story/questions.json"
const RECAP_PATH := "res://data/story/recap.json"


static func all() -> Array:
	return _load(PATH, "questions")


static func recap_entries() -> Array:
	return _load(RECAP_PATH, "recap")


## { "last", "next" }, or empty at the very start.
static func recap() -> Dictionary:
	return _last_allowed(recap_entries())


static func cards() -> Array:
	var out: Array = []
	var now := recap()
	if not now.is_empty():
		out.append({ "title": "Where was I?", "text": "%s\n\nNext: %s" % [now.last, now.next] })
	for q in all():
		if DialogueManager.allowed(q.get("show", {})):
			out.append(_card(q))
	return out


static func _card(q: Dictionary) -> Dictionary:
	var found := PackedStringArray()
	var gaps := PackedStringArray()
	for c in q.clues:
		if DialogueManager.allowed(c):
			found.append("- " + str(c.text))
		elif c.has("hint") and DialogueManager.allowed(c.hint):
			gaps.append("? " + str(c.hint.text))
	var text := str(_last_allowed(q.answers).get("text", "No idea yet."))
	if not gaps.is_empty():
		text += "\n\nI've missed something."
	return { "title": q.title, "text": text, "back": "\n".join(found + gaps) }


static func _last_allowed(entries: Array) -> Dictionary:
	var out := {}
	for e in entries:
		if DialogueManager.allowed(e):
			out = e
	return out


static func _load(path: String, key: String) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed[key] if typeof(parsed) == TYPE_DICTIONARY else []
