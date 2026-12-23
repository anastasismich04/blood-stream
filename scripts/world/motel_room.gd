extends Location
## Room six: Derrick's base in the City for now. The desk opens the
## preparation screen (PrepScreen); the first time, he reads the contract.

const ENTRY_FROM := Vector2(274, 61)
const ENTRY_TO := Vector2(274, 86)

@onready var door_open: Sprite2D = $DoorOpen
@onready var door: Interactable = $Interactables/Door
@onready var bed: Interactable = $Interactables/Bed
@onready var desk: Interactable = $Interactables/Desk


func _ready() -> void:
	door.interacted.connect(func(_by): _leave())
	desk.interacted.connect(func(_by): _use_desk())
	$Interactables/LooseBoard.enabled = GameState.get_flag("rook_gave") == true
	bed.interacted.connect(func(_by): _use_bed())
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
	Wallet.new_night()
	leave_to(ScenePaths.MOTEL_ROOM, "bed", 1.2)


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
	return "motel_wake_owing" if GameState.rent_owed > 0 else "motel_wake"


func _wake() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.face(Vector2.DOWN)
	if not await pause(1.6):
		return
	await talk(_wake_dialogue())
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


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
