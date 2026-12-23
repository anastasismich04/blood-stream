extends "res://tools/arm_art.gd"
## Draws the cutscene pictures (assets/ui/closeups/, 320x180).
## The text box covers everything below y = 145, the answers the lower right.
##
##   godot --headless --path . -s res://tools/generate_cutscenes.gd
##   ... -- pell_back bell_odile      only these
##   ... -- sheet=C:/some/where.png   and all of them on one sheet, enlarged

const DIR := "res://assets/ui/closeups/"

var warm := _mat(SKIN, 0.3, 0.2)
var pale := _mat(Color("b9aeb0"), 0.3, 0.22)
var gloves := _mat(Color("dcd8d2"), 0.32, 0.6)
var navy := _mat(Color("1c2238"), 0.42, 0.24)
var lining := _mat(Color("5a1a22"), 0.4, 0.2)

var pell := _who(Color("b9aeb0"), Color("d8d2d0"), "combed", Color("4a1e28"), { "tie": Color("d8b458"), "old": true, "shirt": _mat(Color("e4dccc")) })
var rook := _who(Color("b0a6a4"), Color("5e564c"), "thin", Color("3c4046"), { "tie": Color("26282e"), "tired": true, "shirt": _mat(Color("b8b4a8")) })
var vera := _who(SKIN, Color("30241e"), "tied", Color("66625e"), { "tired": true, "shirt": _mat(Color("8c8478")) })
var odile := _who(Color("b4a8a8"), Color("8a8486"), "tied", Color("3a4438"), { "old": true, "wear": "cardigan", "shirt": _mat(Color("c4b8a0")) })
var tomas := _who(Color("b0a29c"), Color("1e1a1a"), "combed", Color("4a3a2c"), { "tie": Color("3a2224"), "wear": "waistcoat", "shirt": _mat(Color("c8bfa8")) })
var lady := _who(Color("bcb0ac"), Color("dcd8d4"), "tied", Color("4c5048"), { "old": true, "shirt": _mat(Color("b8a8a0")) })
var tobias := _who(SKIN, Color("4a3222"), "curls", Color("e4dcc8"), { "wear": "shirt" })
## Nobody ever gets a good look at either of them.
var tall := _who(Color("1a181c"), Color("0c0b0e"), "combed", Color("15141a"), { "shirt": _mat(Color("8c8a90")), "tie": Color("0c0b0e") })
var derrick := _who(SKIN, Color("17120f"), "rough", Color("1c2238"), { "tired": true, "shirt": _mat(Color("d8d0c0")) })
var cough := _who(Color("8c7c74"), Color("3c3632"), "thin", Color("5e2a32"), { "wear": "blanket", "plaid": [Color("a08850"), Color("2a1418")], "shirt": _mat(Color("6a6654")) })

var _sheet := []


## Somebody's right hand, held out to you, palm up. head: how tall theirs is.
func _offered(head: float, skin: Array, more := {}) -> Dictionary:
	var hand := { "long": head * HELD_OUT, "to": Vector3(-0.86, 0.04, 0.5), "palm": Vector3(0.3, -0.42, 0.85), "skin": skin, "lean": 0.5 }
	hand.merge(more, true)
	return hand


func _init() -> void:
	var only := []
	var sheet := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("sheet="):
			sheet = a.trim_prefix("sheet=")
		else:
			only.append(a)
	var all := {
		"pell_tie": _pell_tie, "coat_gun": _coat_gun, "bell_tomas": _bell.bind(false), "bell_odile": _bell.bind(true),
		"pell_back": _pell_back, "pell_gun": _pell_gun, "oak_tracks": _oak_tracks, "pell_hand": _pell_hand,
		"revolver_grip": _revolver_grip, "rook_hand": _rook_hand, "mill_hand": _mill_hand, "hatch_step": _hatch.bind(false), "hatch_hand": _hatch.bind(true), "car_inside": _car_inside,
		"gap_gloves": _gap_gloves, "gap_cough": _gap_cough, "woman_hand": _woman_hand, "august_hand": _august_hand, "offer_book": _offer_book, "four_hooks": _four_hooks,
		"letter_read": _letter_read, "pell_dusk": _pell_dusk, "pen_line": _pen_line, "gloves_chair": _gloves_chair, "vera_hand": _vera_hand, "step_book": _step_book, "vera_desk": _vera_desk,
		"last_table": _table.bind(true, true), "left_gloves": _table.bind(true, false), "left_cough": _table.bind(false, true), "left_none": _table.bind(false, false),
		"glove_off": _glove_off, "aim_gloves": _aim.bind(false), "aim_cough": _aim.bind(true), "aim_both": _aim_both,
		"crowd": _crowd, "vera_gun": _vera_gun, "last_door": _last_door, "last_page": _last_page, "last_hand": _last_hand, "dawn_step": _dawn_step,
		"mask_hand": _mask_hand, "president": _president, "drive_dry": _drive.bind(false), "drive_wet": _drive.bind(true), 
		"home_money": _home.bind(0), "home_photo": _home.bind(1), "home_mark": _home.bind(2), "home_rug": _home.bind(3), "damp_floor": _home.bind(4),
		"wet_street": _wet_street, "last_tree": _last_tree, "next_one": _next_one,
	}
	for id: String in all:
		if not only.is_empty() and not id in only:
			continue
		lamp = Vector2(-0.75, -0.66)
		rng.seed = hash(id)
		var im := _img(W, H)
		im.fill(Color("08070a"))
		(all[id] as Callable).call(im)
		_save(im, DIR + id + ".png")
		_sheet.append(im)
	if sheet != "":
		_contact(_sheet, sheet, 2, 3)
	quit()


# --- Appointments ------------------------------------------------------------

func _panels(im: Image, base := Color("4c473f")) -> void:
	_r(im, 0, 0, W, H, base)
	for i in 7:
		var x := -6 + i * 50
		_r(im, x, 14, 38, 150, base.lightened(0.06))
		_r(im, x, 14, 38, 1, base.lightened(0.2))
		_r(im, x, 14, 1, 150, base.lightened(0.14))
		_r(im, x + 37, 14, 1, 150, base.darkened(0.3))
	_r(im, 0, 0, W, 6, base.darkened(0.35))


## The two oak doors. ajar: 0 shut, 1 wide open.
func _oak(im: Image, x: int, y: int, w: int, h: int, ajar := 0.0) -> void:
	var wood := _mat(Color("6a3c1e"), 0.4, 0.22)
	var k := w / 104.0
	_r(im, x - int(7 * k), y - int(6 * k), w + int(14 * k), h + int(6 * k), Color("1c0f08"))
	_r(im, x - int(5 * k), y - int(4 * k), int(4 * k), h + int(4 * k), Color("3a2010"))
	_r(im, x + w + int(1 * k), y - int(4 * k), int(4 * k), h + int(4 * k), Color("2a170b"))
	_r(im, x, y, w, h, Color("050304"))
	for side in 2:
		var leaf := int(w / 2.0 * (1.0 - ajar * 0.72))
		var lx := x if side == 0 else x + w - leaf
		_r(im, lx, y, leaf, h, wood[1] if side == 0 else wood[1].darkened(0.14))
		_r(im, lx, y, 1, h, wood[2])
		_r(im, lx + leaf - 1, y, 1, h, wood[3])
		var inset := int(leaf * 0.17)
		for p in 2:
			var py := y + int(h * (0.06 + 0.48 * p))
			var ph := int(h * 0.4)
			_r(im, lx + inset, py, leaf - inset * 2, ph, wood[0])
			_r(im, lx + inset + 1, py + 1, leaf - inset * 2 - 2, ph - 2, wood[1].lightened(0.05) if side == 0 else wood[1].darkened(0.06))
			_r(im, lx + inset, py + ph - 1, leaf - inset * 2, 1, wood[2])
		for p in 3:                                                  # hinges
			var hy := y + int(h * (0.07 + p * 0.4))
			_r(im, lx if side == 0 else lx + leaf - int(9 * k), hy, int(9 * k), maxi(2, int(4 * k)), Color("a87828"))
			_r(im, lx if side == 0 else lx + leaf - int(9 * k), hy, int(9 * k), 1, Color("e8c060"))
		var hx := lx + leaf - int(6 * k) if side == 0 else lx + int(3 * k)
		_r(im, hx, y + int(h * 0.44), maxi(2, int(3 * k)), int(9 * k), Color("c89838"))
		_r(im, hx, y + int(h * 0.44), 1, int(9 * k), Color("f4d880"))


## A fresh collar, and both hands at his tie.
func _pell_tie(im: Image) -> void:
	_panels(im)
	_oak(im, 98, 12, 124, 190)
	_glow(im, Vector2(40, 70), 230, 170, Color("e0a45c"), 0.42)
	var chin := Vector2(161, 70)
	var body := _bust(im, chin, 45.0, pell, -1.0, "done", "lr")
	_head(im, chin, 45.0, pell, -1.0, "glad")
	_arm(im, body, 45.0, [_shoulder(chin, 45.0, 1.0), Vector2(228, 154), Vector2(191, 122)], pell.coat, pell.shirt,
		{ "long": 37.0, "to": Vector3(-0.86, -0.46, 0.2), "palm": Vector3(-0.25, 0.1, -0.95), "left": true, "pose": "hold", "skin": pale })
	_arm(im, body, 45.0, [_shoulder(chin, 45.0, -1.0), Vector2(95, 149), Vector2(132, 112)], pell.coat, pell.shirt,
		{ "long": 37.0, "to": Vector3(0.8, -0.55, 0.2), "palm": Vector3(0.3, 0.1, -0.95), "pose": "hold", "skin": pale })
	_r(im, 181, 92, 5, 4, Color("e8dcc4"))                          # the ribbon in his buttonhole
	_r(im, 182, 96, 2, 5, Color("c8b898"))
	_corners(im)


## The hand he keeps inside his coat, and what's in it.
func _coat_gun(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("0c0b10"))
	var shirt := _mat(Color("8c867a"), 0.4, 0.2)
	_shape(im, [[60, -10, 1], [214, -10, 1], [176, 190, 1], [70, 190, 1]], shirt, 0.0, 30.0)
	for i in 4:
		_stroke(im, [[118, 8 + i * 46], [122, 30 + i * 46], [120, 46 + i * 46]], shirt[0], 1.0, 1.0)
		_blob(im, 121, 24 + i * 46, 2.4, 2.4, Color("c8c0ae"))
	_shape(im, [[70, -10, 1], [20, -10, 1], [-10, 190, 1], [84, 190, 1], [92, 100]], navy, 2.0, 16.0)       # near side of the coat
	_stroke(im, [[74, -4], [92, 96], [84, 186]], navy[2], 2.0, 2.0)
	# the other side, held open: lining, a pocket sewn for one thing
	var open := _shape(im, [[196, -10, 1], [330, -10, 1], [330, 190, 1], [168, 190, 1], [176, 100]], lining, 0.0, 0.0)
	for i in 6:
		_stroke(im, [[214 + i * 24, -6], [200 + i * 25, 90], [196 + i * 26, 186]], lining[0], 2.0, 1.0, open)
		_stroke(im, [[216 + i * 24, -6], [202 + i * 25, 90], [198 + i * 26, 186]], lining[2], 1.0, 1.0, open)
	_glow(im, Vector2(300, 60), 150, 160, Color("1a060a"), 0.8, open)
	_stroke(im, [[196, -6], [176, 100], [168, 186]], navy[1], 9.0, 11.0)
	_stroke(im, [[193, -6], [172, 100], [164, 186]], navy[2], 1.0, 1.0)
	var arm := Vector3(0.94, 0.28, -0.25)
	_armed(im, Vector2(208, 80), 0.72, 0.62, GOLD, warm, _mat(Color("d8d0c0")), arm, true)
	var pocket := _shape(im, [[186, 104, 1], [262, 84, 1], [286, 190, 1], [196, 190, 1]], [lining[0], lining[0].lightened(0.06), lining[1], lining[3]], 0.0, 14.0)
	_stroke(im, [[187, 104], [226, 97], [262, 85]], lining[2], 3.0, 3.0)
	_stroke(im, [[190, 110], [228, 103], [264, 91]], Color("a87828"), 1.0, 1.0, pocket)
	_own_sleeve(im, _grip_wrist(Vector2(208, 80), 0.72, 0.62, true), GRIP * 0.72, arm, navy)
	_corners(im)


## Somebody in the Mute Bell, keeping a promise. It hasn't got a rope.
func _bell(im: Image, hers: bool) -> void:
	_bricks(im, 0, 0, W, 180, Color("2a2220"), Color("1a1412"))
	_r(im, 0, 128, W, 52, Color("22332e"))
	_r(im, 0, 128, W, 2, Color("3c5a50"))
	for x in range(0, W, 14):
		_r(im, x, 130, 1, 50, Color("182622"))
	for i in 9:                                                    # bottles, behind
		var c: Color = [Color("2e5a48"), Color("6a2430"), Color("8a7434"), Color("2c3a5c")][i % 4]
		_r(im, 6 + i * 11, 66 - i % 3 * 3, 6, 18 + i % 3 * 3, c)
		_r(im, 8 + i * 11, 60 - i % 3 * 3, 2, 7, c)
	_r(im, 0, 84, 106, 4, Color("5a3418"))
	_glow(im, Vector2(60, 150), 260, 190, Color("e08a3c"), 0.5)
	_r(im, 0, 0, W, 9, Color("3a2414"))
	var brass := _mat(Color("8a7a44"), 0.5, 0.35)
	var at := Vector2(230, 16)
	_r(im, 222, 0, 16, 18, brass[3])                                # bolted to the beam
	_r(im, 224, 0, 12, 17, brass[1])
	_r(im, 224, 0, 2, 17, brass[2])
	for i in 3:                                                    # you can almost hear it
		for side in [-1.0, 1.0]:
			_stroke(im, _put([[side * (60 + i * 11), 98 - i * 3], [side * (68 + i * 12), 80 - i * 4], [side * (66 + i * 12), 60 - i * 4]], at, 1.0, 0.0), Color("a8915c").darkened(0.12 * i), 1.0, 1.0)
	var bell := [[-12, 0], [12, 0], [20, 9], [25, 34], [30, 62], [42, 82], [52, 92, 1], [-52, 92, 1], [-42, 82], [-30, 62], [-25, 34], [-20, 9]]
	_flat(im, _put(_grown(bell, 1.6), at, 1.0, 0.0), brass[3])
	var m := _shape(im, _put(bell, at, 1.0, 0.0), brass, 2.0, 24.0)
	for y in [60, 82]:
		_stroke(im, _put([[-60, y], [0, y + 5], [60, y]], at, 1.0, 0.0), brass[0], 2.0, 2.0, m)
	for i in 30:                                                   # verdigris
		var q := at + Vector2(rng.randf_range(4, 40), rng.randf_range(20, 90))
		if m.has(int(q.x), int(q.y)):
			_r(im, int(q.x), int(q.y), 2, 1, Color("4a7a64"))
	_shape(im, [[216, 48, 1], [246, 48, 1], [246, 62, 1], [216, 62, 1]], _mat(Color("c8a850")), 1.0, 2.0)      # RUNG ONCE
	for i in 2:
		_r(im, 219, 52 + i * 5, 9, 1, Color("4a3814"))
		_r(im, 230, 52 + i * 5, 13 - i * 4, 1, Color("4a3814"))
	var who := odile if hers else tomas
	lamp = Vector2(-0.4, -0.9)
	for a in [-2.6, -2.0, 2.2, 2.8, 3.4]:                           # where it lands
		var way := Vector2.from_angle(a)
		var hit := Vector2(200, 72)
		_stroke(im, [[hit.x + way.x * 5, hit.y + way.y * 5], [hit.x + way.x * 13, hit.y + way.y * 13]], Color("f4e4a8"), 2.0, 1.0)
	var chin := Vector2(84, 98)
	var sleeve: Array = odile.coat if hers else tomas.shirt
	var body := _bust(im, chin, 40.0, who, 1.0, "done", "r")
	_head(im, chin, 40.0, who, 1.0, "hard")
	_wear(im, chin, 40.0, "glasses" if hers else "moustache", GOLD if hers else tomas.hair, 1.0)
	var iron := _mat(Color("4a4a50"), 0.4, 0.5)
	var held := [Vector3(0.3, -0.2, 0.12), Vector3(0.3 + 0.678 * 1.72, -0.2 + 0.735 * 1.72, 0.12)]                 # his poker, or his hammer
	var hand := { "long": 33.0, "to": Vector3(0.76, -0.64, 0.12), "palm": Vector3(-0.1, 0.05, 1.0), "left": true, "pose": "grip", "skin": who.skin, "lean": 0.1,
		"things": [[held[0], held[1], 0.05, 0.034, iron] if hers else [held[0], held[1], 0.056, 0.05, _mat(Color("8a5a34"), 0.4, 0.3)]] }
	_arm(im, body, 40.0, [_shoulder(chin, 40.0, 1.0), Vector2(139, 157), Vector2(168, 134)], sleeve, _mat(Color("c4b8a0")) if hers else [], hand)
	if hers:
		_stroke(im, [[186, 75], [186, 66], [192, 61], [198, 64], [200, 70]], iron[3], 4.4, 4.0)
		_stroke(im, [[186, 75], [186, 66], [192, 61], [198, 64], [200, 70]], iron[1], 2.4, 2.0)
	else:
		_shape(im, _put([[-15, -7, 1], [12, -6, 1], [18, -8, 1], [22, -8, 1], [22, 8, 1], [18, 8, 1], [12, 6, 1], [-15, 5, 1]], Vector2(181, 71), 1.0, 0.04), iron, 1.0, 4.0)
	_corners(im)


