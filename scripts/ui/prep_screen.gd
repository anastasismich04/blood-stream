class_name PrepScreen
extends Overlay
## Derrick's desk: everything he has to work with, one tab per subject.
## Up/down picks a tab, left/right turns its cards, confirm uses a card
## (reads the document, or turns a profile over).
## The tabs themselves are defined in PrepSection.

signal read_requested(document_id: String)
signal look_requested(dialogue_id: String)

const MAP := preload("res://assets/ui/city_map.png")
const CARD := Rect2(108, 36, 198, 116)
const PHOTO := Vector2(44, 54)

var sections: Array[PrepSection] = []
var _cards: Array = []
var _card := 0
var _page := 0                    # 0 = front, then the pages on the back
var _back := PackedStringArray()  # the current card's back, page by page
var _list: MenuList
var _title: Label
var _text: Label
var _count: Label
var _hint: Label
var _money: Label
var _map: TextureRect
var _pins: Control
var _photo: TextureRect
var _facts: Label


func _ready() -> void:
	add_child(Overlay.dim_rect(0.7))
	add_child(Overlay.panel(Rect2(8, 8, 304, 164)))
	var head := Fonts.label("THE DESK", Fonts.UI_BOLD, 16, Palette.BLOOD)
	head.position = Vector2(16, 12)
	add_child(head)
	_money = Fonts.ui("", Palette.BONE)
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_money.position = Vector2(200, 18)
	_money.size = Vector2(104, 10)
	add_child(_money)
	var divider := ColorRect.new()
	divider.color = Color("3a1c1c")
	divider.position = Vector2(101, 36)
	divider.size = Vector2(1, 116)
	add_child(divider)

	_list = MenuList.new()
	_list.align_left = true
	_list.line_height = 12
	_list.position = Vector2(14, 38)
	_list.size = Vector2(86, 114)
	_list.active = false
	add_child(_list)
	_list.selection_changed.connect(func(_i): _show_section())
	_list.activated.connect(func(_i): _use_card())

	_map = TextureRect.new()
	_map.texture = MAP
	_map.position = CARD.position
	_map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_map)
	_pins = Control.new()
	_pins.position = CARD.position
	_pins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pins.draw.connect(_draw_pins)
	add_child(_pins)

	_photo = TextureRect.new()
	_photo.position = CARD.position + Vector2(0, 1)
	_photo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_photo)
	_facts = Fonts.ui("", Palette.FLESH)
	_facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_facts.add_theme_constant_override("line_spacing", 0)
	add_child(_facts)

	_title = Fonts.body("")
	add_child(_title)
	_text = Fonts.body("", Palette.BONE)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_text)
	_count = Fonts.ui("", Palette.BLOOD_LIT)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count.size = Vector2(60, 10)
	add_child(_count)
	_hint = Fonts.ui("", Palette.FLESH)
	_hint.position = Vector2(16, 158)
	add_child(_hint)


func _on_open(_args: Dictionary) -> void:
	sections = PrepSection.all()
	Fonts.restyle_body(_title)
	Fonts.restyle_body(_text)
	_money.text = Wallet.text().to_upper()
	var items: Array = []
	for s in sections:
		items.append({ "text": s.title, "enabled": true })
	_list.set_items(items)


func set_top(is_top: bool) -> void:
	_list.active = is_top


func section() -> PrepSection:
	return sections[_list.selected]


func open_section(id: String) -> void:
	for i in sections.size():
		if sections[i].id == id:
			_list.select(i)


func current_card() -> Dictionary:
	return _cards[_card] if _card < _cards.size() else {}


## Does the current card's text fit its space? (checked by the tests)
func card_fits() -> bool:
	if _facts.visible and _facts.position.y + _facts.get_minimum_size().y > CARD.position.y + PHOTO.y + 4.0:
		return false
	return _text.get_minimum_size().y <= _text.size.y + 0.5 \
		and _text.position.y + _text.get_minimum_size().y <= CARD.end.y + 1.0


func _show_section() -> void:
	_cards = section().cards()
	_card = 0
	_page = 0
	_show_card()


