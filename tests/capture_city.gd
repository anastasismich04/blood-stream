extends "res://tests/capture_world.gd"
## Dev tool: screenshots of the first evening (desk, Tallow Street, bar).
##   godot --path . res://tests/capture_city.tscn -- <output_dir> [desk | city | favour | night | funeral | visit | brother | lair | lair2 | chair | cough | desk2 | friday | hour | stand | step | spare | last | last2 | doors | ends | ends2 | questions]  (no part = all; run them side by side)


const UP_TO_THE_STEP := ["pell_dead", "rook_secretary", "vera_visited", "gun_cleaned", "brother_told", "lair_done", "woman_gone", "chair_card", "chair_one", "name_lisle", "chair_woke", "car_met", "pay_60", "motel_entered", "app_seen", "city_arrived", "coat_new", "desk_done", "line_done", "line_self", "friday", "vera_friday", "fri_gloves", "fri_cough", "friday_done", "friday_woke", "letter_cough", "took_odile", "vera_gone", "vera_lined", "vera_thoughts", "bottle_empty", "rook_lamp"]
const SEEN := ["odile_met", "had_drink", "rook_met", "rook_gave", "rook_kind", "pell_met", "pell_card", "halloran_met", "osk_met", "pim_met", "ilse_met", "overheard_stair"]


func _shots() -> void:
	var part := OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else ""
	if part in ["", "desk"]:
		await _desk_shots()
	if part in ["", "city"]:
		await _city_shots()
	if part in ["", "favour"]:
		await _favour_shots()
	if part in ["", "night"]:
		await _night_shots()
	if part in ["", "funeral"]:
		await _funeral_shots()
	if part in ["", "visit"]:
		await _visit_shots()
	if part in ["", "brother"]:
		await _brother_shots()
	if part in ["", "questions"]:
		await _question_shots()
	if part in ["", "hour"]:
		await _hour_shots()
	if part in ["", "stand"]:
		await _stand_shots()
	if part in ["", "step"]:
		await _step_shots()
	if part in ["", "spare"]:
		await _spare_shots()
	if part in ["", "last"]:
		await _last_shots()
	if part in ["", "last2"]:
		await _last_two_shots()
	if part in ["", "doors"]:
		await _door_shots()
	if part in ["", "ends"]:
		await _ends_shots(["witness", "bullet", "appointment", "marrow"])
	if part in ["", "ends2"]:
		await _ends_shots(["president", "high_water", "paid"])
	if part in ["", "friday"]:
		await _friday_shots()
	if part in ["", "desk2"]:
		await _inspector_shots()
	if part in ["", "cough"]:
		await _cough_shots()
	if part in ["", "chair"]:
		await _chair_shots()
	if part in ["", "lair"]:
		await _lair_shots("hid_left")
	if part in ["", "lair2"]:
		await _lair_shots("hid_right")


## Every door while it swings, coming and going, and a street crossing.
func _door_shots() -> void:
	for f in ["tallow_seen", "motel_entered", "night_one_done", "bar_seen", "street_entered", "app_seen"]:
		GameState.set_flag(f)
	for way in [[ScenePaths.CITY_MOTEL, "motel_door", "MotelDoor"], [ScenePaths.CITY_MOTEL, "front_doors", "MainDoors"],
			[ScenePaths.TALLOW_STREET, "bar_door", "BellDoor"], [ScenePaths.STREET, "office_door", "Doorway"],
			[ScenePaths.BAR, "door", "Doorway"], [ScenePaths.MOTEL_ROOM, "door", "Doorway"], [ScenePaths.APPOINTMENTS, "door", "Doorway"]]:
		GameState.spawn_point = way[1]
		_hand_over()
		SceneRouter.change_scene(way[0], 0.0)
		await _wait(0.2)
		var place: Location = get_tree().current_scene
		var door: Doorway = place.get_node(way[2])
		while door.openness < 0.45:
			await get_tree().process_frame
		await _shot("%s_a_opening" % place.name + way[2])
		while not place.player.visible or place.player.modulate.r < 0.3:
			await get_tree().process_frame
		await _shot("%s_b_out" % place.name + way[2])
		await _wait(1.2)
		DialogueManager.stop()
		await _shot("%s_c_shut" % place.name + way[2])
	var office: Location = get_tree().current_scene
	office.oak.swing(true)
	await _wait(0.4)
	await _shot("oak_open")
	GameState.player_position = Vector2.ZERO
	GameState.crossing_y = 150.0
	GameState.spawn_point = "west"
	_hand_over()
	SceneRouter.change_scene(ScenePaths.TALLOW_STREET, 0.0)
	await _wait(0.25)
	await _shot("x_crossing")
	await _wait(0.8)
	await _shot("x_crossing_there")


