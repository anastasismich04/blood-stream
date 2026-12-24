extends "res://tests/test_runner.gd"
## The first evening in the City: desk, Tallow Street, the Mute Bell, and
## every way of getting the first lead. Starts in the motel room, so it
## doesn't depend on the earlier story.


## Parts can run side by side: city (the rules, or city1 to city4), evening, pell, favour
## night, funeral, visit, brother, lair, chair, cough, desk, friday, hour, stand,
## step, spare, last, ends, cross and doorways (played).
func _part() -> String:
	var args := OS.get_cmdline_user_args()
	return args[0] if args.size() > 0 else "city_all"


func _run(part: String) -> void:
	if part in ["city", "city_all"]:
		_test_rules()
	if part in ["city1", "city2", "city3", "city4"]:
		_test_rules(int(part.right(1)))
	if part in ["cross", "city_all"]:
		await _test_crossings()
	if part in ["doorways", "city_all"]:
		await _test_doorways()
	if part in ["evening", "city_all"]:
		await _test_evening()
	if part in ["pell", "city_all"]:
		await _test_pell_played()
	if part in ["favour", "city_all"]:
		await _test_favour_played()
	if part in ["night", "city_all"]:
		await _test_night_played()
	if part in ["funeral", "city_all"]:
		await _test_funeral_played()
	if part in ["visit", "city_all"]:
		await _test_visit_played()
	if part in ["brother", "city_all"]:
		await _test_brother_played()
	if part in ["lair", "city_all"]:
		await _test_lair_played()
	if part in ["chair", "city_all"]:
		await _test_chair_played()
	if part in ["cough", "city_all"]:
		await _test_cough_played()
	if part in ["desk", "city_all"]:
		await _test_desk_played()
	if part in ["friday", "city_all"]:
		await _test_friday_played()
	if part in ["hour", "city_all"]:
		await _test_hour_played()
	if part in ["stand", "city_all"]:
		await _test_stand_played()
	if part in ["step", "city_all"]:
		await _test_step_played()
	if part in ["spare", "city_all"]:
		await _test_spare_played()
	if part in ["last", "city_all"]:
		await _test_last_played()
	if part in ["ends", "city_all"]:
		await _test_ends_played()


## All the rules, or one quarter of them (city1 to city4).
func _test_rules(quarter := 0) -> void:
	var rules: Array[Callable] = [
		_test_story_data,
		_test_investigation,
		_test_ways_to_the_lead,
		_test_money,
		_test_ways_with_rook,
		_test_pell,
		_test_favour,
		_test_licence,
		_test_funeral,
		_test_visit,
		_test_brother,
		_test_lair,
		_test_chair,
		_test_respect,
		_test_inspector,
		_test_friday,
		_test_hour,
		_test_stand,
		_test_step,
		_test_last_night,
		_test_endings,
		_test_reminders,
		_test_profiles,
		_test_questions,
	]
	for i in rules.size():
		if quarter == 0 or i % 4 == quarter - 1:
			rules[i].call()


# --- data -----------------------------------------------------------------

## Every conversation: links lead somewhere, ids exist, nobody can get
## stuck, and answers fit on screen even with the largest text.
func _test_story_data() -> void:
	print("Story data")
	var bad: Array = []
	var was := Fonts.body_size
	Fonts.body_size = Fonts.TEXT_SIZES["LARGE"]
	var box: DialogueBox = GameUI.dialogue_box
	box._layout()
	for file in DirAccess.get_files_at("res://data/dialogue"):
		if not file.ends_with(".json"):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/" + file))
		if typeof(parsed) != TYPE_DICTIONARY:
			bad.append(file + ": unreadable")
			continue
		var d: Dictionary = parsed
		var nodes: Dictionary = d.nodes
		if d.id != file.get_basename() or not nodes.has(d.start):
			bad.append(file + ": id/start")
		for key in nodes:
			var n: Dictionary = nodes[key]
			var links: Array = [n] + n.get("choices", []) + n.get("branches", [])
			for l in links:
				if l.get("next", "") != "" and not nodes.has(l.next):
					bad.append("%s/%s -> %s" % [file, key, l.next])
				var fx: Dictionary = l.get("effects", {})
				if l.has("cost") and not Wallet.has_entry("prices", str(l.cost)):
					bad.append("%s/%s: price %s" % [file, key, l.cost])
				if fx.has("fine") and not Wallet.has_entry("fines", str(fx.fine)):
					bad.append("%s/%s: fine %s" % [file, key, fx.fine])
				if fx.has("earn") and not Wallet.has_entry("wages", str(fx.earn)):
					bad.append("%s/%s: wage %s" % [file, key, fx.earn])
				var needs: Dictionary = l.get("needs", {})
				for id in fx.get("learn", []) + [needs.get("intel"), needs.get("no_intel")]:
					if id != null and Investigation.note(id).is_empty():
						bad.append("%s/%s: note %s" % [file, key, id])
				for id in fx.get("give", []) + fx.get("take", []) + [needs.get("item"), needs.get("no_item")]:
					if id != null and Inventory.get_item(id).is_empty():
						bad.append("%s/%s: item %s" % [file, key, id])
			if n.has("picture") and not PictureLayer.exists(n.picture):
				bad.append("%s/%s: picture %s" % [file, key, n.picture])
			if n.has("choices"):
				var free := false
				for c in n.choices:
					free = free or not (c.has("cost") or c.has("needs") or c.has("requires"))
					var t: String = c.text + (" (%s)" % Wallet.text(Wallet.price(c.cost)) if c.has("cost") else "")
					if Fonts.BODY.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.body_size).x + 32 > box.box.size.x:
						bad.append("%s/%s: too wide: %s" % [file, key, t])
				if not free:
					bad.append("%s/%s: no way out" % [file, key])
				if box.box.position.y - 14 - (mini(5, n.choices.size()) * (Fonts.body_line_h() + 2) + 8) < 0:
					bad.append("%s/%s: too tall" % [file, key])
	check(bad.is_empty(), "conversations are sound %s" % [bad])

	# Desk cards, all notes and documents known, largest text.
	GameState.reset()
	for id in Investigation.note_ids():
		GameState.intel.append(id)
	for id in ["contract_harlequin", "fake_id", "newspaper", "odile_letter", "odile_notebook"]:
		Inventory.add(id)
		check(DocumentViewer.load_document(id).has("body"), "document %s loads" % id)
	GameState.rent_owed = 12
	for i in Wallet.LEDGER_LINES:
		Wallet.earn("crate_first")
	for f in ["tallow_seen", "bar_seen", "lead_rook", "owes_tomas_wine"]:
		GameState.set_flag(f)
	for p in Profiles.people():
		GameState.set_flag(p.met[0])
		for entry in p.notes + p.loose:
			for f in entry.get("requires", {}):
				GameState.set_flag(f, entry.requires[f] or GameState.get_flag(f))
	for q in Questions.all():
		for f in q.show.get("requires", {}):
			GameState.set_flag(f, q.show.requires[f])
	GameState.mode = GameState.Mode.EXPLORE
	var desk: PrepScreen = GameUI.prep_screen
	for size_name in ["LARGE", "MEDIUM"]:
		Fonts.body_size = Fonts.TEXT_SIZES[size_name]
		GameUI.open_prep()
		var over: Array = []
		var cards := 0
		for s in desk.sections:
			desk.open_section(s.id)
			for i in desk._cards.size():
				cards += 1
				for page in desk._back.size() + 1:
					if not desk.card_fits():
						over.append("%s: %s, page %d" % [desk.section().id, desk.current_card().title, page])
					if not desk._back.is_empty():
						desk.flip()
				desk._turn(1)
		check(over.is_empty() and cards > 20, "%d desk cards fit at %s %s" % [cards, size_name, over])
		desk.close()
	Fonts.body_size = was
	GameState.reset()


func _test_investigation() -> void:
	print("Investigation")
	GameState.reset()
	check(GameState.money == Wallet.start_money() and GameState.intel.is_empty(), "fresh start: some money, no notes")
	check(Investigation.learn("c_cover") and not Investigation.learn("c_cover"), "a note is learned once")
	Wallet.pay("wine")
	Investigation.apply({ "trust": { "odile": 2 }, "suspicion": { "tomas": 1 } })
	check(Investigation.meets({ "trust": { "odile": 2 }, "calm": { "odile": 1 } }), "conditions met")
	check(not Investigation.meets({ "calm": { "tomas": 1 } }), "suspicion blocks")
	check(not Investigation.meets({ "money": 999 }), "can't afford it")
	var d: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	GameState.reset()
	GameState.from_dict(d)
	check(GameState.money == Wallet.start_money() - 5 and Investigation.knows("c_cover") \
		and Investigation.trust("odile") == 2 and Investigation.suspicion("tomas") == 1, "all of it survives a save")
	for key in ["money", "intel", "people", "ledger", "night", "rent_owed"]:
		d.erase(key)
	GameState.from_dict(d)
	check(GameState.money == Wallet.start_money() and GameState.intel.is_empty(), "saves from before this section still load")
	GameState.reset()


# --- the four ways to a name ----------------------------------------------

## Run a conversation by picking answers by their opening words.
func _say(dialogue: String, answers: Array) -> bool:
	GameState.mode = GameState.Mode.EXPLORE
	DialogueManager.start(dialogue)
	var left := answers.duplicate()
	var guard := 0
	while DialogueManager.is_active() and guard < 200:
		guard += 1
		var choices := DialogueManager.get_visible_choices()
		if choices.is_empty():
			DialogueManager.advance()
			continue
		if left.is_empty():
			DialogueManager.stop()
			break
		var want: String = left.pop_front()
		var found := false
		for c in choices:
			if c.text.begins_with(want) and c.enabled:
				DialogueManager.choose(c.index)
				found = true
				break
		if not found:
			printerr("    '%s' not offered in %s: %s" % [want, dialogue, choices])
			DialogueManager.stop()
			return false
	return left.is_empty()


const TO_SERVICE := ["What are you writing", "So who actually", "Say a merchant"]

func _test_ways_to_the_lead() -> void:
	print("Ways to the lead")
	# pay
	GameState.reset()
	_say("bar_odile", [])
	check(not GameState.get_flag("odile_met"), "Odile won't talk to a man without a drink")
	check(_say("bar_tomas", ["Red wine", "That's all"]) and GameState.money == 40, "wine costs 5")
	check(_say("bar_odile", ["Lucien", "Thirst"] + TO_SERVICE + ["Name a price"]), "paying: conversation works")
	check(GameState.money == 15 and Investigation.knows("p_rook") and GameState.get_flag("lead_rook"), "25 marks buys the lead")
	check(not Investigation.knows("h_chair"), "but not what she gives to friends")
	check(not _say("bar_odile", ["Say a merchant"]), "business with her is over (expected miss above)")

	# favour, by promising wine under the false name
	GameState.reset()
	_say("bar_tomas", ["Red wine", "That's all"])
	check(_say("bar_odile", ["Lucien", "Thirst"] + TO_SERVICE + ["Would you take"]), "favour offered")
	check(_say("bar_tomas", ["I've come for", "What if I could", "That's all"]), "the cover story gets the notebook")
	check(Inventory.has("odile_notebook") and GameState.get_flag("owes_tomas_wine") and GameState.money == 40, "for a promise, not money")
	check(_say("bar_odile", ["I've brought", "Yes"]), "notebook returned")
	check(Investigation.knows("h_chair") and Investigation.knows("p_rook") and not Inventory.has("odile_notebook"), "lead, and something for nothing")
	check(Investigation.trust("odile") >= 4, "she likes him")

	# the same favour, when Tomas doesn't buy the story
	GameState.reset()
	_say("bar_tomas", ["Just water", "That's all"])
	_say("bar_odile", ["Lucien", "Thirst"] + TO_SERVICE + ["Would you take"])
	check(_say("bar_tomas", ["I've come for", "What if I could", "Pay her tab", "That's all"]), "a water drinker can't sell wine")
	check(GameState.money == 25 and Inventory.has("odile_notebook") and not GameState.get_flag("owes_tomas_wine"), "he has to pay the tab")

	# the grudge
	GameState.reset()
	_say("bar_tomas", ["Whatever", "That's all"])
	check(_say("bar_coat", ["Go through"]) and Inventory.has("odile_letter"), "letter stolen from the coat")
	check(_say("bar_odile", ["Names", "I like"] + TO_SERVICE + ["Pell can't"]), "using the letter")
	check(Investigation.knows("p_rook") and Investigation.suspicion("odile") == 1, "works, and she resents it")

	# pushing too hard, then the barman
	GameState.reset()
	_say("bar_tomas", ["Red wine", "That's all"])
	_say("bar_odile", ["Nobody", "I want to hear"])
	check(GameState.get_flag("odile_closed") == true and not DialogueManager.is_active(), "two wrong answers and she's finished")
	check(_say("bar_tomas", ["Anyone else"]), "the barman still has a name")
	check(Investigation.knows("p_rook_name") and not Investigation.knows("p_rook") and GameState.get_flag("lead_rook"), "a thinner lead, but a lead")

	# broke: the price is shown but can't be picked
	GameState.reset()
	GameState.money = 3
	DialogueManager.start("bar_tomas")
	var first: Dictionary = DialogueManager.get_visible_choices()[0]
	check(first.text.ends_with("(5 marks)") and not first.enabled, "unaffordable: priced and greyed out")
	DialogueManager.choose(0)
	check(GameState.money == 3 and DialogueManager.get_current_node_id() == "order", "and can't be picked")
	DialogueManager.stop()

	# stealing the paper costs a friend
	GameState.reset()
	_say("tallow_news", ["Take one"])
	_say("tallow_ilse", [])
	check(Inventory.has("newspaper") and GameState.money == 45 and not Investigation.knows("h_loved"), "steal the paper: Ilse won't chat")
	GameState.reset()


# --- money -------------------------------------------------------------------

func _work() -> bool:
	var ok := true
	if not GameState.get_flag("cups_job"):
		ok = _say("tallow_osk", ["Got any work"])
	for i in 3:
		GameState.set_flag("nightly_cup_%d" % (i + 1))
	ok = _say("tallow_osk", ["Three cups"]) and ok
	ok = _say("tallow_halloran", ["I'll take it"]) and Inventory.has("halloran_crate") and ok
	_say("tallow_first_door", [])
	_say("tallow_halloran", [])
	return ok and not Inventory.has("halloran_crate")


func _test_money() -> void:
	print("Money")
	var cheapest := mini(Wallet.price("wine"), Wallet.price("dark_glass"))
	var night_one := Wallet.wage("cups") + Wallet.wage("crate_first")
	var later := Wallet.wage("cups") + Wallet.wage("crate")
	var everything := Wallet.rent()
	for key in ["newspaper", "cup", "wine", "odile_tab", "odile_price"]:
		everything += Wallet.price(key)
	var small := Wallet.price("newspaper") + Wallet.price("cup") + Wallet.price("wine")
	check(Wallet.start_money() >= small + Wallet.price("odile_price"), "even after every small treat he can still pay Odile")
	check(Wallet.start_money() >= cheapest + Wallet.price("odile_price") + Wallet.rent(), "careful player: lead and rent without working")
	check(Wallet.start_money() + night_one < everything, "hard worker: still can't have everything")
	check(later > Wallet.rent() + int(Wallet._db.late_fee) and later - Wallet.rent() <= 5, "later nights: a little over the rent, no more")

	GameState.reset()
	check(_work() and GameState.money == Wallet.start_money() + night_one, "both jobs pay")
	check(not _say("tallow_halloran", ["I'll take it"]) and not _say("tallow_osk", ["Three cups"]), "once a night (expected misses above)")
	_say("tallow_halloran", [])
	check(GameState.get_flag("halloran_cousins") == true, "Miss Halloran mentions her cousins once paid")
	Wallet.new_night()
	check(GameState.night == 2 and GameState.money == Wallet.start_money() + night_one - Wallet.rent() and GameState.rent_owed == 0, "sleep: rent paid")
	var before := GameState.money
	check(_work() and GameState.money == before + later, "jobs come round again, for the usual rate")
	for i in 3:
		Wallet.pay("newspaper")
	check(GameState.ledger.size() == Wallet.LEDGER_LINES and int(GameState.ledger[0].by) == -Wallet.price("newspaper"), "ledger keeps the latest lines only")

	# flat broke: the slate grows, work clears it, nothing goes negative
	GameState.reset()
	GameState.money = 0
	Wallet.new_night()
	Wallet.new_night()
	check(GameState.money == 0 and GameState.rent_owed == 22, "can't pay: goes on the slate, with a late fee")
	check(not Wallet.pay("wine") and GameState.money == 0, "no money, no wine")
	var nights := 0
	while GameState.rent_owed > 0 and nights < 20:
		_work()
		Wallet.new_night()
		nights += 1
	check(GameState.rent_owed == 0 and nights <= 10, "honest work clears the debt (%d nights)" % nights)
	var d: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	var n := GameState.night
	GameState.reset()
	GameState.from_dict(d)
	check(GameState.night == n and GameState.ledger.size() > 0, "night and ledger survive a save")
	_say("tallow_halloran", ["I'll take it"])
	Wallet.new_night()
	check(not Inventory.has("halloran_crate"), "sleeping on the crate: it goes back")
	GameState.reset()


# --- Ansel Rook ---------------------------------------------------------------

func _meet_rook() -> void:
	GameState.reset()
	GameState.set_flag("lead_rook")
	GameState.set_flag("had_drink")
	GameState.set_flag("asked_who")
	GameState.night = 2


func _test_ways_with_rook() -> void:
	print("Ansel Rook")
	_meet_rook()
	GameState.night = 1
	check(not _say("city_columns", ["Wait for him"]), "not on the first night (expected miss)")
	GameState.night = 2
	check(_say("city_columns", ["Wait for him"]) and GameState.get_flag("wait_rook") == true, "second night: he can be waited for")

	check(_say("rook", ["Long night", "Tell me about"]), "kindness")
	check(GameState.get_flag("rook_gave") == true and Investigation.trust("rook") == 3 and GameState.money == Wallet.start_money(), "free, and he likes you")
	for id in ["h_times", "h_guards", "c_diary", "p_rook_met", "p_rook_odd", "p_pell_booked"]:
		check(Investigation.knows(id), "learned " + id)

	_meet_rook()
	check(_say("rook", ["Lucien", "Another night"]) and _say("bar_tomas", ["A bottle", "That's all"]), "buying him a bottle")
	check(_say("rook", ["I brought"]) and not Inventory.has("red_bottle") and Investigation.knows("h_guards"), "wine works")
	check(GameState.money == Wallet.start_money() - Wallet.price("bottle"), "and costs what it says")
	var tight := Wallet.start_money() - Wallet.price("wine") - Wallet.price("odile_price") - Wallet.rent()
	check(tight + Wallet.wage("cups") + Wallet.wage("crate") >= Wallet.price("bottle"), "affordable on night two after a day's work")

	_meet_rook()
	_say("rook", ["Long night", "Another night"])
	check(not _say("rook", ["I've seen"]), "no threat before he knows (expected miss)")
	_say("tallow_third_door", [])
	check(GameState.get_flag("rook_ribbon") == true and Investigation.knows("p_rook_wife"), "the third door tells him")
	check(_say("rook", ["I've seen"]) and Investigation.knows("h_guards"), "using her works too")
	check(GameState.get_flag("rook_used") == true and Investigation.suspicion("rook") == 1, "and is remembered")
	Wallet.new_night()
	DialogueManager.start("rook")
	check(DialogueManager.get_current_node_id() == "v1_used", "he hasn't forgotten the next night")
	DialogueManager.stop()

	_meet_rook()
	check(_say("rook", ["You're Ansel", "Tomas says"]) and GameState.get_flag("nightly_rook_gone") == true, "mention the debt: he leaves")
	check(not GameState.get_flag("rook_gave"), "with nothing learned")
	Wallet.new_night()
	check(not GameState.get_flag("nightly_rook_gone") and _say("rook", ["Tell me about"]) and GameState.get_flag("rook_gave") == true, "but can be won back tomorrow")
	for want in ["v1", "v2", "v_sit", "v_sit"]:
		Wallet.new_night()
		DialogueManager.start("rook")
		check(DialogueManager.get_current_node_id() == want, "visit: " + want)
		DialogueManager.stop()
		_say("rook", ["Get some"] if want == "v2" else [])
		GameState.mode = GameState.Mode.EXPLORE
		DialogueManager.start("rook")
		check(DialogueManager.get_current_node_id() == "night", "one talk a night")
		DialogueManager.stop()
	GameState.reset()


# --- Secretary Pell --------------------------------------------------------

## Where a conversation would begin right now.
func _opens_at(dialogue: String) -> String:
	GameState.mode = GameState.Mode.EXPLORE
	DialogueManager.start(dialogue)
	var node: String = DialogueManager.get_current_node_id()
	DialogueManager.stop()
	return node


func _card_in_hand() -> void:
	_meet_rook()
	GameState.set_flag("rook_met")
	GameState.set_flag("rook_gave")
	GameState.set_flag("night_one_done")
	GameState.set_flag("crate_before")
	_say("motel_wake_card", [])


