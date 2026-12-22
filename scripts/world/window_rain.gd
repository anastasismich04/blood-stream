class_name WindowRain
extends Node2D
## Rain streaks running down a window pane.

@export var pane := Rect2(28, 10, 56, 34)
@export var drops := 18

var _drops: Array = []


func _ready() -> void:
	for i in drops:
		_drops.append(Vector2(randf_range(pane.position.x, pane.end.x), randf_range(pane.position.y, pane.end.y)))


func _process(delta: float) -> void:
	for i in _drops.size():
		var d: Vector2 = _drops[i]
		d.y += delta * randf_range(30.0, 60.0)
		if d.y > pane.end.y:
			d = Vector2(randf_range(pane.position.x, pane.end.x), pane.position.y)
		_drops[i] = d
	queue_redraw()


func _draw() -> void:
	for d in _drops:
		var p := (d as Vector2).floor()
		draw_rect(Rect2(p, Vector2(1, 3)), Color(0.45, 0.52, 0.62, 0.35))
