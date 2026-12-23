class_name Lair
extends Location
## Behind the oak door. He can look around freely; once he has seen both
## desks and the floor (LOOKS) somebody comes, and the rest is a scene.
## The words are in data/dialogue/lair_*.
## On Friday he comes back alone, for what is on the untidy desk (friday_*).
## The night after, not alone (_with_company, down_*).
## On the last night the desks have been moved, and there is one question
## (_account, last_*). What comes of it is the ending scene's business.

const LOOKS := ["lair_left", "lair_right", "lair_blood"]
const STAIRS := Vector2(240, 62)
const LANDING := Vector2(240, 84)
const HATCH := Vector2(240, 116)
## Per hiding place: where Derrick goes, whom he can see and where they stop,
## how near the woman gets, and where he stands to be spoken to.
const LEFT := { "hide": Vector2(176, 88), "who": "Gloves",
	"stop": Vector2(112, 104), "woman": Vector2(194, 100), "out": Vector2(168, 112), "ask": Vector2(134, 112) }
const RIGHT := { "hide": Vector2(446, 88), "who": "Cough",
	"stop": Vector2(392, 100), "woman": Vector2(424, 104), "out": Vector2(420, 118), "ask": Vector2(350, 118) }

const WITH_BUCKET := preload("res://assets/sprites/characters/npc_vera_bucket.png")
const BOARD := 23  # one board of the line on the floor, in pixels

## The last night: where the furniture has been pushed to, and the way round
## it to the front.
const PUSHED := { "TidyDesk": Vector2(212, 138), "MessyDesk": Vector2(267, 136),
	"TidyChair": Vector2(208, 122), "Armchair": Vector2(272, 122) }
const ROUND: Array[Vector2] = [Vector2(204, 104), Vector2(170, 112), Vector2(170, 152), Vector2(238, 164)]
const TIP := 28.0  # the view drops this far at the table, so the words don't cover him
const PICKS := ["last_gloves", "last_cough", "last_both", "last_mask"]

@onready var stairs: Interactable = $Interactables/Stairs
@onready var hatch_open: Sprite2D = $HatchOpen
@onready var line_long: Sprite2D = $BloodLong
@onready var line_short: Sprite2D = $BloodShort
@onready var chalk: Sprite2D = $Chalk


func _ready() -> void:
	if GameState.get_flag("vera_gone"):
		$World/Bucket.queue_free()
		$Interactables/Bucket.queue_free()
		_set_line(line_short.texture.get_width() - BOARD)
	if GameState.get_flag("rook_woke"):
		_push_together()
	super()


func _arrive(from_save: bool, _spawn: String) -> void:
	if GameState.get_flag("friday"):
		line_long.visible = false
		chalk.visible = true
	if GameState.get_flag("rook_woke"):
		_account()
	elif GameState.get_flag("vera_asked") and not GameState.get_flag("vera_gone"):
		_with_company()
	elif GameState.get_flag("friday"):
		_come_in(from_save, "lair_friday", "fri_down")
	elif _seen_all():  # saved in the middle of it: from the footsteps again
		_meeting()
	else:
		_come_in(from_save, "lair_arrive", "lair_seen")


func _come_in(from_save: bool, words: String, seen: String) -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	if not from_save:
		player.global_position = STAIRS
		player.face(Vector2.DOWN)
		if not await pause(0.6):
			return
		await walk(LANDING, 1.5)
	if not GameState.get_flag(seen):
		await talk(words)
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


func _seen_all() -> bool:
	return LOOKS.all(func(f): return GameState.get_flag(f) == true)


## Like upstairs: one-shot flags are dealt with before super(), which saves.
func _on_talk_ended(id: String) -> void:
	if GameState.get_flag("go_up"):
		GameState.flags.erase("go_up")
		leave_to(ScenePaths.APPOINTMENTS, "oak", 1.2)
		return
	var exploring := GameState.mode == GameState.Mode.EXPLORE
	if exploring and GameState.get_flag("letter_found") and not GameState.get_flag("fri_cough"):
		_letter()  # saved once it's over, never in the middle
		return
	super(id)
	if exploring and _seen_all() and not GameState.get_flag("lair_done"):
		GameState.mode = GameState.Mode.CUTSCENE
		_meeting()