## He comes back. Nobody ever has.
func _pell_back(im: Image) -> void:
	_panels(im, Color("38342f"))
	_oak(im, 74, 6, 176, 200, 0.8)
	_glow(im, Vector2(166, 190), 70, 66, Color("7a1216"), 0.7)
	for i in 5:                                                    # stairs, behind him, going down
		_r(im, 112 + i * 5, 150 - i * 9, 104 - i * 10, 2, Color("241012").lightened(0.02 * i))
	_glow(im, Vector2(20, 60), 190, 170, Color("d89850"), 0.36)
	var chin := Vector2(176, 62)
	var body := _bust(im, chin, 43.0, pell, -1.0, "undone", "l")
	_head(im, chin, 43.0, pell, -1.0, "sad")
	_arm(im, body, 43.0, [_shoulder(chin, 43.0, -1.0), Vector2(113, 134), Vector2(79, 117)], pell.coat, pell.shirt, _offered(43.0, pale))
	_corners(im)


## What he comes back to.
func _pell_gun(im: Image) -> void:
	_panels(im, Color("34302b"))
	_r(im, 0, 118, W, 62, Color("2c2a27"))
	_shape(im, [[66, 118, 1], [132, 118, 1], [176, 190, 1], [22, 190, 1]], _mat(Color("4a161c")), 0.0, 0.0)
	_oak(im, 62, 14, 74, 104, 0.8)
	_glow(im, Vector2(100, 116), 30, 26, Color("7a1216"), 0.6)
	_glow(im, Vector2(0, 60), 170, 150, Color("d89850"), 0.34)
	var body := _whole(im, Vector2(102, 46), 23.0, pell, 1.0, "sad", 104, 142, "undone", "r")
	_arm(im, body, 23.0, [_shoulder(Vector2(102, 46), 23.0, 1.0), Vector2(134, 86), Vector2(153, 77)], pell.coat, pell.shirt,
		{ "long": 20.0, "to": Vector3(0.95, -0.05, 0.25), "palm": Vector3(0.0, -0.45, 0.88), "left": true, "skin": pale })
	_pointed(im, Vector2(228, 104), GOLD, navy, _mat(Color("d8d0c0")))
	_corners(im)


## Your own arm, from the bottom right, with a gun at the end of it.
func _pointed(im: Image, at: Vector2, metal: Array, coat: Array, shirt: Array) -> void:
	var arm := Vector3(-0.86, -0.46, -0.3)
	_armed(im, at, 0.66, 0.06, metal, warm, shirt, arm)
	_own_sleeve(im, _grip_wrist(at, 0.66, 0.06), GRIP * 0.66, arm, coat)


## One print of a shoe: sole and heel.
func _sole(im: Image, x: float, y: float, s: float, c: Color) -> void:
	_shape(im, [[x - 4 * s, y], [x - 3.4 * s, y - 5 * s], [x, y - 7 * s], [x + 3.4 * s, y - 5 * s], [x + 4 * s, y], [x + 2.6 * s, y + 3 * s], [x - 2.6 * s, y + 3 * s]], [c, c, c, c], 0.0, 0.0)
	_shape(im, [[x - 2.8 * s, y + 5 * s], [x + 2.8 * s, y + 5 * s], [x + 2.6 * s, y + 9 * s], [x, y + 10 * s], [x - 2.6 * s, y + 9 * s]], [c, c, c, c], 0.0, 0.0)


## Four of them come out. Then there aren't any more.
func _oak_tracks(im: Image) -> void:
	_panels(im, Color("3a362f"))
	_r(im, 0, 84, W, 96, Color("35332e"))
	for i in 7:                                                    # floor, running away
		_stroke(im, [[160 + (i - 3) * 26, 84], [160 + (i - 3) * 92, 180]], Color("26241f"))
	for y in [90, 100, 114, 134, 160]:
		_r(im, 0, y, W, 1, Color("26241f"))
	_shape(im, [[124, 84, 1], [196, 84, 1], [252, 190, 1], [68, 190, 1]], _mat(Color("5c1a20")), 0.0, 0.0)
	_stroke(im, [[127, 84], [73, 188]], Color("a8843c"), 1.0, 2.0)
	_stroke(im, [[193, 84], [247, 188]], Color("a8843c"), 1.0, 2.0)
	_oak(im, 118, 2, 84, 82)
	_glow(im, Vector2(30, 40), 250, 190, Color("e0a45c"), 0.42)
	for p in [[151, 89, 0.55], [170, 96, 0.7], [149, 105, 0.88], [173, 118, 1.1]]:
		_sole(im, p[0], p[1], p[2], Color("26080c"))
	_corners(im)


## What he remembers of it.
func _pell_hand(im: Image) -> void:
	_glow(im, Vector2(150, 84), 190, 120, Color("241a20"), 1.0)
	_arm(im, null, 104.0, [Vector2(414, -70), Vector2(322, -5), Vector2(230, 60)], pell.coat, pell.shirt,
		{ "long": 88.0, "to": Vector3(-0.92, 0.2, 0.34), "palm": Vector3(0.2, -0.3, 0.93), "skin": pale, "lean": 0.35 })
	_corners(im, Color("050406"), 0.9)


# --- hands held out ----------------------------------------------------------

## What is in his other hand, bottom right, clear of the answers.
## On a rag on the desk. Whose it was is on the grip, if you know to look.
func _revolver_grip(im: Image) -> void:
	for y in range(0, H, 22):
		_r(im, 0, y, W, 22, Color("2e1c12").lerp(Color("1c110c"), y / 180.0))
		_r(im, 0, y, W, 1, Color("120a07"))
		_r(im, 0, y + 1, W, 1, Color("442c1c"))
	lamp = Vector2(-0.5, -0.86)
	var cloth := _mat(Color("55504a"), 0.3, 0.2)
	var rag := [[20, 14], [70, 4], [140, 10], [214, 3], [290, 12], [298, 60], [288, 104], [296, 150], [220, 158], [150, 152], [80, 160], [18, 152], [26, 96], [14, 54]]
	_flat(im, _put(rag, Vector2(3, 5), 1.0), Color("0e0806"))
	var m := _shape(im, rag, cloth, 1.0, 10.0)
	for fold: Array in [[[30, 26], [96, 40], [190, 30]], [[284, 20], [250, 70], [262, 140]], [[24, 140], [90, 126], [150, 146]], [[150, 14], [210, 26], [286, 74]]]:
		var lit: Array = []
		for q: Array in fold:
			lit.append([q[0] - 1, q[1] - 3])
		_stroke(im, lit, (cloth[1] as Color).lerp(cloth[2], 0.35), 3.0, 2.0, m)
		_stroke(im, fold, (cloth[1] as Color).darkened(0.24), 3.0, 1.0, m)
	_glow(im, Vector2(110, 50), 230, 150, Color("f0c890"), 0.35)
	var at := Vector2(136, 51)
	var size := 1.8
	var under := _revolver(_img(W, H), at + Vector2(4, 6), size, 0.0, GOLD, true)
	for y in range(under.box.position.y, under.box.end.y):
		for x in range(under.box.position.x, under.box.end.x):
			if under.has(x, y):
				im.set_pixel(x, y, im.get_pixel(x, y).darkened(0.55))
	_revolver(im, at, size, 0.0, GOLD, true)
	var on := func(pts: Array) -> Array: return _put(pts, at, size, 0.0, true)
	var grip := _cut(_curve(on.call([[16, 6, 1], [27, 1], [34, 13], [45, 37], [43, 46], [31, 47], [25, 32], [17, 14]])))
	for i in 4:                                                    # the grain of it
		_stroke(im, on.call([[19 + i * 4, 6], [25 + i * 4.2, 24], [31 + i * 3.6, 47]]), Color("452216"), 1.0, 1.0, grip)
	_stroke(im, on.call([[27, -1], [35.5, 12], [46, 36], [44.4, 46]]), GOLD[1], 3.0, 3.0)                       # the strap down the back
	_stroke(im, on.call([[27.6, 0], [36, 12], [46.4, 36]]), GOLD[2], 1.0, 1.0)
	for q in [[24, -2], [17, 8]]:                                    # screws
		var c: Vector2 = at + Vector2(-q[0], q[1]) * size
		_blob(im, int(c.x), int(c.y), 2.6, 2.6, GOLD[0])
		_r(im, int(c.x) - 2, int(c.y), 4, 1, GOLD[3])
	var cut := Color("e0bc94")                                      # T. L., with a nail
	for line: Array in [[[68, 88], [78, 86]], [[73, 87], [75, 101]], [[82, 85], [84, 99], [91, 98]]]:
		_stroke(im, line, cut)
	_r(im, 78, 100, 1, 1, cut)
	_r(im, 93, 97, 1, 1, cut)
	_corners(im)


func _yours(im: Image, metal: Array, coat: Array, inside: Array) -> void:
	if not inside.is_empty():                                      # his coat, held open
		var m := _shape(im, [[336, 34, 1], [296, 52], [270, 92], [254, 140], [248, 190, 1], [336, 190, 1]], inside, 0.0, 0.0)
		for i in 4:
			_stroke(im, [[336 - i * 6, 60 + i * 6], [300 - i * 4 + i * 9, 120], [286 - i * 6 + i * 12, 190]], inside[0], 2.0, 1.0, m)
		_stroke(im, [[334, 34], [296, 52], [270, 92], [254, 140], [248, 188]], coat[1], 11.0, 13.0)
		_stroke(im, [[330, 30], [292, 48], [265, 90], [248, 139], [242, 188]], coat[2], 1.0, 1.0)
	_armed(im, Vector2(270, 66), 0.5, 0.0, metal, warm, _mat(Color("d8d0c0")) if not inside.is_empty() else _mat(Color("8c867a")), Vector3(-0.92, -0.32, -0.2))
	_own_sleeve(im, _grip_wrist(Vector2(270, 66), 0.5, 0.0), GRIP * 0.5, Vector3(-0.92, -0.32, -0.2), coat)


## On his step, by the columns. The lamp is on the ground.
func _rook_hand(im: Image) -> void:
	_sky(im, 0, H, Color("1b1a26"), Color("0b0a10"), 6)
	for x in [-8, 62, 126, 236]:
		_r(im, x, 0, 34, H, Color("23222c"))
		_r(im, x + 4, 0, 5, H, Color("32303c"))
		_r(im, x + 14, 0, 2, H, Color("2b2934"))
		_r(im, x + 26, 0, 8, H, Color("16151c"))
	_glow(im, Vector2(14, 168), 260, 200, Color("e08c3c"), 0.62)
	lamp = Vector2(-0.88, 0.47)
	var chin := Vector2(202, 50)
	var body := _bust(im, chin, 38.0, rook, -1.0, "done", "lr")
	_head(im, chin, 38.0, rook, -1.0, "kind")
	_shape(im, [[224, 98, 1], [244, 94, 1], [250, 139, 1], [230, 144, 1]], _mat(Color("5a2228")), 1.0, 6.0)      # the diary, under his arm
	_stroke(im, [[226, 100], [232, 142]], Color("c8bc9c"), 3.0, 3.0)
	_arm(im, body, 38.0, [_shoulder(chin, 38.0, 1.0), Vector2(251, 126), Vector2(249, 136)], rook.coat, rook.shirt,
		{ "long": 31.0, "to": Vector3(-0.93, 0.3, 0.2), "palm": Vector3(0.0, -0.1, -1.0), "left": true, "pose": "wrap", "skin": pale })
	_arm(im, body, 38.0, [_shoulder(chin, 38.0, -1.0), Vector2(147, 113), Vector2(116, 99)], rook.coat, rook.shirt, _offered(38.0, pale))
	_yours(im, GOLD, navy, lining)
	_corners(im)


## August. Ice came later.
func _mill_hand(im: Image) -> void:
	_sky(im, 0, 132, Color("7cb0d0"), Color("f2e4ba"), 10)
	_glow(im, Vector2(30, 16), 190, 150, Color("fffbe4"), 1.0, null, 9)
	var hub := Vector2(58, 88)
	var wood := _mat(Color("5e4430"), 0.35, 0.35)
	for i in 12:
		var way := Vector2.from_angle(TAU * i / 12.0 + 0.1)
		var side := way.orthogonal()
		_shape(im, [[hub.x + side.x * 2, hub.y + side.y * 2, 1], [hub.x + way.x * 60 + side.x * 2, hub.y + way.y * 60 + side.y * 2, 1],
			[hub.x + way.x * 60 - side.x * 2, hub.y + way.y * 60 - side.y * 2, 1], [hub.x - side.x * 2, hub.y - side.y * 2, 1]], wood, 1.0, 1.0)
	for rim in [[60.0, 5.0], [46.0, 3.0]]:
		for a in 720:
			var way := Vector2.from_angle(a * TAU / 720.0)
			for t in int(rim[1]):
				var q: Vector2 = hub + way * (rim[0] - t)
				_p(im, int(q.x), int(q.y), wood[2] if way.dot(lamp) > 0.4 and t < 2 else (wood[0] if way.dot(lamp) < -0.3 else wood[1]))
	for i in 12:                                                   # paddles
		var way := Vector2.from_angle(TAU * i / 12.0 + 0.1)
		var side := way.orthogonal()
		_shape(im, _band(hub + way * 62.0, way, 8.0, 6.0), wood, 1.0, 3.0)
		_stroke(im, [[hub.x + way.x * 57 + side.x * 7, hub.y + way.y * 57 + side.y * 7], [hub.x + way.x * 57 - side.x * 7, hub.y + way.y * 57 - side.y * 7]], wood[0])
	_blob(im, 58, 88, 7, 7, wood[0])
	_blob(im, 57, 87, 5, 5, wood[2])
	_shape(im, [[-6, 124], [40, 119], [96, 126], [160, 121], [230, 127], [326, 120], [330, 190, 1], [-10, 190, 1]], [Color("35502a"), Color("56763a"), Color("9cbc5c"), Color("22341a")], 1.0, 0.0)
	_glow(im, Vector2(160, 200), 300, 72, Color("22341a"), 0.7, null, 5)
	for i in 90:
		var x := rng.randi_range(0, 319)
		_stroke(im, [[x, 128], [x + rng.randi_range(-2, 3), 116 + rng.randi_range(0, 7)]], Color("6e9440") if i % 3 else Color("a8c868"))
	var chin := Vector2(202, 50)
	var body := _bust(im, chin, 38.0, tobias, -1.0, "done", "l")
	_head(im, chin, 38.0, tobias, -1.0, "glad")
	_bare_arm(im, body, 38.0, [_shoulder(chin, 38.0, -1.0), Vector2(147, 113), Vector2(112, 99)], tobias.coat, _offered(38.0, warm))
	_yours(im, STEEL, _mat(Color("5a4632"), 0.38, 0.3), [])


## A sleeve rolled to just under the elbow. joints: shoulder, elbow, wrist.
func _bare_arm(im: Image, body: Mask, h: float, joints: Array, cloth: Array, hand: Dictionary) -> void:
	var elbow: Vector2 = joints[1]
	var wrist: Vector2 = joints[2]
	var way := (wrist - elbow).normalized()
	var roll := elbow.lerp(wrist, 0.3)
	var ask := _ask(wrist, way, hand)
	ask.stub = roll.distance_to(ask.at) / (float(hand.long) * Vector2(ask.arm.x, ask.arm.y).length())
	Hands.draw(im, lamp, [ask])
	_arm(im, body, h, [joints[0], elbow, roll], cloth)
	_flat(im, _band(roll, way, h * 0.2, h * 0.085, 1.0), cloth[3])
	_shape(im, _band(roll, way, h * 0.2, h * 0.085), cloth, 1.0, 4.0)


