extends Location
## First look at the City: Derrick's car pulls up outside the motel, he
## gets out, takes it in, and can walk the block before going inside.

const PARK := Vector2(214, 150)       # the car's resting place
const CAR_DOOR := Vector2(200, 120)   # where Derrick stands when he gets out

@onready var car: Node2D = $World/Car
@onready var entrance: Interactable = $Interactables/MotelEntrance


func _ready() -> void:
	entrance.interacted.connect(func(_by): leave_to(ScenePaths.MOTEL_ROOM, "door"))
	super()


func _arrive(_from_save: bool, spawn: String) -> void:
	if spawn == "arrival":
		_arrival()
	else:
		GameState.mode = GameState.Mode.EXPLORE


func _arrival() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.visible = false
	follow = car
	car.position = PARK + Vector2(-240, 0)
	_update_camera()
	var tw := create_tween()
	tw.tween_property(car, "position", PARK, 4.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not await pause(0.8):
		return
	player.global_position = CAR_DOOR
	player.face(Vector2.UP)
	player.visible = true
	follow = null
	if not await pause(0.6):
		return
	await talk("city_arrive")
	GameState.set_flag("city_arrived")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()