func _test_pell() -> void:
	print("Secretary Pell")
	_meet_rook()
	check(not _say("city_front_doors", ["Go in"]), "no card, no way in (expected miss)")
	var who := {"The barman": "named_tomas", "An old lady": "named_odile", "Nobody": "named_nobody"}
	for answer in who:
		_card_in_hand()
		check(Inventory.has("pell_card") and _say("city_front_doors", ["Go in"]), "the card opens the doors")
		check(_say("pell", ["I only came", "No. You've", answer]), "first meeting: " + answer)
		check(GameState.get_flag("pell_met") == true and GameState.get_flag(who[answer]) == true and Investigation.knows("p_pell_met"), "a polite no, and he remembers " + who[answer])
		check(_opens_at("city_front_doors") == "met" and _opens_at("pell") == "bye", "shut again afterwards")
		check(Wallet.rent() == 10, "rent as usual so far")
		_say("motel_wake_raised", [])
		check(Wallet.rent() == 12 and _opens_at("motel_bed") == "raised", "then the rent goes up")
		check(_opens_at("city_front_doors") == "reach" and _opens_at("pell") == "bye", "not back in before seeing what he sent")
		check(_opens_at("bar_odile") == ("reach_named" if who[answer] == "named_odile" else "reach"), "Odile's letter")
		_say("bar_odile", [])
		check(_opens_at("city_front_doors") == "reach", "one letter isn't enough")
		_say("bar_tomas", [])
		check(GameState.get_flag("seen_tomas") == true and GameState.get_flag("seen_odile") == true and Investigation.knows("c_letters"), "both letters seen")
		check(Investigation.suspicion("tomas") == (1 if who[answer] == "named_tomas" else 0) and Investigation.suspicion("odile") == (1 if who[answer] == "named_odile" else 0), "whoever he named minds")
		check(_opens_at("bar_tomas") != "reach", "said once")
		check(_say("city_front_doors", ["Go in"]) and _say("pell", ["You've put", "What do you want"]), "second meeting")
		check(GameState.get_flag("pell_second") == true and Investigation.knows("p_pell_favour"), "and the favour to come")
		check(_opens_at("city_front_doors") == "sent" and _opens_at("pell") == "bye2", "until he sends for him")

	_card_in_hand()
	check(_say("pell", ["I need to", "That's a beautiful", "No. You've", "Nobody"]) and Investigation.knows("p_pell_door"), "asking about the door")
	for f in ["pell_reach", "seen_tomas", "seen_odile"]:
		GameState.set_flag(f)
	check(_say("pell", ["Tomas runs", "Do you ever wait"]) and GameState.get_flag("pell_tie") == true, "gives him something to ask later")

	# Dearer nights, dearer crates: the margin stays the same.
	check(Wallet.wage("cups") + Wallet.wage("crate_late") - Wallet.rent() == Wallet.wage("cups") + Wallet.wage("crate") - 10, "raised rent: work still covers it by the same margin")
	GameState.money = 0
	GameState.rent_owed = 24
	var nights := 0
	while GameState.rent_owed > 0 and nights < 20:
		_work()
		Wallet.new_night()
		nights += 1
	check(GameState.rent_owed == 0, "and still clears a debt (%d nights)" % nights)
	for want in ["v_reach", "v1", "v2", "v_sit", "v_sit"]:
		Wallet.new_night()
		check(_opens_at("rook") == want, "Rook: " + want)
		_say("rook", ["Get some"] if want == "v2" else [])
	GameState.reset()


# --- the favour --------------------------------------------------------------

## Everything up to the second card, as if played.
func _second_card() -> void:
	_card_in_hand()
	for f in ["pell_met", "named_nobody", "pell_reach", "seen_tomas", "seen_odile", "pell_second", "had_drink", "odile_met", "lead_rook", "asked_who", "asked_quiet"]:
		GameState.set_flag(f)
	_say("motel_wake_favour", [])


func _test_favour() -> void:
	print("Pell's favour")
	_second_card()
	check(Inventory.has("pell_card_2") and _opens_at("motel_bed") == "card2" and _opens_at("city_front_doors") == "card2", "a second card, and he's reminded of it")
	check(_opens_at("bar_tomas") == "hub" and _opens_at("bar_odile") == "after", "nothing to tell the Bell yet")
	check(_say("city_front_doors", ["Go in"]) and _say("pell", ["Let me listen"]), "he can take his time")
	check(_opens_at("pell") == "third_back" and _opens_at("city_front_doors") == "card2" and Investigation.knows("p_pell_name"), "Pell asks again")
	check(_opens_at("bar_tomas") == "ask" and _opens_at("bar_odile") == "ask", "the Bell notices")
	check(_say("bar_odile", ["It's the light"]) and _opens_at("bar_odile") == "ask", "saying nothing keeps the question open")
	check(_say("bar_tomas", ["Pell wants", "That's all"]) and _say("bar_odile", ["Pell wants"]), "told them both")
	check(_opens_at("bar_tomas") == "told" and _opens_at("bar_odile") == "told", "they repeat what they said")
	check(not _say("pell", ["I can give", "A man called Dorsey"]), "can't use a name he hasn't heard (expected miss)")

	# answer, warned them first, money after, wake, Tomas, Odile, grudges (T, O), goodwill (T, O)
	var ways := [
		["Tomas", false, 15, "paid", "f_tomas", "f_tomas", 1, 1, 0, 0],
		["Tomas", true, 15, "paid", "f_told", "f_tomas", 2, 1, 0, 0],
		["Odile", false, 15, "paid", "f_odile", "f_odile", 0, 1, 0, 0],
		["Odile", true, 15, "paid", "f_odile", "f_offered", 0, 0, 0, 0],
		["A man called Dorsey", false, -8, "bill", "f_lie", "f_dorsey", 0, 0, 1, 0],
		["A man called Fennick", false, -8, "bill", "f_lie", "f_fennick", 0, 0, 1, 1],
		["", false, -12, "levy", "f_none", "f_none", 0, 0, 1, 1],
	]
	for w in ways:
		var label: String = "%s%s" % [w[0] if w[0] != "" else "no name", ", after telling them" if w[1] else ""]
		_second_card()
		GameState.set_flag("overheard_stair")
		_say("pell", ["Let me listen"])
		if w[1]:
			_say("bar_tomas", ["Pell wants", "That's all"])
			_say("bar_odile", ["Pell wants"])
		check(_say("pell", ["I can give", w[0]] if w[0] != "" else ["I don't give"]) and GameState.get_flag("favour_done") == true, "answer: " + label)
		check(_opens_at("pell") == "bye3" and _opens_at("city_front_doors") == "done", "asked once only")
		check(Investigation.suspicion("pell") == (0 if w[3] == "paid" else 1), "Pell minds a lie or a no, not a name")
		GameState.money = 30
		check(_opens_at("motel_wake_landed") == w[3], "what he wakes to: " + w[3])
		_say("motel_wake_landed", [])
		check(GameState.money == 30 + int(w[2]) and Wallet.rent() == (10 if w[3] == "paid" else 12), "what it costs him")
		check(_opens_at("motel_bed") == ("done" if w[3] == "paid" else "raised"), "the bed quotes the right rent")
		for who in [["tomas", w[4], w[6], w[8]], ["odile", w[5], w[7], w[9]]]:
			var before := [Investigation.suspicion(who[0]), Investigation.trust(who[0])]
			var got := _follow("bar_" + who[0])
			check(who[1] in got, "%s: %s" % [who[0], who[1]])
			check([Investigation.suspicion(who[0]) - before[0], Investigation.trust(who[0]) - before[1]] == [who[2], who[3]], "%s remembers it" % who[0])
		check(_opens_at("bar_tomas") == ("sealed" if w[0] == "Tomas" else "hub") and _opens_at("bar_odile") == ("no_paper" if w[0] == "Odile" else "after"), "and it stays that way")

	# Broke: a fine goes on the slate instead of below zero.
	_second_card()
	GameState.money = 3
	Wallet.fine("contribution")
	check(GameState.money == 3 and GameState.rent_owed == 12, "can't pay a fine: it goes on the slate")
	var nights := 0
	while GameState.rent_owed > 0 and nights < 20:
		_work()
		Wallet.new_night()
		nights += 1
	check(GameState.rent_owed == 0, "and work clears it (%d nights)" % nights)

	_second_card()
	Wallet.new_night()
	var seen: Array = []
	for i in 4:
		seen.append(_opens_at("rook"))
		_say("rook", [])
		if _opens_at("rook") != "n_name":
			break
		Wallet.new_night()
	check("v_name" in seen, "Rook was asked for a name too %s" % str(seen))
	GameState.reset()


## Every line up to the first question, by node id. With `answer`, up to
## the second one.
func _follow(dialogue: String, answer := "") -> Array:
	GameState.mode = GameState.Mode.EXPLORE
	var ids: Array = []
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/%s.json" % dialogue))
	DialogueManager.start(dialogue)
	while DialogueManager.is_active() and ids.size() < 60:
		var choices := DialogueManager.get_visible_choices()
		if not choices.is_empty():
			if answer == "":
				break
			for c in choices:
				if c.text.begins_with(answer):
					DialogueManager.choose(c.index)
			answer = ""
			continue
		var line := GameUI.dialogue_box.current_text().replace("\n", " ").strip_edges()  # long lines show a page at a time
		for key in d.nodes:
			if line != "" and str(d.nodes[key].get("text", "")).begins_with(line):
				ids.append(key)
		DialogueManager.advance()
	DialogueManager.stop()
	return ids


# --- the licence, the plan --------------------------------------------------

## Everything up to the note under the door, as if played.
func _note_under_door() -> void:
	_second_card()
	for f in ["pell_third", "favour_done", "gave_nothing", "favour_landed", "tomas_fav", "odile_fav", "pell_thoughts", "pell_thoughts_2", "pell_thoughts_3", "rook_thoughts", "rook_v1", "rook_v2", "rook_vcard", "rook_vpell", "rook_vreach", "rook_vname"]:
		GameState.set_flag(f)
	_say("motel_wake_pim", [])


func _test_licence() -> void:
	print("The licence")
	_note_under_door()
	check(_opens_at("tallow_pim") == "tag_new" and _opens_at("city_front_doors") == "pim_first" and _opens_at("motel_bed") == "pim", "Pim first, met or not")
	GameState.set_flag("pim_met")
	check(_opens_at("tallow_pim") == "tag" and _say("tallow_pim", ["Have you told"]) and Investigation.knows("p_pim"), "what they've done to her")
	check(_opens_at("tallow_pim") == "tag_wait" and _opens_at("city_front_doors") == "girl", "she repeats it, and the doors are open")
	check(_say("pell", ["What would it cost"]) and GameState.get_flag("plan_idea") == true and Investigation.knows("p_plan"), "Pell says what he'd do")
	check(_opens_at("pell") == "bye4" and _opens_at("city_front_doors") == "plan_not" and _opens_at("motel_bed") == "plan_both", "both jobs repeated")

	for way in [["Then somebody", false], ["He'd never ask", false], ["Didn't you forget", true]]:
		GameState.set_flag("pell_written", false)
		GameState.set_flag("nightly_rook_talked", false)
		check(_opens_at("rook") == "plan" and _say("rook", [way[0]]) and GameState.get_flag("pell_written") == true, "Rook writes it: " + way[0])
		check((GameState.get_flag("rook_fooled") == true) == way[1], "and what it took")
	check(_opens_at("rook") == "n_written" and _opens_at("motel_bed") == "plan_bell", "now the noise")

	# Who rings it. Named Tomas: he wants paying, or it has to be Odile.
	for way in [
		["bar_tomas", ["Does it", ], false, 30, 30], ["bar_tomas", ["Does it", "It would really"], false, 30, 30, 1],
		["bar_tomas", ["Does it", "Money"], true, 30, 15, 1], ["bar_odile", ["I need that bell"], true, 0, 0, 1],
	]:
		GameState.set_flag("bell_set", false)
		GameState.set_flag("bell_by_odile", false)
		GameState.set_flag("gave_tomas", way[2])
		GameState.people.erase("tomas")
		if way.size() > 5:
			Investigation.apply({ "suspicion": { "tomas": way[5] } })
		GameState.money = way[3]
		check(_say(way[0], way[1]) and GameState.get_flag("bell_set") == true and GameState.money == way[4], "the bell: %s, %s" % [way[0], way[1]])
	check(_opens_at("bar_odile") == "bell_wait" and _opens_at("bar_tomas") == "poker", "they both know")
	check(_opens_at("motel_bed") == "ready" and _opens_at("city_front_doors") == "plan_ready", "all set: sleep")
	GameState.set_flag("bell_set", false)
	GameState.set_flag("gave_tomas", true)
	check(not _say("bar_tomas", ["Does it", "Money"]), "can't pay him with nothing (expected miss)")
	check(_say("bar_tomas", ["Does it", "Forget it"]) and _opens_at("bar_odile") == "bell", "broke and disliked: still not stuck")

	GameState.set_flag("bell_set")
	_say("motel_wake_night", [])
	check(_opens_at("city_front_doors") == "night" and _opens_at("motel_bed") == "tonight" and _opens_at("city_columns") == "upstairs", "everything points at the last hour")
	check(_say("pell_called", ["A little to"]), "his tie")
	_say("pell_shot", [])
	check(_opens_at("city_front_doors") == "dead" and _opens_at("tallow_pim") == "heard" and _opens_at("pell") == "empty" and _opens_at("app_door") == "after", "afterwards")
	for who in ["bar_tomas", "bar_odile"]:
		check(_opens_at(who) == "rung" and _say(who, []) and _opens_at(who) != "rung", who + " says it once")
	_say("motel_wake_secretary", [])
	check(_opens_at("city_front_doors") == "rook_in" and _opens_at("city_columns") == "moved" and GameState.get_flag("office_empty") == false, "a new Secretary")
	check(_opens_at("tallow_pim") == "new_tag" and _say("tallow_pim", []) and _opens_at("tallow_pim") == "safe", "Pim has her tag")
	check(_opens_at("pell") == "rk" and _say("pell", ["Whose name"]) and Investigation.knows("p_pell_dated") and _opens_at("pell") == "rk_again", "the diary")
	check(_profile("Pell").facts[0] == "Was the Secretary" and _profile("Rook").facts[0] == "The new Secretary", "Derrick updates his files")
	GameState.reset()


# --- the funeral -------------------------------------------------------------

## The morning the black-edged card comes, as if played.
func _black_card() -> void:
	_note_under_door()
	for f in ["pim_met", "pim_told", "plan_idea", "plan_thoughts", "pell_written", "bell_set", "pell_night", "pell_dead", "shot_thoughts",
			"rook_secretary", "rook_desk", "book_thoughts", "pim_safe", "tomas_rung", "odile_rung"]:
		GameState.set_flag(f)
	_say("motel_wake_funeral", [])


func _test_funeral() -> void:
	print("The funeral")
	_black_card()
	check(Inventory.has("funeral_card") and DocumentViewer.load_document("funeral_card").has("body"), "the card")
	check(_opens_at("motel_bed") == "funeral" and _opens_at("city_front_doors") == "funeral", "bed and main doors send him there")
	check(_profile("Rook").back.contains("kept me a place"), "and so does Rook's file")
	# answer, what else is true, who he needs to tell, what they say, does it hold
	for way in [
		["At the Mute Bell", {}, "bar_tomas", "al_yes", true], ["At the Mute Bell", { "gave_tomas": true }, "bar_tomas", "al_no", false],
		["With Odile", {}, "bar_odile", "al_yes", true], ["With Odile", { "gave_odile": true }, "bar_odile", "al_no", false],
		["With Odile", { "gave_odile": true, "odile_offered": true }, "bar_odile", "al_mem", true], ["With Odile", { "odile_closed": true }, "bar_odile", "al_shut", false],
		["Ask Rook", {}, "pell", "", true], ["Asleep", {}, "", "", true], ["Outside", {}, "", "", true],
	]:
		_black_card()
		for f in way[1]:
			GameState.set_flag(f)
		check(_say("vera_first", [way[0]]) and GameState.get_flag("funeral_done") == true and GameState.get_flag("at_funeral") == false and Investigation.knows("p_vera_noise"), "tells her: %s %s" % [way[0], way[1]])
		if way[2] == "":
			check(_opens_at("bar_tomas") != "al" and _opens_at("bar_odile") != "al", "nobody to square it with")
			continue
		check(_profile("Vera").back.contains("Get my story straight"), "a loose end")
		var seen := _follow(way[2]) if way[3] != "" else []
		if way[3] == "":
			check(_opens_at("pell") == "rk_al" and _say("pell", ["No, Ansel"]), "Rook, and what he'll remember")
		else:
			check(way[3] in seen, "%s: %s (%s)" % [way[2], way[3], seen])
		check((GameState.get_flag("alibi_ok") == true) == way[4] and (GameState.get_flag("alibi_bad") == true) == not way[4], "and whether it holds")
		check(not _profile("Vera").back.contains("Get my story straight"), "done")
	_black_card()
	_say("vera_first", ["At the Mute Bell"])
	_say("bar_tomas", [])
	check(_opens_at("bar_tomas") == "al_again", "Tomas repeats the story")
	check(_opens_at("tallow_pim") == "asked" and _say("tallow_pim", []) and _opens_at("tallow_pim") == "safe", "Pim, once")
	check(_opens_at("pell") == "rk_fun" and _say("pell", []) and _opens_at("pell") == "rk_again", "Rook, once")
	check(_opens_at("motel_bed") != "funeral" and _opens_at("city_front_doors") == "rook_in", "the City goes back to normal")
	GameState.reset()


# --- the Inspector's visit ---------------------------------------------------

## The night she knocks, as if played. answer: where he said he was.
func _knock(answer: String, squared := true) -> void:
	_black_card()
	GameState.set_flag("had_drink")
	GameState.set_flag("board_lifted")
	_say("vera_first", [answer])
	if squared:
		_say("bar_tomas", [])
		_say("bar_odile", [])
		_say("pell", ["No, Ansel"] if answer == "Ask Rook" else [])


func _test_visit() -> void:
	print("The Inspector's visit")
	for way in [["At the Mute", "al_tomas", "v_tomas"], ["With Odile", "al_odile", "v_odile"], ["Ask Rook", "al_rook", "v_rook"], ["Asleep", "", "v_bed"], ["Outside", "", "v_steps"]]:
		_knock(way[0], false)
		if way[1] != "":
			check(_opens_at("motel_bed") == way[1], "the bed: " + way[1])
			check(way[2] + "_no" in _follow("vera_visit", "Take it"), "not squared with them: " + way[2] + "_no")
			_knock(way[0])
			check(_opens_at("motel_bed") != way[1], "squared: nothing to repeat")
		check(way[2] in _follow("vera_visit", "Take it"), "what she's heard: " + way[2])

	for hide in [["Under the loose", "gun_board", 0], ["Under the mattress", "gun_bed", 1], ["In my coat", "gun_coat", 0]]:
		_knock("At the Mute")
		check(_say("motel_wake_visit", [hide[0]]) and GameState.get_flag(hide[1]) == true, "hides it: " + hide[1])
		var was := Investigation.suspicion("vera")
		_say("vera_visit", ["Take it", "It wasn't", "Because Pell"])
		check(Investigation.suspicion("vera") == was + hide[2], "and what she makes of that")

	_knock("At the Mute")
	GameState.set_flag("overheard_stair", false)
	check(not _say("vera_visit", ["Put it down", "It wasn't", "Ask about"]), "can't use a name he hasn't heard (expected miss)")
	for end in [["Then you've", "", "blamed_rook", "blamed"], ["It wasn't", "I saw a man", "vera_gloves", "gloves"], ["It wasn't", "Ask about", "blamed_dead", "dead"], ["It wasn't", "Because Pell", "vera_truth", "truth"]]:
		_knock("At the Mute")
		GameState.set_flag("overheard_stair")
		check(_say("vera_visit", ["Take it", end[0]] + ([end[1]] if end[1] != "" else [])) and GameState.get_flag(end[2]) == true, "Rook, or: " + end[2])
		check(GameState.get_flag("vera_visited") == true and Investigation.knows("c_low") and Investigation.knows("h_two_hands") == (end[2] == "vera_gloves"), "her list")
		check((GameState.get_flag("cleared_rook") == true) == (end[2] != "blamed_rook"), "and whether Rook is out of it")
		check(_profile("Vera").back.contains("Tallow Street") and _profile("Rook").back.contains("see how he is"), "in his files")
		check(_opens_at("tallow_vera") == end[3] and _say("tallow_vera", []) and _opens_at("tallow_vera") == "again", "on Tallow Street: " + end[3])
		check(_opens_at("motel_sleepless") == ("first" if end[2] == "blamed_rook" else "again"), "how he lies awake")
		if end[2] != "blamed_rook":
			check(_opens_at("pell") == "rk_cleared" and _say("pell", []) and Investigation.knows("h_damp"), "Rook wonders")
	for second in [["Don't sign", "rook_unsigned", "torn"], ["It's for", "rook_signed", "blamed"]]:
		_knock("At the Mute")
		_say("vera_visit", ["Take it", "Then you've"])
		check(_opens_at("pell") == "rk_blamed" and _say("pell", [second[0]]) and GameState.get_flag(second[1]) == true and Investigation.knows("h_damp"), "a second chance: " + second[1])
		check(_opens_at("tallow_vera") == second[2] and _opens_at("pell") != "rk_blamed", "and she hears of it")
	GameState.reset()


# --- the brother -------------------------------------------------------------

## Her visit, over. He goes to bed.
func _after_visit(rook := "It wasn't", why := "Because Pell") -> void:
	_knock("At the Mute")
	_say("vera_visit", ["Take it", rook] + ([why] if rook == "It wasn't" else []))


