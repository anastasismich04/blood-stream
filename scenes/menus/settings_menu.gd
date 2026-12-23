extends Control
## Settings, in three tabs: Controls (key rebinding), Display and Sound.
## Up from the first row reaches the tabs; TAB switches from anywhere.
## Arrow keys, Enter and Escape always work here, whatever the bindings.
## Mouse: hover a row or key cell to select it, left click to change it,
## right click to go back (or cancel listening for a key).
## To add a setting: one _choice() or _volume() line in _build_rows().

enum Tab { CONTROLS, DISPLAY, SOUND }

const TABS := ["CONTROLS", "DISPLAY", "SOUND"]
const TAB_Y := 21
const TAB_W := 76
const TAB_X := 46
const ON_TABS := -1    # value of _row while the tab bar is selected
const ROW_Y := 37
const ROW_H := 10      # height of a line of text
const COL_LABEL := 28
const COL_KEY := [176, 240]
const KEY_W := 60

var _tab := Tab.CONTROLS
var _row := 0
var _slot := 0         # first or second key of an action
var _waiting := false  # listening for a new key
var _leaving := false

## One Dictionary per row of the open tab:
##   { "y", "h", "label": Label, and one of
##     "action" + "keys": [Label, Label]
##     "value": Label + "text": Callable + "step": Callable(dir)
##     "pips": VolumePips
##     "press": Callable }
var _rows: Array = []
var _page: Control
var _tab_labels: Array[Label] = []
var _sample: Label
var _hint: Label
var _status: Label


func _ready() -> void:
	GameState.mode = GameState.Mode.MENU
	add_child(FleshBackground.new())
	var title := _label(self, "SETTINGS", Vector2(0, 0), 320, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", preload("res://assets/fonts/Silkscreen-Bold.ttf"))
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Palette.BLOOD)
	for i in TABS.size():
		_tab_labels.append(_label(self, TABS[i], Vector2(TAB_X + i * TAB_W, TAB_Y), TAB_W, HORIZONTAL_ALIGNMENT_CENTER))
	# Bottom line: key hints, or a status message, or a text-size sample.
	_hint = _label(self, "", Vector2(0, 170), 320, HORIZONTAL_ALIGNMENT_CENTER)
	_hint.add_theme_color_override("font_color", Palette.SCAR.lightened(0.15))
	_status = _label(self, "", Vector2(0, 170), 320, HORIZONTAL_ALIGNMENT_CENTER)
	_sample = Fonts.body("At least the pay is good.", Palette.FLESH_LIT)
	_sample.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sample.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_sample.position = Vector2(0, 150)
	_sample.size = Vector2(320, 29)
	add_child(_sample)
	open_tab(Tab.CONTROLS)


func _label(parent: Node, text: String, pos: Vector2, width: float, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(width, ROW_H)
	l.horizontal_alignment = align
	parent.add_child(l)
	return l


# --- building a tab -------------------------------------------------------

func open_tab(tab: int) -> void:
	_tab = posmod(tab, TABS.size()) as Tab
	_waiting = false
	_say("")
	if _page:
		_page.queue_free()
	_page = Control.new()
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_page)
	_rows = []
	_build_rows()
	_slot = 0
	if _row != ON_TABS:
		_row = 0
	_hint.text = "ENTER  CHANGE     DEL  CLEAR 2ND KEY     ESC  BACK" if _tab == Tab.CONTROLS else "LEFT/RIGHT  CHANGE     TAB  NEXT PAGE     ESC  BACK"


func _build_rows() -> void:
	match _tab:
		Tab.CONTROLS:
			for action in InputManager.get_actions():
				_keys(action)
			_button("RESET TO DEFAULTS", func():
				InputManager.reset_to_defaults()
				_say("DEFAULTS RESTORED"))
		Tab.DISPLAY:
			_choice("SCREEN", DisplayManager.label, func(_dir): DisplayManager.toggle())
			_choice("TEXT SIZE", func(): return DisplayManager.text_size, DisplayManager.cycle_text_size)
		Tab.SOUND:
			for id in AudioManager.VOLUMES:
				_volume(id)
	_button("BACK", _go_back)


