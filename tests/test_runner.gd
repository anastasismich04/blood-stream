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


const TIME_LIMIT := 150.0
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
	_test_dialogue_branches()
	_test_inventory()
	await _test_menu_list()
	await _test_main_menu()
	await _test_settings_menu()
	_test_text_size()
	await _test_mouse()
	await _test_scene_router()
	await _test_full_flow()
	await _test_opening()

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
	check(menu._menu._items.size() == 4 and menu._menu._items[3].text == "QUIT" and menu._menu.is_item_enabled(3),
		"Quit is on the main menu")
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


func _test_text_size() -> void:
	print("Text size")
	DisplayManager.load_settings()
	check(DisplayManager.text_size == "MEDIUM" and Fonts.body_size == 12, "text size defaults to MEDIUM (12)")
	var heights := {}
	for k in ["SMALL", "MEDIUM", "LARGE"]:
		DisplayManager.set_text_size(k)
		GameUI.dialogue_box._layout()
		heights[k] = GameUI.dialogue_box.box.size.y
		check(GameUI.dialogue_box.box.end.y <= 180 and GameUI.dialogue_box.box.position.y > 90,
			"%s box sits at the bottom, under half the screen" % k)
	check(heights.SMALL < heights.MEDIUM and heights.MEDIUM < heights.LARGE, "box shrinks with smaller text %s" % str(heights))
	check(heights.MEDIUM <= 36, "medium box is short (%d px of 180)" % heights.MEDIUM)
	DisplayManager.set_text_size("SMALL")
	DisplayManager.text_size = "LARGE"
	DisplayManager.load_settings()
	check(DisplayManager.text_size == "SMALL" and Fonts.body_size == 10, "text size is saved and reloaded")
	var cfg := ConfigFile.new()
	cfg.load(InputManager.settings_path)
	cfg.set_value("video", "text_size", "HUGE")
	cfg.save(InputManager.settings_path)
	DisplayManager.load_settings()
	check(DisplayManager.text_size == "MEDIUM", "unknown text size falls back to MEDIUM")
	DisplayManager.set_text_size("MEDIUM")
	GameUI.dialogue_box._layout()


