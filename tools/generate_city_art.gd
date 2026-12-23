extends "res://tools/pixel_art.gd"
## Placeholder art for the first evening in the City: Tallow Street, the
## Mute Bell (bar), the people in both, item icons and the desk's map.
##
## Run:  godot --headless --path . -s res://tools/generate_city_art.gd
## Overwrites the PNGs it makes; keep the sizes when replacing them.

const BG := "res://assets/backgrounds/"
const PROPS := "res://assets/sprites/props/city/"
const PEOPLE := "res://assets/sprites/characters/"
const ICONS := "res://assets/ui/icons/"

# residents are paler than Derrick, and a little grey
const PALE := Color("b9aeb0")
const PALE_D := Color("8d8288")


func _init() -> void:
	rng.seed = 23
	_tallow_street()
	_street_props()
	_people()
	_bar()
	_bar_props()
	_icons()
	_map()
	_appointments()
	_assembly()
	_revolver_grip()
	_lair()
	_callers()
	_car_inside()
	_better_coat()
	_diary_pages()
	_friday()
	_inspector_hour()
	_on_the_step()
	print("city art written")
	quit()


func _window(im: Image, x: int, y: int, w: int, h: int, glass: Color) -> void:
	_r(im, x - 1, y - 1, w + 2, h + 2, Color("121016"))
	_r(im, x, y, w, h, glass)
	_r(im, x + w / 2, y, 1, h, Color("121016"))
	_r(im, x - 2, y + h + 1, w + 4, 1, Color("38343c"))


# --- Tallow Street (640x180) ----------------------------------------------

func _tallow_street() -> void:
	var w := 640
	var im := _img(w, 180)
	_grad(im, 0, 0, w, 70, Color("2a2830"), Color("121116"))
	# towers behind the square, going up into the fog
	var x := 380
	while x < 540:
		var bw := rng.randi_range(12, 26)
		var col := Color("17161c").lerp(Color("201e26"), rng.randf())
		_r(im, x, 0, bw, 70, col)
		for wy in range(4, 50, 7):
			for wx in range(x + 3, x + bw - 2, 5):
				_r(im, wx, wy, 1, 4, Color("6a5a34") if rng.randf() < 0.14 else Color("0c0b10"))
		x += bw
	for y in 40:
		var a := pow(1.0 - y / 40.0, 1.4) * 0.8
		for xx in range(380, 540):
			im.set_pixel(xx, y, im.get_pixel(xx, y).lerp(Color("3a3842"), a))

	# provisions: bottles in a cold case, very clean
	_bricks(im, 0, 0, 150, 70, Color("2a2527"), Color("1e1a1c"))
	_r(im, 24, 14, 122, 12, Color("1a2420"))
	_r(im, 24, 25, 122, 1, Color("5a5040"))
	_window(im, 28, 30, 74, 28, Color("2c3834"))
	for shelf in 2:
		_r(im, 29, 42 + shelf * 14, 72, 1, Color("6a746c"))
		for b in range(32, 98, 6):
			_r(im, b, 35 + shelf * 14, 3, 7, Color("5a1418") if rng.randf() < 0.8 else Color("2a3a34"))
			_p(im, b + 1, 34 + shelf * 14, Color("b0a890"))
	_r(im, 108, 32, 18, 38, Color("14100f"))
	_r(im, 109, 33, 16, 37, Color("243430"))
	_r(im, 111, 36, 12, 16, Color("4a5a50"))

	# the tailor: three headless forms, one very small
	_r(im, 150, 0, 100, 70, Color("211f26"))
	_r(im, 150, 0, 2, 70, Color("18161b"))
	_r(im, 160, 14, 80, 12, Color("2c2430"))
	_window(im, 162, 30, 52, 32, Color("30283a"))
	for form in [[170, 34, 26], [184, 34, 26], [202, 46, 14]]:
		_blob(im, form[0], form[1] + 6, 4, 5, Color("8a7c74"))
		_r(im, form[0] - 3, form[1] + 9, 7, form[2] - 12, Color("18141c"))
		_r(im, form[0], form[1] + 10, 1, form[2] - 8, Color("6a5e58"))
	_r(im, 222, 32, 18, 38, Color("131118"))
	_r(im, 223, 33, 16, 37, Color("3a2c40"))

	# apartments: three stoops, white ribbons on the doors
	_bricks(im, 250, 0, 140, 70, Color("302628"), Color("221a1c"))
	for wx in range(260, 384, 18):
		_window(im, wx, 6, 8, 14, Color("5a4a2c") if rng.randf() < 0.3 else Color("121118"))
	for i in 3:
		var dx := 264 + i * 44
		_r(im, dx - 2, 32, 22, 38, Color("161214"))
		_r(im, dx, 34, 18, 34, Color("33262c"))
		_r(im, dx + 2, 36, 14, 10, Color("221a20"))
		_r(im, dx - 4, 67, 26, 3, Color("48444a"))
		_p(im, dx + 15, 52, Color("8a7a4e"))
		if i > 0:
			_r(im, dx + 6, 48, 6, 2, Color("d8d4cc"))   # ribbon
			_line(im, Vector2(dx + 8, 50), Vector2(dx + 6, 57), Color("c0bcb4"))
			_line(im, Vector2(dx + 9, 50), Vector2(dx + 11, 57), Color("c0bcb4"))

	# the square: railings, a statue with no face, a board of notices
	_r(im, 390, 62, 134, 8, Color("1a191e"))
	for rx in range(392, 524, 5):
		_r(im, rx, 50, 1, 14, Color("0f0e13"))
	_r(im, 390, 52, 134, 1, Color("0f0e13"))
	_r(im, 446, 48, 26, 22, Color("3c3a42"))
	_r(im, 444, 46, 30, 3, Color("4a4852"))
	_r(im, 453, 20, 12, 27, Color("55535e"))
	_r(im, 451, 26, 3, 14, Color("4a4852"))
	_line(im, Vector2(465, 26), Vector2(471, 14), Color("55535e"), 3)
	_blob(im, 459, 14, 4, 5, Color("6a6874"))   # smooth where a face would be
	_r(im, 400, 36, 32, 22, Color("2a1e18"))
	_r(im, 402, 38, 28, 18, Color("4a3828"))
	for n in [[404, 40, 9, 12], [415, 39, 7, 8], [423, 41, 6, 11], [415, 49, 7, 6]]:
		_r(im, n[0], n[1], n[2], n[3], Color("b8b4a8"))
		for l in range(n[1] + 2, n[1] + n[3] - 1, 2):
			_r(im, n[0] + 1, l, n[2] - 3, 1, Color("6a665c"))
	_r(im, 402, 58, 2, 12, Color("2a1e18"))
	_r(im, 428, 58, 2, 12, Color("2a1e18"))

	# the old bell foundry, now a bar
	_bricks(im, 524, 0, 116, 70, Color("26302c"), Color("1a221f"))
	for i in 12:
		_r(im, 524 + i, i, 1, 1, Color("3a4a44"))
	_r(im, 536, 8, 92, 14, Color("16201c"))
	_window(im, 536, 32, 24, 22, Color("3e5a44"))
	_window(im, 606, 32, 24, 22, Color("3e5a44"))
	_blob(im, 548, 48, 4, 5, Color("22342a"))
	_blob(im, 618, 49, 5, 5, Color("22342a"))
	for i in 20:   # arched door
		var half := int(12.0 * sqrt(1.0 - pow(maxf(0.0, 12.0 - i) / 12.0, 2)))
		_r(im, 583 - half, 28 + i, half * 2, 1, Color("0e1412"))
	_r(im, 571, 46, 24, 24, Color("0e1412"))
	_r(im, 574, 38, 18, 32, Color("4a3420"))
	_r(im, 582, 38, 1, 32, Color("2a1c10"))
	_p(im, 580, 54, Color("c8a860"))
	_p(im, 585, 54, Color("c8a860"))

	_r(im, 0, 69, w, 3, Color("141216"))
	_pavement_and_road(im, w, 72, 112)
	for dr in [[130, 100], [350, 88], [500, 104]]:
		_r(im, dr[0], dr[1], 10, 5, Color("1a1816"))
		for g in range(1, 9, 2):
			_r(im, dr[0] + g, dr[1] + 1, 1, 3, Color("3a3834"))
	_save(im, BG + "tallow_street.png")


func _street_props() -> void:
	# Osk's cart: urn, striped awning, cups on hooks
	var c := _img(44, 48)
	for i in range(0, 44, 6):
		_r(c, i, 2, 3, 8, Color("5a2024"))
		_r(c, i + 3, 2, 3, 8, Color("8a8478"))
	_r(c, 0, 10, 44, 1, Color("2a1214"))
	_r(c, 3, 10, 1, 20, Color("3a2e24"))
	_r(c, 40, 10, 1, 20, Color("3a2e24"))
	_r(c, 1, 28, 42, 12, Color("4a3424"))
	_r(c, 1, 28, 42, 2, Color("6a4c34"))
	_r(c, 5, 33, 18, 5, Color("b8b4a8"))
	_r(c, 7, 35, 13, 1, Color("6a1414"))
	_r(c, 27, 16, 9, 12, Color("7a6a48"))
	_r(c, 28, 17, 2, 10, Color("b09a68"))
	_r(c, 30, 14, 3, 2, Color("7a6a48"))
	for i in 3:
		_r(c, 8 + i * 5, 24, 3, 4, Color("a8a294"))
	for wx in [9, 34]:
		_blob(c, wx, 42, 5, 5, Color("1e1814"))
		_blob(c, wx, 42, 3, 3, Color("4a3a2a"))
	_save(c, PROPS + "cart.png")

	var bench := _img(36, 16)
	_r(bench, 0, 0, 36, 3, Color("3e342c"))
	_r(bench, 0, 4, 36, 2, Color("3e342c"))
	_r(bench, 0, 8, 36, 4, Color("54463a"))
	for x in [2, 32]:
		_r(bench, x, 0, 2, 16, Color("1c1a1e"))
	_save(bench, PROPS + "bench.png")

	var box := _img(16, 26)   # newspaper box
	_r(box, 1, 0, 14, 18, Color("3a2024"))
	_r(box, 1, 0, 14, 2, Color("5a3034"))
	_r(box, 3, 4, 10, 8, Color("b8b4a8"))
	_r(box, 4, 5, 8, 1, Color("2a2622"))
	_r(box, 4, 7, 4, 4, Color("6a665c"))
	_r(box, 9, 7, 3, 1, Color("6a665c"))
	_r(box, 9, 9, 3, 1, Color("6a665c"))
	_r(box, 3, 18, 2, 8, Color("1c1a1e"))
	_r(box, 11, 18, 2, 8, Color("1c1a1e"))
	_save(box, PROPS + "news_box.png")


# --- people (32x32: two 16x32 frames) --------------------------------------

func _sheet(id: String, coat: Color, hair: Color, pants: Color, alive: bool, extra: Callable) -> void:
	var sheet := _img(32, 32)
	for f in 2:
		var im := _person(coat, coat.darkened(0.3), hair, pants, "", f)
		extra.call(im, 1 if f == 1 else 0)
		if not alive:
			for y in 32:
				for x in 16:
					var c := im.get_pixel(x, y)
					if c.is_equal_approx(SKIN):
						im.set_pixel(x, y, PALE)
					elif c.is_equal_approx(SKIN_D):
						im.set_pixel(x, y, PALE_D)
		sheet.blit_rect(im, Rect2i(0, 0, 16, 32), Vector2i(f * 16, 0))
	_save(sheet, PEOPLE + id + ".png")


