extends "res://tools/pixel_art.gd"
## Draws the placeholder photographs for the People tab (44x54, white
## border). OVERWRITES assets/ui/photos/: don't run it after real art is in.
##   godot --headless --path . -s res://tools/generate_portraits.gd

const OUT := "res://assets/ui/photos/"
const W := 38   # the picture inside the border
const H := 42
const PALE := Color("c4bcb8")
const LIVING := Color("cc9c82")


func _init() -> void:
	rng.seed = 77
	_odile()
	_tomas()
	_rook()
	_pell()
	_halloran()
	_osk()
	_pim()
	_ilse()
	_stair()
	_unknown()
	_vera()
	_tobias()
	_gloves()
	_cough()
	_tobias_up()
	print("portraits written")
	quit()


func _bg(top: Color, bottom: Color) -> Image:
	var im := _img(W, H)
	_grad(im, 0, 0, W, H, top, bottom)
	return im


## Head and shoulders. s = size (1 = fills the picture).
func _bust(im: Image, cx: int, top: int, skin: Color, coat: Color, s := 1.0) -> void:
	var dark := skin.darkened(0.28)
	var rx := 7.5 * s
	var ry := 10.0 * s
	var cy := top + int(ry)
	_blob(im, cx, cy + int(ry * 2.35), 16.0 * s, ry * 1.25, coat)
	_blob(im, cx - int(9 * s), cy + int(ry * 2.4), 7.0 * s, ry * 1.1, coat.darkened(0.25))
	_r(im, cx - int(3 * s), cy + int(ry * 0.6), int(6 * s) + 1, int(8 * s), dark)
	_blob(im, cx, cy, rx, ry, skin)
	for y in range(cy - int(ry), cy + int(ry) + 1):     # light comes from the right
		for x in range(cx - int(rx) - 1, cx - int(rx * 0.35)):
			if x >= 0 and y >= 0 and y < H and im.get_pixel(x, y).is_equal_approx(skin):
				im.set_pixel(x, y, dark)
	_p(im, cx - int(rx) - 1, cy + 1, dark)
	_p(im, cx + int(rx) + 1, cy + 1, skin)


## Eyes, brows, nose, mouth. lid: 0 wide, 1 heavy. mouth: -1 down, 0 flat, 1 up.
func _face(im: Image, cx: int, cy: int, skin: Color, brow: Color, lid := 0, mouth := 0) -> void:
	var dark := skin.darkened(0.42)
	for side in [-1, 1]:
		var x: int = cx + side * 3 - 1
		_r(im, x, cy, 3, 2, Color("e6e0d8"))
		_r(im, x + 1, cy, 1, 2, EYE)
		if lid == 1:
			_r(im, x, cy, 3, 1, skin.darkened(0.2))
		_r(im, x, cy + 2, 3, 1, skin.darkened(0.2))
		_r(im, x, cy - 2, 3, 1, brow)
	_r(im, cx, cy + 1, 1, 4, skin.darkened(0.25))
	_p(im, cx + 1, cy + 4, dark)
	_r(im, cx - 2, cy + 7, 5, 1, dark)
	if mouth != 0:
		_p(im, cx - 3, cy + 7 - mouth, dark)
		_p(im, cx + 3, cy + 7 - mouth, dark)


## Old print: most of the colour gone, dark corners, dust, white border.
func _print(im: Image, id: String) -> void:
	for y in H:
		for x in W:
			var c := im.get_pixel(x, y)
			var l := c.get_luminance()
			c = c.lerp(Color(l * 1.12, l * 0.98, l * 0.8), 0.55)
			var d := Vector2((x - W / 2.0) / W, (y - H / 2.0) / H).length()
			c = c.darkened(clampf((d - 0.38) * 1.5, 0.0, 0.6))
			im.set_pixel(x, y, Color(c, 1.0))
	_speckle(im, 0, 0, W, H, Color("b8aa90"), 0.004)
	var out := _img(44, 54)
	_r(out, 0, 0, 44, 54, Color("cfc4ae"))
	_r(out, 0, 53, 44, 1, Color("9c9078"))
	_r(out, 43, 0, 1, 54, Color("aea28a"))
	_speckle(out, 0, 0, 44, 54, Color("bfb39b"), 0.08)
	_r(out, 2, 2, W + 2, H + 2, Color("8c8068"))
	out.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(3, 3))
	_save(out, OUT + id + ".png")


