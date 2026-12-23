@tool
class_name Prop
extends StaticBody2D
## A piece of furniture or clutter. The node's position is the prop's base
## (where it touches the floor), so Y-sorting works. The sprite sits above
## it; `footprint` is the solid area at the base (zero = walk-through).

@export var texture: Texture2D:
	set(v):
		texture = v
		_rebuild()
@export var footprint := Vector2(16, 6):
	set(v):
		footprint = v
		_rebuild()
@export var flip_h := false:
	set(v):
		flip_h = v
		_rebuild()
## Another picture (same size) once all of these flags are set, for things
## the story changes. Checked when the place loads.
@export var changed_texture: Texture2D
@export var changed_by := PackedStringArray()


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	if changed_texture and not Engine.is_editor_hint() \
			and Array(changed_by).all(func(f): return GameState.get_flag(f) == true):
		texture = changed_texture
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	var sprite: Sprite2D = get_node_or_null("Sprite")
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Sprite"
		sprite.centered = false
		add_child(sprite)
		move_child(sprite, 0)
	sprite.texture = texture
	sprite.flip_h = flip_h
	if texture:
		sprite.offset = Vector2(-floorf(texture.get_width() / 2.0), -texture.get_height())
	var shape: CollisionShape2D = get_node_or_null("Footprint")
	if footprint == Vector2.ZERO:
		if shape:
			shape.queue_free()
		return
	if shape == null:
		shape = CollisionShape2D.new()
		shape.name = "Footprint"
		add_child(shape)
	var rect := RectangleShape2D.new()
	rect.size = footprint
	shape.shape = rect
	shape.position = Vector2(0, -footprint.y / 2.0)
