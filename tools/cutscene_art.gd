extends "res://tools/pixel_art.gd"
## Drawing kit for the cutscene pictures. Smooth outlines instead of boxes,
## one lamp per picture: a lit edge towards it, a dithered shadow side away
## from it. Shapes are laid down back to front, like cut paper.
##
## Points are [x, y], or [x, y, 1] for a sharp corner. Materials are
## [dark, base, lit, line].

const W := 320
const H := 180
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const Hands := preload("res://tools/hand_art.gd")

## Which way the light is.
var lamp := Vector2(-0.7, -0.7)


## What a shape covers.
class Mask:
	var bits := PackedByteArray()
	var box := Rect2i()
	var mat: Array = []                                            # how it was painted, for whatever is sewn to it
	var shade := 0.0
	var front: Mask = null                                         # a waistcoat: sleeves come out from under it

	func _init() -> void:
		bits.resize(W * H)

	## What the edge of the picture cuts off goes on behind it.
	func has(x: int, y: int) -> bool:
		return bits[clampi(y, 0, H - 1) * W + clampi(x, 0, W - 1)] == 1

	func add(other: Mask) -> void:
		for y in range(other.box.position.y, other.box.end.y):
			for x in range(other.box.position.x, other.box.end.x):
				if other.bits[y * W + x] == 1:
					bits[y * W + x] = 1
		box = box.merge(other.box) if box.has_area() else other.box


func _mat(base: Color, dark := 0.34, lit := 0.2) -> Array:
	return [base.darkened(dark), base, base.lightened(lit), base.darkened(0.62)]


# --- outlines ----------------------------------------------------------------

func _curve(pts: Array, closed := true) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in (n if closed else n - 1):
		var pb: Array = pts[i]
		var pc: Array = pts[(i + 1) % n]
		var pa: Array = pb if pb.size() > 2 or (not closed and i == 0) else pts[(i - 1 + n) % n]
		var pd: Array = pc if pc.size() > 2 or (not closed and i == n - 2) else pts[(i + 2) % n]
		var b := Vector2(pb[0], pb[1])
		var c := Vector2(pc[0], pc[1])
		var steps := maxi(2, int(b.distance_to(c) / 2.0))
		for s in steps:
			out.append(b.cubic_interpolate(c, Vector2(pa[0], pa[1]), Vector2(pd[0], pd[1]), float(s) / steps))
	if not closed:
		out.append(Vector2(pts[n - 1][0], pts[n - 1][1]))
	return out


## Points drawn around (0, 0), moved into the picture.
func _put(pts: Array, at: Vector2, size := 1.0, angle := 0.0, mirror := false) -> Array:
	var out: Array = []
	for p: Array in pts:
		var q := Vector2(-p[0] if mirror else p[0], p[1]) * size
		q = q.rotated(angle) + at
		out.append([q.x, q.y, 1] if p.size() > 2 else [q.x, q.y])
	return out


# --- filling -----------------------------------------------------------------

func _cut(line: PackedVector2Array) -> Mask:
	var m := Mask.new()
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for p in line:
		low = low.min(p)
		high = high.max(p)
	m.box = Rect2i(int(low.x) - 1, int(low.y) - 1, int(high.x - low.x) + 3, int(high.y - low.y) + 3).intersection(Rect2i(0, 0, W, H))
	for y in range(m.box.position.y, m.box.end.y):
		var at := y + 0.5
		var cuts := PackedVector2Array()                             # where, and which way the line was going
		for i in line.size():
			var a := line[i]
			var b := line[(i + 1) % line.size()]
			if (a.y <= at) != (b.y <= at):
				cuts.append(Vector2(a.x + (at - a.y) / (b.y - a.y) * (b.x - a.x), 1.0 if a.y <= at else -1.0))
		cuts.sort()
		var wound := 0.0
		for i in cuts.size() - 1:
			wound += cuts[i].y
			if wound == 0.0:
				continue
			for x in range(maxi(0, ceili(cuts[i].x - 0.5)), mini(W - 1, floori(cuts[i + 1].x - 0.5)) + 1):
				m.bits[y * W + x] = 1
	return m


## whole: the bigger thing this is a part of, so no edge shows between them.
func _paint(im: Image, m: Mask, mat: Array, rim := 1.0, shade := 6.0, clip: Mask = null, whole: Mask = null) -> void:
	var edge := whole if whole else m
	for y in range(m.box.position.y, m.box.end.y):
		for x in range(m.box.position.x, m.box.end.x):
			var i := y * W + x
			if m.bits[i] == 0 or (clip and clip.bits[i] == 0):
				continue
			var c: Color = mat[1]
			if rim > 0.0 and not edge.has(roundi(x + lamp.x * rim), roundi(y + lamp.y * rim)):
				c = mat[2]
			elif shade > 0.0:
				if not edge.has(roundi(x - lamp.x * shade), roundi(y - lamp.y * shade)):
					c = mat[0]
				elif BAYER[(y & 3) * 4 + (x & 3)] < 8 and not edge.has(roundi(x - lamp.x * shade * 1.45), roundi(y - lamp.y * shade * 1.45)):
					c = mat[0]
			im.set_pixel(x, y, c)


func _shape(im: Image, pts: Array, mat: Array, rim := 1.0, shade := 6.0, clip: Mask = null) -> Mask:
	var m := _cut(_curve(pts))
	m.mat = mat
	m.shade = shade
	_paint(im, m, mat, rim, shade, clip)
	return m


