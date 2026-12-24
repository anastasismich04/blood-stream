extends "res://tools/pixel_art.gd"
## Placeholder art for everything after the office: the street outside,
## Derrick's car, the street NPCs, the road to the City, the City block
## with the motel, and the motel room.
##
## Run:  godot --headless --path . -s res://tools/generate_world_art.gd
## Overwrites the PNGs it makes. Real art can replace any of them as long
## as it keeps the same size (see README).

const STREET_DIR := "res://assets/backgrounds/"
const PROP_DIR := "res://assets/sprites/props/world/"
const CHAR_DIR := "res://assets/sprites/characters/"
const ROAD_DIR := "res://assets/backgrounds/road/"

func _init() -> void:
	rng.seed = 11
	_street()
	_street_props()
	_car()
	_npcs()
	_road()
	_city()
	_city_props()
	_motel_room()
	_motel_props()
	print("world art written")
	quit()


# --- the street outside the office (480x180) ------------------------------

func _street() -> void:
	var w := 480
	var im := _img(w, 180)
	_r(im, 0, 0, w, 62, Color("141416"))
	# alley on the far left: fire escape in the dark
	_r(im, 0, 0, 40, 62, Color("0c0c0e"))
	for y in range(8, 56, 12):
		_r(im, 6, y, 28, 1, Color("26262a"))
		_line(im, Vector2(8, y), Vector2(30, y + 12), Color("1c1c20"))
	# Derrick's building: tired brick, small windows, the office door
	_bricks(im, 40, 0, 100, 62, Color("3a2622"), Color("2a1b18"))
	for wx in [50, 72, 104, 122]:
		_r(im, wx, 8, 10, 12, Color("101216"))
		_r(im, wx, 19, 10, 1, Color("4a3a32"))
	_r(im, 104, 9, 10, 10, Color("1f1a12"))  # one curtain drawn
	_r(im, 76, 28, 22, 34, Color("1b1410"))   # door frame
	_r(im, 78, 30, 18, 32, Color("3a2a21"))
	_r(im, 80, 32, 14, 12, Color("1d2228"))   # glass with the old lettering
	_r(im, 81, 36, 12, 1, Color("6a604e"))
	_r(im, 82, 39, 9, 1, Color("6a604e"))
	_p(im, 93, 48, Color("8a7a4e"))
	_r(im, 74, 60, 26, 2, Color("2a2420"))    # step
	# Ezra's pawn shop: barred window, a crossbow in the display
	_r(im, 140, 0, 90, 62, Color("23201c"))
	_r(im, 140, 0, 90, 6, Color("1a1714"))
	_r(im, 146, 10, 78, 12, Color("2e1a14"))  # sign board (text added in scene)
	_r(im, 150, 28, 70, 28, Color("1a1610"))
	_r(im, 151, 29, 68, 26, Color("3a2e1c"))
	_line(im, Vector2(160, 44), Vector2(176, 38), Color("5a4a34"))   # crossbow
	_line(im, Vector2(166, 36), Vector2(170, 47), Color("5a4a34"))
	_r(im, 186, 40, 6, 8, Color("7a7a70"))   # silver
	_r(im, 198, 38, 12, 4, Color("4a3a2a"))  # case of stakes
	for bx in range(152, 220, 6):
		_r(im, bx, 28, 1, 28, Color("0e0d0c"))
	_r(im, 150, 56, 70, 2, Color("12100e"))
	# boarded-up storefront where the neighbours stand
	_bricks(im, 230, 0, 100, 62, Color("2c2a26"), Color("1f1d1a"))
	_r(im, 240, 22, 80, 34, Color("1a1814"))
	for i in 5:
		var by := 24 + i * 7
		_r(im, 238, by, 84, 4, Color("4a3e2e"))
		_r(im, 238, by + 3, 84, 1, Color("2e261c"))
	_line(im, Vector2(244, 30), Vector2(312, 50), Color("6a1414"))    # old graffiti
	_line(im, Vector2(244, 50), Vector2(312, 30), Color("6a1414"))
	# apartment block on the right: one lit window
	_bricks(im, 330, 0, 150, 62, Color("2a2224"), Color("1d1719"))
	for wy in [6, 26]:
		for wx in range(340, 476, 22):
			_r(im, wx, wy, 10, 14, Color("0f1014"))
			_r(im, wx, wy + 13, 10, 1, Color("3a3034"))
	_r(im, 384, 26, 10, 14, Color("5a4426"))
	_r(im, 384, 33, 10, 1, Color("3a2c18"))
	_r(im, 420, 44, 20, 18, Color("0a0a0c"))  # dark doorway
	# drainpipes and the base line of the buildings
	for px in [40, 140, 330]:
		_r(im, px, 0, 2, 62, Color("1a1a1c"))
	_r(im, 0, 60, w, 2, Color("1a1816"))
	_pavement_and_road(im, w, 62, 108)
	# puddles that catch the lamplight
	for pd in [[180, 96, 10, 3], [356, 128, 16, 4], [96, 160, 12, 3]]:
		_blob(im, pd[0], pd[1], pd[2], pd[3], Color("26282e"), 0.2)
		_blob(im, pd[0] - 2, pd[1] - 1, pd[2] * 0.4, 1, Color("3a3a40"))
	_r(im, 206, 132, 14, 6, Color("2a2a2c"))  # manhole
	_r(im, 208, 133, 10, 4, Color("222224"))
	_save(im, STREET_DIR + "street_outside_office.png")

	var door := _img(18, 32)  # the building door, open
	_r(door, 0, 0, 18, 32, Color("08070a"))
	for y in range(14, 32):
		_r(door, 2, y, 14, 1, Color("08070a").lerp(Color("241c1a"), (y - 14) / 18.0))
	_save(door, PROP_DIR + "street_door_open.png")


