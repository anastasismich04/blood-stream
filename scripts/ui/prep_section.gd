class_name PrepSection
extends RefCounted
## One tab of the desk (PrepScreen): a title and a stack of cards.
## A card is { "title", "text" } plus, optionally:
##   "document": id    confirm opens it
##   "talk": id        confirm leaves the desk and plays this dialogue
##   "pos": Vector2    a place on the map (sections with a map only)
##   "photo": path     a photograph, with "facts" (short lines) beside it
##   "back": String    longer notes; confirm turns the card over
## To add a section, write a function that returns its cards and add a line
## to all().

const PLACES_PATH := "res://data/map/places.json"

var id := ""
var title := ""
var has_map := false
var _cards: Callable


func _init(p_id: String, p_title: String, cards_from: Callable, p_has_map := false) -> void:
	id = p_id
	title = p_title
	_cards = cards_from
	has_map = p_has_map


func cards() -> Array:
	return _cards.call()


static func all() -> Array[PrepSection]:
	return [
		PrepSection.new("contract", "CONTRACT", _contract),
		PrepSection.new("questions", "QUESTIONS", Questions.cards),
		PrepSection.new("harlequin", "HARLEQUIN", _harlequin),
		PrepSection.new("city", "THE CITY", _notes.bind("city", "Nothing yet. I know how to park here. That's about it.")),
		PrepSection.new("people", "PEOPLE", Profiles.cards),
		PrepSection.new("money", "MONEY", _money),
		PrepSection.new("map", "MAP", _map, true),
		PrepSection.new("documents", "DOCUMENTS", _documents),
		PrepSection.new("room", "THE ROOM", _room),
	]


static func _contract() -> Array:
	return [{ "title": "The Contract", "document": "contract_harlequin",
		"text": "A name, a title and a number. The number is very detailed." }]


## One overview of what's missing, then a card per line that has something.
static func _harlequin() -> Array:
	var overview := ""
	var out: Array = []
	for s in Investigation.slots():
		var notes := Investigation.known("harlequin", s.id)
		overview += "%s: %s\n" % [s.title, ("nothing" if notes.is_empty() else "%d noted" % notes.size())]
		for n in notes:
			out.append({ "title": s.title, "text": n.text })
	out.push_front({ "title": "What I have on him", "text": overview.strip_edges() })
	return out


static func _notes(subject: String, empty: String) -> Array:
	var out: Array = []
	for n in Investigation.known(subject):
		out.append({ "title": n.title, "text": n.text })
	return out if not out.is_empty() else [{ "title": "Blank page", "text": empty }]


static func _money() -> Array:
	var now := "In hand: %s\nRoom six, each day: %s\n" % [Wallet.text(), Wallet.text(Wallet.rent())]
	if GameState.rent_owed > 0:
		now += "Owed to the motel: %s\n" % Wallet.text(GameState.rent_owed)
	if GameState.get_flag("owes_tomas_wine") == true:
		now += "Owed to Tomas: two crates of red\n"
	now += "Owed to me: two million. Eventually."
	var spent := ""
	for line in GameState.ledger:
		spent += "%+d  %s\n" % [int(line.by), line.label]
	return [{ "title": "What I'm worth", "text": now },
		{ "title": "Where it went", "text": spent.strip_edges() if spent != "" else "Nowhere yet. Give it an hour." }]


static func _map() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACES_PATH))
	var out: Array = []
	for p in parsed.places:
		if p.has("flag") and GameState.get_flag(p.flag) != true:
			continue
		out.append({ "title": p.title, "text": p.text, "pos": Vector2(p.pos[0], p.pos[1]) })
	return out


static func _documents() -> Array:
	var out: Array = []
	for item_id in Inventory.items():
		var item := Inventory.get_item(item_id)
		if item.has("document"):
			out.append({ "title": item.name, "text": item.description, "document": item.document })
	return out


static func _room() -> Array:
	return [{ "title": "Room six", "talk": "motel_look_around",
		"text": "Four walls I haven't checked properly. Bad habit, not checking." }]
