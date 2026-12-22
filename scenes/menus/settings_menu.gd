extends Control
## Settings: key rebinding. Each action has a primary and a secondary key.
## Arrow keys, Enter and Escape always work here, whatever the bindings.
## Mouse: hover a row or key cell to select it, left click to change it,
## right click to go back (or cancel listening for a key).

const ROW_Y := 24
const ROW_H := 10
const COL_LABEL := 28
const COL_KEY := [176, 240]
const KEY_W := 60

var _actions: Array = []
var _row := 0          # actions, DISPLAY, TEXT SIZE, RESET, BACK
var _slot := 0
var _waiting := false
var _leaving := false

var _rows: Array = []  # [{ "label": Label, "keys": [Label, Label] }]
var _row_y: Array[float] = []  # top of each selectable row, in order
var _display_label: Label
var _display_value: Label
var _text_label: Label
var _text_value: Label
var _sample: Label
var _hint: Label
var _reset_label: Label
var _back_label: Label
var _status: Label


func _ready() -> void:
	GameState.mode = GameState.Mode.MENU
	add_child(FleshBackground.new())
	_actions = InputManager.get_actions()

	var title := _label("SETTINGS", Vector2(0, 2), 320, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", preload("res://assets/fonts/Silkscreen-Bold.ttf"))
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Palette.BLOOD)

	for i in _actions.size():
		var y := ROW_Y + i * ROW_H
		_rows.append({
			"label": _label(InputManager.get_label(_actions[i]).to_upper(), Vector2(COL_LABEL, y), 140),
			"keys": [
				_label("", Vector2(COL_KEY[0], y), KEY_W, HORIZONTAL_ALIGNMENT_CENTER),
				_label("", Vector2(COL_KEY[1], y), KEY_W, HORIZONTAL_ALIGNMENT_CENTER),
			],
		})
	var y_disp := ROW_Y + _actions.size() * ROW_H + 3
	_display_label = _label("DISPLAY", Vector2(COL_LABEL, y_disp), 140)
	_display_value = _label("", Vector2(COL_KEY[0], y_disp), KEY_W * 2 + 4, HORIZONTAL_ALIGNMENT_CENTER)
	var y_text := y_disp + ROW_H
	_text_label = _label("TEXT SIZE", Vector2(COL_LABEL, y_text), 140)
	_text_value = _label("", Vector2(COL_KEY[0], y_text), KEY_W * 2 + 4, HORIZONTAL_ALIGNMENT_CENTER)
	var y_end := y_text + ROW_H + 3
	_reset_label = _label("RESET TO DEFAULTS", Vector2(0, y_end), 320, HORIZONTAL_ALIGNMENT_CENTER)
	_back_label = _label("BACK", Vector2(0, y_end + ROW_H), 320, HORIZONTAL_ALIGNMENT_CENTER)
	# Bottom line: key hints, or a status message, or a text-size sample.
	_hint = _label("ENTER  CHANGE     DEL  CLEAR 2ND KEY     ESC  BACK", Vector2(0, 170), 320, HORIZONTAL_ALIGNMENT_CENTER)
	_hint.add_theme_color_override("font_color", Palette.SCAR)
	for i in _actions.size():
		_row_y.append(ROW_Y + i * ROW_H)
	_row_y.append_array([y_disp, y_text, y_end, y_end + ROW_H])
	_status = _label("", Vector2(0, 170), 320, HORIZONTAL_ALIGNMENT_CENTER)
	_sample = Fonts.body("At least the pay is good.", Palette.FLESH_LIT)
	_sample.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sample.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_sample.position = Vector2(0, 150)
	_sample.size = Vector2(320, 29)
	add_child(_sample)


