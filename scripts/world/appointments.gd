class_name AppointmentsOffice
extends Interior
## The Appointments Office. An ordinary Interior on every visit but six:
##  - the last hour (flag "pell_night", until "pell_dead")
##    words: data/dialogue/pell_called, _inside, _back, _shot
##  - Derrick's first night in the chair (spawn "chair", until "chair_one")
##    words: data/dialogue/chair_*
##  - the Inspector's appointment (spawn "desk", until "desk_done")
##    words: data/dialogue/desk_vera, desk_rook
##  - Friday (flag "friday", until "friday_done"): a visitor in his chair
##    words: data/dialogue/friday_gloves, _counting, _down
##  - the Inspector's hour (flag "vera_stand", until "vera_knows"), or what
##    he does about it afterwards (flag "vera_gone", until "vera_lined")
##    words: data/dialogue/stand_*, vera_line
##  - the last night (flag "rook_woke"): nobody here, and the oak door open
##    words: data/dialogue/office_last

const STAND := Vector2(160, 128)     # Derrick, in front of the desk
const AT_DOOR := Vector2(160, 62)    # Pell, on the threshold
const ROOK_ASIDE := Vector2(206, 94)
const CALLER := Vector2(112, 112)    # whoever is talking to the Secretary
const ROUND_DESK := Vector2(116, 76)
const WAY_OUT := Vector2(38, 64)
## Where the three callers sit, by node name.
const SEATS := {"PetitionerA": Vector2(46, 134), "Vail": Vector2(70, 134), "Halloran": Vector2(96, 134)}
const HAND_OUT := preload("res://assets/sprites/characters/npc_vera_hand.png")
const CALLERS := {"PetitionerA": "chair_lisle", "Vail": "chair_vail", "Halloran": "chair_halloran"}
const NAMES := {"name_lisle": "PetitionerA", "name_vail": "Vail", "name_halloran": "Halloran"}

@onready var pell: NPC = get_node_or_null("World/Pell")
@onready var oak_open: Sprite2D = $OakOpen
@onready var tracks: Sprite2D = $Tracks


func _ready() -> void:
	tracks.visible = GameState.get_flag("pell_dead") == true
	if GameState.get_flag("nightly_key") and not GameState.get_flag("lair_done"):
		$World/SecretaryRook.queue_free()  # gone home, without his key
	if GameState.get_flag("woman_gone") and has_node("World/PetitionerB"):
		$World/PetitionerB.queue_free()
	if GameState.get_flag("name_lisle"):
		$World/PetitionerA.queue_free()
	if GameState.get_flag("friday") and not GameState.get_flag("friday_woke"):
		$World/SecretaryRook.queue_free()  # sent home, with everybody else
	if GameState.get_flag("vera_set"):
		$World/SecretaryRook.queue_free()  # sent home; and then he isn't here
	if GameState.get_flag("chair_one") or GameState.spawn_point == "chair":
		$World/SecretaryRook.position = ROOK_ASIDE
		$Interactables/Desk.dialogue_id = "office_chair"
		$Interactables/Desk.prompt = "Look"
	if GameState.get_flag("friday") and not GameState.get_flag("friday_done"):
		$Interactables/Desk.dialogue_id = "friday_counting"
		$Interactables/Desk.prompt = "Talk"
	if GameState.get_flag("rook_woke"):
		_oak(true, false)
	super()


func _arrive(from_save: bool, spawn: String) -> void:
	if GameState.get_flag("pell_night") and not GameState.get_flag("pell_dead"):
		_last_hour()
	elif spawn == "chair":
		_chair_night()
	elif spawn == "desk":
		_inspector()
	elif GameState.get_flag("friday") and not GameState.get_flag("fri_gloves"):
		_gloves_upstairs()
	elif GameState.get_flag("fri_cough") and not GameState.get_flag("friday_done"):
		_gloves_goes_down()
	elif GameState.get_flag("vera_stand") and not GameState.get_flag("vera_knows"):
		_stand()
	elif GameState.get_flag("vera_gone") and not GameState.get_flag("vera_lined"):
		_one_more_line()
	elif GameState.get_flag("rook_woke") and not GameState.get_flag("last_seen"):
		_last_night()
	elif spawn == "waited" or spawn == "oak":
		GameState.mode = GameState.Mode.CUTSCENE
		player.face(Vector2.DOWN if spawn == "waited" else Vector2.RIGHT)
		if not await pause(0.8):
			return
		await talk("office_waited" if spawn == "waited" else "rook_news")
		if is_inside_tree():
			GameState.mode = GameState.Mode.EXPLORE
			SaveManager.save_game()
	else:
		super(from_save, spawn)


