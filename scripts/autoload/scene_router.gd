extends CanvasLayer
## Moves between scenes with a fade to black. Every scene change goes
## through here so transitions stay consistent.

signal transition_started(path: String)
signal transition_finished(path: String)

const DEFAULT_FADE := 0.4

var _fade: ColorRect
var _busy := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	add_child(_fade)


func is_busy() -> bool:
	return _busy


func change_scene(path: String, fade_time: float = DEFAULT_FADE) -> void:
	if _busy:
		return
	if not ResourceLoader.exists(path):
		push_error("SceneRouter: scene not found: %s" % path)
		return
	_busy = true
	transition_started.emit(path)

	await _fade_to(1.0, fade_time)
	get_tree().change_scene_to_file(path)
	# Scene swap is deferred; wait until the new scene is in the tree.
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, fade_time)

	_busy = false
	transition_finished.emit(path)


func _fade_to(alpha: float, time: float) -> void:
	if time <= 0.0:
		_fade.modulate.a = alpha
		return
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, time)
	await tween.finished
