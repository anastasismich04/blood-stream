extends CanvasLayer
## Moves between scenes with a fade to black. Every scene change goes
## through here so transitions stay consistent.

signal transition_started(path: String)
signal transition_finished(path: String)
## The screen is fully dark, and the old scene is about to go.
signal covered(path: String)

const DEFAULT_FADE := 0.4

var _fade: ColorRect
var _busy := false
var _arriving := false  # the new scene is up, the screen is still fading in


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


## Ignored while leaving a scene. While arriving in one it waits its turn:
## the player can already walk then, and may use the next door.
func change_scene(path: String, fade_time: float = DEFAULT_FADE) -> void:
	if not ResourceLoader.exists(path):
		push_error("SceneRouter: scene not found: %s" % path)
		return
	if _arriving:
		await transition_finished
	if _busy:
		return
	_busy = true
	transition_started.emit(path)

	await _fade_to(1.0, fade_time)
	covered.emit(path)
	get_tree().change_scene_to_file(path)
	_arriving = true  # from the first frame: he can walk before we get back here
	# Scene swap is deferred; wait until the new scene is in the tree.
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, fade_time)

	_arriving = false
	_busy = false
	transition_finished.emit(path)


func _fade_to(alpha: float, time: float) -> void:
	if time <= 0.0:
		_fade.modulate.a = alpha
		return
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, time)
	await tween.finished