## What a conversation started goes before super(), which saves: these
## flags are one-shot and must never end up in the save file.
func _on_talk_ended(id: String) -> void:
	if GameState.get_flag("lair_wait"):     # sits until everybody has gone
		GameState.flags.erase("lair_wait")
		GameState.set_flag("nightly_key")
		GameState.set_flag("office_empty")
		leave_to(ScenePaths.APPOINTMENTS, "waited", 1.2)
	elif GameState.get_flag("go_down"):
		GameState.flags.erase("go_down")
		_go_down()
	elif GameState.get_flag("chair_sit") and GameState.mode == GameState.Mode.EXPLORE:
		leave_to(ScenePaths.APPOINTMENTS, "chair", 1.2)
	elif GameState.get_flag("desk_sit"):
		GameState.flags.erase("desk_sit")
		leave_to(ScenePaths.APPOINTMENTS, "desk", 0.8)
	else:
		super(id)


func _go_down() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	_oak(true, not oak_open.visible)
	await walk(AT_DOOR, 1.5)
	if is_inside_tree():
		player.visible = false
		leave_to(ScenePaths.LAIR, "", 1.2)


func _last_hour() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	pell.interactable.enabled = false
	player.global_position = entry_from
	player.face(Vector2.DOWN)
	if not await pause(0.6):
		return
	await walk(Vector2(entry_to.x, STAND.y), 2.5)
	await walk(STAND, 4.0)
	if not is_inside_tree():
		return
	player.face(Vector2.UP)
	await talk("pell_called")
	if not await pause(0.5):
		return

	_oak(true)
	await _move(pell, AT_DOOR, 2.6)
	if not is_inside_tree():
		return
	await _fade(pell, 0.0, 0.8)
	_oak(false, false)
	if not await pause(1.4):
		return
	await talk("pell_inside")
	if not await pause(2.6):
		return

	_oak(true)
	await _fade(pell, 1.0, 0.5)
	GameUI.pictures.keep = true  # one picture runs into the next, from here
	await talk("pell_back")
	if not is_inside_tree():
		return
	await _shot()
	if not is_inside_tree():
		return
	GameUI.pictures.keep = false
	await talk("pell_shot")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


## Across the City somebody rings the bell; then the shot, under it.
## What happens is left in the dark.
func _shot() -> void:
	picture("bell_odile" if GameState.get_flag("bell_by_odile") else "bell_tomas", 0.0)
	AudioManager.sfx("bell")
	if not await pause(1.2):
		return
	picture("pell_gun", 0.0)
	if not await pause(0.7):
		return
	AudioManager.sfx("shot")
	picture("black", 0.0)
	GameUI.pictures.flash()
	pell.queue_free()
	_oak(false, false)
	tracks.visible = true
	await pause(2.4)


func _oak(open: bool, sound := true) -> void:
	oak_open.visible = open
	if sound:
		AudioManager.sfx("door")


## Three callers, one line in the diary, and a visitor.
func _chair_night() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	GameState.flags.erase("chair_sit")
	player.face(Vector2.DOWN)
	for who in SEATS:
		get_node("World/" + who).collision_layer = 0
	if not await pause(1.4):
		return
	await talk("chair_start")
	for who in CALLERS:
		var caller: NPC = get_node("World/" + who)
		if not caller.visible:  # not one of those already sitting here
			AudioManager.sfx("door")
			await _appear(caller)
		await _move(caller, CALLER, 1.6)
		if not await pause(0.3):
			return
		await talk(CALLERS[who])
		await _move(caller, SEATS[who], 1.3)
	if not await pause(0.6):
		return
	await talk("chair_name")
	if not await pause(0.9):
		return
	await talk("chair_called")
	await _send_in()
	if not await pause(1.8):
		return

	var visitor: NPC = $World/Gloves
	visitor.collision_layer = 0
	visitor.global_position = AT_DOOR
	_oak(true)
	await _appear(visitor)
	player.face(Vector2.UP)
	await talk("chair_gloves")
	await _fade(visitor, 0.0, 0.6)
	visitor.queue_free()
	_oak(false)
	if not await pause(1.0):
		return
	player.face(Vector2.DOWN)
	await talk("chair_end")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## In his chair, with the diary open. He sits there until Derrick has been
## down to the untidy desk and back.
func _gloves_upstairs() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	player.global_position = entry_from
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(0.4):
		return
	await walk(entry_to, 1.5)
	door_open.visible = false
	if not await pause(0.6):
		return
	await walk(Vector2(entry_to.x, STAND.y), 2.5)
	await walk(STAND, 4.0)
	if not is_inside_tree():
		return
	player.face(Vector2.UP)
	await talk("friday_gloves")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


