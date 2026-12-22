@tool
class_name RoomBounds
extends StaticBody2D
## Invisible walls around the walkable floor of a room.

@export var walk_rect := Rect2(8, 58, 304, 116):
	set(v):
		walk_rect = v
		_rebuild()
@export var thickness := 16.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		c.free()
	var r := walk_rect
	var t := thickness
	for box in [
		Rect2(r.position.x - t, r.position.y - t, r.size.x + t * 2, t),  # top
		Rect2(r.position.x - t, r.end.y, r.size.x + t * 2, t),           # bottom
		Rect2(r.position.x - t, r.position.y, t, r.size.y),              # left
		Rect2(r.end.x, r.position.y, t, r.size.y),                       # right
	]:
		var s := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = box.size
		s.shape = rect
		s.position = box.get_center()
		add_child(s)