func _test_brother() -> void:
	print("The brother")
	_after_visit("Then you've")
	check(_opens_at("motel_sleepless") == "first", "he always sleeps")
	check(_opens_at("tallow_vera") != "br", "she doesn't ask yet")
	check(_profile("Tobias").is_empty(), "not a word about him yet")
	_after_visit()
	check(_opens_at("motel_sleepless") == "again", "or he's already stopped sleeping")
	check(_say("revolver_clean", ["The barrel", "The chambers", "The grip", "Load"]) and GameState.get_flag("gun_filled") == true, "all of it, and six rounds")
	_after_visit()
	check(_say("revolver_clean", ["The grip", "Leave it"]) and GameState.get_flag("gun_five") == true and GameState.get_flag("gun_cleaned") == true, "straight to the grip, and five")
	var card := _profile("Tobias")
	check(card.back.contains("Winter") and not card.back.contains("August"), "one story")
	check(not card.back.contains("Loose ends"), "nothing to look into")
	check(_opens_at("motel_bed") != "vera" and _say("pell_ghost", ["I'm sorry"]) and _say("motel_after_ghost", []) and _opens_at("motel_bed") == "vera", "the bed: go and see her")
	check(_profile("Vera").back.contains("good evening"), "and her page")
	for who in [["My brother", 0, 0], ["Nobody", 1, 0], ["Who was", 0, 1]]:
		for how in [["Vampires", "said_vampires", 1], ["An accident", "said_mill", 0], ["I'd rather", "said_nothing_more", 0]]:
			for near in [["I was two", "said_two_rooms"], ["Yes", "said_with_him"]]:
				_after_visit()
				_say("revolver_clean", ["The grip", "Leave it"])
				_say("motel_after_ghost", [])
				var doubt := Investigation.suspicion("vera")
				var trust := Investigation.trust("vera")
				check(_say("tallow_vera", [who[0], how[0], near[0]]) and GameState.get_flag(how[1]) == true and GameState.get_flag(near[1]) == true, "tells her: %s / %s / %s" % [who[0], how[0], near[0]])
				check(Investigation.suspicion("vera") == doubt + who[1] + how[2] and Investigation.trust("vera") == trust + who[2], "and what she makes of it")
				check(GameState.get_flag("brother_told") == true and _opens_at("tallow_vera") == "again" and _opens_at("motel_bed") != "vera", "asked once")
	for load in [["Load", "six"], ["Leave it", "five"]]:
		for rook in [["Then you've", true], ["It wasn't", false]]:
			for last in [["I'm sorry", "pell_sorry"], ["You're not here", "pell_denied"]]:
				_after_visit(rook[0])
				_say("revolver_clean", ["The grip", load[0]])
				check(_say("pell_ghost", ["You were going", "It was you", "What did he", last[0]]) and GameState.get_flag(last[1]) == true, "asks him everything, then: " + last[1])
				check(GameState.get_flag("pell_seen") == true and _profile("Pell").back.contains("at dusk"), "and writes it off")
				var heard := _follow("pell_ghost", "I'm sorry")
				check(load[1] in heard and ("ansel" in heard) == rook[1], "he's noticed: %s, Rook %s" % [load[1], rook[1]])
	GameState.set_flag("gun_cleaned")
	GameState.set_flag("brother_told")
	card = _profile("Tobias")
	check(card.back.contains("Winter") and card.back.contains("August"), "two stories, side by side")
	GameState.reset()


# --- behind the oak door -----------------------------------------------------

## Up to the evening he asks Rook for the key.
func _before_the_key() -> void:
	_after_visit()
	_say("pell", [])
	_say("revolver_clean", ["The grip", "Leave it"])
	_say("pell_ghost", ["I'm sorry"])
	_say("motel_after_ghost", [])
	_say("tallow_vera", ["My brother", "Vampires", "Yes"])


func _test_lair() -> void:
	print("Behind the oak door")
	_before_the_key()
	check(_opens_at("motel_bed") == "lair" and _profile("Rook").back.contains("round his neck"), "where next: the key")
	check(_opens_at("app_door") == "after", "locked until then")
	for how in [["I could ask", "key_elspeth"], ["You already", "key_book"], ["I'm only", "key_friend"]]:
		for told in [["Yes", "key_warned", "rk_after_w"], ["None", "key_unwarned", "rk_after_n"]]:
			_before_the_key()
			check(_opens_at("pell") == "rk_key" and _say("pell", [how[0], told[0], "Another"]) and GameState.get_flag(how[1]) == true and GameState.get_flag(told[1]) == true, "the key: %s, %s" % [how[1], told[1]])
			check(_opens_at("pell") == "rk_wait" and _profile("Rook").back.contains("last hour"), "he repeats it")
			check(_say("pell", ["Sit down"]) and GameState.get_flag("lair_wait") == true, "and wait")
			check(_opens_at("app_door") == "after", "not before the last hour")
			GameState.set_flag("nightly_key")
			check(_opens_at("app_door") == "key", "then it opens")
			GameState.set_flag("lair_done")
			GameState.set_flag("chair_card")
			check(_opens_at("pell") == told[2] and _opens_at("app_door") == "after", "afterwards: " + told[2])
	for coat in [["Take the money", "coat_robbed", 20], ["Post the", "coat_letter", 20], ["Leave", "coat_left", 0]]:
		_before_the_key()
		var had := GameState.money
		check(_say("lair_coats", [coat[0]]) and GameState.money == had + coat[2] and _opens_at("lair_coats") == "again", "the coats: " + coat[1])
	for end in [["Put a", "woman_quiet", "l0", "quiet"], ["It's all right", "woman_calm", "l0", "calm"], ["Ask them", "woman_asked", "msg", "ask"]]:
		_before_the_key()
		check(_opens_at("app_petitioner_a") == "l0", "still waiting upstairs")
		check(_say("lair_woman", [end[0]]) and GameState.get_flag(end[1]) == true and GameState.get_flag("woman_gone") == true, "she goes down: " + end[1])
		check(_opens_at("lair_called") == end[2] and _opens_at("motel_after_lair") == end[3] and _opens_at("app_petitioner_a") == "gone", "and it's remembered")
	for pay in [["Done", "pay_30"], ["Sixty", "pay_60"]]:
		for f in ["o_pell", "o_stop", "o_kill"]:
			GameState.flags.erase(f)
		check(_say("lair_offer", ["What did Pell", "And if you", "I was hired", "What do you want", pay[0]]) and GameState.get_flag(pay[1]) == true and GameState.get_flag("lair_done") == true, "the offer: " + pay[1])
	for news in [["Elspeth", "news_lie"], ["Nobody", "news_none"], ["I forgot", "news_forgot"]]:
		check(_say("rook_news", [news[0]]) and GameState.get_flag(news[1]) == true, "Rook: " + news[1])
	_say("motel_wake_chair", [])
	check(Investigation.knows("h_him_first") and GameState.get_flag("office_empty") == false, "two notes on the nightstand")
	var both: Array = Profiles.cards().filter(func(c): return c.title == "Harlequin")
	check(both.size() == 2 and both[0].text != both[1].text, "two pages, one name")
	GameState.reset()


# --- reminders --------------------------------------------------------------

## What someone says when spoken to again, with these flags set.
func _reminds(dialogue: String, flags: Array, want: String) -> void:
	GameState.reset()
	GameState.night = 2
	for f in flags:
		GameState.set_flag(f)
	var got := _opens_at(dialogue)
	check(got == want, "%s repeats the task: %s (got %s)" % [dialogue, want, got])


func _test_reminders() -> void:
	print("Reminders")
	var bar := ["had_drink", "odile_met"]
	var letters := bar + ["lead_rook", "rook_gave", "pell_card", "pell_met", "pell_reach"]
	_reminds("tallow_osk", ["osk_met", "cups_job"], "cups_left")
	_reminds("tallow_osk", ["osk_met", "cups_job", "nightly_cup_1", "nightly_cup_2", "nightly_cup_3"], "cups_all")
	_reminds("tallow_osk", ["osk_met", "cups_job", "nightly_cups_paid"], "again")
	_reminds("tallow_halloran", ["nightly_crate_taken"], "waiting")
	_reminds("bar_odile", bar + ["odile_favour"], "go_book")
	_reminds("bar_tomas", bar + ["odile_favour"], "go_book")
	_reminds("bar_odile", bar + ["lead_rook"], "go_rook")
	_reminds("bar_tomas", bar + ["lead_rook", "odile_closed"], "go_rook")
	_reminds("bar_odile", bar + ["lead_rook", "odile_closed"], "shut")
	_reminds("bar_odile", letters + ["seen_odile"], "go_tomas")
	_reminds("bar_tomas", letters + ["seen_tomas"], "go_odile")
	for who in ["bar_odile", "bar_tomas"]:
		_reminds(who, letters + ["seen_tomas", "seen_odile"], "go_pell")
	_reminds("bar_odile", letters + ["seen_tomas", "seen_odile", "pell_second"], "after")
	_reminds("rook", ["rook_met", "rook_gave", "pell_card", "nightly_rook_talked"], "n_card")
	_reminds("rook", letters + ["nightly_rook_talked"], "n_bell")
	_reminds("rook", letters + ["nightly_rook_talked", "seen_tomas", "seen_odile"], "n_back")
	_reminds("rook", letters + ["nightly_rook_talked", "seen_tomas", "seen_odile", "pell_second"], "n_sent")
	_reminds("motel_wake", ["lead_rook"], "rook")
	_reminds("motel_wake_owing", ["lead_rook"], "rook")
	_reminds("motel_wake", ["lead_rook", "rook_gave"], "l0")
	_reminds("motel_bed", ["lead_rook", "night_one_done"], "rook")
	_reminds("motel_bed", ["lead_rook", "night_one_done", "rook_gave"], "done")
	_reminds("motel_bed", ["lead_rook", "night_one_done", "rook_gave", "pell_card"], "card")
	GameState.reset()
	for f in bar + ["odile_favour", "notebook_got"]:
		GameState.set_flag(f)
	Inventory.add("odile_notebook")
	check(_opens_at("bar_odile") == "have_book" and _say("bar_odile", ["I've brought", "No."]) and GameState.get_flag("lead_rook") == true, "Odile takes the notebook straight away")
	GameState.reset()


# --- profiles ---------------------------------------------------------------

func _profile(person: String) -> Dictionary:
	for c in Profiles.cards():
		if c.title.contains(person):
			return c
	return {}


func _test_profiles() -> void:
	print("Profiles")
	GameState.reset()
	check(Profiles.cards().size() == 1 and Profiles.cards()[0].title == "Blank page", "nobody at first")
	var bad: Array = []
	var filed: Array = []
	# Every flag a profile asks about must be one the game really sets.
	var source := ""
	for file in DirAccess.get_files_at("res://data/dialogue"):
		source += FileAccess.get_file_as_string("res://data/dialogue/" + file)
	source += FileAccess.get_file_as_string("res://scripts/world/motel_room.gd")
	for p in Profiles.people():
		if not ResourceLoader.exists(Profiles.PHOTOS + p.id + ".png"):
			bad.append("no photo: " + p.id)
		var flags: Array = p.met.duplicate()
		for e in p.notes + p.loose:
			flags += e.get("requires", {}).keys()
			var ids := [e.get("intel"), e.get("needs", {}).get("intel"), e.get("needs", {}).get("no_intel")]
			for id in ids:
				if id != null and Investigation.note(id).is_empty():
					bad.append("no note: " + id)
			if e.has("intel"):
				filed.append(e.intel)
		for f in flags:
			if not source.contains('"%s": true' % f):
				bad.append("%s: flag %s is never set" % [p.id, f])
	for id in Investigation.note_ids():
		if Investigation.note(id).subject == "people" and id not in filed:
			bad.append("note in nobody's file: " + id)
	check(bad.is_empty(), "profiles match the game %s" % str(bad))

	Investigation.learn("p_pell")
	var c := _profile("Pell")
	check(c.photo.ends_with("unknown.png") and c.back.contains("in front of the door"), "heard of: a name, no photograph")
	GameState.set_flag("odile_met")
	c = _profile("Odile")
	check(c.photo.ends_with("odile.png") and c.back.contains("Ask what she's writing"), "met: photograph, and what he hasn't asked yet")
	Investigation.learn("c_government")
	Investigation.apply({ "suspicion": { "odile": 1 } })
	c = _profile("Odile")
	check(not c.back.contains("Ask what she's writing") and c.back.contains("Money, or a favour"), "asked: the next loose end instead")
	check(c.facts[1] == "Wary of me" and c.back.contains("One more wrong question"), "warns him when she's close to stopping")
	GameState.set_flag("odile_closed")
	c = _profile("Odile")
	check(not c.back.contains("Loose ends") and c.back.contains("staying down"), "too late: loose ends go, the reason stays")
	GameState.set_flag("nightly_crate_taken")
	Inventory.add("halloran_crate")
	check(_profile("Halloran").back.contains("first stoop"), "an errand in hand is a loose end")

	GameState.mode = GameState.Mode.EXPLORE
	GameUI.open_prep()
	var desk: PrepScreen = GameUI.prep_screen
	desk.open_section("people")
	check(desk._photo.visible and desk._cards.size() >= 3, "photographs on the desk")
	_press(KEY_SPACE)
	check(not desk._photo.visible and desk._text.text.begins_with("Where:"), "confirm turns the photograph over")
	_press(KEY_D)
	check(desk._photo.visible and desk._page == 0, "the next person starts face up")
	_click(PrepScreen.CARD.position + Vector2(20, 20))
	check(desk._page == 1, "a click turns it over too")
	desk.close()
	GameState.reset()


# --- questions and "Where was I?" ---------------------------------------------

func _question(title: String) -> Dictionary:
	for c in Questions.cards():
		if c.title == title:
			return c
	return {}


func _test_questions() -> void:
	print("Questions")
	GameState.reset()
	check(Questions.cards().is_empty(), "nothing to ask before it starts")
	# Every flag and note they ask about must be one the game really has.
	var source := ""
	for file in DirAccess.get_files_at("res://data/dialogue"):
		source += FileAccess.get_file_as_string("res://data/dialogue/" + file)
	for file in DirAccess.get_files_at("res://scripts/world"):
		if file.ends_with(".gd"):
			source += FileAccess.get_file_as_string("res://scripts/world/" + file)
	var bad: Array = []
	var entries: Array = Questions.recap_entries().duplicate()
	for q in Questions.all():
		entries += [q.show] + q.answers + q.clues
		for c in q.clues:
			if c.has("hint"):
				entries.append(c.hint)
	for e in entries:
		for f in e.get("requires", {}):
			if not (source.contains('"%s": true' % f) or source.contains('set_flag("%s")' % f)):
				bad.append("flag never set: " + f)
		var note: String = e.get("needs", {}).get("intel", "")
		if note != "" and Investigation.note(note).is_empty():
			bad.append("no note: " + note)
	check(bad.is_empty(), "they match the game %s" % str(bad))

	GameState.set_flag("prep_started")
	check(_question("Who hired me?").back.contains("brown ink") and not _question("Who hired me?").back.contains("?"), "one clue, and no hint too early")
	GameState.set_flag("pell_met")
	check(_question("Who hired me?").back.contains("? I haven't seen what's behind") and _question("What is an appointment?").back.contains("? There's something about the carpet"), "hints, once they're any use")
	GameState.set_flag("lair_done")
	check(not _question("What is an appointment?").back.contains("? There's"), "and not when it's too late")
	GameState.set_flag("bar_seen")
	var who := _question("Who is Harlequin?")
	check(who.back.contains("? Two regulars") and who.text.contains("missed something"), "a gap says where to look")
	Investigation.learn("h_descriptions")
	who = _question("Who is Harlequin?")
	check(who.back.contains("- Two regulars") and not who.back.contains("? Two regulars") and who.text.contains("It depends"), "found: a clue and a better answer")
	for id in ["h_gloves", "h_brown", "h_him_first"]:
		Investigation.learn(id)
	check(_question("Who is Harlequin?").text.contains("Two men") and _question("Who hired me?").text.contains("cough"), "the big answers, in plain words")
	GameState.set_flag("gun_cleaned")
	check(_question("What happened to Tobias?").back == "", "he isn't asking that one")

	# After every step, there is something to say and it fits.
	GameState.reset()
	var was := Fonts.body_size
	var over: Array = []
	for e in Questions.recap_entries():
		for f in e.requires:
			GameState.set_flag(f)
		if Questions.recap() != e:
			bad.append(e.last)
		for size_name in Fonts.TEXT_SIZES:
			Fonts.body_size = Fonts.TEXT_SIZES[size_name]
			GameUI.recap_card.open()
			if not GameUI.recap_card.fits():
				over.append("%s: %s" % [size_name, e.last])
			GameUI.recap_card.close()
	Fonts.body_size = was
	check(bad.is_empty() and over.is_empty(), "where was I, step by step %s %s" % [bad, over])
	GameState.reset()


# --- played with real keys --------------------------------------------------

## What Derrick was about to use when E was pressed.
var _used: Interactable = null

func _use(at: Vector2, facing: Vector2) -> void:
	var place: Location = get_tree().current_scene
	place.player.global_position = at
	place.player.face(facing)
	await _seconds(0.15)
	_used = (place.player.get_node("Interactor") as Interactor).target
	_press(KEY_E)
	await _seconds(0.1)


func _enter(scene: String) -> void:
	await _until(func(): return _scene_name() == scene, 5.0)
	await _wait_router()
	check(_scene_name() == scene, "now in %s" % scene)


## Press through lines until an answer is needed (or it ends).
func _to_choice() -> void:
	var box: DialogueBox = GameUI.dialogue_box
	var guard := 0
	while DialogueManager.is_active() and not box._choice_panel.visible and guard < 80:
		_press(KEY_SPACE)
		await get_tree().process_frame
		guard += 1


## Walking from one street to the next keeps him at the same height.
func _test_crossings() -> void:
	print("From street to street")
	_take_over_current_scene()
	GameState.reset()
	for f in ["motel_entered", "night_one_done", "night_two", "tallow_seen", "funeral_card", "prep_done"]:
		GameState.set_flag(f)
	# from, start x, key, to, spawn, x he stops at
	var ways := [
		[ScenePaths.CITY_MOTEL, 452.0, "move_right", "TallowStreet", "west"],
		[ScenePaths.TALLOW_STREET, 26.0, "move_left", "CityMotel", "east"],
		[ScenePaths.TALLOW_STREET, 614.0, "move_right", "Assembly", "west"],
		[ScenePaths.ASSEMBLY, 26.0, "move_left", "TallowStreet", "east"],
	]
	for way in ways:
		for y in [60.0, 96.0, 121.0, 150.0, 178.0]:  # the first and last: against the wall and the kerb
			GameState.spawn_point = "west" if way[2] == "move_left" else "east"
			await _go(way[0])
			var place: Location = get_tree().current_scene
			var area: Rect2 = place.get_node("Bounds").walk_rect
			place.player.global_position = Vector2(way[1], clampf(y, area.position.y + 8, area.end.y - 4))
			var along := "move_up" if y < 70.0 else "move_down"
			if y < 70.0 or y > 170.0:
				Input.action_press(along)
				await _seconds(0.3)
				Input.action_release(along)
			Input.action_press(way[2])
			await _until(func(): return SceneRouter.is_busy(), 3.0)
			Input.action_release(way[2])
			var left_at := place.player.global_position.y
			await _enter(way[3])
			var there: Location = get_tree().current_scene
			var at := there.player.global_position
			var top: float = there.get_node("Bounds").walk_rect.position.y + 5.0  # one pavement starts a little lower
			check(absf(at.y - maxf(left_at, top)) < 1.0, "%s: left at %.1f, came in at %.1f" % [way[3], left_at, at.y])
			check(absf(at.x - (there.get_node("Spawns/" + way[4]) as Node2D).position.x) < 1.0, "far enough in")
			check(there.player.collision_mask == 1 and not there.player.test_move(there.player.global_transform, Vector2.ZERO), "on solid ground, not in anything")
			check(GameState.can_move() and is_nan(GameState.crossing_y), "and he can move")
	GameState.reset()


## Every door opens for him, both ways, and shuts again.
func _test_doorways() -> void:
	print("Doors")
	_take_over_current_scene()
	for way in [[ScenePaths.CITY_MOTEL, "motel_door", "MotelDoor"], [ScenePaths.CITY_MOTEL, "front_doors", "MainDoors"],
			[ScenePaths.TALLOW_STREET, "bar_door", "BellDoor"], [ScenePaths.STREET, "office_door", "Doorway"],
			[ScenePaths.BAR, "door", "Doorway"], [ScenePaths.MOTEL_ROOM, "door", "Doorway"], [ScenePaths.APPOINTMENTS, "door", "Doorway"]]:
		GameState.reset()
		for f in ["tallow_seen", "motel_entered", "night_one_done", "bar_seen", "street_entered", "app_seen"]:
			GameState.set_flag(f)
		GameState.spawn_point = way[1]
		SceneRouter.change_scene(way[0], 0.05)
		await get_tree().process_frame
		await _until(func(): return get_tree().current_scene is Location and get_tree().current_scene.scene_file_path == way[0], 3.0)
		var place: Location = get_tree().current_scene
		var door: Doorway = place.get_node(way[2])
		check(not place.player.visible and door.openness == 0.0, "%s: shut, nobody there yet" % way[2])
		await _until(func(): return door.openness >= 1.0, 2.0)
		check(door.openness >= 1.0, "it opens")
		await _until(func(): return place.player.visible, 1.0)
		await _until(func(): return not door.is_open and door.openness == 0.0, 3.0)
		check(place.player.visible and door.openness == 0.0, "he's out, and it shuts behind him")
		await _seconds(0.2)
		check(place.player.collision_mask == 1 and place.player.modulate.is_equal_approx(Color.WHITE), "himself again")
		if place.has_node("Spawns/" + way[1]) and door.spawn != "":
			check(place.player.global_position.distance_to((place.get_node("Spawns/" + way[1]) as Node2D).position) < 1.0, "in front of it")
		DialogueManager.stop()
		place.leave_by(door, ScenePaths.ASSEMBLY, "west")  # none of these is there
		await _until(func(): return door.openness >= 1.0, 2.0)
		check(door.openness >= 1.0 and place.player.visible, "it opens for him to leave")
		await _until(func(): return SceneRouter.is_busy(), 2.0)
		check(SceneRouter.is_busy() and not place.player.visible and not door.is_open, "through it, and it shuts")
		await _enter("Assembly")
	GameState.reset()


