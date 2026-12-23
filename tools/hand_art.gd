extends RefCounted
## Hands, in the round: a skeleton with real proportions, bent into a pose,
## turned any way, left or right, lit by the picture's lamp and brought down
## to its few colours.
##
## Directions are the picture's: x to the right, y DOWN, z out towards you.
## Sizes are in hands: 1 = from the wrist to the tip of the middle finger,
## which is a bit less than a face is tall. Places on the hand itself are
## (along the fingers, towards the thumb, out of the palm).

const W := 320
const H := 180
const FINE := 4                                                 # looked at this much closer first
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const NOWHERE := -1.0e9

enum { PALM, THUMB, INDEX, MIDDLE, RING, LITTLE, CUFF, HOLE, THING }

const KNUCKLES := [Vector3(0.465, 0.15, -0.005), Vector3(0.485, 0.05, -0.016), Vector3(0.455, -0.05, -0.012), Vector3(0.405, -0.142, 0.0)]
const ROOTS := [Vector3(0.08, 0.06, 0.0), Vector3(0.07, 0.02, -0.005), Vector3(0.07, -0.025, -0.005), Vector3(0.08, -0.065, 0.0)]
const BONES := [[0.245, 0.143, 0.068], [0.266, 0.17, 0.076], [0.244, 0.165, 0.074], [0.2, 0.117, 0.064]]
const THICK := [[0.056, 0.051, 0.046, 0.04], [0.057, 0.052, 0.047, 0.041], [0.054, 0.049, 0.044, 0.038], [0.047, 0.043, 0.039, 0.034]]
const THUMB_ROOT := Vector3(0.1, 0.1, 0.03)
const THUMB_BONES := [0.25, 0.185, 0.115]
const THUMB_THICK := [0.072, 0.06, 0.054, 0.046]

## Index, middle, ring, little: how far each joint is closed, and the spread (degrees).
## Then the thumb: which way each bone goes, and which way the nail looks.
const POSES := {
	"reach": [[8, 14, 8, 6], [10, 18, 10, 0], [15, 22, 12, -6], [20, 24, 14, -14],
		[Vector3(0.7, 0.6, 0.4), Vector3(0.78, 0.6, 0.18), Vector3(0.86, 0.5, 0.06), Vector3(-0.3, 0.6, -0.7)]],
	"rest": [[22, 30, 14, 4], [24, 34, 16, 0], [28, 36, 16, -4], [32, 34, 16, -10],
		[Vector3(0.78, 0.5, 0.38), Vector3(0.93, 0.28, 0.24), Vector3(0.97, 0.08, 0.2), Vector3(-0.2, 0.6, -0.75)]],
	"fist": [[68, 96, 52, 0], [70, 98, 52, 0], [72, 98, 52, 0], [74, 96, 52, 0],
		[Vector3(0.68, 0.3, 0.67), Vector3(0.72, -0.2, 0.66), Vector3(0.3, -0.93, 0.16), Vector3(0.1, 0.2, 0.97)]],
	"grip": [[58, 84, 40, 0], [60, 86, 40, 0], [62, 86, 40, 0], [64, 84, 40, 0],
		[Vector3(0.66, 0.34, 0.68), Vector3(0.72, -0.1, 0.7), Vector3(0.45, -0.86, 0.24), Vector3(0.1, 0.2, 0.97)]],
	"gun": [[20, 46, 26, 0], [60, 88, 42, 0], [62, 88, 42, 0], [64, 86, 42, 0],
		[Vector3(0.7, 0.42, 0.58), Vector3(0.94, 0.02, 0.35), Vector3(0.8, -0.57, 0.18), Vector3(0.0, 0.3, 0.95)]],
	"pen": [[48, 45, 12, 0], [56, 52, 20, 0], [64, 62, 26, 0], [68, 66, 26, 0],
		[Vector3(0.7, 0.33, 0.63), Vector3(0.82, 0.1, 0.56), Vector3(0.93, -0.2, 0.3), Vector3(-0.2, 0.8, 0.0)]],
	"point": [[12, 8, 4, 2], [66, 92, 46, 0], [70, 96, 48, 0], [72, 94, 48, 0],
		[Vector3(0.7, 0.36, 0.62), Vector3(0.82, -0.12, 0.56), Vector3(0.6, -0.76, 0.24), Vector3(0.0, 0.3, 0.95)]],
	"hold": [[34, 22, 8, 3], [36, 24, 8, 0], [38, 24, 8, -3], [40, 24, 8, -7],
		[Vector3(0.7, 0.36, 0.62), Vector3(0.88, 0.0, 0.47), Vector3(0.98, -0.1, 0.16), Vector3(0.0, 0.2, 0.97)]],
	"wrap": [[42, 66, 30, 2], [44, 68, 30, 0], [46, 68, 30, -2], [48, 66, 30, -4],
		[Vector3(0.76, 0.52, 0.4), Vector3(0.95, 0.22, 0.22), Vector3(0.99, 0.0, 0.1), Vector3(-0.1, 0.75, -0.6)]],
	"flat": [[6, 12, 8, 5], [8, 14, 8, 0], [10, 16, 10, -5], [12, 18, 12, -11],
		[Vector3(0.76, 0.56, 0.32), Vector3(0.88, 0.44, 0.16), Vector3(0.95, 0.28, 0.1), Vector3(-0.2, 0.6, -0.75)]],
	# held from the side: thumb on top, the rest underneath
	"book": [[46, 34, 10, 0], [48, 34, 10, 0], [50, 34, 10, 0], [52, 34, 10, 0],
		[Vector3(0.62, 0.62, 0.5), Vector3(0.66, 0.26, 0.7), Vector3(0.62, -0.08, 0.78), Vector3(0.0, 0.9, -0.3)]],
	# something flat, held by its edge: thumb in front, the rest behind
	"card": [[2, 5, 4, 3], [3, 6, 4, 0], [3, 7, 4, -3], [4, 8, 4, -8],
		[Vector3(0.66, 0.4, 0.64), Vector3(0.9, 0.12, 0.42), Vector3(0.99, 0.0, 0.05), Vector3(0.0, 0.2, 0.97)]],
	# somebody else's hand in it: straight across their palm, then round the edge
	"shake": [[4, 50, 34, 2], [6, 64, 40, 0], [8, 68, 42, -2], [12, 68, 42, -4],
		[Vector3(0.7, 0.6, 0.4), Vector3(0.84, 0.12, 0.52), Vector3(0.95, -0.22, 0.2), Vector3(-0.1, 0.4, 0.9)]],
}


