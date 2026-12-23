extends Location
## Outside Derrick's office. He steps out of the building, walks past the
## neighbours (whose conversation he overhears whether he likes it or not)
## and drives off to the City from his parked car.

const STEP_OUT := Vector2(87, 80)
const CAR_DOOR := Vector2(408, 118)

@onready var door_open: Sprite2D = $DoorOpen
@onready var overhear: TriggerZone = $Triggers/Overhear
@onready var car_door: Interactable = $Interactables/CarDoor
@onready var office_door: Interactable = $Interactables/OfficeDoor


func _ready() -> void:
	overhear.triggered.connect(_on_overhear)
	car_door.interacted.connect(_on_car)
	office_door.interacted.connect(func(_by): leave_to(ScenePaths.OFFICE, "street"))
	super()


func _arrive(_from_save: bool, spawn: String) -> void:
	if spawn == "office_door":
		_step_out()
	else:
		GameState.mode = GameState.Mode.EXPLORE


## Out of the building door onto the pavement.
func _step_out() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(0.6):
		return
	await walk(STEP_OUT, 1.5)
	door_open.visible = false
	if not GameState.get_flag("street_entered"):
		if not await pause(0.4):
			return
		await talk("street_exit")
		GameState.set_flag("street_entered")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


## Walking past the neighbours: they talk, he listens, he doesn't care.
func _on_overhear() -> void:
	player.face(Vector2.RIGHT)
	await talk("street_overheard")
	GameState.set_flag("overheard_deaths")
	SaveManager.save_game()


func _on_car(_by: Node) -> void:
	await talk("street_car_before")
	if not is_inside_tree():
		return
	GameState.mode = GameState.Mode.CUTSCENE
	await walk(CAR_DOOR, 1.5)
	player.face(Vector2.DOWN)
	if not await pause(0.3):
		return
	player.visible = false  # in the car
	if not await pause(0.6):
		return
	GameState.set_flag("left_for_city")
	leave_to(ScenePaths.JOURNEY, "arrival", 1.4)
