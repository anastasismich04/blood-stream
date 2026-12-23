class_name VolumePips
extends Control
## Ten small bars showing one volume from AudioManager. Click to set it.

const STEP := 7

var id := "master"
var lit := false


static func make(volume_id: String, pos: Vector2) -> VolumePips:
	var p := VolumePips.new()
	p.id = volume_id
	p.position = pos
	p.size = Vector2(STEP * AudioManager.STEPS, 9)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Changes the volume and lets him hear how loud that is.
static func step(volume_id: String, dir: int) -> void:
	AudioManager.set_volume(volume_id, AudioManager.volume(volume_id) + dir)
	AudioManager.sfx("ui_move")


## True if the click was on the bars.
func click(event: InputEventMouse) -> bool:
	var p: Vector2 = make_input_local(event).position
	if p.y < -2 or p.y > size.y + 2 or p.x < -STEP or p.x >= size.x:
		return false
	AudioManager.set_volume(id, int(floorf(p.x / STEP)) + 1)  # left of the first bar = off
	AudioManager.sfx("ui_move")
	return true


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var on := Palette.BLOOD.lerp(Palette.BLOOD_LIT, Heartbeat.intensity()) if lit else Palette.FLESH
	for i in AudioManager.STEPS:
		var h := 3 + floorf(i / 2.0)
		var filled := i < AudioManager.volume(id)
		draw_rect(Rect2(i * STEP, 8 - h, STEP - 2, h), on if filled else Palette.SCAR)
