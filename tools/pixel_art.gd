extends SceneTree
## Drawing helpers shared by the placeholder art generators in tools/.

var rng := RandomNumberGenerator.new()

# Derrick's palette, reused so people share a look.
const SKIN := Color("c29a83")
const SKIN_D := Color("9c7666")
const EYE := Color("1a0e0e")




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
	if im.save_png(ProjectSettings.globalize_path(path)) != OK:
		push_error("could not save %s" % path)


## Vertical blend between two colours, one row at a time.
func _grad(im: Image, x: int, y: int, w: int, h: int, top: Color, bottom: Color) -> void:
	for i in h:
		_r(im, x, y + i, w, 1, top.lerp(bottom, float(i) / maxf(1.0, h - 1)))


## Brick wall with mortar lines and a few broken bricks.
func _bricks(im: Image, x: int, y: int, w: int, h: int, base: Color, mortar: Color) -> void:
	_r(im, x, y, w, h, base)
	for yy in range(y, y + h, 4):
		_r(im, x, yy, w, 1, mortar)
		var off := ((yy - y) / 4 % 2) * 4
		for xx in range(x + off, x + w, 8):
			_r(im, xx, yy, 1, 4, mortar)
	_speckle(im, x, y, w, h, base.darkened(0.25), 0.06)
	_speckle(im, x, y, w, h, base.lightened(0.12), 0.02)


## Sidewalk slabs, curb and asphalt road below, shared by both streets.
func _pavement_and_road(im: Image, w: int, walk_y: int, curb_y: int) -> void:
	_r(im, 0, walk_y, w, curb_y - walk_y, Color("34302c"))
	for x in range(0, w, 24):
		_r(im, x, walk_y, 1, curb_y - walk_y, Color("292623"))
	for yy in range(walk_y, curb_y, 16):
		_r(im, 0, yy, w, 1, Color("292623"))
	_speckle(im, 0, walk_y, w, curb_y - walk_y, Color("2c2925"), 0.12)
	_speckle(im, 0, walk_y, w, curb_y - walk_y, Color("3d3833"), 0.04)
	for i in 6:  # cracks
		var cx := rng.randi_range(10, w - 10)
		var cy := rng.randi_range(walk_y + 4, curb_y - 6)
		_line(im, Vector2(cx, cy), Vector2(cx + rng.randi_range(-8, 8), cy + rng.randi_range(3, 8)), Color("221f1c"))
	_r(im, 0, curb_y, w, 3, Color("4a4540"))
	_r(im, 0, curb_y + 2, w, 1, Color("1e1c1a"))
	_r(im, 0, curb_y + 3, w, 180 - curb_y - 3, Color("1d1c1e"))
	_speckle(im, 0, curb_y + 3, w, 180 - curb_y, Color("232224"), 0.15)
	_speckle(im, 0, curb_y + 3, w, 180 - curb_y, Color("161517"), 0.08)
	for x in range(8, w, 32):  # lane dashes, faded
		_r(im, x, 150, 14, 2, Color("5a5546"))
		_speckle(im, x, 150, 14, 2, Color("1d1c1e"), 0.3)


func _person(coat: Color, coat_d: Color, hair: Color, pants: Color, extra: String, f: int) -> Image:
	var im := _img(16, 32)
	var b := 1 if f == 1 else 0  # breathing: shoulders drop a pixel
	_r(im, 5, 25, 2, 5, pants)
	_r(im, 9, 25, 2, 5, pants)
	_r(im, 4, 30, 3, 2, Color("0d0b0b"))
	_r(im, 9, 30, 3, 2, Color("0d0b0b"))
	_r(im, 4, 13 + b, 8, 12 - b, coat)
	_r(im, 3, 21, 10, 4, coat)
	_r(im, 4, 13 + b, 1, 11, coat_d)
	_r(im, 11, 13 + b, 1, 11, coat_d)
	_r(im, 2, 14 + b, 2, 8, coat_d)
	_r(im, 12, 14 + b, 2, 8, coat_d)
	_r(im, 2, 22 + b, 2, 2, SKIN)
	_r(im, 12, 22 + b, 2, 2, SKIN)
	_r(im, 7, 10 + b, 2, 3, SKIN_D)
	_r(im, 5, 4 + b, 6, 6, SKIN)
	_r(im, 5, 2 + b, 6, 3, hair)
	_p(im, 6, 7 + b, EYE)
	_p(im, 9, 7 + b, EYE)
	match extra:
		"cap":      # Corwin: flat cap, grey stubble
			_r(im, 4, 2 + b, 8, 2, Color("3a3530"))
			_r(im, 4, 4 + b, 9, 1, Color("2a2622"))
			_r(im, 6, 9 + b, 4, 1, Color("8a8478"))
		"scarf":    # Nell: headscarf, shopping bag
			_r(im, 4, 2 + b, 8, 4, Color("6a4a5a"))
			_r(im, 4, 6 + b, 1, 4, Color("6a4a5a"))
			_r(im, 11, 6 + b, 1, 4, Color("6a4a5a"))
			_r(im, 12, 22 + b, 3, 5, Color("8a7a5a"))
			_r(im, 13, 21 + b, 1, 1, Color("8a7a5a"))
		"hood":     # Toby: hood down, hands in pockets
			_r(im, 4, 11 + b, 8, 2, coat_d)
			_r(im, 2, 22 + b, 2, 2, coat_d)
			_r(im, 12, 22 + b, 2, 2, coat_d)
			_p(im, 10, 2 + b, hair)
			_p(im, 5, 3 + b, hair)
	return im
