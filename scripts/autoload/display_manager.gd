extends Node
## Window vs fullscreen. Saved with the other settings. F11 toggles.
## The game draws at 320x180 and scales up by whole steps, so a bigger
## window (or fullscreen) means bigger, crisper pixels.

signal changed

const SECTION := "video"

var fullscreen := false


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(InputManager.settings_path) == OK:
		fullscreen = bool(cfg.get_value(SECTION, "fullscreen", false))
	_apply()


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply()
	var cfg := ConfigFile.new()
	cfg.load(InputManager.settings_path)  # keep other sections
	cfg.set_value(SECTION, "fullscreen", fullscreen)
	cfg.save(InputManager.settings_path)
	changed.emit()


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
