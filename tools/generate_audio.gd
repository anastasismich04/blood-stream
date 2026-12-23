extends SceneTree
## Renders the placeholder soundtrack and sound effects to WAV files.
##   godot --headless --path . -s res://tools/generate_audio.gd
## OVERWRITES assets/audio/: don't run it after real recordings are in.
##
## A score line is "NOTE:BEATS NOTE:BEATS ...", r = rest, + joins a chord:
##   "A4:2 F4:1 D4+F4+A4:4 r:4". Every track loops: tails that run past the
## end are written back into the beginning.
## The title, the apple and the drive share one falling tune, FALL.

const RATE := 22050
const OUT := "res://assets/audio/"
const FALL := "A4:2 F4:1 E4:1 D4:3 Eb4:1"
const STEPS := { "C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11 }

## Partials: [frequency ratio, level, decay per second]
const BOX := [[1.0, 1.0, 1.5], [2.0, 0.3, 2.6], [3.01, 0.2, 4.5], [5.42, 0.08, 9.0]]
const FELT := [[1.0, 1.0, 1.1], [2.0, 0.36, 1.9], [3.0, 0.14, 3.0], [4.0, 0.05, 5.0]]
const HARPSI := [[1.0, 0.7, 2.6], [2.0, 0.6, 3.0], [3.0, 0.45, 3.4], [4.0, 0.3, 4.2], [5.0, 0.2, 5.0], [7.0, 0.1, 7.0]]
const BELL := [[0.5, 0.5, 0.5], [1.0, 0.8, 0.8], [1.19, 0.5, 1.1], [1.56, 0.3, 1.6], [2.0, 0.4, 1.8], [2.51, 0.15, 3.0]]
const BASS := [[1.0, 1.0, 2.2], [2.0, 0.55, 3.4], [3.0, 0.2, 5.5]]
const VIBES := [[1.0, 1.0, 1.1], [4.0, 0.16, 4.0]]


class Track:
	var buf := PackedFloat32Array()
	var beat := 0.6
	var rng := RandomNumberGenerator.new()

	func _init(seconds: float, beat_seconds: float) -> void:
		buf.resize(int(seconds * RATE))
		beat = beat_seconds
		rng.seed = 1931

	static func hz(note: String) -> float:
		var n: int = STEPS[note[0]]
		var i := 1
		if note[i] == "b":
			n -= 1
			i += 1
		elif note[i] == "#":
			n += 1
			i += 1
		return 440.0 * pow(2.0, (n + (int(note.substr(i)) - 4) * 12 - 9) / 12.0)

	## Struck or plucked: starts at once, rings away.
	func strike(t: float, f: float, level: float, partials: Array, ring := 1.0) -> void:
		var size := buf.size()
		var start := int(t * RATE)
		for p in partials:
			var decay: float = p[2] / ring
			var n := int(minf(5.5 / decay, 7.0) * RATE)
			var amp: float = level * p[1]
			var fall := exp(-decay / RATE)
			var inc: float = TAU * f * p[0] / RATE
			if inc > 2.6:
				continue
			for i in n:
				var a := amp if i > 90 else amp * i / 90.0  # no click
				buf[(start + i) % size] += a * sin(inc * i)
				amp *= fall

	## Bowed or breathed: swells in and out. Two voices a hair apart.
	func swell(t: float, seconds: float, f: float, level: float, attack: float, bright: float, vibrato := 0.0) -> void:
		var size := buf.size()
		var start := int(t * RATE)
		var release := attack * 1.2
		var n := int((seconds + release) * RATE)
		var att := attack * RATE
		var rel := release * RATE
		for detune in [0.9975, 1.0025]:
			var inc: float = TAU * f * detune / RATE
			var ph := 0.0
			for i in n:
				var env := minf(minf(i / att, (n - i) / rel), 1.0)
				env = env * env * (3.0 - 2.0 * env)
				ph += inc * (1.0 + vibrato * sin(i * 0.00148))
				buf[(start + i) % size] += level * 0.5 * env * (sin(ph) + bright * (0.5 * sin(ph * 2.0) + 0.25 * sin(ph * 3.0) + 0.12 * sin(ph * 4.0)))

	## A soft thud whose pitch drops: heart, footstep, impact.
	func thump(t: float, level: float, f := 52.0, decay := 13.0) -> void:
		var size := buf.size()
		var start := int(t * RATE)
		var ph := 0.0
		for i in int(6.0 / decay * RATE):
			var s := float(i) / RATE
			ph += TAU * f * (1.0 + 1.6 * exp(-s * 38.0)) / RATE
			buf[(start + i) % size] += level * exp(-s * decay) * minf(i / 60.0, 1.0) * sin(ph)

	## Filtered noise: brushes, paper, ticks. dark 0..1, higher = duller.
	func noise(t: float, level: float, decay: float, dark: float, attack := 0.002) -> void:
		var size := buf.size()
		var start := int(t * RATE)
		var low := 0.0
		for i in int(6.0 / decay * RATE):
			var s := float(i) / RATE
			low += (rng.randf_range(-1.0, 1.0) - low) * (1.0 - dark)
			buf[(start + i) % size] += level * low * exp(-s * decay) * minf(s / attack, 1.0)

	## Plays a score line. how(t, seconds, hz) is called for every note.
	func play(at_beat: float, score: String, how: Callable) -> void:
		var b := at_beat
		for word in score.split(" ", false):
			var parts := word.split(":")
			var beats := float(parts[1])
			if parts[0] != "r":
				for note in parts[0].split("+"):
					how.call(b * beat, beats * beat, hz(note))
			b += beats


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT + "music")
	DirAccess.make_dir_recursive_absolute(OUT + "sfx")
	var jobs: Array[Callable] = [_menu, _fall, _broke, _road, _city, _room, _bar, _pell, _effects]
	var id := WorkerThreadPool.add_group_task(func(i): jobs[i].call(), jobs.size(), -1, true)
	WorkerThreadPool.wait_for_group_task_completion(id)
	print("audio written")
	quit()