func _show_card() -> void:
	var c := current_card()
	_back = _back_pages(c)
	var front: bool = c.has("photo") and _page == 0
	_photo.visible = front
	_facts.visible = front
	var map := section().has_map
	_map.visible = map
	_pins.visible = map
	var y := CARD.position.y + (float(MAP.get_height()) + 2.0 if map else 0.0)
	_title.text = str(c.get("title", ""))
	_title.position = Vector2(CARD.position.x, y)
	_text.text = str(c.get("text", "")) if _page == 0 else _back[_page - 1]
	_text.position = Vector2(CARD.position.x, y + Fonts.body_line_h() + (1 if map else 5))
	if front:
		_photo.texture = load(c.photo)
		_title.position.x += PHOTO.x + 7
		_facts.text = "\n".join(c.facts).to_upper()
		_facts.position = Vector2(_title.position.x, _text.position.y - 1)
		_facts.size = Vector2(CARD.end.x - _facts.position.x, 10)
		# Under the photograph; big text starts a touch higher so four lines fit.
		var under := CARD.position.y + PHOTO.y
		_text.position.y = under + (1.0 if Fonts.body_size >= Fonts.TEXT_SIZES["LARGE"] else 4.0)
	_text.size = Vector2(CARD.size.x, CARD.end.y - _text.position.y)
	_count.visible = _cards.size() > 1
	_count.text = "< %d/%d >" % [_card + 1, _cards.size()]
	# beside a name there is no room for it: down with the hints
	_count.position = Vector2(CARD.end.x - 60, 158.0 if c.has("photo") else y + 1)
	var hint := ""
	var ok := InputManager.key_name(InputManager.get_keys("dialogue_confirm")[0]).to_upper()
	if c.has("document"):
		hint += "%s READ   " % ok
	elif not _back.is_empty():
		hint += "%s TURN OVER   " % ok
	elif c.has("talk"):
		hint += "%s GET UP AND LOOK   " % ok
	if _cards.size() > 1:
		hint += "%s/%s NEXT   " % [InputManager.key_name(InputManager.get_keys("move_left")[0]).to_upper(),
			InputManager.key_name(InputManager.get_keys("move_right")[0]).to_upper()]
	_hint.text = hint + "ESC LEAVE"
	_pins.queue_redraw()


func _back_pages(c: Dictionary) -> PackedStringArray:
	if str(c.get("back", "")) == "":
		return PackedStringArray()
	var room := CARD.size.y - Fonts.body_line_h() - 5
	var lines := 1 + int((room - Fonts.body_font_h()) / Fonts.body_line_h())
	return TextPager.pages(c.back, Fonts.BODY, Fonts.body_size, CARD.size.x - 2, lines)


## Front, then each page of the back, then the front again.
func flip() -> void:
	_page = (_page + 1) % (_back.size() + 1)
	AudioManager.sfx("paper")
	_show_card()


func _turn(by: int) -> void:
	if _cards.size() > 1:
		_card = posmod(_card + by, _cards.size())
		_page = 0
		_show_card()


func _use_card() -> void:
	var c := current_card()
	if c.has("document"):
		read_requested.emit(str(c.document))
	elif not _back.is_empty():
		flip()
	elif c.has("talk"):
		close()
		look_requested.emit(str(c.talk))


func _process(_delta: float) -> void:
	if visible and _pins.visible:
		_pins.queue_redraw()


func _draw_pins() -> void:
	for i in _cards.size():
		if not _cards[i].has("pos"):
			continue
		var at: Vector2 = _cards[i].pos
		if i == _card:
			var c := Palette.BLOOD.lerp(Palette.BLOOD_LIT, Heartbeat.intensity())
			_pins.draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), c, false, 1.0)
			_pins.draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), Palette.BLOOD_LIT)
		else:
			_pins.draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), Palette.BLOOD)


func handle_input(event: InputEvent) -> bool:
	if Overlay.is_close_event(event) or event.is_action_pressed("inventory"):
		close()
		return true
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_turn(-1)
		return true
	if event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_turn(1)
		return true
	if Overlay.is_left_click(event):
		var p: Vector2 = make_input_local(event).position
		if Rect2(_count.position - Vector2(4, 4), _count.size + Vector2(8, 8)).has_point(p):
			var mid := CARD.end.x - _count.get_theme_font("font").get_string_size(
				_count.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.UI_SIZE).x / 2.0
			_turn(-1 if p.x < mid else 1)
		elif section().has_map and Rect2(_map.position, _map.size).has_point(p):
			for i in _cards.size():
				if _cards[i].pos.distance_to(p - _map.position) < 8.0:
					_card = i
			_show_card()
		elif CARD.has_point(p):
			_use_card()
		return true
	return false
