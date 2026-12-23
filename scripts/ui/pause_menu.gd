class_name PauseMenu
extends Overlay
## ESC during play. The world stops listening while this is open.

signal quit_requested
signal sound_requested

var _list: MenuList


func _ready() -> void:
	add_child(Overlay.dim_rect(0.85))
	var title := Fonts.label("PAUSED", Fonts.UI_BOLD, 24, Palette.BLOOD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 44)
	title.size = Vector2(320, 32)
	add_child(title)
	_list = MenuList.new()
	_list.line_height = 20
	_list.font_size = 16
	_list.position = Vector2(0, 88)
	_list.size = Vector2(320, 64)
	add_child(_list)
	_list.set_items([
		{ "text": "RESUME", "enabled": true },
		{ "text": "SOUND", "enabled": true },
		{ "text": "SAVE AND QUIT", "enabled": true },
	])
	_list.activated.connect(func(i):
		if i == 0:
			close()
		elif i == 1:
			sound_requested.emit()
		else:
			quit_requested.emit())


func _on_open(_args: Dictionary) -> void:
	_list.select(0)


func set_top(is_top: bool) -> void:
	_list.active = is_top


func handle_input(event: InputEvent) -> bool:
	if Overlay.is_close_event(event):
		close()
		return true
	return false