# --- music ----------------------------------------------------------------

## Title: the heartbeat of Heartbeat.PERIOD, and the tune over it.
func _menu() -> void:
	var k := Track.new(48.0, 1.2)
	for b in 40:
		k.thump(b * 1.2, 0.5)
		k.thump(b * 1.2 + 0.27, 0.28)
	var pad := func(t, s, f): k.swell(t, s, f, 0.085, 1.6, 0.35)
	k.play(0, "D2+A2+D3:4 D2+A2+F3:4 Bb1+F2+D3:4 G2+D3+Bb3:4 D2+A2+F3:4 Eb2+Bb2+G3:4 Bb1+F2+D3:4 A1+E2+C#3:4 D2+A2+F3:4 D2+A2+Eb3:4", pad)
	var cello := func(t, s, f): k.swell(t, s, f * 0.5, 0.15, 0.35, 0.8, 0.004)
	k.play(8, FALL + " " + "D4:3 C4:1 Bb3:3 A3:1", cello)
	k.play(32, FALL, cello)
	var box := func(t, _s, f): k.strike(t, f * 2.0, 0.085, BOX)
	k.play(20, "r:1 Bb4:1 G4:1 Eb4:1 D4:2 F4:1 D4:1 C#4:3 r:1", box)
	k.play(36, "r:2 D5:1 Eb5:1", box)
	_music("menu", k)


## The apple, and Derrick talking in the dark.
func _fall() -> void:
	var k := Track.new(48.0, 1.0)
	var pad := func(t, s, f): k.swell(t, s, f, 0.1, 2.4, 0.25)
	k.play(0, "D2+A2:12 D2+Bb2:12 D2+A2:12 D2+G#2:12", pad)
	var box := func(t, _s, f): k.strike(t, f * 2.0, 0.16, BOX, 1.3)
	k.play(4, FALL, box)
	k.play(16, "r:1 A4:1.5 F4:1.5 E4:2 D4:4", box)
	k.play(28, "A4:3 F4:2 E4:2 Eb4:1 D4:4", box)
	k.play(43, "A5:1 r:3", box)
	_music("fall", k)