func _people() -> void:
	_sheet("npc_osk", Color("6a5a4a"), Color("5a4a3a"), Color("2a2622"), false, func(im, b):
		_r(im, 5, 15 + b, 6, 10, Color("a8a294"))        # apron
		_r(im, 5, 9 + b, 6, 2, Color("5a4a3a")))         # beard
	_sheet("npc_ilse", Color("3a3444"), Color("c8c4c0"), Color("221e28"), false, func(im, b):
		_r(im, 3, 17, 10, 13, Color("3a3444"))           # long dress
		_r(im, 4, 0 + b, 8, 3, Color("28222e"))          # hat
		_r(im, 3, 3 + b, 10, 1, Color("28222e"))
		_p(im, 8, 14 + b, Color("d8c890")))              # brooch
	_sheet("npc_maret", Color("5a2c34"), Color("2a1814"), Color("241a1e"), false, func(im, b):
		_r(im, 4, 4 + b, 1, 7, Color("2a1814"))
		_r(im, 11, 4 + b, 1, 7, Color("2a1814"))
		_r(im, 3, 19, 10, 10, Color("5a2c34")))
	_sheet("npc_bastian", Color("34383e"), Color("6a5a48"), Color("1e2024"), false, func(im, b):
		_r(im, 7, 13 + b, 2, 6, Color("b8b4a8"))         # shirt and tie
		_r(im, 7, 14 + b, 1, 5, Color("4a1a1e"))
		_r(im, 13, 21 + b, 3, 5, Color("4a3424")))       # briefcase
	_sheet("npc_pim", Color("5a6258"), Color("8a5a34"), Color("3a3a34"), true, func(im, b):
		_r(im, 9, 14 + b, 3, 3, Color("d8b030"))         # day-staff tag
		_r(im, 13, 8 + b, 1, 22, Color("7a6444"))        # broom
		_r(im, 12, 28, 4, 4, Color("a08850")))
	_sheet("npc_tomas", Color("2e3a34"), Color("1a1614"), Color("1e1c1a"), false, func(im, b):
		_r(im, 4, 15 + b, 2, 8, Color("c0bcb0"))         # rolled sleeves
		_r(im, 10, 15 + b, 2, 8, Color("c0bcb0"))
		_r(im, 6, 9 + b, 4, 1, Color("3a302a"))          # moustache
		_r(im, 13, 18 + b, 2, 4, Color("b8b4a8")))       # the cloth
	_sheet("npc_odile", Color("6e6448"), Color("8e8a8c"), Color("2a2622"), false, func(im, b):
		_r(im, 5, 1 + b, 6, 2, Color("8e8a8c"))          # hair pinned up
		_r(im, 7, 0 + b, 3, 2, Color("8e8a8c"))
		_r(im, 5, 7 + b, 3, 1, Color("d8d0a0"))          # glasses
		_r(im, 9, 7 + b, 2, 1, Color("d8d0a0"))
		_r(im, 6, 12 + b, 4, 2, Color("c8c4b8"))         # high collar
		_r(im, 3, 19, 10, 10, Color("5e563e"))
		_p(im, 12, 21 + b, Color("e8e0c0")))             # pencil
	# Ansel Rook, sitting on a step: thin, case on his knees, a full bottle
	_sheet("npc_rook", Color("3c4046"), Color("5e564c"), Color("22242a"), false, func(im, b):
		var top: Image = im.get_region(Rect2i(0, 0, 16, 23))
		im.fill(Color(0, 0, 0, 0))
		im.blit_rect(top, Rect2i(0, 0, 16, 23), Vector2i(0, 5))
		_p(im, 6, 11 + b, Color("7a6a70"))               # tired eyes
		_p(im, 9, 11 + b, Color("7a6a70"))
		_r(im, 7, 18 + b, 2, 5, Color("b8b4a8"))
		_r(im, 4, 26, 8, 3, Color("22242a"))
		_r(im, 4, 29, 3, 2, Color("0d0b0b"))
		_r(im, 9, 29, 3, 2, Color("0d0b0b"))
		_r(im, 4, 23, 8, 4, Color("5a3a26"))             # the case
		_r(im, 7, 23, 2, 1, Color("c8a860"))
		_r(im, 13, 24, 2, 7, Color("2a4a34"))            # the bottle
		_r(im, 13, 22, 1, 2, Color("2a4a34")))
	_sheet("npc_patron_a", Color("28303a"), Color("3a2a1e"), Color("1a1c20"), false, func(_im, _b): pass)
	_sheet("npc_patron_b", Color("4a3a26"), Color("a8a094"), Color("241e18"), false, func(im, b):
		_r(im, 4, 2 + b, 8, 2, Color("302618")))


# --- the Mute Bell (320x180) -----------------------------------------------

func _bar() -> void:
	var im := _img(320, 180)
	# plank floor, worn pale in front of the counter
	_r(im, 0, 58, 320, 122, Color("2e251c"))
	for y in range(58, 180, 8):
		_r(im, 0, y, 320, 1, Color("211a13"))
		for x in range((y / 8 % 3) * 22, 320, 66):
			_r(im, x, y, 1, 8, Color("211a13"))
	_speckle(im, 0, 58, 320, 122, Color("362c21"), 0.08)
	_blob(im, 160, 96, 54, 6, Color("382e23"), 0.25)
	# foundry brick, verdigris paint below
	_bricks(im, 0, 0, 320, 56, Color("2c2826"), Color("201c1b"))
	_r(im, 0, 36, 320, 20, Color("25352f"))
	for x in range(0, 320, 12):
		_r(im, x, 37, 1, 18, Color("1b2823"))
	_r(im, 0, 35, 320, 1, Color("4a5c50"))
	_r(im, 0, 55, 320, 3, Color("15110e"))
	# shelves of bottles either side of the bell
	for sx in [96, 190]:
		for sy in [16, 30]:
			_r(im, sx, sy, 36, 2, Color("4a3420"))
			for b in range(sx + 1, sx + 34, 4):
				var h := rng.randi_range(5, 8)
				_r(im, b, sy - h, 2, h, [Color("4a1418"), Color("2a4a3a"), Color("5a4a24"), Color("3a3a4a")][rng.randi() % 4])
	# the bell: cast here, cracked here, never hung anywhere else
	_r(im, 100, 0, 126, 5, Color("3a2a1c"))
	_r(im, 100, 4, 126, 1, Color("241a10"))
	_r(im, 156, 4, 9, 5, Color("4a4a40"))
	for i in 40:
		var t := i / 39.0
		var half := int(10.0 + 9.0 * t + 8.0 * pow(t, 5))
		var y := 8 + i
		for xx in range(-half, half + 1):
			var shade := (xx + half) / float(half * 2)
			im.set_pixel(160 + xx, y, Color("8a7a4c").lerp(Color("2c3a30"), clampf(absf(shade - 0.3) * 1.7, 0.0, 1.0)))
	_r(im, 134, 46, 53, 2, Color("6a6444"))
	_r(im, 148, 15, 25, 1, Color("4a4a34"))
	_r(im, 143, 37, 35, 1, Color("4a4a34"))
	for seg in [[168, 47, 166, 38], [166, 38, 170, 31], [170, 31, 167, 23]]:
		_line(im, Vector2(seg[0], seg[1]), Vector2(seg[2], seg[3]), Color("0c0e0c"))
	_speckle(im, 142, 16, 36, 30, Color("4a7a64"), 0.05)
	# door out
	_r(im, 24, 12, 28, 46, Color("120e0a"))
	_r(im, 26, 14, 24, 43, Color("4a3420"))
	_r(im, 37, 14, 1, 43, Color("2a1c10"))
	_p(im, 35, 38, Color("c8a860"))
	# coat hooks, a stove that's lit
	_r(im, 240, 24, 30, 2, Color("4a3420"))
	_r(im, 244, 26, 8, 22, Color("6e6448"))
	_r(im, 245, 26, 1, 22, Color("544c36"))
	_r(im, 258, 26, 7, 18, Color("28303a"))
	_r(im, 290, 0, 4, 34, Color("18181a"))
	_r(im, 282, 32, 20, 26, Color("1c1c20"))
	_r(im, 282, 32, 20, 2, Color("303036"))
	_r(im, 286, 40, 12, 8, Color("a84a1c"))
	_r(im, 288, 43, 8, 5, Color("e8a040"))
	for gx in range(288, 298, 3):
		_r(im, gx, 40, 1, 8, Color("1c1c20"))
	# walls framing the room
	for wx in [0, 313]:
		_r(im, wx, 0, 7, 180, Color("171412"))
	_r(im, 6, 0, 1, 180, Color("302a24"))
	_r(im, 313, 0, 1, 180, Color("302a24"))
	_r(im, 0, 174, 320, 6, Color("12100e"))
	_r(im, 0, 174, 320, 1, Color("302a24"))
	_save(im, BG + "bar.png")

	var door := _img(24, 43)
	_r(door, 0, 0, 24, 43, Color("0a0c0e"))
	_r(door, 0, 0, 3, 43, Color("4a3420"))
	_r(door, 21, 0, 3, 43, Color("4a3420"))
	_save(door, PROPS + "bar_door_open.png")


func _bar_props() -> void:
	var counter := _img(120, 22)
	_r(counter, 0, 0, 120, 6, Color("6a4a2c"))
	_r(counter, 0, 0, 120, 1, Color("8a6440"))
	_r(counter, 1, 6, 118, 16, Color("3a281a"))
	for x in range(4, 118, 14):
		_r(counter, x, 8, 11, 11, Color("2c1e13"))
	_r(counter, 1, 20, 118, 1, Color("8a7440"))    # brass rail
	for g in [18, 47, 96]:
		_r(counter, g, 0, 2, 3, Color("a8b4a8"))
	_save(counter, PROPS + "bar_counter.png")

	var table := _img(30, 22)
	_blob(table, 15, 6, 14, 5, Color("5a3e26"))
	_blob(table, 15, 5, 13, 4, Color("6e4e30"))
	_r(table, 13, 11, 4, 9, Color("2e2016"))
	_r(table, 9, 19, 12, 2, Color("2e2016"))
	_save(table.duplicate(), PROPS + "bar_table.png")
	# Odile's: papers in neat piles, a glass, a green lamp
	_r(table, 21, 2, 2, 4, Color("7a2024"))
	_r(table, 24, 0, 4, 2, Color("4a8a64"))
	_r(table, 25, 2, 1, 4, Color("8a7440"))
	_save(table.duplicate(), PROPS + "odile_table_bare.png")
	_r(table, 5, 3, 7, 4, Color("d0c8b0"))
	_r(table, 6, 4, 5, 1, Color("5a5448"))
	_r(table, 13, 4, 5, 3, Color("d0c8b0"))
	_save(table, PROPS + "odile_table.png")

	var cup := _img(5, 6)   # one of Osk's, left lying about
	_r(cup, 0, 0, 4, 5, Color("b8b2a2"))
	_r(cup, 0, 0, 4, 1, Color("6a1418"))
	_r(cup, 4, 1, 1, 2, Color("8a8478"))
	_r(cup, 0, 5, 4, 1, Color("6a665c"))
	_save(cup, PROPS + "cup.png")

	var stool := _img(12, 14)
	_r(stool, 1, 0, 10, 3, Color("4a5c50"))
	_r(stool, 1, 0, 10, 1, Color("6a7c6c"))
	_r(stool, 3, 3, 1, 11, Color("1e1814"))
	_r(stool, 8, 3, 1, 11, Color("1e1814"))
	_save(stool, PROPS + "bar_stool.png")


# --- the Appointments Office (320x180) -------------------------------------

