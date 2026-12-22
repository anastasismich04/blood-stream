class_name BloodStream
extends Node2D
## A thin stream of blood winding through grass. Drawn pixel by pixel so it
## can flow and pulse; replace with an animated sprite later if wanted.
## Ripples and bubbles draw on a front layer, above whatever sinks in it.

@export var base_y := 302.0
@export var world_width := 320

const EDGE := Color("33040a")
const BODY := Color("5a0810")
const DEEP := Color("47060c")
const GLINT := Color("8e141c")
const RIPPLE := Color("a01c24")

var _pixels: Array = []   # [Vector2i, is_edge]
var _blades: Array = []   # grass pixels that overhang the stream
var _ripples: Array = []  # { pos, r, life }
var _bubbles: Array = []  # { pos, life }
var _front: Node2D
var _t := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for x in world_width:
		var cy := surface_y(x)
		var half := _half_width(x)
		for y in range(int(cy - half), int(cy + half) + 1):
			var edge := absf(y - cy) >= half - 0.6
			_pixels.append([Vector2i(x, y), edge])
		# grass leaning over both banks
		if rng.randf() < 0.45:
			var top := rng.randf() < 0.5
			var by := int(cy - half) if top else int(cy + half)
			for k in rng.randi_range(1, 3):
				_blades.append(Vector2i(x, by + (k if top else -k) * (1 if top else 1)))
	_front = Node2D.new()
	_front.z_index = 2
	_front.draw.connect(_draw_front)
	add_child(_front)


## Centre line of the stream at a given x (world coordinates).
func surface_y(x: float) -> float:
	return base_y + 6.0 * sin(x * 0.035) + 3.0 * sin(x * 0.09 + 1.0)


func _half_width(x: float) -> float:
	return 2.5 + 1.0 * sin(x * 0.05 + 2.0)


func ripple(x: float) -> void:
	_ripples.append({ "pos": Vector2(x, surface_y(x)), "r": 1.0, "life": 1.0 })


func bubble(x: float) -> void:
	_bubbles.append({ "pos": Vector2(x, surface_y(x)), "life": 1.0 })


func _process(delta: float) -> void:
	_t += delta
	for r in _ripples:
		r.r += delta * 6.0
		r.life -= delta * 0.7
	_ripples = _ripples.filter(func(r): return r.life > 0.0)
	for b in _bubbles:
		b.life -= delta * 1.5
	_bubbles = _bubbles.filter(func(b): return b.life > 0.0)
	queue_redraw()
	_front.queue_redraw()


func _draw() -> void:
	var beat := Heartbeat.intensity()
	for p in _pixels:
		var v: Vector2i = p[0]
		var col := EDGE if p[1] else (DEEP if (v.x + v.y) % 5 == 0 else BODY)
		if not p[1]:
			# glints drift downstream (left to right)
			var phase := v.x * 0.22 - _t * 2.4 + v.y * 1.3
			if sin(phase) * sin(phase * 0.41 + v.y) > 0.86:
				col = GLINT
			col = col.lerp(GLINT, beat * 0.18)
		draw_rect(Rect2(v, Vector2.ONE), col)
	for b in _blades:
		draw_rect(Rect2(b, Vector2.ONE), Color("0d120b"))


func _draw_front() -> void:
	for r in _ripples:
		var col := Color(RIPPLE, float(r.life) * 0.9)
		var steps := int(r.r * 6) + 6
		for i in steps:
			var a := TAU * i / steps
			var q: Vector2 = (r.pos + Vector2(cos(a) * r.r, sin(a) * r.r * 0.35)).floor()
			if absf(q.y - surface_y(q.x)) <= _half_width(q.x):
				_front.draw_rect(Rect2(q, Vector2.ONE), col)
	for b in _bubbles:
		var q: Vector2 = (b.pos + Vector2(0, -2.0 * (1.0 - b.life))).floor()
		_front.draw_rect(Rect2(q, Vector2.ONE), Color(GLINT, b.life))
