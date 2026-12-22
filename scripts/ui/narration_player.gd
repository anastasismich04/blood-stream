class_name NarrationPlayer
extends Control
## Types out narration a line at a time. Lines in a block stack up, then the
## block fades away. Tapping confirm finishes a line / cuts a pause short.
##
## play() reads: { "blocks": [ { "lines": ["..", ".."], "hold": 2.0 } ] }
## show_line() / clear() let a cinematic time lines itself.

signal finished

@export var cps := 30.0
@export var text_color := Color("c8b4a8")
@export var line_gap := 4
@export var width := 260.0
## Vertical centre of a block of lines.
@export var center_y := 90.0

var _labels: Array[Label] = []
var _hurry := false
var _stopped := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dialogue_confirm") or event.is_action_pressed("ui_accept"):
		_hurry = true


## Stop at once (skip). Any running play()/show_line() returns quickly.
func stop() -> void:
	_stopped = true
	_hurry = true


func play(data: Dictionary) -> void:
	for block in data.get("blocks", []):
		if not _live():
			break
		var lines: Array = block.get("lines", [])
		for i in lines.size():
			if not _live():
				break
			await show_line(str(lines[i]), _pause_for(str(lines[i])))
		await _wait(float(block.get("hold", 1.4)))
		await clear()
	if is_inside_tree():
		finished.emit()


## Types one line under any lines already showing, then waits `hold`.
func show_line(text: String, hold := 0.0) -> void:
	var l := Fonts.body(text, text_color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(width, 0)
	l.position.x = floorf((320.0 - width) / 2.0)
	l.visible_characters = 0
	add_child(l)
	_labels.append(l)
	if not _live():
		return
	await get_tree().process_frame  # let the label measure its height
	_relayout()
	_hurry = false
	var shown := 0.0
	while l.visible_characters < text.length() and not _hurry and _live():
		shown += cps * get_process_delta_time()
		l.visible_characters = int(shown)
		await get_tree().process_frame
	l.visible_characters = -1
	await _wait(hold)


func clear(fade := 0.6) -> void:
	if _labels.is_empty():
		return
	var old := _labels.duplicate()
	_labels.clear()
	if _live() and fade > 0.0:
		var tw := create_tween().set_parallel()
		for l in old:
			tw.tween_property(l, "modulate:a", 0.0, fade)
		await tw.finished
	for l in old:
		l.queue_free()


func _live() -> bool:
	return not _stopped and is_inside_tree()


func current_text() -> String:
	var parts: Array = []
	for l in _labels:
		parts.append(l.text)
	return "\n".join(parts)


func _relayout() -> void:
	var total := 0.0
	for l in _labels:
		total += l.get_minimum_size().y + line_gap
	var y := floorf(center_y - total / 2.0)
	for l in _labels:
		l.position.y = y
		y += l.get_minimum_size().y + line_gap


func _pause_for(text: String) -> float:
	var p := 0.5 + text.length() * 0.025
	if text.ends_with("..."):
		p += 0.6
	return p


func _wait(seconds: float) -> void:
	_hurry = false
	var t := 0.0
	while t < seconds and not _hurry and _live():
		t += get_process_delta_time()
		await get_tree().process_frame