func _appointments() -> void:
	var im := _img(320, 180)
	# pale stone floor, laid dead straight, and a runner to the door
	_r(im, 0, 58, 320, 122, Color("5c5852"))
	for y in range(58, 180, 16):
		_r(im, 0, y, 320, 1, Color("4c4842"))
	for x in range(0, 320, 20):
		_r(im, x, 58, 1, 122, Color("4c4842"))
	_r(im, 142, 58, 36, 122, Color("5a1a20"))
	_r(im, 144, 58, 1, 122, Color("8a6a40"))
	_r(im, 175, 58, 1, 122, Color("8a6a40"))
	for y in range(62, 78, 6):        # footprints, all pointing one way
		_r(im, 154 + (y / 6 % 2) * 9, y, 3, 4, Color("4a1218"))
	# panelled wall, thin columns
	_r(im, 0, 0, 320, 58, Color("6a655c"))
	_r(im, 0, 0, 320, 4, Color("4a463e"))
	for x in range(10, 320, 30):
		_r(im, x, 10, 22, 36, Color("625d54"))
		_r(im, x, 10, 22, 1, Color("7a756a"))
		_r(im, x, 45, 22, 1, Color("544f47"))
	_r(im, 0, 54, 320, 4, Color("3a362f"))
	# the door: too tall for the room
	_r(im, 134, 0, 52, 58, Color("2a1810"))
	_r(im, 138, 0, 44, 58, Color("4e2e1a"))
	_r(im, 159, 0, 2, 58, Color("2a1810"))
	for px in [142, 164]:
		for py in [4, 32]:
			_r(im, px, py, 14, 22, Color("5e3a22"))
			_r(im, px, py, 14, 1, Color("724a2c"))
	for hy in [6, 26, 48]:
		_r(im, 138, hy, 4, 2, Color("d8b868"))
		_r(im, 178, hy, 4, 2, Color("d8b868"))
	_r(im, 155, 30, 2, 4, Color("d8b868"))
	_r(im, 163, 30, 2, 4, Color("d8b868"))
	# clock without hands
	_blob(im, 212, 22, 9, 9, Color("3a2a1c"))
	_blob(im, 212, 22, 7, 7, Color("d0c8b4"))
	for a in 12:
		var ang := a * TAU / 12.0
		_p(im, 212 + int(round(cos(ang) * 6)), 22 + int(round(sin(ang) * 6)), Color("3a3630"))
	# way out
	_r(im, 24, 12, 28, 46, Color("2a261f"))
	_r(im, 26, 14, 24, 43, Color("3a2024"))
	_r(im, 37, 14, 1, 43, Color("1a1014"))
	_p(im, 35, 38, Color("c8a860"))
	for wx in [0, 313]:
		_r(im, wx, 0, 7, 180, Color("2c2923"))
	_r(im, 0, 174, 320, 6, Color("24211c"))
	_save(im, BG + "appointments.png")

	var desk := _img(72, 24)
	_r(desk, 0, 2, 72, 6, Color("5e3a22"))
	_r(desk, 0, 2, 72, 1, Color("8a5c38"))
	_r(desk, 1, 8, 70, 16, Color("3a2214"))
	for x in [4, 26, 48]:
		_r(desk, x, 11, 20, 10, Color("462a19"))
	_r(desk, 6, 0, 12, 4, Color("d8d0bc"))     # letters, squared off
	_r(desk, 20, 1, 12, 3, Color("d8d0bc"))
	_r(desk, 52, 0, 3, 4, Color("6e1218"))     # sealing wax
	_r(desk, 60, 0, 6, 3, Color("c8a860"))     # a small bell
	_save(desk, PROPS + "pell_desk.png")

	var stand := _img(20, 30)
	_r(stand, 1, 6, 18, 5, Color("5e3a22"))
	_r(stand, 2, 2, 16, 6, Color("d8d0bc"))
	_r(stand, 9, 2, 1, 6, Color("8a8270"))
	_r(stand, 11, 4, 5, 1, Color("4a463e"))
	_r(stand, 3, 4, 5, 1, Color("4a463e"))
	_r(stand, 8, 11, 4, 16, Color("3a2214"))
	_r(stand, 4, 27, 12, 3, Color("3a2214"))
	_save(stand, PROPS + "diary_stand.png")
	for y in 5:          # without the book
		for x in 20:
			stand.set_pixel(x, 1 + y, Color.TRANSPARENT)
	_r(stand, 1, 6, 18, 5, Color("5e3a22"))
	_r(stand, 1, 6, 18, 1, Color("8a5c38"))
	_save(stand, PROPS + "diary_stand_bare.png")

	# the oak door standing open, and the only prints that come back
	var oak := _img(44, 58)
	_r(oak, 0, 0, 44, 58, Color("060406"))
	_r(oak, 0, 0, 5, 58, Color("3a2214"))
	_r(oak, 39, 0, 5, 58, Color("3a2214"))
	_r(oak, 5, 0, 1, 58, Color("724a2c"))
	_r(oak, 38, 0, 1, 58, Color("724a2c"))
	_r(oak, 14, 54, 16, 4, Color("241014"))
	_save(oak, PROPS + "oak_open.png")
	var tracks := _img(20, 22)
	for i in 4:
		_r(tracks, 7 + (i % 2) * 6, i * 5, 3, 4, Color("2a080c"))
		_p(tracks, 8 + (i % 2) * 6, i * 5 + 4, Color("2a080c"))
	_save(tracks, PROPS + "tracks_out.png")

	var chairs := _img(60, 18)
	for i in 3:
		_r(chairs, i * 21, 0, 16, 2, Color("4a3020"))
		_r(chairs, i * 21 + 1, 2, 14, 6, Color("6e2a30"))
		_r(chairs, i * 21, 9, 16, 3, Color("7e343a"))
		_r(chairs, i * 21 + 1, 12, 2, 6, Color("2e1e14"))
		_r(chairs, i * 21 + 13, 12, 2, 6, Color("2e1e14"))
	_save(chairs, PROPS + "waiting_chairs.png")

	_sheet("npc_pell", Color("3e1c24"), Color("d8d4cc"), Color("1a1418"), false, func(im2, b):
		_r(im2, 5, 1 + b, 6, 2, Color("d8d4cc"))
		_r(im2, 6, 12 + b, 4, 2, Color("e8e4da"))      # collar
		_r(im2, 7, 14 + b, 2, 7, Color("c8a860"))      # gold tie, very straight
		_p(im2, 10, 15 + b, Color("e8e4da")))          # ribbon in his buttonhole
	_sheet("npc_guard", Color("26262e"), Color("16161a"), Color("16161a"), false, func(im2, b):
		_r(im2, 4, 1 + b, 8, 4, Color("1c1c24"))
		_r(im2, 4, 4 + b, 8, 1, Color("c8a860"))
		_r(im2, 7, 14 + b, 2, 10, Color("4a4a56")))
	_sheet("npc_petitioner_a", Color("5a5244"), Color("6a4a30"), Color("2a2620"), false, func(im2, b):
		_r(im2, 5, 20 + b, 6, 3, Color("d8d0bc")))     # papers, held with both hands
	_sheet("npc_petitioner_b", Color("4a3a4e"), Color("b0aaa8"), Color("2a222c"), false, func(im2, b):
		_r(im2, 3, 18, 10, 12, Color("4a3a4e"))
		_r(im2, 4, 2 + b, 8, 3, Color("6a5a6e")))


# --- icons and map ----------------------------------------------------------

func _icons() -> void:
	var news := _img(16, 16)
	_r(news, 1, 2, 14, 12, Color("c0bcae"))
	_r(news, 2, 3, 12, 2, Color("2a2622"))
	_r(news, 2, 6, 5, 5, Color("6a665c"))
	for y in range(6, 13, 2):
		_r(news, 8, y, 6, 1, Color("6a665c"))
	_r(news, 1, 13, 14, 1, Color("8a867a"))
	_save(news, ICONS + "newspaper.png")

	var crate := _img(16, 16)
	_r(crate, 1, 4, 14, 11, Color("6a4c34"))
	for y in [4, 8, 12]:
		_r(crate, 1, y, 14, 1, Color("8a6848"))
	_r(crate, 1, 4, 2, 11, Color("4a3424"))
	_r(crate, 13, 4, 2, 11, Color("4a3424"))
	for x in [4, 7, 10]:
		_r(crate, x, 1, 2, 4, Color("5a1418"))
	_r(crate, 6, 9, 4, 3, Color("b8b4a8"))
	_save(crate, ICONS + "crate.png")

	var bottle := _img(16, 16)
	_r(bottle, 5, 6, 6, 10, Color("2a4a34"))
	_r(bottle, 7, 1, 2, 5, Color("2a4a34"))
	_r(bottle, 7, 0, 2, 2, Color("6e1218"))
	_r(bottle, 5, 9, 6, 4, Color("d0c8b0"))
	_r(bottle, 6, 10, 4, 1, Color("6e1218"))
	_r(bottle, 6, 7, 1, 2, Color("5a8a68"))
	_save(bottle, ICONS + "bottle.png")

	var card := _img(16, 16)
	_r(card, 1, 4, 14, 9, Color("e4dccb"))
	_r(card, 1, 12, 14, 1, Color("a89e84"))
	_r(card, 4, 7, 8, 1, Color("3a2a22"))
	_r(card, 5, 9, 6, 1, Color("8a7e6a"))
	_r(card, 12, 5, 2, 2, Color("6e1218"))
	_save(card, ICONS + "card.png")

	var letter := _img(16, 16)
	_r(letter, 2, 1, 12, 14, Color("d0c8b0"))
	_r(letter, 2, 8, 12, 1, Color("a89e84"))
	_r(letter, 4, 3, 4, 2, Color("4a1a1a"))
	for y in [6, 10, 12]:
		_r(letter, 4, y, 8, 1, Color("6a604e"))
	_save(letter, ICONS + "letter.png")

	var book := _img(16, 16)
	_r(book, 3, 1, 10, 14, Color("4a5a3a"))
	_r(book, 3, 1, 2, 14, Color("323e28"))
	_r(book, 12, 2, 1, 12, Color("d0c8b0"))
	_r(book, 7, 4, 4, 3, Color("d0c8b0"))
	_r(book, 10, 1, 1, 14, Color("8a2a2a"))
	_save(book, ICONS + "notebook.png")


func _map() -> void:
	var m := _img(198, 64)
	_r(m, 0, 0, 198, 64, Color("a8987c"))
	_speckle(m, 0, 0, 198, 64, Color("9c8c70"), 0.25)
	# blocks, with streets as the gaps between them
	var y := 3
	while y < 60:
		var bh := rng.randi_range(8, 13)
		var x := 3
		while x < 192:
			var bw := rng.randi_range(10, 24)
			if rng.randf() < 0.9:
				_r(m, x, y, mini(bw, 195 - x), mini(bh, 61 - y), Color("8a7a60"))
				_r(m, x, y, mini(bw, 195 - x), 1, Color("7a6a52"))
			x += bw + 2
		y += bh + 2
	_r(m, 0, 40, 198, 4, Color("b8a88a"))        # Tallow Street
	_r(m, 150, 0, 4, 64, Color("b8a88a"))
	_blob(m, 170, 16, 14, 9, Color("6e5e4a"))    # the part nobody labelled
	_blob(m, 170, 16, 12, 7, Color("a8987c"))
	for i in 3:
		_r(m, 64 + i * 66, 0, 1, 64, Color("988868"))  # folds
	for e in 2:
		_r(m, 0, e * 63, 198, 1, Color("6e5e4a"))
		_r(m, e * 197, 0, 1, 64, Color("6e5e4a"))
	_save(m, "res://assets/ui/city_map.png")


# --- the Assembly steps (last, so the art above comes out unchanged) --------