func _mouse_move(pos: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = pos
	m.global_position = pos
	get_viewport().push_input(m, true)


func _click(pos: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	var b := InputEventMouseButton.new()
	b.position = pos
	b.global_position = pos
	b.button_index = button
	b.pressed = true
	get_viewport().push_input(b, true)
	var up := b.duplicate()
	up.pressed = false
	get_viewport().push_input(up, true)


func _test_mouse() -> void:
	print("Mouse")
	var list := MenuList.new()
	list.line_height = 20
	list.font_size = 16
	list.position = Vector2(0, 50)
	list.size = Vector2(320, 60)
	add_child(list)
	list.set_items([{ "text": "ALPHA", "enabled": true }, { "text": "BETA", "enabled": false }, { "text": "GAMMA", "enabled": true }])
	var picked := [-1]
	list.activated.connect(func(i): picked[0] = i)
	_mouse_move(Vector2(160, 100))
	check(list.selected == 2, "hovering an item selects it")
	_mouse_move(Vector2(160, 80))
	check(list.selected == 2, "hovering a disabled item does nothing")
	_mouse_move(Vector2(5, 60))
	check(list.selected == 2, "hovering empty space beside the text does nothing")
	_click(Vector2(160, 60))
	check(picked[0] == 0 and list.selected == 0, "left click picks the item")
	list.queue_free()

	InputManager.reset_to_defaults()
	var s: Control = load(ScenePaths.SETTINGS).instantiate()
	add_child(s)
	await get_tree().process_frame
	_mouse_move(Vector2(60, s._row_y[2] + 4))
	check(s._row == 2, "Settings: hovering a row selects it")
	_click(Vector2(250, s._row_y[0] + 4))
	check(s._waiting and s._row == 0 and s._slot == 1, "Settings: clicking a key cell starts listening for it")
	_click(Vector2(160, 100), MOUSE_BUTTON_RIGHT)
	check(not s._waiting and not s._leaving, "Settings: right click cancels listening")
	var before := DisplayManager.text_size
	_click(Vector2(60, s._row_y[s._text_row()] + 4))
	check(DisplayManager.text_size != before, "Settings: clicking TEXT SIZE changes it")
	DisplayManager.set_text_size("MEDIUM")
	s.queue_free()
	await get_tree().process_frame

	GameUI.open_document("contract_harlequin")
	await _seconds(0.1)
	_click(Vector2(160, 90), MOUSE_BUTTON_WHEEL_DOWN)
	check(GameUI.document_viewer._line == 1, "mouse wheel scrolls the contract")
	_click(Vector2(160, 90))
	check(not GameUI.is_overlay_open(), "left click closes the contract")
	GameUI.close_all()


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


## Menu <-> Settings, driven by key presses like a player would.
func _test_full_flow() -> void:
	print("Menu flow")
	_take_over_current_scene()
	SaveManager.delete_save()
	await _go(ScenePaths.MAIN_MENU)
	check(_scene_name() == "MainMenu", "main menu loads")
	_press(KEY_S)
	_press(KEY_SPACE)  # Settings
	await _wait_router()
	check(_scene_name() == "SettingsMenu", "Settings opens")
	_press(KEY_ESCAPE)
	await _wait_router()
	check(_scene_name() == "MainMenu", "Esc leaves settings")


## The whole opening, start to finish, as a player would play it.
func _test_opening() -> void:
	print("Opening sequence")
	_take_over_current_scene()
	SaveManager.delete_save()
	GameState.reset()
	await _go(ScenePaths.MAIN_MENU)
	_press(KEY_SPACE)  # Start New Game
	await _wait_router()
	check(_scene_name() == "AppleCinematic", "New Game starts the apple cinematic")
	check(GameState.mode == GameState.Mode.CUTSCENE, "cinematic is a cutscene (no control)")
	_press(KEY_SPACE)  # a tap must NOT skip
	await _seconds(0.3)
	check(_scene_name() == "AppleCinematic", "tapping confirm does not skip")
	await _hold_confirm(1.3)
	await _wait_router()
	check(_scene_name() == "MonologueBroke", "holding confirm skips to Derrick's monologue")
	await _seconds(1.5)
	check(GameUI.dialogue_box.current_text() == "Money.", "monologue opens on 'Money.' in the text box")
	_press(KEY_SPACE)
	await _seconds(0.1)
	check(GameUI.dialogue_box.current_text().begins_with("Funny how"), "Space moves the monologue on")
	var pages := TextPager.pages("Funny how something so stupid gets to decide practically every part of your existence.",
		Fonts.BODY, Fonts.body_size, DialogueBox.TEXT_W)
	check(pages.size() >= 1 and pages[0].count("\n") <= 1, "a page never holds more than two lines")
	var long_pages := TextPager.pages("word ".repeat(60), Fonts.BODY, Fonts.body_size, DialogueBox.TEXT_W)
	check(long_pages.size() > 1, "very long text splits into pages")
	await _hold_confirm(1.3)
	await _wait_router()
	check(_scene_name() == "Office", "monologue leads into the office")

	var office := get_tree().current_scene
	var player: Player = office.player
	check(GameState.mode == GameState.Mode.CUTSCENE, "no control while Derrick walks in")
	await _until(func(): return DialogueManager.is_active(), 6.0)
	check(DialogueManager.is_active(), "Derrick talks on arrival")
	var before := player.global_position
	Input.action_press("move_left")
	await _seconds(0.3)
	Input.action_release("move_left")
	check(player.global_position == before, "can't walk during dialogue (A is ignored)")
	await _talk_through()
	check(GameState.mode == GameState.Mode.EXPLORE, "player has control after arrival")
	check(SaveManager.has_save(), "game autosaves on reaching the office")

	before = player.global_position
	Input.action_press("move_left")
	await _seconds(0.4)
	Input.action_release("move_left")
	check(player.global_position.x < before.x - 10, "A walks Derrick left")
	Input.action_press("move_down")
	await _seconds(0.3)
	Input.action_release("move_down")
	check(player.facing == Vector2.DOWN, "facing follows movement")

	player.global_position = Vector2(152, 106)
	player.face(Vector2.UP)
	await _seconds(0.2)
	var reach: Interactor = player.get_node("Interactor")
	check(reach.target == office.desk_spot, "standing at the desk targets the contract")
	_press(KEY_E)
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.document_viewer, "E opens the contract")
	check(GameState.mode == GameState.Mode.OVERLAY, "world is paused while reading")
	before = player.global_position
	Input.action_press("move_down")
	await _seconds(0.2)
	Input.action_release("move_down")
	check(player.global_position == before, "can't walk while reading")
	check(not Inventory.has("contract_harlequin"), "contract not taken until read and closed")
	_press(KEY_ESCAPE)
	await _seconds(0.1)
	check(not GameUI.is_overlay_open(), "Esc closes the contract")
	check(DialogueManager.is_active() and GameState.mode == GameState.Mode.DIALOGUE,
		"Derrick reacts (dialogue mode, not explore)")
	await _talk_through()
	check(GameState.mode == GameState.Mode.EXPLORE, "control returns after the reaction")
	check(Inventory.has("contract_harlequin"), "contract is in the inventory")
	check(not office.contract_sprite.visible, "contract gone from the desk")
	check(GameUI.toast.current_text().contains("Press I"), "toast tells the player about I")

	_press(KEY_I)
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.inventory_screen, "I opens the inventory")
	check(GameUI.inventory_screen._ids == ["contract_harlequin"], "contract listed")
	_press(KEY_SPACE)
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.document_viewer, "Space rereads the contract")
	_press(KEY_ESCAPE)
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.inventory_screen, "closing it returns to the inventory")
	_press(KEY_I)
	await _seconds(0.1)
	check(not GameUI.is_overlay_open() and GameState.mode == GameState.Mode.EXPLORE, "I closes the inventory")

	_press(KEY_E)  # desk again: no second contract
	await _seconds(0.1)
	check(not GameUI.is_overlay_open() and DialogueManager.is_active(), "desk now just gets a comment")
	await _talk_through()
	check(Inventory.items().size() == 1, "still exactly one contract")

	player.global_position = Vector2(200, 140)
	await _seconds(0.1)
	_press(KEY_ESCAPE)
	await _seconds(0.1)
	check(GameUI.top_overlay() == GameUI.pause_menu, "Esc opens pause")
	_press(KEY_S)
	_press(KEY_SPACE)  # Save and quit
	await _wait_router()
	check(_scene_name() == "MainMenu", "save and quit returns to the menu")

	GameState.reset()
	check(not Inventory.has("contract_harlequin"), "(state wiped to prove the save works)")
	await _seconds(0.1)
	_press(KEY_SPACE)  # Continue
	await _wait_router()
	check(_scene_name() == "Office", "Continue returns to the office")
	check(Inventory.has("contract_harlequin"), "contract survives save, quit and continue")
	check(GameState.mode == GameState.Mode.EXPLORE, "no repeat of the entry scene")
	player = get_tree().current_scene.player
	check(player.global_position.distance_to(Vector2(200, 140)) < 2.0, "Derrick is where he was saved")
	check(not get_tree().current_scene.contract_sprite.visible, "desk stays empty after loading")
	SaveManager.delete_save()


