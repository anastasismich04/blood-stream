class_name Location
extends Node2D
## Base for every place Derrick can walk around in.
##  - registers itself as the scene to come back to on Continue
##  - stores Derrick's position when the game saves
##  - places him: at his saved position after loading, otherwise at the
##    Marker2D under "Spawns" named by GameState.spawn_point
##  - walks him in: off the street he came from, or out of the Doorway
##    that belongs to that spawn point
##  - places wider than the screen get a camera that follows him
## Subclasses override _arrive() to run their own entry (cutscene or not).

const VIEW := Vector2(320, 180)
## Somebody standing in an unlit doorway.
const DARK := Color(0.16, 0.14, 0.18)

## Full size of the place in pixels. Wider/taller than VIEW = camera.
@export var room_size := Vector2(320, 180)
## Save after any conversation that changed something (money, notes, flags).
@export var save_after_talk := false

var player: Player
var camera: Camera2D
## Still walking in from wherever he was; _arrive() comes after.
var entering := false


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
	var height := GameState.crossing_y
	GameState.crossing_y = NAN
	if room_size.x > VIEW.x or room_size.y > VIEW.y:
		_make_camera()
	if not from_save and has_node("Spawns/" + spawn):
		var way_in := _doorway(spawn)
		entering = way_in != null or not is_nan(height)
		if way_in:
			await come_through(way_in, player.global_position)
		elif entering:
			await _walk_on(height)
		if not is_inside_tree():
			return
		entering = false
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


## Off the edge of the street, still walking when the screen goes dark.
func walk_off(path: String, spawn: String, way: float) -> void:
	GameState.crossing_y = player.global_position.y
	player.through_walls = true
	player.walk_to(player.global_position + Vector2(way * 60.0, 0))
	leave_to(path, spawn)


## And into the next one, from the same side and at the same height.
func _walk_on(height: float) -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	var floor_area: Rect2 = $Bounds.walk_rect
	var to := Vector2(player.global_position.x, clampf(height, floor_area.position.y + 5.0, floor_area.end.y - 1.0))
	player.global_position = Vector2(-10.0 if to.x < room_size.x / 2.0 else room_size.x + 10.0, to.y)
	player.through_walls = true
	await walk(to, 1.5)
	player.through_walls = false


func _doorway(spawn: String) -> Doorway:
	for n in get_children():
		if n is Doorway and n.spawn != "" and n.spawn == spawn:
			return n
	return null


## Out: the door opens, he goes through it into the dark, and it shuts
## behind him while the screen fades.
func leave_by(way: Doorway, path: String, spawn: String, fade := SceneRouter.DEFAULT_FADE) -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	var sill := way.sill()
	player.through_walls = true
	if way.is_open:
		await walk(sill + Vector2(0, 8), 1.5)
	else:
		way.swing(true)
		await walk(Vector2(sill.x, clampf(player.global_position.y, sill.y + 4.0, sill.y + 14.0)), 0.6)
		player.face(Vector2.UP)
		while is_inside_tree() and way.openness < 1.0:
			await get_tree().process_frame
	if not is_inside_tree():
		return
	create_tween().tween_property(player, "modulate", DARK, 0.25)
	await walk(sill, 1.5)
	if not is_inside_tree():
		return
	player.visible = false
	way.swing(false, false)
	leave_to(path, spawn, fade)


## In: the same thing from the other side. `shut`: false to hold it open
## for whoever is behind him.
func come_through(way: Doorway, to: Vector2, wait := 0.35, shut := true) -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.visible = false
	player.global_position = way.sill()
	player.face(Vector2.DOWN)
	if not await pause(wait):
		return
	await way.swing(true)
	if not is_inside_tree():
		return
	player.modulate = DARK
	player.visible = true
	player.through_walls = true
	create_tween().tween_property(player, "modulate", Color.WHITE, 0.3)
	await walk(to, 1.5)
	if not is_inside_tree():
		return
	player.through_walls = false
	if shut:
		way.swing(false, false)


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
