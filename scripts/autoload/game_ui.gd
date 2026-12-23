extends CanvasLayer
## Screen-space UI that lives across scenes: cutscene pictures, dialogue box, toasts and the
## overlay stack (inventory, documents, desk, pause). Routes keyboard input to
## whichever of these is on top, and opens Inventory / Pause during play.

signal document_closed(id: String)

var pictures: PictureLayer
var dialogue_box: DialogueBox
var toast: Toast
var money_tag: MoneyTag
var inventory_screen: InventoryScreen
var document_viewer: DocumentViewer
var pause_menu: PauseMenu
var prep_screen: PrepScreen
var sound_screen: SoundScreen
var recap_card: RecapCard

var _stack: Array[Overlay] = []
var _mode_before: int = GameState.Mode.EXPLORE


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	pictures = PictureLayer.new()  # first, so everything else is on top
	add_child(pictures)
	dialogue_box = DialogueBox.new()
	add_child(dialogue_box)
	toast = Toast.new()
	add_child(toast)
	money_tag = MoneyTag.new()
	add_child(money_tag)
	inventory_screen = InventoryScreen.new()
	add_child(inventory_screen)
	prep_screen = PrepScreen.new()
	add_child(prep_screen)
	document_viewer = DocumentViewer.new()
	add_child(document_viewer)
	pause_menu = PauseMenu.new()
	add_child(pause_menu)
	sound_screen = SoundScreen.new()
	add_child(sound_screen)
	recap_card = RecapCard.new()
	add_child(recap_card)

	inventory_screen.read_requested.connect(func(id): open_document(id))
	prep_screen.read_requested.connect(func(id): open_document(id))
	prep_screen.look_requested.connect(func(id): DialogueManager.start(id))
	pause_menu.quit_requested.connect(_save_and_quit)
	pause_menu.sound_requested.connect(func(): _push(sound_screen))
	Investigation.learned.connect(func(id):
		show_toast("Noted: %s" % Investigation.note(id).get("title", id))
		AudioManager.sfx("note"))
	Inventory.item_added.connect(func(_id): AudioManager.sfx("pickup"))
	Wallet.changed.connect(func(_amount, by):
		if by != 0:
			AudioManager.sfx("coin"))


func is_overlay_open() -> bool:
	return not _stack.is_empty()


func top_overlay() -> Overlay:
	return _stack.back() if not _stack.is_empty() else null


func open_document(id: String) -> void:
	AudioManager.sfx("paper")
	_push(document_viewer, { "id": id })


func open_inventory() -> void:
	_push(inventory_screen)


## The desk: contract, notes, map, documents.
func open_prep() -> void:
	_push(prep_screen)


## "Where was I?", once the next scene has faded in. For Continue.
func recap_on_arrival() -> void:
	await SceneRouter.transition_finished
	if GameState.mode == GameState.Mode.EXPLORE and not Questions.recap().is_empty():
		_push(recap_card)


func open_pause() -> void:
	_push(pause_menu)


func show_toast(text: String) -> void:
	toast.show_text(text)


## Closes everything (e.g. when leaving to the main menu).
func close_all() -> void:
	while not _stack.is_empty():
		_stack.back().close()
	pictures.clear()


func _push(o: Overlay, args: Dictionary = {}) -> void:
	if o in _stack:
		return
	if _stack.is_empty():
		_mode_before = GameState.mode
		GameState.mode = GameState.Mode.OVERLAY
	else:
		_stack.back().set_top(false)
	_stack.append(o)
	o.closed.connect(_on_closed.bind(o), CONNECT_ONE_SHOT)
	o.open(args)
	o.set_top(true)
	move_child(o, -1)


func _on_closed(o: Overlay) -> void:
	_stack.erase(o)
	o.set_top(false)
	if _stack.is_empty():
		GameState.mode = _mode_before
	else:
		_stack.back().set_top(true)
	# Announce only after the stack and mode are settled, so whoever was
	# waiting (e.g. the office starting a conversation) sees the real mode.
	if o == document_viewer:
		document_closed.emit(document_viewer.document_id)


## Mouse is routed in _input: full-screen scene backgrounds would
## otherwise swallow clicks before _unhandled_input sees them.
func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_route(event)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		_route(event)


func _route(event: InputEvent) -> void:
	var key: bool = event is InputEventKey and event.pressed and not event.is_echo()
	var click: bool = event is InputEventMouseButton and event.pressed
	var hover: bool = event is InputEventMouseMotion
	if not (key or click or hover):
		return
	var used := false
	if not _stack.is_empty():
		used = _stack.back().handle_input(event)
	elif DialogueManager.is_active():
		used = dialogue_box.handle_input(event)
	elif GameState.mode == GameState.Mode.EXPLORE:
		if event.is_action_pressed("inventory"):
			open_inventory()
			used = true
		elif event.is_action_pressed("pause"):
			open_pause()
			used = true
	if used:
		get_viewport().set_input_as_handled()


func _save_and_quit() -> void:
	SaveManager.save_game()
	close_all()
	GameState.mode = GameState.Mode.MENU
	SceneRouter.change_scene(ScenePaths.MAIN_MENU)
