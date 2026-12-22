extends "res://tests/test_runner.gd"
## The first evening in the City: desk, Tallow Street, the Mute Bell, and
## every way of getting the first lead. Starts in the motel room, so it
## doesn't depend on the earlier story.


func _part() -> String:
	return "city"


func _run(_part_name: String) -> void:
	_test_story_data()
	_test_investigation()
	_test_ways_to_the_lead()
	await _test_evening()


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
				var needs: Dictionary = l.get("needs", {})
				for id in fx.get("learn", []) + [needs.get("intel"), needs.get("no_intel")]:
					if id != null and Investigation.note(id).is_empty():
						bad.append("%s/%s: note %s" % [file, key, id])
				for id in fx.get("give", []) + fx.get("take", []) + [needs.get("item"), needs.get("no_item")]:
					if id != null and Inventory.get_item(id).is_empty():
						bad.append("%s/%s: item %s" % [file, key, id])
			if n.has("choices"):
				var free := false
				for c in n.choices:
					free = free or not (c.has("cost") or c.has("needs") or c.has("requires"))
					var t: String = c.text + (" (%d marks)" % c.cost if c.has("cost") else "")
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
	for f in ["tallow_seen", "bar_seen", "lead_rook"]:
		GameState.set_flag(f)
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
				if not desk.card_fits():
					over.append(desk.section().id + ": " + desk.current_card().title)
				desk._turn(1)
		check(over.is_empty() and cards > 20, "%d desk cards fit at %s %s" % [cards, size_name, over])
		desk.close()
	Fonts.body_size = was
	GameState.reset()


func _test_investigation() -> void:
	print("Investigation")
	GameState.reset()
	check(GameState.money == GameState.START_MONEY and GameState.intel.is_empty(), "fresh start: some money, no notes")
	check(Investigation.learn("c_cover") and not Investigation.learn("c_cover"), "a note is learned once")
	Investigation.apply({ "money": -5, "trust": { "odile": 2 }, "suspicion": { "tomas": 1 } })
	check(Investigation.meets({ "trust": { "odile": 2 }, "calm": { "odile": 1 } }), "conditions met")
	check(not Investigation.meets({ "calm": { "tomas": 1 } }), "suspicion blocks")
	check(not Investigation.meets({ "money": 999 }), "can't afford it")
	var d: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	GameState.reset()
	GameState.from_dict(d)
	check(GameState.money == GameState.START_MONEY - 5 and Investigation.knows("c_cover") \
		and Investigation.trust("odile") == 2 and Investigation.suspicion("tomas") == 1, "all of it survives a save")
	for key in ["money", "intel", "people"]:
		d.erase(key)
	GameState.from_dict(d)
	check(GameState.money == GameState.START_MONEY and GameState.intel.is_empty(), "saves from before this section still load")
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
	check(_say("bar_odile", ["Say a merchant", "I've brought", "Yes"]), "notebook returned")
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
	for spot in [["Provisions", 64], ["Tailor", 188], ["Ribbons", 318], ["Board", 406], ["Statue", 459], ["BarWindow", 548]]:
		await _use(Vector2(spot[1], 82), Vector2.UP)
		check(DialogueManager.is_active() and _used and _used.name == spot[0], "%s answers" % spot[0])
		await _talk_through()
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

	# Buy a paper with the mouse.
	await _use(Vector2(476, 90), Vector2.UP)
	await _to_choice()
	var list: MenuList = GameUI.dialogue_box._choice_list
	check(list != null and list._labels.size() == 3, "three answers on screen")
	var at: Vector2 = list.global_position + Vector2(20, list.line_height * 0.5)
	await _click(at)
	await _seconds(0.1)
	check(GameState.money == 43, "clicking an answer picks it, and pays")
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
	SaveManager.delete_save()
