extends Node2D
## The drive to the City. No driving to do: the road scrolls past in
## layers (far hills slow, the verge fast), fog drifts over it, Derrick
## thinks out loud, and the City rises out of the dark on the horizon.

const DURATION := 34.0          # the City is fully there by now
const ROAD := "res://assets/backgrounds/road/"
const CAR_SHEET := preload("res://assets/sprites/props/world/car_side_drive.png")
const CAR_POS := Vector2(92, 128)   # top-left of the car sprite
const CITY_POS := Vector2(150, 40)  # top-left of the skyline, fully risen

@onready var _layers: Node2D = $Layers
@onready var _skip: CutsceneSkip = $Overlay/Skip

var _t := 0.0
var _done := false
var _scrolling: Array = []   # [{ "sprite": Sprite2D, "speed": float, "x": float }]
var _city: Sprite2D
var _glow: Sprite2D
var _city_lights: Node2D
var _car: Sprite2D
var _beam: Polygon2D
var _bob := 0.0


func _ready() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	_build()
	_skip.skipped.connect(_finish)
	_run()


func _build() -> void:
	_static(ROAD + "sky.png", Vector2.ZERO)
	# the City lights the low cloud above it: a dull red dome behind it
	_glow = Sprite2D.new()
	var g := GradientTexture2D.new()
	g.width = 96
	g.height = 48
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 1.0)
	g.fill_to = Vector2(0.5, 0.0)
	var grad := Gradient.new()
	grad.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.65, 1.0])
	grad.colors = PackedColorArray([Color(0.45, 0.12, 0.1, 0.55), Color(0.4, 0.1, 0.1, 0.32),
		Color(0.35, 0.08, 0.1, 0.15), Color(0, 0, 0, 0)])
	g.gradient = grad
	_glow.texture = g
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow.centered = false
	_glow.scale = Vector2(3, 2.5)
	_glow.position = Vector2(106, 10)
	_glow.modulate.a = 0.0
	_layers.add_child(_glow)
	_city = _static(ROAD + "city_silhouette.png", CITY_POS + Vector2(0, 16))
	_city.modulate.a = 0.0
	_city_lights = CityLights.new()
	_city.add_child(_city_lights)
	_scroll_layer(ROAD + "hills.png", Vector2(0, 82), 3.0)
	_fog(Rect2(0, 70, 320, 60), -6.0, Color(0.45, 0.42, 0.5, 0.35), 2)
	_scroll_layer(ROAD + "roadside.png", Vector2(0, 52), 24.0)
	_scroll_layer(ROAD + "posts.png", Vector2(0, 116), 95.0)
	_scroll_layer(ROAD + "road.png", Vector2(0, 132), 120.0)
	# headlight: one working lamp, a soft cone on the road ahead
	_beam = Polygon2D.new()
	_beam.polygon = PackedVector2Array([Vector2(0, -1), Vector2(110, -14), Vector2(120, 16), Vector2(0, 2)])
	_beam.vertex_colors = PackedColorArray([Color(1, 0.95, 0.75, 0.30), Color(1, 0.95, 0.75, 0.0),
		Color(1, 0.95, 0.75, 0.0), Color(1, 0.95, 0.75, 0.30)])
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_beam.material = add
	_beam.position = CAR_POS + Vector2(59, 14)
	_layers.add_child(_beam)
	_car = Sprite2D.new()
	_car.texture = CAR_SHEET
	_car.centered = false
	_car.region_enabled = true
	_car.region_rect = Rect2(0, 0, 60, 26)
	_car.position = CAR_POS
	_layers.add_child(_car)
	_fog(Rect2(0, 128, 320, 52), -48.0, Color(0.5, 0.48, 0.55, 0.3), 5)


func _static(path: String, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.centered = false
	s.position = pos
	_layers.add_child(s)
	return s


func _scroll_layer(path: String, pos: Vector2, speed: float) -> void:
	var s := _static(path, pos)
	s.region_enabled = true
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_rect = Rect2(0, 0, 320, s.texture.get_height())
	_scrolling.append({ "sprite": s, "speed": speed, "x": 0.0 })


func _fog(band: Rect2, speed: float, color: Color, seed: int) -> void:
	var f := FogLayer.new()
	f.band = band
	f.speed = speed
	f.color = color
	f.noise_seed = seed
	_layers.add_child(f)


func _process(delta: float) -> void:
	_t += delta
	for l in _scrolling:
		l.x += l.speed * delta
		(l.sprite as Sprite2D).region_rect.position.x = floorf(l.x)
	# the City: nothing, then a shape, then a skyline with lights in it
	var p := smoothstep(6.0, DURATION - 4.0, _t)
	_city.modulate.a = p
	_glow.modulate.a = p
	_city.position.y = roundf(CITY_POS.y + (1.0 - p) * 16.0)
	_city_lights.reveal = p
	# the car: wheels turn, the body jolts on a bad road now and then
	_car.region_rect.position.x = 60.0 * (int(_t * 12.0) % 2)
	_bob -= delta
	if _bob <= 0.0:
		_bob = randf_range(0.15, 0.6)
		_car.position.y = CAR_POS.y + (1.0 if randf() < 0.35 else 0.0)
	_beam.color.a = randf_range(0.9, 1.0)


func _run() -> void:
	await get_tree().create_timer(3.5).timeout
	if _done or not is_inside_tree():
		return
	DialogueManager.start("journey_monologue")
	while is_inside_tree() and not _done and (DialogueManager.is_active() or _t < DURATION):
		await get_tree().process_frame
	if _done or not is_inside_tree():
		return
	await get_tree().create_timer(1.5).timeout
	_finish()


func _finish() -> void:
	if _done or not is_inside_tree():
		return
	_done = true
	DialogueManager.stop()
	GameState.player_position = Vector2.ZERO
	GameState.spawn_point = "arrival"
	SceneRouter.change_scene(ScenePaths.CITY_MOTEL, 1.4)


## Pinpricks of light in the skyline, fading in with it, some blinking.
class CityLights:
	extends Node2D
	var reveal := 0.0
	var _dots: Array = []

	func _ready() -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 5
		for i in 34:
			_dots.append([Vector2(r.randi_range(2, 196), r.randi_range(20, 86)), r.randf() * 10.0,
				Color("8a2a24") if r.randf() < 0.7 else Color("8a7a44")])

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var t := Time.get_ticks_msec() / 1000.0
		for d in _dots:
			var on := sin(t * 0.7 + d[1]) > -0.6
			if on:
				draw_rect(Rect2(d[0], Vector2.ONE), Color(d[2], reveal * 0.9))