func _street_props() -> void:
	# street lamp 10x66, base at the bottom
	var lamp := _img(10, 66)
	_r(lamp, 4, 6, 2, 60, Color("2a2a2e"))
	_r(lamp, 3, 62, 4, 4, Color("1e1e22"))
	_r(lamp, 1, 2, 8, 4, Color("1e1e22"))
	_r(lamp, 2, 5, 6, 2, Color("c9b48a"))
	_save(lamp, PROP_DIR + "street_lamp.png")

	# the same lamp, papered with funeral notices
	var pole := lamp.duplicate()
	for i in 9:
		var ny := 30 + i * 3 + rng.randi_range(-1, 1)
		var c := Color("b8ad96") if i % 3 else Color("d0c6b0")
		_r(pole, rng.randi_range(1, 3), ny, 6, 4, c)
		_r(pole, 2, ny + 1, 4, 1, Color("1a1a1a"))  # black border line
	_save(pole, PROP_DIR + "street_lamp_notices.png")

	# newsstand 34x30: awning, papers, a little light
	var stand := _img(34, 30)
	_r(stand, 0, 0, 34, 5, Color("4a1c1c"))
	for x in range(0, 34, 4):
		_r(stand, x, 0, 2, 5, Color("5e2626"))
	_r(stand, 2, 5, 30, 25, Color("2a2620"))
	_r(stand, 4, 8, 26, 10, Color("1a1814"))
	for i in 4:
		_r(stand, 5 + i * 6, 9, 5, 8, Color("b0a690"))
		_r(stand, 6 + i * 6, 11, 3, 1, Color("2a2620"))
	_r(stand, 2, 20, 30, 10, Color("3a342a"))
	_r(stand, 2, 29, 30, 1, Color("12100e"))
	_save(stand, PROP_DIR + "newsstand.png")

	var bin := _img(10, 14)
	_r(bin, 1, 2, 8, 12, Color("2c3028"))
	_r(bin, 0, 1, 10, 2, Color("3a3e34"))
	_r(bin, 2, 0, 3, 2, Color("b0a690"))
	_save(bin, PROP_DIR + "street_bin.png")


