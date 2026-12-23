extends Location
## Room six: Derrick's base in the City for now. The desk opens the
## preparation screen (PrepScreen); the first time, he reads the contract.

const ENTRY_FROM := Vector2(274, 61)
const ENTRY_TO := Vector2(274, 86)
## The Inspector, from the door to the end of the bed.
const VISITOR_PATH := [Vector2(274, 64), Vector2(262, 104), Vector2(112, 114)]

const GRIP := preload("res://assets/ui/closeups/revolver_grip.png")
const MILL := preload("res://assets/ui/closeups/mill_hand.png")
## Two weeks as Secretary: a page of the diary, and what he says over it.
const WEEKS := {
	"weeks_1": preload("res://assets/ui/closeups/diary_1.png"),
	"weeks_2": preload("res://assets/ui/closeups/diary_2.png"),
	"weeks_3": preload("res://assets/ui/closeups/diary_3.png"),
}
const WEEKS_NIGHTS := 14

@onready var door_open: Sprite2D = $DoorOpen
@onready var door: Interactable = $Interactables/Door
@onready var bed: Interactable = $Interactables/Bed
@onready var desk: Interactable = $Interactables/Desk
@onready var vera: NPC = $World/Vera


func _ready() -> void:
	door.interacted.connect(func(_by): _leave())
	desk.interacted.connect(func(_by): _use_desk())
	$Interactables/LooseBoard.enabled = GameState.get_flag("rook_gave") == true
	bed.interacted.connect(func(_by): _use_bed())
	if vera.is_here():  # out in the corridor until she knocks
		vera.collision_layer = 0
		vera.interactable.enabled = false
	else:
		vera = null
	super()


func _arrive(_from_save: bool, spawn: String) -> void:
	if spawn == "door":
		_walk_in()
	elif spawn == "bed":
		_wake()
	else:
		GameState.mode = GameState.Mode.EXPLORE


func _walk_in() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.global_position = ENTRY_FROM
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(0.5):
		return
	await walk(ENTRY_TO, 1.5)
	door_open.visible = false
	if not GameState.get_flag("motel_entered"):
		if not await pause(0.4):
			return
		await talk("motel_arrive")
		GameState.set_flag("motel_entered")
	elif GameState.get_flag("lead_rook") and not GameState.get_flag("night_one_done"):
		if not await pause(0.4):
			return
		await talk("motel_after_lead")
	elif GameState.get_flag("rook_gave") and not GameState.get_flag("rook_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_rook")
	elif GameState.get_flag("pell_met") and not GameState.get_flag("pell_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_pell")
	elif GameState.get_flag("pell_second") and not GameState.get_flag("pell_thoughts_2"):
		if not await pause(0.4):
			return
		await talk("motel_after_letters")
	elif GameState.get_flag("favour_done") and not GameState.get_flag("pell_thoughts_3"):
		if not await pause(0.4):
			return
		await talk("motel_after_favour")
	elif GameState.get_flag("funeral_done") and not GameState.get_flag("funeral_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_funeral")
	elif GameState.get_flag("friday_done") and not GameState.get_flag("friday_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_friday")
	elif (GameState.get_flag("vera_lined") or GameState.get_flag("vera_knows")) and not GameState.get_flag("vera_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_vera")
	elif GameState.get_flag("rook_scene") and not GameState.get_flag("step_thoughts"):
		if not await pause(0.4):
			return
		if GameState.get_flag("rook_shot"):
			await _get_it_right()
		if not is_inside_tree():
			return
		await talk("motel_after_step")
	elif GameState.get_flag("desk_done") and not GameState.get_flag("desk_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_desk")
	elif GameState.get_flag("car_met") and not GameState.get_flag("car_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_car")
	elif GameState.get_flag("chair_one") and not GameState.get_flag("chair_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_chair")
	elif GameState.get_flag("lair_done") and not GameState.get_flag("lair_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_lair")
	elif GameState.get_flag("brother_told") and not GameState.get_flag("brother_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_brother")
	elif GameState.get_flag("rook_desk") and not GameState.get_flag("book_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_book")
	elif GameState.get_flag("pell_dead") and not GameState.get_flag("shot_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_after_shot")
	elif GameState.get_flag("plan_idea") and not GameState.get_flag("plan_thoughts"):
		if not await pause(0.4):
			return
		await talk("motel_plan")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