func _label(text: String, pos: Vector2, width: float, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(width, ROW_H)
	l.horizontal_alignment = align
	add_child(l)
	return l


func _process(_delta: float) -> void:
	var beat := Heartbeat.intensity()
	var lit := Palette.FLESH_LIT.lerp(Palette.BLOOD_LIT, beat * 0.35)
	for i in _rows.size():
		var keys := InputManager.get_keys(_actions[i])
		var on_row := i == _row
		_rows[i].label.add_theme_color_override("font_color", Palette.FLESH_LIT if on_row else Palette.FLESH)
		for s in 2:
			var l: Label = _rows[i].keys[s]
			var on_cell := on_row and s == _slot
			if on_cell and _waiting:
				l.text = "< ? >"
				l.add_theme_color_override("font_color", Palette.BLOOD.lerp(Palette.BLOOD_LIT, beat))
				continue
			l.text = InputManager.key_name(keys[s]).to_upper() if s < keys.size() else "-"
			var col := lit if on_cell else (Palette.FLESH if s < keys.size() else Palette.SCAR)
			l.add_theme_color_override("font_color", col)
	var on_disp := _row == _display_row()
	_display_label.add_theme_color_override("font_color", Palette.FLESH_LIT if on_disp else Palette.FLESH)
	_display_value.text = "< %s >" % DisplayManager.label() if on_disp else DisplayManager.label()
	_display_value.add_theme_color_override("font_color", lit if on_disp else Palette.FLESH)
	var on_text := _row == _text_row()
	_text_label.add_theme_color_override("font_color", Palette.FLESH_LIT if on_text else Palette.FLESH)
	_text_value.text = "< %s >" % DisplayManager.text_size if on_text else DisplayManager.text_size
	_text_value.add_theme_color_override("font_color", lit if on_text else Palette.FLESH)
	_reset_label.add_theme_color_override("font_color", lit if _row == _text_row() + 1 else Palette.FLESH)
	_back_label.add_theme_color_override("font_color", lit if _row == _text_row() + 2 else Palette.FLESH)
	# Only one thing on the bottom line at a time.
	_sample.visible = on_text and _status.text == ""
	if _sample.visible:
		Fonts.restyle_body(_sample)
	_hint.visible = not _sample.visible and _status.text == ""


func _display_row() -> int:
	return _actions.size()


func _text_row() -> int:
	return _actions.size() + 1


## Row and key slot under the mouse, or row -1.
func _cell_at(event: InputEventMouse) -> Vector2i:
	var p: Vector2 = make_input_local(event).position
	for i in _row_y.size():
		if p.y >= _row_y[i] - 1 and p.y < _row_y[i] + ROW_H - 1 and p.x >= COL_LABEL - 8 and p.x <= 312:
			var slot := 1 if (i < _actions.size() and p.x >= COL_KEY[1] - 4) else 0
			return Vector2i(i, slot)
	return Vector2i(-1, 0)


func _mouse(event: InputEventMouse) -> void:
	if event is InputEventMouseButton and not event.pressed:
		return
	if Overlay.is_right_click(event):
		get_viewport().set_input_as_handled()
		if _waiting:
			_waiting = false
			_say("")
		else:
			_go_back()
		return
	if _waiting:
		return  # finish listening for a key first
	var cell := _cell_at(event)
	if cell.x < 0:
		return
	if event is InputEventMouseMotion:
		if cell.x != _row:
			_status.text = ""
		_row = cell.x
		_slot = cell.y
	elif Overlay.is_left_click(event):
		get_viewport().set_input_as_handled()
		_row = cell.x
		_slot = cell.y
		_activate()


func _input(event: InputEvent) -> void:
	if not _leaving and event is InputEventMouse:
		_mouse(event)


func _unhandled_input(event: InputEvent) -> void:
	if _leaving or event is InputEventMouse:
		return
	if not (event is InputEventKey) or not event.pressed or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _waiting:
		_capture(event)
		return

	var row_count := _actions.size() + 4
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_go_back()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("dialogue_up"):
		_row = posmod(_row - 1, row_count)
		_status.text = ""
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("dialogue_down"):
		_row = posmod(_row + 1, row_count)
		_status.text = ""
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_slot = 0
		if _row == _display_row():
			DisplayManager.toggle()
		elif _row == _text_row():
			DisplayManager.cycle_text_size(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_slot = 1
		if _row == _display_row():
			DisplayManager.toggle()
		elif _row == _text_row():
			DisplayManager.cycle_text_size(1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("dialogue_confirm"):
		_activate()
	elif event.physical_keycode == KEY_DELETE or event.physical_keycode == KEY_BACKSPACE:
		if _row < _actions.size():
			if InputManager.clear_key(_actions[_row], _slot):
				_say("KEY CLEARED")
			else:
				_say("THE FIRST KEY CAN'T BE EMPTY")


func _activate() -> void:
	if _row < _actions.size():
		var keys := InputManager.get_keys(_actions[_row])
		if _slot > keys.size():
			_slot = keys.size()
		_waiting = true
		_say("PRESS A KEY FOR %s" % InputManager.get_label(_actions[_row]).to_upper())
	elif _row == _display_row():
		DisplayManager.toggle()
	elif _row == _text_row():
		DisplayManager.cycle_text_size(1)
	elif _row == _text_row() + 1:
		InputManager.reset_to_defaults()
		_say("DEFAULTS RESTORED")
	else:
		_go_back()


func _capture(event: InputEventKey) -> void:
	_waiting = false
	var key := event.physical_keycode if event.physical_keycode != 0 else event.keycode
	var action: String = _actions[_row]
	# Escape cancels, unless we're rebinding Pause itself.
	if key == KEY_ESCAPE and action != "pause":
		_say("")
		return
	var r := InputManager.set_key(action, _slot, key)
	if not r.ok:
		_say(str(r.reason).to_upper())
	elif r.swapped_with != "":
		_say("SWAPPED WITH %s" % InputManager.get_label(r.swapped_with).to_upper())
	else:
		_say("")


func _say(text: String) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", Palette.BONE)


func _go_back() -> void:
	_leaving = true
	SceneRouter.change_scene(ScenePaths.MAIN_MENU)