func _gloves_goes_down() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	var gloves: NPC = $World/GlovesUp
	gloves.collision_layer = 0
	_oak(true, false)
	player.face(Vector2.RIGHT)
	if not await pause(0.8):
		return
	await talk("friday_down")
	await _move(gloves, AT_DOOR, 1.6)
	await _fade(gloves, 0.0, 0.6)
	if not is_inside_tree():
		return
	gloves.queue_free()
	_oak(false)
	$Interactables/Desk.dialogue_id = "office_chair"
	$Interactables/Desk.prompt = "Look"
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _last_night() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	player.global_position = entry_from
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(0.4):
		return
	await walk(entry_to, 1.5)
	door_open.visible = false
	if not await pause(0.8):
		return
	await talk("office_last")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## Back up on his own, with the diary open.
func _one_more_line() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.face(Vector2.DOWN)
	_oak(true, false)
	if not await pause(0.9):
		return
	_oak(false)
	await walk(Vector2(122, 92), 1.5)
	player.face(Vector2.RIGHT)
	if not await pause(0.6):
		return
	await talk("vera_line")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## She has him stand where he stood, and plays the other part herself.
func _stand() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	GameState.flags.erase("stood_wrong")
	var vera: NPC = $World/VeraStands
	vera.collision_layer = 0
	vera.interactable.enabled = false
	player.global_position = entry_from
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(0.4):
		return
	await walk(entry_to, 1.5)
	await walk(Vector2(92, 118), 3.0)
	player.face(Vector2.LEFT)
	await _appear(vera)
	door_open.visible = false
	await _move(vera, Vector2(62, 104), 1.4)
	if not await pause(0.4):
		return
	await talk("stand_where")
	if not is_inside_tree():
		return
	if GameState.get_flag("stood_wrong"):
		await walk(Vector2(92, 142), 2.0)
	else:
		await walk(STAND, 3.0)
		player.face(Vector2.UP)
	if not await pause(0.6):
		return
	await talk("stand_there")
	if GameState.get_flag("stood_wrong"):
		await walk(STAND, 3.0)
	if not is_inside_tree():
		return
	player.face(Vector2.UP)
	await _move(vera, ROUND_DESK, 1.8)
	await _move(vera, AT_DOOR, 1.4)
	if not is_inside_tree():
		return
	_oak(true)
	if not await pause(1.4):
		return
	await talk("stand_door")
	if not await pause(0.4):
		return
	await talk("stand_pell")
	if not is_inside_tree():
		return
	await _move(vera, vera.global_position + Vector2(0, 22), 2.2)
	vera.sheet = HAND_OUT
	if not await pause(0.9):
		return
	await talk("stand_hand")
	if not await pause(0.4):
		return
	vera.sheet = preload("res://assets/sprites/characters/npc_vera.png")
	picture("bullet")
	if not await pause(1.0):
		return
	await talk("stand_bullet")
	if not await pause(0.6):
		return
	await talk("stand_end")
	await _see_out(vera)
	if not await pause(1.2):
		return
	await talk("stand_after")
	if is_inside_tree():
		_oak(false)
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


func _inspector() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.face(Vector2.DOWN)
	var vera: NPC = $World/Vera
	vera.collision_layer = 0
	if not await pause(1.0):
		return
	await _move(vera, CALLER, 1.8)
	if not await pause(0.4):
		return
	await talk("desk_vera")
	await _see_out(vera)
	if not await pause(1.0):
		return
	await talk("desk_rook")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## Whoever was written down goes through the oak door. The rest go home,
## except Lisle, who has nowhere to go.
func _send_in() -> void:
	var called := ""
	for flag in NAMES:
		if GameState.get_flag(flag):
			called = NAMES[flag]
	for who in ["Vail", "Halloran"]:
		if who != called:
			_see_out(get_node("World/" + who))
	if called == "":
		await pause(1.6)
		return
	var guest: NPC = get_node("World/" + called)
	await _move(guest, ROUND_DESK, 2.0)
	_oak(true)
	await _move(guest, AT_DOOR, 1.4)
	await _fade(guest, 0.0, 0.8)
	guest.queue_free()
	_oak(false)


func _see_out(who: NPC) -> void:
	await _move(who, WAY_OUT, 1.6)
	who.depart()


func _appear(who: NPC) -> void:
	who.modulate.a = 0.0
	who.visible = true
	await _fade(who, 1.0, 0.4)


func _move(who: Node2D, to: Vector2, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(at: Vector2): who.global_position = at.round(), who.global_position, to, seconds)
	await tw.finished


func _fade(who: Node2D, alpha: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(who, "modulate:a", alpha, seconds)
	await tw.finished
