@tool
class_name TriggerZone
extends Area2D
## Fires `triggered` once, the first time Derrick walks into it while the
## player is in control. Use for things that happen as he approaches.

signal triggered

@export var size := Vector2(16, 16):
	set(v):
		size = v
		_rebuild()
## If set and already true, the zone stays quiet (e.g. after loading).
@export var done_flag := ""

var _fired := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # Derrick
	monitorable = false
	_rebuild()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body)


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


func is_done() -> bool:
	return _fired or (done_flag != "" and GameState.get_flag(done_flag) == true)


func _physics_process(_delta: float) -> void:
	# Also catch Derrick already standing inside when control comes back.
	if Engine.is_editor_hint() or is_done() or not GameState.can_move():
		return
	for b in get_overlapping_bodies():
		_on_body(b)


func _on_body(body: Node) -> void:
	if is_done() or not (body is Player) or not GameState.can_move():
		return
	_fired = true
	triggered.emit()
