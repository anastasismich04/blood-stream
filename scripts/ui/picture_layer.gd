class_name PictureLayer
extends Control
## Cutscene pictures: the whole screen, under the text box.
##
## A line of dialogue can carry "picture": "name". The picture comes up with
## that line and stays until another line changes it; "picture": "" goes back
## to the room, "black" is just the dark. When the conversation ends the last
## one fades away, unless `keep` is on (for scenes that go on without words).
## Files: assets/ui/closeups/<name>.png, 320x180. Drawn by
## tools/generate_cutscenes.gd until there is hand-made art.

const DIR := "res://assets/ui/closeups/"
const FADE := 0.7
## What a shot looks like, for one moment.
const SHOT := Color("f4e8c8")

## Leave the last picture up between two conversations.
var keep := false
## The picture on screen ("" = none).
var current := ""

var _shown: Control
var _flash: ColorRect
var _t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # in the tree, anchors alone would keep it 0x0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash = _cover(Color.WHITE)
	_flash.visible = false
	add_child(_flash)
	DialogueManager.picture_changed.connect(show_picture)
	DialogueManager.dialogue_ended.connect(func(_id):
		if not keep:
			show_picture(""))
	SceneRouter.covered.connect(func(_path): clear())


static func exists(id: String) -> bool:
	return id in ["", "black"] or ResourceLoader.exists(DIR + id + ".png")


## fade 0 = a cut.
func show_picture(id: String, fade := FADE) -> void:
	if id == current:
		return
	if not exists(id):
		push_error("PictureLayer: no picture %s" % id)
		id = ""
	current = id
	var before := _shown
	_shown = null
	if id != "":
		_shown = _cover(Color.BLACK) if id == "black" else _picture(id)
		add_child(_shown)
		move_child(_flash, -1)
	if fade <= 0.0:
		if before:
			before.queue_free()
		return
	var tw := create_tween()
	if _shown:
		_shown.modulate.a = 0.0
		tw.tween_property(_shown, "modulate:a", 1.0, fade)
	elif before:
		tw.tween_property(before, "modulate:a", 0.0, fade)
	else:
		tw.kill()
	if before:
		tw.tween_callback(before.queue_free)


## Everything off, at once.
func clear() -> void:
	keep = false
	show_picture("", 0.0)


## The whole screen in one colour for a moment: a shot.
func flash(c := SHOT, seconds := 0.07) -> void:
	_flash.color = c
	_flash.visible = true
	await get_tree().create_timer(seconds).timeout
	_flash.visible = false


## Lamps are never quite still.
func _process(delta: float) -> void:
	if _shown is TextureRect:
		_t += delta
		var v := 0.965 + 0.035 * sin(_t * 7.3) * sin(_t * 3.1)
		_shown.self_modulate = Color(v, v, v)


func _picture(id: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load(DIR + id + ".png")
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _cover(c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
