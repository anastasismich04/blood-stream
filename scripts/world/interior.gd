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
@export var entry_to := Vector2(38, 88)

@onready var doorway: Doorway = $Doorway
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
	await come_through(doorway, entry_to)
	if not is_inside_tree():
		return
	if first_dialogue != "" and not GameState.get_flag(seen_flag):
		if not await pause(0.4):
			return
		await talk(first_dialogue)
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _leave() -> void:
	leave_by(doorway, exit_to, exit_spawn)
