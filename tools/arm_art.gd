extends "res://tools/cutscene_art.gd"
## Arms, and knees: two straight halves with a corner between them, never one
## bent pipe.
##
## In heads, like everything else about a person: from the shoulder to the
## elbow is 1.5, from there to the wrist 1.15. Less than that is an arm coming
## at you; much less, or any more, is somebody else's arm.

const THICK := 0.25                                              # a sleeve at the shoulder, middle to edge


## One bent limb, worked out.
class Limb:
	var a: Vector2                                                 # shoulder, elbow, wrist
	var b: Vector2
	var c: Vector2
	var ra: float                                                  # and how thick it is there
	var rb: float
	var rc: float
	var u: Vector2                                                 # which way each half goes
	var f: Vector2
	var out_u: Vector2                                              # and which side of it is the outside of the bend
	var out_f: Vector2
	var bent: float                                                 # 0: straight
	var crook: float                                               # how far along the forearm the two halves part

	func _init(joints: Array, thick: Array) -> void:
		a = joints[0]
		b = joints[1]
		c = joints[2]
		ra = thick[0]
		rb = thick[1]
		rc = thick[2]
		u = (b - a).normalized()
		f = (c - b).normalized()
		var side := -1.0 if u.cross(f) < 0.0 else 1.0
		out_u = u.orthogonal() * side
		out_f = f.orthogonal() * side
		bent = absf(u.angle_to(f))
		crook = rb * tan(minf(bent, 2.9) / 2.0)

	## Straight sides, a little fuller where the muscle is.
	func half(from: Vector2, to: Vector2, r0: float, r1: float, full: float, peak: float) -> PackedVector2Array:
		var way := (to - from).normalized()
		var side := way.orthogonal()
		var near := PackedVector2Array()
		var far := PackedVector2Array()
		for i in 13:
			var t := i / 12.0
			var r := lerpf(r0, r1, t) * (1.0 + full * sin(PI * pow(t, peak)))
			near.append(from.lerp(to, t) + side * r)
			far.append(from.lerp(to, t) - side * r)
		far.reverse()
		near.append_array(far)
		return near

	func upper() -> PackedVector2Array:
		return half(a, b, ra, rb, 0.03, 0.8)

	## flat: how round the open end of the sleeve is.
	func fore(flat := 0.0) -> PackedVector2Array:
		var out := half(b, c, rb, rc, 0.06, 0.5)
		if flat > 0.0:
			var tip := PackedVector2Array()
			var side := f.orthogonal() * rc
			for i in range(1, 8):
				tip.append(c + side * cos(PI * i / 8.0) + f * rc * flat * sin(PI * i / 8.0))
			for i in tip.size():
				out.insert(13 + i, tip[i])
		return out

	## The bone, at the outside of the bend.
	func corner() -> PackedVector2Array:
		var out := PackedVector2Array([b - out_u * rb * 0.4 - out_f * rb * 0.4])
		var from := out_u.angle()
		var turn := out_u.angle_to(out_f)
		var point := minf(0.2, 1.0 / maxf(0.2, cos(bent / 2.0)) - 1.0)
		for i in 17:
			var t := i / 16.0
			var way := Vector2.from_angle(from + turn * t)
			out.append(b + way * rb * (1.0 + point * (1.0 - pow(absf(t * 2.0 - 1.0), 1.3))))
		return out


## Where an arm starts. side: -1 left, 1 right, in the picture.
func _shoulder(chin: Vector2, h: float, side: float) -> Vector2:
	return chin + Vector2(side * 0.85, 0.76) * h


## A sleeve with nobody's coat on the other end of it, or a trouser leg. Three joints.
func _sleeve(im: Image, joints: Array, thick: Array, mat: Array, flat := 0.0) -> Mask:
	return _dress(im, null, Limb.new(joints, thick), mat, flat)


## An arm, shoulder to fingertips. h: how tall their head is; joints: shoulder,
## elbow, where the sleeve stops; hand: as for _hand(), or nothing for just the sleeve.
func _arm(im: Image, body: Mask, h: float, joints: Array, coat: Array, cuff: Array = [], hand := {}, veils: Array = []) -> Mask:
	var bare := hand.is_empty()
	var fat := h * THICK
	var limb := Limb.new(joints, [fat, fat * 0.82, fat * 0.68 if bare else float(hand.long) * 0.205])
	var m := _dress(im, body, limb, coat, 0.5 if bare else 0.0)
	if hand.has("checks"):
		_plaid(im, m, h * 0.27, 0.12, hand.checks[0], hand.checks[1])
	if not bare:
		_hand(im, limb.c, limb.f, hand, cuff, veils)
	return m


