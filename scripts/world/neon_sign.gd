class_name NeonSign
extends Node2D
## Glowing sign text, one letter that keeps dying. Put it on a CanvasLayer
## with follow_viewport_enabled so the room's darkness doesn't dim it.

@export var text := "MOTEL"
@export var color := Color("ff4a5a")
@export var font_size := 16
## Index of the letter that misbehaves (-1 = none).
@export var bad_letter := 3
@export var sub_text := ""
@export var sub_color := Color("c8a060")

var _letters: Array[Label] = []
var _next := 1.0
var _dead := 0.0


func _ready() -> void:
	var x := 0.0
	for i in text.length():
		var l := Fonts.label(text[i], Fonts.UI_BOLD, font_size, color)
		l.position = Vector2(x, 0)
		l.add_theme_color_override("font_outline_color", Color(color, 0.35))
		l.add_theme_constant_override("outline_size", 2)
		add_child(l)
		_letters.append(l)
		x += l.get_minimum_size().x
	if sub_text != "":
		var s := Fonts.label(sub_text, Fonts.UI, 8, sub_color)
		s.position = Vector2(floorf((x - s.get_minimum_size().x) / 2.0), font_size + 2)
		add_child(s)


func _process(delta: float) -> void:
	if bad_letter < 0 or bad_letter >= _letters.size():
		return
	_next -= delta
	if _dead > 0.0:
		_dead -= delta
	elif _next <= 0.0:
		_next = randf_range(2.0, 6.0)
		_dead = randf_range(0.1, 1.6)
	var l := _letters[bad_letter]
	l.modulate.a = 0.12 if (_dead > 0.0 and randf() < 0.85) else 1.0