## One hand, as asked for:
##   at      where the wrist is (Vector2)          long   its length, in pixels
##   to      which way it points                   palm   which way the palm looks
##   left    a left hand                           pose   one of POSES, or your own
##   skin    [dark, base, lit, line]               glove  no nails, a bit thicker
##   arm     which way the forearm comes           cuff   a shirt cuff, or nothing
##   deep    nearer (+) or further (-), in pixels   stub  how much bare wrist
##   wrist   if the wrist isn't the same colour    empty  a glove with nobody in it
##   things  what it's holding: [from, to, thick, thick, colours], on the hand
class Hand:
	var at := Vector2.ZERO
	var long := 36.0
	var f := Vector3.RIGHT
	var t := Vector3.UP
	var p := Vector3.BACK
	var arm := Vector3.RIGHT
	var pose: Array = []
	var skin: Array = []
	var cuff: Array = []
	var glove := false
	var deep := 0.0
	var things: Array = []
	var stub := 0.12                                              # how much wrist there is to see
	var wrist: Array = []
	var empty := false

	func _init(ask: Dictionary) -> void:
		at = ask.at
		long = ask.get("long", 36.0)
		deep = ask.get("deep", 0.0)
		f = (ask.to as Vector3).normalized()
		p = ask.palm
		p = (p - f * p.dot(f)).normalized()
		t = f.cross(p) if ask.get("left", false) else p.cross(f)     # y is down, so it's the other way round
		arm = (ask.get("arm", f) as Vector3).normalized()
		var how: Variant = ask.get("pose", "reach")
		pose = POSES[how] if how is String else how
		skin = ask.skin
		cuff = ask.get("cuff", [])
		glove = ask.get("glove", false)
		things = ask.get("things", [])
		stub = ask.get("stub", 0.12 if not cuff.is_empty() else 0.0)
		wrist = ask.get("wrist", [])
		empty = ask.get("empty", false)

	## A place on the hand, in the picture.
	func put(q: Vector3) -> Vector3:
		return Vector3(at.x, at.y, deep) + (f * q.x + t * q.y + p * q.z) * long

	func way(q: Vector3) -> Vector3:
		return f * q.x + t * q.y + p * q.z