func _assembly() -> void:
	var im := _img(320, 180)
	_grad(im, 0, 0, 320, 74, Color("2c2a34"), Color("16151b"))
	# rooftops far below, past the railing on the right
	for i in 9:
		var h := rng.randi_range(8, 22)
		_r(im, 250 + i * 8, 62 - h, 8, h + 8, Color("1b1a21") if i % 2 else Color("201e27"))
		if rng.randf() < 0.5:
			_p(im, 253 + i * 8, 58 - h / 2, Color("8a7440"))
	_r(im, 284, 34, 5, 34, Color("34323c"))          # the Appointments building, edge on
	_r(im, 283, 33, 7, 2, Color("44424e"))
	# the Assembly: pale, columned, bigger than it needs to be
	_r(im, 0, 0, 246, 62, Color("4e4b52"))
	_r(im, 0, 0, 246, 6, Color("3c3a42"))
	_r(im, 0, 6, 246, 1, Color("6a6670"))
	_r(im, 246, 0, 3, 74, Color("26242b"))
	for x in range(8, 240, 29):
		_r(im, x, 7, 12, 55, Color("605d66"))
		_r(im, x, 7, 3, 55, Color("747078"))
		_r(im, x + 10, 7, 2, 55, Color("403e46"))
		_r(im, x - 2, 58, 16, 4, Color("6a6670"))
		_r(im, x + 14, 14, 13, 48, Color("2a2830"))
	_r(im, 136, 10, 48, 52, Color("1a181e"))         # its doors, shut
	_r(im, 139, 13, 20, 49, Color("3a2a26"))
	_r(im, 161, 13, 20, 49, Color("3a2a26"))
	_r(im, 157, 36, 1, 5, Color("c8a860"))
	_r(im, 162, 36, 1, 5, Color("c8a860"))
	for side in [124, 188]:                          # white hangings
		_r(im, side, 8, 8, 44, Color("c4c0b8"))
		_r(im, side + 6, 8, 2, 44, Color("98948e"))
		_r(im, side, 52, 3, 4, Color("c4c0b8"))
		_r(im, side + 5, 52, 3, 5, Color("98948e"))
	for i in 3:                                      # steps
		_r(im, 0, 62 + i * 4, 249, 1, Color("7a7680"))
		_r(im, 0, 63 + i * 4, 249, 3, Color("56535c").darkened(i * 0.08))
	# paving, wet
	_r(im, 0, 74, 320, 106, Color("3a3840"))
	for y in range(74, 180, 13):
		_r(im, 0, y, 320, 1, Color("2e2c34"))
		var off := (y / 13 % 2) * 14
		for x in range(off, 320, 28):
			_r(im, x, y, 1, 13, Color("2e2c34"))
	_speckle(im, 0, 74, 320, 106, Color("44424c"), 0.05)
	_r(im, 140, 74, 40, 50, Color("5a1a20"))         # the runner from the office
	_r(im, 142, 74, 1, 50, Color("8a6a40"))
	_r(im, 177, 74, 1, 50, Color("8a6a40"))
	for x in range(252, 320, 6):                     # railing
		_r(im, x, 58, 1, 16, Color("0f0e13"))
	_r(im, 249, 58, 71, 2, Color("0f0e13"))
	_save(im, BG + "assembly_steps.png")

	var box := _img(52, 20)
	_r(box, 1, 0, 50, 6, Color("e4e0d8"))
	_r(box, 1, 0, 50, 1, Color("f4f0e8"))
	_r(box, 2, 6, 48, 9, Color("bcb8b0"))
	_r(box, 2, 14, 48, 1, Color("8e8a84"))
	for x in [8, 23, 38]:
		_r(box, x, 9, 6, 2, Color("c8a860"))
	for x in [6, 14, 21, 30, 40]:                    # ribbons on the lid
		_r(box, x, 2, 4, 1, Color("ffffff"))
		_p(box, x + 1, 3, Color("ffffff"))
	_r(box, 8, 15, 3, 5, Color("2a2428"))
	_r(box, 41, 15, 3, 5, Color("2a2428"))
	_save(box, PROPS + "coffin.png")

	var chair := _img(18, 28)
	_r(chair, 2, 0, 14, 18, Color("3a2214"))
	_r(chair, 4, 2, 10, 14, Color("6e1a22"))
	_r(chair, 2, 0, 14, 1, Color("c8a860"))
	_r(chair, 2, 17, 14, 4, Color("8a242c"))
	_r(chair, 0, 12, 2, 10, Color("4e2e1a"))
	_r(chair, 16, 12, 2, 10, Color("4e2e1a"))
	_r(chair, 2, 21, 2, 7, Color("3a2214"))
	_r(chair, 14, 21, 2, 7, Color("3a2214"))
	_save(chair, PROPS + "president_chair.png")

	_sheet("npc_rook_reading", Color("3c4046"), Color("5e564c"), Color("22242a"), false, func(im2, b):
		_p(im2, 6, 9 + b, Color("7a6a70"))
		_p(im2, 9, 9 + b, Color("7a6a70"))
		_r(im2, 7, 13 + b, 2, 4, Color("b8b4a8"))
		_r(im2, 5, 17 + b, 6, 6, Color("e4dccb"))      # the letter
		_r(im2, 6, 19 + b, 4, 1, Color("8a7e6a"))
		_r(im2, 6, 21 + b, 3, 1, Color("8a7e6a")))
	_sheet("npc_vera", Color("5c5a58"), Color("6a5244"), Color("242226"), true, func(im2, b):
		_r(im2, 4, 4 + b, 1, 4, Color("6a5244"))       # short hair, going grey
		_r(im2, 11, 4 + b, 1, 4, Color("6a5244"))
		_p(im2, 6, 2 + b, Color("a8a09a"))
		_r(im2, 3, 19, 10, 9, Color("5c5a58"))         # long coat
		_r(im2, 7, 14 + b, 1, 14, Color("403e3e"))
		_r(im2, 9, 14 + b, 3, 3, Color("d8b030"))      # tag
		_r(im2, 2, 16 + b, 2, 1, Color("e8e4da"))      # cigarette
		_p(im2, 1, 16 + b, Color("ff7a30")))

	var card := _img(16, 16)
	_r(card, 1, 4, 14, 9, Color("16121a"))
	_r(card, 2, 5, 12, 7, Color("e4dccb"))
	_r(card, 4, 7, 8, 1, Color("3a2a22"))
	_r(card, 5, 9, 6, 1, Color("8a7e6a"))
	_save(card, ICONS + "card_black.png")


## The revolver on the desk at noon, near enough to read the grip.
func _revolver_grip() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/ui/closeups")
	var im := _img(320, 180)
	for y in 180:
		_r(im, 0, y, 320, 1, Color("1a100c").lerp(Color("0c0708"), y / 180.0))
	for y in range(8, 180, 22):                               # the desk's boards
		_r(im, 0, y, 320, 1, Color("0a0606"))
		_r(im, 0, y + 1, 320, 1, Color("22160f"))
	for y in range(6, 134):                                   # the rag
		var wob := int(3.0 * sin(y * 0.23) + 2.0 * sin(y * 0.61))
		_r(im, 40 + wob, y, 236 - wob * 2, 1, Color("3a3634") if y % 9 else Color("322e2d"))
	var gold := [Color("6a4818"), Color("a87828"), Color("d8a83c"), Color("f4d880")]
	# barrel, off the left edge
	for y in range(32, 54):
		var t := (y - 32) / 22.0
		_r(im, 0, y, 128, 1, gold[3] if t < 0.12 else gold[2] if t < 0.45 else gold[1] if t < 0.8 else gold[0])
	_r(im, 0, 58, 104, 7, gold[1])
	_r(im, 0, 58, 104, 1, gold[2])
	_r(im, 0, 64, 104, 1, gold[0])
	# frame and cylinder
	_r(im, 112, 26, 82, 52, gold[1])
	_r(im, 112, 26, 82, 3, gold[3])
	_r(im, 112, 74, 82, 4, gold[0])
	for y in range(30, 72):
		var t := absf((y - 48) / 24.0)
		_r(im, 122, y, 50, 1, gold[3] if t < 0.1 else gold[2] if t < 0.5 else gold[1] if t < 0.8 else gold[0])
	for y in [36, 50, 63]:                                    # flutes
		_r(im, 128, y, 30, 4, gold[0])
		_r(im, 128, y + 4, 30, 1, gold[3])
	_r(im, 121, 30, 1, 42, Color("3a260c"))
	_r(im, 172, 30, 1, 42, Color("3a260c"))
	# hammer
	for i in 14:
		_r(im, 184 + i, 26 - i, 9, 2, gold[2] if i % 4 else gold[1])
	# trigger guard
	for a in range(0, 181, 2):
		var at := Vector2(150, 78) + Vector2(cos(deg_to_rad(a)) * 24.0, sin(deg_to_rad(a)) * 22.0)
		_r(im, int(at.x), int(at.y), 3, 3, gold[1])
	_r(im, 152, 78, 3, 12, gold[2])
	# grip: dark wood, falling away to the right
	for y in range(40, 128):
		var t := (y - 40) / 88.0
		var x := int(182.0 + 46.0 * t + 6.0 * sin(t * PI))
		var w := int(44.0 + 8.0 * t)
		_r(im, x, y, w, 1, Color("4a2618"))
		_r(im, x, y, 3, 1, gold[1])
		_r(im, x + w - 4, y, 4, 1, gold[0])
		_r(im, x + 5, y, 4, 1, Color("6a3a24"))
		if y % 7 == 0:
			_r(im, x + 12, y, w - 22, 1, Color("402014"))
	# T. L., scratched with a nail
	var cut := Color("d8b48c")
	_r(im, 218, 76, 13, 1, cut)
	_r(im, 224, 76, 1, 15, cut)
	_p(im, 231, 75, cut)
	_p(im, 225, 91, cut)
	_p(im, 230, 90, cut)
	_r(im, 236, 77, 1, 15, cut)
	_r(im, 236, 92, 9, 1, cut)
	_p(im, 245, 91, cut)
	_p(im, 248, 92, cut)
	_save(im, "res://assets/ui/closeups/revolver_grip.png")