func _odile() -> void:
	var im := _bg(Color("2e3a30"), Color("1a201c"))
	_r(im, 0, 8, 12, 1, Color("48584a"))                      # bar panelling
	_r(im, 28, 8, 10, 1, Color("48584a"))
	_blob(im, 19, 6, 6, 4, Color("a8a4a4"))                   # hair pinned up
	_blob(im, 19, 13, 9, 9, Color("8e8a8c"))
	_bust(im, 19, 7, PALE, Color("7a6e4c"))
	_r(im, 12, 7, 15, 3, Color("9a9698"))
	_r(im, 14, 25, 11, 4, Color("d8d4c4"))                    # high collar
	_r(im, 19, 27, 1, 2, Color("8c2a2a"))
	_face(im, 19, 16, PALE, Color("7a7678"), 1, -1)
	for x in [14, 20]:                                       # glasses
		_r(im, x, 15, 5, 1, Color("d8c070"))
		_r(im, x, 19, 5, 1, Color("d8c070"))
		_r(im, x, 15, 1, 5, Color("d8c070"))
		_r(im, x + 4, 15, 1, 5, Color("d8c070"))
	_line(im, Vector2(30, 40), Vector2(34, 28), Color("e0b848"), 2)  # pencil
	_print(im, "odile")


func _tomas() -> void:
	var im := _bg(Color("3a2e20"), Color("1c1610"))
	for x in [2, 7, 30, 35]:                                 # bottles
		_r(im, x, 5, 3, 9, Color("2e5040"))
		_r(im, x + 1, 2, 1, 3, Color("2e5040"))
	_r(im, 0, 14, W, 1, Color("5c4630"))
	_blob(im, 19, 12, 9, 8, Color("1c1614"))
	_bust(im, 19, 6, PALE, Color("c8c2b4"), 1.05)
	_r(im, 12, 6, 15, 4, Color("1c1614"))
	_r(im, 12, 9, 2, 5, Color("1c1614"))
	_r(im, 25, 9, 2, 4, Color("1c1614"))
	_r(im, 12, 31, 14, 11, Color("2e3a34"))                   # waistcoat
	_r(im, 18, 28, 3, 14, Color("c8c2b4"))
	_face(im, 19, 15, PALE, Color("1c1614"), 1, 0)
	_r(im, 14, 20, 11, 2, Color("2a201c"))                    # moustache
	_p(im, 13, 22, Color("2a201c"))
	_p(im, 25, 22, Color("2a201c"))
	_r(im, 4, 30, 6, 12, Color("e0dccc"))                     # the cloth on his shoulder
	_print(im, "tomas")


func _rook() -> void:
	var im := _bg(Color("2a2838"), Color("14141c"))
	_r(im, 3, 0, 5, H, Color("3c3a48"))                       # columns
	_r(im, 31, 0, 5, H, Color("3c3a48"))
	_blob(im, 19, 13, 8, 8, Color("5e564c"))
	_bust(im, 19, 9, PALE.darkened(0.06), Color("3c4046"), 0.92)
	_r(im, 13, 8, 12, 3, Color("5e564c"))
	_p(im, 13, 11, Color("5e564c"))
	_p(im, 16, 11, Color("5e564c"))
	_face(im, 19, 17, PALE.darkened(0.06), Color("4c443c"), 1, 1)
	_r(im, 15, 20, 3, 1, Color("6e6070"))                     # hasn't slept
	_r(im, 21, 20, 3, 1, Color("6e6070"))
	_r(im, 16, 31, 6, 11, Color("b8b4a8"))
	_r(im, 18, 31, 2, 9, Color("2e323c"))
	_r(im, 30, 27, 5, 15, Color("28503c"))                    # the bottle, full
	_r(im, 31, 22, 3, 5, Color("28503c"))
	_r(im, 34, 28, 1, 12, Color("6a9a7c"))
	_print(im, "rook")