func _test_evening() -> void:
	print("First evening")
	_take_over_current_scene()
	GameState.reset()
	for id in ["contract_harlequin", "golden_revolver", "fake_id"]:
		Inventory.add(id)
	GameState.set_flag("motel_entered")

	# Not before the contract.
	GameState.spawn_point = "motel_door"
	await _go(ScenePaths.CITY_MOTEL)
	var place: Location = get_tree().current_scene
	place.player.global_position = Vector2(452, 100)
	Input.action_press("move_right")
	await _until(func(): return DialogueManager.is_active(), 3.0)
	Input.action_release("move_right")
	check(GameUI.dialogue_box.current_text().begins_with("Lights that way"), "he won't go into town unprepared")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(place.player.global_position.x < 460 and _scene_name() == "CityMotel", "he steps back")

	# The desk.
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return GameState.can_move(), 4.0)
	await _use(Vector2(164, 90), Vector2.UP)
	check(GameUI.dialogue_box.current_text().begins_with("I put the bag down"), "E at the desk: bag down")
	await _talk_through()
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.document_viewer, "the contract is on the desk")
	_press(KEY_ESCAPE)
	await _seconds(0.1)
	check(DialogueManager.is_active(), "he notices what's missing")
	await _talk_through()
	await _seconds(0.1)
	var desk: PrepScreen = GameUI.prep_screen
	check(GameUI.top_overlay() == desk and desk.section().id == "contract", "the desk opens")
	_press(KEY_SPACE)
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.document_viewer, "read the contract from the desk")
	_press(KEY_ESCAPE)
	await _seconds(0.1)
	_press(KEY_S)  # questions
	_press(KEY_S)
	check(desk.section().id == "harlequin" and desk.current_card().text.count("nothing") == 6, "file on Harlequin: nothing, six times")
	desk.open_section("map")
	check(desk._map.visible and desk._cards.size() == 2, "map: the motel, and the part with no name")
	_press(KEY_D)
	check(desk._card == 1, "right turns the card")
	desk.open_section("documents")
	check(desk._cards.size() == 2, "contract and papers on file")
	desk.open_section("room")
	_press(KEY_SPACE)
	await _seconds(0.1)
	check(not GameUI.is_overlay_open() and GameUI.dialogue_box.current_text().begins_with("One door"), "get up and look round the room")
	await _talk_through()
	await _until(func(): return DialogueManager.is_active(), 2.0)
	check(GameUI.dialogue_box.current_text().begins_with("Everything I know"), "then: time for a drink")
	await _talk_through()
	check(GameState.can_move() and GameState.get_flag("prep_done") == true, "free to go")
	await _use(Vector2(164, 90), Vector2.UP)
	check(GameUI.top_overlay() == desk, "the desk opens straight away next time")
	_press(KEY_ESCAPE)
	await _seconds(0.1)
	check(GameState.can_move(), "and closes without another speech")

	# Out, and along to Tallow Street.
	await _use(Vector2(274, 66), Vector2.UP)
	await _enter("CityMotel")
	place = get_tree().current_scene
	place.player.global_position = Vector2(455, 100)
	Input.action_press("move_right")
	await _until(func(): return SceneRouter.is_busy(), 3.0)
	Input.action_release("move_right")
	await _enter("TallowStreet")
	await _until(func(): return DialogueManager.is_active(), 3.0)
	await _talk_through()
	check(GameState.can_move() and GameState.current_scene == ScenePaths.TALLOW_STREET, "Tallow Street, saved")
	place = get_tree().current_scene

	# Everything on the street can be reached and answers.
	place.overhear._fired = true
	for spot in [["Provisions", 64], ["Tailor", 188], ["Ribbons", 318], ["ShopDoor", 117], ["FirstDoor", 273], ["Board", 406], ["Statue", 459], ["BarWindow", 548]]:
		await _use(Vector2(spot[1], 82), Vector2.UP)
		check(DialogueManager.is_active() and _used and _used.name == spot[0], "%s answers" % spot[0])
		await _to_choice()
		DialogueManager.stop()
	for who in ["Pim", "Osk", "Maret", "Bastian", "Ilse"]:
		var n: NPC = place.get_node("World/" + who)
		await _use(n.position + Vector2(0, 12), Vector2.UP)
		check(_used == n.interactable and DialogueManager.is_active(), "%s talks" % who)
		await _to_choice()
		DialogueManager.stop()
	check(Investigation.knows("c_daystaff") and Investigation.knows("c_provisions"), "the street teaches him things")
	place.overhear._fired = false
	place.player.global_position = Vector2(300, 100)
	await _until(func(): return DialogueManager.is_active(), 2.0)
	check(GameUI.dialogue_box.current_text().contains("Dorsey"), "neighbours overheard")
	await _talk_through()

	# Cups: litter until Osk asks for them.
	var cup: Pickup = place.get_node("Interactables/Cup1")
	check(cup._sprite.visible and not cup.enabled, "a cup nobody wants yet")
	GameState.set_flag("cups_job")
	for i in 3:
		cup = place.get_node("Interactables/Cup%d" % (i + 1))
		await _use(cup.position + Vector2(0, 8), Vector2.UP)
		check(GameState.get_flag("nightly_cup_%d" % (i + 1)) == true and not cup._sprite.visible, "cup %d picked up" % (i + 1))

	# Buy a paper with the mouse.
	await _use(Vector2(476, 90), Vector2.UP)
	await _to_choice()
	var list: MenuList = GameUI.dialogue_box._choice_list
	check(list != null and list._labels.size() == 3, "three answers on screen")
	var at: Vector2 = list.global_position + Vector2(20, list.line_height * 0.5)
	await _click(at)
	await _seconds(0.1)
	check(GameState.money == 43, "clicking an answer picks it, and pays")
	check(GameUI.money_tag.is_shown() and GameUI.money_tag._change.text == "-2", "the purse shows what it cost")
	await _talk_through()
	check(Inventory.has("newspaper"), "he has the paper")

	# The Bell.
	await _use(Vector2(583, 82), Vector2.UP)
	await _enter("Bar")
	await _until(func(): return DialogueManager.is_active(), 4.0)
	await _talk_through()
	place = get_tree().current_scene
	for spot in [["Bell", Vector2(128, 98), Vector2.UP], ["Coat", Vector2(250, 68), Vector2.UP], ["Stove", Vector2(290, 70), Vector2.UP], ["Counter", Vector2(168, 98), Vector2.UP]]:
		await _use(spot[1], spot[2])
		check(DialogueManager.is_active() and _used and _used.name == spot[0], "%s answers" % spot[0])
		await _to_choice()
		if spot[0] == "Counter":
			_press(KEY_SPACE)  # red wine
			await _to_choice()
			check(GameState.money == 38 and GameState.get_flag("had_drink") == true, "a glass of wine")
		DialogueManager.stop()
	for who in ["PatronA", "PatronB", "Odile"]:
		var n: NPC = place.get_node("World/" + who)
		await _use(n.position + (Vector2(-14, 0) if who == "Odile" else Vector2(0, -10)), Vector2.RIGHT if who == "Odile" else Vector2.DOWN)
		check(_used == n.interactable and DialogueManager.is_active(), "%s can be spoken to" % who)
		if who != "Odile":
			await _talk_through()
	# Odile, by keyboard: first answers all the way, then pay.
	for keys in [0, 0, 0, 0, 0, 0]:
		await _to_choice()
		_press(KEY_SPACE)
		await _seconds(0.05)
	await _talk_through()
	check(Investigation.knows("p_rook") and GameState.money == 13, "Odile gives up a name")
	check(GameState.can_move(), "control back in the bar")

	# Save, quit to nothing, load: still there.
	GameState.reset()
	check(SaveManager.load_game() and Investigation.knows("p_rook") and GameState.money == 13 \
		and GameState.current_scene == ScenePaths.BAR and Inventory.has("contract_harlequin"), "it was all saved")
	await _go(ScenePaths.BAR)
	check(GameState.can_move(), "Continue in the bar")

	# Home with a name.
	await _use(Vector2(38, 66), Vector2.UP)
	await _enter("TallowStreet")
	await _until(func(): return DialogueManager.is_active(), 3.0)
	check(GameUI.dialogue_box.current_text().begins_with("A clerk who buys"), "he puts it together outside")
	await _talk_through()
	place = get_tree().current_scene
	place.player.global_position = Vector2(24, 100)
	Input.action_press("move_left")
	await _until(func(): return SceneRouter.is_busy(), 3.0)
	Input.action_release("move_left")
	await _enter("CityMotel")
	check(get_tree().current_scene.player.global_position.x > 430, "back on the motel block, right-hand side")
	await _use(Vector2(362, 82), Vector2.UP)
	check(GameUI.dialogue_box.current_text().begins_with("There's a side door"), "the building with the columns")
	await _talk_through()
	await _use(Vector2(243, 84), Vector2.UP)
	await _enter("MotelRoom")
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("One name"), "back in room six")
	await _talk_through()
	check(GameState.get_flag("night_one_done") == true and GameState.can_move(), "a reason to go back out tomorrow")

	# Bed: rent, and a new night.
	await _use(Vector2(70, 104), Vector2.LEFT)
	await _to_choice()
	_press(KEY_SPACE)
	await _until(func(): return SceneRouter.is_busy(), 2.0)
	await _wait_router()
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("Dark again"), "he sleeps through the day")
	await _talk_through()
	check(GameState.night == 2 and GameState.money == 3 and GameState.can_move(), "ten marks lighter")
	GameState.reset()
	check(SaveManager.load_game() and GameState.night == 2 and GameState.money == 3, "and it's saved")

	# Night two: Rook.
	await _go(ScenePaths.MOTEL_ROOM)  # as Continue does
	await _use(Vector2(274, 66), Vector2.UP)
	await _enter("CityMotel")
	check(get_tree().current_scene.get_node_or_null("World/Rook") == null, "no Rook until he's waited for")
	await _use(Vector2(362, 82), Vector2.UP)
	await _to_choice()
	_press(KEY_SPACE)
	await _until(func(): return SceneRouter.is_busy(), 2.0)
	await _wait_router()
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("The side door opens"), "he waits, and Rook comes out")
	place = get_tree().current_scene
	check(place.rook != null and place.rook.is_here(), "Rook is on his step")
	await _to_choice()
	_press(KEY_SPACE)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_S)
	_press(KEY_SPACE)  # third answer: Another night
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("rook_met") == true and GameState.can_move(), "met, and control back")
	SaveManager.load_game()
	check(GameState.get_flag("rook_met") == true and GameState.get_flag("nightly_rook_here") == true, "meeting saved")
	await _go(ScenePaths.CITY_MOTEL)
	place = get_tree().current_scene
	await _use(Vector2(352, 94), Vector2.UP)
	check(_used == place.rook.interactable and DialogueManager.is_active(), "he can be spoken to again")
	await _to_choice()
	_press(KEY_SPACE)  # Tell me about Elspeth
	await _talk_through()
	check(GameState.get_flag("rook_gave") == true, "he helps")
	await _seconds(1.6)
	check(not is_instance_valid(place.rook), "and goes home")
	GameState.spawn_point = "west"
	await _go(ScenePaths.TALLOW_STREET)
	await _until(func(): return GameState.can_move(), 3.0)
	await _use(Vector2(361, 80), Vector2.UP)
	check(_used and _used.name == "ThirdDoor", "his door can be looked at")
	await _talk_through()
	check(Investigation.knows("p_rook_wife"), "and there's the ribbon")
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("An appointment"), "thinking it over in room six")
	await _talk_through()
	await _use(Vector2(96, 76), Vector2.UP)
	check(_used and _used.name == "LooseBoard", "the board is where he said")
	await _talk_through()
	SaveManager.delete_save()


## From sleeping in room six to the second meeting, with keys.
func _sleep(first_words: String) -> void:
	await _use(Vector2(70, 104), Vector2.LEFT)
	await _to_choice()
	_press(KEY_SPACE)
	await _until(func(): return SceneRouter.is_busy(), 2.0)
	await _wait_router()
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with(first_words), "wakes: %s (%s: %s)" % [first_words, DialogueManager.current_id(), GameUI.dialogue_box.current_text()])


func _into_the_office() -> void:
	await _go(ScenePaths.CITY_MOTEL)
	await _use(Vector2(392, 84), Vector2.UP)
	check(_used and _used.name == "FrontDoors", "the main doors")
	await _to_choice()
	_press(KEY_SPACE)
	await _enter("Appointments")


func _test_pell_played() -> void:
	print("Secretary Pell, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_card_in_hand()
	GameState.flags.erase("pell_card")
	Inventory.remove("pell_card")
	for f in ["motel_entered", "prep_started", "prep_done", "rook_thoughts", "city_arrived", "tallow_seen", "bar_seen"]:
		GameState.set_flag(f)
	await _go(ScenePaths.MOTEL_ROOM)
	await _sleep("Dark again")
	await _talk_through()
	check(Inventory.has("pell_card"), "the card is there after one sleep")

	await _into_the_office()
	await _until(func(): return DialogueManager.is_active(), 5.0)
	check(GameUI.dialogue_box.current_text().begins_with("It's the cleanest"), "first look at the office")
	await _talk_through()
	check(GameState.can_move(), "and he can walk about")
	SaveManager.load_game()
	check(GameState.current_scene == ScenePaths.APPOINTMENTS and Inventory.has("pell_card"), "saved in the office")
	await _go(ScenePaths.APPOINTMENTS)
	var spots := {"Oak": [Vector2(128, 72), Vector2.UP], "Clock": [Vector2(212, 70), Vector2.UP], "Diary": [Vector2(258, 104), Vector2.UP]}
	for spot in spots:
		await _use(spots[spot][0], spots[spot][1])
		check(_used and _used.name == spot, "can look at: " + spot)
		await _talk_through()
	check(Investigation.knows("h_carpet"), "the footprints")
	for who in ["PetitionerA", "PetitionerB", "Guard1", "Guard2"]:
		var npc: NPC = get_tree().current_scene.get_node("World/" + who)
		var below: bool = who.begins_with("Guard")
		await _use(npc.global_position + (Vector2(0, 14) if below else Vector2(0, -14)), Vector2.UP if below else Vector2.DOWN)
		check(_used == npc.interactable, "can talk to: " + who)
		await _talk_through()
	await _use(Vector2(160, 118), Vector2.UP)
	check(_used != null and DialogueManager.is_active(), "Pell, across his desk")
	for i in 2:  # first answer, then the last one
		await _to_choice()
		if i == 1:
			_press(KEY_W)
		_press(KEY_SPACE)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("pell_met") == true and GameState.get_flag("named_tomas") == true, "met him")
	await _use(Vector2(38, 66), Vector2.UP)
	await _enter("CityMotel")
	check(get_tree().current_scene.player.global_position.distance_to(Vector2(392, 84)) < 4.0, "back out by the main doors")

	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("The diary's full"), "thinking about Pell in room six")
	await _talk_through()
	await _sleep("Dark again")
	await _talk_through()
	check(Wallet.rent() == 12 and GameState.can_move(), "the rent slip")
	_say("bar_tomas", [])
	_say("bar_odile", [])
	GameState.mode = GameState.Mode.EXPLORE
	await _into_the_office()
	await _until(func(): return GameState.can_move(), 5.0)
	await _use(Vector2(160, 118), Vector2.UP)
	for i in 2:
		await _to_choice()
		_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("pell_second") == true and GameState.can_move(), "second meeting")
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("No shouting"), "and what he makes of it")
	await _talk_through()
	SaveManager.delete_save()


func _test_favour_played() -> void:
	print("Pell's favour, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_second_card()
	GameState.flags.erase("pell_card_2")
	Inventory.remove("pell_card_2")
	for f in ["motel_entered", "prep_started", "prep_done", "rook_thoughts", "pell_thoughts", "pell_thoughts_2", "app_seen", "city_arrived", "tallow_seen", "bar_seen"]:
		GameState.set_flag(f)
	GameState.money = 60
	await _go(ScenePaths.MOTEL_ROOM)
	await _sleep("Dark again")
	await _talk_through()
	check(Inventory.has("pell_card_2") and GameState.can_move(), "the second card after one sleep")
	await _into_the_office()
	await _until(func(): return GameState.can_move(), 5.0)
	await _use(Vector2(160, 118), Vector2.UP)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)  # I don't give people names.
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("gave_nothing") == true and GameState.can_move(), "told him no, with real keys")
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("It was a perfectly"), "and what he makes of that")
	await _talk_through()
	var had := GameState.money
	await _sleep("Dark again")
	await _talk_through()
	check(GameState.money == had - 12 - 12 and GameState.can_move(), "rent and the contribution (%d to %d)" % [had, GameState.money])
	SaveManager.load_game()
	check(GameState.get_flag("favour_landed") == true and Inventory.has("pell_card_2"), "saved")
	await _go(ScenePaths.BAR)
	var paper: Texture2D = get_tree().current_scene.get_node("World/OdileTable").texture
	GameState.set_flag("gave_odile")
	await _go(ScenePaths.BAR)
	check(get_tree().current_scene.get_node("World/OdileTable").texture != paper, "Odile's table is bare if he named her")
	SaveManager.delete_save()