func _desk_shots() -> void:
	GameState.set_flag("motel_entered")
	await _load(ScenePaths.MOTEL_ROOM)
	for id in ["c_cover", "h_face", "h_loved", "p_odile"]:
		Investigation.learn(id)
	GameState.set_flag("tallow_seen")
	GameState.set_flag("bar_seen")
	GameUI.toast.modulate.a = 0.0
	GameUI.toast._tween.kill()
	GameUI.open_prep()
	for id in ["contract", "harlequin", "people", "map"]:
		GameUI.prep_screen.open_section(id)
		await _wait(0.2)
		await _shot("40_desk_" + id)
	for f in SEEN:
		GameState.set_flag(f)
	GameUI.prep_screen.open_section("harlequin")
	GameUI.prep_screen.open_section("people")
	for i in Profiles.people().size():
		await _wait(0.1)
		await _shot("40_profile_%d" % i)
		if i in [0, 3]:
			GameUI.prep_screen.flip()
			await _shot("40_profile_%d_back" % i)
		GameUI.prep_screen._turn(1)
	Wallet.pay("wine")
	Wallet.earn("crate_first")
	GameUI.prep_screen.open_section("money")
	await _wait(0.2)
	await _shot("40_desk_money")
	GameUI.prep_screen._turn(1)
	await _shot("40_desk_money_log")
	GameUI.close_all()


func _city_shots() -> void:
	GameState.set_flag("motel_entered")
	GameState.set_flag("tallow_seen")
	GameState.set_flag("bar_seen")
	for id in ["c_cover", "h_face", "h_loved", "p_odile"]:
		Investigation.learn(id)
	GameState.spawn_point = "east"
	await _load(ScenePaths.CITY_MOTEL)
	await _wait(0.3)
	await _shot("41_city_sign")
	GameState.spawn_point = "west"
	await _load(ScenePaths.TALLOW_STREET)
	var street: Location = get_tree().current_scene
	street.overhear._fired = true
	for x in [80, 200, 340, 440, 583]:
		street.player.global_position = Vector2(x, 106)
		await _wait(0.4)
		await _shot("42_tallow_%d" % x)
	DialogueManager.start("tallow_osk")
	GameUI.dialogue_box._finish_typing()
	await _wait(0.2)
	await _shot("43_tallow_choice")
	DialogueManager.stop()
	GameState.set_flag("nightly_rook_here")
	GameState.set_flag("rook_met")
	GameState.set_flag("rook_ribbon")
	await _load(ScenePaths.CITY_MOTEL)
	var block: Location = get_tree().current_scene
	block.player.global_position = Vector2(332, 90)
	block.player.face(Vector2.RIGHT)
	await _wait(0.4)
	await _shot("47_rook")
	DialogueManager.start("rook")
	GameUI.dialogue_box._finish_typing()
	DialogueManager.advance()
	GameUI.dialogue_box._finish_typing()
	await _wait(0.2)
	await _shot("48_rook_choice")
	DialogueManager.stop()
	await _load(ScenePaths.BAR)
	var bar: Location = get_tree().current_scene
	bar.player.global_position = Vector2(168, 104)
	bar.player.face(Vector2.UP)
	await _wait(0.4)
	await _shot("44_bar")
	bar.player.global_position = Vector2(232, 120)
	bar.player.face(Vector2.RIGHT)
	GameState.set_flag("had_drink")
	GameState.set_flag("odile_met")
	Investigation.learn("c_government")
	Inventory.add("odile_letter")
	GameState.money = 12
	DialogueManager.start("bar_odile")
	DialogueManager.choose(2)
	for i in 2:
		DialogueManager.advance()
	GameUI.dialogue_box._finish_typing()
	await _wait(0.3)
	await _shot("45_bar_odile_offer")
	DialogueManager.stop()
	GameUI.open_document("odile_letter")
	await _wait(0.5)
	await _shot("46_letter")
	GameUI.close_all()
	GameUI.toast.visible = false
	GameState.set_flag("pell_card")
	GameState.set_flag("app_seen")
	await _load(ScenePaths.CITY_MOTEL)
	block = get_tree().current_scene
	block.player.global_position = Vector2(392, 86)
	block.player.face(Vector2.UP)
	await _wait(0.4)
	await _shot("50_front_doors")
	await _load(ScenePaths.APPOINTMENTS)
	var office: Location = get_tree().current_scene
	office.player.global_position = Vector2(160, 122)
	office.player.face(Vector2.UP)
	await _wait(0.4)
	await _shot("51_office")
	DialogueManager.start("pell")
	while DialogueManager.get_visible_choices().is_empty():
		DialogueManager.advance()
	GameUI.dialogue_box._finish_typing()
	await _wait(0.2)
	await _shot("52_pell_choice")
	DialogueManager.stop()
	GameUI.open_document("pell_card")
	await _wait(0.5)
	await _shot("53_card")
	GameUI.close_all()