func _pell() -> void:
	var im := _bg(Color("5e3a22"), Color("3a2214"))           # the oak door
	_r(im, 18, 0, 2, H, Color("2a1810"))
	_r(im, 4, 2, 11, 16, Color("6e4629"))
	_r(im, 23, 2, 11, 16, Color("6e4629"))
	_blob(im, 19, 12, 8, 8, Color("e4e0d8"))
	_bust(im, 19, 7, PALE.lightened(0.12), Color("4a1e28"))
	_r(im, 12, 6, 15, 3, Color("e8e4dc"))                     # not a hair out of place
	_r(im, 12, 8, 3, 3, Color("d8d4cc"))
	_face(im, 19, 16, PALE.lightened(0.12), Color("b8b4ac"), 0, 1)
	_r(im, 14, 27, 11, 5, Color("f0ece4"))
	_r(im, 18, 28, 3, 14, Color("d8b458"))                    # gold tie, dead straight
	_r(im, 28, 34, 3, 2, Color("f0ece4"))                     # ribbon in his buttonhole
	_print(im, "pell")


## She only ever opened the door a hand's width.
func _halloran() -> void:
	var im := _bg(Color("241a14"), Color("120c0a"))
	_blob(im, 21, 13, 9, 10, Color("7e3a24"))
	_bust(im, 21, 6, PALE, Color("4a5a48"), 1.05)
	_r(im, 14, 6, 15, 4, Color("8e4228"))
	_r(im, 27, 9, 2, 12, Color("7e3a24"))
	_face(im, 21, 15, PALE, Color("6a3020"), 0, 0)
	_r(im, 13, 30, 17, 12, Color("c8c0a8"))                   # apron
	_r(im, 0, 0, 17, H, Color("3a4a3c"))                      # the door
	_r(im, 16, 0, 1, H, Color("5c7060"))
	_r(im, 3, 4, 10, 14, Color("324034"))
	_r(im, 3, 23, 10, 15, Color("324034"))
	for i in 5:                                              # chain
		_r(im, 15 + i * 3, 27 + i % 2, 2, 1, Color("c0a868"))
	_r(im, 32, 0, 6, H, Color("3a4a3c"))
	_r(im, 32, 0, 1, H, Color("1a221c"))
	_print(im, "halloran")


func _osk() -> void:
	var im := _bg(Color("343040"), Color("1c1a22"))
	_r(im, 0, 0, W, 5, Color("7a3a30"))                       # cart awning
	for x in range(0, W, 8):
		_r(im, x, 0, 4, 6, Color("c0b090"))
	_bust(im, 18, 8, PALE, Color("6a5a4a"), 1.1)
	_r(im, 11, 8, 15, 4, Color("5a4a3a"))
	_face(im, 18, 17, PALE, Color("4a3c30"), 0, 1)
	_blob(im, 18, 26, 7, 5, Color("5a4a3a"))                  # beard
	_r(im, 16, 24, 5, 1, Color("8a5a50"))
	_r(im, 13, 33, 11, 9, Color("a8a294"))
	_r(im, 28, 28, 7, 8, Color("d0c8b4"))                     # a cup
	_r(im, 35, 30, 1, 4, Color("d0c8b4"))
	_r(im, 29, 24, 1, 3, Color("8c8894"))
	_r(im, 32, 23, 1, 4, Color("8c8894"))
	_print(im, "osk")


func _pim() -> void:
	var im := _bg(Color("3a3c4a"), Color("22222a"))
	_blob(im, 19, 14, 9, 10, Color("8a5230"))
	_bust(im, 19, 9, LIVING, Color("5a6258"), 0.95)
	_r(im, 12, 9, 14, 3, Color("9a5e36"))
	_r(im, 11, 12, 2, 14, Color("8a5230"))
	_r(im, 25, 12, 2, 14, Color("8a5230"))
	_face(im, 19, 18, LIVING, Color("6a3e24"), 0, 0)
	_p(im, 15, 22, Color("d87a68"))
	_p(im, 23, 22, Color("d87a68"))
	_r(im, 23, 33, 7, 5, Color("e8c040"))                     # day-staff tag
	_r(im, 24, 35, 5, 1, Color("6a5418"))
	_r(im, 4, 6, 2, 36, Color("8a744c"))                      # broom
	_blob(im, 30, 25, 4, 2, Color("8a8c9a"), 0.5)             # breath
	_print(im, "pim")