# --- downstairs --------------------------------------------------------------

const BOARD := Color("35261f")

func _boards(im: Image, y0: int, tint := BOARD) -> void:
	for y in range(y0, H):
		var plank := (y - y0) / 15
		_r(im, 0, y, W, 1, tint if plank % 2 else tint.darkened(0.12))
		if (y - y0) % 15 == 0:
			_r(im, 0, y, W, 1, tint.darkened(0.55))
			_r(im, 0, y + 1, W, 1, tint.lightened(0.07))
		_r(im, (plank * 83 + 40) % W, y, 1, 1, tint.darkened(0.55))


## Vera, on the way down, with nothing to hold on to; then with something.
func _hatch(im: Image, held: bool) -> void:
	_boards(im, 0)
	_glow(im, Vector2(310, -20), 330, 240, Color("d8a05c"), 0.34)
	_r(im, 60, 0, 200, 158, Color("150d0a"))
	_r(im, 64, 0, 192, 154, Color("4e3626"))
	_r(im, 64, 0, 3, 154, Color("6e5038"))
	_r(im, 72, 6, 176, 142, Color("050203"))
	for i in 9:                                                    # steps, going away under her
		var t := i / 8.0
		var half := 84.0 - 48.0 * t
		var top := 134.0 - 118.0 * t
		var c := Color("3e2c24").lerp(Color("3c0a0e"), t)
		_r(im, int(160 - half), int(top), int(half * 2), int(12 - 6 * t), c)
		_r(im, int(160 - half), int(top), int(half * 2), 1, c.lightened(0.2))
	_glow(im, Vector2(160, 6), 66, 62, Color("b0161c"), 0.95)
	for y in range(0, 6):
		_r(im, 72, y, 176, 1, Color("4e3626"))
	var tin := [Color("4a5058"), Color("747c86"), Color("a8b2bc"), Color("20242a")]
	_shape(im, [[84, 104, 1], [112, 104, 1], [108, 138, 1], [88, 138, 1]], tin, 1.0, 9.0)  # the old one
	_stroke(im, [[82, 104], [98, 106], [114, 104]], tin[2], 2.0, 2.0)
	for q in [[91, 113, 1, 9], [97, 113, 1, 9], [92, 114, 1, 2], [93, 116, 2, 2], [96, 114, 1, 2], [100, 113, 5, 1], [100, 113, 1, 4], [100, 117, 5, 1], [104, 117, 1, 5], [100, 121, 5, 1]]:
		_r(im, q[0], q[1], q[2], q[3], Color("a02a2c"))
	lamp = Vector2(0.66, -0.75)
	var over := _img(W, H)
	var chin := Vector2(150, 78)
	var body := _bust(over, chin, 42.0, vera, 1.0, "done", "r")
	_head(over, chin, 42.0, vera, 1.0, "kind" if held else "sad")
	var hers := { "long": 36.0, "to": Vector3(0.76, -0.6, 0.22), "palm": Vector3(0.3, 0.55, -0.78), "left": true, "pose": "flat", "skin": warm, "lean": 0.3 }
	var end := Vector2(208, 106)
	var elbow := Vector2(212, 153)
	var both := []
	if held:                                                       # her hand in his
		var cuff := { "skin": warm, "cuff": _mat(Color("d8d0c0")), "arm": Vector3(-0.72, 0.6, 0.2) }
		both = Hands.clasp(Vector2(224, 82), Vector2(0.72, -0.69), 38.0, { "skin": warm, "cuff": vera.shirt, "arm": Vector3(0.2, -0.95, 0.2) }, cuff, true)
		end = both[0].at + Vector2(-0.2, 0.95) * 38.0 * 0.17
	_arm(over, body, 42.0, [_shoulder(chin, 42.0, 1.0), elbow, end], vera.coat)
	_badge(over, 166, 113)
	im.blend_rect(over, Rect2i(0, 0, 248, 148), Vector2i.ZERO)
	_glow(im, Vector2(150, 150), 100, 34, Color("050203"), 0.8)
	_r(im, 64, 148, 192, 6, Color("4e3626"))
	_r(im, 64, 148, 192, 1, Color("7a5a40"))
	if held:
		_own_sleeve(im, both[1].at, 38.0, both[1].arm, navy)
	else:
		both = [_ask(end, end - elbow, hers, vera.shirt)]
	Hands.draw(im, lamp, both)
	_corners(im)


## Behind a screen: a strip of the tidy office.
func _gap_gloves(im: Image) -> void:
	_panels(im, Color("7c7a78"))
	_r(im, 214, 18, 34, 42, Color("26252c"))                        # the mask, on the wall
	_blob(im, 231, 39, 10, 13, Color("dcd8d0"))
	_r(im, 225, 36, 4, 2, Color("26252c"))
	_r(im, 233, 36, 4, 2, Color("26252c"))
	_glow(im, Vector2(232, 90), 190, 130, Color("f0dcae"), 0.45)
	lamp = Vector2(0.85, -0.5)
	var body := _bust(im, Vector2(158, -10), 50.0, tall, -1.0, "done", "lr")
	_r(im, 0, 120, W, 60, Color("3a2a20"))
	_r(im, 0, 120, W, 2, Color("7a5a40"))
	_shape(im, [[112, 124, 1], [212, 124, 1], [226, 146, 1], [98, 146, 1]], _mat(Color("d8ccb0"), 0.2, 0.2), 1.0, 0.0)
	for i in 5:
		_r(im, 116 - i * 2, 128 + i * 4, 84 + i * 4, 1, Color("a89a7c"))
	_arm(im, body, 50.0, [Vector2(200, 28), Vector2(221, 94), Vector2(203, 115)], tall.coat, [],
		{ "long": 41.0, "to": Vector3(-0.72, 0.3, 0.6), "palm": Vector3(0.0, 0.87, -0.5), "left": true, "pose": "flat", "skin": gloves, "glove": true })
	_arm(im, body, 50.0, [Vector2(116, 28), Vector2(96, 93), Vector2(120, 111)], tall.coat, [],
		{ "long": 41.0, "to": Vector3(0.5, 0.35, 0.79), "palm": Vector3(0.65, 0.6, -0.68), "pose": "pen", "skin": gloves, "glove": true, "things": _pen() })
	for x in W:                                                    # and the screen
		if x < 84 or x > 236:
			_r(im, x, 0, 1, H, Color("0a090c"))
	for x in [84, 85, 234, 235]:
		_r(im, x, 0, 1, H, Color("3c3438"))
	for y in range(20, 180, 52):
		_r(im, 0, y, 84, 1, Color("18161a"))
		_r(im, 236, y, 84, 1, Color("18161a"))
	_corners(im)


## Between finger and thumb: a good black one, with a gold nib.
func _pen() -> Array:
	var tip := Vector3(0.65, 0.09, 0.54)
	var up := Vector3(-0.417, 0.2, -0.887)
	var ink := [Color("0e0a10"), Color("221c26"), Color("5a5260"), Color("060408")]
	return [[tip, tip + up * 0.09, 0.008, 0.022, GOLD], [tip + up * 0.09, tip + up * 0.5, 0.028, 0.034, ink], [tip + up * 0.5, tip + up * 0.52, 0.037, 0.037, GOLD], [tip + up * 0.53, tip + up * 0.8, 0.034, 0.028, ink]]


## Through the slats of a wardrobe: the other one.
func _gap_cough(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("22302a"))
	for x in range(0, W, 9):
		_r(im, x, 0, 1, H, Color("1a2620"))
	for i in 11:                                                   # sorry letters
		var x := 14 + (i * 61) % 290
		var y := 14 + (i * 37) % 64
		_r(im, x, y, 20, 13, Color("a89c80"))
		_r(im, x + 1, y + 1, 18, 11, Color("c8bca0"))
		for k in 3:
			_r(im, x + 3, y + 3 + k * 3, 13 - (i + k) % 5, 1, Color("6a4030"))
	_glow(im, Vector2(262, 96), 220, 150, Color("f0b45c"), 0.55)
	lamp = Vector2(0.9, -0.3)
	_r(im, 0, 134, W, 46, Color("2e2018"))
	_r(im, 0, 134, W, 1, Color("6a4a30"))
	for b in [[250, 26, Color("3e2a18")], [262, 20, Color("5a2a20")], [272, 30, Color("28382c")]]:              # medicine
		_shape(im, [[b[0] - 5, 134, 1], [b[0] - 5, 138 - b[1], 1], [b[0] - 2, 134 - b[1], 1], [b[0] - 2, 128 - b[1], 1], [b[0] + 2, 128 - b[1], 1], [b[0] + 2, 134 - b[1], 1], [b[0] + 5, 138 - b[1], 1], [b[0] + 5, 134, 1]], _mat(b[2], 0.4, 0.6), 1.0, 3.0)
	var chin := Vector2(150, 84)
	_bust(im, chin, 48.0, cough)
	_nape(im, chin, 48.0, cough)
	for y in range(-4, H, 27):                                     # slats
		_r(im, 0, y, W, 9, Color("0d0a09"))
		_r(im, 0, y + 9, W, 1, Color("3a2c22"))
	_r(im, 0, 0, 26, H, Color("0d0a09"))
	_r(im, 294, 0, 26, H, Color("0d0a09"))
	_corners(im)


func _lair_wall(im: Image) -> void:
	_r(im, 0, 0, 118, 112, Color("6a6866"))
	for i in 3:
		_r(im, i * 42 - 8, 10, 32, 92, Color("767472"))
		_r(im, i * 42 - 8, 10, 32, 1, Color("8e8c8a"))
	_r(im, 200, 0, 120, 112, Color("26362e"))
	for x in range(200, W, 9):
		_r(im, x, 0, 1, 112, Color("1e2c26"))
	_r(im, 112, 0, 94, 112, Color("241a17"))
	_r(im, 118, 0, 82, 112, Color("0a0708"))
	for i in 8:
		_r(im, 122 + i * 2, 104 - i * 13, 74 - i * 4, 2, Color("2c2422").darkened(i * 0.07))
	_boards(im, 112)


## In her good hat, being helpful.
func _woman_hand(im: Image) -> void:
	_lair_wall(im)
	_glow(im, Vector2(40, 40), 260, 190, Color("f0d8a8"), 0.38)
	var chin := Vector2(172, 74)
	var body := _bust(im, chin, 41.0, lady, -1.0, "done", "l")
	_head(im, chin, 41.0, lady, -1.0, "glad")
	_wear(im, chin, 41.0, "good hat", _mat(Color("34303a"), 0.35, 0.3))
	var wool := _mat(Color("5c5046"), 0.32, 0.25)
	_arm(im, body, 41.0, [_shoulder(chin, 41.0, -1.0), Vector2(114, 141), Vector2(82, 125)], lady.coat, [], _offered(41.0, wool, { "glove": true }))
	for i in 3:                                                    # somebody has darned it
		_stroke(im, [[63 + i * 2, 119], [62 + i * 2, 123]], Color("a89878"))
		_stroke(im, [[61, 119 + i * 2], [67, 119 + i * 2]], Color("8a7a5e"))
	_corners(im)


## One line of it, and then it's gone.
func _august_hand(im: Image) -> void:
	_sky(im, 0, H, Color("bcd8dc"), Color("fbf0c8"), 10)
	_glow(im, Vector2(60, 20), 280, 200, Color("fffdf0"), 1.0, null, 9)
	_shape(im, [[-6, 132], [60, 126], [140, 133], [230, 127], [326, 134], [330, 190, 1], [-10, 190, 1]], [Color("7c9a50"), Color("a4bc6c"), Color("d8e49c"), Color("56703a")], 1.0, 0.0)
	var white := [Color("d8d2bc"), Color("f6f0dc"), Color("fffdf4"), Color("a89c80")]
	var body := _shape(im, _put(_coat_line("l", false), Vector2(212, -26), 60.0), white, 2.0, 22.0)
	for f in [[[212, 14], [214, 90], [212, 190]], [[176, 30], [186, 60], [190, 90]]]:
		_stroke(im, f, white[0], 2.0, 1.0, body)
	_bare_arm(im, body, 60.0, [Vector2(161, 22), Vector2(139, 94), Vector2(86, 92)], white, _offered(58.0, warm))
	_glow(im, Vector2(20, 20), 200, 160, Color("fffdf0"), 0.6)


## Names, dates, and what people send.
func _offer_book(im: Image) -> void:
	for y in H:
		_r(im, 0, y, W, 1, Color("3e2a1e").lerp(Color("1c120d"), y / 180.0))
	for y in range(0, H, 22):
		_r(im, 0, y, W, 1, Color("1a100b"))
	_glow(im, Vector2(160, 40), 230, 160, Color("e8b468"), 0.35)
	_shape(im, [[46, 16, 1], [274, 16, 1], [290, 146, 1], [30, 146, 1]], _mat(Color("3a1a1e")), 1.0, 0.0)
	for side in 2:
		var page := [[54, 14, 1], [110, 11], [159, 18, 1], [159, 140, 1], [104, 134], [40, 139, 1]] if side == 0 else [[161, 18, 1], [210, 11], [266, 14, 1], [280, 139, 1], [216, 134], [161, 140, 1]]
		_shape(im, page, [Color("b8a888"), Color("dccfb0"), Color("f0e6cc"), Color("6a5a40")], 1.0, 5.0)
	var book := _cut(_curve([[46, 16, 1], [274, 16, 1], [290, 146, 1], [30, 146, 1]]))
	for row in 10:
		var y := 27 + row * 11
		var out := row * 1.2
		_stroke(im, [[60 - out, y + 4], [150, y + 5]], Color("bcae90"))
		_stroke(im, [[170, y + 5], [262 + out, y + 4]], Color("bcae90"))
		_scrawl(im, 62 - int(out), y + 3, 2, row, Color("1c1c2c"))
		_scrawl(im, 172, y + 3, 1, row + 5, Color("6a6458"))              # pencil
		if row < 7:
			_stroke(im, [[142, y], [144, y + 3], [149, y - 3]], Color("8a1c1c"))
	for g in [[228, 44, 7], [240, 50, 7], [233, 56, 6]]:                # wedding rings
		for a in 60:
			var q := Vector2(g[0], g[1]) + Vector2.from_angle(a * TAU / 60.0) * Vector2(g[2], g[2] * 0.7)
			_r(im, int(q.x), int(q.y), 2, 2, GOLD[2] if q.y < g[1] else GOLD[1])
	for i in 4:                                                    # and notes
		_shape(im, _put([[-20, -9, 1], [20, -9, 1], [20, 9, 1], [-20, 9, 1]], Vector2(240 - i, 92 - i * 3), 1.0, -0.2), _mat(Color("6a7a5a"), 0.35, 0.3), 1.0, 1.0)
	_stroke(im, [[238, 72], [243, 96]], Color("b8a47c"), 4.0, 4.0)
	for side: float in [-1.0, 1.0]:                                 # he's holding it out: thumbs on top
		_arm(im, null, 73.0, [Vector2(160 + side * 186, -106), Vector2(160 + side * 160, -24), Vector2(160 + side * 134, 58)], tall.coat, [],
			{ "long": 62.0, "to": Vector3(side * -0.1, 1.0, -0.06), "palm": Vector3(-side, 0.0, 0.0), "left": side > 0.0, "pose": "book", "skin": gloves, "glove": true }, [[book, 62.0 * 0.235]])
	_corners(im)


## Ink that could be somebody's name.
func _scrawl(im: Image, x: int, y: int, words: int, n: int, c: Color) -> void:
	for word in words:
		for i in 4 + (n * 3 + word * 5) % 5:
			var tall_one := 6 if i == 0 else 2 + (i * 5 + n * 3 + word) % 3
			_r(im, x, y - tall_one, 1, tall_one, c)
			_p(im, x + 1, y - 1 - (i + n) % 2, c)
			x += 3
		x += 5