func _favour_shots() -> void:
	for f in SEEN + ["motel_entered", "tallow_seen", "bar_seen", "app_seen", "lead_rook", "pell_reach", "seen_tomas", "seen_odile", "pell_second", "pell_card_2"]:
		GameState.set_flag(f)
	await _load(ScenePaths.APPOINTMENTS)
	var office: Location = get_tree().current_scene
	office.player.global_position = Vector2(160, 122)
	office.player.face(Vector2.UP)
	DialogueManager.start("pell")
	await _to_choices("60_favour_ask")
	DialogueManager.choose(0)
	await _to_choices("61_favour_names")
	DialogueManager.stop()
	GameUI.open_document("pell_card_2")
	await _wait(0.5)
	await _shot("62_second_card")
	GameUI.close_all()
	for f in ["gave_name", "gave_odile", "favour_done", "favour_landed"]:
		GameState.set_flag(f)
	await _load(ScenePaths.BAR)
	DialogueManager.start("bar_odile")
	DialogueManager.advance()
	GameUI.dialogue_box._finish_typing()
	await _wait(0.3)
	await _shot("63_odile_no_paper")
	DialogueManager.stop()


func _to_choices(shot: String) -> void:
	for i in 40:  # never loop for ever if a talk ends early
		if not DialogueManager.get_visible_choices().is_empty() or not DialogueManager.is_active():
			break
		DialogueManager.advance()
	await _shot_line(shot)


func _night_shots() -> void:
	for f in SEEN + ["app_seen", "pell_reach", "pell_second", "favour_done", "favour_landed", "pim_note", "pim_told", "plan_idea", "pell_written", "bell_set", "pell_night", "office_empty"]:
		GameState.set_flag(f)
	Inventory.add("golden_revolver")
	GameState.spawn_point = "door"
	await _load(ScenePaths.APPOINTMENTS)
	await _until_talk()
	await _to_choices("70_called")
	DialogueManager.choose(0)
	_skip_talk()
	await _wait(3.0)
	await _shot("71_walks_in")
	await _talk_until("pell_inside")
	await _every_picture("72_inside")
	await _talk_until("pell_back")
	await _every_picture("73_back")
	await _talk_until("pell_shot")
	await _shot_line("74_dark", 1.6)
	await _every_picture("74_shot")
	await _wait(0.4)
	GameState.set_flag("rook_secretary")
	GameState.set_flag("office_empty", false)
	await _load(ScenePaths.APPOINTMENTS)
	get_tree().current_scene.player.global_position = Vector2(160, 122)
	await _wait(0.3)
	await _shot("75_new_secretary")


func _funeral_shots() -> void:
	for f in SEEN + ["app_seen", "pell_dead", "rook_secretary", "rook_desk", "bell_set", "pim_safe", "pim_told", "funeral_card", "at_funeral"]:
		GameState.set_flag(f)
	await _load(ScenePaths.TALLOW_STREET)
	get_tree().current_scene.player.global_position = Vector2(604, 104)
	await _wait(0.4)
	await _shot("80_street_end")
	await _load(ScenePaths.ASSEMBLY)
	await _until_talk()
	await _shot("81_steps")
	_skip_talk()
	await _wait(0.4)
	await _shot("82_mourners")
	get_tree().current_scene._service()
	await _until_talk()
	await _shot("83_place")
	_skip_talk()
	await _wait(0.2)
	await _until_talk()
	for i in 3:
		DialogueManager.advance()
	await _shot_line("84_letter")
	_skip_talk()
	await _wait(0.2)
	await _until_talk()
	await _to_choices("85_ribbon")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(0.5)
	await _until_talk()
	await _shot("86_vera")
	await _to_choices("87_question")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(0.5)
	await _until_talk()
	await _shot("88_after")
	_skip_talk()
	await _wait(0.4)
	GameUI.open_document("funeral_card")
	await _wait(0.4)
	await _shot("89_card")
	GameUI.close_all()
	GameUI.open_prep()
	GameUI.prep_screen.open_section("people")
	for i in 4:
		GameUI.prep_screen._turn(1)
	await _wait(0.2)
	await _shot("89_vera")
	GameUI.prep_screen.flip()
	await _shot("89_vera_back")
	GameUI.close_all()


