@tool
class_name StreetExit
extends Area2D
## The edge of a place: walking into it leads to the next one. Can be held
## shut by a flag, in which case Derrick says why and steps back.

@export_file("*.tscn") var target := ""
@export var spawn := ""
@export var size := Vector2(10, 100):
	set(v):
		size = v
		_rebuild()
## Must be true to pass (empty = always open).
@export var needs_flag := ""
@export var blocked_dialogue := ""
## Where he steps when turned back.
@export var push_back := Vector2(-16, 0)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # Derrick
	monitorable = false
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	var shape: CollisionShape2D = get_node_or_null("Shape")
	if shape == null:
		shape = CollisionShape2D.new()
		shape.name = "Shape"
		add_child(shape)
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not GameState.can_move() or SceneRouter.is_busy():
		return
	for b in get_overlapping_bodies():
		if b is Player:
			_use(b)
			return


func _use(player: Player) -> void:
	var place := owner as Location
	if needs_flag == "" or GameState.get_flag(needs_flag) == true:
		place.walk_off(target, spawn, -signf(push_back.x))
		return
	GameState.mode = GameState.Mode.CUTSCENE
	await place.talk(blocked_dialogue)
	await place.walk(player.global_position + push_back, 1.5)
	if place.is_inside_tree():
		GameState.mode = GameState.Mode.EXPLORE