## Adds a row under the last one; `h` is its height.
func _add(text: String, h: int, extra: Dictionary, centred := false) -> Dictionary:
	var y: float = ROW_Y if _rows.is_empty() else _rows.back().y + _rows.back().h
	if centred and not _rows.is_empty() and not _rows.back().has("press"):
		y += 3 if _tab == Tab.CONTROLS else 8
	var row := { "y": y, "h": h }
	row.label = _label(_page, text, Vector2(0 if centred else COL_LABEL, y), 320 if centred else 140,
		HORIZONTAL_ALIGNMENT_CENTER if centred else HORIZONTAL_ALIGNMENT_LEFT)
	row.merge(extra)
	_rows.append(row)
	return row


func _keys(action: String) -> void:
	var row := _add(InputManager.get_label(action).to_upper(), ROW_H, { "action": action })
	row.keys = [
		_label(_page, "", Vector2(COL_KEY[0], row.y), KEY_W, HORIZONTAL_ALIGNMENT_CENTER),
		_label(_page, "", Vector2(COL_KEY[1], row.y), KEY_W, HORIZONTAL_ALIGNMENT_CENTER),
	]


## text() gives the current value, step(dir) moves to the next one.
func _choice(text: String, value: Callable, step: Callable) -> void:
	var row := _add(text, 18, { "text": value, "step": step })
	row.value = _label(_page, "", Vector2(COL_KEY[0], row.y), KEY_W * 2 + 4, HORIZONTAL_ALIGNMENT_CENTER)


func _volume(id: String) -> void:
	var row := _add(id.to_upper(), 18, { "step": func(dir): VolumePips.step(id, dir) })
	row.pips = VolumePips.make(id, Vector2(COL_KEY[0] + 22, row.y))
	_page.add_child(row.pips)


func _button(text: String, press: Callable) -> void:
	_add(text, ROW_H, { "press": press }, true)


# --- drawing --------------------------------------------------------------

func _process(_delta: float) -> void:
	var beat := Heartbeat.intensity()
	var lit := Palette.FLESH_LIT.lerp(Palette.BLOOD_LIT, beat * 0.35)
	for i in TABS.size():
		var open := i == _tab
		var c := Palette.BLOOD_LIT if open else Palette.FLESH
		_tab_labels[i].text = "< %s >" % TABS[i] if open and _row == ON_TABS else TABS[i]
		_tab_labels[i].add_theme_color_override("font_color", lit if open and _row == ON_TABS else c)
	var sizing := false
	for i in _rows.size():
		var row: Dictionary = _rows[i]
		var on := i == _row
		var col := Palette.FLESH_LIT if on else Palette.FLESH
		if row.has("press"):
			col = lit if on else Palette.FLESH
		row.label.add_theme_color_override("font_color", col)
		if row.has("keys"):
			_show_keys(row, on, beat, lit)
		elif row.has("value"):
			row.value.text = "< %s >" % row.text.call() if on else row.text.call()
			row.value.add_theme_color_override("font_color", lit if on else Palette.FLESH)
			sizing = sizing or (on and row.label.text == "TEXT SIZE")
		elif row.has("pips"):
			row.pips.lit = on
	# Only one thing on the bottom line at a time.
	_sample.visible = sizing and _status.text == ""
	if _sample.visible:
		Fonts.restyle_body(_sample)
	_hint.visible = not _sample.visible and _status.text == ""


func _show_keys(row: Dictionary, on_row: bool, beat: float, lit: Color) -> void:
	var keys := InputManager.get_keys(row.action)
	for s in 2:
		var l: Label = row.keys[s]
		var on_cell := on_row and s == _slot
		if on_cell and _waiting:
			l.text = "< ? >"
			l.add_theme_color_override("font_color", Palette.BLOOD.lerp(Palette.BLOOD_LIT, beat))
			continue
		l.text = InputManager.key_name(keys[s]).to_upper() if s < keys.size() else "-"
		l.add_theme_color_override("font_color", lit if on_cell else (Palette.FLESH if s < keys.size() else Palette.SCAR))