## He can sleep once the night's work is done. Rent is charged by the day.
func _use_bed() -> void:
	await talk("motel_bed")
	if not is_inside_tree() or GameState.get_flag("sleep_now") != true:
		return
	GameState.flags.erase("sleep_now")
	if GameState.get_flag("vera_visited") and not GameState.get_flag("gun_cleaned"):
		await _sleepless()
		if not is_inside_tree():
			return
	if GameState.get_flag("car_met") and not GameState.get_flag("weeks_done"):
		await _weeks()
		if not is_inside_tree():
			return
	Wallet.new_night()
	if GameState.get_flag("lair_open") and not GameState.get_flag("lair_done"):
		GameState.set_flag("office_empty", false)  # he waited, and didn't go in
	leave_to(ScenePaths.MOTEL_ROOM, "bed", 1.2)


## One day he can't. The revolver, close up, before he finally does.
func _sleepless() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	await talk("motel_sleepless")
	if not is_inside_tree():
		return
	closeup(GRIP)
	if await pause(1.0):
		await talk("revolver_clean")


## With nobody there to tell it to.
func _get_it_right() -> void:
	AudioManager.play_music("", 2.0)
	await talk("motel_alone")
	if not await pause(0.4):
		return
	AudioManager.play_music("fall", 1.5)
	var picture := closeup(MILL, 1.2)
	if not await pause(1.6):
		return
	await talk("motel_mill")
	var tw := create_tween()
	tw.tween_property(picture.get_child(0), "modulate:a", 0.0, 1.4)
	await tw.finished
	picture.queue_free()
	AudioManager.play_music("room", 2.5)
	await pause(0.8)


## The nights he'd rather not go through one by one.
func _weeks() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	for words in WEEKS:
		closeup(WEEKS[words], 0.6)
		AudioManager.sfx("paper")
		if not await pause(1.0):
			return
		await talk(words)
	GameState.night += WEEKS_NIGHTS - 1


## What the City has left for him while he slept.
func _wake_dialogue() -> String:
	if GameState.get_flag("rook_gave") and not GameState.get_flag("pell_card"):
		return "motel_wake_card"
	elif GameState.get_flag("pell_met") and not GameState.get_flag("pell_reach"):
		return "motel_wake_raised"
	elif GameState.get_flag("pell_second") and not GameState.get_flag("pell_card_2"):
		return "motel_wake_favour"
	elif GameState.get_flag("favour_done") and not GameState.get_flag("favour_landed"):
		return "motel_wake_landed"
	elif GameState.get_flag("favour_landed") and not GameState.get_flag("pim_note"):
		return "motel_wake_pim"
	elif GameState.get_flag("pell_written") and GameState.get_flag("bell_set") and not GameState.get_flag("pell_night"):
		return "motel_wake_night"
	elif GameState.get_flag("pell_dead") and not GameState.get_flag("rook_secretary"):
		return "motel_wake_secretary"
	elif GameState.get_flag("rook_desk") and not GameState.get_flag("funeral_card"):
		return "motel_wake_funeral"
	elif GameState.get_flag("funeral_done") and not GameState.get_flag("vera_visited"):
		return "motel_wake_visit"
	elif GameState.get_flag("gun_cleaned") and not GameState.get_flag("pell_seen"):
		return "motel_wake_pell"
	elif GameState.get_flag("lair_done") and not GameState.get_flag("chair_card"):
		return "motel_wake_chair"
	elif GameState.get_flag("chair_one") and not GameState.get_flag("chair_woke"):
		return "motel_wake_respect"
	elif GameState.get_flag("weeks_done") and not GameState.get_flag("weeks_woke"):
		return "motel_wake_weeks"
	elif GameState.get_flag("desk_done") and not GameState.get_flag("line_done"):
		return "motel_wake_line"
	elif GameState.get_flag("line_done") and not GameState.get_flag("friday"):
		return "motel_wake_friday"
	elif GameState.get_flag("friday_done") and not GameState.get_flag("friday_woke"):
		return "motel_wake_after"
	elif (GameState.get_flag("vera_gone") or GameState.get_flag("vera_knows")) and not GameState.get_flag("bottle_empty"):
		return "motel_wake_bottle"
	elif GameState.get_flag("rook_scene") and not GameState.get_flag("rook_woke"):
		return "motel_wake_step"
	return "motel_wake_owing" if GameState.rent_owed > 0 else "motel_wake"


