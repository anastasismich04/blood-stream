class_name Player
extends CharacterBody2D
## Derrick in the world: WASD movement (only in EXPLORE mode), 4-way walk
## animation from a sprite sheet, and scripted walking for cutscenes.
##
## Sheet layout: 4 columns (walk frames) x 4 rows (down, left, right, up).
## Swap the PNG for real art with the same layout and frame size.

signal arrived

const ROWS := ["down", "left", "right", "up"]

@export var sheet: Texture2D
## The same sheet in the coat he buys later (flag "coat_new").
@export var better_sheet: Texture2D
@export var frame_size := Vector2i(16, 32)
@export var speed := 58.0
@export var walk_fps := 7.0

var facing := Vector2.DOWN
var _sprite: AnimatedSprite2D
## Scripted walks through doors and off the edge of a street.
var through_walls := false:
	set(v):
		through_walls = v
		collision_mask = 0 if v else 1
var _target = null  # Vector2 while walking a script path


func _ready() -> void:
	add_to_group("player")
	if better_sheet and GameState.get_flag("coat_new") == true:
		sheet = better_sheet
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = _build_frames()
	_sprite.centered = false
	_sprite.offset = Vector2(-frame_size.x / 2.0, -frame_size.y)
	add_child(_sprite)
	_sprite.frame_changed.connect(_on_frame)
	_sprite.play("idle_down")
	if not has_node("Feet"):
		var shape := CollisionShape2D.new()
		shape.name = "Feet"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(10, 5)
		shape.shape = rect
		shape.position = Vector2(0, -2)
		add_child(shape)
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for row in ROWS.size():
		var walk: String = "walk_" + ROWS[row]
		var idle: String = "idle_" + ROWS[row]
		frames.add_animation(walk)
		frames.set_animation_speed(walk, walk_fps)
		frames.add_animation(idle)
		for col in 4:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(col * frame_size.x, row * frame_size.y, frame_size.x, frame_size.y)
			frames.add_frame(walk, atlas)
			if col == 0:
				frames.add_frame(idle, atlas)
	return frames


func _physics_process(_delta: float) -> void:
	var dir := Vector2.ZERO
	if _target != null:
		var to: Vector2 = _target - global_position
		if to.length() < 1.0:
			global_position = _target
			_target = null
			arrived.emit()
		else:
			dir = to.normalized()
	elif GameState.can_move():
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	# Text is drawn at screen resolution, but art should still step in
	# whole game pixels: draw the sprite at the rounded position.
	_sprite.position = global_position.round() - global_position
	_animate(dir)


func _animate(dir: Vector2) -> void:
	if dir != Vector2.ZERO:
		facing = _dominant(dir)
	var name: String = ("walk_" if dir != Vector2.ZERO else "idle_") + _facing_name()
	if _sprite.animation != name:
		_sprite.play(name)


## Feet meet the floor on every other walk frame.
func _on_frame() -> void:
	if visible and _sprite.animation.begins_with("walk") and _sprite.frame % 2 == 1:
		AudioManager.sfx("step_1" if _sprite.frame == 1 else "step_2", 1.0, 0.08)


func _dominant(v: Vector2) -> Vector2:
	if absf(v.x) > absf(v.y):
		return Vector2(signf(v.x), 0)
	return Vector2(0, signf(v.y))


func _facing_name() -> String:
	match facing:
		Vector2.LEFT: return "left"
		Vector2.RIGHT: return "right"
		Vector2.UP: return "up"
	return "down"


func face(dir: Vector2) -> void:
	facing = _dominant(dir)
	_animate(Vector2.ZERO)


## Scripted walk (cutscenes). Collisions are ignored on the way.
func walk_to(pos: Vector2) -> void:
	_target = pos
	await arrived
