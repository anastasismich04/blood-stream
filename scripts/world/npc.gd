@tool
class_name NPC
extends StaticBody2D
## A person standing in the world. Solid at the feet, breathes (idle frames
## from a horizontal sheet of 16x32 frames), and can be talked to or
## listened to with Interact through a child Interactable.
## Node position = feet, so Y-sorting works like for props.

@export var sheet: Texture2D:
	set(v):
		sheet = v
		_rebuild()
@export var frame_size := Vector2i(16, 32)
@export var frames := 2
## Idle frames per second. Each NPC starts at a random point so a group
## doesn't breathe in unison.
@export var fps := 1.2
@export var flip_h := false:
	set(v):
		flip_h = v
		_rebuild()
## Played on Interact (empty = only the `interacted` signal fires).
@export var dialogue_id := ""
@export var prompt := "Listen"
## Only here while this flag is true (empty = always) and until the other
## one is. Use "nightly_" flags for people who come and go each night.
@export var here_flag := ""
@export var gone_flag := ""

var interactable: Interactable
var _sprite: Sprite2D
var _t := 0.0


func _ready() -> void:
	if not Engine.is_editor_hint() and not is_here():
		queue_free()
		return
	collision_layer = 1
	collision_mask = 0
	_t = randf() * 10.0
	_rebuild()
	if Engine.is_editor_hint():
		return
	interactable = Interactable.new()
	interactable.name = "Talk"
	interactable.prompt = prompt
	interactable.dialogue_id = dialogue_id
	interactable.size = Vector2(16, 26)
	interactable.position = Vector2(0, -12)
	interactable.prompt_offset = Vector2(0, -24)
	add_child(interactable)


func is_here() -> bool:
	return (here_flag == "" or GameState.get_flag(here_flag) == true) \
		and (gone_flag == "" or GameState.get_flag(gone_flag) != true)


## Walk off into the dark.
func depart() -> void:
	interactable.enabled = false
	collision_layer = 0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 1.2)
	tw.tween_callback(queue_free)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.centered = false
		_sprite.region_enabled = true
		add_child(_sprite)
		var feet := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(10, 4)
		feet.shape = rect
		feet.position = Vector2(0, -2)
		add_child(feet)
	_sprite.texture = sheet
	_sprite.flip_h = flip_h
	_sprite.offset = Vector2(-frame_size.x / 2.0, -frame_size.y)
	_sprite.region_rect = Rect2(0, 0, frame_size.x, frame_size.y)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or sheet == null or _sprite == null:
		return
	_t += delta
	var f := int(_t * fps) % maxi(1, frames)
	_sprite.region_rect = Rect2(f * frame_size.x, 0, frame_size.x, frame_size.y)
