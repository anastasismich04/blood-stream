class_name Location
extends Node2D
## Base for every place Derrick can walk around in.
##  - registers itself as the scene to come back to on Continue
##  - stores Derrick's position when the game saves
##  - places him: at his saved position after loading, otherwise at the
##    Marker2D under "Spawns" named by GameState.spawn_point
##  - places wider than the screen get a camera that follows him
## Subclasses override _arrive() to run their own entry (cutscene or not).

const VIEW := Vector2(320, 180)

## Full size of the place in pixels. Wider/taller than VIEW = camera.
@export var room_size := Vector2(320, 180)
## Save after any conversation that changed something (money, notes, flags).
@export var save_after_talk := false

var player: Player
var camera: Camera2D


func _ready() -> void:
	player = $World/Derrick
	GameState.current_scene = scene_file_path
	SaveManager.about_to_save.connect(_store_position)
	DialogueManager.dialogue_ended.connect(_on_talk_ended)
	var spawn := GameState.spawn_point
	var from_save := GameState.player_position != Vector2.ZERO
	if from_save:
		player.global_position = GameState.player_position
	elif spawn != "" and has_node("Spawns/" + spawn):
		player.global_position = (get_node("Spawns/" + spawn) as Node2D).global_position
	# used up: later scene changes must not reuse them
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = ""
	if room_size.x > VIEW.x or room_size.y > VIEW.y:
		_make_camera()
	_arrive(from_save, spawn)


func _exit_tree() -> void:
	if SaveManager.about_to_save.is_connected(_store_position):
		SaveManager.about_to_save.disconnect(_store_position)
	if DialogueManager.dialogue_ended.is_connected(_on_talk_ended):
		DialogueManager.dialogue_ended.disconnect(_on_talk_ended)


func _on_talk_ended(_id: String) -> void:
	if save_after_talk and Investigation.dirty and GameState.mode == GameState.Mode.EXPLORE:
		SaveManager.save_game()


## Override. from_save: loaded from a save file. spawn: entry point name.
func _arrive(_from_save: bool, _spawn: String) -> void:
	GameState.mode = GameState.Mode.EXPLORE


## Go to another place, arriving at its spawn point `spawn`.
func leave_to(path: String, spawn: String, fade := SceneRouter.DEFAULT_FADE) -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = spawn
	SceneRouter.change_scene(path, fade)


## The thing the camera follows. Derrick, unless a cutscene says otherwise.
var follow: Node2D = null


func _make_camera() -> void:
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(room_size.x)
	camera.limit_bottom = int(room_size.y)
	add_child(camera)
	camera.make_current()
	_update_camera()


func _process(_delta: float) -> void:
	if camera:
		_update_camera()


func _update_camera() -> void:
	var target := follow if follow else player
	# whole pixels, so the art never shimmers while scrolling
	camera.global_position = target.global_position.round()


## walk_to, but never hang if something is in the way.
func walk(to: Vector2, max_seconds := 3.0) -> void:
	var done := [false]
	var finish := func(): done[0] = true
	player.arrived.connect(finish, CONNECT_ONE_SHOT)
	player.walk_to(to)
	var t := 0.0
	while not done[0] and t < max_seconds and is_inside_tree():
		await get_tree().process_frame
		t += get_process_delta_time()
	if not done[0]:
		if player.arrived.is_connected(finish):
			player.arrived.disconnect(finish)
		player.global_position = to
		player._target = null


## Wait, then say whether this place is still on screen (a skip or a
## scene change may have freed it in the meantime).
func pause(seconds: float) -> bool:
	await get_tree().create_timer(seconds).timeout
	return is_inside_tree()


## Play a conversation and wait for it to finish.
func talk(dialogue_id: String) -> void:
	DialogueManager.start(dialogue_id)
	if DialogueManager.is_active():
		await DialogueManager.dialogue_ended


## A cutscene picture without waiting for a line of dialogue (see
## PictureLayer). It goes away after the next conversation.
func picture(id: String, fade := PictureLayer.FADE) -> void:
	GameUI.pictures.show_picture(id, fade)


## The same, but it stays, through any number of conversations, until
## put_away() or the next scene.
func hold_picture(id: String, fade := PictureLayer.FADE) -> void:
	GameUI.pictures.keep = true
	picture(id, fade)


func put_away(seconds := PictureLayer.FADE) -> void:
	GameUI.pictures.keep = false
	picture("", seconds)
	await pause(seconds)


func _store_position() -> void:
	GameState.player_position = player.global_position