## Three coats. And a hook.
func _four_hooks(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("26362e"))
	for x in range(0, W, 12):
		_r(im, x, 0, 1, H, Color("1c2a24"))
	_glow(im, Vector2(262, 50), 190, 170, Color("f0c478"), 0.5)
	lamp = Vector2(0.8, -0.6)
	_r(im, 14, 24, 292, 12, Color("150d08"))
	_shape(im, [[16, 25, 1], [304, 25, 1], [304, 34, 1], [16, 34, 1]], _mat(Color("5a3a22")), 1.0, 3.0)
	for i in 4:
		var x := 54 + i * 70
		if i < 3:                                                   # whoever they were
			var cloth := _mat([Color("4a3222"), Color("2a3044"), Color("4e2c28")][i], 0.42, 0.24)
			var hung := [[-7, 0, 1], [7, 0, 1], [23, 12], [30, 40], [29, 92], [27, 150, 1], [-27, 150, 1], [-29, 92], [-30, 40], [-23, 12]]
			_flat(im, _put(_grown(hung, 1.4), Vector2(x, 38), 1.0), cloth[3])
			var m := _shape(im, _put(hung, Vector2(x, 38), 1.0), cloth, 1.0, 15.0)
			for f in [[[-14, 20], [-17, 70], [-15, 150]], [[14, 20], [16, 70], [15, 150]], [[0, 26], [1, 90], [0, 150]]]:
				_stroke(im, _put(f, Vector2(x, 38), 1.0), cloth[0], 2.0, 3.0, m)
			_shape(im, _put([[-8, 1, 1], [0, 18, 1], [8, 1, 1], [12, 16], [4, 44, 1], [0, 28, 1], [-4, 44, 1], [-12, 16]], Vector2(x, 38), 1.0), [cloth[0], cloth[0].lightened(0.1), cloth[2], cloth[3]], 1.0, 2.0, m)
		for c in [[Color("1a120a"), 5.0], [GOLD[1], 3.0]]:
			_stroke(im, [[x, 30], [x, 42], [x + 5, 47], [x + 10, 42], [x + 10, 37]], c[0], c[1], c[1])
		_stroke(im, [[x + 1, 31], [x + 1, 41]], GOLD[2])
		_blob(im, x + 10, 36, 2.6, 2.6, GOLD[2])
	_stroke(im, [[262, 60], [258, 100], [264, 150]], Color("2c3e35"), 8.0, 14.0)      # the wall's cleaner there
	_corners(im)


# --- the rest of it ----------------------------------------------------------

## On the Assembly steps: a letter from somebody who couldn't come.
func _letter_read(im: Image) -> void:
	_sky(im, 0, H, Color("262530"), Color("121118"), 6)
	for i in 5:
		var x := 6 + i * 74
		_r(im, x, 0, 30, H, Color("4c4a54"))
		_r(im, x + 3, 0, 4, H, Color("686672"))
		_r(im, x + 21, 0, 9, H, Color("34323c"))
	_glow(im, Vector2(160, 10), 200, 120, Color("8088a8"), 0.3)
	_glow(im, Vector2(270, 60), 150, 120, Color("e0a45c"), 0.45)
	# the chair they put out for him
	var red := _mat(Color("5c1a20"), 0.4, 0.2)
	_flat(im, [[34, 34, 1], [58, 20], [82, 34, 1], [84, 150, 1], [32, 150, 1]], Color("1a100a"))
	_shape(im, [[36, 36, 1], [58, 23], [80, 36, 1], [82, 150, 1], [34, 150, 1]], GOLD, 1.0, 4.0)
	_shape(im, [[41, 41, 1], [58, 31], [75, 41, 1], [76, 116, 1], [40, 116, 1]], red, 1.0, 10.0)
	_shape(im, [[28, 116, 1], [88, 116, 1], [94, 132, 1], [22, 132, 1]], red, 1.0, 6.0)
	lamp = Vector2(0.8, -0.55)
	var chin := Vector2(170, 64)
	var black := rook.duplicate()
	black.coat = _mat(Color("26262c"), 0.4, 0.3)
	var body := _bust(im, chin, 41.0, black, -1.0, "done", "lr")
	_head(im, chin, 41.0, black, -1.0, "sad")
	_arm(im, body, 41.0, [_shoulder(chin, 41.0, -1.0), Vector2(108, 148), Vector2(131, 124)], black.coat)
	_arm(im, body, 41.0, [_shoulder(chin, 41.0, 1.0), Vector2(236, 148), Vector2(215, 123)], black.coat)
	var paper := _shape(im, [[148, 92, 1], [196, 90, 1], [199, 132, 1], [151, 134, 1]], [Color("b8b09a"), Color("e6dfca"), Color("fffaea"), Color("6a6250")], 1.0, 5.0)
	for i in 7:
		_stroke(im, [[154 + (i * 7) % 16, 98 + i * 5], [193, 97 + i * 5]], Color("d6cdb6"), 1.0, 1.0, paper)      # from the back: it only shows through
	for y in [105, 119]:                                            # and where it was folded
		_stroke(im, [[148, y + 1], [200, y - 1]], Color("b8ae96"), 1.0, 1.0, paper)
		_stroke(im, [[148, y + 2], [200, y]], Color("f8f2e0"), 1.0, 1.0, paper)
	for side: float in [-1.0, 1.0]:                                 # fingers on our side of it, thumbs on his
		_hand(im, Vector2(173 + side * 42, 123.5), Vector2(-side * 0.64, -0.77), { "long": 34.0, "to": Vector3(-side * 0.84, -0.36, 0.3), "palm": Vector3(-side * 0.35, 0.0, -0.93),
			"left": side > 0.0, "pose": "hold", "skin": pale }, rook.shirt, [[paper, -6.0]])
	_corners(im)


## Room six, no sleep, and company.
func _pell_dusk(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("2a2630"))
	for x in range(0, W, 16):
		_r(im, x, 0, 8, H, Color("2e2a35"))
	_r(im, 196, 6, 108, 108, Color("120e14"))                       # the window, with the blind down
	for y in range(10, 110):
		for x in range(200, 300):
			var c := Color("f2a858").lerp(Color("8a3a4c"), (y - 10) / 100.0)
			im.set_pixel(x, y, c if (y - 10) % 8 > 2 else Color("3e2430"))
	for y in range(18, 118, 8):                                     # and it's all over the wall
		_stroke(im, [[0, y + 16], [120, y + 6], [196, y]], Color("6a4048"), 2.0, 2.0)
	_r(im, 0, 0, W, 9, Color("2a2630"))
	_glow(im, Vector2(250, 60), 230, 160, Color("f0a050"), 0.34)
	lamp = Vector2(0.92, -0.2)
	var chin := Vector2(132, 74)
	var body := _bust(im, chin, 46.0, pell, 1.0, "done", "l")
	_head(im, chin, 46.0, pell, 1.0, "kind")
	_arm(im, body, 46.0, [_shoulder(chin, 46.0, -1.0), Vector2(70, 158), Vector2(105, 133)], pell.coat, pell.shirt,
		{ "long": 38.0, "to": Vector3(0.94, -0.28, 0.1), "palm": Vector3(0.1, 0.05, -1.0), "pose": "rest", "skin": pale, "lean": 0.15 })
	_corners(im, Color("0c060e"))


## Room for one more. It's a very good pen.
func _pen_line(im: Image) -> void:
	for y in H:
		_r(im, 0, y, W, 1, Color("2a1a12").lerp(Color("120a08"), y / 180.0))
	_shape(im, [[22, -6, 1], [292, -6, 1], [300, 190, 1], [14, 190, 1]], [Color("b0a080"), Color("dccfb0"), Color("f0e6cc"), Color("4a3a2a")], 0.0, 0.0)
	_glow(im, Vector2(120, 60), 240, 190, Color("fff4d8"), 0.35)
	for x in [58, 252]:
		_r(im, x, 0, 1, H, Color("a04a40"))
	for row in 9:
		var y := 14 + row * 15
		_r(im, 24, y + 2, 268, 1, Color("b8a988"))
		if row < 5:
			_scrawl(im, 68, y + 1, 2, row * 2 + 3, Color("1c1c2c"))
			_stroke(im, [[262, y - 4], [265, y], [272, y - 9]], Color("8a1c1c"), 2.0, 1.0)
	_stroke(im, [[66, 91], [150, 91], [246, 91]], Color("7a6a4c"), 1.0, 1.0)            # the line
	var arm := Vector3(-0.84, -0.52, -0.16)                          # yours, and it's a very good pen
	Hands.draw(im, lamp, [{ "at": Vector2(156, 118), "long": 68.0, "to": Vector3(-0.55, -0.61, 0.57), "palm": Vector3(-0.636, -0.138, -0.76), "pose": "pen", "skin": warm,
		"cuff": _mat(Color("d8d0c0")), "arm": arm, "things": _pen() }])
	_own_sleeve(im, Vector2(156, 118), 68.0, arm, navy)
	_corners(im)


## In the wrong chair. The lamp doesn't get as far as his face.
func _gloves_chair(im: Image) -> void:
	_panels(im, Color("2e2a26"))
	var red := _mat(Color("421318"), 0.45, 0.2)
	_flat(im, [[96, 14, 1], [160, -6], [224, 14, 1], [232, 150, 1], [88, 150, 1]], Color("0c0706"))
	_shape(im, [[99, 17, 1], [160, -2], [221, 17, 1], [228, 150, 1], [92, 150, 1]], _mat(Color("4e341c")), 1.0, 8.0)
	_shape(im, [[107, 24, 1], [160, 8], [213, 24, 1], [218, 150, 1], [102, 150, 1]], red, 1.0, 22.0)
	for q in [[126, 40], [160, 34], [194, 40], [142, 64], [178, 64]]:
		_blob(im, q[0], q[1], 1.6, 1.6, Color("7a2c30"))
	_glow(im, Vector2(50, 110), 190, 110, Color("d89a4c"), 0.4)
	lamp = Vector2(-0.8, 0.6)
	var chin := Vector2(160, 62)
	var body := _bust(im, chin, 44.0, tall, -1.0, "done", "lr")
	_nape(im, chin, 44.0, tall)                                    # no face: only where it would be
	_flat(im, _put(HEAD, chin, 43.0), Color("0b0a0e"))
	_glow(im, Vector2(160, 30), 120, 66, Color("060507"), 0.75)
	_r(im, 0, 124, W, 56, Color("3a2418"))
	_r(im, 0, 124, W, 2, Color("8a5c38"))
	var desk := _cut(PackedVector2Array([Vector2(0, 124), Vector2(320, 124), Vector2(320, 180), Vector2(0, 180)]))
	_glow(im, Vector2(66, 122), 230, 80, Color("f0b45c"), 0.75, desk)
	_shape(im, [[108, 128, 1], [212, 128, 1], [228, 150, 1], [92, 150, 1]], _mat(Color("dccfb0"), 0.2, 0.2), 1.0, 0.0)
	_arm(im, body, 44.0, [_shoulder(chin, 44.0, 1.0), Vector2(219, 130), Vector2(187, 135)], tall.coat, [], _resting(36.0, 1.0, gloves, true))
	_arm(im, body, 44.0, [_shoulder(chin, 44.0, -1.0), Vector2(101, 130), Vector2(133, 132)], tall.coat, [], _resting(36.0, -1.0, gloves, true))
	_shape(im, [[40, 98, 1], [82, 98, 1], [92, 116, 1], [30, 116, 1]], _mat(Color("2e6a4c"), 0.4, 0.5), 1.0, 4.0)           # his lamp
	_r(im, 58, 116, 6, 10, GOLD[1])
	_r(im, 34, 116, 54, 2, Color("fff0c0"))
	_corners(im)


## A hand lying on the table in front of somebody. side: -1 for their right hand, 1 for their left.
func _resting(long: float, side: float, skin: Array, glove := false) -> Dictionary:
	return { "long": long, "to": Vector3(-side * 0.88, 0.14, 0.45), "palm": Vector3(0.0, 0.87, -0.5), "left": side > 0.0, "pose": "rest", "skin": skin, "glove": glove, "lean": 0.25 }


## On the wrong side of his desk, and she won't sit down.
func _vera_desk(im: Image) -> void:
	_panels(im, Color("3a352f"))
	_r(im, 226, 0, 74, 132, Color("1a100a"))                         # front doors, and the evening
	_r(im, 230, 0, 66, 132, Color("4a2c18"))
	for x in [234, 265]:
		for y in range(0, 84):
			_r(im, x, y, 27, 1, Color("2c3450").lerp(Color("6a5a78"), y / 84.0))
		_r(im, x + 13, 0, 1, 84, Color("1a100a"))
		_r(im, x, 40, 27, 1, Color("1a100a"))
	_r(im, 262, 0, 2, 132, Color("1a100a"))
	var oak := _mat(Color("6a4426"), 0.4, 0.3)                      # the chair she isn't using
	for x in [66, 78, 90]:
		_stroke(im, [[x, 86], [x, 134]], oak[3], 5.0, 5.0)
		_stroke(im, [[x, 86], [x, 134]], oak[1], 3.0, 3.0)
	for x in [54, 102]:
		_stroke(im, [[x, 78], [x, 134]], oak[3], 7.0, 7.0)
		_stroke(im, [[x, 78], [x, 134]], oak[1], 5.0, 5.0)
		_stroke(im, [[x - 2, 78], [x - 2, 134]], oak[2])
	_flat(im, [[50, 78], [78, 69], [106, 78], [106, 90, 1], [78, 84], [50, 90, 1]], oak[3])
	_shape(im, [[51, 79], [78, 70], [105, 79], [105, 89, 1], [78, 83], [51, 89, 1]], oak, 1.0, 3.0)
	_glow(im, Vector2(20, 120), 250, 150, Color("e0a45c"), 0.45)
	lamp = Vector2(-0.88, 0.3)
	var chin := Vector2(158, 58)
	var body := _bust(im, chin, 42.0, vera, 1.0, "done", "l")
	_head(im, chin, 42.0, vera, 1.0, "hard")
	_badge(im, 176, 94)
	_arm(im, body, 42.0, [_shoulder(chin, 42.0, -1.0), Vector2(98, 142), Vector2(127, 126)], vera.coat)
	_shape(im, [[139, 95, 1], [170, 91, 1], [175, 122, 1], [144, 126, 1]], [Color("b8b09a"), Color("e6dfca"), Color("fffaea"), Color("5a5244")], 1.0, 0.0)   # sixty-one, so far
	var list := _shape(im, [[138, 97, 1], [169, 93, 1], [173, 123, 1], [142, 127, 1]], _mat(Color("3c3a34"), 0.36, 0.4), 1.0, 4.0)
	for i in 7:
		_r(im, 141 + i * 4, 94 - i / 2, 1, 4, Color("a8a8ae"))
	_hand(im, Vector2(127, 126), Vector2(0.72, -0.7), { "long": 35.0, "to": Vector3(0.86, -0.34, 0.3), "palm": Vector3(0.35, 0.0, -0.93), "pose": "hold", "skin": warm }, vera.shirt, [[list, -6.0]])
	_r(im, 0, 132, W, 48, Color("3a2418"))
	_r(im, 0, 132, W, 2, Color("8a5c38"))
	var desk := _cut(PackedVector2Array([Vector2(0, 132), Vector2(320, 132), Vector2(320, 180), Vector2(0, 180)]))
	_glow(im, Vector2(40, 130), 230, 70, Color("f0b45c"), 0.75, desk)
	_shape(im, [[14, 104, 1], [58, 104, 1], [68, 123, 1], [4, 123, 1]], _mat(Color("2e6a4c"), 0.4, 0.5), 1.0, 4.0)
	_r(im, 33, 123, 6, 11, GOLD[1])
	_r(im, 8, 123, 56, 2, Color("fff0c0"))
	_corners(im)


func _badge(im: Image, x: int, y: int) -> void:
	_shape(im, [[x, y, 1], [x + 13, y, 1], [x + 13, y + 9, 1], [x, y + 9, 1]], _mat(Color("e8c040")), 1.0, 2.0)
	_r(im, x + 2, y + 4, 9, 1, Color("5a4414"))


## Where Pell stood, being Pell.
func _vera_hand(im: Image) -> void:
	_panels(im, Color("38342f"))
	_oak(im, 74, 6, 176, 200, 0.8)
	_glow(im, Vector2(166, 190), 70, 66, Color("7a1216"), 0.7)
	for i in 5:
		_r(im, 112 + i * 5, 150 - i * 9, 104 - i * 10, 2, Color("241012").lightened(0.02 * i))
	_glow(im, Vector2(20, 60), 190, 170, Color("d89850"), 0.36)
	var chin := Vector2(176, 62)
	var body := _bust(im, chin, 43.0, vera, -1.0, "done", "l")
	_badge(im, 196, 100)
	_head(im, chin, 43.0, vera, -1.0, "hard")
	_arm(im, body, 43.0, [_shoulder(chin, 43.0, -1.0), Vector2(113, 134), Vector2(79, 117)], vera.coat, vera.shirt, _offered(43.0, warm))
	_corners(im)


