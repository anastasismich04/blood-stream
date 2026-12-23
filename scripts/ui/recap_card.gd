class_name RecapCard
extends Overlay
## "Where was I?": shown once after Continue. Any confirm, click or Escape
## closes it. The words come from Questions.recap().

const WIDTH := 252.0
const MAX_HEIGHT := 124.0

var _panel: Control
var _title: Label
var _text: Label
var _hint: Label


func _ready() -> void:
	add_child(Overlay.dim_rect(0.6))
	_panel = Overlay.panel(Rect2(0, 0, WIDTH, MAX_HEIGHT))
	add_child(_panel)
	_title = Fonts.label("WHERE WAS I?", Fonts.UI_BOLD, 16, Palette.BLOOD)
	add_child(_title)
	_text = Fonts.body("", Palette.BONE)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size = Vector2(WIDTH - 20, 10)
	add_child(_text)
	_hint = Fonts.ui("", Palette.FLESH)
	add_child(_hint)


func _on_open(_args: Dictionary) -> void:
	var now := Questions.recap()
	Fonts.restyle_body(_text)
	_text.text = "%s\nNext: %s" % [now.get("last", ""), now.get("next", "")]
	_hint.text = "%s GO ON" % InputManager.key_name(InputManager.get_keys("dialogue_confirm")[0]).to_upper()
	# as tall as its words, in the middle of the screen
	var words := _text.get_minimum_size().y
	var box := Vector2(WIDTH, words + 46)
	var at := ((Vector2(320, 180) - box) / 2.0).round()
	_panel.position = at
	_panel.size = box
	(_panel.get_child(0) as Control).size = box - Vector2(2, 2)
	_title.position = at + Vector2(10, 5)
	_text.position = at + Vector2(10, 26)
	_text.size.y = words
	_hint.position = at + Vector2(10, box.y - 14)


## Does it all fit? (checked by the tests)
func fits() -> bool:
	return _panel.size.y <= MAX_HEIGHT and _text.position.y + _text.get_minimum_size().y <= _hint.position.y + 1.0


func handle_input(event: InputEvent) -> bool:
	if Overlay.is_close_event(event) or Overlay.is_left_click(event) \
			or event.is_action_pressed("dialogue_confirm") or event.is_action_pressed("ui_accept"):
		close()
		return true
	return false
