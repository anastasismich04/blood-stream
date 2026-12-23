extends Control
## The last scene of a playthrough. Endings.current() says which one, and
## data/story/endings.json what happens in it, act by act:
##   { "music": "fall" }      a track; "" is silence
##   { "picture": "name" }    a cutscene picture, before anybody speaks
##   { "talk": "end_..." }    a conversation; its lines change the pictures
##   { "shot": true }         a shot, and the dark after it
##   { "wait": 1.5 }
## Then the card and the credits (EndCard), an "encore" if there is one (more
## acts), and the main menu.
##
## His last answer stands: it saves here, so leaving halfway and coming back
## plays the same ending. Once it's over the save is gone, and another ending
## means another playthrough.

@onready var front: CanvasLayer = $Front
@onready var card: EndCard = $Front/Card

var ending: Dictionary = {}

var _skipped := false


func _ready() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	ending = Endings.current()
	GameState.current_scene = scene_file_path
	SaveManager.save_game()
	GameUI.pictures.keep = true  # until this scene is over
	if not await _wait(1.0):
		return
	await _play(ending.get("acts", []))
	if not is_inside_tree():
		return
	Endings.mark(ending.id)
	SaveManager.delete_save()
	GameUI.pictures.show_picture("black", 1.6)
	if not await _wait(2.0):
		return
	card.show_ending(ending.title, Endings.found().size(), Endings.all().size())
	await card.finished
	if ending.has("encore") and is_inside_tree():
		await _play(ending.encore)
	if is_inside_tree():
		GameState.mode = GameState.Mode.MENU
		SceneRouter.change_scene(ScenePaths.MAIN_MENU, 1.6)


## Holding confirm skips the rest of the acts, never the card.
func _play(acts: Array) -> void:
	var skip := CutsceneSkip.new()
	front.add_child(skip)
	skip.skipped.connect(_skip)
	for act: Dictionary in acts:
		if act.has("music"):
			AudioManager.play_music(act.music, 2.0)
		if act.has("picture"):
			GameUI.pictures.show_picture(act.picture, 1.4)
		if act.has("shot"):
			AudioManager.sfx("shot")
			GameUI.pictures.show_picture("black", 0.0)
			GameUI.pictures.flash()
		if act.has("talk"):
			DialogueManager.start(act.talk)
			if DialogueManager.is_active():
				await DialogueManager.dialogue_ended
		if act.has("wait"):
			await _wait(act.wait)
		if _skipped or not is_inside_tree():
			break
	if is_instance_valid(skip):
		skip.queue_free()
	_skipped = false


func _skip() -> void:
	_skipped = true
	DialogueManager.stop()


## True while this scene is still up.
func _wait(seconds: float) -> bool:
	var t := 0.0
	while t < seconds and not _skipped and is_inside_tree():
		await get_tree().process_frame
		t += get_process_delta_time()
	return is_inside_tree()