## Behind the oak door: one cellar, two offices, a stair between them.
func _lair() -> void:
	var im := _img(480, 180)
	for y in range(58, 180):                                  # long boards, left to right
		var row := (y - 58) / 9
		_r(im, 0, y, 480, 1, [Color("3a2c22"), Color("352820"), Color("3e3026")][row % 3])
	for row in range(0, 14):
		_r(im, 0, 58 + row * 9, 480, 1, Color("1e1510"))
		for x in range((row * 67) % 90, 480, 90):
			_r(im, x, 58 + row * 9, 1, 9, Color("1e1510"))
	# left: pale panels, everything in line
	_r(im, 0, 0, 206, 58, Color("7c7a78"))
	for x in range(8, 196, 24):
		_r(im, x, 8, 18, 40, Color("878583"))
		_r(im, x, 8, 18, 1, Color("989694"))
		_r(im, x, 47, 18, 1, Color("66645f"))
	_r(im, 0, 54, 206, 4, Color("4a4846"))
	_r(im, 60, 12, 20, 24, Color("2a2a30"))                   # the mask, framed
	_blob(im, 70, 24, 6, 8, Color("e8e4da"))
	_r(im, 66, 22, 3, 2, Color("2a2a30"))
	_r(im, 72, 22, 3, 2, Color("2a2a30"))
	# right: green paper, coming off the wall
	_r(im, 274, 0, 206, 58, Color("2e3a30"))
	for x in range(276, 480, 8):
		_r(im, x, 0, 1, 54, Color("36443a"))
	for d in [[312, 6, 10, 20], [404, 0, 14, 12], [462, 22, 9, 28]]:
		_r(im, d[0], d[1], d[2], d[3], Color("241e18"))
		_r(im, d[0], d[1] + d[3], d[2] - 3, 2, Color("44544a"))
	_r(im, 274, 54, 206, 4, Color("1c1712"))
	for i in 14:                                              # letters pinned up, none finished
		_r(im, 326 + (i * 13) % 62, 10 + (i * 17) % 34, 8, 6, Color("b8ab90") if i % 3 else Color("9c9078"))
		_r(im, 327 + (i * 13) % 62, 12 + (i * 17) % 34, 4, 1, Color("5a3a22"))
	# the stair
	_r(im, 206, 0, 68, 58, Color("14100e"))
	for i in 9:
		_r(im, 220 + i, i * 6 + 4, 40 - i * 2 + i * 2, 2, Color("4a4038").darkened(0.6 - i * 0.06))
		_r(im, 220 + i, i * 6 + 6, 40, 4, Color("2c2520").darkened(0.6 - i * 0.06))
	_r(im, 206, 0, 6, 58, Color("3a302a"))
	_r(im, 268, 0, 6, 58, Color("3a302a"))
	# four hooks, three coats, and the boots under them
	_r(im, 277, 12, 30, 2, Color("5a4432"))
	for i in 4:
		_r(im, 279 + i * 8, 14, 1, 3, Color("a08048"))
	for i in 3:
		var coat: Color = [Color("4a3a2a"), Color("2c3038"), Color("463028")][i]
		_r(im, 277 + i * 8, 17, 6, 26, coat)
		_r(im, 277 + i * 8, 17, 1, 26, coat.lightened(0.15))
		_r(im, 277 + i * 8, 51, 3, 5, Color("1a1410"))
		_r(im, 281 + i * 8, 51, 3, 5, Color("1a1410"))
	# the hatch, shut
	_r(im, 222, 104, 36, 20, Color("241812"))
	_r(im, 224, 106, 32, 16, Color("4a3424"))
	for x in range(224, 256, 8):
		_r(im, x, 106, 1, 16, Color("2e2018"))
	_r(im, 238, 112, 5, 1, Color("e0c070"))
	_r(im, 237, 113, 1, 3, Color("e0c070"))
	_r(im, 243, 113, 1, 3, Color("e0c070"))
	_r(im, 238, 116, 5, 1, Color("e0c070"))
	_r(im, 0, 0, 6, 180, Color("120e0c"))
	_r(im, 474, 0, 6, 180, Color("120e0c"))
	_r(im, 0, 172, 480, 8, Color("120e0c"))
	_save(im, BG + "lair.png")

	for kind in ["long", "short"]:
		var line := _img(352, 5)
		var a := 0 if kind == "long" else 46
		for x in range(a, 352 - a):
			if x > 156 and x < 196:                          # under the hatch
				continue
			_p(line, x, 2, Color("8a1018"))
			_p(line, x, 1 if (x / 7) % 3 else 2, Color("6a0c14"))
			if (x / 5) % 4 == 0:
				_p(line, x, 3, Color("4e080e"))
			if x % 23 == 0:                                  # beading up between the boards
				_r(line, x, 1, 2, 2, Color("c8303a"))
		_save(line, PROPS + "blood_line_%s.png" % kind)

	var hatch := _img(36, 20)
	_r(hatch, 0, 0, 36, 20, Color("241812"))
	_r(hatch, 2, 2, 32, 16, Color("0a0204"))
	for i in 3:
		_r(hatch, 6, 4 + i * 4, 24, 2, Color("4a1016").darkened(i * 0.28))
	_save(hatch, PROPS + "hatch_open.png")

	var chair := _img(18, 38)
	_r(chair, 2, 0, 14, 28, Color("d0ccc4"))
	_r(chair, 3, 1, 12, 26, Color("aeaaa4"))
	_r(chair, 2, 0, 14, 1, Color("f0ece4"))
	_r(chair, 1, 26, 16, 4, Color("d0ccc4"))
	_r(chair, 2, 30, 2, 8, Color("8a8680"))
	_r(chair, 14, 30, 2, 8, Color("8a8680"))
	_save(chair, PROPS + "tidy_chair.png")

	var tidy := _img(58, 24)
	_r(tidy, 0, 4, 58, 5, Color("c4c0b8"))
	_r(tidy, 0, 4, 58, 1, Color("ece8e0"))
	_r(tidy, 2, 9, 54, 15, Color("8c8882"))
	_r(tidy, 4, 11, 50, 10, Color("989490"))
	_r(tidy, 24, 3, 14, 3, Color("ece8e0"))                   # blotter
	_r(tidy, 41, 3, 8, 1, Color("1a1a20"))                    # one pen
	for i in 4:
		_r(tidy, 6, 4 - i, 11, 1, Color("ffffff") if i % 2 else Color("d8d4cc"))
	_save(tidy, PROPS + "tidy_desk.png")

	var screen := _img(36, 34)
	for i in 3:
		_r(screen, i * 12, i % 2, 11, 32, Color("b4afa6") if i % 2 else Color("c4c0b8"))
		_r(screen, i * 12, i % 2, 1, 32, Color("e4e0d8"))
		_r(screen, i * 12 + 10, i % 2, 1, 32, Color("7c7872"))
	_save(screen, PROPS + "folding_screen.png")

	var arm := _img(28, 28)
	_r(arm, 3, 0, 22, 18, Color("5a3a2c"))
	_r(arm, 0, 10, 6, 14, Color("6a4634"))
	_r(arm, 22, 10, 6, 14, Color("6a4634"))
	_r(arm, 5, 14, 18, 9, Color("70503c"))
	_r(arm, 4, 3, 12, 18, Color("7a3a40"))                    # blanket
	for y in range(5, 20, 4):
		_r(arm, 4, y, 12, 1, Color("a08c60"))
	_r(arm, 2, 24, 3, 4, Color("241812"))
	_r(arm, 23, 24, 3, 4, Color("241812"))
	_save(arm, PROPS + "armchair.png")

	var mess := _img(54, 26)
	_r(mess, 0, 6, 54, 5, Color("5e4028"))
	_r(mess, 0, 6, 54, 1, Color("7e5a3a"))
	_r(mess, 2, 11, 50, 15, Color("3a2618"))
	for i in 9:
		_r(mess, 3 + i * 4, 4 + (i * 5) % 4, 8, 4, Color("d0c4a4") if i % 2 else Color("b8aa8a"))
		_r(mess, 5 + i * 4, 5 + (i * 5) % 4, 4, 1, Color("6a4224"))
	_r(mess, 42, 0, 4, 8, Color("6a2c1c"))                    # medicine
	_r(mess, 42, 3, 4, 2, Color("d8d0bc"))
	_r(mess, 47, 2, 3, 6, Color("6a2c1c"))
	_r(mess, 1, 3, 3, 4, Color("3a2010"))                     # brown ink
	_save(mess, PROPS + "messy_desk.png")

	var robe := _img(34, 46)
	_r(robe, 0, 0, 34, 44, Color("3e281a"))
	_r(robe, 0, 0, 34, 2, Color("5e4028"))
	_r(robe, 3, 4, 13, 36, Color("4a3020"))
	_r(robe, 18, 4, 13, 36, Color("4a3020"))
	_r(robe, 16, 3, 2, 38, Color("120a06"))
	_p(robe, 14, 22, Color("c8a860"))
	_p(robe, 19, 22, Color("c8a860"))
	_r(robe, 2, 44, 4, 2, Color("1e120a"))
	_r(robe, 28, 44, 4, 2, Color("1e120a"))
	_save(robe, PROPS + "lair_wardrobe.png")

	# neither of them has a face to draw
	_sheet("npc_gloves", Color("141418"), Color("0c0c10"), Color("0c0c10"), false, func(im2, b):
		_r(im2, 4, 1 + b, 8, 11, Color("0a0a0e"))
		_r(im2, 5, 0, 6, 2, Color("0a0a0e"))
		_r(im2, 6, 12 + b, 4, 1, Color("c8c4bc"))
		_r(im2, 2, 21 + b, 3, 4, Color("ffffff"))
		_r(im2, 11, 21 + b, 3, 4, Color("ffffff")))
	_sheet("npc_cough", Color("4a2c30"), Color("0e0a0a"), Color("1a1412"), false, func(im2, b):
		_r(im2, 4, 3 + b, 8, 10, Color("0e0a0a"))             # from behind
		_r(im2, 2, 13 + b, 12, 13, Color("6a343a"))
		for y in range(15, 26, 4):
			_r(im2, 2, y + b, 12, 1, Color("94805a")))


## Two of the three who come to see the new Secretary.
func _callers() -> void:
	_sheet("npc_halloran", Color("4a5a48"), Color("7e3a24"), Color("2a2a22"), false, func(im2, b):
		_r(im2, 4, 1 + b, 8, 3, Color("8e4228"))
		_r(im2, 11, 4 + b, 1, 6, Color("7e3a24"))
		_r(im2, 5, 17 + b, 6, 10, Color("c8c0a8"))        # apron
		_r(im2, 5, 17 + b, 6, 1, Color("e0d8c0"))
		_r(im2, 2, 19 + b, 3, 5, Color("6a3020")))        # the ledger
	_sheet("npc_vail", Color("2c2238"), Color("c0b8a8"), Color("1a1622"), false, func(im2, b):
		_r(im2, 3, 12 + b, 10, 3, Color("8a7660"))        # fur collar
		for x in range(3, 13, 2):
			_p(im2, x, 14 + b, Color("a8947a"))
		_p(im2, 11, 22 + b, Color("e0c060"))
		_r(im2, 7, 16 + b, 1, 7, Color("c8a860")))


