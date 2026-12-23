class_name Heartbeat
extends RefCounted
## Shared lub-dub pulse so everything on screen throbs in sync.

const PERIOD := 1.2       # seconds per beat
const DUB_OFFSET := 0.27  # second thump after the first
const DECAY := 8.0

static var _start := 0.0


## 0..1 pulse strength. Pass a delay to make a pulse arrive later
## (e.g. travelling along a vein).
static func intensity(delay: float = 0.0) -> float:
	var p := fposmod(now() - delay, PERIOD)
	var lub := exp(-p * DECAY)
	var q := p - DUB_OFFSET
	var dub := exp(-q * DECAY) * 0.55 if q >= 0.0 else 0.0
	return clampf(lub + dub, 0.0, 1.0)


static func now() -> float:
	return Time.get_ticks_msec() / 1000.0 - _start


## Start a beat now (or `delay` seconds from now), to line up with music.
static func restart(delay := 0.0) -> void:
	_start = Time.get_ticks_msec() / 1000.0 + delay