## The office and the street outside it: a slow blues for an empty wallet.
func _broke() -> void:
	var k := Track.new(48.0, 0.75)
	var bass := func(t, _s, f): k.strike(t, f, 0.3, BASS)
	k.play(0, "A2:2 E2:2 A2:2 G2:2 D2:2 A2:2 D2:2 E2:2 A2:2 E2:2 C2:2 B1:2 F2:2 E2:2 A2:2 E2:2 " \
		+ "A2:2 E2:2 A2:2 G2:2 D2:2 F2:2 D2:2 E2:2 F2:2 C2:2 E2:2 G#2:2 A2:2 E2:2 A2:4", bass)
	var chord := func(t, _s, f): k.strike(t + f * 0.00004, f, 0.075, FELT)
	k.play(0, "r:1 C4+E4+G4:3 r:1 C4+E4+G4:3 r:1 C4+F4+A3:3 r:1 C4+F4+B3:3 r:1 C4+E4+G4:3 r:1 E4+G4+B3:3 r:1 A3+C4+E4:3 r:1 C4+E4+G4:3 " \
		+ "r:1 C4+E4+G4:3 r:1 C4+E4+G4:3 r:1 C4+F4+A3:3 r:1 C4+F4+B3:3 r:1 A3+C4+E4:3 r:1 G#3+D4+E4:3 r:1 C4+E4+G4:7", chord)
	var tune := func(t, _s, f): k.strike(t, f, 0.17, FELT, 1.2)
	k.play(8, "r:1 E5:1.5 D5:0.5 C5:1 A4:4", tune)
	k.play(22, "r:1 C5:1 B4:1 G4:0.5 A4:4.5", tune)
	k.play(38, "E5:1 Eb5:0.5 D5:1.5 C5:1 A4:2 r:1 G4:1 A4:3", tune)
	k.play(52, "r:1 G#4:1 B4:1 r:1 A4:4", tune)
	for b in range(1, 64, 2):
		k.noise(b * 0.75, 0.03, 9.0, 0.35, 0.03)
	_music("broke", k)


## The drive: a pulse like tyres on seams, and something far off.
func _road() -> void:
	var k := Track.new(48.0, 0.6)
	for b in 80:
		var f := 73.42 if (b / 16) % 5 != 3 else 77.78
		k.strike(b * 0.6, f, 0.2 if b % 4 == 0 else 0.11, BASS, 0.6)
		if b % 4 == 2:
			k.strike(b * 0.6 + 0.3, f * 1.5, 0.05, BASS, 0.6)
	var pad := func(t, s, f): k.swell(t, s, f, 0.08, 2.2, 0.5)
	k.play(0, "D3+A3:16 D3+Bb3:16 F3+C4:16 Eb3+Bb3:16 D3+A3:16", pad)
	var far := func(t, _s, f): k.strike(t, f, 0.06, BELL)
	k.play(12, "A4:4 F4:2 E4:2 D4:6 Eb4:2", far)
	k.play(48, "A4:4 F4:2 E4:2 Eb4:8", far)
	_music("road", k)


