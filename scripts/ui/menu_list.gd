class_name MenuList
extends Control
## Vertical menu for keyboard and mouse. Skips disabled items, wraps around.
## Mouse: hovering an item selects it, left click picks it.
## Reused by the main menu, confirm prompts and (later) the pause menu.
## Arrow keys always work, even if the player rebinds dialogue keys,
## so nobody can lock themselves out of a menu.

signal activated(index: int)
signal selection_changed(index: int)

@export var line_height := 12
## Left-aligned lists (inventory) put the marker on the left only.
@export var align_left := false
@export var font: Font = null        # null = theme font (Silkscreen 8)
@export var font_size := 0           # 0 = theme size
@export var color_normal := Palette.FLESH
@export var color_selected := Palette.FLESH_LIT
@export var color_disabled := Palette.SCAR
@export var color_marker := Palette.BLOOD
@export var color_marker_lit := Palette.BLOOD_LIT

var selected := -1
var active := true

var _items: Array = []         # [{ "text": String, "enabled": bool }]
var _labels: Array[Label] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_items(items: Array) -> void:
	for l in _labels:
		l.queue_free()
	_labels.clear()
	_items = items.duplicate(true)
	for i in _items.size():
		var l := Label.new()
		l.text = _items[i].text
		if font:
			l.add_theme_font_override("font", font)
		if font_size > 0:
			l.add_theme_font_size_override("font_size", font_size)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if align_left else HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(8 if align_left else 0, i * line_height)
		l.size = Vector2(size.x - (8 if align_left else 0), line_height)
		add_child(l)
		_labels.append(l)
	selected = -1
	_select_first()


func set_item_enabled(index: int, enabled: bool) -> void:
	_items[index].enabled = enabled
	if not enabled and selected == index:
		move(1)


func is_item_enabled(index: int) -> bool:
	return _items[index].enabled


func select(index: int) -> void:
	if index >= 0 and index < _items.size() and _items[index].enabled and index != selected:
		selected = index
		selection_changed.emit(selected)


func move(dir: int) -> void:
	var n := _items.size()
	if n == 0:
		return
	var i := selected
	for _step in n:
		i = posmod(i + dir, n)
		if _items[i].enabled:
			if i != selected:
				AudioManager.sfx("ui_move")
			select(i)
			return


func _select_first() -> void:
	for i in _items.size():
		if _items[i].enabled:
			select(i)
			return


## Index of the item under a mouse event, or -1. Only the text itself
## (plus a little margin) counts, not the whole empty row.
func item_at(event: InputEventMouse) -> int:
	var p: Vector2 = make_input_local(event).position
	if p.y < 0:
		return -1
	var i := int(p.y / line_height)
	if i >= _labels.size():
		return -1
	var label := _labels[i]
	var w := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		label.get_theme_font_size("font_size")).x
	var x0 := 0.0 if align_left else size.x / 2.0 - w / 2.0 - 10
	var x1 := (label.position.x + w + 6) if align_left else size.x / 2.0 + w / 2.0 + 10
	return i if p.x >= x0 and p.x <= x1 else -1


## Mouse handling, also called by owners that route input themselves
## (dialogue choices). Returns true when a click picked an item.
func handle_mouse(event: InputEvent) -> bool:
	if not (event is InputEventMouse) or not is_visible_in_tree():
		return false
	var i := item_at(event)
	if i < 0 or not _items[i].enabled:
		return false
	if event is InputEventMouseMotion:
		if i != selected:
			AudioManager.sfx("ui_move")
		select(i)
		return false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select(i)
		AudioManager.sfx("ui_select")
		activated.emit(i)
		return true
	return false


## Mouse comes in through _input, before full-screen backgrounds can
## swallow it.
func _input(event: InputEvent) -> void:
	if active and event is InputEventMouse and handle_mouse(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not active or not is_visible_in_tree() or event.is_echo():
		return
	if event is InputEventMouse:
		return  # handled in _input
	if event.is_action_pressed("dialogue_up") or event.is_action_pressed("ui_up"):
		move(-1)
	elif event.is_action_pressed("dialogue_down") or event.is_action_pressed("ui_down"):
		move(1)
	elif event.is_action_pressed("dialogue_confirm") or event.is_action_pressed("ui_accept"):
		if selected >= 0:
			AudioManager.sfx("ui_select")
			activated.emit(selected)
	else:
		return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var beat := Heartbeat.intensity()
	for i in _labels.size():
		var col: Color
		if not _items[i].enabled:
			col = color_disabled
		elif i == selected:
			col = color_selected.lerp(color_marker_lit, beat * 0.35)
		else:
			col = color_normal
		_labels[i].add_theme_color_override("font_color", col)
	queue_redraw()


func _draw() -> void:
	if selected < 0 or selected >= _labels.size():
		return
	# Small drop-shaped marker either side of the selected item.
	var label := _labels[selected]
	var font := label.get_theme_font("font")
	var fsize := label.get_theme_font_size("font_size")
	var w := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var cx := size.x / 2.0
	var y := label.position.y + floorf(line_height / 2.0) - 2
	var col := color_marker.lerp(color_marker_lit, Heartbeat.intensity())
	var xs := [0.0] if align_left else [floorf(cx - w / 2.0) - 8, floorf(cx + w / 2.0) + 5]
	for x in xs:
		draw_rect(Rect2(x + 1, y, 1, 1), col)
		draw_rect(Rect2(x, y + 1, 3, 2), col)
		draw_rect(Rect2(x + 1, y + 3, 1, 1), col)
