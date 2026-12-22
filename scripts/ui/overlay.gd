class_name Overlay
extends Control
## Base for full-screen screens opened over the game (inventory, document,
## pause). GameUI keeps them in a stack and only the top one gets input.

signal closed

var is_open := false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Called by GameUI. Override _on_open to fill the screen.
func open(args: Dictionary = {}) -> void:
	is_open = true
	visible = true
	_on_open(args)


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	_on_close()
	closed.emit()


## True = this overlay is the one receiving input.
func set_top(_is_top: bool) -> void:
	pass


## Return true if the event was used.
func handle_input(_event: InputEvent) -> bool:
	return false


func _on_open(_args: Dictionary) -> void:
	pass


func _on_close() -> void:
	pass


static func is_close_event(event: InputEvent) -> bool:
	return event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or is_right_click(event)


static func is_right_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT


static func is_left_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT


static func dim_rect(alpha := 0.85) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(Palette.VOID, alpha)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Dark panel with a thin flesh-coloured border.
static func panel(rect: Rect2) -> Control:
	var outer := ColorRect.new()
	outer.color = Color("3a1c1c")
	outer.position = rect.position
	outer.size = rect.size
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := ColorRect.new()
	inner.color = Color(Palette.VOID, 0.96)
	inner.position = Vector2.ONE
	inner.size = rect.size - Vector2(2, 2)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(inner)
	return outer