func _visit_shots() -> void:
	for f in SEEN + ["app_seen", "pell_reach", "pell_second", "pell_card_2", "favour_done", "favour_landed", "pim_note", "pell_night", "pell_dead", "rook_secretary", "rook_desk", "funeral_card", "funeral_done", "vera_met", "alibi_tomas", "alibi_ok", "alibi_told", "board_lifted", "motel_entered"]:
		GameState.set_flag(f)
	GameState.spawn_point = "bed"
	await _load(ScenePaths.MOTEL_ROOM)
	await _until_talk()
	await _to_choices("90_knock")
	DialogueManager.choose(0)
	_skip_talk()
	await _wait(0.5)
	await _until_talk()
	await _to_choices("91_coffee")
	DialogueManager.choose(0)
	await _to_choices("92_rook")
	DialogueManager.choose(1)
	await _to_choices("93_how")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(6.0)
	await _until_talk()
	await _shot("93_after")
	_skip_talk()
	await _wait(0.4)
	GameUI.open_prep()
	GameUI.prep_screen.open_section("people")
	for i in 4:
		GameUI.prep_screen._turn(1)
	GameUI.prep_screen.flip()
	await _wait(0.2)
	await _shot("94_vera_back")
	GameUI.close_all()
	await _load(ScenePaths.TALLOW_STREET)
	get_tree().current_scene.player.global_position = Vector2(516, 104)
	await _wait(0.4)
	await _shot("95_tallow")


func _until_talk() -> void:
	for i in 1500:
		if DialogueManager.is_active():
			return
		await get_tree().process_frame


func _brother_shots() -> void:
	for f in SEEN + ["app_seen", "pell_reach", "pell_second", "pell_card_2", "favour_done", "favour_landed", "pim_note", "pell_night", "pell_dead", "rook_secretary", "funeral_card", "rook_desk", "funeral_done", "vera_met", "alibi_ok", "vera_visited", "vera_truth", "motel_entered", "prep_done", "tallow_seen"]:
		GameState.set_flag(f)
	await _load(ScenePaths.MOTEL_ROOM)
	get_tree().current_scene._sleepless()
	await _until_talk()
	_skip_talk()
	await _wait(1.6)
	await _until_talk()
	await _to_choices("96_revolver")
	DialogueManager.choose(2)
	await _wait(2.5)
	await _shot("97_grip")
	await _to_choices("98_five")
	DialogueManager.choose(1)
	_skip_talk()
	GameState.set_flag("brother_told")
	await _wait(0.4)
	GameUI.open_prep()
	GameUI.prep_screen.open_section("people")
	GameUI.prep_screen._turn(-1)
	await _wait(0.2)
	await _shot("99_tobias")
	GameUI.prep_screen.flip()
	await _wait(0.2)
	await _shot("99_tobias_back")
	GameUI.close_all()
	GameState.flags.erase("brother_told")
	GameState.spawn_point = "bed"
	await _load(ScenePaths.MOTEL_ROOM)
	await _until_talk()
	await _wait(0.6)
	await _shot("99a_pell")
	_skip_talk()
	await _wait(0.9)
	await _until_talk()
	await _to_choices("99b_pell_asks")
	DialogueManager.stop()  # there's a choice in the way
	GameState.set_flag("brother_woke")
	await _load(ScenePaths.TALLOW_STREET)
	get_tree().current_scene.player.global_position = Vector2(516, 104)
	DialogueManager.start("tallow_vera")
	await _to_choices("99_vera_asks")


## lair = behind the screen, lair2 = in the wardrobe.
func _lair_shots(hide: String) -> void:
	var n := "a_" if hide == "hid_left" else "b_"
	for f in SEEN + ["pell_dead", "rook_desk", "vera_visited", "gun_cleaned", "brother_told", "lair_open", "lair_seen"]:
		GameState.set_flag(f)
	Investigation.learn("h_descriptions")
	await _load(ScenePaths.LAIR)
	await _wait(1.6)
	var lair: Location = get_tree().current_scene
	lair.player.global_position = Vector2(100, 116) if n == "a_" else Vector2(380, 116)
	await _wait(0.3)
	await _shot(n + "1_room")
	lair._meeting()
	await _until_talk()
	await _to_choices(n + "2_hide")
	DialogueManager.choose(0 if n == "a_" else 1)
	_skip_talk()
	await _wait(3.0)
	await _until_talk()
	await _wait(0.8)
	await _shot(n + "3_heard")
	_skip_talk()
	await _wait(3.0)
	await _until_talk()
	await _to_choices(n + "4_woman")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(2.0)
	await _shot(n + "5_hatch")
	await _until_talk()
	await _shot_line(n + "6_after")
	_skip_talk()
	await _wait(0.5)
	await _until_talk()
	_skip_talk()
	await _wait(1.0)
	await _talk_until("lair_offer")
	await _to_choices(n + "7_offer")
	if n == "a_":
		GameState.set_flag("lair_done")
		Investigation.learn("h_brown")
		GameUI.open_prep()
		GameUI.prep_screen.open_section("people")
		GameUI.prep_screen._turn(-1)
		await _wait(0.2)
		await _shot("a_8_cough")
		GameUI.prep_screen._turn(-1)
		await _wait(0.2)
		await _shot("a_9_gloves")