## Your own sleeve goes away from you, so it lies over the cuff: draw the hand
## first. wrist, long, arm: the hand's. It comes straight from outside the picture.
func _own_sleeve(im: Image, wrist: Vector2, long: float, arm: Vector3, coat: Array) -> Mask:
	var way := Vector2(arm.x, arm.y).normalized()
	var end := wrist - way * long * 0.15
	var limb := Limb.new([end - way * long * 3.6, end - way * long * 1.8, end], [long * 0.36, long * 0.3, long * 0.21])
	return _dress(im, null, limb, coat, clampf(absf(arm.normalized().z), 0.15, 1.0))


## Cloth over a limb: the half further away, then the half in front of it, and
## what the one does to the other.
func _dress(im: Image, body: Mask, l: Limb, mat: Array, flat: float) -> Mask:
	var upper := _cut(l.upper())
	upper.add(_cut(l.corner()))
	var fore := _cut(l.fore(flat))
	var sewn := {}
	if body:
		sewn = _sew(im, body, upper, l, mat)
	var whole := Mask.new()
	whole.add(upper)
	whole.add(fore)
	if body:
		_shade_under(im, fore, whole, body)
	_ink(im, whole, mat[3], sewn.get("coat"))
	_cloth(im, upper, mat, l.ra * 0.72, whole, sewn)

	# the half in front: its own light and its own edge, except where it's still the elbow
	var crease := minf(l.rb * 0.55, l.crook * 0.6)
	var joint := Mask.new()
	joint.add(fore)
	for y in range(upper.box.position.y, upper.box.end.y):
		for x in range(upper.box.position.x, upper.box.end.x):
			var i := y * W + x
			if upper.bits[i] == 0:
				continue
			var along := (Vector2(x + 0.5, y + 0.5) - l.b).dot(l.f)
			if along < crease:
				joint.bits[i] = 1
			elif fore.bits[i] == 0:
				if fore.has(x - 1, y) or fore.has(x + 1, y) or fore.has(x, y - 1) or fore.has(x, y + 1):
					im.set_pixel(x, y, mat[3])
				elif (BAYER[(y & 3) * 4 + (x & 3)] < 10 or _near(fore, x, y, 2)) and _near(fore, x, y, 4):
					im.set_pixel(x, y, mat[0])
	joint.box = whole.box
	_cloth(im, fore, mat, l.rb * 0.74, joint)
	if body and body.front:                                         # where it comes out of the armhole
		var hole: Mask = sewn.hidden
		for y in range(upper.box.position.y, upper.box.end.y):
			for x in range(upper.box.position.x, upper.box.end.x):
				if upper.bits[y * W + x] == 1 and hole.bits[y * W + x] == 0 and (hole.has(x - 1, y) or hole.has(x + 1, y) or hole.has(x, y - 1) or hole.has(x, y + 1)):
					im.set_pixel(x, y, mat[3])
	if body:
		_plug(im, body, whole, mat[3])
	if l.b.distance_to(l.c) > l.rb * 2.2:                            # rolled up, there's nothing left to fold
		_folds(im, whole, fore, l, mat)
	return whole


## A gap you couldn't get a finger into, between an arm and a coat, is only dark.
func _plug(im: Image, body: Mask, arm: Mask, c: Color) -> void:
	var b := arm.box.grow(1).intersection(Rect2i(0, 0, W, H))
	var seen := {}
	for y in range(b.position.y, b.end.y):
		for x in range(b.position.x, b.end.x):
			var start := Vector2i(x, y)
			if seen.has(start) or arm.has(x, y) or body.has(x, y):
				continue
			var gap: Array[Vector2i] = [start]
			seen[start] = true
			var open := false
			var i := 0
			while i < gap.size():
				var q := gap[i]
				i += 1
				for way: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
					var n := q + way
					if not b.has_point(n):
						open = true
					elif not seen.has(n) and not arm.has(n.x, n.y) and not body.has(n.x, n.y):
						seen[n] = true
						gap.append(n)
			if not open and gap.size() < 16:
				for q in gap:
					im.set_pixel(q.x, q.y, c)


