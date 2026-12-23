class_name MenuIntro
extends Control
## The first seconds of the title screen, once per launch: one drop of blood
## falls in the dark, lands on a heartbeat, spreads into a stream, and the
## title rises out of it while the veins grow in. The menu reads the values
## below every frame; when it is over the menu is simply the menu.

signal landed
signal finished

const DROP_AT := 0.9        # seconds of nothing first
const LAND_AT := 1.7
const BEAT := Heartbeat.PERIOD
const RISE_AT := LAND_AT + BEAT
const RISE_FOR := BEAT * 1.5
const MENU_AT := LAND_AT + BEAT * 3.0
const END_AT := LAND_AT + BEAT * 4.0

## Shown once per launch. Tests and tools set this to go straight to the menu.
static var seen := false

var line_y := 60.0
var _t := 0.0
var _landed := false
var _splash: Array[Vector2] = []  # sideways and upward speed


func _ready() -> void:
	seen = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in 9:
		_splash.append(Vector2((i - 4) * 9.0 + randf_range(-4, 4), -randf_range(28, 62)))


func _process(delta: float) -> void:
	_t += minf(delta, 0.1)  # a slow first frame must not swallow the drop
	if not _landed and _t >= LAND_AT:
		_landed = true
		landed.emit()
	if _t >= END_AT:
		skip()
	queue_redraw()


func skip() -> void:
	if is_queued_for_deletion():
		return
	if not _landed:
		_landed = true
		landed.emit()
	finished.emit()
	queue_free()


static func _ease(from: float, length: float, t: float) -> float:
	var x := clampf((t - from) / length, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


## 0 = under the stream, 1 = in place.
func title_rise() -> float:
	return _ease(RISE_AT, RISE_FOR, _t)


## How far the veins have grown in from the edges, in pixels. They lurch
## forward on each beat rather than creeping evenly.
func vein_reach() -> float:
	if _t < LAND_AT:
		return -1.0
	var beats := (_t - LAND_AT) / BEAT
	return (floorf(beats) + _ease(0.0, 0.55, fposmod(beats, 1.0))) * 45.0


func menu_alpha() -> float:
	return _ease(MENU_AT, BEAT * 0.9, _t)


func _draw() -> void:
	var cx := 160.0
	if _t < DROP_AT:
		return
	if _t < LAND_AT:
		var f := (_t - DROP_AT) / (LAND_AT - DROP_AT)
		var y := floorf(line_y * f * f)
		draw_rect(Rect2(cx, y - 5, 1, 3), Palette.BLOOD)
		draw_rect(Rect2(cx - 1, y - 2, 3, 3), Palette.BLOOD_LIT)
		return
	var s := _t - LAND_AT
	# the splash
	for p: Vector2 in _splash:
		var x := floorf(cx + p.x * s * 2.0)
		var y := line_y + p.y * s + 130.0 * s * s
		if y < line_y:
			draw_rect(Rect2(x, floorf(y), 1, 1), Palette.BLOOD_LIT)
	# the stream: runs outward from the middle, then drains away the same way
	var out := _ease(LAND_AT, BEAT * 1.1, _t) * 162.0
	var gone := _ease(MENU_AT, BEAT * 0.9, _t) * 162.0
	var col := Palette.BLOOD.lerp(Palette.BLOOD_LIT, Heartbeat.intensity())
	for x in range(int(gone), int(out)):
		var wave := sin(x * 0.21 - _t * 5.0)
		var thick := 2.0 if wave > -0.2 and x < out - 6 else 1.0
		var c := col if wave < 0.75 else Palette.BLOOD_LIT
		draw_rect(Rect2(cx + x, line_y, 1, thick), c)
		draw_rect(Rect2(cx - x - 1, line_y, 1, thick), c)