# --- Derrick's car: old, mismatched, one headlight -------------------------

func _car_body(f: int) -> Image:
	var im := _img(60, 26)
	var body := Color("3c4a44")
	var body_d := Color("28322e")
	var door := Color("5a3a2a")  # replacement door, wrong colour
	_r(im, 2, 11, 56, 9, body)       # lower body
	_r(im, 14, 3, 28, 9, body)       # cabin
	_r(im, 16, 4, 11, 7, Color("12161a"))  # windows
	_r(im, 29, 4, 11, 7, Color("12161a"))
	_p(im, 17, 5, Color("3a4650"))
	_r(im, 14, 11, 14, 9, door)      # front door
	_r(im, 14, 11, 14, 1, door.lightened(0.15))
	_r(im, 2, 11, 56, 1, body.lightened(0.15))
	_r(im, 2, 19, 56, 1, body_d)
	_r(im, 56, 13, 3, 3, Color("d8c890"))  # the one working headlight
	_r(im, 1, 13, 2, 3, Color("7a1414"))   # tail light
	_r(im, 24, 14, 3, 1, Color("8a8a80"))  # handle
	_r(im, 40, 14, 3, 1, Color("8a8a80"))
	_blob(im, 47, 16, 3, 2, body_d, 0.3)   # dent
	_r(im, 1, 18, 4, 2, Color("6a6a64"))   # bumpers
	_r(im, 55, 18, 4, 2, Color("6a6a64"))
	_speckle(im, 2, 11, 56, 9, Color("4a3a2a"), 0.04)  # rust
	for wx in [11, 46]:  # wheels, spokes move between frames
		_blob(im, wx, 21, 4, 4, Color("111113"))
		_r(im, wx - 1, 20, 3, 3, Color("4a4a4c"))
		_p(im, wx + (1 if f == 0 else -1), 21 + (-1 if f == 0 else 1), Color("7a7a7c"))
	return im


func _car() -> void:
	_save(_car_body(0), PROP_DIR + "car_side.png")
	var sheet := _img(120, 26)
	sheet.blit_rect(_car_body(0), Rect2i(0, 0, 60, 26), Vector2i(0, 0))
	sheet.blit_rect(_car_body(1), Rect2i(0, 0, 60, 26), Vector2i(60, 0))
	_save(sheet, PROP_DIR + "car_side_drive.png")


# --- three neighbours, 2 idle frames each (16x32) -------------------------

func _npcs() -> void:
	var people := {
		"npc_corwin": [Color("4a4238"), Color("332d26"), Color("8a8478"), Color("26221e"), "cap"],
		"npc_nell": [Color("5a3a3a"), Color("3e2828"), Color("4a3226"), Color("2a2224"), "scarf"],
		"npc_wes": [Color("2e3a4a"), Color("1e2632"), Color("1a1410"), Color("1c1c22"), "hood"],
	}
	for id in people:
		var p: Array = people[id]
		var sheet := _img(32, 32)
		for f in 2:
			sheet.blit_rect(_person(p[0], p[1], p[2], p[3], p[4], f), Rect2i(0, 0, 16, 32), Vector2i(f * 16, 0))
		_save(sheet, CHAR_DIR + id + ".png")
	# a City resident seen from a distance: a dark, tall shape (2 walk frames)
	var sheet := _img(32, 32)
	for f in 2:
		var im := _img(16, 32)
		var c := Color("15141a")
		_r(im, 5, 1, 6, 7, c)
		_r(im, 4, 8, 8, 17, c)
		_r(im, 3, 10, 10, 13, Color("1b1a22"))
		_r(im, 5 + f, 25, 2, 7, c)
		_r(im, 9 - f, 25, 2, 7, c)
		_p(im, 6, 4, Color("6a5a5a"))  # the faintest glint of a face
		_p(im, 9, 4, Color("6a5a5a"))
		sheet.blit_rect(im, Rect2i(0, 0, 16, 32), Vector2i(f * 16, 0))
	_save(sheet, CHAR_DIR + "city_resident.png")


