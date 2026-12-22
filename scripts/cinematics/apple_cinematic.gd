extends Node2D
## Opening: an apple hangs, lets go, falls slowly while narration types out,
## lands in a stream of blood in the grass and sinks out of sight.
## Meaning is never explained. Timing for the words is in
## res://data/narration/apple.json.

const NARRATION := "res://data/narration/apple.json"
const APPLE_TEX := preload("res://assets/sprites/props/apple.png")
const LEAF_TEX := preload("res://assets/sprites/props/leaf.png")

const HANG_POS := Vector2(196, 75)  # apple bottom-centre while hanging
const HANG_TIME := 3.0
const FALL_TIME := 14.4             # slow, dreamlike
const SINK_TIME := 6.0
const HOLD_AFTER := 2.2
const CAM_TOP := 90.0
const CAM_BOTTOM := 270.0

@onready var _stream: BloodStream = $World/BloodStream
@onready var _apple: Sprite2D = $World/Apple
@onready var _leaf: Sprite2D = $World/Leaf
@onready var _camera: Camera2D = $Camera
@onready var _narration: NarrationPlayer = $Overlay/Narration
@onready var _skip: CutsceneSkip = $Overlay/Skip

var _apple_bottom := HANG_POS
var _sink := 0.0          # pixels below the surface
var _hanging := true
var _t := 0.0
var _finished := false
var _data: Dictionary = {}


func _ready() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	_data = JSON.parse_string(FileAccess.get_file_as_string(NARRATION))
	_apple.texture = APPLE_TEX
	_apple.centered = false
	_apple.region_enabled = true
	_leaf.texture = LEAF_TEX
	_leaf.position = HANG_POS + Vector2(2, -11)
	_camera.position = Vector2(160, CAM_TOP)
	_skip.skipped.connect(_end)
	_update_apple()
	_run()


func _process(delta: float) -> void:
	_t += delta
	if _hanging:
		# a slight sway in no wind at all
		_apple_bottom.x = HANG_POS.x + roundf(sin(_t * 1.1) * 0.6)
	_update_apple()
	_camera.position.y = clampf(_apple_bottom.y + 10.0, CAM_TOP, CAM_BOTTOM)


func _update_apple() -> void:
	var h := APPLE_TEX.get_height()
	var visible_h := clampi(h - int(_sink), 0, h)
	_apple.visible = visible_h > 0
	_apple.region_rect = Rect2(0, 0, APPLE_TEX.get_width(), visible_h)
	_apple.position = (_apple_bottom - Vector2(4, h) + Vector2(0, int(_sink))).floor()
	# darker as it goes under
	_apple.modulate = Color.WHITE.lerp(Color("7a3036"), clampf(_sink / h, 0.0, 1.0))


func _run() -> void:
	await _wait(HANG_TIME)
	if not _alive():
		return
	_hanging = false
	var land_y := _stream.surface_y(HANG_POS.x) + 1.0

	# the leaf lets go too, and drifts
	var leaf_tw := create_tween()
	leaf_tw.tween_property(_leaf, "position", Vector2(HANG_POS.x + 30, land_y - 8), FALL_TIME * 1.15)

	var fall := create_tween()
	fall.tween_method(func(v): _apple_bottom = Vector2(HANG_POS.x, v), HANG_POS.y, land_y, FALL_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# narration lines on their cue times
	var start := _t
	var lines: Array = _data.get("lines", [])
	var landing_line := ""
	for line in lines:
		if line.get("on_land", false):
			landing_line = str(line.text)
			continue
		await _wait(float(line.at) - (_t - start))
		if not _alive():
			return
		await _narration.show_line(str(line.text))
		await _wait(float(line.until) - (_t - start))
		if not _alive():
			return
		await _narration.clear(0.5)
	if fall.is_running():
		await fall.finished
	if not _alive():
		return

	# landing: a ring, a couple of drops, then it goes under
	_stream.ripple(HANG_POS.x)
	if landing_line != "":
		_narration.show_line(landing_line)
	var bubble_t := 0.0
	var sink_t := 0.0
	while sink_t < SINK_TIME and _alive():
		var d := get_process_delta_time()
		sink_t += d
		bubble_t += d
		_sink = APPLE_TEX.get_height() * ease(sink_t / SINK_TIME, 1.6)
		if bubble_t > 0.9:
			bubble_t = 0.0
			_stream.ripple(HANG_POS.x)
			_stream.bubble(HANG_POS.x + randi_range(-2, 2))
		await get_tree().process_frame
	if not _alive():
		return
	_sink = APPLE_TEX.get_height()
	await _wait(HOLD_AFTER)
	if not _alive():
		return
	await _narration.clear(1.0)
	await _wait(1.0)
	_end()


func _end() -> void:
	if _finished:
		return
	_finished = true
	_narration.stop()
	SceneRouter.change_scene(ScenePaths.MONOLOGUE_BROKE, 1.2)


## False once skipped or once the scene has left the tree.
func _alive() -> bool:
	return not _finished and is_inside_tree()


func _wait(seconds: float) -> void:
	var t := 0.0
	while t < seconds and _alive():
		t += get_process_delta_time()
		await get_tree().process_frame
