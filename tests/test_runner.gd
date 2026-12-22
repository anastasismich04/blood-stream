extends Node
## Headless checks for the foundation. Run with run_tests.bat.
## Exits with code 0 if all pass, 1 if any fail.

var _fails := 0
var _passes := 0
var _script_errors := _ScriptErrorCounter.new()


## Counts real script errors (crashes, parse errors). Expected push_error()
## calls from failure-path tests are not counted.
class _ScriptErrorCounter extends Logger:
	var count := 0
	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
			_editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == Logger.ERROR_TYPE_SCRIPT:
			count += 1


const TIME_LIMIT := 60.0
var _elapsed := 0.0


## A crash inside a test stops that test's coroutine, so _ready never
## reaches quit(). Catch that here instead of hanging forever.
func _process(delta: float) -> void:
	_elapsed += delta
	if _script_errors.count > 0:
		printerr("\nABORT: script error during tests")
		get_tree().quit(1)
	elif _elapsed > TIME_LIMIT:
		printerr("\nABORT: tests took longer than %ds" % TIME_LIMIT)
		get_tree().quit(1)


func _ready() -> void:
	OS.add_logger(_script_errors)
	SaveManager.save_path = "user://test_save.json"
	InputManager.settings_path = "user://test_settings.cfg"
	_cleanup()

	_test_game_state()
	_test_save_load()
	_test_keybindings()
	_test_key_conflicts()
	_test_dialogue()
	await _test_menu_list()
	await _test_main_menu()
	await _test_settings_menu()
	await _test_scene_router()
	await _test_full_flow()

	_cleanup()
	check(_script_errors.count == 0, "no script errors during run (got %d)" % _script_errors.count)
	print("\n%d passed, %d failed" % [_passes, _fails])
	get_tree().quit(1 if _fails > 0 else 0)


func check(cond: bool, what: String) -> void:
	if cond:
		_passes += 1
		print("  ok   ", what)
	else:
		_fails += 1
		printerr("  FAIL ", what)


func _test_game_state() -> void:
	print("GameState")
	GameState.reset()
	check(GameState.mode == GameState.Mode.MENU, "reset puts mode in MENU")
	check(not GameState.can_move(), "cannot move in MENU")
	GameState.mode = GameState.Mode.EXPLORE
	check(GameState.can_move(), "can move in EXPLORE")
	GameState.set_flag("met_bartender")
	check(GameState.get_flag("met_bartender") == true, "flag set and read")
	check(GameState.get_flag("unknown", 7) == 7, "missing flag returns default")


func _test_save_load() -> void:
	print("SaveManager")
	check(not SaveManager.has_save(), "no save at start")
	check(SaveManager.get_save_info().is_empty(), "no save info at start")

	GameState.reset()
	GameState.set_flag("bounty_accepted")
	GameState.current_scene = "res://scenes/test.tscn"
	GameState.player_position = Vector2(42, 17)
	GameState.playtime_seconds = 123.5
	check(SaveManager.save_game(), "save succeeds")
	check(SaveManager.has_save(), "save file exists")
	check(SaveManager.save_game(), "second save overwrites existing file")

	GameState.reset()
	check(SaveManager.load_game(), "load succeeds")
	check(GameState.get_flag("bounty_accepted") == true, "flag survives save/load")
	check(GameState.current_scene == "res://scenes/test.tscn", "scene survives save/load")
	check(GameState.player_position == Vector2(42, 17), "position survives save/load")
	check(is_equal_approx(GameState.playtime_seconds, 123.5), "playtime survives save/load")
	check(float(SaveManager.get_save_info().get("playtime_seconds", 0)) == 123.5, "save info readable")

	var f := FileAccess.open(SaveManager.save_path, FileAccess.WRITE)
	f.store_string("{ not json")
	f.close()
	check(not SaveManager.load_game(), "corrupt save is rejected, not crashed on")

	SaveManager.delete_save()
	check(not SaveManager.has_save(), "delete removes save")


func _test_keybindings() -> void:
	print("InputManager")
	InputManager.reset_to_defaults()
	check(InputMap.has_action("move_up"), "actions registered")
	check(_has_key("move_up", KEY_W), "move_up defaults to W")
	check(_has_key("interact", KEY_E), "interact defaults to E")
	check(_has_key("dialogue_confirm", KEY_SPACE), "confirm defaults to Space")
	check(_has_key("pause", KEY_ESCAPE), "pause defaults to Esc")
	check(_has_key("dialogue_up", KEY_UP) and _has_key("dialogue_up", KEY_W), "dialogue up = Up and W")

	InputManager.set_key("interact", 0, KEY_F)
	check(_has_key("interact", KEY_F) and not _has_key("interact", KEY_E), "rebind applies to InputMap")

	InputManager._bindings = {}  # simulate fresh launch
	InputManager.load_bindings()
	check(_has_key("interact", KEY_F), "rebind survives restart")

	InputManager.reset_to_defaults()
	check(_has_key("interact", KEY_E), "reset restores defaults")

	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_W
	ev.pressed = true
	check(ev.is_action_pressed("move_up") and ev.is_action_pressed("dialogue_up"),
		"W press matches both move_up and dialogue_up (mode decides who acts)")