## He reads it, and somebody wakes up.
func _letter() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("fall", 2.0)
	GameUI.open_document("sallow_letter")
	await GameUI.document_closed
	if not await pause(0.4):
		return
	await talk("friday_letter")
	if not await pause(0.9):
		return
	AudioManager.play_music("", 2.5)
	player.face(Vector2.RIGHT)
	await talk("friday_cough")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## Somebody asked to see it. Nothing is saved until they are both done here.
func _with_company() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	var guest: NPC = $World/Vera
	player.global_position = STAIRS
	player.face(Vector2.DOWN)
	if not await pause(0.6):
		return
	await walk(LANDING, 1.5)
	await walk(Vector2(212, 98), 2.0)
	player.face(Vector2.RIGHT)
	await _come_down(guest, Vector2(258, 98), 34.0)
	if not is_inside_tree():
		return
	await talk("down_arrive")
	if not is_inside_tree():
		return
	_move(guest, Vector2(366, 104), 40.0)
	await walk(Vector2(318, 116), 5.0)
	player.face(Vector2.RIGHT)
	if not await pause(0.8):
		return
	await talk("down_bucket")
	if not is_inside_tree():
		return
	$World/Bucket.visible = false
	guest.sheet = WITH_BUCKET
	if not await pause(0.5):
		return
	_move(guest, Vector2(266, 114), 34.0)
	await walk(Vector2(214, 114), 5.0)
	player.face(Vector2.RIGHT)
	if not await pause(0.4):
		return
	await talk("down_hatch")
	if not is_inside_tree():
		return
	hatch_open.visible = true
	AudioManager.sfx("door")
	AudioManager.play_music("fall", 2.0)
	if not await pause(0.8):
		return
	hold_picture("hatch_step", 1.2)
	if not await pause(1.6):
		return
	await talk("down_hand")
	if not await pause(0.3):
		return
	picture("hatch_hand", 0.0)
	if not await pause(0.7):
		return
	await talk("down_held")
	if not is_inside_tree():
		return
	guest.visible = false
	await put_away(1.6)
	AudioManager.play_music("", 2.5)
	if not await pause(1.6):
		return
	await talk("down_after")
	if not is_inside_tree():
		return
	hatch_open.visible = false
	AudioManager.sfx("door")
	if not await pause(2.0):
		return
	var full := float(line_short.texture.get_width())
	var shrink := create_tween()
	shrink.tween_method(_set_line, full, full - BOARD, 1.6)
	await shrink.finished
	await talk("down_board")
	if is_inside_tree():
		leave_to(ScenePaths.APPOINTMENTS, "oak", 1.2)


func _push_together() -> void:
	for piece in PUSHED:
		(get_node("World/" + piece) as Node2D).position = PUSHED[piece]
	$World/TableThings.visible = true
	$World/WaitChair.visible = true
	$World/GlovesSits.collision_layer = 0
	$World/CoughSits.collision_layer = 0
	$TidyLamp.position = Vector2(206, 100)
	$MessyLamp.position = Vector2(274, 100)


## Nothing in here is saved: Continue is upstairs, before he came down.
func _account() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	line_long.visible = true
	for f in PICKS:
		GameState.flags.erase(f)
	player.global_position = STAIRS
	player.face(Vector2.DOWN)
	if not await pause(0.6):
		return
	await walk(LANDING, 1.5)
	if not await pause(0.5):
		return
	await talk("last_arrive")
	create_tween().tween_method(func(y: float): camera.offset.y = roundf(y), 0.0, TIP, 2.4) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for at in ROUND:
		if not is_inside_tree():
			return
		await walk(at, 2.5)
	if not is_inside_tree():
		return
	player.face(Vector2.UP)
	GameUI.pictures.keep = true  # one picture runs into the next, from here
	if not await pause(0.5):
		return
	for words in ["last_table", "last_glove", "last_who", "last_aim"]:
		await talk(words)
		if not await pause(0.5):
			return
	if GameState.get_flag("rook_forgets"):
		await talk("last_stairs")
	else:
		await _settle()
	if is_inside_tree():
		leave_to(ScenePaths.ENDING, "", 1.4)