## What has been seen so far, close up.
class Look:
	var x0 := 0
	var y0 := 0
	var w := 0
	var h := 0
	var z := PackedFloat32Array()
	var ball := PackedInt32Array()                                # which ball is in front there
	var mid := PackedVector3Array()                                # the balls: middle, size, part, colours, nail
	var size := PackedFloat32Array()
	var part := PackedByteArray()
	var mat := PackedByteArray()
	var nail := PackedVector3Array()

	func _init(box: Rect2i) -> void:
		x0 = box.position.x
		y0 = box.position.y
		w = box.size.x
		h = box.size.y
		z.resize(w * h)
		z.fill(NOWHERE)
		ball.resize(w * h)
		ball.fill(-1)

	## Something round, long and maybe thinner at one end.
	func sweep(a: Vector3, b: Vector3, ra: float, rb: float, which: int, colours: int, back := Vector3.ZERO) -> void:
		var n := maxi(1, ceili(a.distance_to(b) / maxf(1.0, minf(ra, rb) * 0.28)))
		for s in n + 1:
			var k := float(s) / n
			var c := a.lerp(b, k)
			var r := lerpf(ra, rb, k)
			var id := mid.size()
			mid.append(c)
			size.append(r)
			part.append(which)
			mat.append(colours)
			nail.append(back if k > 0.25 else Vector3.ZERO)
			for y in range(maxi(y0, ceili(c.y - r - 0.5)), mini(y0 + h - 1, floori(c.y + r - 0.5)) + 1):
				var dy := y + 0.5 - c.y
				var room := r * r - dy * dy
				if room <= 0.0:
					continue
				var half := sqrt(room)
				var row := (y - y0) * w - x0
				for x in range(maxi(x0, ceili(c.x - half - 0.5)), mini(x0 + w - 1, floori(c.x + half - 0.5)) + 1):
					var dx := x + 0.5 - c.x
					var up := c.z + sqrt(maxf(0.0, room - dx * dx))
					if up > z[row + x]:
						z[row + x] = up
						ball[row + x] = id


## Everything soft, as [from, to, thick, thick, part, nail], in hands.
static func _flesh(hand: Hand) -> Array:
	var out: Array = []
	var fat := 1.1 if hand.glove else 1.0
	var none := Vector3.ZERO
	var first: Array[Vector3] = []                                 # a third of the way up each finger
	for i in 4:
		var bend: Array = hand.pose[i]
		var spread := deg_to_rad(bend[3])
		var way := Vector3(cos(spread), sin(spread), 0.0)
		var at: Vector3 = KNUCKLES[i]
		var turn := 0.0
		for j in 3:
			turn += deg_to_rad(bend[j])
			var d := way * cos(turn) + Vector3(0.0, 0.0, sin(turn))
			var back := way * sin(turn) - Vector3(0.0, 0.0, cos(turn))
			var next: Vector3 = at + d * BONES[i][j]
			out.append([at, next, THICK[i][j] * fat, THICK[i][j + 1] * fat, INDEX + i, back if j == 2 and not hand.glove else none])
			if j < 2:                                                # the soft side
				var pad: float = THICK[i][j + 1] * 0.86 * fat
				out.append([at.lerp(next, 0.35) - back * 0.014, at.lerp(next, 0.7) - back * 0.014, pad, pad, INDEX + i, none])
			if j == 0:
				first.append(at.lerp(next, 0.36) - back * 0.006)
			at = next
		out.append([ROOTS[i], KNUCKLES[i], 0.072 * fat, 0.06 * fat, PALM, none])
	for i in 3:                                                    # skin between them
		if first[i].distance_to(first[i + 1]) < 0.17:
			out.append([first[i], first[i + 1], 0.04 * fat, 0.038 * fat, PALM, none])
	out.append([Vector3(0.46, 0.135, 0.028), Vector3(0.405, -0.13, 0.03), 0.05, 0.048, PALM, none])
	out.append([Vector3(0.1, -0.075, 0.035), Vector3(0.32, -0.135, 0.03), 0.074, 0.058, PALM, none])       # heel

	var thumb: Array = hand.pose[4]
	var root := THUMB_ROOT
	var joints: Array[Vector3] = [root]
	for j in 3:
		joints.append(joints[-1] + (thumb[j] as Vector3).normalized() * THUMB_BONES[j])
	out.append([joints[0], joints[1], THUMB_THICK[0] * fat, THUMB_THICK[1] * fat, PALM, none])
	out.append([Vector3(0.13, 0.07, 0.05), joints[0].lerp(joints[1], 0.75) + Vector3(0.0, -0.02, 0.0), 0.08, 0.06, PALM, none])  # ball of the thumb
	for f in [[0.45, 0.45, 0.06], [0.68, 0.6, 0.05], [0.86, 0.72, 0.038]]:                                  # and the web
		out.append([joints[0].lerp(joints[1], f[0]), (ROOTS[0] as Vector3).lerp(KNUCKLES[0], f[1]), f[2], f[2], PALM, none])
	out.append([joints[1], joints[2], THUMB_THICK[1] * fat, THUMB_THICK[2] * fat, THUMB, none])
	var last := (thumb[2] as Vector3).normalized()
	var nail: Vector3 = thumb[3]
	out.append([joints[2], joints[3], THUMB_THICK[2] * fat, THUMB_THICK[3] * fat, THUMB, none if hand.glove else (nail - last * nail.dot(last)).normalized()])
	return out


