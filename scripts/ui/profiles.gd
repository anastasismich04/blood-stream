class_name Profiles
extends RefCounted
## Derrick's files on people, for the desk. Everything he writes is in
## data/people/profiles.json; this decides what he knows so far.
##   met        flags; any one of them = he has met them (and has a photo)
##   known_by   note ids; any one = he has heard of them, but no photo yet
##   read       his opinion of their character, once met
##   mood       fixed text, for someone who can't have an opinion of him
##   notes      { "text" } or { "intel": note id }
##   loose      things still worth asking or doing
## Notes and loose ends may have "requires" / "needs", as in dialogue, so
## a loose end disappears once it's done or too late.
##   changes    { "requires", then any of role / where / read / mood, or
##              "photo" (another file name) } replaces them
##              once true, later entries winning
## To add someone: an entry there, and assets/ui/photos/<id>.png (44x54).

const PATH := "res://data/people/profiles.json"
const PHOTOS := "res://assets/ui/photos/"


static func people() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return parsed.people if typeof(parsed) == TYPE_DICTIONARY else []


static func has_met(p: Dictionary) -> bool:
	return p.met.any(func(flag): return GameState.get_flag(flag) == true)


static func cards() -> Array:
	var out: Array = []
	for p in people():
		var met := has_met(p)
		if met or p.get("known_by", []).any(func(id): return Investigation.knows(id)):
			out.append(_card(p, met))
	if out.is_empty():
		out.append({ "title": "Blank page", "text": "Nobody yet. A stranger with no friends gets noticed." })
	return out


static func _card(person: Dictionary, met: bool) -> Dictionary:
	var p := person.duplicate()
	for change in p.get("changes", []):
		if DialogueManager.allowed(change):
			p.merge(change, true)
	var facts: Array = [p.role]
	if met:
		facts.append(p.get("mood", mood(p.id)))
	var back := "Where: %s.\n" % p.where
	var notes := _lines(p.notes)
	if not notes.is_empty():
		back += "What I know:\n" + "\n".join(notes) + "\n"
	var loose := _lines(p.loose)
	if not loose.is_empty():
		back += "Loose ends:\n" + "\n".join(loose)
	return {
		"title": p.name,
		"photo": PHOTOS + (str(p.get("photo", p.id)) if met else "unknown") + ".png",
		"facts": facts,
		"text": p.read if met else "Only a name so far. No photograph until I've met them.",
		"back": back.strip_edges(),
	}


static func _lines(entries: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for e in entries:
		if e.has("intel"):
			if Investigation.knows(e.intel):
				out.append("- " + str(Investigation.note(e.intel).text))
		elif DialogueManager.allowed(e):
			out.append("- " + str(e.text))
	return out


## How they feel about him, as far as he can tell.
static func mood(id: String) -> String:
	var liked := Investigation.trust(id)
	var doubted := Investigation.suspicion(id)
	if doubted >= 2:
		return "Doesn't trust me"
	if doubted > 0:
		return "Wary of me"
	if liked >= 2:
		return "Likes me"
	if liked > 0:
		return "Warming to me"
	return "No opinion of me yet"
