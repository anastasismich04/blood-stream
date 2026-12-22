class_name Walker
extends Node2D
## A distant figure pacing between two points. When Derrick comes close it
## stops and just stands there, facing him, until he goes away.

@export var sheet: Texture2D
@export var from_x := 0.0
@export var to_x := 100.0
@export var speed := 9.0
@export var notice_distance := 56.0

var _sprite: Sprite2D
var _dir := 1.0
var _t := 0.0
var watching := false


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = sheet
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-8, -32)
	_sprite.region_rect = Rect2(0, 0, 16, 32)
	add_child(_sprite)
	_t = randf() * 5.0


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	watching = player != null and player.is_visible_in_tree() \
		and player.global_position.distance_to(global_position) < notice_distance
	if watching:
		_sprite.region_rect = Rect2(0, 0, 16, 32)
		return
	_t += delta
	position.x += _dir * speed * delta
	if position.x > to_x:
		_dir = -1.0
	elif position.x < from_x:
		_dir = 1.0
	_sprite.flip_h = _dir < 0.0
	_sprite.region_rect = Rect2((int(_t * 3.0) % 2) * 16, 0, 16, 32)
	_sprite.position = position.round() - position  # whole pixels