## Two right hands (or two left ones) in each other, web to web. middle: where
## they meet; way: from the near one to the far one. Give each its own colours.
static func clasp(middle: Vector2, way: Vector2, long: float, near: Dictionary, far: Dictionary, left := false, tilt := 0.36) -> Array:
	var x := way.normalized()
	var up := x.orthogonal() * (-1.0 if left else 1.0)               # where the thumbs are
	var apart := x * (0.33 * cos(tilt) + 0.16 * sin(tilt)) * long
	var drop := up * (0.16 * cos(tilt) - 0.33 * sin(tilt)) * long
	var out: Array = []
	for s: float in [1.0, -1.0]:
		var to := x * s * cos(tilt) - up * sin(tilt)
		var one := (near if s > 0.0 else far).duplicate()
		one.merge({ "at": middle - apart * s - drop, "long": long, "to": Vector3(to.x, to.y, 0.0), "palm": Vector3(0.0, 0.0, -s), "left": left, "pose": "shake", "deep": 0.0 if s > 0.0 else -0.13 * long })
		out.append(one)
	return out


## Draws them all at once, so they can hold on to each other. Returns what they cover.
## veils: [Mask, depth]: anything further back than that is behind it.
static func draw(im: Image, lamp: Vector2, asked: Array, veils: Array = []) -> PackedByteArray:
	var hands: Array[Hand] = []
	for ask: Dictionary in asked:
		hands.append(Hand.new(ask))
	var mats: Array = []
	var longest := 0.0
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	var flesh: Array = []
	for hand in hands:
		longest = maxf(longest, hand.long)
		var soft := _flesh(hand)
		flesh.append(soft)
		for s: Array in soft:
			for q in [hand.put(s[0]), hand.put(s[1])]:
				low = low.min(Vector2(q.x, q.y))
				high = high.max(Vector2(q.x, q.y))
		for s: Array in hand.things:
			for q in [hand.put(s[0]), hand.put(s[1])]:
				low = low.min(Vector2(q.x, q.y))
				high = high.max(Vector2(q.x, q.y))
		var back := hand.at - Vector2(hand.arm.x, hand.arm.y) * hand.long * maxf(0.3, hand.stub)
		low = low.min(back)
		high = high.max(back)
	var room := longest * 0.22 + 2.0
	var box := Rect2i(Vector2i((low - Vector2.ONE * room).floor()), Vector2i((high - low + Vector2.ONE * room * 2.0).ceil())).intersection(Rect2i(-2, -2, W + 4, H + 4))
	var covered := PackedByteArray()
	covered.resize(W * H)
	if not box.has_area():
		return covered
	var fine := Rect2i(box.position * FINE, box.size * FINE)

	# --- look closely
	var n := fine.size.x * fine.size.y
	var z := PackedFloat32Array()
	z.resize(n)
	z.fill(NOWHERE)
	var lit := PackedFloat32Array()                                # how much light it gets
	lit.resize(n)
	var key := PackedByteArray()                                    # hand * 16 + part
	key.resize(n)
	var paint := PackedByteArray()
	paint.resize(n)
	var nails := PackedByteArray()
	nails.resize(n)
	var sun := Vector3(lamp.x, lamp.y, 0.95 * lamp.length()).normalized()
	for who in hands.size():
		var hand := hands[who]
		mats.append(hand.skin)
		var skin := mats.size() - 1
		var palm := Look.new(fine)
		var rest := Look.new(fine)
		var k := hand.long * FINE
		for s: Array in flesh[who]:
			var into: Look = palm if s[4] == PALM else rest
			into.sweep(hand.put(s[0]) * FINE, hand.put(s[1]) * FINE, s[2] * k, s[3] * k, s[4], skin, hand.way(s[5]))
		var bare := skin
		if not hand.wrist.is_empty():
			mats.append(hand.wrist)
			bare = mats.size() - 1
		var side := (hand.t - hand.arm * hand.t.dot(hand.arm)).normalized()                                      # wrist
		for e: float in [-0.055, 0.055]:
			var from := hand.put(Vector3(0.05, 0.0, 0.0)) + side * e * hand.long
			palm.sweep(from * FINE, (from - hand.arm * hand.long * hand.stub) * FINE, 0.09 * k, (0.088 + 0.05 * clampf(hand.stub - 0.2, 0.0, 0.8)) * k, PALM, bare)
		for s: Array in hand.things:
			mats.append(s[4])
			rest.sweep(hand.put(s[0]) * FINE, hand.put(s[1]) * FINE, s[2] * k, s[3] * k, THING, mats.size() - 1)
		var soft := _smooth(palm, maxi(1, int(k * 0.045)))
		for look: Look in [palm, rest]:
			for i in n:
				var id := look.ball[i]
				if id < 0 or look.z[i] <= z[i]:
					continue
				z[i] = look.z[i]
				key[i] = who * 16 + look.part[id]
				paint[i] = look.mat[id]
				var c := look.mid[id]
				var normal: Vector3
				if look == palm:
					normal = soft[i]
				else:
					normal = Vector3(fine.position.x + i % fine.size.x + 0.5 - c.x, fine.position.y + i / fine.size.x + 0.5 - c.y, look.z[i] - c.z) / look.size[id]
				lit[i] = normal.dot(sun)
				nails[i] = 1 if look.nail[id] != Vector3.ZERO and normal.dot(look.nail[id]) > 0.62 else 0
		if not hand.cuff.is_empty():
			mats.append(hand.cuff)
			_cuff(hand, fine, z, key, paint, lit, nails, who, mats.size() - 1, sun)

	return _reduce(im, box, fine, z, key, paint, lit, nails, mats, hands, lamp, sun, veils)


