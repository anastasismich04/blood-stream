extends Node
## Music, sound effects and volumes.
##  - which track plays where: data/audio/music.json. Moving to a scene with
##    the same track keeps it playing; otherwise the two cross-fade.
##  - effects: AudioManager.sfx("door") plays assets/audio/sfx/door.wav
##  - volumes run 0..10 and are saved with the other settings.
## Buses: Music, Ambience (Ambience nodes) and Effects, all into Master.

signal volume_changed(id: String)

const DATA := "res://data/audio/music.json"
const SFX_DIR := "res://assets/audio/sfx/"
const SECTION := "audio"
const STEPS := 10
const VOLUMES := ["master", "music", "ambience", "effects"]
const BUS := { "master": "Master", "music": "Music", "ambience": "Ambience", "effects": "Effects" }
const DEFAULTS := { "master": 10, "music": 7, "ambience": 7, "effects": 8 }
const SILENT := -60.0

var track := ""  # id of what's playing, "" = silence

var _db: Dictionary = {}
var _volumes: Dictionary = DEFAULTS.duplicate()
var _music: AudioStreamPlayer
var _fade: Tween
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_buses()
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "Effects"
		add_child(p)
		_voices.append(p)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if typeof(parsed) == TYPE_DICTIONARY:
		_db = parsed
	else:
		push_error("AudioManager: cannot read %s" % DATA)
	load_settings()
	SceneRouter.transition_started.connect(func(path): play_music(track_for(path)))


func _make_buses() -> void:
	for id in ["Music", "Ambience", "Effects"]:
		if AudioServer.get_bus_index(id) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, id)
			AudioServer.set_bus_send(i, "Master")
	# The tracks are recorded dry and mono; the room is added here.
	var room := AudioEffectReverb.new()
	room.room_size = 0.75
	room.damping = 0.6
	room.spread = 1.0
	room.wet = 0.28
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), room)
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())


## Let go of the sounds before the engine shuts down.
func _exit_tree() -> void:
	for p in _voices:
		p.stop()
		p.stream = null
	if _music:
		_music.stop()
		_music.stream = null
	_cache.clear()


# --- volumes --------------------------------------------------------------

func volume(id: String) -> int:
	return int(_volumes[id])


func set_volume(id: String, value: int) -> void:
	value = clampi(value, 0, STEPS)
	if not _volumes.has(id) or value == volume(id):
		return
	_volumes[id] = value
	_apply(id)
	var cfg := ConfigFile.new()
	cfg.load(InputManager.settings_path)  # keep other sections
	cfg.set_value(SECTION, id, value)
	cfg.save(InputManager.settings_path)
	volume_changed.emit(id)


func load_settings() -> void:
	_volumes = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(InputManager.settings_path) == OK:
		for id in VOLUMES:
			var v: Variant = cfg.get_value(SECTION, id, DEFAULTS[id])
			if typeof(v) in [TYPE_INT, TYPE_FLOAT]:
				_volumes[id] = clampi(int(v), 0, STEPS)
	for id in VOLUMES:
		_apply(id)


func _apply(id: String) -> void:
	var bus := AudioServer.get_bus_index(BUS[id])
	AudioServer.set_bus_mute(bus, volume(id) == 0)
	# Squared: each step sounds like about the same change.
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(pow(volume(id) / float(STEPS), 2.0), 0.0001)))


# --- music ----------------------------------------------------------------

func track_for(scene_path: String) -> String:
	return str((_db.get("scenes", {}) as Dictionary).get(scene_path, ""))


## "" fades to silence.
func play_music(id: String, fade := 1.4) -> void:
	if id == track:
		return
	track = id
	if _fade:
		_fade.kill()
	if _music:
		var out := create_tween()
		out.tween_property(_music, "volume_db", SILENT, maxf(fade, 0.3))
		out.tween_callback(_music.queue_free)
	_music = null
	var info: Dictionary = (_db.get("tracks", {}) as Dictionary).get(id, {})
	if info.is_empty():
		return
	var stream := _load(str(info.file))
	if stream == null:
		return
	_loop(stream)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	_music.stream = stream
	add_child(_music)
	var level := float(info.get("db", 0.0))
	if fade > 0.0:
		_music.volume_db = -30.0
		_fade = create_tween()
		_fade.tween_property(_music, "volume_db", level, fade)
	else:
		_music.volume_db = level
	_music.play()
	if info.get("heartbeat", false):
		Heartbeat.restart(AudioServer.get_output_latency())


## Placeholder WAVs and recorded OGG or MP3 files all loop.
func _loop(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	elif stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		stream.loop = true


# --- effects --------------------------------------------------------------

## wobble: random pitch change, so repeated sounds don't sound stamped.
func sfx(id: String, pitch := 1.0, wobble := 0.04) -> void:
	var stream := _load(SFX_DIR + id + ".wav")
	if stream == null:
		return
	var p := _voices[_next]
	_next = (_next + 1) % _voices.size()
	p.stream = stream
	p.pitch_scale = pitch * randf_range(1.0 - wobble, 1.0 + wobble)
	p.play()


func _load(path: String) -> AudioStream:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
		if _cache[path] == null:
			push_error("AudioManager: no sound at %s" % path)
	return _cache[path]
