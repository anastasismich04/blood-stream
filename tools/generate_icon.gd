extends "res://tools/pixel_art.gd"
## The game's icon: the apple, running. Drawn twice, at 32 pixels and
## (simpler) at 16, so it stays sharp at every size Windows asks for.
##   godot --headless --path . -s res://tools/generate_icon.gd

const DIR := "res://assets/ui/app/"
const OUTLINE := Color("160406")
const REDS: Array[Color] = [Color("5a0a10"), Color("8c1018"), Color("b01c26"), Color("d04048")]
const LEAF := Color("4a7a38")
const LEAF_D := Color("2a4a24")
const STEM := Color("6a4426")


func _initialize() -> void:
	var big := _big()
	var small := _small()
	_scaled(big, 256).save_png(DIR + "icon.png")
	_ico([_scaled(small, 16), _soft(big, 24), _scaled(big, 32), _scaled(small, 48),
			_scaled(big, 64), _scaled(big, 128), _scaled(big, 256)], DIR + "icon.ico")
	quit()


func _big() -> Image:
	var im := _img(32, 32)
	_apple(im, [[11.0, 13.5, 7.6], [20.0, 13.5, 7.6], [15.5, 16.5, 8.6]], Vector2(9.5, 10.0), 17.0)
	# it runs: x, width, where it ends
	for d in [[7, 2, 25], [11, 2, 22], [14, 3, 29], [19, 2, 24], [22, 2, 27]]:
		_r(im, d[0], 17, d[1], d[2] - 17, REDS[1])
		_r(im, d[0] + d[1] - 1, 20, 1, d[2] - 20, REDS[0])
		if d[2] > 24:
			_r(im, d[0], d[2] - 2, 1, 1, REDS[3])
	_r(im, 14, 5, 3, 3, Color(0, 0, 0, 0))     # the dip at the top
	_r(im, 13, 6, 5, 1, Color(0, 0, 0, 0))
	_r(im, 14, 8, 3, 1, REDS[0])
	_r(im, 15, 3, 2, 6, STEM)
	_r(im, 16, 2, 2, 2, STEM)
	for y in 4:
		_r(im, 18 + [1, 0, 0, 1][y], 2 + y, [5, 7, 6, 3][y], 1, LEAF if y < 2 else LEAF_D)
	_r(im, 8, 10, 2, 3, Color("f08a88"))       # shine
	_r(im, 9, 9, 2, 1, Color("f08a88"))
	_outline(im)
	return im


func _small() -> Image:
	var im := _img(16, 16)
	_apple(im, [[5.0, 6.8, 3.7], [10.0, 6.8, 3.7], [7.5, 8.0, 4.3]], Vector2(4.5, 5.0), 9.0)
	for d in [[4, 1, 13], [7, 2, 15], [11, 1, 13]]:
		_r(im, d[0], 9, d[1], d[2] - 9, REDS[1])
	_r(im, 6, 2, 4, 2, Color(0, 0, 0, 0))
	_r(im, 7, 4, 2, 1, REDS[0])
	_r(im, 7, 1, 1, 4, STEM)
	_r(im, 8, 1, 3, 1, LEAF)
	_r(im, 9, 2, 2, 1, LEAF_D)
	_r(im, 4, 5, 1, 2, Color("f08a88"))
	_outline(im)
	return im


## Overlapping circles, lit from `light`.
func _apple(im: Image, circles: Array, light: Vector2, reach: float) -> void:
	for y in im.get_height():
		for x in im.get_width():
			for c in circles:
				if Vector2(x - c[0], y - c[1]).length() <= c[2]:
					var far := Vector2(x, y).distance_to(light) / reach
					_p(im, x, y, REDS[3 if far < 0.2 else 2 if far < 0.48 else 1 if far < 0.85 else 0])
					break


func _outline(im: Image) -> void:
	var was: Image = im.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			if was.get_pixel(x, y).a > 0.0:
				continue
			for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var at := Vector2i(x, y) + n
				if Rect2i(Vector2i.ZERO, im.get_size()).has_point(at) and was.get_pixelv(at).a > 0.0:
					im.set_pixel(x, y, OUTLINE)
					break


func _scaled(im: Image, size: int) -> Image:
	var out: Image = im.duplicate()
	out.resize(size, size, Image.INTERPOLATE_NEAREST)
	return out


## For the one size neither drawing divides into.
func _soft(im: Image, size: int) -> Image:
	var out := _scaled(im, size * 8)
	out.resize(size, size, Image.INTERPOLATE_LANCZOS)
	return out


## Windows' own icon file: a list of sizes, then the pictures. Only the
## biggest may be a PNG if every program is to read it.
func _ico(images: Array[Image], path: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_16(0)
	f.store_16(1)
	f.store_16(images.size())
	var at := 6 + 16 * images.size()
	var pictures: Array[PackedByteArray] = []
	for im in images:
		var data := im.save_png_to_buffer() if im.get_width() == 256 else _bitmap(im)
		pictures.append(data)
		f.store_8(im.get_width() % 256)        # 0 means 256
		f.store_8(im.get_height() % 256)
		f.store_16(0)
		f.store_16(1)
		f.store_16(32)
		f.store_32(data.size())
		f.store_32(at)
		at += data.size()
	for data in pictures:
		f.store_buffer(data)


## Header, pixels from the bottom row up, then an empty mask.
func _bitmap(im: Image) -> PackedByteArray:
	var w := im.get_width()
	var h := im.get_height()
	var b := StreamPeerBuffer.new()
	b.put_u32(40)
	b.put_32(w)
	b.put_32(h * 2)
	b.put_u16(1)
	b.put_u16(32)
	for i in 6:
		b.put_u32(0)
	for y in range(h - 1, -1, -1):
		for x in w:
			var c := im.get_pixel(x, y)
			for v: int in [c.b8, c.g8, c.r8, c.a8]:
				b.put_u8(v)
	for i in ceili(w / 32.0) * h:
		b.put_u32(0)
	return b.data_array
