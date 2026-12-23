class_name Interior
extends Location
## A room with one door: he walks in through it, says something the first
## time, and leaves by it. The Mute Bell and the Appointments Office are
## both just this; everything else in them is people and dialogue.

@export_file("*.tscn") var exit_to := ""
@export var exit_spawn := ""
## Played the first time he walks in; the conversation sets seen_flag.
@export var first_dialogue := ""
@export var seen_flag := ""
@export var entry_from := Vector2(38, 61)
@export var entry_to := Vector2(38, 88)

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
	player.global_position = entry_from
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(0.4):
		return
	await walk(entry_to, 1.5)
	door_open.visible = false
	if first_dialogue != "" and not GameState.get_flag(seen_flag):
		if not await pause(0.4):
			return
		await talk(first_dialogue)
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _leave() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	door_open.visible = true
	AudioManager.sfx("door")
	player.face(Vector2.UP)
	await walk(entry_from, 1.5)
	if is_inside_tree():
		player.visible = false
		leave_to(exit_to, exit_spawn)