## From the driver's seat, on the right: a passenger, and a clock that works.
func _car_inside() -> void:
	var im := _img(320, 180)
	var disc := func(cx: int, cy: int, rx: float, ry: float, c: Color):
		for y in range(int(cy - ry), int(cy + ry) + 1):
			var w := rx * sqrt(maxf(0.0, 1.0 - pow((y - cy) / ry, 2.0)))
			_r(im, int(cx - w), y, int(w * 2.0) + 1, 1, c)
	_r(im, 0, 0, 320, 180, Color("0c0a0c"))
	for y in range(14, 98):                                   # windscreen, misted
		var lean := int((98 - y) * 0.16)
		_r(im, 14 + lean, y, 292 - lean * 2, 1, Color("1c1a28").lerp(Color("2c2838"), y / 98.0))
	for g in [[92, 34, 24, Color("4a2230")], [92, 34, 14, Color("6e2a36")], [226, 40, 22, Color("3a2c50")], [226, 40, 11, Color("5a4478")], [280, 60, 9, Color("4a3e34")]]:
		disc.call(g[0], g[1], g[2], g[2], g[3])               # neon and lamps through the wet
	for i in 40:
		var x := 36 + (i * 53) % 250
		_r(im, x, 20 + (i * 29) % 60, 1, 3 + i % 6, Color("4a465a"))
	_r(im, 158, 4, 4, 12, Color("141114"))                    # mirror
	_r(im, 138, 12, 44, 11, Color("1c181a"))
	_r(im, 140, 14, 40, 7, Color("34303e"))
	for y in range(98, 180):                                  # dashboard
		_r(im, 0, y, 320, 1, Color("2e2018").lerp(Color("120c0a"), (y - 98) / 60.0))
	_r(im, 0, 98, 320, 2, Color("4a3426"))
	disc.call(162, 118, 15, 15, Color("6a4a2c"))              # the clock
	disc.call(162, 118, 13, 13, Color("e8c47c"))
	disc.call(162, 118, 11, 11, Color("f4dca4"))
	for a in 12:
		var t := Vector2.UP.rotated(a * TAU / 12.0) * 10.0
		_p(im, 162 + int(round(t.x)), 118 + int(round(t.y)), Color("5a3a1c"))
	for i in 7:                                               # eleven minutes past four
		var h := Vector2.UP.rotated(TAU * (4.0 + 11.0 / 60.0) / 12.0) * i * 0.85
		_p(im, 162 + int(round(h.x)), 118 + int(round(h.y)), Color("2a1408"))
		_p(im, 163 + int(round(h.x)), 118 + int(round(h.y)), Color("2a1408"))
	for i in 10:
		var m := Vector2.UP.rotated(TAU * 11.0 / 60.0) * i
		_p(im, 162 + int(round(m.x)), 118 + int(round(m.y)), Color("2a1408"))
	for a in range(0, 360, 1):                                # wheel, on the right
		var w := Vector2(cos(deg_to_rad(a)) * 44.0, sin(deg_to_rad(a)) * 38.0)
		_r(im, 248 + int(w.x), 136 + int(w.y), 4, 4, Color("0a0808") if a > 180 and a < 330 else Color("060505"))
	_r(im, 208, 134, 82, 5, Color("0a0808"))
	disc.call(249, 136, 9, 8, Color("1c1614"))
	# the passenger: hat, scarf, blanket
	disc.call(66, 156, 58, 62, Color("4e262c"))
	for y in range(100, 180, 9):
		var w := 58.0 * sqrt(maxf(0.0, 1.0 - pow((y - 156) / 62.0, 2.0)))
		_r(im, int(66 - w), y, int(w * 2.0), 2, Color("8a744c"))
	for x in range(24, 112, 14):
		for y in range(108, 180):
			if im.get_pixel(x, y).is_equal_approx(Color("4e262c")):
				_p(im, x, y, Color("6a3a34"))
	disc.call(68, 70, 20, 24, Color("0c0909"))
	_r(im, 46, 76, 46, 24, Color("5a5648"))                   # scarf
	for y in range(78, 100, 4):
		_r(im, 46, y, 46, 1, Color("6e6a58"))
	_r(im, 44, 34, 48, 22, Color("16110f"))                   # hat
	_r(im, 46, 32, 44, 2, Color("241c18"))
	_r(im, 44, 50, 48, 5, Color("2e2018"))
	_r(im, 32, 55, 76, 5, Color("120e0c"))
	_r(im, 32, 55, 76, 1, Color("2a201c"))
	for i in 30:                                              # clock light on his near side
		_p(im, 91, 76 + i % 24, Color("a08c58"))
	_save(im, "res://assets/ui/closeups/car_inside.png")


## Derrick's own sheet, in a coat that cost something.
func _better_coat() -> void:
	var im := Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/characters/derrick_sheet.png"))
	im.convert(Image.FORMAT_RGBA8)
	var dye := {"2d2523": Color("1c2238"), "3e3431": Color("2c3452"), "1b1514": Color("0f1322"), "5a1c1e": Color("d8d0c0"), "b3a894": Color("ece6d8")}
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var key := c.to_html(false)
			if c.a > 0.0 and dye.has(key):
				im.set_pixel(x, y, dye[key])
	for col in 4:                                             # one brass button, from the front
		_p(im, col * 16 + 8, 19, Color("c8a860"))
	_save(im, PEOPLE + "derrick_coat_sheet.png")


## A page of the diary, filling up. Nothing on it can be read.
func _diary_pages() -> void:
	for page in 3:
		var im := _img(320, 180)
		for y in 180:
			_r(im, 0, y, 320, 1, Color("2a1a12").lerp(Color("120a08"), y / 180.0))
		_r(im, 36, 6, 250, 174, Color("0c0706"))
		_r(im, 32, 2, 250, 178, Color("d6c8a6"))
		_r(im, 32, 2, 6, 178, Color("a8987a"))
		_r(im, 38, 2, 2, 178, Color("bcac8a"))
		_r(im, 62, 2, 1, 178, Color("a04a40"))
		_r(im, 246, 2, 1, 178, Color("a04a40"))
		var filled: int = [1, 4, 8][page]
		for row in 14:
			var y := 17 + row * 10
			_r(im, 44, y, 232, 1, Color("b4a684"))
			if row >= filled:
				continue
			var x := 68
			var n := (row * 7 + 3) % 5
			for word in 2 + n % 2:                            # a name, in a clear hand
				for i in 5 + (row * 3 + word * 5) % 7:
					var h := 2 + (i * 5 + row * 3 + word) % 3
					if i == 0:
						h = 6
					_r(im, x, y - 1 - h, 1, h, Color("1c1c2c"))
					_p(im, x + 1, y - 2 - (i + row) % 2, Color("1c1c2c"))
					x += 3
				x += 6
			for t in 6:                                       # attended
				_p(im, 256 + t, y - 2 - (t - 2 if t > 2 else 2 - t), Color("8a1c1c"))
				_p(im, 256 + t, y - 3 - (t - 2 if t > 2 else 2 - t), Color("8a1c1c"))
		match page:
			0:                                                # his hand shook
				for i in 14:
					_r(im, 150 + (i * 37) % 60, 22 + (i * 11) % 9, 1 + i % 2, 1 + i % 2, Color("1c1c2c"))
			1:                                                # the soup
				for a in range(0, 360, 2):
					var at := Vector2(206, 104) + Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * 22.0
					_r(im, int(at.x), int(at.y), 2, 2, Color("b08a5a") if a % 7 else Color("9a7244"))
			2:                                                # presents
				for i in 5:
					_r(im, 210 + i % 2, 122 - i * 3, 14, 3, Color("d8b050") if i % 2 else Color("b88c34"))
					_r(im, 210 + i % 2, 124 - i * 3, 14, 1, Color("7a5a20"))
				for a in range(0, 360, 6):
					var at := Vector2(188, 116) + Vector2(cos(deg_to_rad(a)) * 7.0, sin(deg_to_rad(a)) * 5.0)
					_r(im, int(at.x), int(at.y), 2, 2, Color("f0d078"))
		_save(im, "res://assets/ui/closeups/diary_%d.png" % (page + 1))


## Asleep in the armchair with his hat down, and the marks on the floor.
func _friday() -> void:
	var sheet := _img(32, 32)
	for f in 2:
		var x := f * 16
		var b: int = f
		_r(sheet, x + 2, 15 + b, 12, 13 - b, Color("6a343a"))        # blanket
		for y in range(17, 28, 4):
			_r(sheet, x + 2, y + b, 12, 1, Color("94805a"))
		_r(sheet, x + 1, 27, 14, 3, Color("4a2c30"))
		_r(sheet, x + 4, 30, 3, 2, Color("1a1412"))
		_r(sheet, x + 9, 30, 3, 2, Color("1a1412"))
		_r(sheet, x + 4, 11 + b, 8, 4, Color("8a7a5a"))              # scarf, up
		_r(sheet, x + 4, 7 + b, 8, 4, Color("0e0a0a"))               # hat, down
		_r(sheet, x + 3, 10 + b, 10, 1, Color("0e0a0a"))
		_r(sheet, x + 12, 21, 2, 2, PALE)                            # the hand with the pen
		_r(sheet, x + 14, 18, 1, 4, Color("c8a860"))
	_save(sheet, PEOPLE + "npc_cough_asleep.png")
	var marks := _img(224, 8)
	for at in [9, 32, 101, 125, 147, 170]:
		_r(marks, at, 1, 1, 5, Color("d8d4c8"))
		_r(marks, at + 3, 3, 3, 1, Color(0.85, 0.83, 0.78, 0.55))
	for i in 9:                                                      # rubbed out
		_r(marks, 189 + i, 2 + (i * 3) % 4, 2, 1, Color(0.85, 0.83, 0.78, 0.28))
	_r(marks, 217, 0, 1, 6, Color("f0ece0"))
	_save(marks, PROPS + "chalk_marks.png")


## The Inspector's hour: a bucket, two more poses, two close-ups.
func _inspector_hour() -> void:
	var tin := [Color("4c5056"), Color("6e737a"), Color("9a9fa6"), Color("c4c8cc")]
	var red := Color("a8322c")
	var b := _img(12, 14)
	for x in range(2, 10):                                    # handle
		_p(b, x, 0 if x > 3 and x < 8 else 1, tin[2])
	_p(b, 1, 2, tin[2])
	_p(b, 10, 2, tin[2])
	_r(b, 0, 3, 12, 1, tin[3])
	for y in range(4, 14):
		var inset := int((y - 3) / 4.0)
		_r(b, inset, y, 12 - inset * 2, 1, tin[1])
		_p(b, inset + 1, y, tin[2])
		_p(b, 11 - inset, y, tin[0])
	_r(b, 0, 13, 12, 1, Color(0, 0, 0, 0))
	_r(b, 3, 13, 6, 1, tin[0])
	for at in [[2, 6], [2, 7], [2, 8], [2, 9], [3, 7], [4, 8], [5, 7], [6, 6], [6, 7], [6, 8], [6, 9], [8, 6], [9, 6], [8, 7], [9, 8], [8, 9], [9, 9]]:
		_p(b, at[0], at[1], red)
	_save(b, PROPS + "bucket.png")

	var coat := func(im2: Image, d: int):
		_r(im2, 4, 4 + d, 1, 4, Color("6a5244"))
		_r(im2, 11, 4 + d, 1, 4, Color("6a5244"))
		_p(im2, 6, 2 + d, Color("a8a09a"))
		_r(im2, 3, 19, 10, 9, Color("5c5a58"))
		_r(im2, 7, 14 + d, 1, 14, Color("403e3e"))
		_r(im2, 9, 14 + d, 3, 3, Color("d8b030"))
	_sheet("npc_vera_bucket", Color("5c5a58"), Color("6a5244"), Color("242226"), true, func(im2, d):
		coat.call(im2, d)
		_r(im2, 0, 21 + d, 6, 1, tin[3])
		_r(im2, 0, 22 + d, 6, 5, tin[1])
		_r(im2, 5, 22 + d, 1, 5, tin[0])
		_p(im2, 2, 24 + d, red)
		_p(im2, 4, 24 + d, red))
	_sheet("npc_vera_hand", Color("5c5a58"), Color("6a5244"), Color("242226"), true, func(im2, d):
		coat.call(im2, d)
		_r(im2, 2, 15 + d, 4, 4, Color("6e6c6a"))             # the near arm, held out
		_r(im2, 1, 18 + d, 4, 5, Color("6e6c6a"))
		_r(im2, 1, 23 + d, 4, 3, SKIN)
		_p(im2, 0, 24 + d, SKIN))
	_hatch_hand(tin, red, false)
	_hatch_hand(tin, red, true)
	_bullet()


## A line of discs: an arm, a cuff, a finger.
func _limb(im: Image, a: Vector2, b: Vector2, ra: float, rb: float, c: Color, lit: Color) -> void:
	var steps := int(a.distance_to(b) * 2.0) + 1
	for i in steps + 1:
		var t := float(i) / steps
		var at := a.lerp(b, t)
		var rad := lerpf(ra, rb, t)
		for y in range(int(at.y - rad), int(at.y + rad) + 1):
			var half := sqrt(maxf(0.0, rad * rad - pow(y - at.y, 2.0)))
			_r(im, int(at.x - half), y, int(half * 2.0) + 1, 1, lit if y < at.y - rad * 0.45 else c)