func _question_shots() -> void:
	for f in SEEN + ["office_entered", "prep_started", "city_arrived", "motel_entered", "tallow_seen", "bar_seen", "pell_dead", "rook_desk", "gun_cleaned", "brother_told", "lair_open", "lair_done", "prep_done"]:
		GameState.set_flag(f)
	for id in ["h_face", "h_gloves", "h_brown", "h_worth", "c_low"]:
		Investigation.learn(id)
	await _load(ScenePaths.MOTEL_ROOM)
	await _wait(3.0)
	GameState.mode = GameState.Mode.EXPLORE
	GameUI._push(GameUI.recap_card)
	await _wait(0.2)
	await _shot("q_1_recap")
	GameUI.close_all()
	GameUI.open_prep()
	GameUI.prep_screen.open_section("questions")
	GameUI.prep_screen._turn(2)
	await _wait(0.2)
	await _shot("q_2_front")
	GameUI.prep_screen.flip()
	await _wait(0.2)
	await _shot("q_3_back")
	GameUI.prep_screen._turn(-1)
	GameUI.prep_screen._turn(-1)
	GameUI.prep_screen._turn(-1)
	await _wait(0.2)
	await _shot("q_4_tobias")


func _chair_shots() -> void:
	for f in SEEN + ["pell_dead", "rook_secretary", "rook_desk", "app_seen", "vera_visited", "brother_told", "lair_done", "woman_gone", "pay_60", "chair_card", "chair_sit"]:
		GameState.set_flag(f)
	GameState.spawn_point = "chair"
	await _load(ScenePaths.APPOINTMENTS)
	await _until_talk()
	await _wait(0.5)
	await _shot("c_1_start")
	_skip_talk()
	for i in 3:
		await _wait(0.5)
		await _until_talk()
		await _to_choices("c_%d_caller" % (i + 2))
		DialogueManager.choose(0)
		_skip_talk()
	await _wait(0.5)
	await _until_talk()
	await _to_choices("c_5_name")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(0.5)
	await _until_talk()
	_skip_talk()
	await _wait(2.6)
	await _shot("c_6_goes_in")
	await _until_talk()
	await _wait(0.6)
	await _shot("c_7_gloves")
	_skip_talk()
	await _wait(0.5)
	await _until_talk()
	_skip_talk()
	await _wait(0.6)
	await _shot("c_8_after")


func _cough_shots() -> void:
	for f in SEEN + ["pell_dead", "rook_secretary", "vera_visited", "brother_told", "lair_done", "chair_card", "chair_one", "name_lisle", "chair_woke", "tallow_seen", "lead_walk", "overheard_stair", "city_arrived"]:
		GameState.set_flag(f)
	GameState.spawn_point = "west"
	await _load(ScenePaths.TALLOW_STREET)
	await _until_talk()
	await _wait(0.8)
	await _shot("d_1_quiet")
	_skip_talk()
	await _wait(0.4)
	get_tree().current_scene.player.global_position = Vector2(236, 114)
	DialogueManager.start("tallow_osk")
	for i in 3:
		DialogueManager.advance()
	await _wait(1.2)
	await _shot("d_2_cup")
	_skip_talk()
	GameState.spawn_point = "east"
	await _load(ScenePaths.CITY_MOTEL)
	get_tree().current_scene._car_meeting()
	await _until_talk()
	await _wait(1.0)
	await _shot("d_3_car")
	await _to_choices("d_4_ask")
	DialogueManager.choose(3)
	await _to_choices("d_5_deal")
	DialogueManager.stop()
	DialogueManager.start("bar_odile")
	await _wait(0.2)
	DialogueManager.stop()
	GameState.set_flag("car_met")
	GameState.mode = GameState.Mode.EXPLORE
	GameUI.open_prep()
	GameUI.prep_screen.open_section("questions")
	await _wait(0.2)
	await _shot("d_6_question")