# --- the road to the City: parallax layers (320 wide, tile horizontally) --

func _road() -> void:
	# sky: almost black, a sick red low on the horizon
	var sky := _img(320, 180)
	_grad(sky, 0, 0, 320, 90, Color("06060a"), Color("140c12"))
	_grad(sky, 0, 90, 320, 30, Color("140c12"), Color("2a1216"))
	_r(sky, 0, 120, 320, 60, Color("0a0a0c"))
	for i in 40:
		_p(sky, rng.randi_range(0, 319), rng.randi_range(0, 70), Color(0.6, 0.6, 0.7, rng.randf_range(0.15, 0.5)))
	_save(sky, ROAD_DIR + "sky.png")

	# the City on the horizon: a wall of towers, too tall and too thin
	var city := _img(200, 90)
	var x := 0
	while x < 200:
		var bw := rng.randi_range(4, 12)
		var bh := rng.randi_range(25, 85)
		if x > 80 and x < 110:
			bh = 88  # one spire taller than everything
		_r(city, x, 90 - bh, bw, bh, Color("0c0a0e"))
		if rng.randf() < 0.5:
			_r(city, x + bw / 2, 90 - bh - 4, 1, 4, Color("0c0a0e"))
		x += bw + rng.randi_range(0, 2)
	_save(city, ROAD_DIR + "city_silhouette.png")

	# far hills
	var hills := _img(320, 50)
	for hx in 320:
		var h := int(22 + sin(hx * 0.03) * 8 + sin(hx * 0.071 + 1.0) * 5)
		_r(hills, hx, 50 - h, 1, h, Color("0d0c10"))
	_save(hills, ROAD_DIR + "hills.png")

	# roadside: dead trees, telegraph poles, a gas station shell, a billboard
	var mid := _img(640, 80)
	var c := Color("111014")
	for i in 8:  # dead trees
		var tx := 20 + i * 76 + rng.randi_range(-10, 10)
		var th := rng.randi_range(28, 46)
		_r(mid, tx, 80 - th, 2, th, c)
		for b in 3:
			var by := 80 - th + 4 + b * 8
			var dir := 1 if b % 2 == 0 else -1
			_line(mid, Vector2(tx, by), Vector2(tx + dir * rng.randi_range(5, 10), by - rng.randi_range(4, 8)), c)
	for px in range(40, 640, 110):  # telegraph poles, sagging wire
		_r(mid, px, 20, 2, 60, c)
		_r(mid, px - 5, 24, 12, 1, c)
		for wx in range(px, px + 110):
			var sag := int(sin(float(wx - px) / 110.0 * PI) * 6)
			_p(mid, wx, 24 + sag, Color("0e0d11"))
	# abandoned gas station
	_r(mid, 250, 52, 60, 28, c)
	_r(mid, 240, 44, 80, 5, c)
	_r(mid, 246, 49, 3, 31, c)
	_r(mid, 312, 49, 3, 31, c)
	_r(mid, 262, 60, 10, 14, Color("1a1416"))  # broken window
	# billboard, blank
	_r(mid, 470, 26, 50, 24, c)
	_r(mid, 472, 28, 46, 20, Color("1a1a1e"))
	_r(mid, 480, 50, 2, 30, c)
	_r(mid, 506, 50, 2, 30, c)
	_save(mid, ROAD_DIR + "roadside.png")

	# the road surface with its dashes
	var road := _img(320, 40)
	_r(road, 0, 0, 320, 40, Color("141416"))
	_r(road, 0, 0, 320, 2, Color("1c1c1e"))
	_speckle(road, 0, 0, 320, 40, Color("19191b"), 0.2)
	for dx in range(0, 320, 40):
		_r(road, dx, 18, 18, 2, Color("4a4638"))
	_r(road, 0, 38, 320, 2, Color("0c0c0e"))
	_save(road, ROAD_DIR + "road.png")

	# reflective posts along the verge
	var posts := _img(320, 20)
	for px in range(10, 320, 80):
		_r(posts, px, 4, 2, 16, Color("2a2a2c"))
		_r(posts, px, 5, 2, 2, Color("7a2020"))
	_save(posts, ROAD_DIR + "posts.png")


