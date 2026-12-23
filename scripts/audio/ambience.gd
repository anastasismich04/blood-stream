class_name Ambience
extends AudioStreamPlayer
## Synthesised background sound, so places aren't silent before real audio
## exists. Mix of: wind (moving filtered noise), a low drone (two slightly
## detuned tones that slowly beat), an engine rumble, and an electric hum.
## Fades in on start and out when the scene changes. Replace with recorded
## audio later by swapping this node for a normal AudioStreamPlayer.

@export_range(0, 1) var wind := 0.4
@export_range(0, 1) var drone := 0.3
@export var drone_hz := 55.0
@export_range(0, 1) var rumble := 0.0
@export_range(0, 1) var hum := 0.0
@export var fade_in := 2.0
@export var level_db := -10.0

const RATE := 22050.0

var _gen: AudioStreamGeneratorPlayback
var _t := 0.0
var _lp := 0.0       # wind low-pass state
var _lp2 := 0.0      # rumble low-pass state
var _gust := 0.0


func _ready() -> void:
	var s := AudioStreamGenerator.new()
	s.mix_rate = RATE
	s.buffer_length = 0.25
	stream = s
	volume_db = -60.0
	bus = "Ambience"
	play()
	_gen = get_stream_playback() as AudioStreamGeneratorPlayback
	create_tween().tween_property(self, "volume_db", level_db, fade_in)
	SceneRouter.transition_started.connect(_fade_out)


func _exit_tree() -> void:
	if SceneRouter.transition_started.is_connected(_fade_out):
		SceneRouter.transition_started.disconnect(_fade_out)


func _fade_out(_path: String) -> void:
	if is_inside_tree():
		create_tween().tween_property(self, "volume_db", -60.0, 0.35)


func _process(_delta: float) -> void:
	if _gen == null:
		return
	var n := _gen.get_frames_available()
	for i in n:
		_t += 1.0 / RATE
		var v := 0.0
		if wind > 0.0:
			# gusts: the filter opens and closes slowly
			_gust = 0.5 + 0.5 * sin(_t * 0.37) * sin(_t * 0.11 + 1.3)
			var k := 0.01 + 0.05 * _gust
			_lp += (randf_range(-1.0, 1.0) - _lp) * k
			v += _lp * wind * (2.5 + _gust * 3.0)
		if drone > 0.0:
			var a := sin(TAU * drone_hz * _t) + sin(TAU * drone_hz * 1.006 * _t) \
				+ 0.4 * sin(TAU * drone_hz * 1.5 * _t)
			v += a * drone * 0.12 * (0.8 + 0.2 * sin(_t * 0.2))
		if rumble > 0.0:
			_lp2 += (randf_range(-1.0, 1.0) - _lp2) * 0.02
			var throb := 0.7 + 0.3 * sin(TAU * 24.0 * _t)
			v += (_lp2 * 3.0 + 0.5 * sin(TAU * 41.0 * _t)) * rumble * 0.35 * throb
		if hum > 0.0:
			v += (sin(TAU * 60.0 * _t) + 0.3 * sin(TAU * 120.0 * _t)) * hum * 0.05
		v = clampf(v, -1.0, 1.0)
		_gen.push_frame(Vector2(v, v))
