class_name EndCard
extends Control
## The last thing on screen: which ending it was and how many have been
## found, then the credits. Any confirm, click or Escape goes on to the next
## page; once the credits are up, Escape goes past the rest of them.
##
## data/story/credits.json is a list of pages, and a page is a list of rows:
##   { "title": "..." }                     the game's name
##   { "role": "...", "names": ["..."] }    who did what
##   { "text": "..." }                      anything else

signal finished

const CREDITS := "res://data/story/credits.json"
const TITLE := 26  # Jacquarda Bastarda 9 is even at multiples of 13
const FADE := 0.8
const WAIT := 0.9  # a key still held from the last line doesn't skip a page
const TOP := 8.0       # a page of credits is centred between these two
const BOTTOM := 156.0
const GAP := 11.0      # between two rows

var page := -1

var _pages: Array[Control] = []
var _hint: Label
var _open := false
var _since := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint = Fonts.ui("", Palette.FLESH)
	_centre(_hint, 164)
	_hint.modulate.a = 0.0
	add_child(_hint)


func show_ending(title: String, found: int, total: int) -> void:
	var name_page := _page()
	_centre(Fonts.label(title, Fonts.HEADING, TITLE, Palette.BLOOD_LIT), 60, name_page)
	_centre(Fonts.ui("%d OF %d ENDINGS FOUND" % [found, total], Palette.BONE), 104, name_page)
	if found < total:
		_centre(Fonts.body("To find another, start a new game.", Palette.BONE), 118, name_page)

	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CREDITS))
	var pages: Array = parsed.pages if typeof(parsed) == TYPE_DICTIONARY else []
	for rows: Array in pages:
		_credits(rows)
	_hint.text = "%s GO ON" % InputManager.key_name(InputManager.get_keys("dialogue_confirm")[0]).to_upper()
	_open = true
	_turn()


func _credits(rows: Array) -> void:
	var on := _page()
	var y := 0.0
	for row: Dictionary in rows:
		var labels: Array[Label] = []
		if row.has("title"):
			labels.append(Fonts.label(row.title, Fonts.HEADING, TITLE, Palette.BLOOD_LIT))
		if row.has("role"):
			labels.append(Fonts.ui(row.role.to_upper(), Palette.BONE))
		for who: String in row.get("names", []):
			labels.append(Fonts.body(who, Palette.FLESH_LIT))
		if row.has("text"):
			labels.append(Fonts.body(row.text, Palette.BONE))
		for l in labels:
			_centre(l, y, on)
			y += l.get_minimum_size().y
		y += GAP
	on.position.y = roundf((TOP + BOTTOM - (y - GAP)) / 2.0)


func _process(delta: float) -> void:
	_since += delta
	_hint.modulate.a = move_toward(_hint.modulate.a, 1.0 if _open and _since > WAIT * 2.0 else 0.0, delta * 2.0)


## Mouse in _input, so nothing under the card swallows the click.
func _input(event: InputEvent) -> void:
	if not _open or _since < WAIT:
		return
	var leave := Overlay.is_close_event(event)
	if leave or Overlay.is_left_click(event) \
			or event.is_action_pressed("dialogue_confirm") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_turn(leave and page > 0)


## The next page, or past all of them.
func _turn(past_all := false) -> void:
	_since = 0.0
	if page >= 0:
		_fade(_pages[page], 0.0)
	page = _pages.size() if past_all else page + 1
	if page < _pages.size():
		_fade(_pages[page], 1.0)
		return
	_open = false
	await get_tree().create_timer(FADE).timeout
	finished.emit()


func _fade(what: Control, alpha: float) -> void:
	create_tween().tween_property(what, "modulate:a", alpha, FADE)


func _page() -> Control:
	var p := Control.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.modulate.a = 0.0
	add_child(p)
	_pages.append(p)
	return p


func _centre(label: Label, y: float, on: Control = null) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, y)
	label.size.x = 320
	if on:
		on.add_child(label)
