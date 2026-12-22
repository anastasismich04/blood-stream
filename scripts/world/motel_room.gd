extends Location
## Room six: Derrick's base in the City for now. Bed, desk, wardrobe and
## window are placeholders for the planning features to come.

const ENTRY_FROM := Vector2(274, 61)
const ENTRY_TO := Vector2(274, 86)

@onready var door_open: Sprite2D = $DoorOpen
@onready var door: Interactable = $Interactables/Door


func _ready() -> void:
	door.interacted.connect(func(_by): _leave())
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