func _test_night_played() -> void:
	print("The last hour, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_note_under_door()
	Inventory.add("golden_revolver")
	for f in ["pim_met", "pim_told", "plan_idea", "plan_thoughts", "pell_written", "bell_set", "motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "bar_seen"]:
		GameState.set_flag(f)
	GameState.money = 60
	await _go(ScenePaths.MOTEL_ROOM)
	await _sleep("Dark again")
	await _talk_through()
	check(GameState.get_flag("pell_night") == true, "tonight")
	await _into_the_office()
	var office: AppointmentsOffice = get_tree().current_scene
	check(office.get_node_or_null("World/Guard1") == null and office.get_node_or_null("World/PetitionerA") == null and office.get_node_or_null("World/SecretaryRook") == null, "nobody else there")
	await _until(func(): return DialogueManager.is_active(), 12.0)
	check(DialogueManager.current_id() == "pell_called", "he's been called")
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	var seen: Array = []
	var look := func(id: String): seen.append(id)
	DialogueManager.picture_changed.connect(look)
	for part in ["pell_inside", "pell_back", "pell_shot"]:
		if part == "pell_shot":  # between the two, without a word
			await _until(func(): return GameUI.pictures.current == "bell_tomas", 3.0)
			seen.append(GameUI.pictures.current)
			await _until(func(): return GameUI.pictures.current == "pell_gun", 3.0)
			seen.append(GameUI.pictures.current)
		await _until(func(): return DialogueManager.is_active(), 12.0)
		check(DialogueManager.current_id() == part, part)
		check(office.oak.is_open == (part == "pell_back"), "the oak door")
		await _talk_through()
	DialogueManager.picture_changed.disconnect(look)
	check(seen == ["coat_gun", "pell_back", "bell_tomas", "pell_gun", "black", "oak_tracks", "pell_hand"], "shown as it happens: %s" % [seen])
	await _until(func(): return GameState.can_move() and GameUI.pictures.current == "", 3.0)
	check(GameState.get_flag("pell_dead") == true and office.tracks.visible and GameUI.pictures.current == "" and GameState.can_move(), "over")
	SaveManager.load_game()
	check(GameState.get_flag("pell_dead") == true and Inventory.has("golden_revolver"), "saved")
	await _go(ScenePaths.APPOINTMENTS)
	check(GameState.can_move() and get_tree().current_scene.get_node_or_null("World/Pell") == null, "Continue: it doesn't play twice")
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(GameUI.dialogue_box.current_text().begins_with("One shot"), "what he tells himself")
	await _talk_through()
	await _sleep("Dark again")
	await _talk_through()
	await _into_the_office()
	await _until(func(): return GameState.can_move(), 5.0)
	check(get_tree().current_scene.get_node_or_null("World/Guard1") != null, "the guards are back")
	await _use(Vector2(160, 118), Vector2.UP)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("rook_desk") == true and GameState.can_move(), "Rook, across Pell's desk")
	SaveManager.delete_save()


func _test_funeral_played() -> void:
	print("The funeral, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_black_card()
	GameState.flags.erase("funeral_card")
	GameState.flags.erase("at_funeral")
	Inventory.remove("funeral_card")
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen"]:
		GameState.set_flag(f)
	GameState.money = 60
	await _go(ScenePaths.TALLOW_STREET)
	var street: Location = get_tree().current_scene
	street.player.global_position = Vector2(626, 124)
	await _until(func(): return DialogueManager.is_active(), 3.0)
	check(DialogueManager.current_id() == "tallow_east", "no reason to go up there yet")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(_scene_name() == "TallowStreet", "turned back")

	await _go(ScenePaths.MOTEL_ROOM)
	await _sleep("Dark again")
	await _talk_through()
	check(Inventory.has("funeral_card") and GameState.can_move(), "the black-edged card")
	await _go(ScenePaths.TALLOW_STREET)
	street = get_tree().current_scene
	check(street.get_node_or_null("World/Pim") == null and street.get_node_or_null("World/Osk") != null, "the mourners have left the street")
	await _use(Vector2(583, 82), Vector2.UP)
	check(DialogueManager.current_id() == "bar_closed", "the Bell is shut")
	await _talk_through()
	street.player.global_position = Vector2(626, 124)
	await _enter("Assembly")
	await _until(func(): return DialogueManager.is_active(), 5.0)
	check(DialogueManager.current_id() == "funeral_arrive", "the steps")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.load_game()
	check(GameState.current_scene == ScenePaths.ASSEMBLY and GameState.get_flag("at_funeral") == true, "saved before the service")
	await _go(ScenePaths.ASSEMBLY)
	var steps: AssemblySteps = get_tree().current_scene
	for who in ["Tomas", "Odile", "Ilse", "Maret", "Bastian", "MournerA", "MournerB", "Rook", "Guard1", "Guard2", "Pim", "Vera"]:
		var npc: NPC = steps.get_node("World/" + who)
		var above: bool = who == "Vera"
		await _use(npc.global_position + Vector2(0, -14 if above else 14), Vector2.DOWN if above else Vector2.UP)
		check(_used == npc.interactable, "can talk to: " + who)
		await _talk_through()
	for spot in { "Coffin": [Vector2(160, 130), Vector2.UP], "Chair": [Vector2(160, 92), Vector2.UP], "View": [Vector2(294, 86), Vector2.UP] }.keys():
		var at: Vector2 = { "Coffin": Vector2(160, 130), "Chair": Vector2(160, 92), "View": Vector2(294, 86) }[spot]
		await _use(at, Vector2.UP)
		check(_used and _used.name == spot, "can look at: " + spot)
		await _talk_through()
	check(Investigation.knows("h_shallow") and Investigation.knows("c_funeral") and not Investigation.knows("h_cushion"), "what there is to notice")

	await _use(Vector2(122, 149), Vector2.UP)
	check(_used and _used.name == "Place", "his place")
	for part in ["funeral_place", "funeral_letter", "funeral_ribbon", "vera_first"]:
		await _until(func(): return DialogueManager.is_active(), 12.0)
		check(DialogueManager.current_id() == part, part)
		if part in ["funeral_ribbon", "vera_first"]:
			await _to_choice()
			_press(KEY_S)
			_press(KEY_SPACE)
			await _seconds(0.1)
		await _talk_through()
	await _until(func(): return DialogueManager.is_active(), 6.0)
	check(DialogueManager.current_id() == "funeral_after", "alone on the steps")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(GameState.get_flag("alibi_tomas") == true and GameState.can_move(), "told her about Tomas, with real keys")
	await _use(Vector2(160, 92), Vector2.UP)
	await _talk_through()
	check(Investigation.knows("h_cushion"), "the cushion")
	SaveManager.load_game()
	await _go(ScenePaths.ASSEMBLY)
	steps = get_tree().current_scene
	check(GameState.can_move() and steps.get_node_or_null("World/Vera") == null and steps.get_node_or_null("World/Coffin") != null, "Continue: it doesn't play twice")

	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	check(DialogueManager.current_id() == "motel_after_funeral", "what he makes of it")
	await _talk_through()
	await _go(ScenePaths.BAR)
	await _use(Vector2(168, 104), Vector2.UP)
	await _talk_through()
	check(GameState.get_flag("alibi_ok") == true, "Tomas covers for him")
	Wallet.new_night()
	await _go(ScenePaths.ASSEMBLY)
	check(get_tree().current_scene.get_node_or_null("World/Coffin") == null and get_tree().current_scene.get_node_or_null("Interactables/Chair") == null, "cleared away the next night")
	SaveManager.delete_save()


func _test_visit_played() -> void:
	print("The visit, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_knock("At the Mute")
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "overheard_stair", "bar_seen", "steps_seen", "funeral_thoughts"]:
		GameState.set_flag(f)
	GameState.money = 60
	await _go(ScenePaths.MOTEL_ROOM)
	var room: Location = get_tree().current_scene
	check(room.vera != null and not room.vera.visible, "not here yet")
	await _use(Vector2(262, 100), Vector2.RIGHT)
	check(_used == null or _used.get_parent() != room.vera, "and nobody invisible to bump into or talk to")
	await _sleep("Dark again")
	check(DialogueManager.current_id() == "motel_wake_visit", "a knock")
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.is_active(), 10.0)
	room = get_tree().current_scene
	check(DialogueManager.current_id() == "vera_visit" and room.vera.visible and room.vera.global_position.distance_to(room.player.global_position) < 60.0, "she's in the room")
	await _to_choice()
	_press(KEY_SPACE)    # the coffee
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_S)        # it wasn't Rook
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_SPACE)    # gloves
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.is_active(), 10.0)
	check(DialogueManager.current_id() == "vera_visit_after" and not room.doorway.is_open, "gone, and he thinks about it")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(GameState.get_flag("vera_gloves") == true and GameState.get_flag("gun_board") == true and GameState.can_move(), "answers given with real keys")
	SaveManager.load_game()
	await _go(ScenePaths.MOTEL_ROOM)
	check(GameState.get_flag("vera_visited") == true and get_tree().current_scene.vera == null and GameState.can_move(), "Continue: it doesn't play twice")
	await _go(ScenePaths.TALLOW_STREET)
	var vera: NPC = get_tree().current_scene.get_node("World/Vera")
	await _use(vera.global_position + Vector2(0, 14), Vector2.UP)
	check(_used == vera.interactable, "on Tallow Street")
	await _talk_through()
	await _into_the_office()
	await _until(func(): return GameState.can_move(), 5.0)
	await _use(Vector2(160, 118), Vector2.UP)
	await _talk_through()
	check(GameState.get_flag("rook_visit") == true, "Rook, and the damp patch")
	await _go(ScenePaths.MOTEL_ROOM)
	SaveManager.delete_save()


func _test_brother_played() -> void:
	print("The brother, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_after_visit()
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts"]:
		GameState.set_flag(f)
	GameState.money = 60
	await _go(ScenePaths.MOTEL_ROOM)
	var night := GameState.night
	await _use(Vector2(70, 104), Vector2.LEFT)
	await _to_choice()
	_press(KEY_SPACE)
	await _until(func(): return DialogueManager.current_id() == "motel_sleepless", 3.0)
	check(DialogueManager.current_id() == "motel_sleepless" and GameState.night == night, "he can't sleep, and nothing's charged yet")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "revolver_clean", 4.0)
	check(DialogueManager.current_id() == "revolver_clean", "the revolver, close up")
	await _to_choice()
	_press(KEY_S)
	_press(KEY_S)
	_press(KEY_SPACE)    # the grip
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # five
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "motel_wake_pell", 10.0)
	var pell: Node2D = get_tree().current_scene.get_node("World/Pell")
	check(DialogueManager.current_id() == "motel_wake_pell" and GameState.get_flag("gun_five") == true and GameState.night == night + 1, "one night gone")
	check(pell.visible and pell.collision_layer == 0, "and Pell by the desk")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "pell_ghost", 4.0)
	await _to_choice()
	_press(KEY_SPACE)    # you were going to shout
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_S)
	_press(KEY_SPACE)    # I'm sorry
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "motel_after_ghost", 6.0)
	check(GameState.get_flag("pell_sorry") == true and get_tree().current_scene.get_node_or_null("World/Pell") == null, "eyes shut, and he's gone")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.load_game()
	await _go(ScenePaths.MOTEL_ROOM)
	check(get_tree().current_scene.get_node_or_null("World/Pell") == null and GameState.can_move(), "Continue: not twice")
	await _go(ScenePaths.TALLOW_STREET)
	var vera: NPC = get_tree().current_scene.get_node("World/Vera")
	await _use(vera.global_position + Vector2(0, 14), Vector2.UP)
	for i in 3:
		await _to_choice()
		if i == 0:
			check(get_tree().current_scene.get_node_or_null("World/Pell") != null, "somebody behind her")
		_press(KEY_SPACE)
		await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("brother_told") == true and GameState.can_move(), "she asks, he answers")
	await _until(func(): return get_tree().current_scene.get_node_or_null("World/Pell") == null, 2.0)
	check(get_tree().current_scene.get_node_or_null("World/Pell") == null, "and nobody there")
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.current_id() == "motel_after_brother", 6.0)
	check(DialogueManager.current_id() == "motel_after_brother", "the photograph")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.load_game()
	check(GameState.get_flag("brother_thoughts") == true and GameState.get_flag("gun_five") == true, "all saved")
	SaveManager.delete_save()


func _test_lair_played() -> void:
	print("The lair, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_before_the_key()
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "rook_secretary"]:
		GameState.set_flag(f)
	GameState.set_flag("office_empty", false)
	GameState.money = 60
	await _go(ScenePaths.APPOINTMENTS)
	check(get_tree().current_scene.has_node("World/PetitionerB"), "she's waiting upstairs")
	await _use(Vector2(160, 118), Vector2.UP)
	await _to_choice()
	_press(KEY_SPACE)    # I could ask after Elspeth
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # none at all
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_SPACE)    # sit down and wait
	await _until(func(): return DialogueManager.current_id() == "office_waited", 8.0)
	var office: Location = get_tree().current_scene
	check(DialogueManager.current_id() == "office_waited" and not office.has_node("World/SecretaryRook") and not office.has_node("World/Guard1"), "everybody's gone home")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _use(Vector2(130, 74), Vector2.UP)
	check(_used and _used.name == "Oak", "the oak door")
	await _to_choice()
	_press(KEY_SPACE)
	await _until(func(): return DialogueManager.current_id() == "lair_arrive", 8.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	var lair: Location = get_tree().current_scene
	check(lair.name == "Lair" and lair.camera != null and GameState.can_move(), "downstairs")
	await _use(Vector2(70, 116), Vector2.UP)
	check(_used and _used.name == "LeftDesk", "the tidy desk")
	await _talk_through()
	await _use(Vector2(150, 138), Vector2.UP)
	await _talk_through()
	check(GameState.get_flag("lair_blood") == true and GameState.can_move(), "the line")
	SaveManager.load_game()
	check(GameState.current_scene == ScenePaths.LAIR, "Continue: back down here")
	await _use(Vector2(290, 74), Vector2.UP)
	check(_used and _used.name == "Coats", "the coats")
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _use(Vector2(340, 110), Vector2.UP)
	check(_used and _used.name == "RightDesk", "the other desk")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "lair_steps", 4.0)
	await _to_choice()
	_press(KEY_SPACE)    # behind the screen
	await _until(func(): return DialogueManager.current_id() == "lair_argue", 10.0)
	check(DialogueManager.current_id() == "lair_argue" and not lair.player.visible and lair.get_node("World/Gloves").visible and not lair.get_node("World/Cough").visible, "hidden, and only one of them in sight")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "lair_woman", 10.0)
	check(lair.get_node("World/Woman").visible, "the woman from upstairs")
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # it's all right
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "lair_after", 14.0)
	check(lair.line_long.modulate.a < 0.05 and not lair.hatch_open.visible, "one board shorter")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "lair_called", 4.0)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "lair_offer", 8.0)
	check(lair.player.visible, "out he comes")
	await _to_choice()
	for i in 3:
		_press(KEY_S)
	_press(KEY_SPACE)    # what do you want from me
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # sixty
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "rook_news", 10.0)
	check(DialogueManager.current_id() == "rook_news" and get_tree().current_scene.has_node("World/SecretaryRook"), "Rook, at the top of the stairs")
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(GameState.get_flag("pay_60") == true and GameState.get_flag("news_lie") == true, "answers kept")
	await _wait_router()
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.current_id() == "motel_after_lair", 6.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("Dark again. I slept")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _go(ScenePaths.APPOINTMENTS)
	check(GameState.get_flag("chair_card") == true and not get_tree().current_scene.has_node("World/PetitionerB") and get_tree().current_scene.has_node("World/Guard1"), "the next evening: one chair empty")
	# from the wardrobe, and after a reload in the middle of it
	for f in ["lair_done", "woman_gone"]:
		GameState.flags.erase(f)
	await _go(ScenePaths.LAIR)
	await _until(func(): return DialogueManager.current_id() == "lair_steps", 5.0)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)
	await _until(func(): return DialogueManager.current_id() == "lair_argue", 10.0)
	lair = get_tree().current_scene
	check(DialogueManager.current_id() == "lair_argue" and lair.get_node("World/Cough").visible and not lair.get_node("World/Gloves").visible, "or the other one")
	DialogueManager.stop() if DialogueManager.has_method("stop") else await _talk_through()
	SaveManager.delete_save()


func _before_the_chair(pay := "Sixty") -> void:
	_before_the_key()
	_say("pell", ["I could ask", "None", "Another"])
	_say("lair_woman", ["Put a"])
	_say("lair_offer", ["What do you want", pay])
	_say("rook_news", ["Nobody"])
	_say("motel_wake_chair", [])


func _test_chair() -> void:
	print("The first night in the chair")
	_before_the_chair()
	check(_opens_at("motel_bed") == "chair" and _profile("Rook").back.contains("pens ready"), "where next: the chair")
	check(_say("pell", ["Not yet"]) and GameState.get_flag("chair_sit") != true, "not yet")
	check(_say("pell", ["Sit down"]) and GameState.get_flag("chair_sit") == true, "sit down")
	for money in [["Take the", 40, "vail_paid"], ["Keep it", 0, "vail_refused"]]:
		for end in [["Lisle", "name_lisle", "lisle"], ["Vail", "name_vail", "vail"], ["Miss Halloran", "name_halloran", "hal"], ["Leave it", "name_none", "none"]]:
			_before_the_chair()
			var had := GameState.money
			check(_say("chair_lisle", ["What if"]) and _say("chair_vail", [money[0]]) and GameState.money == had + money[1] and GameState.get_flag(money[2]) == true, "Vail: " + money[2])
			check(_say("chair_halloran", ["They're dead"]) and Investigation.knows("c_list"), "the ledger")
			var answers: Array = [end[0], end[0]] if end[1] == "name_none" else [end[0]]
			check(_say("chair_name", answers) and GameState.get_flag(end[1]) == true, "written: " + end[1])
			var names := 0
			for f in ["name_lisle", "name_vail", "name_halloran", "name_none"]:
				names += 1 if GameState.get_flag(f) else 0
			check(names == 1 and _opens_at("chair_called").begins_with(end[2]) and _opens_at("motel_after_chair").begins_with(end[2]), "one line, one name")
			_say("chair_gloves", [])
			had = GameState.money
			check(_say("chair_end", []) and GameState.money == had + 60 and GameState.get_flag("chair_one") == true, "sixty, as agreed")
			GameState.set_flag("app_seen")
			check(_opens_at("pell") == "rk_chair" and _question("Why do the clocks have no hands?").text.contains("counting"), "Rook, and the clocks")
			check(_opens_at("tallow_halloran") == ("shut" if end[2] == "hal" else "af_told"), "the shop, that night")
			_say("motel_wake_respect", [])
			check(Investigation.knows("c_two") == (end[2] == "none") and _opens_at("tallow_first_door") == ("l0_r" if end[2] == "none" else "l0"), "the ribbons")
			if end[2] == "hal":
				check(_opens_at("tallow_halloran") == "ribbon" and _profile("Halloran").text.contains("handwriting") and not _profile("Halloran").back.contains("Loose ends"), "nothing left to do for her")
				GameState.set_flag("pim_met")
				check(_say("tallow_pim", []) and GameState.get_flag("pim_vouched") == true and _opens_at("tallow_pim") != "vouch", "Pim, once")
			else:
				_say("tallow_halloran", [])
				check(_opens_at("tallow_halloran") in ["ask", "again", "again_late"], "she still has crates")
	for said in [["It'll only", "hal_lied", "af_lied"], ["I can't", "hal_refused", "af_cant"]]:
		_before_the_chair("Done")
		check(_say("chair_halloran", [said[0]]) and GameState.get_flag(said[1]) == true, "her cousins: " + said[1])
		_say("chair_name", ["Lisle"])
		var had := GameState.money
		_say("chair_end", [])
		check(GameState.money == had + 30 and _opens_at("tallow_halloran") == said[2], "thirty, and she remembers: " + said[2])
	# a crate still in his arms when the ribbon went up
	_before_the_chair()
	_say("chair_name", ["Leave it", "Leave it"])
	_say("chair_end", [])
	_say("motel_wake_respect", [])
	Inventory.add("halloran_crate")
	check(_opens_at("tallow_first_door") == "drop_r" and _say("tallow_first_door", []) and not Inventory.has("halloran_crate"), "the crate can still be left")
	GameState.reset()


## From Rook's pens to the basket outside the door.
func _test_chair_played() -> void:
	print("The first night in the chair, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_before_the_chair()
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "rook_secretary"]:
		GameState.set_flag(f)
	GameState.money = 20
	await _go(ScenePaths.APPOINTMENTS)
	check(not get_tree().current_scene.has_node("World/Vail") and not get_tree().current_scene.has_node("World/Gloves"), "nobody new yet")
	await _use(Vector2(160, 118), Vector2.UP)
	await _to_choice()
	_press(KEY_SPACE)    # sit down
	await _until(func(): return DialogueManager.current_id() == "chair_start", 8.0)
	var office: Location = get_tree().current_scene
	check(DialogueManager.current_id() == "chair_start" and office.player.global_position.distance_to(Vector2(160, 88)) < 2.0 and GameState.get_flag("chair_sit") != true, "behind the desk")
	await _talk_through()
	for who in [["chair_lisle", "PetitionerA", 2], ["chair_vail", "Vail", 0], ["chair_halloran", "Halloran", 1]]:
		await _until(func(): return DialogueManager.current_id() == who[0], 8.0)
		check(DialogueManager.current_id() == who[0] and office.get_node("World/" + who[1]).visible, "a caller: " + who[1])
		await _to_choice()
		for i in who[2]:
			_press(KEY_S)
		_press(KEY_SPACE)
		await _seconds(0.1)
		await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "chair_name", 6.0)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_S)
	_press(KEY_SPACE)    # Miss Halloran
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("name_halloran") == true and GameState.get_flag("hal_lied") == true, "her name")
	await _until(func(): return DialogueManager.current_id() == "chair_called", 4.0)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "chair_gloves", 12.0)
	check(DialogueManager.current_id() == "chair_gloves" and not office.has_node("World/Halloran") and office.has_node("World/PetitionerA") and office.oak.is_open, "she went in, and somebody looks out")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "chair_end", 6.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(GameState.money == 120 and GameState.can_move(), "forty and sixty")
	SaveManager.load_game()
	check(GameState.get_flag("chair_one") == true and GameState.get_flag("chair_sit") != true, "saved, once")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.APPOINTMENTS)
	check(not get_tree().current_scene.has_node("World/Vail") and GameState.can_move(), "and not again")
	await _use(Vector2(160, 118), Vector2.UP)
	check(DialogueManager.current_id() == "office_chair", "my chair")
	await _talk_through()
	await _use(Vector2(206, 108), Vector2.UP)
	check(DialogueManager.current_id() == "pell", "Rook, beside it")
	await _talk_through()
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.current_id() == "motel_after_chair", 6.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("There's a basket")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _go(ScenePaths.TALLOW_STREET)
	await _until(func(): return DialogueManager.current_id() == "tallow_respect", 4.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _use(Vector2(117, 90), Vector2.UP)
	check(_used and _used.name == "ShopDoor" and DialogueManager.get_current_node_id() == "ribbon", "a ribbon on the shop")
	await _talk_through()
	SaveManager.delete_save()


func _before_the_car(written := "Lisle") -> void:
	_before_the_chair()
	_say("chair_lisle", ["What if"])
	_say("chair_vail", ["Take the"])
	_say("chair_halloran", ["It'll only"])
	_say("chair_name", [written, written] if written == "Leave it" else [written])
	_say("chair_gloves", [])
	_say("chair_end", [])
	_say("motel_wake_respect", [])


func _test_respect() -> void:
	print("Respect, and the man in the car")
	for w in [["Lisle", "sec_has", "lisle"], ["Vail", "sec_has", "vail"], ["Miss Halloran", "sec_gone", "l0"], ["Leave it", "sec_has", "l0"]]:
		_before_the_car(w[0])
		check(_opens_at("tallow_ribbons") == w[2] and _opens_at("motel_bed") == "street", "the new card: " + w[0])
		DialogueManager.start("tallow_vera")
		var seen: Array = []
		while DialogueManager.is_active():
			seen.append(DialogueManager.get_current_node_id())
			DialogueManager.advance()
		check(w[1] in seen and Investigation.knows("c_ledger") and _opens_at("tallow_vera") == "again", "the Inspector: " + w[1])
	for gave in [true, false]:
		_before_the_car()
		GameState.set_flag("gave_odile", gave)
		check(_opens_at("bar_odile") == ("sec_np" if gave else "sec") and _say("bar_odile", ["What do you"]) and GameState.get_flag("odile_cowed") == true and not _opens_at("bar_odile").begins_with("sec"), "Odile, once")
	check(_say("bar_tomas", ["Charge me"]) and GameState.get_flag("tomas_sec") == true and not _opens_at("bar_tomas").begins_with("sec"), "Tomas, once")
	check(_opens_at("tallow_maret") == "sec" and _say("tallow_maret", []) and _opens_at("tallow_maret") == "l0", "the stair")
	check(_opens_at("city_car") == "l0" and _say("tallow_osk", []) and GameState.get_flag("car_note") == true and _opens_at("tallow_osk") != "sec", "a note under the cup")
	check(_opens_at("motel_bed") == "car" and _profile("Harlequin").size() > 0 and _opens_at("city_car") == "in", "where next: the car")
	check(_say("city_car", ["Not yet"]) and GameState.get_flag("car_get_in") != true, "not yet")
	# whatever he asks or doesn't, he leaves knowing the things that matter
	for deal in [["I want some", "deal_money", 50], ["You'll get", "deal_yes", 0], ["What if he", "deal_open", 0]]:
		for asked in [[], ["Why me"], ["How do you get"], ["Why do you want", "Why me", "How do you get"]]:
			_before_the_car()
			_say("tallow_osk", [])
			var had := GameState.money
			check(_say("cough_car", asked + ["What does it pay", deal[0]]) and GameState.money == had + deal[2] and GameState.get_flag(deal[1]) == true and GameState.get_flag("car_met") == true, "the deal: %s, asked %d" % [deal[1], asked.size()])
			check(["h_began", "h_me", "p_rook_room", "h_pell_early", "h_deal"].all(func(id): return Investigation.knows(id)), "nothing important missed")
	GameState.set_flag("pell_card")
	GameState.set_flag("prep_started")
	check(_question("Who comes into room six?").text.contains("Rook") and _question("Who hired me?").text.contains("my own car") and _question("How did it start?").text.contains("damp"), "three answers")
	GameState.set_flag("night_one_done")
	check(_opens_at("city_car") == "after" and _opens_at("motel_bed") in ["done", "raised"], "and that's the night")
	GameState.reset()


func _test_cough_played() -> void:
	print("Respect, and the man in the car, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_before_the_car()
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "chair_thoughts", "rook_secretary", "overheard_stair"]:
		GameState.set_flag(f)
	GameState.spawn_point = "west"
	await _go(ScenePaths.TALLOW_STREET)
	await _until(func(): return DialogueManager.current_id() == "tallow_respect", 4.0)
	check(DialogueManager.current_id() == "tallow_respect", "the street goes quiet")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _use(Vector2(236, 114), Vector2.UP)
	check(DialogueManager.current_id() == "tallow_osk", "Osk, waving")
	await _talk_through()
	SaveManager.load_game()
	check(GameState.get_flag("car_note") == true, "the note is saved")
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "east"
	await _go(ScenePaths.CITY_MOTEL)
	await _use(Vector2(214, 120), Vector2.DOWN)
	check(_used and _used.name == "Car", "the car")
	await _to_choice()
	_press(KEY_SPACE)    # get in
	await _until(func(): return DialogueManager.current_id() == "cough_car", 5.0)
	var block: Location = get_tree().current_scene
	check(DialogueManager.current_id() == "cough_car" and not block.player.visible, "somebody in it")
	await _to_choice()
	for i in 3:
		_press(KEY_S)
	_press(KEY_SPACE)    # what does it pay
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_SPACE)    # some of it now
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 5.0)
	check(GameState.can_move() and block.player.visible and GameState.get_flag("deal_money") == true and Investigation.knows("h_me"), "and out again")
	SaveManager.load_game()
	check(GameState.get_flag("car_met") == true and GameState.get_flag("car_get_in") != true, "saved, once")
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.current_id() == "motel_after_car", 6.0)
	check(DialogueManager.current_id() == "motel_after_car", "a receipt")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.delete_save()


