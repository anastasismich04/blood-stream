extends Location
## Room six: Derrick's base in the City for now. The desk opens the
## preparation screen (PrepScreen); the first time, he reads the contract.

const ENTRY_FROM := Vector2(274, 61)
const ENTRY_TO := Vector2(274, 86)

@onready var door_open: Sprite2D = $DoorOpen
@onready var door: Interactable = $Interactables/Door
@onready var desk: Interactable = $Interactables/Desk


func _ready() -> void:
	door.interacted.connect(func(_by): _leave())
	desk.interacted.connect(func(_by): _use_desk())
	super()


func _arrive(_from_save: bool, spawn: String) -> void:
	if spawn == "door":
		_walk_in()
	else:
		GameState.mode = GameState.Mode.EXPLORE


func _walk_in() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.global_position = ENTRY_FROM
	player.face(Vector2.DOWN)
	door_open.visible = true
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
	player.face(Vector2.UP)
	await walk(ENTRY_FROM, 1.5)
	if is_inside_tree():
		player.visible = false
		leave_to(ScenePaths.CITY_MOTEL, "motel_door")
