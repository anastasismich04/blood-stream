extends Node
## What Derrick has found out, what it cost, and what people think of him.
## Definitions live in data (notes, people); progress lives in GameState so
## it saves. Conversations use it through two optional JSON blocks:
##
##   "needs":   conditions, on a choice or a branch
##     { "money": 20,                    he can afford it
##       "item": "id" / "no_item": "id",
##       "intel": "id" / "no_intel": "id",
##       "trust": { "odile": 2 },        at least this much
##       "suspicion": { "odile": 2 },    at least this much
##       "calm": { "odile": 2 } }        suspicion still below this
##   "effects": results, on a line or a choice
##     { "money": -20, "learn": ["id"], "give": ["id"], "take": ["id"],
##       "trust": { "odile": 1 }, "suspicion": { "odile": 1 } }

signal learned(id: String)
signal money_changed(amount: int)

const NOTES_PATH := "res://data/intel/intel.json"
const CURRENCY := "marks"

## True when something changed since the last save.
var dirty := false

var _db: Dictionary = {}


func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(NOTES_PATH))
	if typeof(parsed) == TYPE_DICTIONARY:
		_db = parsed
	else:
		push_error("Investigation: cannot read %s" % NOTES_PATH)
	GameState.flag_changed.connect(func(_f, _v): dirty = true)
	SaveManager.game_saved.connect(func(): dirty = false)
	SaveManager.game_loaded.connect(func(): dirty = false)


# --- notes ----------------------------------------------------------------

func learn(id: String) -> bool:
	if not note_ids().has(id):
		push_error("Investigation: unknown note %s" % id)
		return false
	if knows(id):
		return false
	GameState.intel.append(id)
	dirty = true
	learned.emit(id)
	return true


func knows(id: String) -> bool:
	return id in GameState.intel


func note(id: String) -> Dictionary:
	return (_db.get("notes", {}) as Dictionary).get(id, {})


func note_ids() -> Array:
	return (_db.get("notes", {}) as Dictionary).keys()


## Known notes about a subject ("harlequin", "city", "people"), in the
## order he learned them. slot narrows it to one line of the file.
func known(subject: String, slot := "") -> Array:
	var out: Array = []
	for id in GameState.intel:
		var n := note(id)
		if n.get("subject") == subject and (slot == "" or n.get("slot") == slot):
			out.append(n)
	return out


## The blanks in the file on Harlequin: [{ "id", "title", "empty" }].
func slots() -> Array:
	return _db.get("slots", [])


# --- people ---------------------------------------------------------------

func trust(who: String) -> int:
	return int(_person(who).get("trust", 0))


func suspicion(who: String) -> int:
	return int(_person(who).get("suspicion", 0))


func _person(who: String) -> Dictionary:
	return GameState.people.get(who, {})


func _shift(who: String, what: String, by: int) -> void:
	var p := _person(who).duplicate()
	p[what] = maxi(0, int(p.get(what, 0)) + by)
	GameState.people[who] = p
	dirty = true


# --- money ----------------------------------------------------------------

func can_afford(amount: int) -> bool:
	return GameState.money >= amount


func pay(amount: int) -> void:
	_change_money(-amount)


func money_text() -> String:
	return "%d %s" % [GameState.money, CURRENCY]


func _change_money(by: int) -> void:
	GameState.money = maxi(0, GameState.money + by)
	dirty = true
	money_changed.emit(GameState.money)


# --- used by DialogueManager ----------------------------------------------

func meets(needs: Dictionary) -> bool:
	for key in needs:
		var v: Variant = needs[key]
		var ok := true
		match key:
			"money": ok = can_afford(int(v))
			"item": ok = Inventory.has(str(v))
			"no_item": ok = not Inventory.has(str(v))
			"intel": ok = knows(str(v))
			"no_intel": ok = not knows(str(v))
			"trust":
				for who in v:
					ok = ok and trust(who) >= int(v[who])
			"suspicion":
				for who in v:
					ok = ok and suspicion(who) >= int(v[who])
			"calm":
				for who in v:
					ok = ok and suspicion(who) < int(v[who])
			_:
				push_error("Investigation: unknown condition '%s'" % key)
				ok = false
		if not ok:
			return false
	return true


func apply(effects: Dictionary) -> void:
	for key in effects:
		var v: Variant = effects[key]
		match key:
			"money": _change_money(int(v))
			"learn":
				for id in v:
					learn(str(id))
			"give":
				for id in v:
					Inventory.add(str(id))
				dirty = true
			"take":
				for id in v:
					Inventory.remove(str(id))
				dirty = true
			"trust", "suspicion":
				for who in v:
					_shift(who, key, int(v[who]))
			_: push_error("Investigation: unknown effect '%s'" % key)