## The diary always did fall open.
func _step_book(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("26252e"))
	for y in [0, 46, 128]:                                         # stone
		_r(im, 0, y, W, 2, Color("3e3c48"))
		_r(im, 0, y + 2, W, 1, Color("16151b"))
	_speckle(im, 0, 0, W, H, Color("2c2b35"), 0.12)
	_speckle(im, 0, 0, W, H, Color("1e1d25"), 0.08)
	_glow(im, Vector2(36, 26), 270, 190, Color("e8963c"), 0.6)
	lamp = Vector2(-0.75, -0.66)
	_glow(im, Vector2(178, 96), 120, 60, Color("0c0a10"), 0.8)
	_shape(im, [[88, 52, 1], [246, 44, 1], [260, 126, 1], [84, 134, 1]], _mat(Color("5a2228")), 1.0, 0.0)
	_shape(im, [[92, 50, 1], [130, 44], [166, 52, 1], [170, 126, 1], [130, 122], [90, 129, 1]], [Color("b8a888"), Color("dccfb0"), Color("f0e6cc"), Color("6a5a40")], 1.0, 7.0)
	_shape(im, [[168, 52, 1], [204, 41], [242, 42, 1], [254, 121, 1], [212, 118], [172, 126, 1]], [Color("b8a888"), Color("dccfb0"), Color("f0e6cc"), Color("6a5a40")], 1.0, 7.0)
	for row in 6:
		_scrawl(im, 100, 66 + row * 10, 2, row, Color("1c1c2c"))
		if row < 5:
			_scrawl(im, 180 + row, 62 + row * 10, 2, row + 4, Color("1c1c2c"))
			_stroke(im, [[232 + row, 58 + row * 10], [234 + row, 61 + row * 10], [239 + row, 54 + row * 10]], Color("8a1c1c"))
	_stroke(im, [[168, 54], [172, 100], [178, 132], [196, 146], [214, 162], [220, 190]], Color("8a1418"), 3.0, 4.0)   # the ribbon
	_stroke(im, [[167, 54], [171, 100], [177, 132], [195, 146]], Color("c02a2c"))
	_shape(im, [[30, 60, 1], [30, 30], [37, 20, 1], [37, 2, 1], [47, 2, 1], [47, 20, 1], [54, 30], [54, 60, 1]], _mat(Color("2e4a38"), 0.45, 0.6), 1.0, 7.0)      # still standing
	_shape(im, [[32, 34, 1], [52, 34, 1], [52, 50, 1], [32, 50, 1]], _mat(Color("c8bc9c")), 0.0, 5.0)
	_arm(im, null, 61.0, [Vector2(408, 46), Vector2(340, 65), Vector2(272, 84)], rook.coat, rook.shirt,             # his left: he's sat on that side
		{ "long": 52.0, "to": Vector3(-0.9, 0.3, 0.15), "palm": Vector3(0.05, 0.25, -0.97), "left": true, "pose": "point", "skin": pale, "lean": 0.1 })
	_corners(im)


## The passenger seat, and the only clock in the City with hands.
## The only one in the City with hands on it.
func _clock(im: Image, at: Vector2, hours: float, minutes: float) -> void:
	for a in [[17, Color("4a3018")], [15, Color("b88a4c")], [13, Color("f0d494")], [11, Color("f8e8bc")]]:
		_blob(im, int(at.x), int(at.y), a[0], a[0], a[1])
	for a in 12:
		var t := Vector2.UP.rotated(a * TAU / 12.0) * 9.5
		_p(im, int(at.x) + roundi(t.x), int(at.y) + roundi(t.y), Color("5a3a1c"))
	var hour := at + Vector2.UP.rotated(TAU * hours / 12.0) * 5.5
	var minute := at + Vector2.UP.rotated(TAU * minutes / 60.0) * 9.0
	_stroke(im, [[at.x, at.y], [hour.x, hour.y]], Color("2a1408"), 2.0, 2.0)
	_stroke(im, [[at.x, at.y], [minute.x, minute.y]], Color("2a1408"))


func _car_inside(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("0b090c"))
	var glass := _shape(im, [[34, 12, 1], [286, 12, 1], [308, 98, 1], [12, 98, 1]], [Color("20202e"), Color("24243a"), Color("3a384e"), Color("08080c")], 1.0, 0.0)
	for g in [[118, 34, 46, Color("8a2c3a")], [236, 40, 44, Color("5a4488")], [182, 26, 20, Color("c88a44")], [286, 66, 18, Color("8a6a40")]]:
		_glow(im, Vector2(g[0], g[1]), g[2], g[2], g[3], 0.85, glass, 5)
	for i in 14:                                                   # the block across the road, through wet glass
		_r(im, 24 + i * 20, 84 - (i * 7) % 22, 15, 14 + (i * 7) % 22, Color("15141d"))
		if i % 3 == 0:
			_r(im, 29 + i * 20, 88 - (i * 7) % 18, 2, 3, Color("c89850"))
	for i in 46:                                                   # rain
		var x := 30 + (i * 53) % 262
		var y := 16 + (i * 29) % 70
		_stroke(im, [[x, y], [x - 1, y + 4 + i % 5]], Color("5a586e"), 1.0, 1.0, glass)
	_r(im, 157, 0, 5, 14, Color("141114"))                          # mirror: nobody in it
	_shape(im, [[128, 13, 1], [192, 13, 1], [188, 29, 1], [132, 29, 1]], _mat(Color("1c181a")), 1.0, 3.0)
	_shape(im, [[132, 16, 1], [188, 16, 1], [185, 26, 1], [135, 26, 1]], [Color("2a2836"), Color("3a3848"), Color("4c4a5c"), Color("101014")], 0.0, 4.0)
	_shape(im, [[-4, 98, 1], [324, 98, 1], [324, 190, 1], [-4, 190, 1]], _mat(Color("38261a")), 1.0, 0.0)
	_r(im, 0, 98, W, 2, Color("6a4a32"))
	_r(im, 0, 146, W, 1, Color("1a100a"))
	_glow(im, Vector2(166, 120), 120, 60, Color("f0c070"), 0.55)
	_clock(im, Vector2(166, 120), 4.0 + 11.0 / 60.0, 11.0)
	for w in [[50.0, 44.0, 8.0, Color("050405")], [49.0, 43.0, 5.0, Color("1c1614")]]:                           # wheel
		for a in 400:
			var q := Vector2(262, 146) + Vector2.from_angle(a * TAU / 400.0) * Vector2(w[0], w[1])
			_blob(im, int(q.x), int(q.y), w[2] / 2.0, w[2] / 2.0, w[3])
	for a in 160:
		var way := Vector2.from_angle(PI * 1.02 + a * PI * 0.5 / 160.0)
		_p(im, int(262 + way.x * 51), int(146 + way.y * 45), Color("8a6a40"))
	_shape(im, [[216, 142, 1], [308, 142, 1], [300, 154], [262, 160], [224, 154]], _mat(Color("16110f")), 1.0, 3.0)
	lamp = Vector2(0.94, 0.1)                                       # the clock's the only light on him
	var chin := Vector2(74, 98)
	_bust(im, chin, 47.0, cough, 1.0)
	_nape(im, chin, 47.0, cough, 1.0)
	_wear(im, chin, 47.0, "hat", _mat(Color("241c18"), 0.4, 0.55), 1.0)
	_glow(im, Vector2(40, 84), 70, 90, Color("060507"), 0.6)
	_corners(im)


# --- the last night ----------------------------------------------------------

## White, with two slits. flat < 1: lying on its back.
func _mask(im: Image, at: Vector2, h: float, flat := 1.0) -> Mask:
	var white := [Color("a8a29c"), Color("dcd8d0"), Color("fffaf0"), Color("2a2628")]
	var oval := [[0.0, -1.0], [0.52, -0.84], [0.76, -0.3], [0.64, 0.4], [0.3, 0.86], [0.0, 1.0], [-0.3, 0.86], [-0.64, 0.4], [-0.76, -0.3], [-0.52, -0.84]]
	var put := func(pts: Array) -> Array:
		return pts.map(func(q): return [at.x + q[0] * h, at.y + q[1] * h * flat])
	_flat(im, _grown(put.call(oval), 1.4), white[3])
	var m := _shape(im, put.call(oval), white, 1.0, h * 0.3 * flat)
	for side in [-1.0, 1.0]:
		_flat(im, put.call([[side * 0.12, -0.08], [side * 0.34, -0.22], [side * 0.58, -0.12], [side * 0.36, 0.0]]), Color("0a080a"), m)
	_stroke(im, put.call([[0.0, -0.1], [0.05, 0.2], [-0.02, 0.32]]), white[0], maxf(1.0, h * 0.05), 1.0, m)
	return m


## Two desks, pushed together. They aren't the same height.
func _two_desks(im: Image, y: int) -> void:
	_r(im, 0, y, 160, H - y, Color("4a2c1c"))
	_r(im, 160, y + 5, 160, H - y, Color("3a3024"))
	var top := _cut(PackedVector2Array([Vector2(0, y), Vector2(160, y), Vector2(160, y + 5), Vector2(320, y + 5), Vector2(320, 180), Vector2(0, 180)]))
	_glow(im, Vector2(160, y + 6), 190, 60, Color("f0b45c"), 0.65, top)
	_r(im, 0, y, 160, 2, Color("a87048"))
	_r(im, 160, y + 5, 160, 2, Color("7a6848"))
	for i in 9:
		_r(im, 170 + (i * 37) % 140, y + 12 + (i * 11) % 40, 7, 1, Color("2a2218"))
	_r(im, 159, y, 2, H - y, Color("140c08"))


## Both arms on whatever they're sitting at, one hand over the other.
func _on_the_table(im: Image, body: Mask, chin: Vector2, h: float, y: float, coat: Array, skin: Array, glove := false, checks := []) -> void:
	for side: float in [1.0, -1.0]:
		var hand := _resting(h * HAND, side, skin, glove)
		if not checks.is_empty():
			hand.checks = checks
		_arm(im, body, h, [_shoulder(chin, h, side), Vector2(chin.x + side * h * 1.3, y + 1.0), Vector2(chin.x + side * h * 0.62, y + (3.0 if side > 0.0 else 0.0))], coat, [], hand)


## A pair of gloves with nobody in them, one on the other.
func _gloves_off(im: Image, at: Vector2) -> void:
	for i in 2:
		Hands.draw(im, lamp, [{ "at": at + Vector2(i * 4, i * -4), "long": 31.0, "to": Vector3(0.92, -0.1 - i * 0.12, -0.3), "palm": Vector3(0.0, 0.87, -0.5), "left": i == 0, "pose": "flat", "skin": gloves, "glove": true,
			"cuff": gloves, "arm": Vector3(0.95, 0.0, -0.4), "empty": true }])


## In one room. Nobody's ever seen that. An empty chair is somebody who was.
func _table(im: Image, left: bool, right: bool) -> void:
	var him: Mask
	var sick: Mask
	_lair_wall(im)
	_glow(im, Vector2(160, 96), 210, 130, Color("f0c078"), 0.5)
	var wood := _mat(Color("4e341c"), 0.4, 0.25)
	_flat(im, [[46, 38, 1], [52, 24], [84, 15], [116, 24], [122, 38, 1], [124, 130, 1], [44, 130, 1]], wood[3])
	_shape(im, [[48, 38, 1], [54, 26], [84, 17], [114, 26], [120, 38, 1], [122, 130, 1], [46, 130, 1]], wood, 1.0, 5.0)
	var hide := _shape(im, [[54, 42, 1], [60, 32], [84, 25], [108, 32], [114, 42, 1], [115, 130, 1], [53, 130, 1]], _mat(Color("342c38"), 0.4, 0.35), 1.0, 12.0)
	for q in [[68, 48], [84, 44], [100, 48], [76, 64], [92, 64], [68, 80], [84, 80], [100, 80]]:
		if left and q[1] > 48:                                       # behind him
			continue
		_glow(im, Vector2(q[0], q[1]), 9.0, 8.0, Color("18141c"), 0.7, hide, 3)
		_blob(im, q[0], q[1], 1.6, 1.6, GOLD[1])
	var worn := _mat(Color("4a4a34"), 0.4, 0.25)
	_flat(im, [[198, 58], [210, 38], [238, 34], [266, 38], [278, 58], [284, 130, 1], [192, 130, 1]], worn[3])
	_shape(im, [[200, 59], [211, 40], [238, 36], [265, 40], [276, 59], [282, 130, 1], [194, 130, 1]], worn, 1.0, 14.0)
	if left:
		lamp = Vector2(0.85, 0.4)
		var chin := Vector2(84, 60)
		him = _bust(im, chin, 40.0, tall, 1.0, "done", "lr")
		_nape(im, chin, 40.0, tall, 1.0)
		_flat(im, _put(HEAD, chin, 39.0, 0.0, true), Color("0b0a0e"))
		_glow(im, Vector2(84, 28), 66, 46, Color("060507"), 0.7)
	if right:
		lamp = Vector2(-0.85, 0.4)
		var chin := Vector2(238, 70)
		sick = _bust(im, chin, 40.0, cough)
		_flat(im, _put(HEAD, chin, 40.0), Color("100b0b"))
		_wear(im, chin, 40.0, "hat", _mat(Color("241c18"), 0.4, 0.55))
		_glow(im, Vector2(238, 40), 60, 34, Color("060507"), 0.5)
	else:                                                          # his blanket, folded over the back
		var rug := _shape(im, [[204, 40], [238, 34], [272, 40], [276, 78, 1], [238, 82], [200, 78, 1]], cough.coat, 1.0, 9.0)
		_plaid(im, rug, 12.0, 0.12, cough.plaid[0], cough.plaid[1])
	_two_desks(im, 106)
	if left:
		lamp = Vector2(0.85, 0.4)
		_on_the_table(im, him, Vector2(84, 60), 40.0, 118, tall.coat, gloves, true)
	if right:
		lamp = Vector2(-0.85, 0.4)
		_on_the_table(im, sick, Vector2(238, 70), 40.0, 126, cough.coat, cough.skin, false, cough.plaid)
	lamp = Vector2(0.0, -1.0)
	_shape(im, [[152, 96, 1], [168, 96, 1], [174, 110, 1], [146, 110, 1]], GOLD, 1.0, 4.0)       # one lamp
	_shape(im, [[154, 96, 1], [152, 80], [156, 62, 1], [164, 62, 1], [168, 80], [166, 96, 1]], [Color("e0a050"), Color("f8d890"), Color("fff6d8"), Color("6a4a20")], 1.0, 4.0)
	_glow(im, Vector2(160, 82), 34, 34, Color("fff2c8"), 0.55)
	if not left:
		_gloves_off(im, Vector2(68, 122))
	var paper := [Color("b8b09a"), Color("e6dfca"), Color("fffaea"), Color("5a5244")]
	if left and right:
		for x in [119, 178]:                                         # one from each of them
			_shape(im, [[x, 129, 1], [x + 23, 129, 1], [x + 25, 142, 1], [x - 2, 142, 1]], paper, 1.0, 2.0)
			_stroke(im, [[x, 130], [x + 11, 136], [x + 23, 130]], paper[0])
	lamp = Vector2(-0.4, -0.9)
	_mask(im, Vector2(161, 125), 16.0, 0.62)
	_corners(im)


## So that's what they're for.
func _glove_off(im: Image) -> void:
	_two_desks(im, 0)
	_glow(im, Vector2(200, 30), 240, 170, Color("f0b45c"), 0.35)
	lamp = Vector2(0.4, -0.9)
	Hands.draw(im, lamp, [{ "at": Vector2(232, 122), "long": 58.0, "to": Vector3(0.93, 0.18, -0.3), "palm": Vector3(0.0, 0.5, -0.86), "left": true, "pose": "flat", "skin": gloves, "glove": true,
		"cuff": gloves, "arm": Vector3(0.9, 0.05, -0.42), "empty": true }])                                     # off, for once
	var red := [Color("3e0a10"), Color("74141c"), Color("a83038"), Color("1c0508")]
	_arm(im, null, 78.0, [Vector2(-94, 145), Vector2(-10, 119), Vector2(74, 93)], tall.coat, _mat(Color("8c8a90")),
		{ "long": 66.0, "to": Vector3(0.93, -0.16, 0.34), "palm": Vector3(-0.12, -0.4, 0.9), "left": true, "skin": red, "wrist": pale, "stub": 0.12, "lean": 0.2 })
	_corners(im)