func _near(m: Mask, x: int, y: int, d: int) -> bool:
	return m.has(x - d, y) or m.has(x + d, y) or m.has(x, y - d) or m.has(x, y + d)


## What an arm in front of a coat keeps the light off.
func _shade_under(im: Image, fore: Mask, whole: Mask, body: Mask) -> void:
	var b := fore.box.grow(5).intersection(Rect2i(0, 0, W, H))
	for y in range(b.position.y, b.end.y):
		for x in range(b.position.x, b.end.x):
			var i := y * W + x
			if body.bits[i] == 0 or whole.bits[i] == 1:
				continue
			for d in range(1, 5):
				var qx := roundi(x + lamp.x * d)
				var qy := roundi(y + lamp.y * d)
				if qx >= 0 and qy >= 0 and qx < W and qy < H and fore.bits[qy * W + qx] == 1:
					if d < 4 or BAYER[(y & 3) * 4 + (x & 3)] < 8:
						im.set_pixel(x, y, im.get_pixel(x, y).darkened(0.32))
					break


## Lit on one side and not on the other. edge: everything it's part of.
func _cloth(im: Image, m: Mask, mat: Array, shade: float, edge: Mask, sewn := {}) -> void:
	for y in range(m.box.position.y, m.box.end.y):
		for x in range(m.box.position.x, m.box.end.x):
			var i := y * W + x
			if m.bits[i] == 0:
				continue
			var grain: float = (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0
			var part := edge
			if not sewn.is_empty():
				var far: float = (Vector2(x, y) - (sewn.from as Vector2)).dot(sewn.down) / float(sewn.fat)
				var inside: bool = (sewn.box as Rect2i).has_point(Vector2i(x, y))
				if (sewn.hidden as Mask).bits[i] == 1 or (sewn.plain and (sewn.body as Mask).bits[i] == 1 and inside and far < grain * 1.1):
					continue
				if inside and far < 1.2 + grain * 0.7:
					part = sewn.both
			var c: Color = mat[1]
			if not part.has(roundi(x + lamp.x * 1.5), roundi(y + lamp.y * 1.5)):
				c = mat[2]
			elif not part.has(roundi(x - lamp.x * shade), roundi(y - lamp.y * shade)):
				c = mat[0]
			elif grain < 0.5 and not part.has(roundi(x - lamp.x * shade * 1.45), roundi(y - lamp.y * shade * 1.45)):
				c = mat[0]
			im.set_pixel(x, y, c)


## Cloth has nowhere to go inside a bend, so it folds: from there, across both
## halves, further apart as they go.
func _folds(im: Image, whole: Mask, fore: Mask, l: Limb, mat: Array) -> void:
	var r := l.rb
	var lines: Array = []                                          # from, to, on which half
	if l.bent < 0.02:                                               # nearly nothing to fold: a few, near the cuff
		for fold: Array in [[1.1, 1.0, 1.9], [2.3, -1.0, 1.5], [3.6, 1.0, 2.0]]:
			var from: Vector2 = l.c - l.f * l.rc * fold[0] + l.out_f * l.rc * fold[1] * 1.02
			lines.append([from, from - l.out_f * l.rc * fold[1] * 0.95 - l.f * l.rc * (fold[2] - 1.0), true])
	elif l.bent > 0.6:
		var at := l.b - l.out_f * r + l.f * minf(l.crook, r * 1.7)
		lines = [[at + l.f * r * 1.05 + l.out_f * r * 0.1, at + l.out_f * r * 1.15 + l.f * r * 0.55, true]]
		var up := l.b - l.out_u * r - l.u * minf(l.crook, r * 1.7)
		lines.append([up + l.out_u * r * 0.25 - l.u * r * 1.35, up + l.out_u * r * 1.25 - l.u * r * 0.9, false])
	else:
		for t: float in [-0.55, 0.15, 0.8]:
			var way := l.u if t < 0.0 else l.f
			var side := l.out_u if t < 0.0 else l.out_f
			lines.append([l.b - side * r * 0.95 + way * r * absf(t) * 1.2, l.b + side * r * (0.15 - absf(t) * 0.2) + way * r * absf(t) * 2.1, t > 0.0])
	for line: Array in lines:
		var a: Vector2 = line[0]
		var b: Vector2 = line[1]
		var bow := (b - a).orthogonal() * 0.12 * (1.0 if (b - a).orthogonal().dot(l.f) > 0.0 else -1.0)
		var on := Mask.new()                                          # only on its own half
		on.box = whole.box
		for y in range(on.box.position.y, on.box.end.y):
			for x in range(on.box.position.x, on.box.end.x):
				var i := y * W + x
				on.bits[i] = 1 if whole.bits[i] == 1 and (fore.bits[i] == 1) == bool(line[2]) else 0
		var mid := a.lerp(b, 0.5) + bow
		_stroke(im, [[a.x, a.y], [mid.x, mid.y], [b.x, b.y]], mat[0].lerp(mat[3], 0.55), 2.0 if r > 5.0 else 1.0, 1.0, on)
		if r > 5.0:                                                     # and the ridge beside it
			var lit := lamp.normalized() * -1.6
			_stroke(im, [[a.lerp(b, 0.12).x + lit.x, a.lerp(b, 0.12).y + lit.y], [mid.x + lit.x, mid.y + lit.y], [a.lerp(b, 0.8).x + lit.x, a.lerp(b, 0.8).y + lit.y]], (mat[1] as Color).lerp(mat[2], 0.2), 1.0, 1.0, on)


## Sets a sleeve into a coat: one outline round the shoulder, and no seam
## until the armpit. Changes the sleeve to fit; returns what's needed to paint it.
func _sew(im: Image, body: Mask, m: Mask, l: Limb, mat: Array) -> Dictionary:
	var fat := l.ra
	var from := l.a - l.u * fat * 0.8                               # inside the coat
	var box := Rect2i(Vector2i(from.lerp(l.a, 0.6)) - Vector2i.ONE * int(fat * 2.0), Vector2i.ONE * int(fat * 4.0)).intersection(Rect2i(0, 0, W, H))
	m.add(_cut(l.half(from, l.a, fat * 0.62, fat, 0.0, 1.0)))
	m.box = m.box.merge(box)
	for y in range(box.position.y, box.end.y):                     # a round head on it
		for x in range(box.position.x, box.end.x):
			if Vector2(x + 0.5, y + 0.5).distance_to(from) < fat * 0.62:
				m.bits[y * W + x] = 1
	var both := Mask.new()
	both.add(body)
	both.add(m)
	var disc: Array[Vector2i] = []
	for y in range(-5, 6):
		for x in range(-5, 6):
			if x * x + y * y <= 27:
				disc.append(Vector2i(x, y))
	var more := PackedInt32Array()
	var less := PackedInt32Array()
	for y in range(box.position.y, box.end.y):                     # and nothing sticking out, or in
		for x in range(box.position.x, box.end.x):
			var i := y * W + x
			if body.bits[i] == 1:
				continue
			var n := 0
			for o in disc:
				if both.has(x + o.x, y + o.y):
					n += 1
			if n * 2 > disc.size() and m.bits[i] == 0:
				more.append(i)
			elif n * 2 <= disc.size() and m.bits[i] == 1:
				less.append(i)
	for i in more:
		m.bits[i] = 1
		both.bits[i] = 1
	for i in less:
		m.bits[i] = 0
		both.bits[i] = 0

	# the coat's own lit edge, where it isn't an edge any more
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if body.bits[y * W + x] == 1 and not body.has(roundi(x + lamp.x * 2.0), roundi(y + lamp.y * 2.0)) and both.has(roundi(x + lamp.x * 2.0), roundi(y + lamp.y * 2.0)):
				im.set_pixel(x, y, mat[1] if both.has(roundi(x - lamp.x * body.shade), roundi(y - lamp.y * body.shade)) else mat[0])

	var coat := Mask.new()                                         # the part it is still one with
	coat.box = box
	var hidden := Mask.new()                                       # under a waistcoat, down to its armhole
	hidden.box = box
	var inward := l.u.orthogonal() * (1.0 if l.u.orthogonal().dot(Vector2(body.box.get_center()) - l.a) > 0.0 else -1.0)
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var i := y * W + x
			var at := Vector2(x, y) - from
			if body.bits[i] == 1 and at.dot(l.u) < fat * 1.5:
				coat.bits[i] = 1
			if body.front and body.front.bits[i] == 1:
				var q := (Vector2(x, y) - l.a) / fat
				if q.dot(inward) > lerpf(-1.0, 1.0, clampf((q.dot(l.u) + 0.5) / 1.6, 0.0, 1.0)):
					hidden.bits[i] = 1
	return { "from": from, "down": l.u, "fat": fat, "box": box, "both": both, "body": body, "coat": coat, "hidden": hidden, "plain": body.front == null }
