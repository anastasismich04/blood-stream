class_name CutsceneSkip
extends Control
## "Hold SPACE to skip". Appears when the player presses a key, fills while
## confirm is held, emits skipped when full. A tap never skips.

signal skipped

const HOLD_TIME := 1.0

var _held := 0.0
var _show := 0.0
var _done := false
var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(220, 4)  # top right, clear of the text box
	size = Vector2(96, 10)
	_label = Fonts.ui("", Palette.SCAR)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.size = size
	add_child(_label)
	modulate.a = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		_show = 2.5


func _process(delta: float) -> void:
	if _done:
		return
	var key := InputManager.key_name(InputManager.get_keys("dialogue_confirm")[0]).to_upper()
	_label.text = "HOLD %s TO SKIP" % key
	if Input.is_action_pressed("dialogue_confirm"):
		_held += delta
		_show = 2.5
	else:
		_held = maxf(0.0, _held - delta * 2.0)
	_show = maxf(0.0, _show - delta)
	modulate.a = move_toward(modulate.a, 1.0 if _show > 0.0 else 0.0, delta * 3.0)
	queue_redraw()
	if _held >= HOLD_TIME:
		_done = true
		skipped.emit()


func _draw() -> void:
	if _held > 0.0:
		draw_rect(Rect2(size.x - 60, 10, 60.0 * minf(_held / HOLD_TIME, 1.0), 1), Palette.BLOOD_LIT)
