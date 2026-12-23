class_name AssemblySteps
extends Location
## The Assembly steps. On the night of the funeral (flag "at_funeral") he
## can talk to everyone first; taking his place starts the service, which is
## a scene. On other nights it's an empty place with a view.
## The words are in data/dialogue/funeral_*, fun_* and vera_first.

const PLACE := Vector2(122, 136)
const ASKING := Vector2(102, 140)    # where the Inspector stops

@onready var place: Interactable = $Interactables/Place
@onready var vera: NPC = get_node_or_null("World/Vera")
@onready var glow: PointLight2D = $Cigarette


func _ready() -> void:
	var tonight: bool = GameState.get_flag("at_funeral") == true
	place.enabled = tonight
	place.interacted.connect(func(_by): _service())
	glow.visible = tonight
	# the box and the chair stay out until he next sleeps
	if not tonight and not GameState.get_flag("nightly_steps_left"):
		for thing in ["World/Coffin", "World/Chair", "Interactables/Coffin", "Interactables/Chair"]:
			get_node(thing).queue_free()
	super()


func _arrive(_from_save: bool, _spawn: String) -> void:
	if GameState.get_flag("at_funeral") and not GameState.get_flag("steps_seen"):
		GameState.mode = GameState.Mode.CUTSCENE
		if not await pause(0.8):
			return
		await talk("funeral_arrive")
		if not is_inside_tree():
			return
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _mourners() -> Array:
	return $World.get_children().filter(func(n): return n is NPC and n != vera)


func _service() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	place.enabled = false
	await walk(PLACE, 1.0)
	if not is_inside_tree():
		return
	player.face(Vector2.RIGHT)
	for part in ["funeral_place", "funeral_letter", "funeral_ribbon"]:
		if not await pause(0.8):
			return
		await talk(part)
		if not is_inside_tree():
			return
	for who in _mourners():
		who.depart()
	if not await pause(2.0):
		return

	player.face(Vector2.DOWN)
	glow.visible = false
	var tw := create_tween()
	tw.tween_method(func(at: Vector2): vera.global_position = at.round(), vera.global_position, ASKING, 3.0)
	await tw.finished
	if not is_inside_tree():
		return
	vera.flip_h = false
	player.face(Vector2.LEFT)
	await talk("vera_first")
	if not is_inside_tree():
		return
	vera.depart()
	if not await pause(1.8):
		return
	await talk("funeral_after")
	if is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
		SaveManager.save_game()
