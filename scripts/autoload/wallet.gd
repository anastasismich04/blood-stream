extends Node
## Derrick's money: prices, wages, rent, and a short ledger of where it
## went. Every amount lives in data/economy/economy.json, so balancing the
## game means editing that one file. Progress lives in GameState.
##
## The balance to keep (tests/test_city.gd checks it):
##  - the cheapest way to the lead works on starting money alone
##  - doing every job still doesn't buy everything on the first night
##  - later nights earn a little more than the rent: never stuck, never rich

signal changed(amount: int, by: int)

const PATH := "res://data/economy/economy.json"
const CURRENCY := "marks"
const LEDGER_LINES := 6
## Flags starting with this are forgotten when he sleeps (daily jobs).
const NIGHTLY := "nightly_"
## Things that go back to their owner if he sleeps on them.
const NIGHTLY_ITEMS := ["halloran_crate"]

var _db: Dictionary = {}


func _enter_tree() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) == TYPE_DICTIONARY:
		_db = parsed
	else:
		push_error("Wallet: cannot read %s" % PATH)
	GameState.money = start_money()


func start_money() -> int:
	return int(_db.get("start", 0))


func price(key: String) -> int:
	return _amount("prices", key)


func wage(key: String) -> int:
	return _amount("wages", key)


func rent() -> int:
	var raised: bool = GameState.get_flag("pell_reach") == true and GameState.get_flag("favour_paid") != true
	return int(_db.get("rent_raised" if raised else "rent", 0))


func has_entry(kind: String, key: String) -> bool:
	return (_db.get(kind, {}) as Dictionary).has(key)


func can_afford(amount: int) -> bool:
	return GameState.money >= amount


## Pay a listed price. False (and nothing happens) if he can't.
func pay(key: String) -> bool:
	if not has_entry("prices", key) or not can_afford(price(key)):
		return false
	_move(-price(key), str(_db.prices[key].label))
	return true


func earn(key: String) -> void:
	if has_entry("wages", key):
		_move(wage(key), str(_db.wages[key].label))
	else:
		push_error("Wallet: unknown wage %s" % key)


## Taken while he sleeps. What he can't cover goes on the slate with the rent.
func fine(key: String) -> void:
	if not has_entry("fines", key):
		push_error("Wallet: unknown fine %s" % key)
	elif can_afford(_amount("fines", key)):
		_move(-_amount("fines", key), str(_db.fines[key].label))
	else:
		GameState.rent_owed += _amount("fines", key)
		Investigation.dirty = true


func text(amount := GameState.money) -> String:
	return "%d %s" % [amount, CURRENCY.trim_suffix("s") if absi(amount) == 1 else CURRENCY]


## Sleep through the day: rent falls due, daily jobs come round again.
## If he can't cover all of it, it goes on the slate with a late fee.
func new_night() -> void:
	GameState.night += 1
	if GameState.rent_owed > 0:
		GameState.rent_owed += int(_db.get("late_fee", 0))
	GameState.rent_owed += rent()
	if can_afford(GameState.rent_owed):
		var due := GameState.rent_owed
		GameState.rent_owed = 0
		_move(-due, "Room six")
	for flag in GameState.flags.keys():
		if str(flag).begins_with(NIGHTLY):
			GameState.flags.erase(flag)
	for id in NIGHTLY_ITEMS:
		Inventory.remove(id)


func _amount(kind: String, key: String) -> int:
	if not has_entry(kind, key):
		push_error("Wallet: nothing called '%s' in %s" % [key, kind])
		return 0
	return int(_db[kind][key].amount)


func _move(by: int, label: String) -> void:
	GameState.money += by
	GameState.ledger.push_front({ "label": label, "by": by })
	GameState.ledger.resize(mini(GameState.ledger.size(), LEDGER_LINES))
	Investigation.dirty = true
	changed.emit(GameState.money, by)
