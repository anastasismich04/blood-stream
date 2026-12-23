class_name DialogueBox
extends Control
## The text box for every conversation and inner monologue.
## Light parchment, blood-red frame, name tab, two lines per page.
## Confirm: finish typing -> next page -> next line. Choices pop up above.
## The box height follows the text size setting (Fonts.body_size).

const CPS := 40.0  # characters per second
const MARGIN := 6           # gap to the screen edges
const PAD := Vector2(9, 4)  # text inset inside the frame
const SCREEN := Vector2(320, 180)
const TEXT_W := SCREEN.x - MARGIN * 2 - PAD.x * 2
const LINES := 2

## Recomputed from the font each time a conversation starts.
var box := Rect2()

const FILL := Color("d8c9b1")
const FILL_SHADE := Color("c4b399")
const INK := Color("24130f")
const FRAME := Color("6e1218")
const FRAME_DARK := Color("120607")
const TAB_TEXT := Color("e8d8c0")

var _text: Label
var _tab: Label
var _choice_panel: Control
var _choice_list: MenuList
var _typing := false
var _chars := 0.0
var _choices: Array = []
var _pages := PackedStringArray()
var _page := 0
var _opened_frame := -1


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_tab = Fonts.label("", Fonts.UI, Fonts.UI_SIZE, TAB_TEXT)
	add_child(_tab)
	_text = Fonts.body("", INK)
	add_child(_text)
	_layout()

	_choice_panel = Control.new()
	_choice_panel.visible = false
	add_child(_choice_panel)

	DialogueManager.dialogue_started.connect(_on_started)
	DialogueManager.line_shown.connect(_on_line)
	DialogueManager.dialogue_ended.connect(_on_ended)


func is_typing() -> bool:
	return _typing


## What the box shows right now (the current page).
func current_text() -> String:
	return _text.text if visible else ""


## Size the box to fit exactly LINES lines at the current text size.
func _layout() -> void:
	var h := Fonts.body_lines_h(LINES) + int(PAD.y) * 2
	box = Rect2(MARGIN, SCREEN.y - MARGIN - h, SCREEN.x - MARGIN * 2, h)
	Fonts.restyle_body(_text)
	_text.position = box.position + PAD
	_text.size = Vector2(TEXT_W, Fonts.body_lines_h(LINES))


func _on_started(_id: String) -> void:
	_layout()
	visible = true
	_opened_frame = Engine.get_process_frames()


func _on_line(speaker: String, text: String, choices: Array) -> void:
	_tab.text = speaker.to_upper()
	_tab.position = box.position + Vector2(8, -14)
	_choices = choices
	_pages = TextPager.pages(text, Fonts.BODY, Fonts.body_size, TEXT_W, LINES)
	_page = 0
	_show_page()


func _show_page() -> void:
	_text.text = _pages[_page] if _page < _pages.size() else ""
	_text.visible_characters = 0
	_chars = 0.0
	_typing = true
	_build_choices()


func _on_ended(_id: String) -> void:
	visible = false
	_choice_panel.visible = false


func _last_page() -> bool:
	return _page >= _pages.size() - 1


func _build_choices() -> void:
	for c in _choice_panel.get_children():
		c.queue_free()
	_choice_list = null
	_choice_panel.visible = false
	if _choices.is_empty() or not _last_page():
		return
	var line_h := Fonts.body_line_h() + 2
	var h := _choices.size() * line_h + 8
	# as wide as the longest answer needs
	var w := 120.0
	for c in _choices:
		w = maxf(w, Fonts.BODY.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.body_size).x + 32)
	w = minf(ceilf(w), box.size.x)
	_choice_panel.add_child(_panel(Rect2(0, 0, w, h)))
	_choice_panel.position = Vector2(box.end.x - w, box.position.y - h - 14)
	_choice_list = MenuList.new()
	_choice_list.align_left = true
	_choice_list.line_height = line_h
	_choice_list.font = Fonts.BODY
	_choice_list.font_size = Fonts.body_size
	_choice_list.color_normal = Color("6a4a40")
	_choice_list.color_selected = INK
	_choice_list.color_disabled = Color("ab9a82")
	_choice_list.color_marker = FRAME
	_choice_list.color_marker_lit = Palette.BLOOD_LIT
	_choice_list.position = Vector2(6, 4)
	_choice_list.size = Vector2(w - 12, h - 8)
	_choice_list.active = false  # GameUI routes input to us instead
	_choice_panel.add_child(_choice_list)
	var items: Array = []
	for c in _choices:
		items.append({ "text": c.text, "enabled": c.get("enabled", true) })
	_choice_list.set_items(items)


