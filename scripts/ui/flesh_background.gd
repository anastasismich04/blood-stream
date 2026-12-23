class_name FleshBackground
extends Control
## Dark backdrop with pixel veins creeping in from the screen edges.
## Each heartbeat travels along the veins from the edge inward.
## Placeholder for a painted background later; same role, same node.

@export var seed_value := 1931
@export var vein_count := 14
@export var pulse_speed := 0.006  # seconds of delay per pixel of vein

## Only veins up to this far from the edge are drawn (the title grows them).
var reach := INF

var _pixels := PackedVector2Array()
var _dist := PackedFloat32Array()   # distance from vein root
var _fade := PackedFloat32Array()   # 1 at root, 0 at tip
var _taken := {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_grow_veins()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.VOID)
	for i in _pixels.size():
		if _dist[i] > reach:
			continue
		var f := _fade[i]
		if reach - _dist[i] < 5.0:
			f = 1.0  # the growing tip
		var beat := Heartbeat.intensity(_dist[i] * pulse_speed)
		var rest := Palette.VOID.lerp(Palette.VEIN_DIM, f)
		var col := rest.lerp(Palette.VEIN_LIT, beat * f)
		draw_rect(Rect2(_pixels[i], Vector2.ONE), col)


func _grow_veins() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var w := 320.0
	var h := 180.0
	for i in vein_count:
		# Start on the left or right edge (keeps the centre clear for text).
		var left := i % 2 == 0
		var start := Vector2(0.0 if left else w - 1.0, rng.randf_range(4.0, h - 4.0))
		var angle := (0.0 if left else PI) + rng.randf_range(-0.6, 0.6)
		_walk(rng, start, angle, rng.randi_range(50, 110), 0.0, 2)


func _walk(rng: RandomNumberGenerator, pos: Vector2, angle: float, length: int, dist0: float, thick: int) -> void:
	var p := pos
	for step in length:
		p += Vector2(cos(angle), sin(angle))
		angle += rng.randf_range(-0.3, 0.3)
		var px := p.floor()
		if px.x < 0 or px.y < 0 or px.x >= 320 or px.y >= 180:
			return
		var d := dist0 + step
		var fade := 1.0 - float(step) / length
		_add(px, d, fade)
		# Thicker near the root.
		if thick > 1 and step < length * 0.35:
			_add(px + Vector2(0, 1), d, fade)
		if rng.randf() < 0.035 and length - step > 12:
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			_walk(rng, p, angle + side * rng.randf_range(0.6, 1.1), int((length - step) * 0.6), d, 1)


func _add(px: Vector2, d: float, fade: float) -> void:
	if _taken.has(px):
		return
	_taken[px] = true
	_pixels.append(px)
	_dist.append(d)
	_fade.append(fade)