## Looking down: a hatch, somebody on the top step, and a hand; then two.
func _hatch_hand(tin: Array, red: Color, held: bool) -> void:
	var im := _img(320, 180)
	for y in 180:                                             # floor
		_r(im, 0, y, 320, 1, Color("2e2420") if (y / 18) % 2 else Color("2a201c"))
	for y in range(0, 180, 18):
		_r(im, 0, y, 320, 2, Color("140d0b"))
	for i in 12:
		_r(im, (i * 83) % 320, i * 18, 2, 18, Color("140d0b"))
	_r(im, 72, 0, 186, 180, Color("170f0c"))                  # frame
	_r(im, 76, 0, 178, 180, Color("4a3324"))
	_r(im, 76, 0, 178, 3, Color("6a4c34"))
	_r(im, 84, 8, 162, 172, Color("060304"))
	for i in 9:                                               # steps, going down into it
		var t := i / 8.0
		var w := 150.0 - 84.0 * t
		var top := 142.0 - 116.0 * t
		var deep := Color("3c2a22").lerp(Color("3a0a0e"), t)
		_r(im, int(165 - w / 2.0), int(top), int(w), int(14.0 - 7.0 * t), deep)
		_r(im, int(165 - w / 2.0), int(top), int(w), 1, deep.lightened(0.18))
	for y in range(8, 44):                                    # and what is at the bottom
		for x in range(132, 198):
			var near := 1.0 - Vector2((x - 165) / 33.0, (y - 8) / 36.0).length()
			_p(im, x, y, im.get_pixel(x, y).lerp(Color("a01418"), clampf(near, 0.0, 1.0) * 0.8))
	for i in 22:                                              # wet
		_r(im, 98 + (i * 37) % 132, 146 + (i * 11) % 8, 3 + i % 4, 1, Color("7a2a2c"))
	# her bucket, on the step
	for y in range(92, 128):
		var inset := int((y - 92) / 7.0)
		_r(im, 202 + inset, y, 36 - inset * 2, 1, tin[1])
		_r(im, 203 + inset, y, 4, 1, tin[2])
		_r(im, 234 - inset, y, 4, 1, tin[0])
	_r(im, 200, 90, 40, 3, tin[3])
	_r(im, 204, 92, 32, 2, Color("1a1c20"))
	for at in [[209, 102, 2, 12], [217, 102, 2, 12], [211, 103, 1, 3], [212, 104, 1, 3], [213, 106, 2, 3], [215, 104, 1, 3], [216, 103, 1, 3],
			[222, 102, 7, 2], [222, 102, 2, 6], [222, 107, 7, 2], [227, 107, 2, 7], [222, 112, 7, 2]]:
		_r(im, at[0], at[1], at[2], at[3], red)
	if not held:                                              # hers, with nothing to hold on to
		_limb(im, Vector2(206, 200), Vector2(176, 112), 27.0, 14.0, Color("5c5a58"), Color("6e6c6a"))
		_limb(im, Vector2(175, 109), Vector2(169, 95), 9.0, 9.0, SKIN_D, SKIN)
		_limb(im, Vector2(168, 92), Vector2(162, 80), 11.0, 11.0, SKIN_D, SKIN)
		for f in 4:
			var root := Vector2(153 + f * 6, 76 - f)
			var tip := root + Vector2(-9 + f * 5, -19 + absi(f - 1) * 2)
			_limb(im, root, tip, 3.6, 3.0, Color("6a4234"), Color("6a4234"))
			_limb(im, root, tip, 2.8, 2.2, SKIN_D, SKIN)
		_limb(im, Vector2(158, 88), Vector2(143, 80), 3.8, 3.0, Color("6a4234"), Color("6a4234"))
		_limb(im, Vector2(158, 87), Vector2(144, 79), 3.0, 2.2, SKIN_D, SKIN)
		_save(im, "res://assets/ui/closeups/hatch_step.png")
		return
	# his arm, from the left: a coat that cost something
	_limb(im, Vector2(-14, 18), Vector2(96, 58), 24.0, 17.0, Color("1c2238"), Color("2c3452"))
	_limb(im, Vector2(98, 59), Vector2(110, 63), 14.0, 13.0, Color("d8d0c0"), Color("f0eade"))
	_p(im, 92, 72, Color("c8a860"))
	_r(im, 88, 70, 4, 4, Color("c8a860"))
	# hers, from below: grey, and a bit too short in the sleeve
	_limb(im, Vector2(206, 200), Vector2(170, 104), 27.0, 14.0, Color("5c5a58"), Color("6e6c6a"))
	_limb(im, Vector2(169, 101), Vector2(163, 88), 9.0, 9.0, SKIN_D, SKIN)
	_limb(im, Vector2(162, 86), Vector2(152, 76), 12.0, 11.0, SKIN_D, SKIN)
	# his hand, over it
	_limb(im, Vector2(116, 66), Vector2(134, 70), 11.0, 13.0, SKIN_D, SKIN)
	for f in 4:
		var from := Vector2(138 + f * 3, 62 + f * 6)
		_limb(im, from, from + Vector2(24 - f * 2, 8), 3.6, 3.0, Color("6a4234"), Color("6a4234"))
		_limb(im, from, from + Vector2(23 - f * 2, 7), 2.8, 2.2, SKIN_D, SKIN)
	_limb(im, Vector2(150, 90), Vector2(136, 84), 3.6, 3.0, Color("6a4234"), Color("6a4234"))   # her thumb
	_limb(im, Vector2(150, 89), Vector2(137, 83), 2.6, 2.2, SKIN_D, SKIN)
	_save(im, "res://assets/ui/closeups/hatch_hand.png")


## On the desk, next to the diary, under the lamp.
func _bullet() -> void:
	var im := _img(320, 180)
	for y in 180:
		for x in 320:
			var d := Vector2(x, y).distance_to(Vector2(166, 66)) / 170.0
			_p(im, x, y, Color("5a3420").lerp(Color("120906"), clampf(d, 0.0, 1.0)))
	for y in range(12, 180, 26):
		for x in 320:
			_p(im, x, y, im.get_pixel(x, y).darkened(0.45))
	for y in range(0, 112):                                   # the corner of the diary
		var w := 104 - int(y * 0.18)
		_r(im, 0, y, w, 1, Color("cfc4a6") if y < 106 else Color("8a7c60"))
		_r(im, w, y, 3, 1, Color("3a1418"))
	for y in range(14, 100, 11):
		_r(im, 8, y, 74, 1, Color("a89a7a"))
		_r(im, 10, y - 4, 26 + (y * 7) % 30, 2, Color("5a4230"))
		_r(im, 72, y - 4, 4, 2, Color("8a2a24"))
	var gold := [Color("5e3e14"), Color("a87828"), Color("d8a83c"), Color("f4d880")]
	var edge := func(a: float) -> float:                      # not quite round any more
		return 1.0 + 0.07 * sin(a * 3.0 + 0.6) + 0.05 * sin(a * 7.0 + 1.9) + 0.03 * sin(a * 13.0)
	for y in range(30, 104):
		for x in range(126, 222):
			var sh := Vector2((x - 179) / 29.0, (y - 74) / 22.0)
			if sh.length() < edge.call(sh.angle()):
				_p(im, x, y, im.get_pixel(x, y).darkened(0.7))
	for y in range(30, 104):
		for x in range(126, 222):
			var v := Vector2((x - 170) / 28.0, (y - 66) / 21.0)
			var out: float = edge.call(v.angle())
			var d := v.length() / out
			if d >= 1.0:
				continue
			var up := -v.normalized().y                       # lamp from above
			var c: Color = gold[1]
			if d > 0.86:                                      # the rim, turned over
				c = gold[3] if up > 0.35 else gold[2] if up > -0.3 else gold[0]
			elif d > 0.74:
				c = gold[0] if up > 0.2 else gold[1]
			elif v.y < -0.25 - v.x * 0.4:
				c = gold[2]
			elif Vector2(v.x - 0.18, v.y - 0.12).length() < 0.26:  # where it was still a bullet
				c = gold[2] if v.y < 0.05 else gold[0]
			_p(im, x, y, c)
	for crack in [[Vector2(146, 58), Vector2(156, 62)], [Vector2(190, 80), Vector2(182, 74)], [Vector2(178, 48), Vector2(174, 56)]]:
		_limb(im, crack[0], crack[1], 0.8, 0.4, Color("3a260c"), Color("3a260c"))
	_r(im, 154, 52, 7, 1, Color("fff2c0"))
	_r(im, 152, 53, 3, 1, Color("fff2c0"))
	_r(im, 205, 78, 5, 2, Color("8a6a4c"))                    # a splinter of panelling
	_r(im, 209, 76, 4, 2, Color("a88460"))
	_save(im, "res://assets/ui/closeups/bullet.png")


## The clerk on his step: four more poses, a lamp, a page and two hands.
func _on_the_step() -> void:
	var lamp := _img(7, 11)
	_r(lamp, 2, 0, 3, 1, Color("6a5a3a"))
	_r(lamp, 1, 1, 5, 6, Color("f0b860"))
	_r(lamp, 2, 2, 3, 4, Color("fff0c0"))
	_r(lamp, 1, 1, 1, 6, Color("c8883c"))
	_r(lamp, 0, 7, 7, 1, Color("8a7444"))
	_r(lamp, 1, 8, 5, 2, Color("6a5a3a"))
	_r(lamp, 0, 10, 7, 1, Color("4a3e28"))
	_save(lamp, PROPS + "step_lamp.png")

	var coat := Color("3c4046")
	var hair := Color("5e564c")
	var dark := Color("22242a")
	var paper := Color("d8ccb0")
	var sit := func(im: Image, d: int, low: int):
		var top: Image = im.get_region(Rect2i(0, 0, 16, 23))
		im.fill(Color(0, 0, 0, 0))
		im.blit_rect(top, Rect2i(0, 0, 16, 23), Vector2i(0, 5))
		if low:                                               # chin on his chest
			var head: Image = im.get_region(Rect2i(4, 7, 8, 9))
			_r(im, 4, 7, 8, 9, Color(0, 0, 0, 0))
			im.blit_rect(head, Rect2i(0, 0, 8, 9), Vector2i(4, 9))
			_r(im, 6, 14, 1, 1, Color("5a4a50"))
			_r(im, 9, 14, 1, 1, Color("5a4a50"))
		else:
			_p(im, 6, 11 + d, Color("7a6a70"))
			_p(im, 9, 11 + d, Color("7a6a70"))
		_r(im, 7, 18 + d, 2, 5, Color("b8b4a8"))
		_r(im, 4, 26, 8, 3, dark)
		_r(im, 4, 29, 3, 2, Color("0d0b0b"))
		_r(im, 9, 29, 3, 2, Color("0d0b0b"))
	_sheet("npc_rook_step", coat, hair, dark, false, func(im, d):
		sit.call(im, d, 0)
		_r(im, 2, 25, 12, 1, Color("3a1418"))                 # the diary, open
		_r(im, 2, 22, 12, 3, paper)
		_r(im, 8, 22, 1, 3, Color("a8987a"))
		_r(im, 3, 23, 4, 1, Color("8a7c60"))
		_r(im, 10, 23, 3, 1, Color("8a7c60")))
	_sheet("npc_rook_still", coat, hair, dark, false, func(im, _d):
		sit.call(im, 0, 1)
		_r(im, 0, 30, 6, 1, paper)                            # it came open
		_r(im, 0, 31, 6, 1, Color("3a1418")))
	var up := func(im: Image, d: int):
		_p(im, 6, 6 + d, Color("7a6a70"))
		_p(im, 9, 6 + d, Color("7a6a70"))
		_r(im, 7, 13 + d, 2, 6, Color("b8b4a8"))
		_r(im, 11, 17 + d, 4, 6, Color("5a2228"))             # the book, under his arm
		_r(im, 14, 18 + d, 1, 5, paper)
	_sheet("npc_rook_up", coat, hair, dark, false, up)
	_sheet("npc_rook_hand", coat, hair, dark, false, func(im, d):
		up.call(im, d)
		_r(im, 2, 15 + d, 4, 4, Color("4c5058"))
		_r(im, 1, 18 + d, 4, 5, Color("4c5058"))
		_r(im, 1, 23 + d, 4, 3, SKIN)
		_p(im, 0, 24 + d, SKIN))
	_winter_page()
	_hand_to_help(false)
	_hand_to_help(true)