# --- mouse ----------------------------------------------------------------

## Row and key slot under the mouse, or row -2 for nothing.
func _cell_at(p: Vector2) -> Vector2i:
	for i in _rows.size():
		var row: Dictionary = _rows[i]
		if p.y >= row.y - 1 and p.y < row.y + row.h - 1 and p.x >= COL_LABEL - 8 and p.x <= 312:
			return Vector2i(i, 1 if row.has("keys") and p.x >= COL_KEY[1] - 4 else 0)
	return Vector2i(-2, 0)


func _tab_at(p: Vector2) -> int:
	if p.y < TAB_Y - 1 or p.y >= TAB_Y + ROW_H + 1 or p.x < TAB_X or p.x >= TAB_X + TAB_W * TABS.size():
		return -1
	return int((p.x - TAB_X) / TAB_W)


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
	var p: Vector2 = make_input_local(event).position
	var tab := _tab_at(p)
	if tab >= 0 and Overlay.is_left_click(event):
		get_viewport().set_input_as_handled()
		AudioManager.sfx("ui_select")
		open_tab(tab)
		return
	var cell := _cell_at(p)
	if cell.x < 0:
		return
	if event is InputEventMouseMotion:
		_select(cell.x)
		_slot = cell.y
	elif Overlay.is_left_click(event):
		get_viewport().set_input_as_handled()
		_select(cell.x)
		_slot = cell.y
		if _rows[_row].has("pips"):
			_rows[_row].pips.click(event)
		else:
			_activate()


func _input(event: InputEvent) -> void:
	if not _leaving and event is InputEventMouse:
		_mouse(event)


# --- keys -----------------------------------------------------------------

func _select(row: int) -> void:
	if row != _row:
		_status.text = ""
		_row = row
		AudioManager.sfx("ui_move")


func _unhandled_input(event: InputEvent) -> void:
	if _leaving or event is InputEventMouse:
		return
	if not (event is InputEventKey) or not event.pressed or event.is_echo():
		return
	if event.physical_keycode == KEY_F11:
		return  # fullscreen, see DisplayManager
	get_viewport().set_input_as_handled()
	if _waiting:
		_capture(event)
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_go_back()
	elif event.physical_keycode == KEY_TAB:
		AudioManager.sfx("ui_move")
		open_tab(_tab + 1)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("dialogue_up"):
		_select(_row - 1 if _row > ON_TABS else _rows.size() - 1)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("dialogue_down"):
		_select(_row + 1 if _row < _rows.size() - 1 else ON_TABS)
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_sideways(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_sideways(1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("dialogue_confirm"):
		_activate()
	elif event.physical_keycode == KEY_DELETE or event.physical_keycode == KEY_BACKSPACE:
		if _row >= 0 and _rows[_row].has("keys"):
			if InputManager.clear_key(_rows[_row].action, _slot):
				_say("KEY CLEARED")
			else:
				_say("THE FIRST KEY CAN'T BE EMPTY")


func _sideways(dir: int) -> void:
	if _row == ON_TABS:
		AudioManager.sfx("ui_move")
		open_tab(_tab + dir)
	elif _rows[_row].has("step"):
		_rows[_row].step.call(dir)
	else:
		_slot = 0 if dir < 0 else 1


func _activate() -> void:
	if _row == ON_TABS:
		_select(0)
		return
	var row: Dictionary = _rows[_row]
	if row.has("keys"):
		_slot = mini(_slot, InputManager.get_keys(row.action).size())
		_waiting = true
		_say("PRESS A KEY FOR %s" % InputManager.get_label(row.action).to_upper())
	elif row.has("press"):
		AudioManager.sfx("ui_select")
		row.press.call()
	elif row.has("value"):
		AudioManager.sfx("ui_move")
		row.step.call(1)


func _capture(event: InputEventKey) -> void:
	_waiting = false
	var key := event.physical_keycode if event.physical_keycode != 0 else event.keycode
	var action: String = _rows[_row].action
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
