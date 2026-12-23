extends Location
## First look at the City: Derrick's car pulls up outside the motel, he
## gets out, takes it in, and can walk the block before going inside.
## Later, somebody is waiting for him in that car (cough_car).
## From the second night on, Ansel Rook can be waited for by the columns.
## On Friday the Inspector is on the steps, and the doors lead to her first;
## the evening after, they lead nowhere without her.
## Then somebody waits on the step with a lamp (rook_lamp, until rook_scene).
## Words: data/dialogue/step_*.

const PARK := Vector2(214, 150)       # the car's resting place
const CAR_DOOR := Vector2(200, 120)   # where Derrick stands when he gets out
const INSIDE_CAR := preload("res://assets/ui/closeups/car_inside.png")
const BESIDE := Vector2(334, 90)      # next to whoever is on the step
const PAGE := preload("res://assets/ui/closeups/diary_winter.png")
const REACH := preload("res://assets/ui/closeups/rook_hand.png")
const MILL := preload("res://assets/ui/closeups/mill_hand.png")
const HAND_OUT := preload("res://assets/sprites/characters/npc_rook_hand.png")
const ON_HIS_FEET := preload("res://assets/sprites/characters/npc_rook_up.png")
const STILL := preload("res://assets/sprites/characters/npc_rook_still.png")

@onready var car: Node2D = $World/Car
@onready var entrance: Interactable = $Interactables/MotelEntrance
@onready var rook: NPC = $World/Rook
@onready var front_doors: Interactable = $Interactables/FrontDoors
@onready var waiting: NPC = $World/RookWaits
@onready var step_lamp: Sprite2D = $World/StepLamp
@onready var step_light: PointLight2D = $StepLight


func _ready() -> void:
	entrance.interacted.connect(func(_by): leave_to(ScenePaths.MOTEL_ROOM, "door"))
	DialogueManager.dialogue_ended.connect(_on_talked)
	if waiting.is_here():
		waiting.interactable.interacted.connect(func(_by): _on_the_step())
	var lit: bool = [waiting, $World/RookStill, $World/RookReads].any(func(who): return who.is_here())
	_light_step(lit)
	if rook.is_here() or lit or $World/RookAgain.is_here():
		$World/Resident.queue_free()  # nobody else walks this stretch now
	if $World/RookStill.is_here():
		$World/RookStill.frames = 1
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
	elif waiting.is_here() and not GameState.get_flag("step_seen"):
		_light_on_the_step()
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


func _light_step(on: bool) -> void:
	step_lamp.visible = on
	step_light.visible = on


func _light_on_the_step() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	if not await pause(0.8):
		return
	await talk("city_step")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## Nothing is saved until it is over, whichever way it goes.
func _on_the_step() -> void:
	if GameState.get_flag("rook_scene"):
		return
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	waiting.interactable.enabled = false
	waiting.collision_layer = 0
	await walk(BESIDE, 2.5)
	player.face(Vector2.RIGHT)
	if not await pause(0.5):
		return
	await talk("step_bottle")
	if not await pause(0.3):
		return
	AudioManager.sfx("paper")
	var page := closeup(PAGE)
	if not await pause(1.0):
		return
	await talk("step_page")
	await _put_away(page)
	if not is_inside_tree():
		return
	await talk("step_reads")
	if not is_inside_tree():
		return
	waiting.sheet = HAND_OUT
	if not await pause(1.0):
		return
	AudioManager.play_music("fall", 1.0)
	var hand := closeup(REACH, 1.0)
	if not await pause(1.4):
		return
	await _somebody_else(hand)
	if not await pause(0.5):
		return
	await talk("step_hand")
	if not is_inside_tree():
		return
	if GameState.get_flag("rook_shot"):
		await _without_a_bell(hand)
	else:
		await _all_of_it(hand)
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


## The same hand, for a moment, on another day.
func _somebody_else(picture: CanvasLayer) -> void:
	var rect: TextureRect = picture.get_child(0)
	for seconds in [0.1, 0.34]:
		rect.texture = MILL
		if not await pause(seconds):
			return
		rect.texture = REACH
		if not await pause(0.18):
			return


## In the dark, like the last time. He is back on his step when it lifts.
func _without_a_bell(hand: CanvasLayer) -> void:
	AudioManager.play_music("", 0.3)
	AudioManager.sfx("shot")
	var cover := CanvasLayer.new()
	cover.layer = 5
	var dark := ColorRect.new()
	dark.size = VIEW
	dark.color = Color("f4e8c8")
	cover.add_child(dark)
	add_child(cover)
	if not await pause(0.07):
		return
	dark.color = Color.BLACK
	hand.queue_free()
	waiting.sheet = STILL
	waiting.frames = 1
	if not await pause(2.6):
		return
	await talk("step_shot")
	await _put_away(cover, 1.6)
	if not await pause(1.0):
		return
	await talk("step_book")
	if is_inside_tree():
		waiting.interactable.dialogue_id = "step_still"
		waiting.interactable.prompt = "Look"
		waiting.interactable.enabled = true


func _all_of_it(hand: CanvasLayer) -> void:
	await talk("step_let_go")
	if not is_inside_tree():
		return
	waiting.sheet = ON_HIS_FEET
	await _put_away(hand)
	await talk("step_spared")
	if not is_inside_tree():
		return
	var mill := closeup(MILL, 1.2)
	if not await pause(1.4):
		return
	await talk("step_mill")
	await _put_away(mill, 1.4)
	AudioManager.play_music("", 2.5)
	if not await pause(0.6):
		return
	await talk("step_pen")
	if not is_inside_tree():
		return
	var tw := create_tween()  # off up the road, with the light
	tw.tween_method(_carry_lamp, waiting.global_position, Vector2(456, 98), 3.6)
	await tw.finished
	waiting.depart()
	_light_step(false)
	if not await pause(1.0):
		return
	await talk("step_gone")


func _carry_lamp(at: Vector2) -> void:
	waiting.global_position = at.round()
	step_lamp.global_position = at.round() + Vector2(9, -7)
	step_light.global_position = at.round() + Vector2(9, -16)


func _put_away(picture: CanvasLayer, seconds := 0.7) -> void:
	var tw := create_tween()
	tw.tween_property(picture.get_child(0), "modulate:a", 0.0, seconds)
	await tw.finished
	picture.queue_free()