## A thin dark line round the outside of something, except where it lies on `skip`.
func _ink(im: Image, m: Mask, c: Color, skip: Mask = null) -> void:
	var b := m.box.grow(1).intersection(Rect2i(0, 0, W, H))
	for y in range(b.position.y, b.end.y):
		for x in range(b.position.x, b.end.x):
			var i := y * W + x
			if m.bits[i] == 1 or (skip and skip.bits[i] == 1):
				continue
			if (x > 0 and m.bits[i - 1] == 1) or (x < W - 1 and m.bits[i + 1] == 1) or (y > 0 and m.bits[i - W] == 1) or (y < H - 1 and m.bits[i + W] == 1):
				im.set_pixel(x, y, c)


## One flat colour.
func _flat(im: Image, pts: Array, c: Color, clip: Mask = null) -> Mask:
	return _shape(im, pts, [c, c, c, c], 0.0, 0.0, clip)


## A line that can get thinner: creases, hair, mouths.
func _stroke(im: Image, pts: Array, c: Color, from := 1.0, to := 1.0, clip: Mask = null) -> void:
	var line := _curve(pts, false)
	for i in line.size():
		var next := line[mini(i + 1, line.size() - 1)]
		var wide := lerpf(from, to, float(i) / maxf(1.0, line.size() - 1))
		for s in 3:
			var q := line[i].lerp(next, s / 3.0)
			var r := maxf(0.0, (wide - 1.0) / 2.0)
			for y in range(floori(q.y - r + 0.01), floori(q.y + r + 0.01) + 1):
				for x in range(floori(q.x - r + 0.01), floori(q.x + r + 0.01) + 1):
					if x >= 0 and y >= 0 and x < W and y < H and (clip == null or clip.bits[y * W + x] == 1):
						im.set_pixel(x, y, c)


# --- light -------------------------------------------------------------------

