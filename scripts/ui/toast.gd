class_name Toast
extends Control
## Short notice at the top of the screen ("Contract added").

var _label: Label
var _bg: ColorRect
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(0, 6)
	size = Vector2(320, 20)
	_bg = ColorRect.new()
	_bg.color = Color(Palette.VOID, 0.85)
	_bg.size = Vector2(200, 20)
	add_child(_bg)
	_label = Fonts.body("", Palette.FLESH_LIT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.position = Vector2(0, -1)
	_label.size = Vector2(320, 20)
	add_child(_label)
	modulate.a = 0.0


func show_text(text: String, seconds := 3.5) -> void:
	_label.text = text
	Fonts.restyle_body(_label)
	var h := Fonts.body_font_h() + 2
	_bg.size.y = h
	_label.size.y = h
	var w := _label.get_minimum_size().x + 16
	_bg.size.x = w
	_bg.position.x = floorf((320 - w) / 2.0)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.2)
	_tween.tween_interval(seconds)
	_tween.tween_property(self, "modulate:a", 0.0, 0.6)


func current_text() -> String:
	return _label.text if modulate.a > 0.0 else ""
