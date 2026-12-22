extends SceneTree
## Draws every placeholder PNG for the opening. Re-run any time:
##   godot --headless --path . --script res://tools/generate_placeholders.gd
## Each file is a stand-in. Replace it with real art at the SAME size and
## layout (see README "Art slots") and the game picks it up unchanged.

var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 7
	_derrick()
	_office_room()
	_office_props()
	_apple_scene()
	_ui()
	_item_icons()
	print("placeholders written")
	quit()


# --- helpers ---------------------------------------------------------------

func _img(w: int, h: int) -> Image:
	return Image.create(w, h, false, Image.FORMAT_RGBA8)


func _r(im: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	var rect := Rect2i(x, y, w, h).intersection(Rect2i(0, 0, im.get_width(), im.get_height()))
	if rect.has_area():
		im.fill_rect(rect, c)


func _p(im: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, c)


func _speckle(im: Image, x: int, y: int, w: int, h: int, c: Color, chance: float) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if rng.randf() < chance:
				_p(im, xx, yy, c)


func _blob(im: Image, cx: int, cy: int, rx: float, ry: float, c: Color, rough := 0.0) -> void:
	for yy in range(int(cy - ry - 1), int(cy + ry + 2)):
		for xx in range(int(cx - rx - 1), int(cx + rx + 2)):
			var d := pow((xx - cx) / rx, 2) + pow((yy - cy) / ry, 2)
			if d <= 1.0 + rng.randf_range(-rough, rough):
				_p(im, xx, yy, c)


func _line(im: Image, a: Vector2, b: Vector2, c: Color, thick := 1) -> void:
	var steps := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in steps + 1:
		var q := a.lerp(b, float(i) / steps)
		_r(im, int(q.x) - thick / 2, int(q.y) - thick / 2, thick, thick, c)


func _save(im: Image, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := im.save_png(ProjectSettings.globalize_path(path))
	if err != OK:
		push_error("could not save %s" % path)


## 3x5 letters for tiny scrawled words.
const GLYPHS := {
	"S": ["111", "100", "111", "001", "111"],
	"E": ["111", "100", "110", "100", "111"],
	"L": ["100", "100", "100", "100", "111"],
	"F": ["111", "100", "110", "100", "100"],
	"I": ["111", "010", "010", "010", "111"],
	"N": ["101", "111", "111", "111", "101"],
	"A": ["010", "101", "111", "101", "101"],
}


func _word(im: Image, x: int, y: int, word: String, c: Color) -> void:
	for ch in word:
		var g: Array = GLYPHS.get(ch, [])
		for row in g.size():
			for col in 3:
				if g[row][col] == "1":
					_p(im, x + col, y + row, c)
		x += 4


# --- Derrick ---------------------------------------------------------------
# Sheet: 4 columns (walk frames) x 4 rows (down, left, right, up), 16x32 each.

const HAIR := Color("17120f")
const SKIN := Color("c29a83")
const SKIN_D := Color("9c7666")
const EYE := Color("1a0e0e")
const COAT := Color("2d2523")
const COAT_L := Color("3e3431")
const COAT_D := Color("1b1514")
const SHIRT := Color("b3a894")
const SCARF := Color("5a1c1e")
const PANTS := Color("1c1a1f")
const SHOE := Color("0d0b0b")


func _derrick() -> void:
	var sheet := _img(64, 128)
	for f in 4:
		sheet.blit_rect(_derrick_front(f, false), Rect2i(0, 0, 16, 32), Vector2i(f * 16, 0))
		var side := _derrick_side(f)
		sheet.blit_rect(side, Rect2i(0, 0, 16, 32), Vector2i(f * 16, 32))
		side.flip_x()
		sheet.blit_rect(side, Rect2i(0, 0, 16, 32), Vector2i(f * 16, 64))
		sheet.blit_rect(_derrick_front(f, true), Rect2i(0, 0, 16, 32), Vector2i(f * 16, 96))
	_save(sheet, "res://assets/sprites/characters/derrick_sheet.png")


func _derrick_front(f: int, back: bool) -> Image:
	var im := _img(16, 32)
	var swing := 1 if f == 1 else (-1 if f == 3 else 0)
	# legs + shoes
	var l_end := 30 if swing >= 0 else 29
	var r_end := 30 if swing <= 0 else 29
	_r(im, 5, 25, 2, l_end - 25, PANTS)
	_r(im, 9, 25, 2, r_end - 25, PANTS)
	_r(im, 4, l_end, 3, 2, SHOE)
	_r(im, 9, r_end, 3, 2, SHOE)
	# coat
	_r(im, 4, 13, 8, 11, COAT)
	_r(im, 3, 21, 10, 4, COAT)
	_r(im, 3, 24, 10, 1, COAT_D)
	_r(im, 4, 13, 1, 11, COAT_D)
	_r(im, 11, 13, 1, 11, COAT_D)
	if back:
		_r(im, 7, 15, 2, 9, COAT_D)
	else:
		_r(im, 7, 13, 2, 4, SHIRT)
		_p(im, 6, 13, COAT_L)
		_p(im, 9, 13, COAT_L)
	# arms swing opposite to legs
	_r(im, 2, 13 + swing, 2, 9, COAT_L)
	_r(im, 12, 13 - swing, 2, 9, COAT_L)
	_r(im, 2, 22 + swing, 2, 2, SKIN)
	_r(im, 12, 22 - swing, 2, 2, SKIN)
	# scarf, neck, head
	_r(im, 5, 11, 6, 2, SCARF)
	_r(im, 7, 10, 2, 1, SKIN_D)
	if back:
		_r(im, 5, 2, 6, 8, HAIR)
		_p(im, 4, 4, HAIR)
		_p(im, 11, 5, HAIR)
		_p(im, 7, 1, HAIR)
	else:
		_r(im, 5, 5, 6, 5, SKIN)
		_r(im, 5, 2, 6, 3, HAIR)
		_p(im, 5, 5, HAIR)
		_p(im, 6, 5, HAIR)
		_p(im, 10, 5, HAIR)
		_p(im, 6, 1, HAIR)
		_p(im, 9, 1, HAIR)
		_p(im, 4, 3, HAIR)
		_p(im, 11, 3, HAIR)
		_p(im, 6, 7, EYE)
		_p(im, 9, 7, EYE)
		_r(im, 6, 9, 4, 1, SKIN_D)
	return im


func _derrick_side(f: int) -> Image:
	# Facing left; flipped for right.
	var im := _img(16, 32)
	match f:
		1:
			_r(im, 9, 25, 2, 4, PANTS)
			_r(im, 9, 29, 3, 2, SHOE)
			_r(im, 5, 25, 2, 5, PANTS)
			_r(im, 4, 30, 3, 2, SHOE)
		3:
			_r(im, 6, 25, 2, 4, PANTS)
			_r(im, 5, 29, 3, 2, SHOE)
			_r(im, 8, 25, 2, 5, PANTS)
			_r(im, 7, 30, 3, 2, SHOE)
		_:
			_r(im, 6, 25, 4, 5, PANTS)
			_r(im, 5, 30, 4, 2, SHOE)
	_r(im, 5, 13, 6, 11, COAT)
	_r(im, 4, 21, 8, 4, COAT)
	_r(im, 4, 24, 8, 1, COAT_D)
	_r(im, 10, 13, 1, 11, COAT_D)
	_r(im, 5, 13, 1, 3, SHIRT)
	var arm := -1 if f == 1 else (1 if f == 3 else 0)
	_r(im, 7 + arm, 13, 2, 9, COAT_L)
	_r(im, 7 + arm, 22, 2, 2, SKIN)
	_r(im, 5, 11, 6, 2, SCARF)
	_p(im, 11, 13, SCARF)
	_p(im, 11, 14, SCARF)
	_r(im, 5, 5, 4, 5, SKIN)
	_r(im, 5, 2, 6, 3, HAIR)
	_r(im, 9, 5, 2, 5, HAIR)
	_p(im, 5, 5, HAIR)
	_p(im, 6, 1, HAIR)
	_p(im, 10, 2, HAIR)
	_p(im, 4, 7, SKIN)
	_p(im, 6, 7, EYE)
	_r(im, 5, 9, 3, 1, SKIN_D)
	_r(im, 7, 10, 2, 1, SKIN_D)
	return im


# --- Office room -------------------------------------------------------------

func _office_room() -> void:
	var im := _img(320, 180)
	# floor planks
	_r(im, 0, 58, 320, 122, Color("3a2a20"))
	for y in range(58, 180, 8):
		_r(im, 0, y, 320, 1, Color("261a13"))
		var off := (y / 8 % 2) * 20
		for x in range(off, 320, 40):
			_r(im, x, y, 1, 8, Color("2a1d15"))
	_speckle(im, 0, 58, 320, 122, Color("31231b"), 0.10)
	_speckle(im, 0, 58, 320, 122, Color("44322a"), 0.03)
	# worn rug under the desk
	_r(im, 112, 98, 96, 44, Color("2b1515"))
	_r(im, 114, 100, 92, 40, Color("3d1d1d"))
	_r(im, 118, 104, 84, 32, Color("341818"))
	_speckle(im, 114, 100, 92, 40, Color("2a1414"), 0.12)
	_blob(im, 180, 128, 6, 3, Color("3a2a20"), 0.3)  # worn through
	for x in range(114, 206, 3):
		_p(im, x, 142, Color("4a2a24"))
	# back wall
	_r(im, 0, 0, 320, 56, Color("24261f"))
	for x in range(0, 320, 6):
		_r(im, x, 0, 2, 56, Color("292b23"))
	_r(im, 0, 0, 320, 3, Color("181914"))
	_blob(im, 222, 6, 22, 12, Color("2f2d24"), 0.25)  # water stain
	_blob(im, 222, 4, 14, 7, Color("343126"), 0.3)
	_line(im, Vector2(100, 0), Vector2(104, 14), Color("1c1d18"))
	_line(im, Vector2(104, 14), Vector2(101, 26), Color("1c1d18"))
	# baseboard
	_r(im, 0, 53, 320, 5, Color("18130f"))
	_r(im, 0, 53, 320, 1, Color("2a221b"))
	# window (night city, rain added at runtime)
	_r(im, 26, 8, 60, 38, Color("17120e"))
	for y in range(10, 44):
		var t := (y - 10) / 34.0
		_r(im, 28, y, 56, 1, Color("0a0d14").lerp(Color("141a28"), t))
	var sky_rng := RandomNumberGenerator.new()
	sky_rng.seed = 3
	var bx := 28
	while bx < 84:
		var bw := sky_rng.randi_range(4, 9)
		var bh := sky_rng.randi_range(6, 20)
		_r(im, bx, 44 - bh, mini(bw, 84 - bx), bh, Color("06070a"))
		for i in 3:
			if sky_rng.randf() < 0.5:
				var lit := Color("6b1c1c") if sky_rng.randf() < 0.6 else Color("7a6634")
				_p(im, bx + sky_rng.randi_range(1, maxi(1, bw - 2)), 44 - sky_rng.randi_range(2, bh - 1), lit)
		bx += bw
	_r(im, 55, 10, 2, 34, Color("17120e"))
	_r(im, 28, 26, 56, 1, Color("17120e"))
	_r(im, 24, 44, 64, 3, Color("2a2119"))
	# clean patch where a painting used to hang
	_r(im, 150, 15, 22, 19, Color("30332a"))
	_p(im, 160, 12, Color("6a6a60"))
	_p(im, 160, 13, Color("4a4a44"))
	# calendar
	_r(im, 116, 17, 15, 20, Color("a89c84"))
	_r(im, 116, 17, 15, 4, Color("7a1a1a"))
	for row in 4:
		for col in 5:
			var cx := 118 + col * 2 + col / 2
			var cy := 23 + row * 3
			_p(im, cx, cy, Color("6a604e"))
			if row * 5 + col < 18:
				_p(im, cx, cy, Color("8a1a1a"))
	_p(im, 123, 15, Color("6a6a60"))
	# door
	_r(im, 260, 14, 28, 44, Color("1b1410"))
	_r(im, 262, 16, 24, 41, Color("3a2a21"))
	_r(im, 265, 19, 18, 14, Color("33251d"))
	_r(im, 265, 37, 18, 16, Color("33251d"))
	_p(im, 266, 36, Color("8a7a4e"))
	_p(im, 266, 37, Color("5a4e32"))
	_r(im, 262, 56, 24, 2, Color("0b0806"))
	# side + front walls (drawn last, they frame the room)
	_r(im, 0, 0, 7, 180, Color("1a1b16"))
	_r(im, 6, 0, 1, 180, Color("2c2e26"))
	_r(im, 313, 0, 7, 180, Color("1a1b16"))
	_r(im, 313, 0, 1, 180, Color("2c2e26"))
	_r(im, 0, 174, 320, 6, Color("151612"))
	_r(im, 0, 174, 320, 1, Color("2c2e26"))
	_save(im, "res://assets/backgrounds/office_room.png")


func _office_props() -> void:
	var dir := "res://assets/sprites/props/office/"
	var paper := Color("b3a78e")
	var paper_d := Color("8a7f68")

	# desk 64x34: top surface then front panel
	var desk := _img(64, 34)
	_r(desk, 0, 0, 64, 20, Color("5a3e2b"))
	for y in [4, 9, 15]:
		_r(desk, 2, y, 60, 1, Color("4d3424"))
	_r(desk, 0, 19, 64, 1, Color("6b4a33"))
	_r(desk, 0, 20, 64, 14, Color("3f2a1e"))
	_r(desk, 0, 33, 64, 1, Color("1e140e"))
	for dx in [3, 44]:
		_r(desk, dx, 22, 17, 9, Color("2a1c14"))
		_r(desk, dx + 1, 23, 15, 7, Color("3a271c"))
		_r(desk, dx + 7, 26, 3, 1, Color("7a6a44"))
	_r(desk, 4, 2, 9, 3, Color("2f4a36"))   # green banker's lamp
	_r(desk, 5, 5, 7, 1, Color("c9b070"))
	_r(desk, 8, 6, 1, 5, Color("2b2b2b"))
	_r(desk, 6, 11, 5, 2, Color("2b2b2b"))
	for i in 4:                            # paper piles
		_r(desk, 15 + i, 4 + i * 2, 9, 6, paper_d)
		_r(desk, 15 + i, 3 + i * 2, 9, 6, paper)
	_r(desk, 38, 6, 6, 4, Color("2a1e16")) # photo frame, face down
	_p(desk, 41, 10, Color("1a120c"))
	_r(desk, 46, 9, 4, 4, Color("6a6a62")) # mug
	_p(desk, 47, 10, Color("2a1a10"))
	_p(desk, 48, 10, Color("2a1a10"))
	_r(desk, 51, 4, 9, 5, Color("1c1c1c")) # phone, cord dangling
	_r(desk, 52, 3, 7, 1, Color("2a2a2a"))
	_line(desk, Vector2(59, 8), Vector2(63, 19), Color("141414"))
	_r(desk, 60, 0, 3, 9, Color("2f4a34")) # empty bottle
	_p(desk, 61, 1, Color("6a8a70"))
	_save(desk, dir + "desk.png")

	var env := _img(11, 8)
	_r(env, 0, 0, 11, 8, Color("c2b596"))
	_line(env, Vector2(0, 0), Vector2(5, 4), Color("9c9078"))
	_line(env, Vector2(10, 0), Vector2(5, 4), Color("9c9078"))
	_r(env, 4, 3, 3, 3, Color("8c1418"))
	_p(env, 5, 4, Color("5a0a0e"))
	_save(env, dir + "contract_envelope.png")

	var chair := _img(16, 20)
	_r(chair, 2, 0, 12, 9, Color("3a2420"))
	_r(chair, 1, 8, 14, 7, Color("44291f"))
	_r(chair, 4, 2, 3, 2, Color("5a3a30"))
	_p(chair, 5, 3, Color("a89878"))
	_p(chair, 10, 11, Color("a89878"))
	_r(chair, 2, 15, 2, 5, Color("1e1e1e"))
	_r(chair, 12, 15, 2, 5, Color("1e1e1e"))
	_save(chair, dir + "chair.png")

	var cab := _img(18, 32)
	_r(cab, 0, 4, 18, 28, Color("464842"))
	_r(cab, 0, 4, 18, 1, Color("5a5c56"))
	for y in [12, 20]:
		_r(cab, 1, y, 16, 1, Color("2e302c"))
	_r(cab, 7, 15, 4, 1, Color("8a8a80"))
	_r(cab, 7, 23, 4, 1, Color("8a8a80"))
	_r(cab, 1, 5, 16, 6, Color("2e302c"))  # top drawer pulled open
	for i in 4:
		_r(cab, 2 + i * 4, 3 + (i % 2), 3, 6, paper if i % 2 == 0 else Color("8a6a3a"))
	_r(cab, 0, 0, 10, 3, Color("8a6a3a"))  # folders on top
	_r(cab, 2, 0, 9, 1, Color("7a5c30"))
	_blob(cab, 13, 26, 2, 1.5, Color("3a3c38"))  # dent
	_save(cab, dir + "cabinet.png")

	var cot := _img(24, 46)
	_r(cot, 0, 0, 24, 46, Color("333331"))
	_r(cot, 2, 2, 20, 42, Color("4a493b"))
	_r(cot, 4, 3, 16, 7, Color("8a8270"))  # pillow
	_r(cot, 5, 4, 6, 2, Color("9a9280"))
	_r(cot, 2, 14, 20, 26, Color("4a2624"))  # blanket, kicked down
	for y in [18, 24, 31]:
		_line(cot, Vector2(3, y), Vector2(20, y + 3), Color("5c302c"))
	_r(cot, 15, 40, 4, 3, Color("6a6458"))  # a sock
	_save(cot, dir + "cot.png")

	var box := _img(24, 20)
	_r(box, 0, 4, 24, 16, Color("6b5337"))
	_r(box, 0, 4, 24, 1, Color("7d633f"))
	_r(box, 2, 5, 20, 4, Color("2a2018"))
	for i in 4:  # silver stakes
		_r(box, 4 + i * 3, 1 + (i % 2), 1, 6, Color("9aa0a4"))
	_line(box, Vector2(13, 6), Vector2(21, 0), Color("3a2a20"), 2)  # crossbow limb
	_r(box, 0, 3, 6, 2, Color("7d633f"))
	_r(box, 18, 2, 6, 3, Color("7d633f"))
	_word(box, 5, 11, "SELL", Color("8a1e1e"))
	_save(box, dir + "box_sell.png")

	var bottles := _img(18, 12)
	for b in [[1, Color("2f4a34")], [5, Color("4a3020")], [9, Color("2f4a34")]]:
		_r(bottles, b[0], 2, 3, 8, b[1])
		_r(bottles, b[0] + 1, 0, 1, 2, b[1])
		_p(bottles, b[0], 3, Color("7a9a80"))
	_r(bottles, 12, 8, 6, 3, Color("4a3020"))  # one lying down
	_r(bottles, 11, 9, 1, 1, Color("4a3020"))
	_p(bottles, 14, 8, Color("8a6a50"))
	_save(bottles, dir + "bottles.png")

	var rack := _img(12, 36)
	_r(rack, 5, 2, 2, 32, Color("2a1e16"))
	_r(rack, 2, 33, 8, 3, Color("2a1e16"))
	_r(rack, 2, 3, 8, 1, Color("3a2a1e"))
	_r(rack, 1, 4, 5, 14, Color("2d2523"))  # spare coat
	_r(rack, 7, 5, 4, 7, Color("4a3424"))   # satchel
	_r(rack, 8, 3, 1, 3, Color("4a3424"))
	_save(rack, dir + "coat_rack.png")

	var bin := _img(12, 14)
	_r(bin, 1, 3, 10, 11, Color("3e403c"))
	_r(bin, 1, 3, 10, 1, Color("5a5c56"))
	for b in [[2, 0], [6, 1], [4, 2], [8, 0]]:
		_blob(bin, b[0] + 1, b[1] + 1, 1.5, 1.2, paper)
	_save(bin, dir + "bin.png")

	var folders := _img(16, 14)
	for i in 5:
		var c := Color("8a6a3a") if i % 2 == 0 else Color("7a5c30")
		_r(folders, i % 2, 10 - i * 2, 15, 3, c)
		_r(folders, 3 + i, 10 - i * 2, 4, 1, paper)
	_r(folders, 7, 0, 1, 14, Color("5a4a30"))  # string
	_save(folders, dir + "folders.png")

	for v in 3:
		var pp := _img(10, 7)
		var rot := v - 1
		for y in 5:
			_r(pp, 1 + rot * (y - 2) / 2 + 1, y + 1, 7, 1, paper)
		_r(pp, 3, 2, 4, 1, paper_d)
		_r(pp, 3, 4, 3, 1, paper_d)
		_save(pp, dir + "papers_%d.png" % v)

	var bills := _img(16, 9)
	_r(bills, 0, 2, 11, 6, Color("c2b596"))
	_r(bills, 4, 0, 11, 6, Color("b9ad94"))
	_r(bills, 6, 1, 7, 2, Color("8a1e1e"))  # red FINAL stamp
	_r(bills, 2, 4, 11, 5, Color("cabd9e"))
	_r(bills, 4, 6, 6, 1, paper_d)
	_save(bills, dir + "bills.png")

	var door := _img(24, 41)
	_r(door, 0, 0, 24, 41, Color("070606"))
	for y in range(20, 41):
		_r(door, 2, y, 20, 1, Color("070606").lerp(Color("1e1914"), (y - 20) / 21.0))
	_save(door, dir + "door_open.png")


# --- Apple cinematic ---------------------------------------------------------
# World is 320x360: sky + branch on top, grass + stream at the bottom.

func _apple_scene() -> void:
	var im := _img(320, 360)
	for y in 360:
		var t := clampf(y / 250.0, 0.0, 1.0)
		var c := Color("07050a").lerp(Color("150a10"), t)
		if y > 200:
			c = c.lerp(Color("2a0c10"), clampf((y - 200) / 60.0, 0.0, 1.0) * 0.6)
		_r(im, 0, y, 320, 1, c)
	_blob(im, 252, 40, 10, 10, Color("b8ad9a"))  # moon
	_blob(im, 249, 37, 3, 2, Color("a09582"))
	_blob(im, 256, 44, 2, 2, Color("a09582"))
	for b in [[230, 36, 40], [240, 47, 30]]:     # thin clouds over it
		_r(im, b[0], b[1], b[2], 1, Color("1a1218"))
	for x in 320:                                 # hills
		var h := int(8 + 6 * sin(x * 0.03) + 4 * sin(x * 0.11))
		_r(im, x, 250 - h, 1, h, Color("0b0809"))
	# ground
	_r(im, 0, 250, 320, 110, Color("10140e"))
	for i in 2600:
		var gx := rng.randi_range(0, 319)
		var gy := rng.randi_range(252, 359)
		var gh := rng.randi_range(1, 3)
		_r(im, gx, gy - gh, 1, gh, Color("1a2416") if rng.randf() < 0.7 else Color("22301c"))
	# trunk and canopy
	for y in range(0, 304):
		var w := 22 + int(maxf(0, y - 280) * 0.8)
		_r(im, 22 - (w - 22) / 2, y, w, 1, Color("1a1210"))
	_speckle(im, 18, 0, 34, 304, Color("261a15"), 0.18)
	for y in range(0, 300, 7):
		_r(im, 26 + (y % 3), y, 1, 4, Color("0f0a09"))
	# branch toward the apple
	var pts := [Vector2(40, 84), Vector2(90, 70), Vector2(140, 62), Vector2(190, 60), Vector2(232, 56)]
	for i in pts.size() - 1:
		_line(im, pts[i], pts[i + 1], Color("1a1210"), maxi(2, 6 - i))
	_line(im, Vector2(120, 65), Vector2(132, 48), Color("1a1210"), 2)
	_line(im, Vector2(170, 61), Vector2(178, 72), Color("1a1210"), 1)
	for i in 70:  # leaf clusters
		var t := rng.randf()
		var base: Vector2 = (pts[0] as Vector2).lerp(pts[pts.size() - 1], t)
		var col: Color = [Color("0f1a10"), Color("16241a"), Color("22331f")][rng.randi() % 3]
		_blob(im, int(base.x + rng.randf_range(-6, 6)), int(base.y - rng.randf_range(2, 12)), rng.randf_range(2, 5), rng.randf_range(1.5, 3), col, 0.2)
	for i in 120:
		_blob(im, rng.randi_range(0, 110), rng.randi_range(0, 60), rng.randf_range(3, 8), rng.randf_range(2, 5),
			[Color("0c140d"), Color("111c12"), Color("172417")][rng.randi() % 3], 0.2)
	_r(im, 196, 60, 1, 5, Color("2a1c12"))  # stem the apple hangs from
	_save(im, "res://assets/backgrounds/apple_scene.png")

	var apple := _img(9, 10)
	_blob(apple, 4, 6, 4, 3.6, Color("8c1018"))
	_blob(apple, 6, 7, 2, 2.2, Color("5a0a10"))
	_p(apple, 2, 4, Color("d04048"))
	_p(apple, 3, 4, Color("b02a34"))
	_p(apple, 2, 5, Color("b02a34"))
	_r(apple, 4, 0, 1, 3, Color("3a2414"))
	_r(apple, 5, 0, 2, 1, Color("2a4a24"))
	_p(apple, 6, 1, Color("2a4a24"))
	_save(apple, "res://assets/sprites/props/apple.png")

	var leaf := _img(4, 3)
	_r(leaf, 0, 1, 4, 1, Color("16241a"))
	_r(leaf, 1, 0, 2, 3, Color("16241a"))
	_save(leaf, "res://assets/sprites/props/leaf.png")

	var front := _img(320, 36)
	for i in 900:
		var gx := rng.randi_range(0, 319)
		var gh := rng.randi_range(4, 30)
		_r(front, gx, 36 - gh, 1, gh, Color("070a06"))
		_p(front, gx, 36 - gh, Color("10160e"))
	_save(front, "res://assets/backgrounds/apple_grass_front.png")


# --- UI ----------------------------------------------------------------------

func _ui() -> void:
	var icon := _img(16, 16)
	_r(icon, 2, 1, 12, 14, Color("c2b596"))
	_r(icon, 2, 1, 12, 1, Color("d2c6a8"))
	_r(icon, 13, 1, 1, 14, Color("8f846e"))
	for y in [4, 6, 8, 10]:
		_r(icon, 4, y, 8 if y != 10 else 4, 1, Color("6a604e"))
	_blob(icon, 11, 12, 2, 2, Color("8c1418"))
	_p(icon, 11, 12, Color("5a0a0e"))
	_save(icon, "res://assets/ui/icons/contract.png")

	# Aged paper for the document viewer (296x172).
	var pw := 296
	var ph := 172
	var paper := _img(pw, ph)
	_r(paper, 0, 0, pw, ph, Color("c9b79a"))
	_speckle(paper, 0, 0, pw, ph, Color("bfac8e"), 0.25)
	_speckle(paper, 0, 0, pw, ph, Color("d3c3a6"), 0.08)
	for e in 6:  # darker, worn edges
		var c := Color("c9b79a").lerp(Color("8f7c60"), 1.0 - e / 6.0)
		_r(paper, e, e, pw - e * 2, 1, c)
		_r(paper, e, ph - 1 - e, pw - e * 2, 1, c)
		_r(paper, e, e, 1, ph - e * 2, c)
		_r(paper, pw - 1 - e, e, 1, ph - e * 2, c)
	_r(paper, 0, 86, pw, 1, Color("b4a284"))  # fold line
	_r(paper, 0, 87, pw, 1, Color("d6c7ab"))
	_blob(paper, 250, 30, 14, 10, Color("bda98a"), 0.3)  # old stains
	_blob(paper, 46, 140, 9, 6, Color("c0ad8f"), 0.3)
	_save(paper, "res://assets/ui/document_paper.png")

	# Wax seal stamped with a lozenge (diamond) mark.
	var seal := _img(16, 16)
	_blob(seal, 8, 8, 7, 7, Color("6e0e12"), 0.15)
	_blob(seal, 8, 8, 5, 5, Color("8c1418"))
	for i in 4:
		_p(seal, 8, 4 + i, Color("5a0a0e"))
		_p(seal, 8, 12 - i, Color("5a0a0e"))
		_p(seal, 4 + i, 8, Color("5a0a0e"))
		_p(seal, 12 - i, 8, Color("5a0a0e"))
	_line(seal, Vector2(8, 4), Vector2(12, 8), Color("5a0a0e"))
	_line(seal, Vector2(12, 8), Vector2(8, 12), Color("5a0a0e"))
	_line(seal, Vector2(8, 12), Vector2(4, 8), Color("5a0a0e"))
	_line(seal, Vector2(4, 8), Vector2(8, 4), Color("5a0a0e"))
	_p(seal, 6, 5, Color("b0303a"))
	_save(seal, "res://assets/ui/wax_seal.png")


## 16x16 inventory icons for carried gear. Drawn last so earlier art keeps
## the same random speckle.
func _item_icons() -> void:
	# Forged papers: a small folded identity card with a photo square.
	var id := _img(16, 16)
	_r(id, 1, 3, 14, 10, Color("3a1418"))          # leather cover
	_r(id, 2, 4, 12, 8, Color("d8c9b1"))           # card
	_r(id, 2, 4, 12, 1, Color("6e1218"))           # red band
	_r(id, 3, 6, 4, 5, Color("8f7c60"))            # photo
	_r(id, 4, 7, 2, 2, Color("5a4a3a"))
	for y in [6, 8, 10]:
		_r(id, 8, y, 5 if y != 10 else 3, 1, Color("6a604e"))
	_p(id, 12, 10, Color("8c1418"))                # stamp
	_save(id, "res://assets/ui/icons/fake_id.png")

	# Golden revolver, side view, barrel to the right.
	var gun := _img(16, 16)
	var gold := Color("d4a62a")
	var gold_lit := Color("f2d37a")
	var gold_dark := Color("8a6414")
	_r(gun, 5, 5, 10, 2, gold)                     # barrel
	_r(gun, 5, 5, 10, 1, gold_lit)
	_r(gun, 4, 5, 2, 5, gold_dark)                 # frame
	_r(gun, 6, 7, 4, 3, gold)                      # cylinder
	_r(gun, 6, 7, 4, 1, gold_lit)
	_p(gun, 7, 8, gold_dark)
	_p(gun, 9, 8, gold_dark)
	_r(gun, 3, 4, 2, 1, gold_dark)                 # hammer
	_r(gun, 2, 9, 4, 5, Color("4a2a18"))           # wooden grip
	_r(gun, 2, 9, 1, 5, Color("6a3e22"))
	_p(gun, 7, 11, gold_dark)                      # trigger guard
	_r(gun, 7, 10, 1, 1, gold_dark)
	_p(gun, 8, 11, gold_dark)
	_p(gun, 14, 4, gold_lit)                       # front sight
	_save(gun, "res://assets/ui/icons/golden_revolver.png")