## The last thing he ought to have had to think about.
func _aim(im: Image, sick: bool) -> void:
	_lair_wall(im)
	_glow(im, Vector2(30, 108), 250, 150, Color("f0c078"), 0.55)
	lamp = Vector2(-0.8, 0.45)
	var chin := Vector2(100, 62)
	var red := [Color("3e0a10"), Color("74141c"), Color("a83038"), Color("1c0508")]
	var body: Mask
	if sick:                                                       # it's only a face
		var bare := cough.duplicate()
		bare.skin = _mat(Color("b4a49c"), 0.3, 0.22)
		bare.hair = _mat(Color("7a7068"), 0.35, 0.25)
		bare.old = true
		bare.tired = true
		body = _bust(im, chin, 42.0, bare, 1.0)
		_head(im, chin, 42.0, bare, 1.0, "kind")
	else:
		body = _bust(im, chin, 42.0, tall, 1.0, "done", "lr")
		_nape(im, chin, 42.0, tall, 1.0)
		_flat(im, _put(HEAD, chin, 41.0, 0.0, true), Color("0b0a0e"))
		_glow(im, Vector2(100, 30), 70, 46, Color("060507"), 0.7)
	_r(im, 0, 112, W, 68, Color("3a3024") if sick else Color("4a2c1c"))
	_r(im, 0, 112, W, 2, Color("7a6848") if sick else Color("a87048"))
	_glow(im, Vector2(30, 116), 210, 60, Color("f0b45c"), 0.6, _cut(PackedVector2Array([Vector2(0, 112), Vector2(320, 112), Vector2(320, 180), Vector2(0, 180)])))
	_on_the_table(im, body, chin, 42.0, 128, cough.coat if sick else tall.coat, _mat(Color("b4a49c"), 0.3, 0.22) if sick else red, false, cough.plaid if sick else [])
	if sick:
		_wear(im, Vector2(168, 164), 42.0, "hat", _mat(Color("342a24"), 0.4, 0.4), -1.0)                      # he's put it on the desk
	else:
		_gloves_off(im, Vector2(154, 138))
	_pointed(im, Vector2(240, 104), GOLD, navy, _mat(Color("d8d0c0")))
	_corners(im)


## Across the join.
func _aim_both(im: Image) -> void:
	_two_desks(im, 0)
	for y in range(0, H, 24):
		_r(im, 0, y, 159, 1, Color("341d12"))
		_r(im, 161, y + 9, 159, 1, Color("28210f"))
	_glow(im, Vector2(160, 20), 220, 150, Color("f0b45c"), 0.4)
	_mask(im, Vector2(160, 34), 24.0, 0.8)
	var red := [Color("3e0a10"), Color("74141c"), Color("a83038"), Color("1c0508")]
	var thin := _mat(Color("b4a49c"), 0.3, 0.22)
	var both := Hands.clasp(Vector2(160, 104), Vector2.RIGHT, 60.0, { "skin": red, "wrist": pale, "stub": 0.12, "cuff": _mat(Color("8c8a90")), "arm": Vector3(0.98, 0.17, 0.1) },
		{ "skin": thin, "cuff": cough.shirt, "arm": Vector3(-0.98, 0.17, 0.1) })
	_plaid(im, _own_sleeve(im, both[1].at, 60.0, both[1].arm, cough.coat), 11.0, 0.3, cough.plaid[0], cough.plaid[1])
	_own_sleeve(im, both[0].at, 60.0, both[0].arm, tall.coat)
	Hands.draw(im, lamp, both)
	_corners(im)


# --- how it ends -------------------------------------------------------------

## Everybody's come. They've taken their hats off.
func _crowd(im: Image) -> void:
	_panels(im, Color("3a352f"))
	_r(im, 126, 0, 74, 96, Color("1a100a"))                         # the front doors, open, and the street
	_r(im, 132, 0, 62, 96, Color("1c2036"))
	_glow(im, Vector2(163, 30), 40, 40, Color("c8944c"), 0.4)
	_glow(im, Vector2(60, 120), 250, 170, Color("e0a45c"), 0.42)
	lamp = Vector2(-0.5, 0.6)
	var styles := ["combed", "thin", "tied", "curls", "tied", "combed"]
	var hairs := [Color("2a2220"), Color("8a8486"), Color("4a3426"), Color("d0cac4"), Color("6a2e1c"), Color("1a1618")]
	var coats := [Color("3a3a44"), Color("4a3428"), Color("2c3c38"), Color("4a2a30"), Color("54503c"), Color("2c2c3c")]
	for row in 3:
		var h := 15.0 + row * 4.0
		var y := 46.0 + row * 23.0
		var n := 9 - row
		for i in n:
			var k := i * 5 + row * 3
			var x := 14.0 + (i + 0.5 * (row % 2)) * (300.0 / n) + (k % 5) - 2
			var one := _who(Color("b4a8a6").darkened((k % 4) * 0.05), hairs[k % 6], styles[(k + row) % 6], coats[(k + 2) % 6], { "old": k % 3 == 0, "shirt": _mat(Color("b8b0a0")) })
			var at := Vector2(x, y + (k % 3) * 2)
			_bust(im, at, h, one, 1.0 if x < 160 else -1.0)
			_head(im, at, h, one, 1.0 if x < 160 else -1.0, ["hard", "sad", "calm"][k % 3])
	lamp = Vector2(-0.8, 0.4)
	var chin := Vector2(96, 78)
	var body := _bust(im, chin, 36.0, rook, 1.0, "done", "l")
	_head(im, chin, 36.0, rook, 1.0, "sad")
	chin = Vector2(226, 76)
	var hers := _bust(im, chin, 38.0, vera, -1.0, "done", "l")
	_head(im, chin, 38.0, vera, -1.0, "hard")
	_arm(im, hers, 38.0, [_shoulder(chin, 38.0, -1.0), Vector2(179, 154), Vector2(208, 150)], vera.coat)
	_badge(im, 240, 108)
	_arm(im, body, 36.0, [_shoulder(Vector2(96, 78), 36.0, -1.0), Vector2(36, 150), Vector2(56, 134)], rook.coat)
	var diary := _shape(im, [[66, 108, 1], [106, 114, 1], [146, 106, 1], [144, 134, 1], [106, 140, 1], [68, 136, 1]], _mat(Color("5a2228")), 1.0, 0.0)      # from the front
	_shape(im, [[69, 106, 1], [88, 105], [106, 111, 1], [124, 104], [143, 104, 1], [141, 131, 1], [124, 130], [106, 137, 1], [88, 131], [71, 133, 1]], [Color("b8a888"), Color("dccfb0"), Color("f0e6cc"), Color("6a5a40")], 1.0, 4.0)
	_stroke(im, [[106, 111], [106, 137]], Color("a89878"))
	for i in 5:
		_scrawl(im, 75, 113 + i * 5, 1, i, Color("4a4048"))
		_scrawl(im, 112, 114 + i * 5, 1, i + 3, Color("4a4048"))
	_hand(im, Vector2(56, 136), Vector2(0.62, -0.78), { "long": 30.0, "to": Vector3(0.84, -0.4, 0.3), "palm": Vector3(0.35, 0.0, -0.93), "pose": "hold", "skin": pale }, rook.shirt, [[diary, -5.0]])
	_r(im, 0, 140, W, 40, Color("3a2418"))
	_r(im, 0, 140, W, 2, Color("8a5c38"))
	_corners(im)


## On the exact board.
func _vera_gun(im: Image) -> void:
	_panels(im, Color("2e2a26"))
	_r(im, 246, 0, 80, 140, Color("1a100a"))
	_r(im, 252, 0, 68, 140, Color("3a2214"))
	for y in range(0, 80):
		_r(im, 258, y, 56, 1, Color("1c2036").lerp(Color("3c3a58"), y / 80.0))
	_r(im, 285, 0, 2, 80, Color("1a100a"))
	_glow(im, Vector2(20, 140), 260, 170, Color("d89850"), 0.4)
	lamp = Vector2(-0.8, 0.5)
	var chin := Vector2(214, 56)
	var body := _bust(im, chin, 42.0, vera, -1.0, "done", "l")
	_head(im, chin, 42.0, vera, -1.0, "sad")
	_badge(im, 226, 90)
	var gun_at := Vector2(62, 82)
	var arm := Vector3(-0.97, -0.16, 0.18)
	var wrist := _grip_wrist(gun_at, 0.44, 0.0)
	_arm(im, body, 42.0, [_shoulder(chin, 42.0, -1.0), Vector2(132, 98), wrist - Vector2(arm.x, arm.y) * GRIP * 0.44 * 0.15], vera.coat)
	_armed(im, gun_at, 0.44, 0.0, STEEL, warm, vera.shirt, arm)
	_corners(im)


## What she sees.
func _last_door(im: Image) -> void:
	_panels(im, Color("34302b"))
	_r(im, 0, 118, W, 62, Color("2c2a27"))
	_shape(im, [[66, 118, 1], [132, 118, 1], [176, 190, 1], [22, 190, 1]], _mat(Color("4a161c")), 0.0, 0.0)
	_oak(im, 62, 14, 74, 104, 0.8)
	_glow(im, Vector2(100, 116), 34, 30, Color("8a1418"), 0.75)
	_glow(im, Vector2(0, 60), 170, 150, Color("d89850"), 0.34)
	var body := _whole(im, Vector2(102, 46), 23.0, derrick, 1.0, "kind", 104, 142, "done", "lr")
	var letter := _shape(im, [[70, 104, 1], [90, 108, 1], [87, 122, 1], [67, 118, 1]], [Color("b8b09a"), Color("e6dfca"), Color("fffaea"), Color("5a5244")], 1.0, 2.0)
	_arm(im, body, 23.0, [_shoulder(Vector2(102, 46), 23.0, -1.0), Vector2(70, 88), Vector2(78, 100)], derrick.coat, derrick.shirt,
		{ "long": 19.0, "to": Vector3(0.1, 0.97, 0.1), "palm": Vector3(0.75, 0.0, -0.65), "pose": "hold", "skin": warm }, [[letter, 0.0]])
	_arm(im, body, 23.0, [_shoulder(Vector2(102, 46), 23.0, 1.0), Vector2(134, 86), Vector2(153, 77)], derrick.coat, derrick.shirt,
		{ "long": 20.0, "to": Vector3(0.95, -0.05, 0.25), "palm": Vector3(0.0, -0.45, 0.88), "left": true, "skin": warm })
	_pointed(im, Vector2(228, 104), STEEL, vera.coat, vera.shirt)
	_corners(im)


const GLYPHS := {
	"L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"], "l": ["01100", "00100", "00100", "00100", "00100", "00100", "01110"],
	"a": ["00000", "00000", "01110", "00001", "01111", "10001", "01111"], "u": ["00000", "00000", "10001", "10001", "10001", "10011", "01101"],
	"r": ["00000", "00000", "10110", "11001", "10000", "10000", "10000"], "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
	",": ["00000", "00000", "00000", "00000", "00000", "00100", "01000"], ".": ["00000", "00000", "00000", "00000", "00000", "00000", "00100"],
}

## The best handwriting in the book.
func _last_page(im: Image) -> void:
	for y in H:
		_r(im, 0, y, W, 1, Color("241a14").lerp(Color("0e0908"), y / 180.0))
	_shape(im, [[22, -6, 1], [298, -6, 1], [306, 190, 1], [14, 190, 1]], [Color("b0a080"), Color("dccfb0"), Color("f0e6cc"), Color("4a3a2a")], 0.0, 0.0)
	_glow(im, Vector2(110, 60), 250, 190, Color("fff4d8"), 0.35)
	for x in [50, 262]:
		_r(im, x, 0, 1, H, Color("a04a40"))
	for row in 9:
		var y := 14 + row * 15
		if row != 5:
			_r(im, 24, y + 2, 274, 1, Color("b8a988"))
		if row < 4:
			_scrawl(im, 60, y + 1, 2, row * 2 + 3, Color("1c1c2c"))
			_stroke(im, [[272, y - 4], [275, y], [282, y - 9]], Color("8a1c1c"), 2.0, 1.0)
	var at := 58
	for letter in "Llaura, D.":
		if letter != " ":
			for gy in 7:
				for gx in 5:
					if GLYPHS[letter][gy][gx] == "1":
						_r(im, at + gx * 3, 69 + gy * 3, 3, 3, Color("16121c"))
		at += 18 if letter not in [",", " ", "l"] else 13
	_r(im, 54, 94, 204, 1, Color("16121c"))
	_r(im, 54, 97, 204, 1, Color("6a5a54"))
	_stroke(im, [[228, 78], [306, 30]], Color("0e0a10"), 6.0, 7.0)                      # my pen
	_stroke(im, [[230, 76], [306, 29]], Color("3e3644"), 2.0, 2.0)
	_stroke(im, [[218, 85], [229, 77]], GOLD[2], 1.0, 5.0)
	_corners(im)


## The way you would to help somebody up. Or down.
func _last_hand(im: Image) -> void:
	_lair_wall(im)
	_glow(im, Vector2(276, 76), 230, 170, Color("f0b058"), 0.55)
	lamp = Vector2(0.8, 0.1)
	var chin := Vector2(196, 50)
	var body := _bust(im, chin, 38.0, rook, -1.0, "done", "lr")
	_head(im, chin, 38.0, rook, -1.0, "kind")
	_shape(im, [[206, 88, 1], [230, 82, 1], [238, 130, 1], [214, 136, 1]], _mat(Color("5a2228")), 1.0, 6.0)
	_stroke(im, [[208, 90], [216, 134]], Color("c8bc9c"), 3.0, 3.0)
	_arm(im, body, 38.0, [_shoulder(chin, 38.0, 1.0), Vector2(251, 113), Vector2(277, 85)], rook.coat)
	_glow(im, Vector2(288, 108), 46, 46, Color("fff2c8"), 0.6)
	_lantern(im, _ask(Vector2(277, 85), Vector2(26, -28), { "long": 31.0, "to": Vector3(0.5, -0.12, 0.86), "palm": Vector3(0.0, 1.0, 0.1), "left": true, "pose": "grip", "skin": pale, "lean": 0.5 }, rook.shirt))
	_r(im, 0, 126, W, 54, Color("6e5038"))                           # the edge of it, from underneath
	_r(im, 0, 126, W, 2, Color("9a7850"))
	_r(im, 0, 134, W, 46, Color("0a0406"))
	_glow(im, Vector2(150, 188), 230, 62, Color("b0161c"), 0.9)
	_arm(im, body, 38.0, [_shoulder(chin, 38.0, -1.0), Vector2(141, 113), Vector2(110, 101)], rook.coat, rook.shirt, _offered(38.0, pale, { "to": Vector3(-0.82, 0.24, 0.52) }))
	_corners(im)


## Nearly light. It's a nice view, if you don't mind the company.
func _dawn_step(im: Image) -> void:
	_sky(im, 0, 104, Color("1e2440"), Color("e8b48c"), 12)
	_glow(im, Vector2(230, 100), 170, 52, Color("ffe0b0"), 0.7)
	for i in 14:                                                   # Tallow Street, and nobody in it
		var x := i * 25 - 12
		var top := 62 + (i * 17) % 23
		var c := Color("191826").lightened(0.02 * (i % 3))
		_r(im, x, top, 26, 80, c)
		_shape(im, [[x - 1, top + 1, 1], [x + 13, top - 9 - i % 3 * 3, 1], [x + 27, top + 1, 1]], [c, c, c, c], 0.0, 0.0)
		_r(im, x + 17, top - 11, 4, 10, c)
		if i % 4 == 1:
			_r(im, x + 6, top + 9, 4, 5, Color("e0a45c"))
	_r(im, 0, 118, W, 62, Color("2a2833"))
	for y in [118, 134, 156]:
		_r(im, 0, y, W, 1, Color("4a4654"))
	_glow(im, Vector2(40, 134), 110, 60, Color("e08c3c"), 0.6)
	lamp = Vector2(0.5, -0.85)
	_behind(im, Vector2(112, 80), 38.0, rook, 1.0)
	_behind(im, Vector2(214, 82), 38.0, derrick)
	_blob(im, 163, 165, 13.0, 3.0, Color("15131c"))
	_flat(im, [[153, 166, 1], [153, 125], [158, 114, 1], [158, 99, 1], [168, 99, 1], [168, 114, 1], [173, 125], [173, 166, 1]], Color("0c1610"))
	_shape(im, [[154, 165, 1], [154, 125], [159, 114, 1], [159, 100, 1], [167, 100, 1], [167, 114, 1], [172, 125], [172, 165, 1]], _mat(Color("2e4a38"), 0.45, 0.7), 1.0, 6.0)
	_shape(im, [[155, 129, 1], [171, 129, 1], [171, 145, 1], [155, 145, 1]], _mat(Color("c8bc9c")), 0.0, 4.0)
	_corners(im)