func _inspector_shots() -> void:
	for f in SEEN + ["pell_dead", "rook_secretary", "vera_visited", "brother_told", "lair_done", "chair_card", "chair_one", "name_lisle", "chair_woke", "car_met", "pay_60", "motel_entered", "app_seen", "bar_seen"]:
		GameState.set_flag(f)
	await _load(ScenePaths.MOTEL_ROOM)
	get_tree().current_scene._weeks()
	for i in 3:
		await _wait(0.6)
		await _until_talk()
		await _wait(1.2)
		await _shot("e_%d_page" % (i + 1))
		if i > 0:
			await _to_choices("e_%d_page" % (i + 1))
			DialogueManager.choose(1)
		_skip_talk()
	for f in ["weeks_done", "weeks_woke", "vera_waiting"]:
		GameState.set_flag(f)
	GameState.spawn_point = "desk"
	await _load(ScenePaths.APPOINTMENTS)
	await _until_talk()
	await _to_choices("e_4_two_names")
	DialogueManager.choose(1)
	await _to_choices("e_5_swear")
	DialogueManager.choose(0)
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _to_choices("e_6_rook")
	DialogueManager.choose(0)
	_skip_talk()
	await _wait(0.5)
	GameState.spawn_point = "door"
	await _load(ScenePaths.BAR)
	await _wait(2.0)
	get_tree().current_scene.player.global_position = Vector2(222, 128)
	await _wait(0.4)
	await _shot("e_7_bar")
	GameUI.open_prep()
	GameUI.prep_screen.open_section("people")
	await _wait(0.2)
	await _shot("e_8_profile")


func _hour_shots() -> void:
	for f in SEEN + ["pell_dead", "rook_secretary", "vera_visited", "brother_told", "lair_seen", "lair_left", "lair_right", "lair_blood", "lair_done", "woman_gone", "chair_card", "chair_one", "name_lisle", "chair_woke", "car_met", "pay_60", "motel_entered", "app_seen", "city_arrived", "coat_new", "desk_done", "line_done", "friday", "vera_friday", "fri_gloves", "fri_cough", "friday_done", "friday_woke", "letter_cough", "respect_seen", "tallow_seen", "lead_walk", "took_odile", "pim_safe", "pim_asked"]:
		GameState.set_flag(f)
	await _load(ScenePaths.TALLOW_STREET)
	get_tree().current_scene.player.global_position = Vector2(480, 106)
	await _wait(0.4)
	DialogueManager.start("tallow_vera")
	await _to_choices("f_1_deal")
	DialogueManager.choose(0)
	_skip_talk()
	GameState.player_position = Vector2.ZERO
	await _load(ScenePaths.LAIR)
	await _until_talk()
	await _wait(0.6)
	await _shot("f_2_arrive")
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	for i in 4:
		DialogueManager.advance()
	await _wait(0.8)
	await _shot("f_3_bucket")
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _wait(0.4)
	await _shot("f_4_hatch")
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _to_choices("f_5_hand")
	DialogueManager.choose(0)
	await _until_talk()
	await _wait(0.9)
	await _until_talk()
	await _wait(0.5)
	await _shot("f_5_hand_b")
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _wait(0.4)
	await _shot("f_6_board")
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _wait(0.6)
	await _shot("f_7_line")
	_skip_talk()


func _stand_shots() -> void:
	for f in SEEN + ["pell_dead", "rook_secretary", "vera_visited", "brother_told", "lair_done", "woman_gone", "chair_card", "chair_one", "name_lisle", "chair_woke", "car_met", "pay_60", "motel_entered", "app_seen", "city_arrived", "coat_new", "desk_done", "line_done", "friday", "vera_friday", "fri_gloves", "fri_cough", "friday_done", "friday_woke", "letter_given", "vera_set", "vera_stand", "office_empty", "took_odile"]:
		GameState.set_flag(f)
	await _load(ScenePaths.APPOINTMENTS)
	await _until_talk()
	await _to_choices("f_1_where")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _wait(0.6)
	await _shot("f_2_door")
	_skip_talk()
	await _wait(0.6)
	await _until_talk()
	_skip_talk()
	await _until_talk()
	await _wait(0.8)
	await _shot("f_4_hand")
	DialogueManager.advance()
	await _wait(0.8)
	await _shot("f_3_other")
	await _to_choices("f_5_choices")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(1.0)
	await _until_talk()
	await _wait(0.6)
	await _shot("f_6_bullet")
	await _to_choices("f_7_half")
	DialogueManager.choose(1)
	_skip_talk()
	GameState.set_flag("bottle_empty")
	GameUI.open_prep()
	GameUI.prep_screen.open_section("questions")
	await _wait(0.2)
	await _shot("f_8_recap")


## Straight on, taking the first answer, until this conversation has begun.
func _talk_until(id: String) -> void:
	for i in 4000:
		if DialogueManager.current_id() == id:
			return
		if DialogueManager.is_active():
			if DialogueManager.get_visible_choices().is_empty():
				DialogueManager.advance()
			else:
				DialogueManager.choose(0)
		await get_tree().process_frame
	push_error("never reached " + id)


