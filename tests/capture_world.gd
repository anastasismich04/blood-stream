extends Node
## Dev tool: screenshots of everything after the office (street, road,
## City, motel). Run windowed, not headless:
##   godot --path . res://tests/capture_world.tscn -- <output_dir>

var _out := "user://captures"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	DirAccess.make_dir_recursive_absolute(_out)
	get_tree().create_timer(90.0).timeout.connect(func(): get_tree().quit(1))  # never hang
	await get_tree().process_frame
	SaveManager.save_path = "user://capture_save_%s_%d.json" % [name, OS.get_process_id()]
	InputManager.settings_path = "user://capture_settings_%s_%d.cfg" % [name, OS.get_process_id()]  # never touch the real settings
	Endings.found_path = "user://capture_endings_%s_%d.json" % [name, OS.get_process_id()]
	InputManager.reset_to_defaults()
	GameState.reset()
	for id in ["contract_harlequin", "golden_revolver", "fake_id"]:
		Inventory.add(id)

	await _shots()

	DirAccess.remove_absolute(SaveManager.save_path)
	DirAccess.remove_absolute(InputManager.settings_path)
	if FileAccess.file_exists(Endings.found_path):
		DirAccess.remove_absolute(Endings.found_path)
	get_tree().quit()


func _shots() -> void:
	GameState.spawn_point = "office_door"
	await _load(ScenePaths.STREET)
	await _wait(1.6)
	await _shot("20_street_step_out")
	_skip_talk()
	await _wait(0.3)
	var street := get_tree().current_scene
	street.player.global_position = Vector2(214, 100)  # into the overhear zone
	await _wait(0.4)
	await _wait(1.2)
	await _shot("21_street_overheard")
	for i in 14:
		DialogueManager.advance()
	await _wait(1.0)
	await _shot("22_street_derrick_reacts")
	_skip_talk()
	street.player.global_position = Vector2(400, 116)
	street.player.face(Vector2.DOWN)
	await _wait(0.4)
	await _shot("23_street_car")

	await _load(ScenePaths.JOURNEY)
	var j := get_tree().current_scene
	await _wait(1.0)
	await _shot("24_road_start")
	j._t = 16.0
	await _wait(0.4)
	DialogueManager.stop()
	await _wait(0.3)
	await _shot("25_road_middle")
	j._t = 31.0
	await _wait(0.4)
	await _shot("26_road_city")

	GameState.spawn_point = "arrival"
	await _load(ScenePaths.CITY_MOTEL)
	await _wait(2.0)
	await _shot("27_city_car_arriving")
	await _wait(4.5)
	await _shot("28_city_arrival_talk")
	_skip_talk()
	await _wait(0.3)
	var city := get_tree().current_scene
	city.player.global_position = Vector2(90, 90)
	await _wait(0.5)
	await _shot("29_city_left")
	city.player.global_position = Vector2(400, 100)
	await _wait(0.5)
	await _shot("30_city_right")

	GameState.spawn_point = "door"
	await _load(ScenePaths.MOTEL_ROOM)
	await _wait(2.0)
	await _shot("31_motel_arrive")
	_skip_talk()
	await _wait(0.5)
	await _shot("32_motel_room")


func _skip_talk() -> void:
	var guard := 0
	while DialogueManager.is_active() and guard < 60:
		DialogueManager.advance()
		guard += 1


func _load(path: String) -> void:
	_hand_over()
	SceneRouter.change_scene(path, 0.05)
	await get_tree().process_frame
	while SceneRouter.is_busy() or (get_tree().current_scene is Location and get_tree().current_scene.entering):
		await get_tree().process_frame


## So a scene change doesn't free this runner.
func _hand_over() -> void:
	var old := get_tree().current_scene
	if old and old != self:
		old.queue_free()
	var dummy := Node.new()
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(name + ".png"))
