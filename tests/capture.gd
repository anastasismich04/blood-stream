extends Node
## Dev tool: drives the office and saves screenshots of each state.
## Run (windowed, not headless):
##   godot --path . res://tests/capture.tscn -- <output_dir>

var _out := "user://captures"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	DirAccess.make_dir_recursive_absolute(_out)
	get_tree().create_timer(60.0).timeout.connect(func(): get_tree().quit(1))  # never hang
	await get_tree().process_frame  # root is busy during _ready
	SaveManager.save_path = "user://capture_save.json"
	InputManager.settings_path = "user://capture_settings.cfg"  # never touch the real settings
	InputManager.reset_to_defaults()
	GameState.reset()

	await _load(ScenePaths.MAIN_MENU)
	await _wait(0.5)
	await _shot("00a_main_menu")
	await _load(ScenePaths.SETTINGS)
	await _wait(0.3)
	await _shot("00b_settings")
	await _load(ScenePaths.MONOLOGUE_BROKE)
	await _wait(2.0)
	_key(KEY_SPACE)
	await _wait(2.6)
	await _shot("00c_monologue")
	DialogueManager.stop()
	await _wait(0.2)
	GameState.reset()

	# Entry cutscene, first line of dialogue.
	await _load(ScenePaths.OFFICE)
	await _wait(3.2)
	await _shot("01_office_arrive")
	while DialogueManager.is_active():
		DialogueManager.advance()
		await _wait(0.05)
	await _wait(0.3)

	# Walk to the desk front, facing up.
	var office := get_tree().current_scene
	var player: Player = office.player
	player.global_position = Vector2(152, 104)
	player.face(Vector2.UP)
	await _wait(0.4)
	await _shot("02_office_explore_prompt")

	office.desk_spot.interact(player)
	await _wait(0.6)
	await _shot("03_contract")
	_key(KEY_S)
	_key(KEY_S)
	_key(KEY_S)
	_key(KEY_S)
	await _wait(0.2)
	await _shot("04_contract_scrolled")
	_key(KEY_ESCAPE)
	await _wait(1.6)
	await _shot("05_reaction")
	while DialogueManager.is_active():
		DialogueManager.advance()
		await _wait(0.05)
	await _wait(0.4)
	await _shot("06_toast")
	_key(KEY_I)
	await _wait(0.3)
	await _shot("07_inventory")
	_key(KEY_ESCAPE)
	await _wait(0.2)
	_key(KEY_ESCAPE)
	await _wait(0.3)
	await _shot("08_pause")
	_key(KEY_ESCAPE)
	await _wait(0.2)

	# Gear up: revolver from the desk drawer, papers from the coat.
	office.desk_spot.interact(player)
	await _wait(0.4)
	await _shot("09_drawer")
	while DialogueManager.is_active():
		DialogueManager.advance()
		await _wait(0.05)
	await _wait(0.4)
	await _shot("10_revolver_toast")
	office.coat_spot.interact(player)
	while DialogueManager.is_active():
		DialogueManager.advance()
		await _wait(0.05)
	await _wait(0.3)
	GameUI.open_inventory()
	await _wait(0.2)
	GameUI.inventory_screen._list.select(1)
	await _wait(0.1)
	await _shot("11_inventory_revolver")
	_key(KEY_SPACE)
	await _wait(0.1)
	GameUI.inventory_screen._list.select(2)
	_key(KEY_SPACE)
	await _wait(0.5)
	await _shot("12_papers")
	GameUI.close_all()
	await _wait(0.2)
	office.door_spot.interact(player)
	await _wait(0.4)
	await _shot("13_door_ready")
	while DialogueManager.is_active():
		DialogueManager.advance()
		await _wait(0.05)
	await _wait(0.8)
	await _shot("14_walking_out")
	while get_tree().current_scene == null or get_tree().current_scene.name != "Street" or SceneRouter.is_busy():
		await get_tree().process_frame
	await _wait(0.5)
	await _shot("15_out_on_the_street")

	DirAccess.remove_absolute(SaveManager.save_path)
	DirAccess.remove_absolute(InputManager.settings_path)
	print("captures in ", ProjectSettings.globalize_path(_out))
	get_tree().quit()


func _load(path: String) -> void:
	var old := get_tree().current_scene
	if old and old != self:
		old.queue_free()
	var dummy := Node.new()
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy
	SceneRouter.change_scene(path, 0.05)
	await get_tree().process_frame
	while SceneRouter.is_busy():
		await get_tree().process_frame


func _key(code: int) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = code
		ev.keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev)


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(name + ".png"))
