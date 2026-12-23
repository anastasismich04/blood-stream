@tool
class_name Interactable
extends Area2D
## Something Derrick can look at or use. Set dialogue_id to play a
## conversation from res://data/dialogue/, or listen to `interacted`
## for custom behaviour (then leave dialogue_id empty).

signal interacted(by: Node)

@export var prompt := "Examine"
@export var dialogue_id := ""
@export var enabled := true
## Only here once this flag is true (empty = always).
@export var here_flag := ""
@export var size := Vector2(12, 12):
	set(v):
		size = v
		_rebuild()
## Where the prompt floats, relative to this node.
@export var prompt_offset := Vector2(0, -8)


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	if here_flag != "" and not Engine.is_editor_hint() and GameState.get_flag(here_flag) != true:
		queue_free()
		return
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


func interact(by: Node) -> void:
	if not enabled:
		return
	interacted.emit(by)
	if dialogue_id != "":
		DialogueManager.start(dialogue_id)