## The diary, a long way back. One name is better written than the rest.
func _winter_page() -> void:
	var im := _img(320, 180)
	for y in 180:
		for x in 320:                                         # lamp, from the left
			var near := clampf(1.0 - Vector2(x + 10, y - 60).length() / 300.0, 0.0, 1.0)
			_p(im, x, y, Color("0c0a10").lerp(Color("4a3420"), near))
	for y in range(4, 180):
		for x in range(28, 294):
			var near := clampf(1.0 - Vector2(x - 28, y - 60).length() / 330.0, 0.0, 1.0)
			_p(im, x, y, Color("8a7a5c").lerp(Color("e6d6ae"), near))
	_r(im, 28, 4, 5, 176, Color("7a6a4e"))
	_r(im, 294, 6, 3, 174, Color("3a1418"))
	_r(im, 58, 4, 1, 176, Color("a04a40"))
	_r(im, 256, 4, 1, 176, Color("8a4438"))
	var ink := Color("4a3626")                                # it's gone brown
	for row in 7:
		var y := 18 + row * 11 + (36 if row > 4 else 0)
		_r(im, 40, y, 246, 1, Color("a89670"))
		var x := 66
		for word in 2:
			for i in 6 + (row * 5 + word * 3) % 6:
				var h := 2 + (i * 5 + row * 3 + word) % 3
				_r(im, x, y - 1 - (6 if i == 0 else h), 1, 6 if i == 0 else h, ink)
				_p(im, x + 1, y - 2 - (i + row) % 2, ink)
				x += 3
			x += 6
		_tick(im, 264, y - 3, Color("8a2a20"))
	var glyphs := {
		"R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"], "o": ["00000", "00000", "01110", "10001", "10001", "10001", "01110"],
		"k": ["10000", "10000", "10010", "10100", "11000", "10100", "10010"], "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
		",": ["00000", "00000", "00000", "00000", "00000", "00100", "01000"], ".": ["00000", "00000", "00000", "00000", "00000", "00000", "00100"] }
	var at := 70
	for letter in "Rook, E.":
		if letter != " ":
			var rows: Array = glyphs[letter]
			for gy in 7:
				for gx in 5:
					if rows[gy][gx] == "1":
						_r(im, at + gx * 2, 74 + gy * 2, 2, 2, Color("241820"))
		at += 12 if letter not in [",", " "] else 8
	_r(im, 66, 91, 152, 1, Color("241820"))                   # ruled, twice
	_r(im, 66, 93, 152, 1, Color("5a4a40"))
	_tick(im, 262, 86, Color("a01c18"))
	_tick(im, 262, 85, Color("a01c18"))
	_save(im, "res://assets/ui/closeups/diary_winter.png")


func _tick(im: Image, x: int, y: int, c: Color) -> void:
	for t in 9:
		_r(im, x + t, y + (t if t < 3 else 5 - t), 1, 2, c)


## Somebody on his feet, reaching down to help. The same picture twice: a
## clerk at night, and somebody else in the sun.
func _hand_to_help(sun: bool) -> void:
	var im := _img(320, 180)
	if sun:
		_grad(im, 0, 0, 320, 130, Color("8cbcd8"), Color("f0e6c0"))
		for y in 130:
			for x in 200:
				var near := clampf(1.0 - Vector2(x - 34, y - 20).length() / 120.0, 0.0, 1.0)
				_p(im, x, y, im.get_pixel(x, y).lerp(Color("fffbe4"), near))
		var hub := Vector2(66, 92)                            # the wheel
		for a in range(0, 1440, 1):
			var way := Vector2.from_angle(deg_to_rad(a / 4.0))
			for r in [58.0, 59.0, 60.0, 61.0, 46.0, 47.0]:
				var q: Vector2 = hub + way * r
				_p(im, int(q.x), int(q.y), Color("5a4230"))
		for i in 12:
			var way := Vector2.from_angle(TAU * i / 12.0 + 0.1)
			_limb(im, hub, hub + way * 58.0, 1.4, 1.0, Color("5a4230"), Color("7a5c40"))
			_limb(im, hub + way * 54.0, hub + way * 68.0, 2.4, 2.0, Color("4a3626"), Color("8a6a48"))
		_limb(im, hub, hub, 6.0, 6.0, Color("3c2c20"), Color("6a5038"))
		for y in range(116, 180):                             # the bank, and it's wet
			for x in 320:
				var lip := 122 + int(4.0 * sin(x * 0.05) + 2.0 * sin(x * 0.17))
				if y > lip:
					_p(im, x, y, Color("5a7a34").lerp(Color("2e4420"), clampf((y - lip) / 40.0, 0.0, 1.0)))
		for i in 60:
			var gx := (i * 53 + (i * i) % 17) % 320
			var lip := 122 + int(4.0 * sin(gx * 0.05) + 2.0 * sin(gx * 0.17))
			_r(im, gx, lip - 2 - i % 3, 1, 5 + i % 3, Color("6e9440") if i % 3 else Color("9cbc5c"))
	else:
		_grad(im, 0, 0, 320, 180, Color("16151d"), Color("0c0b10"))
		for x in [18, 92, 286]:                               # columns
			_r(im, x, 0, 26, 180, Color("24232d"))
			_r(im, x + 3, 0, 4, 180, Color("34323e"))
			_r(im, x + 20, 0, 6, 180, Color("17161d"))
		for y in 180:
			for x in 200:                                     # the lamp on the step
				var near := clampf(1.0 - Vector2(x - 26, y - 150).length() / 170.0, 0.0, 1.0)
				_p(im, x, y, im.get_pixel(x, y).lerp(Color("c87c34"), near * near * 0.75))
	var cloth := Color("d8d2c0") if sun else Color("30343a")
	var cloth_lit := Color("fbf6e4") if sun else Color("5c5650")
	# him, from the chest up to where the picture stops
	_limb(im, Vector2(232, -30), Vector2(238, 220), 44.0, 40.0, cloth.darkened(0.12), cloth)
	for y in range(0, 128):
		if sun:                                               # braces, open collar
			_r(im, 214 + y / 14, y, 5, 1, Color("5a3c28"))
			_r(im, 252 - y / 18, y, 5, 1, Color("5a3c28"))
		else:                                                 # shirt, tie, one button
			var w := maxi(0, 16 - y / 6)
			_r(im, 232 - w / 2, y, w, 1, Color("a8a294"))
			if y < 78:
				_r(im, 230, y, 4, 1, Color("26282e"))
	if not sun:
		for y in range(0, 92):                                # lapels
			_r(im, 214 + y / 6, y, 7, 1, Color("282b31"))
			_r(im, 246 - y / 8, y, 6, 1, Color("282b31"))
		_r(im, 230, 98, 4, 4, Color("16171b"))
		_r(im, 230, 118, 4, 4, Color("16171b"))
		for y in range(76, 146):                              # the book, held against him
			_r(im, 226, y, 34, 1, Color("5a2228"))
			_r(im, 226, y, 3, 1, Color("c8bc9c"))
		_r(im, 226, 76, 34, 2, Color("7a343a"))
	var skin := SKIN if sun else PALE
	var skin_d := SKIN_D if sun else PALE_D
	var line := Color("7a4a36") if sun else Color("5a4a54")
	# the arm: down and towards you
	_limb(im, Vector2(206, 14), Vector2(186, 52), 21.0, 17.0, cloth, cloth_lit)
	if sun:                                                   # rolled, above the elbow
		_limb(im, Vector2(187, 47), Vector2(183, 55), 19.0, 18.0, Color("c2bca8"), Color("fffdf0"))
		_limb(im, Vector2(181, 60), Vector2(158, 88), 13.0, 9.0, skin_d, skin)
	else:
		_limb(im, Vector2(186, 52), Vector2(164, 80), 17.0, 14.0, cloth, cloth_lit)
		_limb(im, Vector2(162, 82), Vector2(157, 89), 11.0, 10.0, Color("8a8478"), Color("c8c0ae"))
	_limb(im, Vector2(152, 94), Vector2(142, 102), 13.0, 13.0, line, line)     # palm, open
	_limb(im, Vector2(152, 94), Vector2(142, 102), 12.0, 12.0, skin_d, skin)
	for f in 4:
		var root := Vector2(140 - f * 1.5, 94 + f * 6)
		var tip := root + Vector2(-25 + f * 3 + absi(f - 1) * 2, 2 + f * 4)
		_limb(im, root, tip, 4.2, 3.6, line, line)
		_limb(im, root, tip, 3.4, 2.8, skin_d, skin)
	_limb(im, Vector2(150, 86), Vector2(128, 80), 4.8, 3.8, line, line)       # thumb
	_limb(im, Vector2(150, 86), Vector2(129, 80), 3.9, 3.0, skin_d, skin)
	_limb(im, Vector2(148, 104), Vector2(140, 96), 0.9, 0.5, line, line)
	# and yours, on the right, with the same thing in it (clear of the choices)
	var up := Vector2(-2, -42)
	var metal := [Color("3a3e46"), Color("6e747e"), Color("a8b0ba"), Color("e8eef2")] if sun \
		else [Color("5e3e14"), Color("a87828"), Color("d8a83c"), Color("f4d880")]
	if not sun:                                               # the coat, held open
		for y in range(48, 180):
			var x := int(268.0 - pow(y - 48, 0.72) * 2.0)
			_r(im, x, y, 320 - x, 1, Color("2a1016"))
			for fold in [26, 44, 61]:
				_r(im, x + fold + (y - 48) / 9, y, 3, 1, Color("3e1820"))
			_r(im, x, y, 12, 1, Color("1c2238"))
			_r(im, x, y, 3, 1, Color("3a4468"))
			_r(im, x + 12, y, 1, 1, Color("10131f"))
	_limb(im, up + Vector2(262, 111), up + Vector2(286, 111), 4.6, 4.6, metal[0], metal[2])    # barrel
	_r(im, 260 + int(up.x), 108 + int(up.y), 24, 1, metal[3])
	_limb(im, up + Vector2(287, 113), up + Vector2(296, 113), 8.5, 8.5, metal[0], metal[1])
	for y in [109, 113, 117]:
		_r(im, 284 + int(up.x), y + int(up.y), 14, 1, metal[2])
	_limb(im, up + Vector2(298, 118), up + Vector2(304, 126), 7.0, 7.0, Color("3a1e14"), Color("6a3a24"))
	for f in 3:
		_limb(im, up + Vector2(312, 118 + f * 7), up + Vector2(295, 119 + f * 7), 4.0, 3.4, Color("6a4234"), Color("6a4234"))
		_limb(im, up + Vector2(312, 118 + f * 7), up + Vector2(296, 119 + f * 7), 3.1, 2.6, SKIN_D, SKIN)
	_limb(im, Vector2(344, 126), up + Vector2(316, 128), 18.0, 12.0, Color("4a3a2a") if sun else Color("1c2238"), Color("7a6248") if sun else Color("2c3452"))
	_save(im, "res://assets/ui/closeups/%s.png" % ("mill_hand" if sun else "rook_hand"))