func _ilse() -> void:
	var im := _bg(Color("30303e"), Color("1c1c26"))
	_r(im, 28, 4, 2, 38, Color("48485a"))                     # the statue's railing
	_r(im, 34, 4, 2, 38, Color("48485a"))
	_blob(im, 18, 15, 9, 9, Color("d0ccc8"))
	_bust(im, 18, 10, PALE, Color("3a3444"), 0.92)
	_r(im, 12, 10, 13, 3, Color("d0ccc8"))
	_r(im, 5, 8, 27, 2, Color("28202e"))                      # hat
	_blob(im, 18, 5, 8, 4, Color("342a3c"))
	_r(im, 11, 7, 15, 1, Color("8a5a6a"))
	_face(im, 18, 18, PALE, Color("b0aca8"), 1, 1)
	_p(im, 13, 23, PALE.darkened(0.3))                        # a great many years
	_p(im, 23, 23, PALE.darkened(0.3))
	_r(im, 14, 24, 1, 2, PALE.darkened(0.25))
	_r(im, 22, 24, 1, 2, PALE.darkened(0.25))
	_blob(im, 18, 33, 2, 2, Color("e0cc88"))                  # brooch
	_print(im, "ilse")


func _stair() -> void:
	var im := _bg(Color("3c3448"), Color("1c1822"))
	_blob(im, 19, 2, 9, 5, Color("a890c8"))                   # under the lamp
	_blob(im, 11, 18, 7, 9, Color("2a1814"))
	_bust(im, 11, 11, PALE, Color("6a323c"), 0.72)
	_r(im, 6, 11, 11, 3, Color("2a1814"))
	_r(im, 5, 14, 2, 12, Color("2a1814"))
	_face(im, 11, 17, PALE, Color("2a1814"), 0, -1)
	_bust(im, 28, 8, PALE.darkened(0.05), Color("34383e"), 0.72)
	_r(im, 23, 8, 11, 3, Color("6a5a48"))
	_face(im, 28, 14, PALE.darkened(0.05), Color("5a4a3a"), 0, 0)
	_r(im, 27, 25, 3, 12, Color("b8b4a8"))
	_r(im, 28, 26, 1, 9, Color("5a1e24"))
	_print(im, "stair")


func _unknown() -> void:
	var im := _bg(Color("1c1614"), Color("120e0c"))
	_blob(im, 19, 17, 8, 10, Color("2a211d"))
	_blob(im, 19, 41, 16, 12, Color("2a211d"))
	for r in [[16, 11, 6, 2], [21, 12, 2, 5], [18, 16, 3, 2], [18, 18, 2, 3], [18, 23, 2, 2]]:
		_r(im, r[0], r[1], r[2], r[3], Color("8a7a66"))
	_print(im, "unknown")


func _vera() -> void:
	var im := _bg(Color("3c3a46"), Color("1e1c24"))
	for x in [2, 32]:                                        # the Assembly's columns
		_r(im, x, 0, 5, H, Color("545260"))
	_blob(im, 19, 13, 9, 9, Color("30241e"))
	_bust(im, 19, 8, LIVING.darkened(0.08), Color("66625e"), 0.98)
	_r(im, 12, 7, 15, 4, Color("30241e"))
	_r(im, 11, 10, 2, 10, Color("30241e"))
	_r(im, 26, 10, 2, 10, Color("30241e"))
	_r(im, 15, 7, 1, 4, Color("8e8680"))                      # going grey, not hiding it
	_r(im, 24, 8, 1, 4, Color("8e8680"))
	_face(im, 19, 17, LIVING.darkened(0.08), Color("30241e"), 1, 0)
	_r(im, 15, 20, 3, 1, Color("8a6460"))
	_r(im, 21, 20, 3, 1, Color("8a6460"))
	_r(im, 12, 28, 5, 14, Color("56524e"))                    # lapels
	_r(im, 22, 28, 5, 14, Color("56524e"))
	_r(im, 17, 28, 5, 14, Color("a8a298"))
	_r(im, 24, 34, 6, 5, Color("e8c040"))                     # tag
	_r(im, 25, 36, 4, 1, Color("6a5418"))
	_r(im, 22, 24, 6, 1, Color("ece6da"))                     # cigarette
	_p(im, 28, 24, Color("ff8a40"))
	_blob(im, 31, 16, 3, 5, Color("8a8896"), 0.5)
	_print(im, "vera")