## Parchment panel with the same frame as the box.
static func _panel(rect: Rect2) -> Control:
	var outer := ColorRect.new()
	outer.color = FRAME_DARK
	outer.position = rect.position
	outer.size = rect.size
	var mid := ColorRect.new()
	mid.color = FRAME
	mid.position = Vector2(1, 1)
	mid.size = rect.size - Vector2(2, 2)
	outer.add_child(mid)
	var fill := ColorRect.new()
	fill.color = FILL
	fill.position = Vector2(3, 3)
	fill.size = rect.size - Vector2(6, 6)
	outer.add_child(fill)
	for c in [outer, mid, fill]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return outer


func _process(delta: float) -> void:
	if not visible:
		return
	if _typing:
		_chars += CPS * delta
		var before := _text.visible_characters
		_text.visible_characters = int(_chars)
		_murmur(before, _text.visible_characters)
		if _text.visible_characters >= _text.text.length():
			_finish_typing()
	queue_redraw()


## A quiet syllable every few letters, pitched differently for each speaker.
func _murmur(from: int, to: int) -> void:
	for i in range(maxi(from, 0), mini(to, _text.text.length())):
		if i % 4 == 0 and _text.text[i] not in " .,":
			var pitch := 0.75 + (_tab.text.hash() % 60) / 100.0
			AudioManager.sfx("voice", pitch if _tab.text != "DERRICK" else 0.8, 0.07)
			return


func _finish_typing() -> void:
	_typing = false
	_text.visible_characters = -1
	_choice_panel.visible = _choice_list != null


func _draw() -> void:
	var b := box
	draw_rect(b, FRAME_DARK)
	draw_rect(b.grow(-1), FRAME)
	draw_rect(b.grow(-2), FRAME_DARK)
	draw_rect(b.grow(-3), FILL)
	draw_rect(Rect2(b.position + Vector2(3, 3), Vector2(b.size.x - 6, 1)), FILL_SHADE)
	# name tab
	if _tab.text != "":
		var w := _tab.get_minimum_size().x + 8
		var tab := Rect2(b.position + Vector2(4, -13), Vector2(w, 14))
		draw_rect(tab, FRAME_DARK)
		draw_rect(tab.grow(-1), FRAME)
	# "more" arrow, blinking, once the page is fully typed
	if not _typing and _choice_list == null and fmod(Time.get_ticks_msec() / 1000.0, 0.8) < 0.5:
		var x := b.end.x - 12
		var y := b.end.y - 9
		for row in 3:
			draw_rect(Rect2(x + row, y + row, 5 - row * 2, 1), FRAME)


## Called by GameUI while a conversation is running.
func handle_input(event: InputEvent) -> bool:
	if Engine.get_process_frames() == _opened_frame:
		return true  # the key that started the talk shouldn't also skip it
	if event is InputEventMouseMotion:
		if _choice_list and not _typing and _last_page():
			_choice_list.handle_mouse(event)
		return false
	var click := Overlay.is_left_click(event)
	# With choices up, a click only counts on a choice.
	if click and _choice_list and not _typing and _last_page():
		var i := _choice_list.item_at(event)
		if i >= 0 and _choice_list.is_item_enabled(i):
			_choice_list.select(i)
			DialogueManager.choose(_choices[i].index)
		return true
	var confirm := click or event.is_action_pressed("dialogue_confirm") or event.is_action_pressed("ui_accept") \
		or event.is_action_pressed("interact")
	if _typing:
		if confirm:
			_finish_typing()
		return confirm
	if not _last_page():
		if confirm:
			_page += 1
			_show_page()
		return confirm
	if _choice_list:
		if event.is_action_pressed("dialogue_up") or event.is_action_pressed("ui_up"):
			_choice_list.move(-1)
			return true
		if event.is_action_pressed("dialogue_down") or event.is_action_pressed("ui_down"):
			_choice_list.move(1)
			return true
		if confirm:
			DialogueManager.choose(_choices[_choice_list.selected].index)
			return true
		return false
	if confirm:
		DialogueManager.advance()
		return true
	return false
