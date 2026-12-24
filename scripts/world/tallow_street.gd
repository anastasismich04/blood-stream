extends Location
## The first street Derrick can really explore: shops, a square, people
## with opinions, and the Mute Bell at the far end.

@onready var bar_door: Interactable = $Interactables/BarDoor
@onready var overhear: TriggerZone = $Triggers/Overhear


func _ready() -> void:
	bar_door.interacted.connect(func(_by): _use_bar_door())
	if GameState.get_flag("at_funeral"):
		overhear.queue_free()  # the two he'd overhear are on the steps
	else:
		overhear.triggered.connect(func(): DialogueManager.start("tallow_overheard"))
	DialogueManager.dialogue_ended.connect(_on_talked)
	super()


func _exit_tree() -> void:
	DialogueManager.dialogue_ended.disconnect(_on_talked)
	super()


## The Inspector goes on ahead, to the steps.
func _on_talked(id: String) -> void:
	if id == "tallow_vera" and GameState.get_flag("vera_waiting"):
		$World/Vera.depart()


func _arrive(_from_save: bool, _spawn: String) -> void:
	GameState.mode = GameState.Mode.EXPLORE
	if not GameState.get_flag("tallow_seen"):
		_think("tallow_arrive")
	elif GameState.get_flag("lead_rook") and not GameState.get_flag("lead_walk"):
		_think("tallow_after_lead")
	elif GameState.get_flag("chair_woke") and not GameState.get_flag("respect_seen"):
		_think("tallow_respect")


func _use_bar_door() -> void:
	if GameState.get_flag("at_funeral"):
		DialogueManager.start("bar_closed")
	else:
		leave_by($BellDoor, ScenePaths.BAR, "door")


func _think(dialogue_id: String) -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	if not await pause(0.8):
		return
	await talk(dialogue_id)
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()
