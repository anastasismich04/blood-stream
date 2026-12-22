class_name DocumentViewer
extends Overlay
## Shows a physical document from res://data/documents/<id>.json.
##
## { "heading": "Notice of Contract", "subheading": "...",
##   "body": [ { "label": "TARGET", "text": "..." }, { "text": "plain paragraph" } ],
##   "signature": "...", "seal": true }

const DOC_DIR := "res://data/documents/"
const PAPER := preload("res://assets/ui/document_paper.png")
const SEAL := preload("res://assets/ui/wax_seal.png")
const PAPER_POS := Vector2(12, 4)
const PAPER_W := 296.0
const SCROLL_LINES := 3
const BODY_SPACE := 113  # room on the paper for body text, in pixels
const INK := Color("2a1810")
const INK_RED := Color("6e1218")
const INK_FADED := Color("8f7c60")

var document_id := ""

var _paper: TextureRect
var _heading: Label
var _sub: Label
var _body: RichTextLabel
var _seal: TextureRect
var _more: Label
var _hint: Label
var _line := 0


func _ready() -> void:
	add_child(Overlay.dim_rect(0.8))
	_paper = TextureRect.new()
	_paper.texture = PAPER
	_paper.position = PAPER_POS
	add_child(_paper)

	_heading = Fonts.label("", Fonts.HEADING, Fonts.HEADING_SIZE, INK)
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading.position = Vector2(0, 4)
	_heading.size = Vector2(PAPER_W, 20)
	_paper.add_child(_heading)

	_sub = Fonts.label("", Fonts.BODY, Fonts.BODY_SMALL, INK_FADED)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.position = Vector2(0, 24)
	_sub.size = Vector2(PAPER_W, 10)
	_paper.add_child(_sub)

	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.scroll_active = false  # we scroll by hand, no visible bar
	_body.position = Vector2(14, 37)
	_body.add_theme_font_override("normal_font", Fonts.BODY)
	_body.add_theme_color_override("default_color", INK)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.add_child(_body)

	_seal = TextureRect.new()
	_seal.texture = SEAL
	_seal.position = Vector2(PAPER_W - 30, 149)
	_paper.add_child(_seal)

	_more = Fonts.label("", Fonts.UI, Fonts.UI_SIZE, INK_RED)
	_more.position = Vector2(14, 151)
	_paper.add_child(_more)

	_hint = Fonts.label("", Fonts.UI, Fonts.UI_SIZE, INK_FADED)
	_hint.position = Vector2(14, 161)
	_paper.add_child(_hint)


func _on_open(args: Dictionary) -> void:
	document_id = str(args.get("id", ""))
	_fit_body()
	var doc := load_document(document_id)
	_heading.text = str(doc.get("heading", ""))
	_sub.text = str(doc.get("subheading", ""))
	_seal.visible = bool(doc.get("seal", false))
	var bb := ""
	for part in doc.get("body", []):
		if part.has("label"):
			bb += "[color=#%s]%s[/color]  " % [INK_RED.to_html(false), str(part.label).to_upper()]
		bb += str(part.get("text", "")) + "\n"
	if doc.has("signature"):
		bb += "[right]%s[/right]" % doc.signature
	_body.text = bb
	_line = 0
	_body.scroll_to_line(0)
	var close_key := InputManager.key_name(InputManager.get_keys("pause")[0]).to_upper()
	_hint.text = "%s CLOSE" % close_key
	# Paper slides up into view.
	_paper.position = PAPER_POS + Vector2(0, 8)
	_paper.modulate.a = 0.0
	var tw := create_tween().set_parallel()
	tw.tween_property(_paper, "position", PAPER_POS, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_paper, "modulate:a", 1.0, 0.2)
	_update_more.call_deferred()


## Body text follows the text-size setting. Its box holds a whole number
## of lines, so scrolling never shows half a line.
func _fit_body() -> void:
	_body.add_theme_font_size_override("normal_font_size", Fonts.body_size)
	_body.add_theme_constant_override("line_separation", Fonts.body_spacing())
	_body.add_theme_constant_override("paragraph_separation", maxi(2, Fonts.body_size / 5))
	_body.size = Vector2(PAPER_W - 28, BODY_SPACE)


static func load_document(id: String) -> Dictionary:
	var path := DOC_DIR + id + ".json"
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("DocumentViewer: missing or bad document %s" % path)
		return { "heading": "?", "body": [ { "text": "(missing document: %s)" % id } ] }
	return parsed


## Scroll by whole lines so no line is ever cut in half.
func _scroll(dir: int) -> void:
	_line = clampi(_line + dir, 0, _max_line())
	_body.scroll_to_line(_line)
	_clip()
	_update_more()


## Bottom of line k, measured from the top of line `from`.
func _bottom(from: int, k: int) -> float:
	return _body.get_line_offset(k) - _body.get_line_offset(from) + Fonts.body_font_h()


## Cut the visible area at the last line that fits whole.
func _clip() -> void:
	var h := float(Fonts.body_font_h())
	for k in range(_line, _body.get_line_count()):
		var b := _bottom(_line, k)
		if b > BODY_SPACE:
			break
		h = b
	_body.size.y = ceilf(h)


## First line from which everything left fits on the paper.
func _max_line() -> int:
	var last := _body.get_line_count() - 1
	for start in range(0, last + 1):
		if _bottom(start, last) <= BODY_SPACE:
			return start
	return maxi(0, last)


func _update_more() -> void:
	if _line == 0:
		_clip()
	var can_down := _line < _max_line()
	var can_up := _line > 0
	var up := InputManager.key_name(InputManager.get_keys("dialogue_up")[0]).to_upper()
	var down := InputManager.key_name(InputManager.get_keys("dialogue_down")[0]).to_upper()
	_more.text = ("%s MORE BELOW" % down) if can_down else (("%s BACK UP" % up) if can_up else "")


func handle_input(event: InputEvent) -> bool:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_DOWN:
				_scroll(1)
				return true
			MOUSE_BUTTON_WHEEL_UP:
				_scroll(-1)
				return true
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
				close()
				return true
	if event.is_action_pressed("dialogue_down") or event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		_scroll(SCROLL_LINES)
		return true
	if event.is_action_pressed("dialogue_up") or event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		_scroll(-SCROLL_LINES)
		return true
	if Overlay.is_close_event(event) or event.is_action_pressed("interact") \
			or event.is_action_pressed("dialogue_confirm") or event.is_action_pressed("inventory"):
		close()
		return true
	return false
