class_name Doorway
extends Node2D
## A door that swings. The closed door is already painted on the background;
## this cuts it out from there, swings it on its hinges and shows `inside`
## behind it. Position = top left of the door, size = the size of `inside`.
## Location.leave_by() and come_through() walk Derrick through one.

const SWING := 0.28

@export var inside: Texture2D
## One door, or a pair that parts in the middle.
@export_range(1, 2) var leaves := 1
## Where a single door hangs.
@export var hinge_left := true
## How much of a leaf still shows when it stands open.
@export var edge := 3
## Name of the spawn point in front of it, if he can arrive here.
@export var spawn := ""
## Light that falls out when it opens (alpha = how strong, 0 = none).
@export var glow := Color(1, 0.8, 0.5, 0.0)

var is_open := false
var openness := 0.0:
	set(v):
		openness = v
		if _light:
			_light.energy = glow.a * v
		queue_redraw()
var _light: PointLight2D
var _tween: Tween
@onready var _wall: Sprite2D = get_node("../Background")


func _ready() -> void:
	if glow.a <= 0.0:
		return
	_light = PointLight2D.new()
	var fall := Gradient.new()
	fall.set_color(0, Color.WHITE)
	fall.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = fall
	tex.width = 96
	tex.height = 96
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_light.texture = tex
	_light.color = Color(glow, 1.0)
	_light.energy = 0.0
	_light.position = Vector2(inside.get_width() / 2.0, inside.get_height() + 2.0)
	add_child(_light)


## Where somebody stands when they are exactly in it.
func sill() -> Vector2:
	return global_position + Vector2(inside.get_width() / 2.0, inside.get_height() + 1.0)


func swing(to_open: bool, sound := true) -> void:
	if sound:
		AudioManager.sfx("door")
	is_open = to_open
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "openness", 1.0 if to_open else 0.0, SWING) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if to_open else Tween.EASE_IN)
	await get_tree().create_timer(SWING).timeout


## Already open (or shut) when we get here.
func snap(to_open: bool) -> void:
	is_open = to_open
	openness = 1.0 if to_open else 0.0


func _draw() -> void:
	if openness <= 0.0:
		return
	draw_texture(inside, Vector2.ZERO)
	var w := inside.get_width()
	if leaves == 1:
		_leaf(0, w, hinge_left)
	else:
		_leaf(0, w / 2, true)
		_leaf(w / 2, w - w / 2, false)


## One leaf, a column of pixels at a time: narrower as it turns, and
## shorter towards the edge that has swung away from us.
func _leaf(x: int, w: int, left: bool) -> void:
	var h := inside.get_height()
	var seen := maxi(edge, roundi(lerpf(w, edge, openness)))
	var shade := Color.WHITE.lerp(Color(0.6, 0.58, 0.62), openness)
	for i in seen:
		var far := i / float(seen)                    # from the hinge
		var from := mini(w - 1, int(far * w))
		var lost := roundi(3.0 * far * openness)
		var src := x + (from if left else w - 1 - from)
		var dst := x + (i if left else w - 1 - i)
		draw_texture_rect_region(_wall.texture, Rect2(dst, lost, 1, h - lost * 2),
				Rect2(position.x - _wall.position.x + src, position.y - _wall.position.y, 1, h), shade)