## Plays a conversation and lists every line it went through.
func _walk(id: String, picks: Array) -> Array:
	var seen: Array = []
	var left := picks.duplicate()
	GameState.mode = GameState.Mode.EXPLORE
	DialogueManager.start(id)
	while DialogueManager.is_active():
		seen.append(DialogueManager.get_current_node_id())
		var choices: Array = DialogueManager.get_visible_choices()
		if choices.is_empty():
			DialogueManager.advance()
			continue
		var at := -1
		for c in choices:
			if not left.is_empty() and str(c.text).begins_with(left[0]) and c.enabled:
				at = c.index
		if at < 0:
			DialogueManager.stop()
			return []
		left.pop_front()
		DialogueManager.choose(at)
	return seen if left.is_empty() else []


func _before_the_inspector() -> void:
	_before_the_car()
	_say("tallow_osk", [])
	_say("cough_car", ["What does it pay", "You'll get"])
	_say("motel_after_car", [])
	_say("weeks_1", [])
	_say("weeks_2", ["The elder"])
	_say("weeks_3", ["Keep"])
	_say("motel_wake_weeks", [])


func _test_inspector() -> void:
	print("The Inspector's appointment")
	_before_the_car()
	var had := GameState.money
	check(_say("weeks_2", ["The younger"]) and _say("weeks_3", ["Send it"]) and GameState.money == had + 180 and GameState.get_flag("coat_new") == true, "two weeks' pay, less a coat")
	_before_the_inspector()
	check(_opens_at("motel_bed") == "desk" and _opens_at("pell") == "rk_vera" and _profile("Sallow").back.contains("In front of my desk"), "where next: the desk")
	check(_say("pell", ["Not yet"]) and GameState.get_flag("desk_sit") != true and _say("pell", ["Yes"]) and GameState.get_flag("desk_sit") == true, "when he's ready")
	for case in [["rook_signed", "signed"], ["vera_truth", "truth"], ["vera_gloves", "gloves"], ["", "pell"]]:
		_before_the_inspector()
		for f in ["rook_signed", "vera_truth", "vera_gloves"]:
			GameState.set_flag(f, f == case[0])
		var seen: Array = []
		GameState.mode = GameState.Mode.EXPLORE
		DialogueManager.start("desk_vera")
		while DialogueManager.is_active() and DialogueManager.get_visible_choices().is_empty():
			seen.append(DialogueManager.get_current_node_id())
			DialogueManager.advance()
		DialogueManager.stop()
		check(case[1] in seen, "she remembers: " + case[1])
	# whoever rang the bell can't have fired: there has to be a man, and a reason he was left out
	for case in [["vera_truth", "h_truth"], ["alibi_steps", "h_steps"], ["", "h_man"]]:
		_before_the_inspector()
		for f in ["rook_signed", "vera_truth", "vera_gloves", "alibi_steps"]:
			GameState.set_flag(f, f == case[0])
		var walked := _walk("desk_vera", ["It was Tomas", "I'd swear"])
		check("how" in walked and "h_man" in walked and case[1] in walked, "who fired it: " + case[1])
		check(("h_truth" in walked or "h_steps" in walked) == (case[0] != ""), "and only then does he explain himself")
	for by_odile in [true, false]:
		for name in [["It was Tomas", "took_tomas", "bar_odile", "Tomas"], ["It was Odile", "took_odile", "bar_tomas", "Odile"]]:
			for swear in ["I'd swear", "I'd hate"]:
				_before_the_inspector()
				GameState.set_flag("bell_by_odile", by_odile)
				check(_say("desk_vera", [name[0], swear]) and GameState.get_flag(name[1]) == true, "given up: " + name[3])
				check((GameState.get_flag("took_wrong") == true) == (by_odile != (name[3] == "Odile")), "and whether it was even them")
				check(_say("desk_rook", ["Yes" if swear == "I'd swear" else "I'll do"]) and GameState.get_flag("desk_done") == true and _opens_at("pell") == "rk_ruled", "the line")
				check(_opens_at(name[2]) == "af" and _say(name[2], ["They'll only" if by_odile else ("Be careful" if name[3] == "Tomas" else "Then you'll")]) and _opens_at(name[2]) == "af2", "the one who's left")
				check(str(_profile(name[3]).facts).contains("Taken") and not _profile(name[3]).back.contains("Loose ends"), "the page on " + name[3])
				_say("motel_wake_line", [])
				check(_opens_at("pell") == "rk_friday" and _opens_at("tallow_bar_window") == "ribbon" and _opens_at("tallow_vera") == "af" and GameState.get_flag("vera_waiting") == false, "a ribbon on the Bell")
				check(_say("tallow_vera", []) and not _opens_at("tallow_vera") in ["af", "sec"], "the Inspector, once")
	check(_question("What does the Inspector know?").text.contains("isn't mine"), "what she knows")
	GameState.reset()


func _test_desk_played() -> void:
	print("Two weeks and the Inspector, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_before_the_car()
	_say("tallow_osk", [])
	_say("cough_car", ["What does it pay", "You'll get"])
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "chair_thoughts", "car_thoughts", "rook_secretary", "overheard_stair", "respect_seen", "night_one_done", "tomas_sec", "odile_sec"]:
		GameState.set_flag(f)
	GameState.set_flag("vera_waiting", false)
	var night := GameState.night
	await _go(ScenePaths.MOTEL_ROOM)
	var old_coat: Texture2D = get_tree().current_scene.player.sheet
	await _use(Vector2(70, 104), Vector2.LEFT)
	await _to_choice()
	_press(KEY_SPACE)    # sleep
	for words in ["weeks_1", "weeks_2", "weeks_3"]:
		await _until(func(): return DialogueManager.current_id() == words, 5.0)
		check(DialogueManager.current_id() == words, "a page: " + words)
		await _to_choice()
		_press(KEY_SPACE)
		await _seconds(0.1)
		await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "motel_wake_weeks", 8.0)
	check(GameState.night == night + 14 and get_tree().current_scene.player.sheet != old_coat, "fourteen nights and a coat")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _go(ScenePaths.TALLOW_STREET)
	check(not get_tree().current_scene.has_node("World/Vera"), "she isn't in the street")
	await _go(ScenePaths.APPOINTMENTS)
	check(get_tree().current_scene.has_node("World/Vera"), "she's early")
	await _use(Vector2(206, 108), Vector2.UP)
	await _to_choice()
	_press(KEY_SPACE)    # send her in
	await _until(func(): return DialogueManager.current_id() == "desk_vera", 8.0)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # Odile
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "desk_rook", 8.0)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.load_game()
	check(GameState.get_flag("took_odile") == true and GameState.get_flag("desk_done") == true and GameState.get_flag("desk_sit") != true, "saved")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.APPOINTMENTS)
	check(not get_tree().current_scene.has_node("World/Vera"), "she's gone to fetch her")
	await _go(ScenePaths.BAR)
	var bar := get_tree().current_scene
	check(not bar.has_node("World/Odile") and bar.has_node("World/Tomas") and bar.has_node("Interactables/EmptyChair"), "an empty table")
	await _use(Vector2(252, 144), Vector2.UP)
	check(_used and _used.name == "EmptyChair" and DialogueManager.current_id() == "bar_empty_chair", "her pencil")
	await _talk_through()
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.current_id() == "motel_after_desk", 6.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("Dark. I let Rook")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	check(GameState.get_flag("line_done") == true and Investigation.knows("h_wrong_sum"), "Friday")
	SaveManager.delete_save()


func _before_friday() -> void:
	_before_the_inspector()
	_say("desk_vera", ["It was Odile", "I'd swear"])
	_say("desk_rook", ["I'll do"])
	_say("motel_wake_line", [])
	_say("motel_wake_friday", [])


## Up to the letter in his pocket. "after" is what he does with it downstairs.
func _friday_letter(gloves: String, cough: Array) -> void:
	_before_friday()
	_say("vera_steps", [])
	_say("friday_gloves", [gloves])
	_say("lair_right_desk", [])
	_say("friday_letter", [])
	_say("friday_cough", cough)


func _test_friday() -> void:
	print("Friday")
	_before_friday()
	check(_opens_at("motel_bed") == "friday" and _opens_at("city_front_doors") == "friday" and _profile("Sallow").back.contains("On the steps"), "where next: the main doors")
	check(_opens_at("vera_steps") == "l0" and _say("vera_steps", []) and Investigation.knows("p_vera_mother") and _opens_at("vera_steps") == "wait", "her mother")
	for g in [["You. He wants", "fri_told", 100, "He knows. I told"], ["You. Nobody", "fri_lied", 0, "He knows. He's always"], ["That depends", "fri_price", 0, "He knows. He's always"]]:
		_before_friday()
		check(_opens_at("app_door") == "after", "the oak door, before: " + g[1])
		var had := GameState.money
		check(_say("friday_gloves", [g[0]]) and GameState.get_flag(g[1]) == true and GameState.money == had + g[2], "which of us: " + g[1])
		check(Investigation.knows("h_offer") and _opens_at("app_door") == "friday" and _opens_at("lair_stairs") == "wait", "he always hears the offer")
		check(_opens_at("lair_blood") == "chalk" and _say("lair_right_desk", []) and Inventory.has("sallow_letter") and GameState.get_flag("letter_have") == true, "the yellow one")
		_say("friday_letter", [])
		check(_say("friday_cough", [g[3], "What letter"]) and GameState.get_flag("fri_cough") == true and _opens_at("lair_stairs") == "up" and Investigation.knows("h_chalk"), "and what the other one hears")
		check(_question("How did it start?").text.contains("Inspector's mother"), "the first one, in plain words")
		GameState.flags.erase("go_up")
	var fates := ["letter_given", "letter_traded", "letter_cough", "letter_gloves", "letter_kept"]
	for fate in fates:
		_friday_letter("You. Nobody", ["Not tonight", "This one", "Done"] if fate == "letter_cough" else ["Not tonight", "This one", "I'll keep"])
		var had := GameState.money
		check(_opens_at("friday_down") == "l0" and _say("friday_down", ["I've something"] if fate == "letter_gloves" else ([] if fate == "letter_cough" else ["Good night"])), "he goes back down")
		check(GameState.get_flag("friday_done") == true and GameState.money == had + (120 if fate == "letter_gloves" else 0), "paid for it, or not")
		match fate:
			"letter_given":
				check(_opens_at("motel_bed") == "letter" and _say("vera_steps", ["This is"]) and _opens_at("vera_steps") == "gave2", "for nothing")
			"letter_traded":
				check(_say("vera_steps", ["It's late"]) and _say("vera_steps", ["What's it"]) and _opens_at("vera_steps") == "trade2", "for a noise she never heard")
			"letter_kept":
				check(_say("motel_bed", ["Sleep on"]) and GameState.get_flag("sleep_now") == true, "he sleeps on it")
				GameState.flags.erase("sleep_now")
			_:
				check(_opens_at("vera_steps") == "none" and _say("vera_steps", []), "nothing left to give her")
		check(fates.filter(func(f): return GameState.get_flag(f) == true) == [fate], "one letter, one fate: " + fate)
		check(Inventory.has("sallow_letter") == (fate == "letter_kept") and (GameState.get_flag("letter_have") == true) == (fate == "letter_kept"), "and it isn't in two places")
		check(_opens_at("motel_after_friday") == fate.trim_prefix("letter_") and _say("motel_after_friday", []), "what he makes of it")
		var told: bool = fate == "letter_given"
		check(_opens_at("motel_wake_after") == ("given" if told else "word") and _say("motel_wake_after", []) and GameState.get_flag("office_empty") == false, "a page under the door")
		check(_opens_at("tallow_vera") == ("gv" if told else "want") and _opens_at("motel_bed") == "word", "where next: the paper box")
		check(_opens_at("pell") == ("rk_sat_g" if fate == "letter_gloves" else "rk_sat"), "Rook, tidying")
	GameState.reset()


## The evening after Friday, with the letter gone where `fate` says.
func _after_friday(fate: String) -> void:
	_friday_letter("You. Nobody", ["Not tonight", "This one", "Done"] if fate == "letter_cough" else ["Not tonight", "This one", "I'll keep"])
	_say("friday_down", ["I've something"] if fate == "letter_gloves" else ([] if fate == "letter_cough" else ["Good night"]))
	match fate:
		"letter_given": _say("vera_steps", ["This is"])
		"letter_traded": _say("vera_steps", ["What's it"])
		"letter_kept": _say("motel_bed", ["Sleep on"])
	GameState.flags.erase("sleep_now")
	_say("motel_after_friday", [])
	_say("motel_wake_after", [])


func _test_hour() -> void:
	print("The Inspector's hour")
	var tells := {"It won't let": "told_truth", "It's easier": "told_nothing", "She is.": "told_lie"}
	for fate in ["letter_traded", "letter_cough", "letter_gloves", "letter_kept"]:
		for tell in tells:
			_after_friday(fate)
			var money := GameState.money
			check(_say("tallow_vera", (["No."] if fate == "letter_kept" else []) + [tell]) and GameState.get_flag(tells[tell]) == true, "what he tells her: %s, %s" % [fate, tells[tell]])
			check(GameState.get_flag("vera_asked") == true and _opens_at("vera_steps") == "down" and _opens_at("motel_bed") == "steps" and _opens_at("tallow_pim") == "mind" and _profile("Sallow").back.contains("On the steps"), "where next: the steps")
			check(Questions.recap().next.contains("on the steps"), "and the recap says so")
			check(_say("vera_steps", ["Not yet"]) and GameState.get_flag("vera_go") != true and _say("vera_steps", ["Shall we"]) and GameState.get_flag("vera_go") == true, "when he's ready")
			GameState.flags.erase("vera_go")
			check(_say("down_arrive", []) and _say("down_bucket", []) and Investigation.knows("h_lid") and _question("How did it start?").back.contains("shut the lid"), "the rest of the letter")
			check(_say("down_hatch", []) and _say("down_hand", ["Wait"]) and _say("down_hand", ["Hold out"]) and _say("down_held", []), "his hand, either way")
			check(_say("down_after", []) and _say("down_board", []) and GameState.get_flag("vera_gone") == true, "one board")
			check(_opens_at("vera_line") == ("ruled" if fate == "letter_gloves" else "l0") and _say("vera_line", []) and GameState.money == money, "one line")
			check(_opens_at("tallow_pim") == "nearly" and _opens_at("app_door") == "listen", "nearly done")
			check(_say("motel_after_vera", []) and GameState.get_flag("vera_thoughts") == true and Inventory.has("sallow_letter") == (fate == "letter_kept"), "what he makes of it")
			check(_opens_at("motel_wake_bottle") == ("pencil" if fate == "letter_gloves" else "card") and _say("motel_wake_bottle", []) and GameState.get_flag("office_empty") == false, "a bottle")
	check(_opens_at("tallow_pim") == "late" and _say("tallow_pim", ["I'll look after"]) and _opens_at("tallow_pim") == "late_still" and Investigation.knows("c_step"), "she's lost it")
	check(_profile("Sallow").back.contains("Under the oak door") and _profile("Pim").back.contains("lost it"), "both on file")
	check(_opens_at("motel_bed") == "bottle" and _opens_at("office_chair") == "pens" and _opens_at("tallow_third_door") == "gone" and _profile("Rook").back.contains("Not at his desk"), "where next: Rook")
	check(_question("What's wrong with Rook?").back.contains("? He isn't at his desk"), "a hint")
	check(_say("tallow_third_door", []) and _opens_at("tallow_third_door") == "dark" and _opens_at("motel_bed") != "bottle" and Questions.recap().next.contains("comes to me"), "nobody answers")
	_after_friday("letter_cough")
	_say("tallow_vera", ["She is."])
	for d in ["down_arrive", "down_bucket", "down_hatch", "down_held", "down_board", "vera_line", "motel_wake_bottle"]:
		_say(d, [])
	check(_say("tallow_pim", ["She's gone home"]) and _opens_at("tallow_pim") == "late_still", "she'd have said goodbye")
	GameState.reset()


## She was told, so she comes about the other thing.
func _test_stand() -> void:
	print("Where he stood")
	for late in [false, true]:
		for answer in {"Take it out": "vera_silent", "It was me": "vera_confessed", "It's cold": "vera_denied"}.values():
			_after_friday("letter_kept" if late else "letter_given")
			check(_say("tallow_vera", ["This is yours"] if late else []) and GameState.get_flag("vera_stand") == true and GameState.get_flag("vera_asked") != true, "she asks to be shown")
			check(GameState.get_flag("letter_given") == true and GameState.get_flag("letter_kept") != true and not Inventory.has("sallow_letter") and (GameState.get_flag("letter_late") == true) == late, "it's never too late to hand it over")
			check(_opens_at("vera_steps") == "stand" and _opens_at("motel_bed") == "steps" and _say("vera_steps", ["After you"]) and GameState.get_flag("vera_go") == true, "where next: the steps")
			GameState.flags.erase("vera_go")
			var words: String = {"vera_silent": "Take it out", "vera_confessed": "It was me", "vera_denied": "It's cold"}[answer]
			check(_say("stand_where", ["Go straight"]) and _opens_at("stand_there") == "l0" and _say("stand_there", []) and _say("stand_door", []) and _say("stand_pell", []), "she plays Mr. Pell")
			check(_say("stand_hand", [words]) and GameState.get_flag(answer) == true, "his hand: " + answer)
			check(_say("stand_bullet", ["What do you"]) and _say("stand_end", []) and _say("stand_after", []) and GameState.get_flag("vera_knows") == true, "she knows")
			check(_opens_at("tallow_vera") == "waits" and _opens_at("app_door") == "latch" and _profile("Sallow").back.contains("Tallow Street"), "and she waits")
			check(_opens_at("motel_after_vera") == "knows" and _say("motel_after_vera", []) and _opens_at("motel_wake_bottle") == "knows" and _say("motel_wake_bottle", []), "a bottle, this way too")
			check(_question("What does the Inspector know?").text.contains("That it was me") and _opens_at("tallow_pim") == "coffee" and _say("tallow_pim", []) and _opens_at("tallow_pim") != "coffee" and Investigation.knows("c_step"), "and somebody's laughing")
	for case in [["vera_truth", "saw"], ["alibi_steps", "saw"], ["", "height"]]:
		_after_friday("letter_given")
		for f in ["vera_truth", "alibi_steps"]:
			GameState.set_flag(f, f == case[0])
		GameState.mode = GameState.Mode.EXPLORE
		DialogueManager.start("stand_where")
		DialogueManager.advance()
		check(DialogueManager.get_current_node_id() == case[1], "how she knows: " + case[1])
		DialogueManager.stop()
	check(_say("stand_where", ["Go and stand"]) and _opens_at("stand_there") == "wrong" and _say("stand_there", []), "the wrong place")
	for who in ["took_tomas", "took_odile"]:
		GameState.set_flag("took_tomas", who == "took_tomas")
		GameState.set_flag("took_odile", who == "took_odile")
		check(_say("stand_bullet", ["......"]), "her half: " + who)
	GameState.reset()


