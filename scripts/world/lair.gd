class_name Lair
extends Location
## Behind the oak door. He can look around freely; once he has seen both
## desks and the floor (LOOKS) somebody comes, and the rest is a scene.
## The words are in data/dialogue/lair_*.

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

@onready var stairs: Interactable = $Interactables/Stairs
@onready var hatch_open: Sprite2D = $HatchOpen
@onready var line_long: Sprite2D = $BloodLong
@onready var line_short: Sprite2D = $BloodShort


func _arrive(from_save: bool, _spawn: String) -> void:
	if _seen_all():  # saved in the middle of it: from the footsteps again
		_meeting()
		return
	GameState.mode = GameState.Mode.CUTSCENE
	if not from_save:
		player.global_position = STAIRS
		player.face(Vector2.DOWN)
		if not await pause(0.6):
			return
		await walk(LANDING, 1.5)
	if not GameState.get_flag("lair_seen"):
		await talk("lair_arrive")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()


func _seen_all() -> bool:
	return LOOKS.all(func(f): return GameState.get_flag(f) == true)


func _on_talk_ended(id: String) -> void:
	super(id)
	if GameState.mode == GameState.Mode.EXPLORE and _seen_all():
		GameState.mode = GameState.Mode.CUTSCENE
		_meeting()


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