func _take_over_current_scene() -> void:
	# Hand "current scene" to a dummy so scene changes don't free this runner.
	# Free whatever scene an earlier test left behind.
	var old := get_tree().current_scene
	if old and old != self:
		old.queue_free()
	var dummy := Node.new()
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy


func _seconds(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _hold_confirm(s: float) -> void:
	Input.action_press("dialogue_confirm")
	await _seconds(s)
	Input.action_release("dialogue_confirm")


func _until(cond: Callable, timeout: float) -> void:
	var t := 0.0
	while not cond.call() and t < timeout:
		await get_tree().process_frame
		t += get_process_delta_time()


## Press Space through a whole conversation (twice per line: finish typing, advance).
func _talk_through() -> void:
	var guard := 0
	while DialogueManager.is_active() and guard < 80:
		_press(KEY_SPACE)
		await get_tree().process_frame
		await get_tree().process_frame
		guard += 1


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


func _test_dialogue_branches() -> void:
	print("Dialogue branches")
	GameState.reset()
	GameState.mode = GameState.Mode.EXPLORE
	var lines: Array = []
	var on_line := func(_s, t, _c): lines.append(t)
	DialogueManager.line_shown.connect(on_line)
	DialogueManager.start("office_door")
	check(lines == ["And go where, exactly?"], "door before the contract")
	while DialogueManager.is_active():
		DialogueManager.advance()
	GameState.set_flag("contract_read")
	lines.clear()
	DialogueManager.start("office_door")
	check(lines == ["Not yet."], "door after the contract")
	while DialogueManager.is_active():
		DialogueManager.advance()
	DialogueManager.line_shown.disconnect(on_line)


func _test_inventory() -> void:
	print("Inventory")
	GameState.reset()
	check(Inventory.items().is_empty(), "starts empty")
	check(Inventory.add("contract_harlequin"), "add contract")
	check(not Inventory.add("contract_harlequin"), "no duplicates")
	check(Inventory.get_item("contract_harlequin").get("document") == "contract_harlequin", "item points at its document")
	check(DocumentViewer.load_document("contract_harlequin").get("heading") == "Notice of Contract", "contract document loads")
	var d := GameState.to_dict()
	GameState.reset()
	GameState.from_dict(d)
	check(Inventory.has("contract_harlequin"), "inventory survives to_dict/from_dict")
	check(not Inventory.add("no_such_item"), "unknown item refused")
	GameState.reset()


func _cleanup() -> void:
	SaveManager.delete_save()
	if FileAccess.file_exists(InputManager.settings_path):
		DirAccess.remove_absolute(InputManager.settings_path)