## The evening after Friday, ready to be played.
func _hour_played(fate: String) -> void:
	_take_over_current_scene()
	await get_tree().process_frame
	_after_friday(fate)
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "chair_thoughts", "car_thoughts", "desk_thoughts", "rook_secretary", "overheard_stair", "respect_seen", "night_one_done", "lair_seen", "lair_left", "lair_right", "lair_blood", "lair_done", "pim_met", "pim_safe", "pim_asked"]:
		GameState.set_flag(f)
	GameState.spawn_point = "west"
	await _go(ScenePaths.TALLOW_STREET)
	var street: Location = get_tree().current_scene
	check(street.has_node("World/Vera"), "by the paper box")
	await _use(Vector2(498, 112), Vector2.UP)
	check(DialogueManager.current_id() == "tallow_vera", "she wants a word")


func _to_the_steps(choice: String) -> void:
	await _until(func(): return not get_tree().current_scene.has_node("World/Vera"), 4.0)
	check(not get_tree().current_scene.has_node("World/Vera"), "she goes on ahead")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.CITY_MOTEL)
	SaveManager.save_game()
	await _use(Vector2(392, 84), Vector2.UP)
	check(_used and _used.name == "FrontDoors" and DialogueManager.current_id() == "vera_steps", "nobody goes in without her")
	await _to_choice()
	check(DialogueManager.get_visible_choices()[0].text == choice, "when he's ready")
	_press(KEY_S)
	_press(KEY_SPACE)    # Not yet
	await _seconds(0.2)
	check(_scene_name() == "CityMotel" and GameState.can_move(), "not yet")
	await _use(Vector2(392, 84), Vector2.UP)
	check(DialogueManager.current_id() == "vera_steps", "she's still waiting")
	await _to_choice()
	_press(KEY_SPACE)


func _through(id: String, timeout := 9.0) -> void:
	await _until(func(): return DialogueManager.current_id() == id and DialogueManager.is_active(), timeout)
	check(DialogueManager.current_id() == id, id)
	await _talk_through()


func _test_hour_played() -> void:
	print("The Inspector's hour, played")
	await _hour_played("letter_cough")
	await _to_choice()
	_press(KEY_SPACE)    # the truth
	await _seconds(0.1)
	await _talk_through()
	await _to_the_steps("Shall we?")
	await _until(func(): return DialogueManager.current_id() == "down_arrive", 9.0)
	var lair: Location = get_tree().current_scene
	check(lair.name == "Lair" and lair.has_node("World/Pretending") and lair.get_node("World/Bucket").visible and lair.chalk.visible, "somebody pretending to be asleep")
	await _talk_through()
	await _through("down_bucket")
	await _through("down_hatch")
	check(not lair.get_node("World/Bucket").visible and lair.hatch_open.visible, "her own bucket")
	await _until(func(): return DialogueManager.current_id() == "down_hand", 9.0)
	await _to_choice()
	check(DialogueManager.get_visible_choices().size() == 2, "a hand")
	_press(KEY_SPACE)
	await _through("down_held")
	await _through("down_after")
	var full: int = lair.line_short.texture.get_width()
	await _until(func(): return DialogueManager.current_id() == "down_board", 9.0)
	check(int(lair.line_short.region_rect.size.x) == full - lair.BOARD and not lair.hatch_open.visible and not lair.get_node("World/Vera").visible, "one board shorter")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "vera_line", 9.0)
	var office: Location = get_tree().current_scene
	check(office.name == "Appointments" and not office.has_node("World/SecretaryRook") and not office.has_node("World/Guard1"), "upstairs, on his own")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.load_game()
	check(GameState.get_flag("vera_lined") == true and GameState.get_flag("vera_go") != true and GameState.current_scene == ScenePaths.APPOINTMENTS, "saved, once it's over")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.CITY_MOTEL)
	check(not get_tree().current_scene.has_node("World/Vera") and get_tree().current_scene.front_doors.dialogue_id == "city_front_doors", "nobody on the steps")
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _through("motel_after_vera")
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("A cream card")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.TALLOW_STREET)
	check(not get_tree().current_scene.has_node("World/Vera"), "nor by the paper box")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.APPOINTMENTS)
	check(not get_tree().current_scene.has_node("World/SecretaryRook") and get_tree().current_scene.has_node("World/Guard1"), "and no Rook")
	SaveManager.delete_save()


func _test_stand_played() -> void:
	print("Where he stood, played")
	await _hour_played("letter_given")
	await _talk_through()
	await _to_the_steps("After you.")
	await _until(func(): return DialogueManager.current_id() == "stand_where", 12.0)
	var office: Location = get_tree().current_scene
	var vera: NPC = office.get_node("World/VeraStands")
	check(office.name == "Appointments" and vera.visible and not office.has_node("World/SecretaryRook"), "nobody else here")
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # by the chairs
	await _seconds(0.1)
	await _until(func(): return DialogueManager.current_id() == "stand_there", 6.0)
	check(GameUI.dialogue_box.current_text().begins_with("From there"), "not there")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "stand_door", 9.0)
	check(office.oak.is_open and office.player.global_position.distance_to(office.STAND) < 3.0, "there")
	await _talk_through()
	await _through("stand_pell")
	await _until(func(): return DialogueManager.current_id() == "stand_hand", 9.0)
	check(vera.sheet == office.HAND_OUT and vera.visible and GameUI.pictures.current == "vera_hand", "her hand, not his")
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # It was me
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "stand_bullet", 6.0)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _through("stand_end")
	await _through("stand_after")
	await _until(func(): return GameState.can_move(), 3.0)
	check(GameState.get_flag("vera_confessed") == true and not office.oak.is_open, "the door's shut again")
	SaveManager.load_game()
	check(GameState.get_flag("vera_knows") == true and GameState.get_flag("vera_go") != true, "saved")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.TALLOW_STREET)
	await _use(Vector2(498, 112), Vector2.UP)
	check(GameUI.dialogue_box.current_text().contains("Anything to tell me"), "and she waits")
	await _talk_through()
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _through("motel_after_vera")
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("I slept the way")
	await _talk_through()
	check(GameState.get_flag("bottle_empty") == true, "a bottle")
	SaveManager.delete_save()


# --- somebody on the step ----------------------------------------------------

## Up to the empty bottle and the dark door, whichever way it went before.
func _before_the_step(alive: bool, by_rook: bool, took := "took_odile") -> void:
	_after_friday("letter_given" if alive else "letter_cough")
	for f in ["line_rook", "line_self", "took_odile", "took_tomas"]:
		GameState.flags.erase(f)
	GameState.set_flag("line_rook" if by_rook else "line_self")
	for f in [took, "prep_started", "gun_cleaned", "brother_told"]:
		GameState.set_flag(f)
	if alive:
		_say("tallow_vera", [])
		_say("stand_hand", ["It was me"])
		for d in ["stand_end", "stand_after"]:
			_say(d, [])
	else:
		_say("tallow_vera", ["It won't let"])
		for d in ["down_arrive", "down_bucket", "down_hatch", "down_held", "down_board", "vera_line"]:
			_say(d, [])
	_say("motel_after_vera", [])
	_say("motel_wake_bottle", [])
	_say("tallow_third_door", [])


func _test_step() -> void:
	print("Somebody on the step")
	for alive in [true, false]:
		for by_rook in [true, false]:
			for took in ["took_tomas", "took_odile"]:
				for ending in ["shot", "told" if alive else "pen", "hurry" if alive else "tired"]:
					_step_through(alive, by_rook, took, ending)
	for asked in ["Why drink", "Back from"]:
		_before_the_step(false, false)
		check(_say("step_bottle", [asked]), "he answers: " + asked)
	for word in ["They'll send", "Think what", "Give me"]:
		check(_say("step_reads", [word]), "he won't be talked round: " + word)
	GameState.set_flag("news_lie")
	check(_follow("step_page").has("lie"), "what he was told about her")
	GameState.set_flag("news_lie", false)
	check(_follow("step_page").has("quiet"), "or wasn't")
	for word in ["It was nothing", "I told you about"]:
		GameState.set_flag("bottle_new", false)
		check(_say("rook_new_bottle", [word]) and _opens_at("rook_new_bottle") == "again", "a new bottle: " + word)
	GameState.reset()


func _step_through(alive: bool, by_rook: bool, took: String, ending: String) -> void:
	var case := "%s, %s, %s, %s" % ["alive" if alive else "gone", "his hand" if by_rook else "mine", took, ending]
	_before_the_step(alive, by_rook, took)
	check(GameState.get_flag("rook_lamp") == true and _opens_at("motel_bed") == "onstep" and Questions.recap().next.contains("comes to me") and _profile("Rook").back.contains("waiting for me"), "where next: the step (%s)" % case)
	check(_say("city_step", []) and Questions.recap().next.contains("by the columns") and _profile("Rook").back.contains("On his step"), "a light on it")
	var why := _follow("step_bottle", "Why drink")
	check(why.has("mine" if by_rook else "self") and why.has("tomas") == (by_rook and took == "took_tomas") and why.has("odile") == (by_rook and took == "took_odile"), "what made him look: " + case)
	check(_say("step_page", []) and Investigation.knows("p_rook_elspeth") and _question("What's wrong with Rook?").text.contains("Elspeth"), "his own handwriting")
	check(_question("What happened to Tobias?").text.contains("Vampires") and _question("What happened to Tobias?").back.length() < 60, "nothing missing there, yet")
	check(_follow("step_reads", "They'll send").has("front" if alive else "gone") and _follow("step_hand").has("heard" if alive else "quiet"), "who's left to hear")
	var me := _question("What happened to Tobias?")
	if ending == "shot":
		check(_say("step_hand", ["......", "Shoot"]) and GameState.get_flag("rook_shot") == true and GameState.get_flag("rook_spared") != true, "he shoots: " + case)
		check(_say("step_shot", []) and _say("step_book", []) and GameState.get_flag("rook_scene") == true and _opens_at("step_still") == "l0", "and writes it in")
		check(Questions.recap().last.contains("I shot him") and _profile("Rook").facts.has("Trusted me") and _question("What happened to Tobias?") == me, "on file")
		check(_say("motel_alone", []) and _say("motel_mill", []), "nobody left to tell it to")
	else:
		check(_say("step_hand", ["Let go"]) and GameState.get_flag("rook_spared") == true and GameState.get_flag("rook_shot") != true, "he lets go: " + case)
		check(_say("step_let_go", []) and _say("step_spared", ["Yes"]) and _say("step_spared", ["No"]) and _say("step_mill", []), "so he tells him")
		var pick: String = {"told": "Go on", "hurry": "You're tired", "pen": "Give him", "tired": "You're tired"}[ending]
		check(_say("step_pen", [pick]), "and then: " + pick)
		var forgets := ending == "tired" and not by_rook
		check((GameState.get_flag("rook_forgets") == true) == forgets and (GameState.get_flag("rook_knows") == true) == not forgets and (GameState.get_flag("rook_told_vera") == true) == alive, "what he does with it: " + case)
		if ending == "tired" and by_rook:
			check(_follow("step_pen", "You're tired").has("cuff_t" if took == "took_tomas" else "cuff_o"), "it doesn't go, if he puts it there")
		check(_say("step_gone", []) and GameState.get_flag("rook_scene") == true and _opens_at("city_columns") == "bare", "off up the road")
		check(Questions.recap().last.contains("he was tired" if forgets else ("tell the Inspector" if alive else "on his wrist")), "the recap: " + case)
	me = _question("What happened to Tobias?")
	check(GameState.get_flag("tobias_told") == true and me.text.contains("I shot him") and me.back.contains("crossed that out") and _profile("Tobias").photo.ends_with("tobias_up.png") and _profile("Tobias").back.contains("I knew"), "the truth, either way")
	check(_opens_at("motel_bed") != "onstep" and _opens_at("tallow_third_door") == "empty", "nobody in")
	check(_say("motel_after_step", []) and _question("Who hired me?").back.contains("this spring"), "why he bought a new name")
	check(_say("motel_wake_step", []) and GameState.get_flag("rook_woke") == true and Investigation.knows("h_settle"), "a card in two hands")
	check(Questions.recap().last.contains("both of them") and _opens_at("motel_bed") == "last" and Questions.recap().next.contains("main doors"), "where next: tonight, the main doors")
	var seen := {"shot": "registered"}
	check(_opens_at("tallow_third_door") == ("lit" if GameState.get_flag("rook_back") else seen.get(ending, "empty")), "his door: " + case)
	check(_opens_at("city_columns") == ("swept" if ending == "shot" else ("bare" if alive else "here")), "his step: " + case)
	if ending == "shot":
		check((GameState.get_flag("vera_waiting") == true and GameState.get_flag("vera_heard") == true) == alive, "the Inspector's about, if she can be")
		if not alive:
			check(_opens_at("tallow_pim") == "late" and _say("tallow_pim", ["She's gone home"]), "she's two people short")
		check(_opens_at("tallow_pim") == "rook" and _say("tallow_pim", []) and _opens_at("tallow_pim") != "rook" and _profile("Rook").back.contains("In the diary"), "Pim's noticed")
		check(_opens_at("tallow_pim") == "last" and _profile("Sallow").back.contains("I don't know" if alive else "Under the oak door"), "and so has the Inspector" if alive else "and nobody else")
		if alive:
			check(_question("What does the Inspector know?").text.contains("second one") and _profile("Sallow").back.contains("I don't know"), "she heard that one")
	elif alive:
		check(GameState.get_flag("rook_with_vera") == true and _opens_at("tallow_vera") == "both" and _say("tallow_vera", []) and _opens_at("tallow_vera") == "both_again" and _opens_at("tallow_rook") == "l0", "the two of them, under her lamp")
		check(_question("What does the Inspector know?").text.contains("Everything") and _profile("Rook").back.contains("With the Inspector") and _profile("Sallow").back.contains("read it out"), "both on file")
	elif GameState.get_flag("rook_forgets"):
		check(GameState.get_flag("rook_back") == true and GameState.get_flag("rook_reading") != true and _profile("Rook").back.contains("new bottle") and _question("What's wrong with Rook?").text.contains("forgotten it again"), "a new bottle")
	else:
		check(GameState.get_flag("rook_reading") == true and _say("rook_names", []) and _opens_at("rook_names") == "again" and _profile("Rook").back.contains("reading"), "turning the pages")


## The evening after the step, by the way it went: "shot", "told" (she's
## alive) or "pen" (she isn't), or "tired".
func _after_the_step(alive: bool, by_rook: bool, ending: String, took := "took_odile") -> void:
	_before_the_step(alive, by_rook, took)
	_say("city_step", [])
	_say("step_bottle", ["Why drink"])
	_say("step_page", [])
	_say("step_reads", ["They'll send"])
	if ending == "shot":
		_say("step_hand", ["Shoot"])
		_say("step_shot", [])
		_say("step_book", [])
	else:
		_say("step_hand", ["Let go"])
		_say("step_let_go", [])
		_say("step_spared", ["Yes"])
		_say("step_mill", [])
		_say("step_pen", [{"told": "Go on", "pen": "Give him", "tired": "You're tired"}[ending]])
		_say("step_gone", [])
	_say("motel_after_step", [])
	_say("motel_wake_step", [])


const GLOVES := "The one with the gloves"
const COUGH := "The one with the cough"

## Which ending he has earned: who is left alive first, then what he did
## down there. Every way there is.
func _test_last_night() -> void:
	print("The last night")
	var met := {}
	var wrong: Array = []
	for alive in [true, false]:
		for by_rook in [true, false]:
			for step in ["shot", "told" if alive else "pen", "tired"]:
				_after_the_step(alive, by_rook, step)
				var before: Dictionary = GameState.flags.duplicate(true)
				var forgets: bool = step == "tired" and not alive and not by_rook
				check(_opens_at("city_front_doors") == "tonight" and _say("city_front_doors", ["Go in"]) and _opens_at("app_door") == "both" and _follow("office_last").has("book" if step == "shot" or forgets else "bare"), "the main doors, %s, %s" % ["alive" if alive else "gone", step])
				for who in [GLOVES, COUGH, "Both of you"]:
					for mask in ["Put it on", "Take the money"] if who == "Both of you" and step == "shot" and not alive else [""]:
						GameState.flags = before.duplicate(true)
						_say("last_who", [who])
						if mask != "":
							_say("last_mask_left", [mask])
						var expected := "paid"
						if alive:
							expected = "bullet" if step == "shot" else "witness"
						elif step != "shot":
							expected = "marrow" if forgets else "appointment"
						elif who == "Both of you":
							expected = "president" if mask == "Put it on" else "high_water"
						var got: String = Endings.current().id
						met[got] = true
						if got != expected:
							wrong.append([alive, by_rook, step, who, mask, got, expected])
	check(wrong.is_empty(), "each way leads where it should %s" % str(wrong))
	check(met.size() == Endings.all().size(), "and all of them can be reached: %s" % str(met.keys()))

	_after_the_step(true, true, "told", "took_tomas")
	for f in ["desk_after", "hal_after", "lair_done"]:  # what they had to say first
		GameState.set_flag(f)
	var them := Profiles.cards().filter(func(c): return c.title == "Harlequin")
	check(them.size() == 2 and them.all(func(c): return c.back.contains("Tonight, in the last hour")), "both of their pages say when")
	for d in ["tallow_osk", "tallow_pim", "bar_odile", "tallow_halloran"]:
		check(_opens_at(d).begins_with("last"), "good evening: " + d)
	check(_say("tallow_pim", []) and _opens_at("tallow_pim") == "last_again" and _profile("Pim").back.contains("case under the bed"), "she's packed")
	_say("office_last", [])
	check(Questions.recap().next.contains("oak door"), "where next: down")
	check(_opens_at("office_chair") == "last_bare" and _opens_at("app_diary") == "last", "Rook's got the book")
	for asked in [["fri_told", "told"], ["fri_lied", "lied"], ["", "price"]]:
		for f in ["fri_told", "fri_lied"]:
			GameState.flags.erase(f)
		if asked[0] != "":
			GameState.set_flag(asked[0])
		check(_follow("last_table").has(asked[1]), "what he told them on Friday: " + asked[1])
	# The account: what he never took isn't on it, and what he took is.
	var taken := {"pay_60": "ac_60", "deal_money": "ac_car", "fri_told": "ac_fri", "letter_gloves": "ac_let", "letter_cough": "ac_rec", "vail_paid": "ac_vail", "coat_robbed": "ac_coat", "gifts_kept": "ac_ring"}
	for f in taken.keys() + ["coat_letter", "name_vail"]:
		GameState.flags.erase(f)
	var bill := _follow("last_table")
	check(bill.has("ac_30") and bill.has("sum") and not taken.values().any(func(n): return bill.has(n)), "an honest account is a short one")
	for f in taken:
		GameState.set_flag(f)
		check(_follow("last_table").has(taken[f]), "on the account: " + f)
		if f == "letter_gloves":  # it only went to one of them
			GameState.flags.erase(f)
	GameState.set_flag("name_vail")
	check(_follow("last_table").has("ac_vail2"), "on the account: his money, and then his name")
	var paid := {"ac_30": "chair_30", "ac_60": "chair_60", "ac_car": "cough_down", "ac_fri": "friday_told", "ac_let": "friday_letter", "ac_vail": "vail", "ac_coat": "coat"}
	var in_words := {20: "Twenty", 30: "Thirty", 40: "Forty", 50: "Fifty", 60: "Sixty", 100: "A hundred", 120: "A hundred and twenty"}
	var said: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/last_table.json")).nodes
	check(paid.keys().all(func(n): return str(said[n].text).begins_with(in_words.get(Wallet.wage(paid[n]), "?"))), "the same sums as he was paid, to the mark")
	check(_say("last_who", ["What if", "Both"]) and GameState.get_flag("last_both") == true, "nobody isn't an answer")
	for f in ["last_gloves", "last_cough", "last_both"]:
		for g in ["last_gloves", "last_cough", "last_both"]:
			GameState.flags.erase(g)
		GameState.set_flag(f)
		check(_opens_at("last_aim") == "g" if f == "last_gloves" else _opens_at("last_aim") == ("c" if f == "last_cough" else "b"), "which one: " + f)
		check(_follow("last_left").has({"last_gloves": "c", "last_cough": "g", "last_both": "n"}[f]), "who's left: " + f)
		check(_follow("end_witness").has({"last_gloves": "left_c", "last_cough": "left_g", "last_both": "left_n"}[f]) and _follow("end_witness").has("tomas"), "and who comes up behind him")
	GameState.reset()