## Top to bottom, in dithered steps.
func _sky(im: Image, y0: int, y1: int, top: Color, bottom: Color, steps := 8) -> void:
	for y in range(maxi(0, y0), mini(H, y1)):
		for x in W:
			var t := float(y - y0) / maxf(1.0, y1 - y0) * steps
			t = floorf(t + (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0) / steps
			im.set_pixel(x, y, top.lerp(bottom, clampf(t, 0.0, 1.0)))


## A pool of light (or of dark), in dithered rings.
func _glow(im: Image, at: Vector2, rx: float, ry: float, c: Color, strength := 0.6, clip: Mask = null, steps := 6) -> void:
	for y in range(maxi(0, int(at.y - ry)), mini(H, int(at.y + ry) + 1)):
		for x in range(maxi(0, int(at.x - rx)), mini(W, int(at.x + rx) + 1)):
			if clip and clip.bits[y * W + x] == 0:
				continue
			var near := 1.0 - Vector2((x - at.x) / rx, (y - at.y) / ry).length()
			if near <= 0.0:
				continue
			near = floorf(near * steps + (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0) / steps
			im.set_pixel(x, y, im.get_pixel(x, y).lerp(c, clampf(near, 0.0, 1.0) * strength))


## The corners go dark.
func _corners(im: Image, c := Color("050406"), strength := 0.75) -> void:
	for y in H:
		for x in W:
			var far := Vector2((x - 160) / 205.0, (y - 82) / 128.0).length()
			var t := floorf(clampf((far - 0.55) * 1.9, 0.0, 1.0) * 6.0 + (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0) / 6.0
			if t > 0.0:
				im.set_pixel(x, y, im.get_pixel(x, y).lerp(c, minf(t, 1.0) * strength))


# --- hands -------------------------------------------------------------------
# The hands themselves are in hand_art.gd. Lengths there are in pixels here.

## A hand is a bit shorter than a face, and nearer than one when it's held out.
const HAND := 0.83
const HELD_OUT := 0.92


## One hand at the end of a sleeve. end, way: where the sleeve stops, and which way it was going.
## hand: long, to, palm, pose, skin, left, glove, things, as in hand_art.gd; lean: how much the arm comes towards you.
func _hand(im: Image, end: Vector2, way: Vector2, hand: Dictionary, cuff: Array = [], veils: Array = []) -> void:
	Hands.draw(im, lamp, [_ask(end, way, hand, cuff)], veils)


func _ask(end: Vector2, way: Vector2, hand: Dictionary, cuff: Array = []) -> Dictionary:
	var ask := hand.duplicate()
	var flat := way.normalized()
	var arm := Vector3(flat.x, flat.y, hand.get("lean", 0.3)).normalized()
	ask.arm = arm
	ask.cuff = cuff
	ask.at = end + Vector2(arm.x, arm.y) * float(hand.long) * (0.17 if not cuff.is_empty() else 0.07)
	return ask


## The same outline, a little bigger, for a dark edge around it.
func _grown(pts: Array, by: float) -> Array:
	var n := pts.size()
	var turn := 0.0
	for i in n:
		turn += Vector2(pts[i][0], pts[i][1]).cross(Vector2(pts[(i + 1) % n][0], pts[(i + 1) % n][1]))
	var out: Array = []
	for i in n:
		var p := Vector2(pts[i][0], pts[i][1])
		var before := (p - Vector2(pts[i - 1][0], pts[i - 1][1])).normalized().orthogonal() * signf(turn)
		var after := (Vector2(pts[(i + 1) % n][0], pts[(i + 1) % n][1]) - p).normalized().orthogonal() * signf(turn)
		var way := (before + after).normalized()
		p += way * by / maxf(0.6, way.dot(before))
		out.append([p.x, p.y, 1] if pts[i].size() > 2 else [p.x, p.y])
	return out


const GOLD := [Color("6e4818"), Color("b8882c"), Color("f0cc6c"), Color("2c1a0a")]
const STEEL := [Color("3a3e46"), Color("747a84"), Color("ccd4dc"), Color("16181c")]


## The revolver, pointing left; (0, 0) is the middle of the cylinder. Returns what it covers.
func _revolver(im: Image, at: Vector2, size: float, angle: float, metal: Array, mirror := false) -> Mask:
	var wood := _mat(Color("5e3220"), 0.4, 0.35)
	var whole := Mask.new()
	var part := func(pts: Array, mat: Array, rim: float, shade: float) -> void:
		whole.add(_flat(im, _put(_grown(pts, 1.3 / size), at, size, angle, mirror), metal[3]))
		_shape(im, _put(pts, at, size, angle, mirror), mat, rim, shade)
	part.call([[14, 4, 1], [27, -2], [36, 12], [47, 36], [45, 47], [30, 49], [24, 32], [15, 14]], wood, 1.0, 4.0 * size)
	var guard := [[-3, 9], [-2, 21], [9, 24], [18, 17]]
	_stroke(im, _put(guard, at, size, angle, mirror), metal[3], 3.0 * size + 2.0, 3.0 * size + 2.0)
	_stroke(im, _put(guard, at, size, angle, mirror), metal[1], 3.0 * size + 0.4, 3.0 * size + 0.4)
	_stroke(im, _put([[5, 9], [3, 14], [6, 18]], at, size, angle, mirror), metal[2], 2.4 * size + 0.4, 1.0)
	part.call([[-70, -15, 1], [-12, -15, 1], [-12, -4, 1], [-70, -4, 1]], metal, 1.0, 5.0 * size)
	part.call([[-54, -4, 1], [-12, -4, 1], [-12, 2, 1], [-52, 2, 1]], metal, 1.0, 3.0 * size)
	part.call([[-69, -15, 1], [-66, -21, 1], [-61, -21, 1], [-58, -15, 1]], metal, 1.0, 0.0)
	part.call([[20, -13, 1], [31, -25, 1], [37, -22, 1], [30, -9, 1]], metal, 1.0, 1.0)
	part.call([[-13, -17, 1], [20, -17, 1], [29, -9], [30, 3], [20, 11, 1], [-13, 9, 1]], metal, 1.0, 5.0 * size)
	part.call([[-10, -13], [13, -13], [16, -4], [13, 7], [-10, 7], [-12, -4]], metal, 1.0, 7.0 * size)
	for y in [-7, 1]:
		_stroke(im, _put([[-7, y], [9, y]], at, size, angle, mirror), metal[0], maxf(1.0, 2.6 * size), 1.0)
	_stroke(im, _put([[-68, -10], [-14, -10]], at, size, angle, mirror), metal[2], 1.0, 1.0)
	return whole


## How long the hand is that fits a revolver drawn that size.
const GRIP := 86.0

## The hand on it, always a right one: seen from the thumb side when it points
## left, and from the back when it points right (mirror). arm: which way the forearm comes.
func _on_the_grip(at: Vector2, size: float, angle: float, skin: Array, cuff: Array, arm: Vector3, mirror := false) -> Dictionary:
	var to := Vector2(1.0 if mirror else -1.0, 0.0).rotated(angle)
	return { "at": _grip_wrist(at, size, angle, mirror), "long": GRIP * size, "to": Vector3(to.x, to.y, 0.0), "palm": Vector3(0.0, 0.0, -1.0 if mirror else 1.0),
		"pose": "gun", "skin": skin, "cuff": cuff, "arm": arm }


## Where the wrist goes.
func _grip_wrist(at: Vector2, size: float, angle: float, mirror := false) -> Vector2:
	var wrist: Array = _put([[69, 28]], at, size, angle, mirror)[0]
	return Vector2(wrist[0], wrist[1])


## Gun and hand together. The grip covers the palm; the fingertips and the thumb come round it.
func _armed(im: Image, at: Vector2, size: float, angle: float, metal: Array, skin: Array, cuff: Array, arm: Vector3, mirror := false) -> void:
	var gun := _revolver(im, at, size, angle, metal, mirror)
	Hands.draw(im, lamp, [_on_the_grip(at, size, angle, skin, cuff, arm, mirror)], [[gun, GRIP * size * (-0.09 if mirror else 0.2)]])



# --- people ------------------------------------------------------------------
# Everything is measured in heads: chin at (0, 0), crown at (0, -1).
# Drawn looking left; look = 1 turns them round.

const HEAD := [[0.04, -1.0], [-0.2, -0.93], [-0.325, -0.74], [-0.325, -0.6], [-0.315, -0.46], [-0.275, -0.25], [-0.215, -0.08], [-0.09, 0.0],
	[0.06, -0.03], [0.21, -0.15], [0.3, -0.32], [0.36, -0.52], [0.41, -0.72], [0.29, -0.93]]
const NECK := [[-0.13, -0.16], [0.24, -0.26], [0.25, 0.1], [0.36, 0.36], [0.0, 0.5], [-0.3, 0.36], [-0.17, 0.14]]
const NECK_LINE := [[0.86, 0.42], [0.52, 0.28], [0.27, 0.13], [-0.22, 0.17], [-0.48, 0.3], [-0.84, 0.43]]
## One side of a coat, from the shoulder down: with an arm hanging in it, and
## with the arm somewhere else. The other side is the same, near enough.
const HANGING := [[1.04, 0.66], [1.14, 1.1], [1.21, 1.9], [1.25, 4.0, 1]]
const RAISED := [[1.0, 0.6], [1.0, 0.92], [0.9, 1.3], [0.84, 2.2], [0.93, 4.0, 1]]
const HAIR := {
	"combed": [[-0.26, -0.84], [-0.1, -0.83], [0.08, -0.77], [0.19, -0.64], [0.22, -0.45], [0.31, -0.4], [0.41, -0.46], [0.47, -0.7], [0.4, -0.94], [0.2, -1.07], [-0.04, -1.08], [-0.21, -0.98]],
	"thin": [[-0.32, -0.76], [-0.21, -0.85], [-0.08, -0.77], [0.07, -0.79], [0.19, -0.65], [0.23, -0.42], [0.34, -0.36], [0.43, -0.48], [0.47, -0.72], [0.4, -0.95], [0.17, -1.07], [-0.1, -1.06], [-0.28, -0.95]],
	"tied": [[-0.33, -0.7], [-0.25, -0.85], [-0.07, -0.86], [0.12, -0.72], [0.2, -0.52], [0.25, -0.3], [0.36, -0.3], [0.45, -0.5], [0.47, -0.76], [0.38, -0.98], [0.14, -1.09], [-0.13, -1.06], [-0.3, -0.93]],
	"rough": [[-0.36, -0.68], [-0.3, -0.84], [-0.17, -0.77], [-0.05, -0.83], [0.09, -0.72], [0.19, -0.57], [0.25, -0.42], [0.38, -0.4], [0.47, -0.6], [0.5, -0.8], [0.56, -0.98, 1],
		[0.42, -0.97], [0.36, -1.15, 1], [0.21, -1.06], [0.09, -1.19, 1], [0.0, -1.07], [-0.17, -1.17, 1], [-0.24, -1.03], [-0.42, -1.04, 1], [-0.35, -0.88]],
	"curls": [[-0.35, -0.7], [-0.27, -0.8], [-0.14, -0.74], [-0.02, -0.8], [0.12, -0.72], [0.21, -0.56], [0.28, -0.42], [0.42, -0.44], [0.5, -0.66], [0.48, -0.92], [0.32, -1.1], [0.08, -1.15], [-0.17, -1.13], [-0.36, -0.98], [-0.41, -0.83]],
}


func _who(skin: Color, hair: Color, style: String, coat: Color, more := {}) -> Dictionary:
	var out := { "skin": _mat(skin, 0.3, 0.22), "hair": _mat(hair, 0.35, 0.25), "style": style, "coat": _mat(coat, 0.38, 0.22),
		"shirt": _mat(Color("d8d0bc"), 0.3, 0.3), "tie": Color(0, 0, 0, 0), "eye": Color("1a0e0e") }
	out.merge(more, true)
	return out


## Shoulders, coat, collar and tie. Arms are up to the picture.
## Which sides of the picture ("l", "r", "lr") have an arm that _arm() draws.
func _coat_line(arms: String, back: bool) -> Array:
	var right := RAISED if ("l" if back else "r") in arms else HANGING
	var left := RAISED if ("r" if back else "l") in arms else HANGING
	var out: Array = NECK_LINE.duplicate()
	out.append_array(left.map(func(p): return [-p[0], p[1], 1] if p.size() > 2 else [-p[0], p[1]]))
	var up := right.duplicate()
	up.reverse()
	out.append_array(up)
	return out


func _bust(im: Image, chin: Vector2, h: float, who: Dictionary, look := -1.0, tie := "done", arms := "") -> Mask:
	var back := look > 0.0
	var hanging := []                                              # sides with an arm in them, before it's turned round
	for side in [-1.0, 1.0]:
		if not ("l" if (side < 0.0) != back else "r") in arms:
			hanging.append(side)
	var coat: Array = who.coat
	var skin: Array = who.skin
	var wear: String = who.get("wear", "coat")
	var cloth: Array = who.shirt if wear == "waistcoat" else coat
	var body := _shape(im, _put(_coat_line(arms, back), chin, h, 0.0, back), cloth, 2.0, h * 0.42)
	_ink(im, body, cloth[3])
	_shape(im, _put(NECK, chin, h, 0.0, back), [skin[0].darkened(0.12), skin[0], skin[1], skin[3]], 1.0, h * 0.12)
	if wear == "blanket":                                          # round his shoulders, and a scarf
		_plaid(im, body, h * 0.3, 0.12, who.plaid[0], who.plaid[1])
		for f in [[[-0.5, 0.36], [-0.3, 1.0], [-0.36, 4.0]], [[0.46, 0.34], [0.2, 1.1], [0.16, 4.0]]]:
			_stroke(im, _put(f, chin, h, 0.0, back), coat[3], h * 0.05, h * 0.09, body)
		_shape(im, _put([[-0.36, 0.0], [0.0, 0.1], [0.36, -0.06], [0.46, 0.22], [0.2, 0.42], [-0.2, 0.44], [-0.46, 0.26]], chin, h, 0.0, back), who.shirt, 1.0, h * 0.12)
		for i in 3:
			_stroke(im, _put([[-0.4, 0.1 + i * 0.11], [0.0, 0.19 + i * 0.11], [0.4, 0.05 + i * 0.11]], chin, h, 0.0, back), who.shirt[0], 1.0, 1.0)
		return body
	if wear == "shirt":                                            # sleeves rolled, braces
		_flat(im, _put([[-0.16, 0.14, 1], [0.24, 0.06, 1], [0.06, 0.62, 1]], chin, h, 0.0, back), skin[1], body)
		_flat(im, _put([[0.1, 0.12, 1], [0.24, 0.06, 1], [0.06, 0.62, 1]], chin, h, 0.0, back), skin[0], body)
		_shape(im, _put([[-0.24, 0.08, 1], [-0.38, 0.3, 1], [-0.12, 0.5, 1], [-0.05, 0.3, 1]], chin, h, 0.0, back), coat, 1.0, 1.0)
		_shape(im, _put([[0.27, 0.02, 1], [0.42, 0.26, 1], [0.2, 0.5, 1], [0.1, 0.3, 1]], chin, h, 0.0, back), coat, 1.0, 2.0)
		_stroke(im, _put([[0.05, 0.6], [0.06, 1.6], [0.05, 4.0]], chin, h, 0.0, back), coat[0], 1.0, 1.0, body)
		for side in [-1.0, 1.0]:
			_stroke(im, _put([[0.5 * side, 0.27], [0.46 * side, 1.2], [0.42 * side, 4.0]], chin, h, 0.0, back), Color("3c2618"), h * 0.13, h * 0.13, body)
			_stroke(im, _put([[0.5 * side, 0.27], [0.46 * side, 1.2], [0.42 * side, 4.0]], chin, h, 0.0, back), Color("7a5236"), h * 0.08, h * 0.08, body)
			if side in hanging:
				_stroke(im, _put([[0.8 * side, 0.98], [0.84 * side, 1.5], [0.9 * side, 4.0]], chin, h, 0.0, back), coat[0], 2.0, 1.0, body)
			_stroke(im, _put([[0.76 * side, 0.9], [0.62 * side, 1.15], [0.58 * side, 1.5]], chin, h, 0.0, back), coat[0], 2.0, 1.0, body)
		return body
	# shirt front, collar
	_shape(im, _put([[-0.27, 0.22, 1], [0.3, 0.17, 1], [0.24, 0.6], [0.0, 1.5, 1], [-0.24, 0.62]], chin, h, 0.0, back), who.shirt, 1.0, h * 0.14, body)
	if tie == "done" and (who.tie as Color).a > 0.0:
		var silk := _mat(who.tie)
		_shape(im, _put([[-0.09, 0.27, 1], [0.08, 0.27, 1], [0.05, 0.42, 1], [-0.05, 0.42, 1]], chin, h, 0.0, back), silk, 1.0, 2.0)
		_shape(im, _put([[-0.05, 0.41, 1], [0.05, 0.41, 1], [0.12, 1.3], [0.0, 1.6, 1], [-0.12, 1.3]], chin, h, 0.0, back), silk, 1.0, h * 0.06, body)
	_shape(im, _put([[-0.24, 0.08, 1], [-0.32, 0.26, 1], [-0.15, 0.42, 1], [-0.02, 0.27, 1]], chin, h, 0.0, back), who.shirt, 1.0, 1.0)
	_shape(im, _put([[0.27, 0.03, 1], [0.36, 0.22, 1], [0.18, 0.4, 1], [0.02, 0.27, 1]], chin, h, 0.0, back), who.shirt, 1.0, 2.0)
	if wear == "waistcoat" or wear == "cardigan":
		var front := [[-0.64, 0.36, 1], [-0.3, 0.2, 1], [0.0, 1.24, 1], [0.34, 0.16, 1], [0.68, 0.34, 1], [0.78, 0.95], [0.86, 4.0, 1], [-0.84, 4.0, 1], [-0.75, 0.95]]
		if wear == "waistcoat":
			body.front = _flat(im, _put(_grown(front, 0.03), chin, h, 0.0, back), coat[3], body)
			_shape(im, _put(front, chin, h, 0.0, back), coat, 1.0, h * 0.36, body)
		for side in [-1.0, 1.0]:
			_stroke(im, _put([[0.3 * side, 0.2], [0.2 * side, 0.7], [0.0, 1.24]], chin, h, 0.0, back), coat[3], h * 0.1, h * 0.08, body)
			_stroke(im, _put([[0.31 * side, 0.2], [0.21 * side, 0.7], [0.01 * side, 1.24]], chin, h, 0.0, back), coat[2], 1.0, 1.0, body)
			if side in hanging:
				_stroke(im, _put([[0.8 * side, 0.98], [0.84 * side, 1.5], [0.9 * side, 4.0]], chin, h, 0.0, back), cloth[3], 2.0, 1.0, body)
		_stroke(im, _put([[0.0, 1.24], [0.02, 2.4], [0.01, 4.0]], chin, h, 0.0, back), coat[3], 1.0, 1.0, body)
		for i in 5:
			var b: Array = _put([[0.05, 1.42 + i * 0.34]], chin, h, 0.0, back)[0]
			_blob(im, int(b[0]), int(b[1]), maxf(1.0, h * 0.035), maxf(1.0, h * 0.035), GOLD[1])
		return body
	# lapels
	for side in [[[-0.33, 0.2, 1], [-0.52, 0.33, 1], [-0.55, 0.62, 1], [-0.41, 0.68, 1], [-0.45, 0.78, 1], [-0.02, 1.62, 1], [-0.17, 0.85]],
			[[0.36, 0.16, 1], [0.56, 0.3, 1], [0.6, 0.6, 1], [0.45, 0.67, 1], [0.49, 0.77, 1], [0.02, 1.62, 1], [0.2, 0.85]]]:
		_flat(im, _put(_grown(side, 0.03), chin, h, 0.0, back), coat[3], body)
		_shape(im, _put(side, chin, h, 0.0, back), [coat[0], coat[1].lightened(0.05), coat[2], coat[3]], 1.0, h * 0.07, body)
	if tie == "undone":
		var silk := _mat(who.tie)
		_shape(im, _put([[-0.31, 0.16, 1], [-0.2, 0.2, 1], [-0.19, 0.8], [-0.21, 1.46, 1], [-0.38, 1.4, 1], [-0.33, 0.7]], chin, h, 0.0, back), silk, 1.0, h * 0.05)
		_shape(im, _put([[0.23, 0.15, 1], [0.34, 0.11, 1], [0.33, 0.6], [0.43, 1.06, 1], [0.29, 1.14, 1], [0.21, 0.62]], chin, h, 0.0, back), silk, 1.0, h * 0.05)
	_stroke(im, _put([[0.01, 1.6], [0.03, 2.4], [0.02, 4.0]], chin, h, 0.0, back), coat[3], 1.0, 1.0, body)
	for side in hanging:                                           # where the arms start
		_stroke(im, _put([[0.8 * side, 0.98], [0.84 * side, 1.5], [0.9 * side, 4.0]], chin, h, 0.0, back), coat[3], 2.0, 1.0, body)
		_stroke(im, _put([[0.74 * side, 0.9], [0.55 * side, 1.12], [0.5 * side, 1.3]], chin, h, 0.0, back), coat[0], 2.0, 1.0, body)
	return body


## Checks, a bit out of true, over whatever is there.
func _plaid(im: Image, m: Mask, step: float, angle: float, c: Color, d: Color) -> void:
	for y in range(m.box.position.y, m.box.end.y):
		for x in range(m.box.position.x, m.box.end.x):
			if m.bits[y * W + x] == 0:
				continue
			var q := Vector2(x, y).rotated(angle)
			var u := fposmod(q.x, step) < step * 0.26
			var v := fposmod(q.y + sin(q.x * 0.05) * 3.0, step) < step * 0.26
			if u or v:
				im.set_pixel(x, y, im.get_pixel(x, y).lerp(c if u and not v else d, 0.6 if u and v else 0.38))


## Somebody's back: a seam, a collar, the back of a head.
func _behind(im: Image, chin: Vector2, h: float, who: Dictionary, look := -1.0) -> Mask:
	var body := _shape(im, _put(_coat_line("", false), chin, h, 0.0, look > 0.0), who.coat, 2.0, h * 0.42)
	_ink(im, body, who.coat[3])
	_stroke(im, _put([[0.02, 0.3], [0.03, 1.6], [0.02, 4.0]], chin, h, 0.0, look > 0.0), who.coat[0], 1.0, 1.0, body)
	for side in [-1.0, 1.0]:
		_stroke(im, _put([[0.8 * side, 0.98], [0.84 * side, 1.5], [0.9 * side, 4.0]], chin, h, 0.0, look > 0.0), who.coat[3], 2.0, 1.0, body)
	_shape(im, _put([[-0.34, 0.1], [0.0, 0.02], [0.36, 0.06], [0.44, 0.3], [0.02, 0.36], [-0.42, 0.32]], chin, h, 0.0, look > 0.0), who.coat, 1.0, h * 0.08)
	_nape(im, chin, h, who, look)
	return body


## Seen from behind: hair, an ear, no face.
func _nape(im: Image, chin: Vector2, h: float, who: Dictionary, look := -1.0) -> void:
	var back := look > 0.0
	_flat(im, _put(_grown(HEAD, 1.0 / h), chin, h, 0.0, back), who.hair[3])
	var m := _shape(im, _put(HEAD, chin, h, 0.0, back), who.hair, 1.0, h * 0.2)
	_shape(im, _put([[-0.2, -0.2], [0.1, -0.28], [0.3, -0.24], [0.22, 0.02], [-0.12, 0.02]], chin, h, 0.0, back), who.skin, 1.0, h * 0.1)
	_shape(im, _put([[-0.33, -0.6], [-0.25, -0.62], [-0.22, -0.42], [-0.29, -0.34], [-0.36, -0.46]], chin, h, 0.0, back), who.skin, 1.0, 1.0)
	for i in 6:
		_stroke(im, _put([[-0.12 + i * 0.08, -0.98], [-0.14 + i * 0.09, -0.6], [-0.08 + i * 0.07, -0.24]], chin, h, 0.0, back), who.hair[2] if i % 2 else who.hair[0], 1.0, 1.0, m)


## A short band across an arm: a cuff.
func _band(at: Vector2, way: Vector2, half: float, long: float, grow := 0.0) -> Array:
	var side := way.orthogonal() * (half + grow)
	var end := way * (long + grow)
	return [[at.x + side.x - end.x, at.y + side.y - end.y, 1], [at.x + side.x + end.x, at.y + side.y + end.y, 1],
		[at.x - side.x + end.x, at.y - side.y + end.y, 1], [at.x - side.x - end.x, at.y - side.y - end.y, 1]]


## Somebody further off, down to the shoes. hem: where the coat ends.
func _whole(im: Image, chin: Vector2, h: float, who: Dictionary, look: float, mood: String, hem: int, ground: int, tie := "done", arms := "") -> Mask:
	var cloth := _mat((who.coat[1] as Color).darkened(0.42))
	for side in [-1.0, 1.0]:
		var x: float = chin.x + side * h * 0.3
		_shape(im, [[x - h * 0.27, hem - 4, 1], [x + h * 0.27, hem - 4, 1], [x + h * 0.17, ground, 1], [x - h * 0.17, ground, 1]], cloth, 1.0, h * 0.14)
		_shape(im, [[x - h * 0.2 + side * h * 0.05, ground - h * 0.08], [x + h * 0.2 + side * h * 0.05, ground - h * 0.08], [x + h * 0.26 + side * h * 0.1, ground + h * 0.09], [x - h * 0.22 + side * h * 0.05, ground + h * 0.09]], _mat(Color("16120f")), 1.0, 2.0)
	var over := _img(W, H)
	var body := _bust(over, chin, h, who, look, tie, arms)
	_head(over, chin, h, who, look, mood)
	im.blend_rect(over, Rect2i(0, 0, W, hem), Vector2i.ZERO)
	return body


func _head(im: Image, chin: Vector2, h: float, who: Dictionary, look := -1.0, mood := "calm") -> void:
	var back := look > 0.0
	var skin: Array = who.skin
	var line: Color = skin[3]
	var soft: Color = skin[0].lerp(line, 0.3)
	_flat(im, _put(_grown(HEAD, 1.0 / h), chin, h, 0.0, back), line)
	var face := _shape(im, _put(HEAD, chin, h, 0.0, back), skin, 1.0, h * 0.2)
	# ear, sockets, cheekbone
	_shape(im, _put([[0.24, -0.6], [0.32, -0.62], [0.35, -0.5], [0.3, -0.36], [0.24, -0.42]], chin, h, 0.0, back), [soft, skin[0], skin[1], line], 1.0, 1.0)
	for e in [[-0.2, -0.535, 0.1, 0.075], [0.07, -0.53, 0.13, 0.08]]:
		var at := _put([[e[0], e[1]]], chin, h, 0.0, back)
		_glow(im, Vector2(at[0][0], at[0][1]), e[2] * h, e[3] * h, soft, 0.9, face, 3)
	_stroke(im, _put([[0.2, -0.4], [0.12, -0.3], [0.1, -0.2]], chin, h, 0.0, back), skin[0], h * 0.05, 1.0, face)
	# brows, eyes
	var tilt: float = { "calm": 0.0, "kind": 0.03, "sad": 0.045, "hard": -0.035, "glad": 0.02 }.get(mood, 0.0)
	var brow: Color = who.hair[0] if (who.hair[1] as Color).v > 0.35 else who.hair[1]
	_stroke(im, _put([[-0.285, -0.6 + tilt], [-0.21, -0.635], [-0.125, -0.61 - tilt]], chin, h, 0.0, back), brow, h * 0.045, 1.0, face)
	_stroke(im, _put([[-0.03, -0.61 - tilt], [0.07, -0.64], [0.18, -0.6 + tilt]], chin, h, 0.0, back), brow, h * 0.05, 1.0, face)
	for e in [[-0.2, 0.055], [0.065, 0.075]]:
		var at := _put([[e[0], -0.525]], chin, h, 0.0, back)
		var x := floori(at[0][0])
		var y := floori(at[0][1])
		var half := maxi(1, roundi(e[1] * h))
		_r(im, x - half, y, half * 2 + 1, 1, line)
		_r(im, x - half + 1, y + 1, half * 2 - 1, maxi(1, roundi(h * 0.035)), skin[2].lerp(Color.WHITE, 0.25))
		var pupil := maxi(1, roundi(h * 0.045))
		_r(im, x + (-1 if look < 0.0 else 0) - pupil / 3, y + 1, pupil, maxi(1, roundi(h * 0.035)), who.eye)
		_stroke(im, [[x - half + 1, y + 2 + roundi(h * 0.035)], [x + half - 1, y + 2 + roundi(h * 0.035)]], soft, 1.0, 1.0, face)
	# nose: the far side is only shadow
	_flat(im, _put([[-0.08, -0.52, 1], [-0.075, -0.4], [-0.045, -0.29, 1], [-0.16, -0.29, 1], [-0.13, -0.4]], chin, h, 0.0, back), skin[0] if (lamp.x < 0.0) == back else skin[1], face)
	_stroke(im, _put([[-0.1, -0.5], [-0.135, -0.38], [-0.165, -0.305]], chin, h, 0.0, back), skin[2] if (lamp.x < 0.0) != back else soft, 1.0, 1.0, face)
	_stroke(im, _put([[-0.165, -0.285], [-0.1, -0.27], [-0.04, -0.29]], chin, h, 0.0, back), soft, 1.0, 1.0, face)
	# mouth
	var up: float = { "kind": 0.022, "glad": 0.045, "sad": -0.02, "hard": -0.008 }.get(mood, 0.004)
	_stroke(im, _put([[-0.185, -0.17 - up], [-0.1, -0.165], [0.025, -0.175 - up]], chin, h, 0.0, back), line, maxf(1.0, h * 0.028), 1.0, face)
	_stroke(im, _put([[-0.14, -0.115], [-0.04, -0.115]], chin, h, 0.0, back), soft, 1.0, 1.0, face)
	if who.get("old", false):
		_stroke(im, _put([[-0.02, -0.3], [0.05, -0.22], [0.045, -0.13]], chin, h, 0.0, back), soft, 1.0, 1.0, face)
		_stroke(im, _put([[-0.2, -0.79], [-0.05, -0.77], [0.08, -0.74]], chin, h, 0.0, back), skin[0], 1.0, 1.0, face)
		_stroke(im, _put([[0.16, -0.5], [0.21, -0.46]], chin, h, 0.0, back), soft, 1.0, 1.0, face)
	if who.get("tired", false):
		for e in [-0.2, 0.065]:
			_stroke(im, _put([[e - 0.05, -0.445], [e, -0.425], [e + 0.06, -0.445]], chin, h, 0.0, back), soft, maxf(1.0, h * 0.03), 1.0, face)
	_hair(im, chin, h, who, back)


func _hair(im: Image, chin: Vector2, h: float, who: Dictionary, back: bool) -> void:
	var hair: Array = who.hair
	if not HAIR.has(who.style):
		return
	if who.style == "tied":                                        # the knot at the back
		_shape(im, _put([[0.44, -0.72], [0.56, -0.7], [0.6, -0.55], [0.52, -0.42], [0.42, -0.48]], chin, h, 0.0, back), hair, 1.0, h * 0.06)
	var m := _shape(im, _put(HAIR[who.style], chin, h, 0.0, back), hair, 1.0, h * 0.13)
	for i in 5:                                                    # combed back
		var y := -1.02 + i * 0.075
		_stroke(im, _put([[-0.2 + i * 0.07, y + 0.02], [0.08 + i * 0.05, y - 0.01], [0.34 + i * 0.02, y + 0.16]], chin, h, 0.0, back), hair[2] if i % 2 == 0 else hair[0], 1.0, 1.0, m)


## Things people wear on their heads, and in front of their eyes.
func _wear(im: Image, chin: Vector2, h: float, what: String, mat: Array, look := -1.0) -> void:
	var back := look > 0.0
	match what:
		"glasses":
			for e in [[-0.2, 0.085], [0.065, 0.115]]:
				var c: Array = _put([[e[0], -0.51]], chin, h, 0.0, back)[0]
				for a in 40:
					var q := Vector2(c[0], c[1]) + Vector2.from_angle(a * TAU / 40.0) * Vector2(e[1] * h, 0.095 * h)
					_p(im, roundi(q.x), roundi(q.y), mat[2] if q.x < c[0] else mat[1])
			_stroke(im, _put([[-0.115, -0.53], [-0.05, -0.53]], chin, h, 0.0, back), mat[1])
			_stroke(im, _put([[0.18, -0.53], [0.3, -0.56]], chin, h, 0.0, back), mat[1])
		"moustache":
			_shape(im, _put([[-0.24, -0.2, 1], [-0.17, -0.265], [-0.09, -0.245], [0.0, -0.265], [0.09, -0.2, 1], [0.0, -0.18], [-0.09, -0.2], [-0.17, -0.175]], chin, h, 0.0, back), mat, 1.0, 1.0)
		"hat":                                                       # brim, crown, band
			_shape(im, _put([[-0.36, -0.8, 1], [-0.33, -1.24], [-0.1, -1.36], [0.05, -1.29], [0.22, -1.36], [0.42, -1.2], [0.46, -0.82, 1]], chin, h, 0.0, back), mat, 1.0, h * 0.2)
			_flat(im, _put([[-0.36, -0.82, 1], [-0.355, -0.95, 1], [0.45, -0.96, 1], [0.46, -0.82, 1]], chin, h, 0.0, back), mat[3])
			_shape(im, _put([[-0.66, -0.7], [-0.4, -0.83], [0.05, -0.86], [0.5, -0.84], [0.76, -0.72], [0.45, -0.74], [0.0, -0.75], [-0.4, -0.73]], chin, h, 0.0, back), mat, 1.0, 2.0)
		"good hat":                                                  # a Sunday one, with a flower
			_shape(im, _put([[-0.34, -0.8, 1], [-0.36, -1.1], [-0.12, -1.25], [0.2, -1.24], [0.44, -1.08], [0.44, -0.8, 1]], chin, h, 0.0, back), mat, 1.0, h * 0.2)
			_shape(im, _put([[-0.6, -0.74], [-0.36, -0.88], [0.05, -0.91], [0.46, -0.87], [0.66, -0.7], [0.42, -0.76], [0.0, -0.79], [-0.38, -0.78]], chin, h, 0.0, back), mat, 1.0, 2.0)
			_stroke(im, _put([[-0.35, -0.91], [0.05, -0.96], [0.45, -0.91]], chin, h, 0.0, back), Color("7a2a34"), h * 0.07, h * 0.07)
			for a in 5:
				var c: Array = _put([[0.2 + cos(a * TAU / 5.0) * 0.07, -1.0 + sin(a * TAU / 5.0) * 0.07]], chin, h, 0.0, back)[0]
				_blob(im, int(c[0]), int(c[1]), h * 0.055, h * 0.055, Color("c85a64") if a % 2 else Color("e08a90"))
			var mid: Array = _put([[0.2, -1.0]], chin, h, 0.0, back)[0]
			_blob(im, int(mid[0]), int(mid[1]), h * 0.035, h * 0.035, Color("f0d890"))


# --- checking ----------------------------------------------------------------

## Several pictures on one sheet, enlarged. For looking at, not for the game.
func _contact(pictures: Array, path: String, scale := 2, across := 2) -> void:
	var rows := ceili(float(pictures.size()) / across)
	var out := Image.create(across * (W * scale + 8), rows * (H * scale + 8), false, Image.FORMAT_RGBA8)
	out.fill(Color("505058"))
	for i in pictures.size():
		var big: Image = (pictures[i] as Image).duplicate()
		big.resize(W * scale, H * scale, Image.INTERPOLATE_NEAREST)
		out.blit_rect(big, Rect2i(0, 0, W * scale, H * scale), Vector2i((i % across) * (W * scale + 8), (i / across) * (H * scale + 8)))
	out.save_png(path)