func _test_key_conflicts() -> void:
	print("InputManager conflicts")
	InputManager.reset_to_defaults()
	var r := InputManager.set_key("interact", 0, KEY_W)
	check(r.ok and r.swapped_with == "move_up", "W on interact swaps with move up")
	check(_has_key("move_up", KEY_E) and _has_key("interact", KEY_W), "keys swapped both ways")

	InputManager.reset_to_defaults()
	r = InputManager.set_key("dialogue_confirm", 0, KEY_E)
	check(r.ok and r.swapped_with == "", "confirm may share E with interact (never live together)")

	r = InputManager.set_key("interact", 0, KEY_ESCAPE)
	check(not r.ok and _has_key("interact", KEY_E), "Escape refused for non-pause actions")

	InputManager.reset_to_defaults()
	r = InputManager.set_key("move_up", 1, KEY_E)
	check(not r.ok, "secondary key can't steal another action's only key")

	check(InputManager.clear_key("dialogue_up", 1), "secondary key clears")
	check(InputManager.get_keys("dialogue_up") == [KEY_UP], "only primary left")
	check(not InputManager.clear_key("dialogue_up", 0), "primary can't be cleared")

	r = InputManager.set_key("move_up", 1, KEY_UP)
	check(r.ok and InputManager.get_keys("move_up") == [KEY_W, KEY_UP], "secondary key added")
	InputManager.reset_to_defaults()


func _key(keycode: int) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	ev.keycode = keycode
	ev.pressed = true
	return ev


func _press(keycode: int) -> void:
	get_viewport().push_input(_key(keycode))
	var up := _key(keycode)
	up.pressed = false
	get_viewport().push_input(up)


func _test_menu_list() -> void:
	print("MenuList")
	var m := MenuList.new()
	m.size = Vector2(320, 40)
	add_child(m)
	m.set_items([
		{ "text": "A", "enabled": false },
		{ "text": "B", "enabled": true },
		{ "text": "C", "enabled": true },
	])
	check(m.selected == 1, "starts on first enabled item")
	var hits: Array = []
	m.activated.connect(func(i): hits.append(i))
	_press(KEY_S)
	check(m.selected == 2, "S moves down")
	_press(KEY_DOWN)
	check(m.selected == 1, "wraps and skips disabled item")
	_press(KEY_UP)
	check(m.selected == 2, "Up wraps backwards past disabled item")
	_press(KEY_SPACE)
	check(hits == [2], "Space activates selected item")
	m.active = false
	_press(KEY_S)
	check(m.selected == 2, "inactive menu ignores keys")
	m.queue_free()
	await get_tree().process_frame


func _test_main_menu() -> void:
	print("Main menu")
	var scene: PackedScene = load(ScenePaths.MAIN_MENU)
	SaveManager.delete_save()
	var menu := scene.instantiate()
	add_child(menu)
	check(not menu._menu.is_item_enabled(0), "Continue disabled with no save")
	check(menu._menu.selected == 1, "Start New Game selected with no save")
	menu.queue_free()
	await get_tree().process_frame

	GameState.reset()
	GameState.playtime_seconds = 3725
	SaveManager.save_game()
	menu = scene.instantiate()
	add_child(menu)
	check(menu._menu.is_item_enabled(0), "Continue enabled with a save")
	check(menu._menu.selected == 0, "Continue selected with a save")
	check(menu._info.text.contains("1H 02M"), "save playtime shown")
	_press(KEY_S)
	_press(KEY_SPACE)
	check(menu._confirm_box.visible, "New Game with a save asks first")
	check(menu._confirm_menu.selected == 1, "prompt defaults to GO BACK")
	_press(KEY_ESCAPE)
	check(not menu._confirm_box.visible and menu._menu.active, "Escape closes prompt")
	menu.queue_free()
	SaveManager.delete_save()
	await get_tree().process_frame


func _test_settings_menu() -> void:
	print("Settings menu")
	InputManager.reset_to_defaults()
	var s: Control = load(ScenePaths.SETTINGS).instantiate()
	add_child(s)
	_press(KEY_ENTER)
	check(s._waiting, "Enter starts listening on Move up")
	_press(KEY_P)
	check(InputManager.get_keys("move_up") == [KEY_P], "pressed key becomes the binding")
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	_press(KEY_ESCAPE)
	check(not s._waiting and InputManager.get_keys("move_down") == [KEY_S], "Escape cancels listening")
	check(not s._leaving, "cancel doesn't leave the screen")
	_press(KEY_RIGHT)
	_press(KEY_ENTER)
	_press(KEY_DOWN)
	check(InputManager.get_keys("move_down") == [KEY_S, KEY_DOWN], "secondary key set")
	_press(KEY_DELETE)
	check(InputManager.get_keys("move_down") == [KEY_S], "Delete clears secondary")
	s.queue_free()
	InputManager.reset_to_defaults()
	await get_tree().process_frame


