extends Location
## First look at the City: Derrick's car pulls up outside the motel, he
## gets out, takes it in, and can walk the block before going inside.
## Later, somebody is waiting for him in that car (cough_car).
## From the second night on, Ansel Rook can be waited for by the columns.
## On Friday the Inspector is on the steps, and the doors lead to her first;
## the evening after, they lead nowhere without her.

const PARK := Vector2(214, 150)       # the car's resting place
const CAR_DOOR := Vector2(200, 120)   # where Derrick stands when he gets out
const INSIDE_CAR := preload("res://assets/ui/closeups/car_inside.png")

@onready var car: Node2D = $World/Car
@onready var entrance: Interactable = $Interactables/MotelEntrance
@onready var rook: NPC = $World/Rook
@onready var front_doors: Interactable = $Interactables/FrontDoors


func _ready() -> void:
	entrance.interacted.connect(func(_by): leave_to(ScenePaths.MOTEL_ROOM, "door"))
	DialogueManager.dialogue_ended.connect(_on_talked)
	if rook.is_here():
		$World/Resident.queue_free()  # nobody else walks this stretch now
	if _she_comes_first():
		front_doors.dialogue_id = "vera_steps"
	super()


func _she_comes_first() -> bool:
	if not GameState.get_flag("vera_on_steps"):
		return false
	return not GameState.get_flag("vera_friday") or GameState.get_flag("vera_set") == true


func _arrive(_from_save: bool, spawn: String) -> void:
	if spawn == "arrival":
		_arrival()
	elif spawn == "columns":
		_rook_comes_out()
	else:
		GameState.mode = GameState.Mode.EXPLORE


func _exit_tree() -> void:
	DialogueManager.dialogue_ended.disconnect(_on_talked)
	super()


func _on_talked(id: String) -> void:
	if id == "city_columns" and GameState.get_flag("wait_rook") == true:
		GameState.flags.erase("wait_rook")
		GameState.set_flag("nightly_rook_here")
		leave_to(ScenePaths.CITY_MOTEL, "columns", 1.2)  # hours go by
	elif id == "city_front_doors" and GameState.get_flag("enter_office") == true:
		GameState.flags.erase("enter_office")
		leave_to(ScenePaths.APPOINTMENTS, "door")
	elif id == "vera_steps" and GameState.get_flag("vera_go") == true:
		GameState.flags.erase("vera_go")
		if GameState.get_flag("vera_stand"):
			leave_to(ScenePaths.APPOINTMENTS, "stand", 1.2)
		else:
			leave_to(ScenePaths.LAIR, "", 1.4)
	elif id == "vera_steps" and not _she_comes_first():
		front_doors.dialogue_id = "city_front_doors"
	elif id == "city_car" and GameState.get_flag("car_get_in") == true:
		GameState.flags.erase("car_get_in")
		_car_meeting()
	elif id == "rook" and GameState.get_flag("nightly_rook_gone") == true:
		rook.depart()


func _rook_comes_out() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.face(Vector2.RIGHT)
	if not await pause(1.4):
		return
	await talk("rook")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _car_meeting() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.sfx("door")
	player.visible = false
	var inside := closeup(INSIDE_CAR)
	if not await pause(1.4):
		return
	await talk("cough_car")
	if not is_inside_tree():
		return
	AudioManager.sfx("door")
	var tw := create_tween()
	tw.tween_property(inside.get_child(0), "modulate:a", 0.0, 1.0)
	await tw.finished
	inside.queue_free()
	player.visible = true
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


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