func _wake() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.face(Vector2.DOWN)
	var words := _wake_dialogue()
	if words == "motel_wake_pell":  # there before Derrick mentions him
		$World/Pell.visible = true
	if not await pause(1.6):
		return
	if words == "motel_wake_visit":
		AudioManager.sfx("knock")
		if not await pause(1.0):
			return
	await talk(words)
	if words == "motel_wake_visit" and is_inside_tree():
		await _visit()
	elif words == "motel_wake_pell" and is_inside_tree():
		await _haunted()
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## Pell, until Derrick shuts his eyes.
func _haunted() -> void:
	player.face(Vector2.RIGHT)
	if not await pause(0.5):
		return
	await talk("pell_ghost")
	if not is_inside_tree():
		return
	var layer := CanvasLayer.new()
	layer.layer = 5
	var lids := ColorRect.new()
	lids.color = Color.BLACK
	lids.size = Vector2(320, 180)
	lids.modulate.a = 0.0
	layer.add_child(lids)
	add_child(layer)
	var tw := create_tween()
	tw.tween_property(lids, "modulate:a", 1.0, 0.3)
	tw.tween_interval(1.4)
	tw.tween_property(lids, "modulate:a", 0.0, 0.5)
	await tw.finished
	layer.queue_free()
	if await pause(0.6):
		await talk("motel_after_ghost")


## The Inspector's visit: in, two coffees, and out again.
func _visit() -> void:
	player.face(Vector2.RIGHT)
	_door(true)
	vera.visible = true
	await _walk_vera(VISITOR_PATH)
	_door(false)
	if not await pause(0.4):
		return
	await talk("vera_visit")
	if not is_inside_tree():
		return
	var back := VISITOR_PATH.duplicate()
	back.reverse()
	_door(true)
	await _walk_vera(back)
	vera.queue_free()
	_door(false)
	if await pause(1.2):
		await talk("vera_visit_after")


func _door(open: bool) -> void:
	door_open.visible = open
	AudioManager.sfx("door")


func _walk_vera(path: Array) -> void:
	for i in range(1, path.size()):
		var tw := create_tween()
		var step := func(at: Vector2): vera.global_position = at.round()
		tw.tween_method(step, path[i - 1], path[i], path[i - 1].distance_to(path[i]) / 55.0)
		await tw.finished


## First visit: bag down, contract out, and how little it says.
func _use_desk() -> void:
	if not GameState.get_flag("prep_started"):
		GameState.mode = GameState.Mode.CUTSCENE
		await talk("motel_desk_first")
		GameUI.open_document("contract_harlequin")
		await GameUI.document_closed
		await talk("motel_contract_gaps")
		if not is_inside_tree():
			return
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()
	GameUI.open_prep()
	if GameState.get_flag("prep_done"):
		return
	await GameUI.prep_screen.closed
	await get_tree().process_frame
	if DialogueManager.is_active():  # he got up to look round the room
		await DialogueManager.dialogue_ended
	if not is_inside_tree() or not GameState.can_move():
		return
	GameState.mode = GameState.Mode.CUTSCENE
	if not await pause(0.4):
		return
	await talk("motel_go_out")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _leave() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	door_open.visible = true
	AudioManager.sfx("door")
	player.face(Vector2.UP)
	await walk(ENTRY_FROM, 1.5)
	if is_inside_tree():
		player.visible = false
		leave_to(ScenePaths.CITY_MOTEL, "motel_door")