## The palm is one thing, not a bundle of bones: its surface, evened out.
static func _smooth(look: Look, r: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var n := look.w * look.h
	out.resize(n)
	for i in n:
		var id := look.ball[i]
		if id >= 0:
			var c := look.mid[id]
			out[i] = Vector3(look.x0 + i % look.w + 0.5 - c.x, look.y0 + i / look.w + 0.5 - c.y, look.z[i] - c.z) / look.size[id]
	for turn in 2:
		var next := PackedVector3Array()
		next.resize(n)
		for y in look.h:                                             # along
			var sum := Vector3.ZERO
			var row := y * look.w
			for x in range(-r, look.w):
				if x + r < look.w:
					sum += out[row + x + r]
				if x - r - 1 >= 0:
					sum -= out[row + x - r - 1]
				if x >= 0:
					next[row + x] = sum
		for x in look.w:                                             # and down
			var sum := Vector3.ZERO
			for y in range(-r, look.h):
				if y + r < look.h:
					sum += next[(y + r) * look.w + x]
				if y - r - 1 >= 0:
					sum -= next[(y - r - 1) * look.w + x]
				if y >= 0:
					out[y * look.w + x] = sum
		for i in n:
			out[i] = out[i].normalized() if look.ball[i] >= 0 else Vector3.ZERO
	return out


## A shirt cuff: a short tube, and you can see into the end of it.
static func _cuff(hand: Hand, fine: Rect2i, z: PackedFloat32Array, key: PackedByteArray, paint: PackedByteArray, lit: PackedFloat32Array, nails: PackedByteArray, who: int, mat: int, sun: Vector3) -> void:
	var d := hand.arm
	var mid := (hand.put(Vector3.ZERO)) * FINE
	var k := hand.long * FINE
	var r := 0.172 * k
	var s0 := -0.2 * k
	var s1 := -0.045 * k
	var flat := maxf(0.0001, 1.0 - d.z * d.z)
	var reach := int(r + absf(s0)) + 2
	for y in range(maxi(fine.position.y, int(mid.y) - reach), mini(fine.end.y, int(mid.y) + reach)):
		for x in range(maxi(fine.position.x, int(mid.x) - reach), mini(fine.end.x, int(mid.x) + reach)):
			var i := (y - fine.position.y) * fine.size.x + x - fine.position.x
			var q := Vector3(x + 0.5 - mid.x, y + 0.5 - mid.y, 0.0)
			# q + (0, 0, h): on the tube where its distance from the middle line is r
			var along := q.dot(d)
			var a := flat
			var b := -along * d.z
			var c := q.length_squared() - along * along - r * r
			var under := b * b - a * c
			if under > 0.0:
				var h := (-b + sqrt(under)) / a
				var s := along + h * d.z
				if s >= s0 and s <= s1 and mid.z + h > z[i]:
					var normal := (q + Vector3(0.0, 0.0, h) - d * s) / r
					z[i] = mid.z + h
					key[i] = who * 16 + CUFF
					paint[i] = mat
					lit[i] = normal.dot(sun)
					nails[i] = 0
			if d.z > 0.05 or (hand.empty and d.z < -0.05):                 # the end of it
				var end := s1 if d.z > 0.0 else s0
				var h := (end - along) / d.z
				var off := (q + Vector3(0.0, 0.0, h) - d * end).length()
				if off <= r and mid.z + h > z[i]:
					z[i] = mid.z + h
					key[i] = who * 16 + (CUFF if off > r - FINE * 0.9 else HOLE)
					paint[i] = mat
					lit[i] = 0.75 if off > r - FINE * 0.9 else -1.0
					nails[i] = 0


## From close up to the size of the picture, and into its colours.
static func _reduce(im: Image, box: Rect2i, fine: Rect2i, z: PackedFloat32Array, key: PackedByteArray, paint: PackedByteArray, lit: PackedFloat32Array, nails: PackedByteArray,
		mats: Array, hands: Array[Hand], lamp: Vector2, sun: Vector3, veils: Array) -> PackedByteArray:
	var w := box.size.x
	var h := box.size.y
	var n := w * h
	var part := PackedInt32Array()                                  # -1: nothing
	part.resize(n)
	part.fill(-1)
	var deep := PackedFloat32Array()
	deep.resize(n)
	deep.fill(NOWHERE)
	var light := PackedFloat32Array()
	light.resize(n)
	var mat := PackedByteArray()
	mat.resize(n)
	var nail := PackedByteArray()
	nail.resize(n)
	for y in h:
		for x in w:
			var votes := {}
			var most := -1
			var seen := 0
			for v in FINE:
				var row := (y * FINE + v) * fine.size.x + x * FINE
				for u in FINE:
					if z[row + u] > NOWHERE:
						seen += 1
						var id := key[row + u]
						votes[id] = votes.get(id, 0) + 1
						if most < 0 or votes[id] > votes[most]:
							most = id
			if seen * 2 < FINE * FINE:
				continue
			var sum := 0.0
			var far := 0.0
			var hard := 0
			var some := 0
			var i := y * w + x
			for v in FINE:
				var row := (y * FINE + v) * fine.size.x + x * FINE
				for u in FINE:
					if z[row + u] > NOWHERE and key[row + u] == most:
						sum += lit[row + u]
						far += z[row + u]
						hard += nails[row + u]
						mat[i] = paint[row + u]
						some += 1
			part[i] = most
			light[i] = sum / some
			deep[i] = far / some / FINE
			nail[i] = 1 if hard * 2 > some else 0

	var hidden := PackedFloat32Array()                              # how near whatever is in front of it is
	hidden.resize(n)
	hidden.fill(NOWHERE)
	for veil: Array in veils:
		for y in h:
			for x in w:
				var px := box.position.x + x
				var py := box.position.y + y
				if px < 0 or py < 0 or px >= W or py >= H:
					continue
				if veil[0].bits[py * W + px] == 1:
					hidden[y * w + x] = maxf(hidden[y * w + x], veil[1])
	for i in n:
		if part[i] >= 0 and deep[i] < hidden[i]:
			part[i] = -1 - 1                                             # there, but you can't see it

	# --- shadows: does anything stand between here and the lamp
	var slope := sun.z / maxf(0.01, Vector2(sun.x, sun.y).length())
	var to := Vector2(sun.x, sun.y).normalized()
	var tone := PackedByteArray()
	tone.resize(n)
	for y in h:
		for x in w:
			var i := y * w + x
			if part[i] < 0:
				continue
			var hand := hands[part[i] / 16]
			var v := maxf(0.0, light[i]) * 0.9 + 0.1
			for s in range(2, int(hand.long * 0.42)):
				var qx := roundi(x + to.x * s)
				var qy := roundi(y + to.y * s)
				if qx < 0 or qy < 0 or qx >= w or qy >= h:
					break
				if deep[qy * w + qx] > deep[i] + s * slope + hand.long * 0.035:
					v *= 0.42
					break
			if hand.long > 54.0:
				v += (BAYER[((box.position.y + y) & 3) * 4 + ((box.position.x + x) & 3)] / 15.0 - 0.5) * 0.12
			tone[i] = 3 if v > 0.8 else (2 if v > 0.42 else (1 if v > 0.17 else 0))
	for turn in 2:                                                  # nothing on its own
		var was := tone.duplicate()
		for y in range(1, h - 1):
			for x in range(1, w - 1):
				var i := y * w + x
				if part[i] < 0:
					continue
				var same := 0
				var other := -1
				for j: int in [i - 1, i + 1, i - w, i + w]:
					if part[j] == part[i]:
						if was[j] == was[i]:
							same += 1
						else:
							other = was[j]
				if same == 0 and other >= 0:
					tone[i] = other

	# --- colours and lines
	var out := PackedByteArray()
	out.resize(W * H)
	for y in range(-1, h + 1):
		for x in range(-1, w + 1):
			var px := box.position.x + x
			var py := box.position.y + y
			if px < 0 or py < 0 or px >= W or py >= H:
				continue
			var inside := x >= 0 and y >= 0 and x < w and y < h
			var i := y * w + x
			var here := part[i] if inside else -1
			var line := -1.0                                            # how dark a line to draw here
			var by := -1
			for way: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
				var qx := x + way.x
				var qy := y + way.y
				if qx < 0 or qy < 0 or qx >= w or qy >= h:
					continue
				var j := qy * w + qx
				if part[j] < 0:
					continue
				if here < 0:                                               # round the outside
					if inside and hidden[i] > deep[j]:
						continue
					line = 1.0
					by = j
					continue
				var step := deep[j] - deep[i]
				if step < 0.0 or (step == 0.0 and part[j] >= here):
					continue
				var size := hands[here / 16].long
				var a := here % 16
				var b := part[j] % 16
				var need := 0.0
				if part[j] / 16 == here / 16:
					if a == b:
						need = 0.2 if a == PALM else 0.075
					elif a == HOLE or b == HOLE:
						continue
					elif a == PALM or b == PALM:
						need = 0.055 if a != CUFF and b != CUFF else 0.0
				if step >= need * size:
					var hard := 0.9 if step > size * 0.09 else 0.62
					if hard > line:
						line = hard
						by = j
			if here < 0 and line < 0.0:
				continue
			var c: Color
			if here < 0:
				c = (mats[mat[by]] as Array)[3]
			else:
				var m: Array = mats[mat[i]]
				out[py * W + px] = 1
				if here % 16 == HOLE:
					c = (m[3] as Color).lerp(Color.BLACK, 0.35)
				elif line > 0.0:
					c = (m[0] as Color).lerp(m[3], line)
				else:
					c = [(m[0] as Color).lerp(m[3], 0.4), m[0], m[1], m[2]][tone[i]]
					if nail[i] == 1:
						c = c.lerp((m[2] as Color).lerp(Color.WHITE, 0.45), 0.55)
			im.set_pixel(px, py, c)
	return out
