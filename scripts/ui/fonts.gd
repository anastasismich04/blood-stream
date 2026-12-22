class_name Fonts
extends RefCounted
## Three fonts, three jobs:
##   UI      Silkscreen   menus, labels, prompts (caps)
##   BODY    Jersey 10    anything people read: dialogue, narration, documents
##   HEADING Jacquarda    old-world document headings

const UI := preload("res://assets/fonts/Silkscreen-Regular.ttf")
const UI_BOLD := preload("res://assets/fonts/Silkscreen-Bold.ttf")
const BODY := preload("res://assets/fonts/Jersey10-Regular.ttf")
const HEADING := preload("res://assets/fonts/JacquardaBastarda9-Regular.ttf")

const UI_SIZE := 8
const BODY_SMALL := 10
const HEADING_SIZE := 18

## Reading-text size choices (Settings -> TEXT SIZE). Text is drawn at full
## screen resolution (stretch mode canvas_items), so any size stays crisp.
const TEXT_SIZES := { "SMALL": 10, "MEDIUM": 12, "LARGE": 16 }
const DEFAULT_TEXT_SIZE := "MEDIUM"

## Current reading-text size. Set by DisplayManager from the settings file.
static var body_size := 12


## Gap between lines, tightened in proportion to the size.
static func body_spacing() -> int:
	return -int(round(body_size / 4.0))


## Height of one glyph line at the current size.
static func body_font_h() -> int:
	return int(ceil(BODY.get_height(body_size)))


## Distance from one line's top to the next.
static func body_line_h() -> int:
	return body_font_h() + body_spacing()


## Height that shows exactly n lines.
static func body_lines_h(n: int) -> int:
	return body_line_h() * (n - 1) + body_font_h()


static func label(text: String, font: Font, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func body(text: String, color: Color = Palette.FLESH_LIT) -> Label:
	var l := label(text, BODY, body_size, color)
	l.add_theme_constant_override("line_spacing", body_spacing())
	return l


## Re-apply the current reading size to a label made by body().
static func restyle_body(l: Label) -> void:
	l.add_theme_font_size_override("font_size", body_size)
	l.add_theme_constant_override("line_spacing", body_spacing())


static func ui(text: String, color: Color = Palette.FLESH) -> Label:
	return label(text, UI, UI_SIZE, color)
