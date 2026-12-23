class_name SoundScreen
extends Overlay
## Volumes, opened from the pause menu, so they can be set while playing.

const LINE := 18
const TOP := Vector2(56, 78)

var _list: MenuList
var _pips: Array[VolumePips] = []


func _ready() -> void:
	add_child(Overlay.dim_rect(1.0))
	var title := Fonts.label("SOUND", Fonts.UI_BOLD, 24, Palette.BLOOD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 34)
	title.size = Vector2(320, 32)
	add_child(title)
	_list = MenuList.new()
	_list.align_left = true
	_list.line_height = LINE
	_list.position = TOP
	_list.size = Vector2(120, LINE * 5)
	add_child(_list)
	var items: Array = []
	for i in AudioManager.VOLUMES.size():
		var id: String = AudioManager.VOLUMES[i]
		items.append({ "text": id.to_upper(), "enabled": true })
		var p := VolumePips.make(id, TOP + Vector2(120, i * LINE + 5))
		add_child(p)
		_pips.append(p)
	items.append({ "text": "BACK", "enabled": true })
	_list.set_items(items)
	_list.active = false
	_list.activated.connect(func(i):
		if i == _pips.size():
			close())
	_list.selection_changed.connect(func(_i): _light())


func _on_open(_args: Dictionary) -> void:
	_list.select(0)
	_light()


func set_top(is_top: bool) -> void:
	_list.active = is_top


func _light() -> void:
	for i in _pips.size():
		_pips[i].lit = i == _list.selected


func handle_input(event: InputEvent) -> bool:
	if Overlay.is_close_event(event):
		close()
		return true
	if event is InputEventMouse:
		for i in _pips.size():
			if event is InputEventMouseMotion and Rect2(_pips[i].position, _pips[i].size).has_point(_pips[i].get_parent().make_input_local(event).position):
				_list.select(i)
			elif Overlay.is_left_click(event) and _pips[i].click(event):
				_list.select(i)
				return true
		return false
	var dir := 0
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		dir = -1
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		dir = 1
	if dir != 0 and _list.selected < _pips.size():
		VolumePips.step(_pips[_list.selected].id, dir)
		return true
	return false