## It's lighter than it looks.
## His lamp: the handle goes through the fist, and the rest hangs off its two ends.
func _lantern(im: Image, ask: Dictionary) -> void:
	var ends := [Vector3(0.33, 0.35, 0.12), Vector3(0.33, -0.45, 0.12)]
	ask.things = [[ends[0], ends[1], 0.035, 0.035, GOLD]]
	Hands.draw(im, lamp, [ask])
	var hand := Hands.Hand.new(ask)
	var from := hand.put(ends[0])
	var to := hand.put(ends[1])
	var x0 := minf(from.x, to.x)
	var x1 := maxf(from.x, to.x)
	var y := (from.y + to.y) / 2.0
	var mid := (x0 + x1) / 2.0
	for side: float in [-1.0, 1.0]:
		var x := x0 if side < 0.0 else x1
		_stroke(im, [[x, y], [x + side * 1.6, y + 6], [x + side * 0.6, y + 13]], GOLD[3], 3.6, 3.6)
		_stroke(im, [[x, y], [x + side * 1.6, y + 6], [x + side * 0.6, y + 13]], GOLD[1], 1.8, 1.8)
	var w := (x1 - x0) / 2.0 + 2.0
	_flat(im, _put([[-w - 4, 11, 1], [w + 4, 11, 1], [w + 7, 42, 1], [-w - 7, 42, 1]], Vector2(mid, y), 1.0), GOLD[3])
	_shape(im, _put([[-w - 1, 17, 1], [w + 1, 17, 1], [w + 3, 36, 1], [-w - 3, 36, 1]], Vector2(mid, y), 1.0), [Color("e0a050"), Color("f8d890"), Color("fff6d8"), Color("4a3010")], 1.0, 3.0)
	for t: float in [-0.36, 0.36]:
		_stroke(im, [[mid + t * w * 2.0, y + 17], [mid + t * w * 2.2, y + 36]], Color("6a4818"))
	_shape(im, _put([[-w, 12, 1], [w, 12, 1], [w + 3, 17, 1], [-w - 3, 17, 1]], Vector2(mid, y), 1.0), GOLD, 1.0, 2.0)
	_shape(im, _put([[-w - 5, 36, 1], [w + 5, 36, 1], [w + 6, 41, 1], [-w - 6, 41, 1]], Vector2(mid, y), 1.0), GOLD, 1.0, 2.0)


func _mask_hand(im: Image) -> void:
	_lair_wall(im)
	_glow(im, Vector2(160, 60), 200, 150, Color("f0c078"), 0.35)
	_glow(im, Vector2(160, 90), 260, 200, Color("0a0708"), 0.55)
	lamp = Vector2(-0.7, -0.7)
	for side in [-1.0, 1.0]:                                        # ribbons
		_stroke(im, [[148 + side * 44, 56], [148 + side * 62, 84], [148 + side * 52, 112], [148 + side * 66, 140]], Color("5c1a20"), 4.0, 3.0)
		_stroke(im, [[147 + side * 44, 56], [147 + side * 62, 84], [147 + side * 52, 112]], Color("a03038"))
	var face := _mask(im, Vector2(148, 72), 62.0)
	var arm := Vector3(-0.8, -0.58, -0.15)
	var wrist := Vector2(222, 120)
	Hands.draw(im, lamp, [{ "at": wrist, "long": 98.0, "to": Vector3(-0.86, -0.5, -0.05), "palm": Vector3(-0.05, 0.0, 1.0), "pose": "card", "skin": warm, "cuff": _mat(Color("d8d0c0")), "arm": arm }], [[face, 98.0 * 0.16]])
	_own_sleeve(im, wrist, 98.0, arm, navy)
	_corners(im)


## He's looking very well.
func _president(im: Image) -> void:
	_sky(im, 0, H, Color("2a2836"), Color("14131a"), 6)
	for x in [-6, 58, 232, 296]:
		_r(im, x, 0, 30, H, Color("56535f"))
		_r(im, x + 3, 0, 4, H, Color("787482"))
		_r(im, x + 21, 0, 9, H, Color("3a3843"))
	for x in [100, 206]:                                           # flags
		var silk := _mat(Color("5c1a20"), 0.4, 0.25)
		_shape(im, [[x, -4, 1], [x + 16, -4, 1], [x + 16, 84, 1], [x + 8, 76, 1], [x, 84, 1]], silk, 1.0, 5.0)
		_mask(im, Vector2(x + 8, 34), 6.0)
	_glow(im, Vector2(160, 40), 150, 120, Color("f0c078"), 0.5)
	var red := _mat(Color("6a1c24"), 0.4, 0.22)
	_flat(im, [[112, 18, 1], [136, 2], [160, -4], [184, 2], [208, 18, 1], [212, 150, 1], [108, 150, 1]], Color("1a100a"))
	_shape(im, [[114, 20, 1], [137, 4], [160, -1], [183, 4], [206, 20, 1], [210, 150, 1], [110, 150, 1]], GOLD, 1.0, 5.0)
	_shape(im, [[121, 26, 1], [140, 13], [160, 8], [180, 13], [199, 26, 1], [202, 150, 1], [118, 150, 1]], red, 1.0, 16.0)
	lamp = Vector2(-0.3, -0.95)
	var chin := Vector2(160, 64)
	var suit := tall.duplicate()
	suit.coat = _mat(Color("1c1a22"), 0.4, 0.35)
	suit.shirt = _mat(Color("d8d4cc"))
	var body := _bust(im, chin, 40.0, suit, -1.0, "done", "lr")
	_flat(im, _put(_grown(HEAD, 0.03), chin, 40.0), Color("0c0a0e"))
	_shape(im, _put(HAIR["rough"], chin, 40.0), derrick.hair, 1.0, 5.0)
	_mask(im, Vector2(157, 44), 19.0)
	for side: float in [-1.0, 1.0]:                                 # on the arms of it
		var rest := Vector2(160 + side * 49, 141)
		_flat(im, _put([[-12, -8], [0, -12], [12, -8], [13, 30, 1], [-13, 30, 1]], rest, 1.0), Color("1a100a"))
		_shape(im, _put([[-10, -7], [0, -10], [10, -7], [11, 30, 1], [-11, 30, 1]], rest, 1.0), GOLD, 1.0, 5.0)
		_arm(im, body, 40.0, [_shoulder(chin, 40.0, side), Vector2(160 + side * 48, 122), Vector2(160 + side * 49, 129)], suit.coat, suit.shirt,
			{ "long": 33.0, "to": Vector3(side * -0.12, 0.62, 0.78), "palm": Vector3(0.0, 0.75, -0.65), "left": side > 0.0, "pose": "wrap", "skin": gloves, "glove": true, "lean": 0.6 })
	for i in 14:                                                   # the backs of a lot of heads
		var x := -7 + i * 26
		var y := 142 + (i * 7) % 9 + (9 if absf(absf(x - 160) - 49) < 20 else 0)       # you can see his hands from the back
		_blob(im, x, y, 9.0, 11.0, Color("0c0b10"))
		_blob(im, x, y + 22, 15.0, 14.0, Color("0c0b10"))
		_stroke(im, [[x - 8, y - 4], [x - 3, y - 10], [x + 5, y - 9]], Color("6a5a48"))
	_corners(im)


## The road out, and the road behind.
func _drive(im: Image, wet: bool) -> void:
	_r(im, 0, 0, W, H, Color("0b090c"))
	var glass := _shape(im, [[-10, -6, 1], [330, -6, 1], [330, 104, 1], [-10, 104, 1]], [Color("14141f"), Color("14141f"), Color("14141f"), Color("08080c")], 0.0, 0.0)
	_sky(im, 0, 66, Color("0c0c16"), Color("2c2438"), 7)
	for x in W:
		var hill := int(7 + 5 * sin(x * 0.02) + 3 * sin(x * 0.07))
		_r(im, x, 66 - hill, 1, hill, Color("121019"))
	_r(im, 0, 66, W, 40, Color("15151a"))
	_shape(im, [[150, 66, 1], [170, 66, 1], [296, 106, 1], [24, 106, 1]], [Color("26242c"), Color("26242c"), Color("26242c"), Color("26242c")], 0.0, 0.0)
	_glow(im, Vector2(120, 106), 110, 40, Color("f0d08c"), 0.6, glass)                                       # one headlight
	for i in 3:
		_shape(im, [[159, 72 + i * 10, 1], [162, 72 + i * 10, 1], [164 + i, 79 + i * 10, 1], [157 - i, 79 + i * 10, 1]], _mat(Color("b8b0a0")), 0.0, 0.0)
	# the mirror
	_r(im, 157, 0, 6, 10, Color("141114"))
	_flat(im, [[84, 8, 1], [236, 8, 1], [230, 58, 1], [90, 58, 1]], Color("060506"))
	var back := _shape(im, [[88, 12, 1], [232, 12, 1], [227, 54, 1], [93, 54, 1]], [Color("20202c"), Color("20202c"), Color("20202c"), Color("08080c")], 0.0, 0.0)
	_glow(im, Vector2(160, 30), 70, 18, Color("7a5a78") if not wet else Color("5a2030"), 0.8, back)
	for i in 16:                                                   # the City, getting smaller
		var tall_one := 4 + (i * 7) % 9
		_r(im, 126 + i * 4, 32 - tall_one, 3, tall_one, Color("121019"))
		if i % 3 == 0:
			_p(im, 127 + i * 4, 30 - tall_one / 2, Color("e0a45c"))
	_flat(im, [[150, 32, 1], [170, 32, 1], [214, 56, 1], [106, 56, 1]], Color("8a1218") if wet else Color("2e2c36"), back)
	if wet:
		_glow(im, Vector2(160, 52), 60, 18, Color("d0303a"), 0.7, back)
		for i in 9:
			_stroke(im, [[122 + i * 9, 50 - (i * 5) % 14], [130 + i * 9, 50 - (i * 5) % 14]], Color("f08a80"), 1.0, 1.0, back)
	else:
		_glow(im, Vector2(160, 54), 40, 12, Color("5a5868"), 0.5, back)
	_stroke(im, [[89, 13], [231, 13]], Color("5a5460"))
	_shape(im, [[-4, 104, 1], [324, 104, 1], [324, 190, 1], [-4, 190, 1]], _mat(Color("38261a")), 1.0, 0.0)
	_r(im, 0, 104, W, 2, Color("6a4a32"))
	_glow(im, Vector2(122, 122), 100, 44, Color("f0c070"), 0.5)
	_clock(im, Vector2(122, 122), 5.0 + 5.0 / 60.0, 5.0)
	var paper := [Color("a8a08a"), Color("d8d0bc"), Color("f4ecd8"), Color("4a4436")]
	for i in (2 if wet else 1):                                     # what it was for
		_shape(im, [[22 + i * 28, 90 - i * 3, 1], [68 + i * 28, 94 - i * 3, 1], [65 + i * 28, 118 - i * 3, 1], [19 + i * 28, 114 - i * 3, 1]], paper, 1.0, 4.0)
		_stroke(im, [[23 + i * 28, 91 - i * 3], [44 + i * 28, 105 - i * 3], [67 + i * 28, 95 - i * 3]], paper[0])
	var hub := Vector2(222, 158)
	_blob(im, 222, 134, 21.0, 17.0, Color("120c0a"))                  # how fast, behind the wheel
	_blob(im, 222, 134, 19.0, 15.0, Color("4e3a26"))
	_blob(im, 222, 135, 16.0, 12.0, Color("1c1410"))
	for a in 9:
		var t := Vector2.from_angle(PI + a * PI / 8.0)
		_stroke(im, [[222 + t.x * 14, 137 + t.y * 12], [222 + t.x * 11, 137 + t.y * 9]], Color("c89c5c"))
	_stroke(im, [[222, 137], [230, 128]], Color("d04a34"), 2.0, 1.0)
	var rim := _mat(Color("3e2e26"), 0.45, 0.0)
	_flat(im, _put([[-60, -11, 1], [-16, -9, 1], [16, -9, 1], [60, -11, 1], [60, 0, 1], [16, 6, 1], [-16, 6, 1], [-60, 0, 1]], hub, 1.0), Color("0a0706"))
	_shape(im, _put([[-60, -9, 1], [-16, -7, 1], [16, -7, 1], [60, -9, 1], [60, -2, 1], [16, 4, 1], [-16, 4, 1], [-60, -2, 1]], hub, 1.0), rim, 1.0, 4.0)
	_blob(im, int(hub.x), int(hub.y), 19.0, 16.0, Color("0a0706"))
	_blob(im, int(hub.x), int(hub.y), 17.0, 14.0, rim[1])
	_blob(im, int(hub.x), int(hub.y), 10.0, 8.0, Color("8a6a40"))
	_blob(im, int(hub.x), int(hub.y), 8.0, 6.0, rim[0])
	for w in [[5.6, Color("0a0706")], [4.0, rim[1]]]:                # wheel, and his hands
		for a in 420:
			var q := hub + Vector2.from_angle(a * TAU / 420.0) * Vector2(62, 55)
			_blob(im, int(q.x), int(q.y), w[0], w[0], w[1])
	for a in 260:                                                   # worn shiny on top
		var way := Vector2.from_angle(PI * 1.02 + a * PI * 0.86 / 260.0)
		_r(im, int(hub.x + way.x * 63.5), int(hub.y + way.y * 56.5), 2, 2, Color("8a6a4a") if a % 5 else Color("a8845c"))
	lamp = Vector2(-0.6, -0.7)
	for side: float in [-1.0, 1.0]:                                 # ten to two
		var wrist := Vector2(hub.x + side * 60, 136)
		var arm := Vector3(side * -0.3, -0.85, -0.4)
		Hands.draw(im, lamp, [{ "at": wrist, "long": 42.0, "to": Vector3(side * -0.42, -0.88, -0.1), "palm": Vector3(side * -0.35, 0.1, -0.93), "left": side < 0.0, "pose": "grip", "skin": warm, "cuff": _mat(Color("d8d0c0")), "arm": arm }])
		_own_sleeve(im, wrist, 42.0, arm, navy)
	_corners(im)


## Everything's paid for.
func _home(im: Image, by_now: int) -> void:
	_r(im, 0, 0, W, 60, Color("3a342c"))
	for x in range(0, W, 26):
		_r(im, x, 0, 13, 60, Color("3e382f"))
	_speckle(im, 0, 0, W, 60, Color("2c2822"), 0.1)
	_boards(im, 60, Color("4a3826"))
	_glow(im, Vector2(250, 20), 230, 170, Color("e8c088"), 0.4)
	lamp = Vector2(0.6, -0.75)
	var oak := _mat(Color("5e4028"), 0.4, 0.3)
	for x in [34, 258]:
		_shape(im, [[x, 64, 1], [x + 14, 64, 1], [x + 12, 104, 1], [x + 2, 104, 1]], oak, 1.0, 4.0)
	_shape(im, [[22, 38, 1], [284, 38, 1], [292, 52, 1], [14, 52, 1]], oak, 1.0, 0.0)
	_shape(im, [[14, 52, 1], [292, 52, 1], [292, 68, 1], [14, 68, 1]], [oak[3], oak[0], oak[1], oak[3]], 1.0, 0.0)
	for i in 11:                                                   # one million, nine hundred and something
		var x := 130 + (i % 6) * 23 + (i / 6) * 11
		var y := 34 - (i / 6) * 10
		_shape(im, [[x, y, 1], [x + 20, y, 1], [x + 21, y + 10, 1], [x - 1, y + 10, 1]], _mat(Color("7a8464"), 0.35, 0.3), 1.0, 2.0)
		_r(im, x + 8, y, 4, 10, Color("d8ccb0"))
	var glass := _mat(Color("2e4a38"), 0.45, 0.7)
	_shape(im, [[94, 46, 1], [94, 24], [98, 18, 1], [98, 9, 1], [102, 9, 1], [102, 18, 1], [106, 24], [106, 46, 1]], glass, 1.0, 3.0)
	_r(im, 95, 28, 11, 11, Color("c8bc9c"))
	_r(im, 98, 6, 4, 4, Color("a87c50"))                             # with a cork in it
	for x in [109, 118]:
		_shape(im, [[x, 36, 1], [x + 7, 36, 1], [x + 6, 47, 1], [x + 1, 47, 1]], [Color("5c6468"), Color("7c868a"), Color("d0dade"), Color("2c3032")], 1.0, 2.0)
	if by_now == 0:                                                # still on its face
		_shape(im, [[46, 40, 1], [84, 40, 1], [88, 46, 1], [42, 46, 1]], [GOLD[0], Color("4a3422"), GOLD[1], GOLD[3]], 1.0, 0.0)
		_r(im, 43, 46, 45, 2, GOLD[0])
	else:                                                          # stood up again
		_shape(im, [[52, 8, 1], [84, 8, 1], [87, 44, 1], [49, 44, 1]], GOLD, 1.0, 2.0)
		_r(im, 55, 11, 27, 30, Color("a8c4c8"))
		_r(im, 54, 31, 29, 10, Color("7c9a50"))
		for q in [[63, Color("2d2523")], [74, Color("e4dcc8")]]:
			_blob(im, q[0], 20, 3.0, 3.4, SKIN)
			_r(im, q[0] - 3, 16, 7, 3, Color("2a1c14"))
			_r(im, q[0] - 4, 24, 9, 17, q[1])
	if by_now == 2:                                                # he hasn't seen it yet
		for g in [[164, 125, 40, 11, Color("140b09"), 0.95], [165, 126, 24, 6, Color("4a0c12"), 1.0]]:
			_glow(im, Vector2(g[0], g[1]), g[2], g[3], g[4], g[5], null, 3)
		_stroke(im, [[156, 122], [166, 121], [174, 122]], Color("a86a5c"))
	if by_now >= 3:
		var wool := _mat(Color("5a5040"), 0.3, 0.2)
		var mat_m := _shape(im, [[64, 92, 1], [262, 92, 1], [296, 172, 1], [30, 172, 1]], wool, 1.0, 0.0)
		_ink(im, mat_m, wool[3])
		for i in 3:
			_stroke(im, [[70 - i * 3, 97 + i * 5], [256 + i * 3, 97 + i * 5]], Color("7a4a34") if i % 2 == 0 else Color("3c4a44"), 2.0, 2.0, mat_m)
		if by_now == 4:                                              # damp, probably
			for g in [[166, 124, 66, 21, Color("3a1014"), 1.0], [168, 125, 50, 15, Color("6a0e16"), 1.0], [172, 126, 28, 8, Color("a01c26"), 0.9]]:
				_glow(im, Vector2(g[0], g[1]), g[2], g[3], g[4], g[5], mat_m, 3)
			_stroke(im, [[156, 119], [172, 117], [184, 119]], Color("f0a090"))
	_corners(im)


