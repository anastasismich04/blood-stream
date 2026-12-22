class_name FlickerLight
extends PointLight2D
## A light that isn't quite right: dims and stutters now and then.
## steady = 1.0 never flickers; lower = more trouble.

@export var steady := 0.85
@export var base_energy := 1.0
## Optional sprite that dims along with the light (a bulb, a sign).
@export var also_dim: CanvasItem

var _next := 0.0
var _off := 0.0


func _ready() -> void:
	base_energy = energy
	_next = randf_range(0.5, 3.0)


func _process(delta: float) -> void:
	_next -= delta
	if _off > 0.0:
		_off -= delta
		energy = base_energy * randf_range(0.05, 0.35)
	else:
		energy = base_energy * randf_range(0.93, 1.0)
	if _next <= 0.0:
		_next = randf_range(1.0, 5.0)
		if randf() > steady:
			_off = randf_range(0.05, 0.4)
	if also_dim:
		also_dim.modulate.a = clampf(energy / maxf(0.01, base_energy), 0.25, 1.0)