## No face: the back of a frame, lying face down.
func _tobias() -> void:
	var im := _bg(Color("2a1c14"), Color("1c120c"))
	_r(im, 5, 6, 34, 42, Color("100a08"))                     # shadow
	_r(im, 4, 4, 34, 42, Color("5a3c26"))
	_r(im, 4, 4, 34, 1, Color("7a5638"))
	_r(im, 7, 7, 28, 36, Color("4a3424"))
	_r(im, 8, 8, 26, 34, Color("3c2a1e"))
	for y in range(11, 40, 5):
		_r(im, 9, y, 24, 1, Color("423022"))
	_r(im, 18, 12, 6, 28, Color("6a4a30"))                    # the stand, folded in
	_r(im, 18, 12, 1, 28, Color("8a6444"))
	_r(im, 17, 11, 8, 2, Color("a08048"))
	for c in [[6, 6], [35, 6], [6, 43], [35, 43]]:
		_p(im, c[0], c[1], Color("a08048"))
	_print(im, "tobias")


## Hands only. Nobody has ever managed more.
func _gloves() -> void:
	var im := _bg(Color("4a4a4c"), Color("1a1a1e"))
	_blob(im, 19, 14, 9, 12, Color("0a0a0e"))
	_r(im, 5, 24, 29, 22, Color("101014"))
	_r(im, 17, 24, 5, 3, Color("d8d4cc"))
	for s in [-1, 1]:
		_blob(im, 19 + s * 6, 38, 5, 4, Color("f4f2ec"))
		for i in 3:
			_r(im, 16 + s * 6 + i * 2, 40, 1, 4, Color("c0bcb4"))
	_print(im, "gloves")


func _cough() -> void:
	var im := _bg(Color("3a3022"), Color("16110c"))
	_blob(im, 19, 16, 8, 9, Color("120c0a"))
	_blob(im, 19, 36, 15, 14, Color("6a343a"))
	for y in range(27, 46, 5):
		_r(im, 6, y, 27, 1, Color("94805a"))
	_r(im, 30, 26, 5, 12, Color("6a2c1c"))                    # the bottle at his elbow
	_r(im, 31, 23, 3, 3, Color("c8b48a"))
	_r(im, 30, 30, 5, 4, Color("d8d0bc"))
	_print(im, "cough")


## The same frame, the right way up: two of them, in the sun, by a wheel.
func _tobias_up() -> void:
	var im := _bg(Color("c8dce0"), Color("f4ecc8"))
	for a in range(0, 360, 3):
		var at := Vector2(20, 16) + Vector2.from_angle(deg_to_rad(a)) * 15.0
		_p(im, int(at.x), int(at.y), Color("8a745c"))
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8.0)
		for r in range(0, 18, 1):
			var at := Vector2(20, 16) + way * r
			_p(im, int(at.x), int(at.y), Color("a08c70"))
	_r(im, 0, 34, W, 8, Color("8aa05a"))
	_bust(im, 11, 12, LIVING.darkened(0.06), Color("4a4238"), 0.7)       # the older one
	_blob(im, 11, 12, 6, 3, Color("2a1c16"))
	_r(im, 5, 12, 2, 5, Color("2a1c16"))
	_face(im, 11, 17, LIVING.darkened(0.06), Color("2a1c16"), 1, 0)
	_bust(im, 28, 9, LIVING, Color("f2ecdc"), 0.7)                        # and the other
	_blob(im, 28, 9, 6, 3, Color("4a3222"))
	_p(im, 24, 6, Color("4a3222"))
	_face(im, 28, 14, LIVING, Color("4a3222"), 0, 1)
	_r(im, 26, 21, 5, 1, Color("fff8ec"))                                 # laughing
	_r(im, 24, 28, 2, 14, Color("6a4a34"))                                # braces
	_r(im, 31, 28, 2, 14, Color("6a4a34"))
	_r(im, 34, 33, 4, 3, Color("fffaf0"))                                 # sleeves, rolled up
	_r(im, 34, 36, 4, 6, LIVING)
	_r(im, 13, 27, 6, 3, LIVING)                                          # a hand on a shoulder
	_print(im, "tobias_up")
