extends Control
## Black screen + an inner monologue in the dialogue box, then the next
## scene. The player presses confirm to move through the lines.

@export var dialogue_id := ""
@export_file("*.tscn") var next_scene := ""
@export var fade_out := 1.0

@onready var _skip: CutsceneSkip = $Skip

var _done := false


func _ready() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	_skip.skipped.connect(_finish)
	await get_tree().create_timer(0.8).timeout  # a breath of black first
	if _done or not is_inside_tree():
		return
	DialogueManager.start(dialogue_id)
	await DialogueManager.dialogue_ended
	_finish()


func _finish() -> void:
	if _done or not is_inside_tree():
		return
	_done = true
	DialogueManager.stop()
	SceneRouter.change_scene(next_scene, fade_out)
