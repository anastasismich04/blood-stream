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
## Jersey 10 at 2x: crisp, and big enough to read comfortably.
const BODY_SIZE := 20
const BODY_SMALL := 10
const HEADING_SIZE := 18


static func label(text: String, font: Font, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func body(text: String, color: Color = Palette.FLESH_LIT) -> Label:
	var l := label(text, BODY, BODY_SIZE, color)
	l.add_theme_constant_override("line_spacing", -5)
	return l


static func ui(text: String, color: Color = Palette.FLESH) -> Label:
	return label(text, UI, UI_SIZE, color)