func _has_key(action: String, key: int) -> bool:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey and ev.physical_keycode == key:
			return true
	return false


func _test_dialogue() -> void:
	print("DialogueManager")
	GameState.reset()
	GameState.mode = GameState.Mode.EXPLORE
	var lines: Array = []
	var ended: Array = []
	var on_line := func(s, t, c): lines.append({ "speaker": s, "text": t, "choices": c })
	var on_end := func(id): ended.append(id)
	DialogueManager.line_shown.connect(on_line)
	DialogueManager.dialogue_ended.connect(on_end)

	check(DialogueManager.start("res://tests/fixtures/test_dialogue.json"), "dialogue starts")
	check(GameState.mode == GameState.Mode.DIALOGUE, "mode switches to DIALOGUE")
	check(not GameState.can_move(), "player cannot move during dialogue")
	check(lines.size() == 1 and lines[0].text == "Line one.", "first line shown")

	DialogueManager.advance()
	check(lines.size() == 2 and lines[1].choices.size() == 1, "locked choice is hidden")
	DialogueManager.advance()
	check(lines.size() == 2, "advance blocked while choice pending")
	DialogueManager.choose(1)
	check(lines.size() == 2, "hidden choice cannot be picked")
	DialogueManager.choose(0)
	check(GameState.get_flag("picked_first") == true, "choice sets flag")
	check(lines.size() == 3 and lines[2].text == "The end.", "choice leads to next node")
	check(GameState.get_flag("reached_end") == true, "node sets flag")

	DialogueManager.advance()
	check(ended == ["test_dialogue"], "dialogue ends")
	check(GameState.mode == GameState.Mode.EXPLORE, "mode restored after dialogue")

	GameState.set_flag("secret_known")
	lines.clear()
	DialogueManager.start("res://tests/fixtures/test_dialogue.json")
	DialogueManager.advance()
	check(lines[1].choices.size() == 2, "flag unlocks hidden choice")
	DialogueManager.choose(1)
	DialogueManager.advance()

	check(not DialogueManager.start("does_not_exist"), "missing file fails cleanly")
	check(GameState.mode == GameState.Mode.EXPLORE, "failed start leaves mode alone")

	DialogueManager.line_shown.disconnect(on_line)
	DialogueManager.dialogue_ended.disconnect(on_end)


func _test_scene_router() -> void:
	print("SceneRouter")
	SceneRouter.change_scene("res://nope.tscn")
	check(not SceneRouter.is_busy(), "bad path refused")
	# Real scene change replaces this runner, so only check fade timing here.
	# (No wall-clock check: the first frame after load carries a big delta.)
	await SceneRouter._fade_to(1.0, 0.1)
	var after_in := SceneRouter._fade.modulate.a
	await SceneRouter._fade_to(0.0, 0.1)
	check(is_equal_approx(after_in, 1.0), "fade reaches black")
	check(is_equal_approx(SceneRouter._fade.modulate.a, 0.0), "fade returns to clear")


## Real scene changes, driven by key presses like a player would.
func _test_full_flow() -> void:
	print("Full flow")
	# Hand "current scene" to a dummy so scene changes don't free this runner.
	var dummy := Node.new()
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy
	SaveManager.delete_save()

	await _go(ScenePaths.MAIN_MENU)
	check(_scene_name() == "MainMenu", "main menu loads")
	_press(KEY_SPACE)  # Start New Game is selected (no save)
	await _wait_router()
	check(_scene_name() == "Intro", "Start New Game opens intro")
	check(GameState.current_scene == ScenePaths.INTRO, "intro recorded in game state")
	_press(KEY_ESCAPE)
	await _wait_router()
	check(_scene_name() == "MainMenu", "Esc returns to menu")
	_press(KEY_S)
	_press(KEY_SPACE)  # Settings
	await _wait_router()
	check(_scene_name() == "SettingsMenu", "Settings opens")
	_press(KEY_ESCAPE)
	await _wait_router()
	check(_scene_name() == "MainMenu", "Esc leaves settings")

	GameState.reset()
	GameState.current_scene = ScenePaths.INTRO
	SaveManager.save_game()
	await _go(ScenePaths.MAIN_MENU)
	_press(KEY_SPACE)  # Continue is selected when a save exists
	await _wait_router()
	check(_scene_name() == "Intro", "Continue loads saved scene")
	SaveManager.delete_save()


func _go(path: String) -> void:
	SceneRouter.change_scene(path, 0.05)
	await _wait_router()


func _wait_router() -> void:
	await get_tree().process_frame
	while SceneRouter.is_busy():
		await get_tree().process_frame


func _scene_name() -> String:
	var s := get_tree().current_scene
	return str(s.name) if s else ""


func _cleanup() -> void:
	SaveManager.delete_save()
	if FileAccess.file_exists(InputManager.settings_path):
		DirAccess.remove_absolute(InputManager.settings_path)