## The City outdoors: a waltz nobody is dancing to.
func _city() -> void:
	var k := Track.new(50.4, 0.7)
	var roots := ["G2", "G2", "Eb2", "D2", "G2", "C2", "Ab2", "D2", "G2", "Bb2", "Eb2", "D2", "C2", "Ab2", "D2", "D2", "G2", "G2", "Eb2", "D2", "G2", "Ab2", "G2", "G2"]
	var tops := { "G2": ["Bb3", "D4"], "Eb2": ["Bb3", "Eb4"], "D2": ["A3", "F#4"], "C2": ["C4", "Eb4"], "Ab2": ["C4", "Eb4"], "Bb2": ["Bb3", "F4"] }
	for bar in roots.size():
		var t := bar * 2.1
		k.strike(t, Track.hz(roots[bar]), 0.24, BASS, 1.6)
		for b in [1, 2]:
			for note in tops[roots[bar]]:
				k.strike(t + b * 0.7 + 0.015, Track.hz(note), 0.04, BOX, 0.7)
	var pad := func(t, s, f): k.swell(t, s, f, 0.06, 1.8, 0.3)
	k.play(0, "G2+D3:12 G2+Eb3:12 G2+D3:12 Ab2+Eb3:12 G2+D3:12 Ab2+Eb3:6 G2+D3:6", pad)
	var box := func(t, _s, f): k.strike(t, f, 0.12, BOX, 1.2)
	k.play(12, "D5:2 Bb4:1 A4:2 G4:1 Ab4:3 F#4:3", box)
	k.play(27, "G4:1 Bb4:1 D5:1 Eb5:2 D5:1 C5:3 Ab4:3 A4:3 F#4:3", box)
	k.play(48, "D5:2 Bb4:1 A4:2 G4:1 Bb4:3 A4:3 G4:3 Ab4:3 G4:6", box)
	_music("city", k)


## Room six: almost nothing. Somebody next door, thinking.
func _room() -> void:
	var k := Track.new(48.0, 1.0)
	var pad := func(t, s, f): k.swell(t, s, f, 0.075, 2.6, 0.3)
	k.play(0, "F2+C3+A3:8 D2+A2+F3:8 Bb1+F2+D3:8 C2+G2+Eb3:8 F2+C3+A3:8 D2+A2+E3:8", pad)
	var felt := func(t, _s, f): k.strike(t, f, 0.15, FELT, 1.6)
	k.play(2, "C5:1 A4:3 r:4 A4:1.5 F4:0.5 E4:2 r:4 D4:1 F4:1 A4:4 r:3 G4:1 Eb4:3 r:3", felt)
	k.play(34, "C5:1 A4:1 F4:3 r:3 E4:1 D4:4", felt)
	_music("room", k)


## The Mute Bell: a minor blues, brushes, and one bell that shouldn't ring.
func _bar() -> void:
	var k := Track.new(48.0, 0.5)
	var bass := func(t, _s, f): k.strike(t, f, 0.3, BASS, 0.8)
	var line := "D2:1 F2:1 A2:1 C3:1 G2:1 Bb2:1 A2:1 G2:1 D2:1 E2:1 F2:1 A2:1 D3:1 C3:1 A2:1 F2:1 G2:1 Bb2:1 D3:1 Bb2:1 G2:1 F2:1 E2:1 C2:1 " \
		+ "D2:1 F2:1 A2:1 C3:1 D3:1 A2:1 F2:1 D2:1 Bb1:1 D2:1 F2:1 Ab2:1 A1:1 C#2:1 E2:1 G2:1 D2:1 F2:1 A2:1 F2:1 A2:1 G2:1 E2:1 C#2:1 "
	k.play(0, line + line, bass)
	var vibes := func(t, _s, f): k.strike(t, f, 0.075, VIBES)
	var dm := "r:1.67 F4+A4+C5:2.33 "
	var gm := "r:0.67 F4+Bb4+D5:3.33 "
	var turn := "r:0.67 D4+F4+Ab4:3.33 r:0.67 C#4+G4+Bb4:3.33 " + dm + "r:1.67 C#4+G4+Bb4:2.33 "
	var comp := dm + gm + dm + dm + gm + gm + dm + dm + turn
	k.play(0, comp + comp, vibes)
	var solo := func(t, _s, f): k.strike(t, f, 0.13, VIBES, 1.3)
	k.play(48, "r:2 A5:1.67 F5:0.33 E5:0.67 D5:3.33 r:4 r:0.67 C5:1 D5:0.33 F5:2 r:4 r:1.67 G5:0.33 F5:1 D5:3 Bb4:2 r:2", solo)
	for b in 96:
		k.noise(b * 0.5, 0.05 if b % 2 == 1 else 0.022, 11.0, 0.15, 0.02)
		if b % 2 == 1:
			k.noise(b * 0.5 + 0.335, 0.02, 16.0, 0.1, 0.008)
	k.strike(46.0, Track.hz("D3"), 0.035, BELL, 1.3)
	_music("bar", k)