func _shot_line(name: String, seconds := 1.0) -> void:
	await _wait(seconds)
	GameUI.dialogue_box._finish_typing()
	await _wait(0.1)
	await _shot(name)


func _step_scene() -> void:
	for f in SEEN + UP_TO_THE_STEP:
		GameState.set_flag(f)
	await _load(ScenePaths.CITY_MOTEL)
	for id in ["rook", "pell", "funeral", "brother", "lair", "chair", "car", "desk", "book", "shot", "visit", "friday"]:
		GameState.set_flag(id + "_thoughts")
	for f in ["pell_thoughts_2", "pell_thoughts_3", "night_one_done"]:
		GameState.set_flag(f)
	get_tree().current_scene.player.global_position = Vector2(300, 104)
	await _talk_until("city_step")
	await _shot_line("f_1_light")
	_skip_talk()
	await _wait(1.0)
	get_tree().current_scene._on_the_step()
	await _talk_until("step_bottle")
	await _shot_line("f_2_bottle")
	await _talk_until("step_page")
	await _shot_line("f_3_page")
	await _talk_until("step_hand")
	await _wait(0.5)
	await _to_choices("f_4_hand")


func _step_shots() -> void:
	await _step_scene()
	DialogueManager.choose(2)
	await _talk_until("step_shot")
	DialogueManager.advance()
	await _shot_line("f_5_dark")
	await _talk_until("step_book")
	await _shot_line("f_6_still")
	_skip_talk()
	await _wait(0.5)
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "door"
	await _load(ScenePaths.MOTEL_ROOM)
	await _talk_until("motel_mill")
	await _shot_line("f_7_mill", 1.6)
	await _talk_until("motel_after_step")
	_skip_talk()
	GameUI.open_prep()
	GameUI.prep_screen.open_section("people")
	var desk: PrepScreen = GameUI.prep_screen
	for i in desk._cards.size():
		if desk._cards[i].title.contains("Tobias"):
			desk._card = i
	desk._show_card()
	await _wait(0.3)
	await _shot("f_8_tobias")
	desk.flip()
	await _wait(0.2)
	await _shot("f_9_back")


func _spare_shots() -> void:
	await _step_scene()
	DialogueManager.choose(1)
	await _talk_until("step_spared")
	await _shot_line("f_5_up")
	await _talk_until("step_mill")
	await _shot_line("f_6_told", 1.6)
	await _talk_until("step_pen")
	await _to_choices("f_7_pen")
	DialogueManager.choose(1)
	_skip_talk()
	await _wait(1.6)
	await _shot("f_8_lamp")
	await _talk_until("step_gone")
	_skip_talk()
	await _wait(0.5)
	GameState.set_flag("rook_woke")
	GameState.set_flag("rook_back")
	GameState.player_position = Vector2.ZERO
	await _load(ScenePaths.CITY_MOTEL)
	get_tree().current_scene.player.global_position = Vector2(334, 98)
	await _wait(0.4)
	DialogueManager.start("rook_new_bottle")
	await _to_choices("f_9_again")


func _friday_shots() -> void:
	for f in SEEN + ["pell_dead", "rook_secretary", "vera_visited", "brother_told", "lair_seen", "lair_left", "lair_right", "lair_blood", "lair_done", "woman_gone", "chair_card", "chair_one", "name_lisle", "chair_woke", "car_met", "pay_60", "motel_entered", "app_seen", "city_arrived", "coat_new", "desk_done", "line_done", "friday", "office_empty", "vera_on_steps", "vera_waiting"]:
		GameState.set_flag(f)
	await _load(ScenePaths.CITY_MOTEL)
	await _wait(0.6)
	get_tree().current_scene.player.global_position = Vector2(390, 96)
	await _wait(0.4)
	DialogueManager.start("vera_steps")
	await _wait(1.4)
	await _shot("f_1_steps")
	_skip_talk()
	GameState.spawn_point = "door"
	await _load(ScenePaths.APPOINTMENTS)
	await _wait(5.0)
	await _until_talk()
	await _to_choices("f_2_gloves")
	DialogueManager.choose(0)
	_skip_talk()
	GameState.player_position = Vector2.ZERO
	await _load(ScenePaths.LAIR)
	await _until_talk()
	_skip_talk()
	await _wait(0.4)
	get_tree().current_scene.player.global_position = Vector2(340, 112)
	await _wait(0.5)
	await _shot("f_3_asleep")
	DialogueManager.start("lair_right_desk")
	_skip_talk()
	await _wait(0.5)
	await _shot("f_4_letter")
	GameUI.close_all()
	await _until_talk()
	_skip_talk()
	await _wait(1.2)
	await _until_talk()
	await _to_choices("f_5_cough")
	DialogueManager.choose(0)
	await _to_choices("f_5_cough_b")
	DialogueManager.choose(0)
	_skip_talk()
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "oak"
	await _load(ScenePaths.APPOINTMENTS)
	await _until_talk()
	await _to_choices("f_6_sell")
	DialogueManager.choose(1)
	_skip_talk()
	GameState.player_position = Vector2.ZERO
	await _load(ScenePaths.CITY_MOTEL)
	await _wait(0.4)
	get_tree().current_scene.player.global_position = Vector2(390, 96)
	DialogueManager.start("vera_steps")
	await _to_choices("f_7_give")
	DialogueManager.choose(0)
	_skip_talk()
	GameUI.open_prep()
	GameUI.prep_screen.open_section("questions")
	await _wait(0.2)
	await _shot("f_8_questions")


