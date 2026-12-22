class_name BloodDrip
extends Control
## A single drop that swells under a point, hangs, then falls.
## Place it at the bottom edge of the title; set drip_columns to x offsets
## of letter bottoms so drops come off real letters.

@export var drip_columns: PackedInt32Array = PackedInt32Array([0])
@export var fall_to := 180.0

enum Phase { WAIT, SWELL, FALL }

var _phase := Phase.WAIT
var _timer := 1.5
var _x := 0
var _len := 0.0
var _y := 0.0
var _speed := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()


func _process(delta: float) -> void:
	match _phase:
		Phase.WAIT:
			_timer -= delta
			if _timer <= 0.0:
				_x = drip_columns[_rng.randi() % drip_columns.size()]
				_len = 0.0
				_phase = Phase.SWELL
		Phase.SWELL:
			_len += delta * 1.6
			if _len >= 3.0:
				_y = 0.0
				_speed = 0.0
				_phase = Phase.FALL
		Phase.FALL:
			_speed += 220.0 * delta
			_y += _speed * delta
			_len = maxf(_len - delta * 2.0, 1.0)
			if _y > fall_to - global_position.y:
				_timer = _rng.randf_range(2.5, 6.0)
				_phase = Phase.WAIT
	queue_redraw()


func _draw() -> void:
	var col := Palette.BLOOD.lerp(Palette.BLOOD_LIT, Heartbeat.intensity() * 0.5)
	match _phase:
		Phase.SWELL:
			# A stretch of blood hanging off the letter.
			draw_rect(Rect2(_x, 0, 1, floorf(_len)), col)
			if _len > 2.0:
				draw_rect(Rect2(_x - 1, floorf(_len) - 1, 3, 1), col)
		Phase.FALL:
			var y := floorf(_y)
			draw_rect(Rect2(_x, y, 1, floorf(_len) + 1), col)