# --- the City block with the motel (480x180) ------------------------------

func _city() -> void:
	var w := 480
	var im := _img(w, 180)
	_grad(im, 0, 0, w, 70, Color("2a2830"), Color("121116"))
	# towers behind, too tall and too narrow, slit windows
	var x := 0
	while x < w:
		var bw := rng.randi_range(14, 34)
		var top := rng.randi_range(-10, 24)
		var col := Color("16151b").lerp(Color("1d1b22"), rng.randf())
		_r(im, x, maxi(0, top), bw, 70 - maxi(0, top), col)
		if rng.randf() < 0.4:  # angled roof
			for i in 6:
				_r(im, x + i, maxi(0, top - 6 + i), bw - i * 2, 1, col)
		for wy in range(maxi(2, top + 4), 66, 7):
			for wx in range(x + 3, x + bw - 2, 5):
				var lit := rng.randf()
				var wc := Color("0c0b10")
				if lit < 0.08:
					wc = Color("6a2a24")
				elif lit < 0.12:
					wc = Color("6a5a34")
				_r(im, wx, wy, 1, 4, wc)  # slits, not windows
		x += bw
	# the bridge between two towers, high up
	_r(im, 300, 22, 70, 4, Color("141318"))
	for bx in range(302, 368, 6):
		_r(im, bx, 26, 1, 3, Color("141318"))
	# a clock tower with no hands
	_r(im, 400, 0, 30, 70, Color("19181e"))
	_blob(im, 415, 24, 9, 9, Color("8a8470"))
	_blob(im, 415, 24, 7, 7, Color("b0a890"))
	for a in 12:
		var ang := a * TAU / 12.0
		_p(im, 415 + int(round(cos(ang) * 6)), 24 + int(round(sin(ang) * 6)), Color("3a3630"))
	# fog thickening towards the top: the towers vanish into it
	for y in 46:
		var a := pow(1.0 - y / 46.0, 1.6) * 0.85
		for xx in w:
			var c := im.get_pixel(xx, y)
			im.set_pixel(xx, y, c.lerp(Color("3a3842"), a))
	# street level: left a shuttered shop with a poster wall
	_r(im, 0, 34, 132, 38, Color("1e1c20"))
	_r(im, 4, 38, 60, 30, Color("2a262a"))
	for sy in range(40, 68, 3):
		_r(im, 6, sy, 56, 1, Color("1e1b1e"))  # shutter
	_r(im, 70, 36, 60, 34, Color("26232a"))   # poster wall
	_r(im, 74, 40, 20, 28, Color("8a8070"))   # the mask poster
	_r(im, 75, 41, 18, 26, Color("1c1a1e"))
	_blob(im, 84, 50, 5, 6, Color("d8d0c0"))  # mask
	_r(im, 81, 49, 2, 2, Color("1c1a1e"))
	_r(im, 86, 49, 2, 2, Color("1c1a1e"))
	_r(im, 82, 54, 5, 1, Color("6a1414"))
	_r(im, 100, 44, 26, 18, Color("6a6a74"))  # curfew notice
	_r(im, 101, 45, 24, 16, Color("b8b4a8"))
	_r(im, 101, 45, 24, 3, Color("4a1a1a"))
	# the motel: one storey, numbered doors, office in the middle
	_r(im, 140, 36, 186, 36, Color("2e2624"))
	_r(im, 136, 32, 194, 5, Color("1e1816"))
	_r(im, 140, 36, 186, 2, Color("3a302c"))
	var doors := [150, 176, 202, 266, 292]
	for i in doors.size():
		var dx: int = doors[i]
		_r(im, dx, 46, 14, 26, Color("1a1412"))
		_r(im, dx + 1, 47, 12, 25, Color("4a2e26"))
		_r(im, dx + 5, 50, 4, 3, Color("b0a080"))  # number plate
		_p(im, dx + 10, 60, Color("8a7a4e"))
		_r(im, dx + 16, 48, 6, 8, Color("12101a"))  # window
	_r(im, 229, 38, 28, 34, Color("1a1412"))   # office, lit glass doors
	for dx in [231, 243]:
		_r(im, dx, 40, 12, 31, Color("5a3c26"))
		_r(im, dx, 40, 12, 1, Color("7a5434"))
		_r(im, dx + 2, 43, 8, 20, Color("8a6a38"))
		_r(im, dx + 2, 43, 8, 5, Color("a07c44"))
		_r(im, dx + 2, 65, 8, 4, Color("4a301e"))
	_r(im, 240, 51, 1, 8, Color("5a4426"))     # the clerk, not looking up
	_r(im, 245, 51, 3, 8, Color("5a4426"))
	_r(im, 246, 49, 2, 2, Color("3a2c1c"))
	_r(im, 243, 40, 1, 31, Color("24180f"))
	_r(im, 241, 55, 1, 4, Color("d0b070"))
	_r(im, 245, 55, 1, 4, Color("d0b070"))
	_r(im, 238, 18, 2, 18, Color("1a1a1c"))    # sign pole (neon added in scene)
	# right: something official with columns, all windows dark
	_r(im, 336, 30, 144, 42, Color("24222a"))
	_r(im, 332, 26, 148, 5, Color("2e2c34"))
	for cx in range(344, 476, 18):
		_r(im, cx, 32, 6, 40, Color("34323a"))
		_r(im, cx, 32, 1, 40, Color("3e3c44"))
	# its main doors, polished, between two of the columns
	_r(im, 380, 32, 24, 40, Color("1a1820"))
	_r(im, 383, 36, 18, 36, Color("3a2024"))
	_r(im, 392, 36, 1, 36, Color("1a1014"))
	_r(im, 389, 52, 2, 3, Color("c8a860"))
	_r(im, 394, 52, 2, 3, Color("c8a860"))
	_r(im, 0, 70, w, 2, Color("141216"))
	_pavement_and_road(im, w, 72, 112)
	for x0 in range(260, 320, 8):  # crosswalk
		_r(im, x0, 118, 4, 58, Color("3a3834"))
	_save(im, STREET_DIR + "city_motel.png")

	var lobby := _img(24, 31)                  # what's behind the motel's doors
	_r(lobby, 0, 0, 24, 31, Color("8a6a38"))
	_r(lobby, 0, 0, 24, 3, Color("5a4426"))
	for kx in range(3, 21, 3):
		_r(lobby, kx, 6, 2, 3, Color("5a4426"))   # keys
		_p(lobby, kx, 7, Color("d0b070"))
	_r(lobby, 10, 11, 4, 4, Color("3a2c1c"))
	_r(lobby, 8, 15, 8, 5, Color("4a3622"))
	_r(lobby, 3, 19, 18, 7, Color("4a301e"))
	_r(lobby, 3, 19, 18, 1, Color("a07c44"))
	_r(lobby, 0, 26, 24, 5, Color("3c2c1e"))
	_save(lobby, PROP_DIR + "motel_lobby.png")

	var hall := _img(18, 34)                   # and behind the main ones
	_r(hall, 0, 0, 18, 34, Color("4c4a50"))
	_r(hall, 4, 5, 10, 21, Color("3a383e"))
	_r(hall, 6, 8, 6, 18, Color("28262c"))
	_r(hall, 0, 26, 18, 8, Color("57555a"))
	for y in 8:
		_r(hall, 7 - y / 3, 26 + y, 4 + y / 3 * 2, 1, Color("5a1a20"))
	_save(hall, PROP_DIR + "main_hall.png")


