class_name FogLayer
extends Sprite2D
## A band of drifting fog: tiling noise, coarse pixels, scrolling sideways.
## Stack two or three at different speeds and strengths for depth.

@export var band := Rect2(0, 0, 320, 40)
@export var speed := 6.0          # pixels per second, negative = leftwards
@export var color := Color(0.55, 0.55, 0.62, 0.35)
@export var noise_seed := 1
## Fog is drawn at 1/pixel_scale resolution, then scaled up: chunky pixels.
@export var pixel_scale := 3

var _scroll := 0.0


func _ready() -> void:
	centered = false
	region_enabled = true
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = band.position
	scale = Vector2(pixel_scale, pixel_scale)
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	noise.frequency = 0.035
	noise.fractal_octaves = 3
	var tex := NoiseTexture2D.new()
	tex.width = 128
	tex.height = int(maxf(8.0, band.size.y / pixel_scale))
	tex.seamless = true
	tex.noise = noise
	# Hard steps instead of a smooth fade, so the fog reads as pixel art.
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array([0.0, 0.48, 0.58, 0.68])
	ramp.colors = PackedColorArray([Color(color, 0.0), Color(color, color.a * 0.35),
		Color(color, color.a * 0.7), color])
	tex.color_ramp = ramp
	texture = tex
	_apply_region()


func _process(delta: float) -> void:
	_scroll += speed * delta / pixel_scale
	_apply_region()


func _apply_region() -> void:
	region_rect = Rect2(-floorf(_scroll), 0, band.size.x / pixel_scale, band.size.y / pixel_scale)
