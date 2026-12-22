extends Node
## Window vs fullscreen, and reading-text size. Saved with the other
## settings. F11 toggles fullscreen.
## Art draws at 320x180 and scales up by whole steps; text is drawn at
## full screen resolution, so its size can be anything.

signal changed

const SECTION := "video"

var fullscreen := false
var text_size := Fonts.DEFAULT_TEXT_SIZE


func _ready() -> void:
	load_settings()
	_apply()


func load_settings() -> void:
	fullscreen = false
	text_size = Fonts.DEFAULT_TEXT_SIZE
	var cfg := ConfigFile.new()
	if cfg.load(InputManager.settings_path) == OK:
		if cfg.has_section_key(SECTION, "fullscreen"):
			fullscreen = bool(cfg.get_value(SECTION, "fullscreen"))
		if cfg.has_section_key(SECTION, "text_size"):
			var t := str(cfg.get_value(SECTION, "text_size"))
			if Fonts.TEXT_SIZES.has(t):
				text_size = t
	Fonts.body_size = Fonts.TEXT_SIZES[text_size]


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply()
	_save()
	changed.emit()


func set_text_size(key: String) -> void:
	if not Fonts.TEXT_SIZES.has(key):
		return
	text_size = key
	Fonts.body_size = Fonts.TEXT_SIZES[key]
	_save()
	changed.emit()


## Step through SMALL / MEDIUM / LARGE.
func cycle_text_size(dir: int) -> void:
	var keys: Array = Fonts.TEXT_SIZES.keys()
	var i := (keys.find(text_size) + dir + keys.size()) % keys.size()
	set_text_size(str(keys[i]))


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(InputManager.settings_path)  # keep other sections
	cfg.set_value(SECTION, "fullscreen", fullscreen)
	cfg.set_value(SECTION, "text_size", text_size)
	cfg.save(InputManager.settings_path)


func toggle() -> void:
	set_fullscreen(not fullscreen)


func label() -> String:
	return "FULLSCREEN" if fullscreen else "WINDOW"


func _apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		toggle()
		get_viewport().set_input_as_handled()