## In the dark, like the others.
func _settle() -> void:
	for i in 2 if GameState.get_flag("last_both") else 1:
		AudioManager.sfx("shot")
		picture("black", 0.0)
		GameUI.pictures.flash()
		if not await pause(1.2):
			return
	if not await pause(1.4):
		return
	AudioManager.play_music("fall", 2.0)
	await talk("last_left")
	if not await pause(0.6):
		return
	if GameState.get_flag("last_both") and GameState.get_flag("vera_gone") and GameState.get_flag("rook_shot"):
		await talk("last_mask_left")


## How much of the line is left, from the left.
func _set_line(width: float) -> void:
	line_short.region_enabled = true
	line_short.region_rect = Rect2(0, 0, roundf(width), line_short.texture.get_height())


func _meeting() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	for f in ["hid_left", "hid_right"]:
		GameState.flags.erase(f)
	if not await pause(0.7):
		return
	AudioManager.sfx("door")
	if not await pause(0.5):
		return
	await talk("lair_steps")
	if not is_inside_tree():
		return
	var side: Dictionary = LEFT if GameState.get_flag("hid_left") else RIGHT
	await walk(side.hide, 2.5)
	if not is_inside_tree():
		return
	player.visible = false
	var who: Node2D = get_node("World/" + side.who)
	await _come_down(who, side.stop, 60.0)
	if not is_inside_tree():
		return
	await talk("lair_argue")
	if not await pause(0.8):
		return

	AudioManager.sfx("note")
	AudioManager.play_music("fall", 2.0)
	var woman: Node2D = $World/Woman
	await _come_down(woman, side.woman, 34.0)
	if not is_inside_tree():
		return
	await talk("lair_woman")
	if not is_inside_tree():
		return
	hatch_open.visible = true
	AudioManager.sfx("door")
	await _move(woman, HATCH, 26.0)
	if not is_inside_tree():
		return
	var tw := create_tween()
	tw.tween_property(woman, "modulate:a", 0.0, 1.4)
	await tw.finished
	hatch_open.visible = false
	AudioManager.sfx("door")
	AudioManager.play_music("", 2.5)
	if not await pause(2.2):
		return
	var shrink := create_tween()
	shrink.tween_property(line_long, "modulate:a", 0.0, 1.6)
	await shrink.finished
	await talk("lair_after")
	if not await pause(0.8):
		return

	await talk("lair_called")
	if not is_inside_tree():
		return
	player.visible = true
	await walk(side.out, 1.5)
	var gloves: Node2D = $World/Gloves
	if side == RIGHT:
		await _come_down(gloves, side.ask, 70.0)
	else:
		await _move(gloves, side.ask, 40.0)
	if not is_inside_tree():
		return
	player.face(Vector2.LEFT)
	await talk("lair_offer")
	if is_inside_tree():
		leave_to(ScenePaths.APPOINTMENTS, "oak", 1.2)


func _come_down(who: Node2D, to: Vector2, speed: float) -> void:
	who.global_position = STAIRS
	who.modulate.a = 0.0
	who.visible = true
	create_tween().tween_property(who, "modulate:a", 1.0, 0.5)
	await _move(who, LANDING, speed)
	if is_inside_tree():
		await _move(who, to, speed)


func _move(who: Node2D, to: Vector2, speed: float) -> void:
	var from := who.global_position
	var tw := create_tween()
	tw.tween_method(func(at: Vector2): who.global_position = at.round(), from, to, maxf(from.distance_to(to) / speed, 0.05))
	await tw.finished