## The list of endings, what each one needs, and the card at the end.
func _test_endings() -> void:
	print("Endings")
	GameState.reset()
	var source := ""
	for file in DirAccess.get_files_at("res://data/dialogue"):
		source += FileAccess.get_file_as_string("res://data/dialogue/" + file)
	var tracks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/audio/music.json")).tracks
	var bad: Array = []
	for e in Endings.all():
		for f in e.get("requires", {}):
			if not source.contains('"%s": true' % f):
				bad.append("%s: flag never set: %s" % [e.id, f])
		var said := false
		for act: Dictionary in e.acts + e.get("encore", []):
			said = said or act.has("talk")
			if act.has("talk") and not FileAccess.file_exists("res://data/dialogue/%s.json" % act.talk):
				bad.append("%s: no conversation %s" % [e.id, act.talk])
			if act.has("music") and act.music != "" and not tracks.has(act.music):
				bad.append("%s: no track %s" % [e.id, act.music])
			if act.has("picture") and not PictureLayer.exists(act.picture):
				bad.append("%s: no picture %s" % [e.id, act.picture])
			for key in act:
				if key not in ["talk", "music", "picture", "shot", "wait"]:
					bad.append("%s: what is %s?" % [e.id, key])
		if not said:
			bad.append(e.id + ": nobody speaks")
	check(Endings.all().size() == 7 and bad.is_empty(), "all of them can be played %s" % str(bad))
	check(not Endings.all().back().has("requires") and not Endings.current().is_empty(), "there is always one")

	check(Endings.found().is_empty(), "none found yet")
	Endings.mark("paid")
	Endings.mark("marrow")
	Endings.mark("paid")
	Endings.mark("no_such_ending")
	check(Endings.found() == ["paid", "marrow"], "each counts once %s" % str(Endings.found()))
	GameState.reset()
	check(Endings.found().size() == 2, "a new game doesn't forget them")
	var f := FileAccess.open(Endings.found_path, FileAccess.WRITE)
	f.store_string("{ not a list")
	f.close()
	check(Endings.found().is_empty(), "a broken file is only an empty one")
	DirAccess.remove_absolute(Endings.found_path)

	var credits: Array = JSON.parse_string(FileAccess.get_file_as_string(EndCard.CREDITS)).pages
	for rows: Array in credits:
		if rows.is_empty():
			bad.append("an empty page")
		for row: Dictionary in rows:
			if row.has("role") != row.has("names") or row.get("names", ["-"]).is_empty() or not (row.has("title") or row.has("role") or row.has("text")):
				bad.append("a row with nobody in it: %s" % str(row))
	check(credits.size() > 1 and bad.is_empty(), "everybody is credited for something %s" % str(bad))

	var was := Fonts.body_size
	for size_name in Fonts.TEXT_SIZES:
		Fonts.body_size = Fonts.TEXT_SIZES[size_name]
		for e in Endings.all():
			var card := EndCard.new()
			add_child(card)
			card.show_ending(e.title, 6, 7)
			for p in card._pages:
				var under := 0.0
				for l: Label in p.get_children():
					var needed := l.get_minimum_size()
					var top := p.position.y + l.position.y
					if needed.x > 312 or top < under or top + needed.y > card._hint.position.y:
						bad.append("%s, %s: %s" % [size_name, e.id, l.text])
					under = top + needed.y
			for i in credits.size():
				var shown: Array = card._pages[i + 1].get_children().map(func(l): return l.text) if i + 1 < card._pages.size() else []
				for row: Dictionary in credits[i]:
					for words: String in [row.get("title", ""), row.get("role", "").to_upper(), row.get("text", "")] + row.get("names", []):
						if words != "" and words not in shown:
							bad.append("not on page %d: %s" % [i + 1, words])
			card.free()
	Fonts.body_size = was
	check(bad.is_empty(), "the card and the credits fit %s" % str(bad))


## Everything seen on the way, then the block, with a lamp on the step.
func _step_played() -> void:
	_take_over_current_scene()
	await get_tree().process_frame
	_before_the_step(false, false)
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "chair_thoughts", "car_thoughts", "desk_thoughts", "rook_secretary", "overheard_stair", "respect_seen", "night_one_done", "lair_seen", "lair_left", "lair_right", "lair_blood", "lair_done", "pim_met", "pim_safe", "pim_asked"]:
		GameState.set_flag(f)
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "east"
	await _go(ScenePaths.CITY_MOTEL)
	await _through("city_step")
	await _until(func(): return GameState.can_move(), 3.0)
	var block: Location = get_tree().current_scene
	check(block.step_lamp.visible and block.step_light.visible and not block.has_node("World/RookStill") and not block.has_node("World/RookAgain") and not block.has_node("World/RookReads"), "one of him")
	await _use(Vector2(352, 94), Vector2.UP)
	check(_used and _used.get_parent().name == "RookWaits", "he's been waiting")
	await _until(func(): return DialogueManager.current_id() == "step_bottle", 6.0)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _through("step_page")
	await _until(func(): return DialogueManager.current_id() == "step_reads", 6.0)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "step_hand", 9.0)
	check(block.waiting.sheet == block.HAND_OUT, "his hand")
	await _to_choice()
	check(DialogueManager.get_visible_choices().size() == 3, "what to do with his own")


func _test_step_played() -> void:
	print("Somebody on the step, played")
	await _step_played()
	_press(KEY_S)
	_press(KEY_S)
	_press(KEY_SPACE)    # Shoot him
	await _through("step_shot")
	await _through("step_book")
	await _until(func(): return GameState.can_move(), 3.0)
	var block: Location = get_tree().current_scene
	check(block.waiting.sheet == block.STILL and block.step_lamp.visible, "back on his step")
	await _use(Vector2(352, 94), Vector2.UP)
	check(DialogueManager.current_id() == "step_still", "he doesn't get up")
	await _talk_through()
	await _seconds(0.3)
	check(GameState.can_move() and not DialogueManager.is_active() and GameUI.pictures.current == "", "it isn't played twice")
	SaveManager.load_game()
	check(GameState.get_flag("rook_shot") == true and GameState.get_flag("rook_scene") == true, "saved, once it's over")
	await _go(GameState.current_scene)
	block = get_tree().current_scene
	check(block.name == "CityMotel" and block.has_node("World/RookStill") and not block.has_node("World/RookWaits") and block.step_lamp.visible, "still there")
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _through("motel_alone")
	await _through("motel_mill")
	await _through("motel_after_step")
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("Dark again. I slept straight through.")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.CITY_MOTEL)
	await _seconds(1.2)
	block = get_tree().current_scene
	check(GameState.can_move() and not block.has_node("World/RookStill") and not block.has_node("World/RookWaits") and not block.step_lamp.visible, "somebody's swept")
	SaveManager.delete_save()


func _test_spare_played() -> void:
	print("His hand comes out empty, played")
	await _step_played()
	_press(KEY_S)
	_press(KEY_SPACE)    # Let go of the gun
	await _through("step_let_go")
	await _until(func(): return DialogueManager.current_id() == "step_spared", 6.0)
	await _to_choice()
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	await _through("step_mill")
	await _until(func(): return DialogueManager.current_id() == "step_pen", 9.0)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # You're tired, Ansel
	await _seconds(0.1)
	await _talk_through()
	await _through("step_gone")
	await _until(func(): return GameState.can_move(), 3.0)
	var block: Location = get_tree().current_scene
	check(not block.step_lamp.visible and not block.step_light.visible, "and the light with him")
	SaveManager.load_game()
	check(GameState.get_flag("rook_forgets") == true and GameState.get_flag("rook_scene") == true, "saved, once it's over")
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _through("motel_after_step")
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("Dark again. I look out")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.CITY_MOTEL)
	await _seconds(0.4)
	block = get_tree().current_scene
	check(GameState.can_move() and block.has_node("World/RookAgain") and not block.has_node("World/RookReads"), "a new bottle")
	await _use(Vector2(352, 94), Vector2.UP)
	check(DialogueManager.current_id() == "rook_new_bottle", "and sit down, he says")
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("bottle_new") == true, "he's very well")
	SaveManager.delete_save()


## Down the stairs, up to the question.
func _down_to_them() -> Lair:
	await _use(Vector2(130, 74), Vector2.UP)
	check(DialogueManager.current_id() == "app_door", "the oak door")
	await _to_choice()
	_press(KEY_SPACE)    # Go down
	await _through("last_arrive")
	var lair: Lair = get_tree().current_scene
	check(lair.get_node("World/TidyDesk").position == Lair.PUSHED.TidyDesk and lair.get_node("World/TableThings").visible and lair.has_node("World/GlovesSits") and lair.has_node("World/CoughSits"), "one table, and both of them at it")
	await _until(func(): return DialogueManager.current_id() == "last_table", 14.0)
	check(lair.player.get_global_transform_with_canvas().origin.y <= GameUI.dialogue_box.box.position.y, "he's in front of them, and the words don't cover him")
	await _through("last_table", 14.0)
	check(GameUI.pictures.current == "last_table", "it stays up between two conversations")
	await _through("last_glove")
	await _until(func(): return DialogueManager.current_id() == "last_who", 6.0)
	await _to_choice()
	return lair


func _last_evening() -> void:
	_after_the_step(false, false, "shot")
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "chair_thoughts", "car_thoughts", "desk_thoughts", "rook_secretary", "overheard_stair", "respect_seen", "night_one_done", "lair_seen", "lair_left", "lair_right", "lair_blood", "lair_done", "pim_met", "pim_safe", "pim_asked"]:
		GameState.set_flag(f)


func _test_last_played() -> void:
	print("The last night, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_last_evening()
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "west"
	await _go(ScenePaths.TALLOW_STREET)
	check(not get_tree().current_scene.has_node("World/Vera") and not get_tree().current_scene.has_node("Interactables/HerLamp"), "nobody by the paper box")
	GameState.player_position = Vector2.ZERO
	await _into_the_office()
	await _through("office_last")
	await _until(func(): return GameState.can_move(), 3.0)
	var office: AppointmentsOffice = get_tree().current_scene
	check(office.oak.is_open and not office.has_node("World/SecretaryRook") and not office.has_node("World/Guard1") and not office.has_node("World/PetitionerA"), "nobody, and the oak door open")
	await _use(Vector2(160, 118), Vector2.UP)
	check(DialogueManager.current_id() == "office_chair", "his own desk")
	await _talk_through()
	await _use(Vector2(130, 74), Vector2.UP)
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # Not yet
	await _seconds(0.2)
	check(_scene_name() == "Appointments" and GameState.can_move(), "not yet")

	var lair := await _down_to_them()
	check(DialogueManager.get_visible_choices().size() == 4, "who?")
	var kept: Dictionary = SaveManager._read().state
	check(kept.current_scene == ScenePaths.APPOINTMENTS and kept.flags.get("last_seen") == true and not Lair.PICKS.any(func(p): return kept.flags.has(p)), "until he says, Continue is upstairs, and nothing decided")
	for i in 3:
		_press(KEY_S)
	_press(KEY_SPACE)    # What if I say nobody?
	await _seconds(0.1)
	await _to_choice()
	check(DialogueManager.get_visible_choices().size() == 3, "that isn't one of the answers")
	_press(KEY_S)
	_press(KEY_S)
	_press(KEY_SPACE)    # Both of you
	await _seconds(0.1)
	await _talk_through()
	await _through("last_aim")
	await _until(func(): return DialogueManager.current_id() == "last_left", 9.0)
	check(is_instance_valid(lair) and GameUI.pictures.current in ["black", "left_none"], "in the dark, like the others")
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "last_mask_left", 6.0)
	await _to_choice()
	check(DialogueManager.get_visible_choices().size() == 2 and GameUI.pictures.current == "mask_hand", "a mask, and nobody in it")
	_press(KEY_SPACE)    # Put it on
	await _until(func(): return _scene_name() == "Ending", 6.0)
	await _through("end_president")
	var end := get_tree().current_scene
	check(end.ending.id == "president" and GameState.mode == GameState.Mode.CUTSCENE, "The President")
	check(SaveManager.load_game() and GameState.current_scene == ScenePaths.ENDING and Endings.current().id == "president", "his answer stands: Continue is this ending, not another go")
	var card: EndCard = end.card
	await _until(func(): return card.page == 0, 8.0)
	var words: Array = card._pages[0].get_children().map(func(l): return l.text)
	check(words == ["The President", "1 OF 7 ENDINGS FOUND", "To find another, start a new game."], "the card %s" % str(words))
	check(Endings.found() == ["president"] and not SaveManager.has_save(), "he's found one, and that game is over")
	_press(KEY_SPACE)
	await get_tree().process_frame
	check(card.page == 0, "not by accident")
	await _seconds(1.0)
	_press(KEY_SPACE)
	await get_tree().process_frame
	check(card.page == 1 and card._pages.size() > 2, "the credits")
	await _seconds(1.0)
	_press(KEY_ESCAPE)    # past the rest of them
	await _until(func(): return GameUI.pictures.current == "next_one", 4.0)
	check(GameUI.pictures.current == "next_one", "and somebody else has read the contract")
	await _through("end_bounty")
	await _until(func(): return _scene_name() == "MainMenu", 8.0)
	await _wait_router()
	check(_scene_name() == "MainMenu" and GameState.mode == GameState.Mode.MENU and GameUI.pictures.current == "" and not GameUI.pictures.keep, "back at the start")

	var menu := get_tree().current_scene
	check(not menu._menu.is_item_enabled(menu.Item.CONTINUE) and menu._menu.selected == menu.Item.NEW_GAME, "nothing to continue: another ending is another game")

	_last_evening()       # the whole of it again, as far as here
	GameState.player_position = Vector2.ZERO
	await _into_the_office()
	await _through("office_last")
	await _until(func(): return GameState.can_move(), 3.0)
	check(SaveManager.load_game() and GameState.current_scene == ScenePaths.APPOINTMENTS, "Continue, on the last night")
	await _go(GameState.current_scene)
	await _until(func(): return GameState.can_move(), 4.0)
	office = get_tree().current_scene
	check(not DialogueManager.is_active() and office.oak.is_open and not office.has_node("World/SecretaryRook"), "as he left it")
	await _down_to_them()
	_press(KEY_SPACE)    # The one with the gloves
	await _seconds(0.1)
	await _talk_through()
	await _through("last_aim")
	await _through("last_left")
	await _until(func(): return _scene_name() == "Ending", 6.0)
	check(get_tree().current_scene.ending.id == "paid", "another answer, another ending")
	await _through("end_paid")
	card = get_tree().current_scene.card
	await _until(func(): return card.page == 0, 8.0)
	check(card._pages[0].get_child(1).text == "2 OF 7 ENDINGS FOUND" and not SaveManager.has_save(), "that makes two")


const ENDS := {
	"witness": ["vera_knows", "rook_told_vera", "rook_knows", "last_gloves"],
	"bullet": ["vera_knows", "rook_shot", "last_cough"],
	"appointment": ["vera_gone", "rook_knows", "last_both"],
	"marrow": ["vera_gone", "rook_forgets", "last_both"],
	"president": ["vera_gone", "rook_shot", "last_both", "last_mask"],
	"high_water": ["vera_gone", "rook_shot", "last_both"],
	"paid": ["vera_gone", "rook_shot", "last_gloves"],
}

## Every one of them from its first line to the main menu, at three times
## the speed.
func _test_ends_played() -> void:
	print("Every ending, played")
	_take_over_current_scene()
	await get_tree().process_frame
	Engine.time_scale = 3.0
	var found := 0
	for id in ENDS:
		found += 1
		GameState.reset()
		for f in ENDS[id]:
			GameState.set_flag(f)
		await _go(ScenePaths.ENDING)
		var end := get_tree().current_scene
		check(end.ending.id == id, end.ending.title)
		for act in end.ending.acts:
			if act.has("talk"):
				await _through(act.talk)
		await _to_the_menu(end, found)
		if end.ending.has("encore"):
			await _through("end_bounty")
		await _until(func(): return _scene_name() == "MainMenu", 8.0)
		await _wait_router()
		check(_scene_name() == "MainMenu" and GameUI.pictures.current == "" and not SaveManager.has_save(), "and the main menu")
	check(Endings.found().size() == Endings.all().size(), "all seven")

	GameState.reset()
	for f in ENDS.witness:
		GameState.set_flag(f)
	await _go(ScenePaths.ENDING)
	await _until(func(): return DialogueManager.is_active(), 4.0)
	await _hold_confirm(1.3)
	var again := get_tree().current_scene
	check(not DialogueManager.is_active() and again.name == "Ending", "holding confirm skips it, but not the card")
	await _until(func(): return again.card.page == 0, 8.0)
	check(again.card._pages[0].get_child(1).text == "7 OF 7 ENDINGS FOUND", "seen twice, counted once")
	Engine.time_scale = 1.0


func _to_the_menu(end: Node, found: int) -> void:
	var card: EndCard = end.card
	await _until(func(): return card.page == 0, 12.0)
	check(card.page == 0 and card._pages[0].get_child(0).text == end.ending.title and card._pages[0].get_child(1).text == "%d OF 7 ENDINGS FOUND" % found, "its name, and how many")
	check(GameUI.pictures.current == "black" and card.get_parent().layer > GameUI.layer, "on black, on top")
	check(card._pages[0].get_child_count() == (3 if found < 7 else 2) and not SaveManager.has_save(), "how to find another, while there is one")
	await _seconds(1.0)
	_click(Vector2(160, 90))
	await get_tree().process_frame
	check(card.page == 1, "a click goes on too")
	for i in card._pages.size() - 2:
		await _seconds(1.0)
		_press(KEY_SPACE)
	await get_tree().process_frame
	check(card.page == card._pages.size() - 1 and card._pages.back().get_child(-1).text == "Thank you for playing.", "a page at a time, to the last")
	await _seconds(1.0)
	_press(KEY_SPACE)


func _test_friday_played() -> void:
	print("Friday, played")
	_take_over_current_scene()
	await get_tree().process_frame
	_before_the_inspector()
	_say("desk_vera", ["It was Odile", "I'd swear"])
	_say("desk_rook", ["I'll do"])
	_say("motel_wake_line", [])
	for f in ["motel_entered", "prep_started", "prep_done", "app_seen", "city_arrived", "tallow_seen", "lead_walk", "bar_seen", "steps_seen", "funeral_thoughts", "brother_thoughts", "lair_thoughts", "chair_thoughts", "car_thoughts", "desk_thoughts", "rook_secretary", "overheard_stair", "respect_seen", "night_one_done", "lair_seen", "lair_left", "lair_right", "lair_blood"]:
		GameState.set_flag(f)
	await _go(ScenePaths.MOTEL_ROOM)
	await _sleep("Friday. Rook's been in")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _go(ScenePaths.TALLOW_STREET)
	check(not get_tree().current_scene.has_node("World/Vera"), "she isn't in the street")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.CITY_MOTEL)
	check(get_tree().current_scene.has_node("World/Vera"), "she's on the steps")
	await _use(Vector2(392, 84), Vector2.UP)
	check(_used and _used.name == "FrontDoors" and DialogueManager.current_id() == "vera_steps", "nobody gets past her")
	await _talk_through()
	await _seconds(0.1)
	await _into_the_office()
	await _until(func(): return DialogueManager.current_id() == "friday_gloves", 10.0)
	var office: Location = get_tree().current_scene
	check(office.has_node("World/GlovesUp") and not office.has_node("World/SecretaryRook") and not office.has_node("World/Guard1"), "somebody in his chair")
	await _to_choice()
	_press(KEY_SPACE)    # He wants you dead
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _use(Vector2(160, 118), Vector2.UP)
	check(DialogueManager.current_id() == "friday_counting", "not to be talked to")
	await _talk_through()
	await _use(Vector2(130, 74), Vector2.UP)
	await _to_choice()
	_press(KEY_SPACE)    # go down
	await _until(func(): return DialogueManager.current_id() == "lair_friday", 8.0)
	var lair: Location = get_tree().current_scene
	check(lair.name == "Lair" and lair.has_node("World/Asleep") and lair.chalk.visible, "asleep in the armchair")
	await _talk_through()
	await _wait_router()  # the fade can outlast a quick reader
	await _until(func(): return GameState.can_move(), 3.0)
	await _use(Vector2(240, 74), Vector2.UP)
	check(DialogueManager.current_id() == "lair_stairs", "not yet")
	await _talk_through()
	check(_scene_name() == "Lair" and not SceneRouter.is_busy(), "he stays for it")
	await _use(Vector2(340, 110), Vector2.UP)
	check(_used and _used.name == "RightDesk", "the untidy desk")
	await _talk_through()
	await _seconds(0.2)
	check(GameUI.top_overlay() == GameUI.document_viewer, "Dear Miss Sallow")
	_press(KEY_ESCAPE)
	await _until(func(): return DialogueManager.current_id() == "friday_letter", 4.0)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "friday_cough", 4.0)
	await _to_choice()
	_press(KEY_SPACE)    # I told him
	await _seconds(0.1)
	await _to_choice()
	_press(KEY_SPACE)    # What letter?
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	SaveManager.load_game()
	check(GameState.current_scene == ScenePaths.LAIR and Inventory.has("sallow_letter") and GameState.get_flag("fri_cough") == true, "Continue: down there, with the letter")
	await _use(Vector2(240, 74), Vector2.UP)
	await _talk_through()
	await _until(func(): return DialogueManager.current_id() == "friday_down", 8.0)
	check(_scene_name() == "Appointments" and GameState.get_flag("go_up") != true, "back up")
	await _to_choice()
	_press(KEY_S)
	_press(KEY_SPACE)    # Good night
	await _seconds(0.1)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 6.0)
	await get_tree().process_frame
	check(not get_tree().current_scene.has_node("World/GlovesUp") and GameState.get_flag("friday_done") == true, "his chair again")
	SaveManager.load_game()
	check(GameState.get_flag("friday_done") == true and GameState.get_flag("go_down") != true, "saved")
	GameState.player_position = Vector2.ZERO
	await _go(ScenePaths.CITY_MOTEL)
	await _use(Vector2(412, 104), Vector2.UP)
	check(_used and DialogueManager.current_id() == "vera_steps", "still there")
	await _to_choice()
	_press(KEY_SPACE)    # This is yours
	await _seconds(0.1)
	await _talk_through()
	check(GameState.get_flag("letter_given") == true and not Inventory.has("sallow_letter"), "given")
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _go(ScenePaths.MOTEL_ROOM)
	await _until(func(): return DialogueManager.current_id() == "motel_after_friday", 6.0)
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _sleep("There's a page from a notebook")
	await _talk_through()
	await _until(func(): return GameState.can_move(), 3.0)
	await _go(ScenePaths.TALLOW_STREET)
	check(get_tree().current_scene.has_node("World/Vera"), "back by the paper box")
	SaveManager.delete_save()