func _city_props() -> void:
	var lamp := _img(10, 66)
	_r(lamp, 4, 8, 2, 58, Color("26242c"))
	_r(lamp, 3, 62, 4, 4, Color("1c1a22"))
	_r(lamp, 0, 2, 10, 2, Color("1c1a22"))   # a curved, hooded head
	_r(lamp, 1, 4, 8, 2, Color("1c1a22"))
	_r(lamp, 3, 6, 4, 1, Color("a890b8"))    # cold violet bulb
	_save(lamp, PROP_DIR + "city_lamp.png")


# --- motel room (320x180) --------------------------------------------------

func _motel_room() -> void:
	var im := _img(320, 180)
	# carpet: old pattern, stains
	_r(im, 0, 58, 320, 122, Color("2e2a22"))
	for y in range(58, 180, 6):
		for x in range((y / 6 % 2) * 6, 320, 12):
			_r(im, x, y, 2, 2, Color("3a2622"))
	_speckle(im, 0, 58, 320, 122, Color("26221c"), 0.08)
	_blob(im, 140, 150, 10, 4, Color("241e18"), 0.3)
	_blob(im, 230, 120, 6, 3, Color("2a1a18"), 0.3)
	# wallpaper: vertical stripes, faded floral dots
	_r(im, 0, 0, 320, 56, Color("2c2a24"))
	for x in range(0, 320, 10):
		_r(im, x, 0, 3, 56, Color("312e27"))
		for y in range(6, 52, 12):
			_p(im, x + 6, y + (x / 10 % 2) * 6, Color("3a2a26"))
	_r(im, 0, 0, 320, 3, Color("1a1814"))
	_blob(im, 60, 4, 16, 6, Color("332f26"), 0.3)  # damp
	_r(im, 0, 53, 320, 5, Color("1a1612"))
	_r(im, 0, 53, 320, 1, Color("2a241c"))
	# window with blinds (neon light comes through at runtime)
	_r(im, 30, 8, 64, 38, Color("141210"))
	_r(im, 32, 10, 60, 34, Color("1c1418"))
	for y in range(11, 44, 3):
		_r(im, 32, y, 60, 2, Color("3a3430"))
	_r(im, 28, 44, 68, 3, Color("2a241e"))
	_r(im, 40, 47, 48, 6, Color("2a2a2e"))   # radiator
	for rx in range(42, 88, 4):
		_r(im, rx, 47, 2, 6, Color("3a3a40"))
	# lighthouse painting, crooked
	for i in 20:
		_r(im, 150 + i / 10, 14 + i, 24, 1, Color("1a1612"))
	_r(im, 152, 16, 20, 15, Color("3a4a5a"))
	_r(im, 152, 26, 20, 5, Color("2a3a4a"))
	_r(im, 160, 18, 3, 9, Color("c0b8a8"))
	_r(im, 160, 21, 3, 1, Color("8a2020"))
	_p(im, 161, 17, Color("e8d890"))
	# door
	_r(im, 260, 14, 28, 44, Color("1b1410"))
	_r(im, 262, 16, 24, 41, Color("4a2e26"))
	_r(im, 266, 22, 16, 1, Color("3a241e"))
	_r(im, 270, 20, 8, 3, Color("b0a080"))  # room number
	_p(im, 266, 37, Color("8a7a4e"))
	_r(im, 262, 56, 24, 2, Color("0b0806"))
	# walls framing the room
	_r(im, 0, 0, 7, 180, Color("1c1a16"))
	_r(im, 6, 0, 1, 180, Color("2e2c26"))
	_r(im, 313, 0, 7, 180, Color("1c1a16"))
	_r(im, 313, 0, 1, 180, Color("2e2c26"))
	_r(im, 0, 174, 320, 6, Color("161512"))
	_r(im, 0, 174, 320, 1, Color("2e2c26"))
	_save(im, STREET_DIR + "motel_room.png")

	var door := _img(24, 41)
	_r(door, 0, 0, 24, 41, Color("0a0808"))
	for y in range(18, 41):                    # the street, at night
		_r(door, 0, y, 24, 1, Color("0a0808").lerp(Color("2a2034"), (y - 18) / 23.0))
	_save(door, PROP_DIR + "motel_door_open.png")