## The Appointments Office: a very correct minuet with one note wrong.
func _pell() -> void:
	var k := Track.new(48.0, 0.5)
	var right := func(t, _s, f): k.strike(t, f, 0.075, HARPSI)
	var left := func(t, _s, f): k.strike(t, f, 0.06, HARPSI, 1.4)
	var a := "A4:1 D5:0.5 E5:0.5 F5:1 E5:1 A4:1 A4:1 G4:1 C5:0.5 D5:0.5 E5:1 D5:1 G4:1 G4:1 "
	var b1 := "F4:1 Bb4:0.5 C5:0.5 D5:1 C5:1 F4:1 F4:1 E4:1 F4:0.5 G4:0.5 A4:1 D4:3 "
	var b2 := "F4:1 Bb4:0.5 C5:0.5 D5:1 C5:1 F4:1 F4:1 E4:1 F4:0.5 G4:0.5 C#5:1 Eb5:3 "
	var c := "F5:1 E5:0.5 D5:0.5 C5:1 Bb4:1 A4:1 G4:1 A4:1 Bb4:0.5 C5:0.5 D5:1 C#5:3 D5:1 C5:0.5 Bb4:0.5 A4:1 G4:1 F4:1 E4:1 F4:1 E4:0.5 D4:0.5 C#4:1 D4:3 "
	k.play(0, a + b1 + a + b2 + c + "r:24", right)
	var bass := "D3:2 A2:1 A2:2 C#3:1 C3:2 G2:1 G2:2 B2:1 Bb2:2 F2:1 F2:2 A2:1 A2:2 A2:1 D3:3 "
	k.play(0, bass + bass + "F2:3 G2:3 F2:3 A2:3 Bb2:3 G2:3 A2:3 D2:3", left)
	var pad := func(t, s, f): k.swell(t, s, f, 0.07, 2.0, 0.3)
	k.play(70, "D2+A2+Eb3:12 D2+A2+D3:10", pad)
	for b in 96:
		k.noise(b * 0.5, 0.05 if b % 2 == 0 else 0.03, 90.0, 0.05, 0.001)  # the clock with no hands
	_music("pell", k)


# --- effects --------------------------------------------------------------