## The empty office, the table, and both of them.
func _last_shots() -> void:
	for f in SEEN + UP_TO_THE_STEP + ["step_seen", "rook_scene", "rook_shot", "tobias_told", "rook_woke", "vera_set", "office_empty", "fri_told", "deal_money", "coat_robbed"]:
		GameState.set_flag(f)
	await _load(ScenePaths.APPOINTMENTS)
	await _talk_until("office_last")
	await _shot_line("f_01_office")
	_skip_talk()
	await _to_the_table("f_")
	DialogueManager.choose(2)
	await _talk_until("last_aim")
	while GameUI.pictures.current != "aim_both" and DialogueManager.is_active():
		DialogueManager.advance()
	await _shot_line("f_07_both")
	_skip_talk()
	await _talk_until("last_left")
	await _shot_line("f_08_none")
	_skip_talk()
	await _talk_until("last_mask_left")
	await _to_choices("f_09_mask")


## A shot for every new picture, to the end of what's being said.
func _every_picture(name: String) -> void:
	var last := ""
	while DialogueManager.is_active():
		if GameUI.pictures.current not in ["", "black", last]:
			last = GameUI.pictures.current
			await _shot_line("%s_%s" % [name, last], 1.2)
		if not DialogueManager.get_visible_choices().is_empty():
			DialogueManager.choose(0)
		DialogueManager.advance()
		await get_tree().process_frame


func _to_the_table(prefix: String) -> void:
	GameState.set_flag("last_seen")
	await _load(ScenePaths.LAIR)
	await _talk_until("last_arrive")
	await _shot_line(prefix + "02_desks")
	_skip_talk()
	await _talk_until("last_table")
	await _shot_line(prefix + "03_chair")
	DialogueManager.advance()
	DialogueManager.advance()
	await _shot_line(prefix + "04_table")
	_skip_talk()
	await _talk_until("last_glove")
	DialogueManager.advance()
	await _shot_line(prefix + "05_glove")
	_skip_talk()
	await _talk_until("last_who")
	await _to_choices(prefix + "06_who")


## The two other answers, and the lamp nobody is standing under.
func _last_two_shots() -> void:
	for f in SEEN + UP_TO_THE_STEP + ["rook_scene", "rook_shot", "rook_woke", "vera_waiting", "vera_heard"]:
		GameState.set_flag(f)
	await _load(ScenePaths.TALLOW_STREET)
	get_tree().current_scene.player.global_position = Vector2(482, 112)
	await _wait(0.6)
	DialogueManager.start("tallow_her_lamp")
	await _shot_line("f_00_lamp")
	_skip_talk()
	for pick in [["gloves", 0], ["cough", 1]]:
		await _to_the_table("x_")
		DialogueManager.choose(pick[1])
		await _talk_until("last_aim")
		await _shot_line("f_1_aim_" + pick[0])
		_skip_talk()
		await _talk_until("last_left")
		await _shot_line("f_2_left_after_" + pick[0])
		_skip_talk()


## One picture for every picture, then the card and the credits.
func _ends_shots(ids: Array) -> void:
	var how: Dictionary = preload("res://tests/test_city.gd").ENDS
	for id in ids:
		GameState.reset()
		for f in how[id]:
			GameState.set_flag(f)
		await _load(ScenePaths.ENDING)
		var card: EndCard = get_tree().current_scene.card
		var last := ""
		while card.page < 0:
			if DialogueManager.is_active():
				if GameUI.pictures.current not in ["", "black", last]:
					last = GameUI.pictures.current
					await _shot_line("f_%s_%s" % [id, last], 1.2)
				DialogueManager.advance()
			await get_tree().process_frame
		await _wait(1.2)
		await _shot("f_%s_z" % id)
	var credits: EndCard = get_tree().current_scene.card
	for i in range(1, credits._pages.size()):
		credits._turn()
		await _wait(1.4)
		await _shot("f_zz_credits_%d" % i)