func _motel_props() -> void:
	# bed 44x52 seen from above-front: headboard, pillow, blanket
	var bed := _img(44, 52)
	_r(bed, 0, 0, 44, 8, Color("3a2418"))
	_r(bed, 0, 0, 44, 1, Color("4a3020"))
	_r(bed, 2, 8, 40, 38, Color("b0a890"))
	_r(bed, 6, 10, 32, 8, Color("d0c8b0"))
	_r(bed, 2, 20, 40, 26, Color("5a2a2a"))
	for y in range(22, 46, 4):
		_r(bed, 2, y, 40, 1, Color("4a2222"))
	_r(bed, 2, 46, 40, 6, Color("3a2418"))
	_save(bed, PROP_DIR + "motel_bed.png")

	# desk 48x26 with a lamp and a blotter
	var desk := _img(48, 26)
	_r(desk, 0, 0, 48, 14, Color("4a3828"))
	_r(desk, 0, 13, 48, 1, Color("5a4632"))
	_r(desk, 0, 14, 48, 12, Color("33261a"))
	_r(desk, 30, 16, 14, 7, Color("281e14"))
	_r(desk, 36, 19, 3, 1, Color("7a6a44"))
	_r(desk, 14, 3, 18, 8, Color("2a3a2e"))   # blotter
	_r(desk, 4, 1, 7, 3, Color("8a6a3a"))     # lamp shade
	_r(desk, 7, 4, 1, 6, Color("2a2a2a"))
	_r(desk, 5, 10, 5, 2, Color("2a2a2a"))
	_save(desk, PROP_DIR + "motel_desk.png")

	var chair := _img(14, 18)
	_r(chair, 2, 0, 10, 8, Color("3a2a22"))
	_r(chair, 1, 7, 12, 6, Color("4a3428"))
	_r(chair, 2, 13, 2, 5, Color("2a1e18"))
	_r(chair, 10, 13, 2, 5, Color("2a1e18"))
	_save(chair, PROP_DIR + "motel_chair.png")

	# wardrobe 26x50
	var wd := _img(26, 50)
	_r(wd, 0, 0, 26, 50, Color("3a2a1e"))
	_r(wd, 2, 2, 10, 44, Color("4a3626"))
	_r(wd, 14, 2, 10, 44, Color("4a3626"))
	_p(wd, 11, 24, Color("8a7a4e"))
	_p(wd, 14, 24, Color("8a7a4e"))
	_r(wd, 0, 48, 26, 2, Color("1e160e"))
	_save(wd, PROP_DIR + "motel_wardrobe.png")

	# dresser with a small dead TV, 30x30
	var tv := _img(30, 30)
	_r(tv, 0, 14, 30, 16, Color("3a2a1e"))
	_r(tv, 2, 17, 26, 5, Color("4a3626"))
	_r(tv, 2, 23, 26, 5, Color("4a3626"))
	_r(tv, 5, 0, 20, 14, Color("1e1e20"))
	_r(tv, 7, 2, 14, 10, Color("262c2a"))
	_p(tv, 8, 3, Color("3a4440"))
	_r(tv, 22, 4, 2, 2, Color("3a3a3c"))
	_save(tv, PROP_DIR + "motel_tv.png")

	# nightstand with a lamp, 14x20
	var ns := _img(14, 20)
	_r(ns, 0, 8, 14, 12, Color("3a2a1e"))
	_r(ns, 2, 11, 10, 4, Color("4a3626"))
	_r(ns, 4, 0, 6, 4, Color("8a6a3a"))
	_r(ns, 6, 4, 2, 4, Color("2a2a2a"))
	_save(ns, PROP_DIR + "motel_nightstand.png")