func _effects() -> void:
	var k := Track.new(0.09, 1.0)
	k.strike(0.0, 330.0, 0.5, [[1.0, 1.0, 60.0], [2.0, 0.3, 80.0]])
	_sfx("ui_move", k, 0.25)
	k = Track.new(0.5, 1.0)
	k.thump(0.0, 0.8, 70.0, 16.0)
	k.strike(0.0, 220.0, 0.15, [[1.0, 1.0, 14.0]])
	_sfx("ui_select", k, 0.5)
	k = Track.new(0.06, 1.0)
	k.strike(0.0, 190.0, 0.5, [[1.0, 1.0, 90.0], [2.0, 0.4, 110.0]])
	_sfx("voice", k, 0.22)
	k = Track.new(0.9, 1.0)
	for c in [[0.0, 2300.0], [0.07, 3050.0], [0.16, 2650.0]]:
		k.strike(c[0], c[1], 0.3, [[1.0, 1.0, 16.0], [1.47, 0.5, 22.0]])
	_sfx("coin", k, 0.35)
	k = Track.new(0.9, 1.0)
	for i in 5:
		k.noise(i * 0.07 + (0.05 if i > 2 else 0.0), 0.5, 16.0, 0.3, 0.02)
	_sfx("paper", k, 0.35)
	k = Track.new(1.2, 1.0)
	for i in 6:
		k.noise(i * 0.045, 0.6, 60.0, 0.1, 0.002)  # pencil
	k.strike(0.36, 587.0, 0.12, BOX, 0.5)
	_sfx("note", k, 0.35)
	k = Track.new(1.4, 1.0)
	k.strike(0.0, 294.0, 0.3, BOX, 0.5)
	k.strike(0.11, 440.0, 0.3, BOX, 0.5)
	_sfx("pickup", k, 0.35)
	k = Track.new(1.1, 1.0)
	k.noise(0.0, 0.5, 60.0, 0.4)
	for i in 26:  # hinge
		k.strike(0.1 + i * 0.012, 150.0 + i * 3.0 + (i % 3) * 9.0, 0.05, [[1.0, 1.0, 50.0], [3.0, 0.6, 60.0]])
	k.thump(0.62, 0.9, 62.0, 17.0)
	k.noise(0.62, 0.7, 40.0, 0.7)
	_sfx("door", k, 0.55)
	for i in 2:
		k = Track.new(0.25, 1.0)
		k.thump(0.0, 0.5, 78.0 - i * 9.0, 38.0)
		k.noise(0.0, 0.35, 55.0, 0.75)
		_sfx("step_%d" % (i + 1), k, 0.28)
	k = Track.new(2.6, 1.0)
	k.thump(0.0, 1.0, 40.0, 5.0)
	k.noise(0.0, 0.5, 9.0, 0.88, 0.004)
	k.strike(0.0, 73.4, 0.22, BELL, 0.7)
	_sfx("impact", k, 0.85)
	k = Track.new(7.0, 1.0)  # the Mute Bell: huge, and cracked
	k.strike(0.0, 82.0, 0.9, BELL, 1.6)
	k.strike(0.0, 86.5, 0.35, BELL, 1.1)
	k.noise(0.0, 0.5, 24.0, 0.5)
	k.strike(0.0, 131.0, 0.12, [[1.0, 1.0, 1.4], [2.7, 0.5, 3.0]])
	_sfx("bell", k, 0.8)
	k = Track.new(1.4, 1.0)
	k.noise(0.0, 1.0, 22.0, 0.15, 0.0005)
	k.noise(0.0, 0.7, 5.0, 0.85, 0.002)
	k.thump(0.0, 0.9, 58.0, 9.0)
	_sfx("shot", k, 0.8)
	k = Track.new(0.9, 1.0)  # three knuckles on a cheap door
	for i in 3:
		k.thump(i * 0.24, 0.8, 190.0 - i * 6.0, 34.0)
		k.noise(i * 0.24, 0.3, 90.0, 0.6)
	_sfx("knock", k, 0.6)


# --- files ----------------------------------------------------------------

## Even loudness for every track, and never clipped.
func _music(id: String, k: Track) -> void:
	var sum := 0.0
	var peak := 0.0
	for v in k.buf:
		sum += v * v
		peak = maxf(peak, absf(v))
	var gain := minf(0.1 / sqrt(sum / k.buf.size()), 0.85 / peak)
	_write("music/" + id, k.buf, gain)


func _sfx(id: String, k: Track, level: float) -> void:
	var n := k.buf.size()
	var peak := 0.0
	for i in n:
		k.buf[i] *= minf((n - i) / 200.0, 1.0)
		peak = maxf(peak, absf(k.buf[i]))
	_write("sfx/" + id, k.buf, level / peak)


func _write(name: String, buf: PackedFloat32Array, gain: float) -> void:
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		data.encode_s16(i * 2, int(clampf(buf[i] * gain, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	wav.save_to_wav(OUT + name + ".wav")
	print("  %s  %.1fs" % [name, float(buf.size()) / RATE])