## It's very quiet about it.
func _wet_street(im: Image) -> void:
	_sky(im, 0, 80, Color("0c0c18"), Color("2c2438"), 8)
	_glow(im, Vector2(160, 74), 70, 34, Color("5a3a50"), 0.7)
	for side: float in [-1.0, 1.0]:
		for i in 4:                                                  # two rows of houses, going away
			var near: float = 160.0 + side * (170.0 - i * 40.0)
			var far: float = 160.0 + side * (170.0 - (i + 1) * 40.0 + 4.0)
			var top_near: float = -26.0 + i * 24.0
			var top_far: float = top_near + 20.0
			var wall := _mat(Color("2c2a38").darkened(i * 0.12), 0.3, 0.2)
			_shape(im, [[near, top_near, 1], [far, top_far, 1], [far, 92 - i * 4, 1], [near, 104 - i * 5, 1]], wall, 1.0, 0.0)
			for k in 2:                                                # lit, and nobody at them
				var t := 0.28 + k * 0.42
				var x := lerpf(near, far, t)
				var y := lerpf(top_near, top_far, t) + 26 - i * 4
				var s := 1.0 - i * 0.2
				for f in 2:
					_shape(im, [[x - 5 * s, y + f * 34 * s, 1], [x + 5 * s, y + f * 34 * s + 1, 1], [x + 5 * s, y + 15 * s + f * 34 * s, 1], [x - 5 * s, y + 15 * s + f * 34 * s, 1]], _mat(Color("e8b060"), 0.3, 0.3), 0.0, 0.0)
	var road := _shape(im, [[148, 80, 1], [172, 80, 1], [340, 190, 1], [-20, 190, 1]], [Color("4a0a12"), Color("4a0a12"), Color("4a0a12"), Color("4a0a12")], 0.0, 0.0)
	_glow(im, Vector2(160, 110), 150, 70, Color("8a141e"), 0.85, road)
	for i in 60:                                                   # and the windows are in it
		var y := rng.randi_range(86, 178)
		var x := 160 + rng.randf_range(-1.35, 1.35) * (y - 78)
		_stroke(im, [[x - (y - 74) * 0.09, y], [x + (y - 74) * 0.09, y]], Color("f0b468") if i % 3 == 0 else Color("c83a40"), 1.0, 1.0, road)
	for x in [70, 250]:                                            # a lamp
		_r(im, x, 34, 3, 82, Color("0e0d14"))
		_blob(im, x + 1, 32, 5, 5, Color("f8dc98"))
		_glow(im, Vector2(x + 1, 32), 34, 34, Color("f0c070"), 0.6)
	_corners(im)


## It lets go.
func _last_tree(im: Image) -> void:
	_sky(im, 0, 122, Color("07050a"), Color("3a1218"), 9)
	_blob(im, 262, 26, 11, 11, Color("b8ad9a"))
	_blob(im, 259, 23, 3, 2, Color("a09582"))
	_r(im, 240, 23, 40, 1, Color("1a1218"))
	for x in W:
		var hill := int(8 + 6 * sin(x * 0.03) + 4 * sin(x * 0.11))
		_r(im, x, 122 - hill, 1, hill, Color("0b0809"))
	_shape(im, [[-6, 118], [90, 112], [200, 119], [326, 116], [330, 190, 1], [-10, 190, 1]], [Color("10160e"), Color("18200f"), Color("2c3820"), Color("0a0e08")], 1.0, 0.0)
	for i in 520:
		var x := rng.randi_range(0, 319)
		var y := rng.randi_range(116, 179)
		_r(im, x, y - 2, 1, rng.randi_range(2, 4), Color("26341c") if i % 3 else Color("3a4a28"))
	lamp = Vector2(0.75, -0.65)
	var bark := [Color("1c1210"), Color("30201a"), Color("5a4234"), Color("0a0605")]
	for b in [[[[40, 34], [96, 26], [150, 30], [206, 42]], 9.0, 2.0], [[[126, 28], [146, 14], [166, 8]], 4.0, 2.0], [[[38, 40], [14, 16], [-10, 6]], 9.0, 6.0]]:
		_stroke(im, b[0], bark[3], b[1] + 2.0, b[2] + 1.0)
		_stroke(im, b[0], bark[1], b[1], b[2])
	var trunk := _shape(im, [[22, -8, 1], [56, -8, 1], [54, 60], [58, 112], [74, 134, 1], [8, 134, 1], [22, 112], [26, 60]], bark, 2.0, 12.0)
	for i in 6:
		_stroke(im, [[28 + i * 5, -6], [30 + i * 4, 50], [26 + i * 6, 130]], bark[0], 1.0, 1.0, trunk)
	for i in 80:                                                   # leaves
		var t := rng.randf()
		var at := Vector2(20 + t * 188, 30 - 22 * rng.randf() + absf(t - 0.4) * 12.0)
		_blob(im, int(at.x), int(at.y), rng.randf_range(4, 9), rng.randf_range(3, 5), [Color("0f1a10"), Color("16241a"), Color("22331f")][i % 3], 0.15)
	_r(im, 205, 42, 1, 5, bark[1])                                  # there's one left
	_blob(im, 205, 52, 6, 5.4, Color("8c1018"))
	_blob(im, 203, 50, 2, 1.6, Color("d04048"))
	var metal := _mat(Color("4a4438"), 0.4, 0.3)                     # as far as the petrol went
	_shape(im, [[238, 118, 1], [240, 104], [252, 101, 1], [260, 88], [288, 87], [298, 101, 1], [316, 104], [318, 118, 1]], metal, 1.0, 5.0)
	_shape(im, [[257, 100, 1], [263, 91], [274, 90, 1], [274, 100, 1]], [Color("1a1a24"), Color("2a2a38"), Color("6a6a7a"), Color("0a0a10")], 1.0, 0.0)
	_shape(im, [[278, 90, 1], [287, 90], [294, 100, 1], [278, 100, 1]], [Color("1a1a24"), Color("2a2a38"), Color("6a6a7a"), Color("0a0a10")], 1.0, 0.0)
	for x in [252, 303]:
		_blob(im, x, 118, 6, 6, Color("0a090a"))
		_blob(im, x, 118, 2, 2, Color("5a5448"))
	_glow(im, Vector2(236, 108), 30, 12, Color("f0d08c"), 0.35)
	var stream := PackedVector2Array()                                # it's only narrow, yet
	for i in 41:
		var t := i / 40.0
		stream.append(Vector2(326.0 - 336.0 * t, 127.0 + 20.0 * pow(t, 0.72) + 2.6 * sin(t * 15.0)))
	for i in 40:
		var wide := lerpf(3.0, 8.0, i / 40.0)
		_stroke(im, [[stream[i].x, stream[i].y], [stream[i + 1].x, stream[i + 1].y]], Color("33040a"), wide + 2.0, wide + 2.0)
	for i in 40:
		var wide := lerpf(3.0, 8.0, i / 40.0)
		_stroke(im, [[stream[i].x, stream[i].y], [stream[i + 1].x, stream[i + 1].y]], Color("6a0a14"), wide, wide)
	for i in range(1, 40, 3):
		_r(im, int(stream[i].x), int(stream[i].y) - 1 + i % 2, 4 + i / 8, 1, Color("b02a34"))
	_shape(im, [[164, 122, 1], [194, 122, 1], [196, 140, 1], [162, 140, 1]], _mat(Color("5a3a24"), 0.4, 0.3), 1.0, 4.0)
	_stroke(im, [[174, 122], [176, 117], [183, 117], [185, 122]], Color("2a180e"), 2.0, 2.0)
	_sat_down(im, Vector2(75, 85), 17.0)
	_corners(im, Color("040305"), 0.6)


## His back against the trunk, one leg out, and an arm over the other knee.
func _sat_down(im: Image, chin: Vector2, h: float) -> void:
	var cloth := _mat(Color("2c2a34"), 0.34, 0.3)
	var leather := _mat(Color("241b16"), 0.3, 0.2)
	# the far leg, knee up
	_shape(im, _put([[2.2, 2.42], [2.62, 2.3], [3.0, 2.5], [3.34, 2.6], [3.36, 2.76, 1], [2.2, 2.76, 1]], chin, h), leather, 1.0, 2.0)
	_sleeve(im, [chin + Vector2(0.35, 2.4) * h, chin + Vector2(1.75, 0.85) * h, chin + Vector2(2.42, 2.46) * h], [h * 0.4, h * 0.31, h * 0.21], cloth)
	# all of him down to where he sits
	var seat := _cut(_curve(_put([[-1.4, -0.2, 1], [1.4, -0.2, 1], [1.05, 0.8], [0.8, 1.7], [0.92, 2.5], [0.7, 2.9], [-0.6, 2.95], [-0.86, 2.6], [-0.74, 1.7], [-1.05, 0.8]], chin, h)))
	var over := _img(W, H)
	var body := _bust(over, chin, h, derrick, 1.0, "done", "lr")
	for y in H:
		for x in W:
			if y > chin.y + h * 0.4 and not seat.has(x, y):
				over.set_pixel(x, y, Color(0, 0, 0, 0))
				body.bits[y * W + x] = 0
	_ink(im, body, derrick.coat[3])
	_head(over, chin, h, derrick, 1.0, "sad")
	im.blend_rect(over, Rect2i(0, 0, W, H), Vector2i.ZERO)
	_arm(im, body, h, [_shoulder(chin, h, 1.0), chin + Vector2(1.16, 1.5) * h, chin + Vector2(2.1, 0.66) * h], derrick.coat, derrick.shirt,
		{ "long": h * 0.8, "to": Vector3(0.62, 0.76, 0.15), "palm": Vector3(-0.6, 0.45, -0.6), "left": true, "pose": "rest", "skin": warm })
	# the near one, straight out in front of him
	_shape(im, _put([[3.86, 2.9], [3.96, 2.45], [4.3, 2.06], [4.52, 2.12], [4.46, 2.6], [4.2, 3.14, 1], [3.86, 3.14]], chin, h), leather, 1.0, 2.0)
	_sleeve(im, [chin + Vector2(-0.1, 2.56) * h, chin + Vector2(2.0, 2.5) * h, chin + Vector2(3.98, 2.86) * h], [h * 0.43, h * 0.33, h * 0.22], cloth)
	_arm(im, body, h, [_shoulder(chin, h, -1.0), chin + Vector2(-0.98, 1.9) * h, chin + Vector2(0.16, 2.3) * h], derrick.coat, derrick.shirt,
		{ "long": h * 0.8, "to": Vector3(0.95, 0.2, 0.1), "palm": Vector3(-0.1, 0.8, -0.55), "pose": "rest", "skin": warm })


## Somebody else, somewhere else, with the rent due.
func _next_one(im: Image) -> void:
	_r(im, 0, 0, W, H, Color("3a3830"))
	for x in range(0, W, 30):
		_r(im, x, 0, 15, H, Color("3f3d34"))
	_r(im, 14, 8, 84, 92, Color("16140f"))                           # blinds
	for y in range(12, 96, 7):
		_r(im, 18, y, 76, 4, Color("e8cc90"))
		_r(im, 18, y + 4, 76, 1, Color("8a7040"))
	_glow(im, Vector2(56, 50), 250, 170, Color("f0d09c"), 0.42)
	for i in 5:                                                    # what's owed
		_shape(im, _put([[-9, -12, 1], [9, -12, 1], [9, 12, 1], [-9, 12, 1]], Vector2(262 + (i * 23) % 50, 26 + (i * 31) % 52), 1.0, (i % 3 - 1) * 0.12), _mat(Color("d0c4a4"), 0.25, 0.2), 1.0, 1.0)
	lamp = Vector2(-0.8, -0.5)
	var kid := _who(Color("b8845f"), Color("9a3e1c"), "curls", Color("6a5636"), { "shirt": _mat(Color("c8c0ac")), "tie": Color("2c4a44") })
	var chin := Vector2(176, 68)
	var body := _bust(im, chin, 42.0, kid, -1.0, "done", "lr")
	_head(im, chin, 42.0, kid, -1.0, "glad")
	_arm(im, body, 42.0, [_shoulder(chin, 42.0, 1.0), Vector2(231, 146), Vector2(212, 160)], kid.coat)
	_arm(im, body, 42.0, [_shoulder(chin, 42.0, -1.0), Vector2(136, 148), Vector2(119, 116)], kid.coat)
	var sheet := _shape(im, _put([[96, 84, 1], [142, 78, 1], [150, 136, 1], [102, 142, 1]], Vector2(-36, -14), 1.0), [Color("b0a07c"), Color("dccda4"), Color("f4e8c4"), Color("5a4a30")], 1.0, 4.0)
	_stroke(im, [[72, 77], [98, 74]], Color("3a2c20"), 2.0, 2.0, sheet)
	for i in 6:
		_stroke(im, [[70 + i * 0.6, 84 + i * 5], [102 - (i * 5) % 11, 81 + i * 5]], Color("7a6a50"), 1.0, 1.0, sheet)
	_stroke(im, [[72, 119], [79, 115], [84, 119], [92, 114]], Color("8a4a1c"), 2.0, 1.0, sheet)                # signed in brown
	_hand(im, Vector2(119, 116), Vector2(-0.47, -0.88), { "long": 35.0, "to": Vector3(-0.8, -0.6, -0.05), "palm": Vector3(-0.05, 0.0, 1.0), "pose": "card", "skin": kid.skin }, kid.shirt, [[sheet, 35.0 * 0.16]])
	_r(im, 0, 136, W, 44, Color("5a3c24"))
	_r(im, 0, 136, W, 2, Color("a87c50"))
	for i in 2:                                                    # boots on the desk, and a hole in one of them
		var at := Vector2(250 + i * 31, 112 - i * 3)
		var tilt := 0.06 + i * 0.12
		_flat(im, _put([[-13, 26, 1], [-14, 2], [-12, -18], [0, -27], [12, -18], [14, 2], [13, 26, 1]], at, 1.0, tilt), Color("0e0806"))
		_shape(im, _put([[-12, 25, 1], [-13, 2], [-11, -17], [0, -26], [11, -17], [13, 2], [12, 25, 1]], at, 1.0, tilt), _mat(Color("4a2a1a"), 0.4, 0.3), 1.0, 3.0)
		_shape(im, _put([[-8, 4], [-9, -12], [0, -21], [9, -12], [8, 4], [0, 7]], at, 1.0, tilt), _mat(Color("8a6242"), 0.3, 0.25), 1.0, 4.0)
		_shape(im, _put([[-7, 11, 1], [7, 11, 1], [7, 20], [0, 23], [-7, 20]], at, 1.0, tilt), _mat(Color("6a4830"), 0.3, 0.25), 1.0, 3.0)
	_blob(im, 251, 101, 3.4, 2.8, Color("d8c8a8"))
	_blob(im, 251, 101, 2.2, 1.6, Color("1a100a"))
	_corners(im)
