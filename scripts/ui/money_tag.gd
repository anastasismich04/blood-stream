class_name MoneyTag
extends Control
## Small purse in the top left corner. Shows up when money moves, and
## stays while a conversation is offering something with a price.

var _bg: ColorRect
var _label: Label
var _change: Label
var _left := 0.0
var _pricing := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(6, 6)
	modulate.a = 0.0
	_bg = ColorRect.new()
	_bg.color = Color(Palette.VOID, 0.85)
	add_child(_bg)
	_label = Fonts.ui("", Palette.FLESH_LIT)
	_label.position = Vector2(4, 1)
	add_child(_label)
	_change = Fonts.ui("", Palette.BLOOD_LIT)
	_change.position = Vector2(4, 11)
	add_child(_change)
	Wallet.changed.connect(_on_changed)
	DialogueManager.line_shown.connect(func(_s, _t, choices):
		_pricing = choices.any(func(c): return c.get("priced", false))
		if _pricing and _left <= 0.0:
			_show(0))
	DialogueManager.dialogue_ended.connect(func(_id): _pricing = false)


func _on_changed(_amount: int, by: int) -> void:
	_left = 3.0
	_show(by)


func _show(by: int) -> void:
	_label.text = Wallet.text().to_upper()
	_change.text = "" if by == 0 else "%+d" % by
	_change.add_theme_color_override("font_color", Palette.BONE if by > 0 else Palette.BLOOD_LIT)
	_bg.size = Vector2(_label.get_minimum_size().x + 8, 12 if by == 0 else 22)


func is_shown() -> bool:
	return _pricing or _left > 0.0


func _process(delta: float) -> void:
	_left = maxf(0.0, _left - delta)
	modulate.a = move_toward(modulate.a, 1.0 if is_shown() else 0.0, delta * 5.0)
