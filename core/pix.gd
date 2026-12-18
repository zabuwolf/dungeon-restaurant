class_name Pix extends RefCounted
## Vẽ pixel art bằng code: nhân vật, quái, boss, phòng, biểu tượng. Kết quả được nhớ lại theo khoá.
const VI := Color("1d1220")        # màu viền
static var _c := {}
var im: Image
var w: int
var h: int

func _init(ww: int, hh: int) -> void:
	w = ww
	h = hh
	im = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)

func p(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < w and y < h: im.set_pixel(x, y, c)
func r(x: int, y: int, a: int, b: int, c: Color) -> void:
	im.fill_rect(Rect2i(x, y, a, b), c)
## Khối chữ nhật có cạnh sáng phía trên, cạnh tối phía dưới và bên phải.
func k(x: int, y: int, a: int, b: int, c: Color) -> void:
	r(x, y, a, b, c)
	r(x, y, a, 1, c.lightened(.22))
	r(x, y + b - 1, a, 1, c.darkened(.28))
	if a > 2: r(x + a - 1, y, 1, b, c.darkened(.2))
func e(cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var u := (x - cx) / rx
			var v := (y - cy) / ry
			if u * u + v * v > 1.0: continue
			var s := -u * .5 - v * .8
			p(x, y, c.lightened(.22) if s > .5 else (c.darkened(.26) if s < -.45 else c))
func l(x0: int, y0: int, x1: int, y1: int, c: Color, d := 1) -> void:
	var n := maxi(maxi(absi(x1 - x0), absi(y1 - y0)), 1)
	for i in n + 1: r(roundi(lerpf(x0, x1, i / float(n))), roundi(lerpf(y0, y1, i / float(n))), d, d, c)
## Tam giác cân, đỉnh ở (cx, y), đáy rộng a, cao b.
func tg(cx: int, y: int, a: int, b: int, c: Color, up := true) -> void:
	for i in b:
		var q := int(a * (i + 1) / float(b) / 2)
		var yy := y + (i if up else b - 1 - i)
		r(cx - q, yy, q * 2 + 1, 1, c.lightened(.1) if i < b / 3 else c)
func vien(c := VI) -> Pix:
	var g := im.duplicate() as Image
	for y in h:
		for x in w:
			if g.get_pixel(x, y).a > .1: continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and g.get_pixelv(q).a > .6:
					im.set_pixel(x, y, c)
					break
	return self
func tex() -> ImageTexture: return ImageTexture.create_from_image(im)
func dan(o: Pix, x: int, y: int) -> void: im.blend_rect(o.im, Rect2i(0, 0, o.w, o.h), Vector2i(x, y))

# ───────────────────────── Nhân vật ─────────────────────────
const DA := {"human": ["f0c29b", "d99f73", "a8714c", "7a4b32"], "elf": ["f7d9bd", "ecc6a0"], "dwarf": ["eab08a", "d0936b"], "halfling": ["f2c79c", "cf9a6c"], "orc": ["7fa05a", "678a4b"], "darkelf": ["8d7aa8", "75648f"], "beastkin": ["e3b184", "c98f62"]}
const TOC_MAU := ["3b2a22", "6b4226", "a5602c", "d9a441", "e8dcc0", "8a2f2a", "2d2f3f", "b9b3ad", "4b6b7d", "7d4a78"]

## ng: {toc, lop, hat, hang}; lam = đang làm việc (tạp dề, không vũ khí). Trả về 5 khung: đứng, thở, bước 1, bước 2, đánh.
static func nguoi(ng: Dictionary, lam := false) -> Array:
	var kh := "ng|%s|%s|%d|%d|%s" % [ng.toc, ng.lop, ng.hat, ng.get("hang", 0), lam]
	if not _c.has(kh):
		var a := []
		for i in 5: a.append(_nguoi(ng, lam, i).vien().tex())
		_c[kh] = a
	return _c[kh]

static func _nguoi(ng: Dictionary, lam: bool, f: int) -> Pix:
	var o := Pix.new(32, 34)
	var hat: int = ng.hat
	var toc: String = ng.toc
	var lop: String = ng.lop
	var ds: Array = DA[toc]
	var da := Color(ds[hat % ds.size()])
	var mt := Color(TOC_MAU[(hat / 7) % TOC_MAU.size()])
	var kieu := (hat / 3) % 4
	var ao: Color = {"warrior": Color("a8433a"), "magician": Color("5750b8"), "thief": Color("44684f"), "hunter": Color("8b6a35"), "commoner": [Color("8c7a5c"), Color("6f7f8c"), Color("93614a")][hat % 3], "merchant": Color("b0762c"), "noble": Color("8a2f6b"), "legend": Color("c9a23a")}.get(lop, Color.GRAY)
	ao = ao.lerp(Color.from_hsv((hat % 100) / 100.0, .5, .7), .12)
	var lun := 5 if toc in ["dwarf", "halfling"] else 0
	var nh := -1 if f in [2, 3] else (1 if f == 1 else 0)         # nhún
	var dy := lun + nh
	# chân
	var ch := ao.darkened(.45)
	var giay := Color("4a3026")
	var b1: int = {2: -3, 3: 2, 4: -3}.get(f, -2)
	var b2: int = {2: 3, 3: -1, 4: 4}.get(f, 2)
	for q in [[b1, 0 if f != 3 else 0], [b2, 0]]:
		r_(o, 13 + q[0], 25, 3, 5, ch)
		r_(o, 13 + q[0], 29, 4, 3, giay)
	# áo choàng
	if lop in ["legend", "noble"] or ng.get("hang", 0) >= 3: o.k(8, 18 + dy, 4, 10 - lun, Color("7d2238") if lop != "noble" else Color("e7d7b0"))
	# thân
	var rong := 12 if toc in ["orc", "dwarf"] else 10
	var x0 := 15 - rong / 2
	o.k(x0, 17 + dy, rong, 10 - lun - nh, ao)
	if lop == "magician" or lop == "noble": o.k(x0 - 1, 22 + dy, rong + 2, 8 - lun, ao.darkened(.08))
	o.r(x0, 23 + dy, rong, 1, Color("3c2720"))
	o.p(15, 23 + dy, Color("f2c46d"))
	if lop == "warrior":
		o.k(x0 + 1, 17 + dy, rong - 2, 5, Color("a9b0ba"))
		o.k(x0 - 2, 16 + dy, 4, 4, Color("c2c8d0"))
		o.k(x0 + rong - 2, 16 + dy, 4, 4, Color("c2c8d0"))
	elif lop == "hunter": o.l(x0, 17 + dy, x0 + rong - 2, 23 + dy, Color("4a3026"), 1)
	elif lop == "merchant": o.r(14, 18 + dy, 2, 7, Color("f2d58a"))
	if lam:
		o.k(x0 + 2, 19 + dy, rong - 3, 9 - lun, Color("efe6d2"))
		o.r(x0 + 3, 17 + dy, 1, 2, Color("efe6d2"))
		o.r(x0 + rong - 3, 17 + dy, 1, 2, Color("efe6d2"))
	# đầu
	var hy := 5 + dy
	if toc in ["elf", "darkelf"]:
		o.l(7, hy + 4, 9, hy + 7, da, 2)
	o.k(9, hy + 1, 13, 12, da)
	o.p(9, hy + 1, Color(0, 0, 0, 0))
	o.p(21, hy + 1, Color(0, 0, 0, 0))
	o.p(9, hy + 12, Color(0, 0, 0, 0))
	o.p(21, hy + 12, Color(0, 0, 0, 0))
	# mắt, miệng
	for x in [14, 19]:
		o.r(x, hy + 6, 2, 3, Color("2a1a26"))
		o.p(x, hy + 6, Color.WHITE)
	o.p(13, hy + 10, da.lerp(Color("e0675a"), .45))
	o.p(21, hy + 10, da.lerp(Color("e0675a"), .45))
	o.r(17, hy + 10, 2, 1, da.darkened(.4))
	if toc == "orc":
		o.p(15, hy + 10, Color.WHITE)
		o.p(19, hy + 10, Color.WHITE)
	# tóc
	o.k(9, hy - 1, 13, 4, mt)
	o.r(8, hy + 1, 3, 7 if kieu != 1 else 4, mt)
	o.r(10, hy + 3, 3, 2, mt)
	if kieu == 0: o.r(16, hy + 3, 4, 1, mt)
	elif kieu == 2:
		o.r(7, hy + 4, 3, 12, mt.darkened(.1))
		o.r(19, hy + 2, 3, 2, mt)
	elif kieu == 3:
		for x in [10, 14, 18]: o.tg(x, hy - 4, 4, 4, mt)
	if toc == "dwarf":
		o.k(12, hy + 9, 10, 6, mt.lightened(.06))
		o.r(16, hy + 10, 3, 1, Color("5d2f2a"))
	if toc == "beastkin":
		for x in [10, 19]:
			o.tg(x, hy - 5, 4, 5, mt)
			o.p(x, hy - 2, Color("f0a89a"))
		o.l(6, 26, 3, 20 + (f % 2), mt, 2)
	# mũ theo nghề
	if lop == "magician" and not lam:
		var m := ao.darkened(.1)
		o.k(6, hy, 19, 2, m)
		o.tg(15, hy - 8, 13, 9, m)
		o.r(10, hy - 1, 11, 1, Color("f2c46d"))
	elif lop == "thief" and not lam:
		o.k(8, hy - 2, 15, 4, ao.darkened(.2))
		o.r(7, hy, 3, 13, ao.darkened(.25))
	elif lop == "hunter":
		o.k(8, hy - 1, 15, 3, ao.darkened(.15))
		o.l(10, hy - 2, 6, hy - 6, Color("d2553f"), 2)
	elif lop == "warrior" and not lam:
		o.k(9, hy - 1, 13, 3, Color("a9b0ba"))
		o.r(14, hy - 3, 3, 2, Color("d2553f"))
	elif lop == "merchant":
		o.k(8, hy - 2, 15, 4, Color("7d2f3a"))
		o.r(8, hy + 1, 15, 1, Color("f2c46d"))
	elif lop in ["noble", "legend"]:
		o.r(10, hy - 1, 11, 2, Color("f2c46d"))
		for x in [10, 15, 20]: o.r(x, hy - 3, 1, 2, Color("f2c46d"))
	elif lam:
		o.k(10, hy - 4, 11, 4, Color("f6f0e2"))
		o.k(9, hy - 1, 13, 2, Color("e0d6c2"))
	# tay và đồ cầm
	var ty := 19 + dy
	var tx := x0 + rong - 2
	o.k(x0 - 1, ty, 3, 6, ao.darkened(.15))
	o.r(x0 - 1, ty + 6, 3, 2, da)
	if f == 4 and not lam:
		o.k(tx, ty, 6, 3, ao.darkened(.1))
		o.r(tx + 6, ty, 2, 3, da)
		_vk(o, lop, tx + 7, ty + 1, true)
	else:
		o.k(tx, ty, 3, 6, ao.darkened(.1))
		o.r(tx, ty + 6, 3, 2, da)
		if not lam: _vk(o, lop, tx + 2, ty + 6, false)
	return o

static func r_(o: Pix, x: int, y: int, a: int, b: int, c: Color) -> void: o.k(x, y, a, b, c)

static func _vk(o: Pix, lop: String, x: int, y: int, danh: bool) -> void:
	match lop:
		"warrior", "legend":
			if danh: o.k(x, y, 9, 2, Color("dfe6ee"))
			else: o.k(x, y - 11, 2, 11, Color("dfe6ee"))
			o.r(x - 1, y, 4, 1, Color("f2c46d"))
		"magician":
			if danh:
				o.l(x, y + 8, x + 3, y - 8, Color("7a4a28"), 2)
				o.e(x + 4, y - 9, 3, 3, Color("8fd8ff"))
			else:
				o.r(x, y - 13, 2, 20, Color("7a4a28"))
				o.e(x + .5, y - 15, 2.5, 2.5, Color("8f7bff"))
		"thief":
			if danh: o.k(x, y, 6, 2, Color("dfe6ee"))
			else: o.k(x, y, 2, 5, Color("dfe6ee"))
		"hunter":
			for q in [[0, -8], [2, -6], [3, -3], [3, 0], [2, 3], [0, 5]]: o.r(x + q[0] - 1, y + q[1], 2, 3, Color("8a5a2c"))
			if danh: o.l(x - 5, y, x + 5, y, Color("efe6d2"))

## Diện mạo khách theo loại.
static func khach(loai: String, hat: int) -> Dictionary:
	var t: Array = ["human", "human", "elf", "dwarf", "halfling", "beastkin", "darkelf", "orc"]
	var lop: String = {"commoner": "commoner", "adventurer": ["thief", "hunter", "warrior"][hat % 3], "merchant": "merchant", "knight": "warrior", "mage": "magician", "noble": "noble", "legend": "legend"}.get(loai, "commoner")
	return {"toc": "human" if loai in ["noble", "knight"] else t[(hat / 5) % t.size()], "lop": lop, "hat": hat, "hang": 4 if loai == "legend" else 0}

# ───────────────────────── Quái ─────────────────────────
static func quai(q: String) -> Array:
	var kh := "quai|" + q
	if not _c.has(kh):
		var a := []
		for i in 5: a.append(_quai(q, i).vien().tex())
		_c[kh] = a
	return _c[kh]

static func _mat(o: Pix, x: int, y: int, c: Color, cach := 4) -> void:
	for i in 2: o.r(x + i * cach, y, 2, 2, c)

static func _quai(q: String, f: int) -> Pix:
	var o := Pix.new(40, 38)
	var nh := [0, 1, -1, 0, 0][f] as int
	var v := [0, 0, 2, -2, 3][f] as int
	var dg := 4 if f == 4 else 0
	match q:
		"goblin":
			var c := Color("6fa048")
			for s in [-1, 1]: o.k(18 + s * 3 + s * v, 30, 3, 5, Color("5a3c28"))
			o.k(14, 21 + nh, 11, 10, Color("7a5233"))
			o.l(6, 12 + nh, 13, 17 + nh, c, 3)
			o.l(33, 12 + nh, 26, 17 + nh, c, 3)
			o.e(19.5, 16 + nh, 8, 7, c)
			_mat(o, 18, 14 + nh, Color("ffe04d"), 5)
			o.r(18, 20 + nh, 6, 1, Color("2a1a26"))
			o.p(19, 21 + nh, Color.WHITE)
			o.k(24 + dg, 22 + nh, 4, 3, c)
			if dg: o.k(31, 22, 8, 2, Color("cfd5dc"))
			else: o.k(28, 13 + nh, 3, 11, Color("8a5a2c"))
		"skeleton":
			var c := Color("e6dfca")
			for s in [-1, 1]: o.r(18 + s * 3 + s * v, 27, 2, 8, c)
			o.r(18, 17 + nh, 3, 11, c)
			for y in [19, 22, 25]: o.r(14, y + nh, 11, 1, c)
			o.k(13, 5 + nh, 13, 10, c)
			o.r(16, 14 + nh, 8, 3, c)
			for x in [17, 22]: o.r(x, 8 + nh, 3, 4, Color("3a1f2e"))
			o.p(18, 9 + nh, Color("ff6a4d"))
			o.p(23, 9 + nh, Color("ff6a4d"))
			o.l(24, 19 + nh, 28 + dg, 22, c, 2)
			if dg: o.k(31, 20, 8, 2, Color("9fa8b0"))
			else: o.k(29, 9 + nh, 2, 14, Color("9fa8b0"))
			o.e(11, 23 + nh, 4, 6, Color("7d5a3a"))
		"slime", "slime_s":
			var c := Color("5fc98f")
			var a := 13.0 + (2 if f in [1, 3] else 0) + dg * .5
			var b := 11.0 - (2 if f in [1, 3] else 0)
			if q == "slime_s":
				a *= .62
				b *= .62
			o.e(19.5 + dg, 35 - b, a, b, c)
			o.r(int(19 - a), 33, int(a * 2), 2, c.darkened(.2))
			_mat(o, 18 + dg, int(33 - b), VI, 5)
			o.e(13 + dg, 33 - b * 1.4, 2, 1.5, Color("c9ffe2"))
		"orc":
			var c := Color("6b8f4c")
			for s in [-1, 1]: o.k(18 + s * 5 + s * v, 28, 5, 7, Color("4a3026"))
			o.k(10, 15 + nh, 20, 15, c)
			o.k(11, 22 + nh, 18, 8, Color("5b4034"))
			o.k(8, 13 + nh, 7, 6, Color("8f959c"))
			o.k(26, 13 + nh, 7, 6, Color("8f959c"))
			o.k(14, 3 + nh, 14, 12, c)
			_mat(o, 18, 7 + nh, Color("ff4d3a"), 6)
			o.r(18, 12 + nh, 8, 1, VI)
			o.r(18, 10 + nh, 1, 3, Color.WHITE)
			o.r(25, 10 + nh, 1, 3, Color.WHITE)
			o.k(29 + dg / 2, 18 + nh, 5, 6, c)
			if dg:
				o.k(32, 19, 7, 2, Color("7a4a28"))
				o.k(34, 13, 5, 12, Color("cfd5dc"))
			else:
				o.k(33, 6, 2, 18, Color("7a4a28"))
				o.k(30, 3, 8, 8, Color("cfd5dc"))
		"wolf":
			var c := Color("6d6a7a")
			for s in [-1, 1]: o.k(18 + s * 4 + s * v, 27, 4, 8, c.darkened(.2))
			o.l(10, 26, 3, 18 + nh, c, 4)
			o.e(19, 20 + nh, 8, 9, c)
			o.e(22, 10 + nh, 7, 6, c)
			o.k(26, 10 + nh, 8, 5, c.lightened(.1))
			o.r(27, 14 + nh, 6, 1, Color.WHITE)
			for x in [17, 24]: o.tg(x, 1 + nh, 5, 6, c)
			_mat(o, 22, 8 + nh, Color("ffd24d"), 5)
			o.l(25, 19 + nh, 31 + dg, 20, c, 3)
			for i in 3: o.p(34 + dg, 19 + i * 2, Color.WHITE)
		"mimic":
			var c := Color("94602e")
			var m := 3 + dg + nh
			o.k(6, 22, 28, 13, c)
			o.k(6, 14 - m, 28, 8, c.lightened(.1))
			o.r(8, 22 - m, 24, m, Color("4d1626"))
			for x in range(8, 32, 4):
				o.tg(x + 1, 22 - m, 3, 3, Color.WHITE, false)
				o.tg(x + 2, 20, 3, 3, Color.WHITE)
			for x in [10, 28]: o.r(x, 14 - m, 2, 8, Color("f2c46d"))
			o.k(17, 25, 6, 6, Color("f2c46d"))
			_mat(o, 14, 16 - m, Color("ff4d3a"), 10)
			o.l(22, 22, 30 + dg, 28, Color("d2556b"), 3)
		"mage":
			var c := Color("3d2d5e")
			o.tg(19, 12 + nh, 26, 23, c)
			o.k(13, 8 + nh, 14, 12, c.lightened(.08))
			o.r(16, 11 + nh, 9, 7, Color("120a1a"))
			_mat(o, 17, 13 + nh, Color("ff5ad0"), 5)
			o.tg(19, 1 + nh, 12, 8, c)
			o.l(27, 22, 31 + dg, 20, c.lightened(.1), 3)
			o.r(33 + dg / 2, 8, 2, 27, Color("5a3c28"))
			o.e(33.5 + dg / 2, 7, 3 + dg / 3, 3 + dg / 3, Color("ff5ad0"))
		"troll":
			var c := Color("5f8f88")
			for s in [-1, 1]: o.k(17 + s * 6 + s * v, 28, 7, 7, c.darkened(.2))
			o.e(19.5, 20 + nh, 13, 12, c)
			o.e(19.5, 24 + nh, 8, 7, c.lightened(.18))
			o.e(23, 8 + nh, 7, 6, c)
			_mat(o, 22, 6 + nh, Color("ffe04d"), 5)
			o.k(27, 8 + nh, 5, 4, c.lightened(.15))
			o.r(20, 12 + nh, 8, 1, VI)
			o.l(31, 18, 34 + dg / 2, 25, c, 5)
			if dg: o.k(30, 15, 10, 6, Color("7a4a28"))
			else: o.k(33, 5, 6, 22, Color("7a4a28"))
		"demon":
			var c := Color("b23a3a")
			o.tg(6, 8 + nh, 12, 16, Color("6b1f33"))
			o.tg(33, 8 + nh, 12, 16, Color("6b1f33"))
			for s in [-1, 1]: o.k(18 + s * 4 + s * v, 27, 4, 8, c.darkened(.3))
			o.k(12, 15 + nh, 16, 14, c)
			o.k(13, 4 + nh, 14, 12, c)
			o.l(13, 5 + nh, 9, 0, Color("efe0c0"), 2)
			o.l(26, 5 + nh, 30, 0, Color("efe0c0"), 2)
			_mat(o, 17, 8 + nh, Color("ffe66d"), 6)
			o.r(17, 13 + nh, 8, 2, Color("ffb13d"))
			o.k(27 + dg / 2, 17 + nh, 5, 4, c)
			o.e(34 + dg / 2, 18 + nh, 3 + dg / 2, 3 + dg / 2, Color("ff8a2d"))
	return o

static func boss(b: String) -> Array:
	var kh := "boss|" + b
	if not _c.has(kh):
		var a := []
		for i in 2: a.append(_boss(b, i).vien().tex())
		_c[kh] = a
	return _c[kh]

static func _boss(b: String, f: int) -> Pix:
	var o := Pix.new(96, 84)
	var c: Color = D.BOSS[b].mau
	var n := f * 2
	var vg := Color("ffd24d")
	match b:          # boss quay mặt sang trái
		"dragon":
			for i in 4: o.l(54, 48 + n, 60 + i * 9, 6 + i * 7 + n, c.darkened(.35), 3)
			for x in range(52, 88): o.l(54, 48 + n, x, 8 + int(absf(sin(x * .35)) * 6) + (x - 52) / 2 + n, c.darkened(.2))
			o.l(70, 66, 93, 54, c, 6)
			o.tg(92, 46, 8, 9, c.darkened(.2))
			o.e(54, 58 + n / 2, 22, 17, c)
			o.e(48, 63 + n / 2, 14, 11, Color("e0a860"))
			for x in [40, 62]: o.k(x, 70, 11, 12, c.darkened(.15))
			o.l(40, 50, 26, 28 + n, c, 11)
			o.e(24, 24 + n, 12, 9, c)
			o.k(6, 24 + n, 16, 7, c.lightened(.06))
			o.k(8, 32 + n, 13, 4, c.darkened(.2))
			for x in range(8, 20, 3): o.r(x, 31 + n, 1, 2, Color.WHITE)
			o.r(20, 20 + n, 4, 3, vg)
			o.l(30, 18 + n, 38, 8 + n, Color("efe0c0"), 3)
			for i in 5: o.tg(40 + i * 8, 40 + i + n / 2, 6, 5, vg.darkened(.2))
		"lord":
			o.tg(20, 12 + n, 34, 44, Color("3a1430"))
			o.tg(76, 12 + n, 34, 44, Color("3a1430"))
			o.tg(48, 34, 56, 48, c)
			o.k(32, 34 + n, 32, 26, c.lightened(.05))
			o.k(26, 32 + n, 12, 10, Color("8a7a52"))
			o.k(58, 32 + n, 12, 10, Color("8a7a52"))
			o.e(48, 24 + n, 12, 12, Color("b04a5a"))
			o.l(38, 16 + n, 26, 2, Color("efe0c0"), 4)
			o.l(56, 16 + n, 68, 2, Color("efe0c0"), 4)
			for x in [40, 49]: o.r(x, 22 + n, 5, 3, vg)
			o.r(41, 30 + n, 12, 2, VI)
			o.e(16, 48 - n, 7, 7, Color("ff5ad0"))
			o.e(16, 48 - n, 4, 4, Color("ffd0f5"))
			o.l(30, 42 + n, 20, 48, Color("b04a5a"), 5)
		"golem":
			for x in [28, 54]: o.k(x, 60, 16, 22, c.darkened(.15))
			o.k(22, 24 + n, 52, 38, c)
			for q in [[8, 28], [72, 28]]:
				o.k(q[0], q[1] + n, 16, 20, c.lightened(.06))
				o.k(q[0] - 2, q[1] + 20 + n, 20, 20, c.darkened(.08))
			o.k(34, 8 + n, 26, 18, c.lightened(.1))
			for x in [37, 48]: o.r(x, 14 + n, 6, 4, Color("6ff0ff"))
			o.e(48, 42 + n, 7, 7, Color("6ff0ff"))
			for q in [[26, 30, 34, 38], [64, 50, 58, 60], [44, 10, 48, 13]]: o.l(q[0], q[1] + n, q[2], q[3] + n, c.darkened(.45))
			o.r(24, 24 + n, 14, 3, Color("5c8a44"))
			o.r(60, 24 + n, 10, 2, Color("5c8a44"))
		"hydra":
			o.e(58, 64, 28, 17, c)
			o.e(54, 70, 18, 10, Color("b9c98a"))
			o.l(80, 66, 94, 48, c, 5)
			var i := 0
			for q in [[20, 14], [10, 40], [46, 6]]:
				var m := n if i % 2 == 0 else 2 - n
				o.l(46 + i * 6, 56, q[0] + 10, q[1] + 8 + m, c.darkened(.06 * i), 8)
				o.e(q[0] + 10, q[1] + 6 + m, 9, 7, c.lightened(.06))
				o.k(q[0] - 4, q[1] + 5 + m, 12, 5, c.lightened(.1))
				o.r(q[0] - 2, q[1] + 10 + m, 9, 2, Color("5d1626"))
				o.r(q[0] + 7, q[1] + 2 + m, 3, 3, Color("ff4d3a"))
				o.tg(q[0] + 15, q[1] - 5 + m, 6, 6, Color("7fe0c8"))
				i += 1
		"lich":
			o.tg(50, 26, 60, 56, c)
			o.tg(50, 40, 34, 42, c.darkened(.35))
			o.k(30, 34 + n, 40, 12, c.lightened(.08))
			o.k(38, 12 + n, 22, 20, Color("e6dfca"))
			o.r(42, 31 + n, 14, 5, Color("e6dfca"))
			for x in [41, 50]:
				o.r(x, 18 + n, 6, 7, VI)
				o.r(x + 2, 20 + n, 2, 3, Color("5ff0c0"))
			for x in range(43, 56, 3): o.r(x, 32 + n, 1, 4, VI)
			o.k(36, 8 + n, 26, 5, vg)
			for x in [38, 48, 58]: o.tg(x, 1 + n, 5, 8, vg)
			o.r(17, 14, 3, 68, Color("5a3c28"))
			o.e(18, 10, 7, 7, Color("5ff0c0"))
			o.l(34, 42 + n, 20, 46, Color("e6dfca"), 3)
		"world":
			o.e(50, 44, 42, 38, c)
			for i in 9: o.tg(14 + i * 9, 2 + absi(i - 4) * 2 + (n if i % 2 else 0), 9, 10, c.lightened(.15))
			o.e(36, 54, 25, 18 + f, Color("120818"))
			o.e(36, 56, 17, 11, Color("6b1f5a"))
			for i in 8:
				o.tg(17 + i * 6, 38 + absi(i - 3), 5, 8, Color("efe0c0"), false)
				o.tg(17 + i * 6, 64 - absi(i - 3), 5, 8, Color("efe0c0"))
			for q in [[22, 24, 5], [40, 17, 7], [60, 22, 5], [74, 38, 4], [70, 58, 5]]:
				o.e(q[0], q[1], q[2], q[2], Color("f4ecd0"))
				o.e(q[0] - 1, q[1], q[2] * .5, q[2] * .6, Color("d2286b"))
	return o

# ───────────────────────── Phòng 160×80 ─────────────────────────
const GO := Color("7d4f30")
const DA_ := Color("6f6873")
const TUONG := {"Nhà hàng": ["8a5a3c", "go"], "Tài nguyên": ["5d5a6b", "da"], "Sản xuất": ["5a4560", "gach"], "Phòng thủ": ["4f5563", "da"], "Đặc biệt": ["5a5a48", "go"]}

static func phong(loai: String, cap: int) -> Texture2D:
	var kh := "ph|%s|%d" % [loai, cap]
	if not _c.has(kh): _c[kh] = _phong(loai, cap).tex()
	return _c[kh]

static func tuong(o: Pix, c: Color, kieu: String) -> void:
	o.r(0, 0, o.w, o.h, c)
	var rd := RandomNumberGenerator.new()
	rd.seed = 7
	if kieu == "go":
		for x in range(0, o.w, 10):
			o.r(x, 0, 10, 72, c.darkened(rd.randf() * .1))
			o.r(x, 0, 1, 72, c.darkened(.25))
			for i in 2: o.r(x + 2 + rd.randi() % 6, rd.randi() % 60, 1, 5 + rd.randi() % 8, c.darkened(.16))
	else:
		var a := 14 if kieu == "da" else 10
		var b := 8 if kieu == "da" else 5
		for y in range(0, 72, b):
			for x in range(-a, o.w, a):
				var x1 := x + (a / 2 if (y / b) % 2 else 0)
				var m := c.lightened(rd.randf() * .06) if rd.randf() > .5 else c.darkened(rd.randf() * .1)
				o.r(x1, y, a - 1, b - 1, m)
				o.r(x1, y, a - 1, 1, m.lightened(.08))
				o.r(x1 + a - 1, y, 1, b, c.darkened(.22))
			o.r(0, y + b - 1, o.w, 1, c.darkened(.22))
	# tối dần phía trên, chân tường, xà
	for y in 16: o.im.blend_rect(_mo(o.w, (16 - y) * .018), Rect2i(0, 0, o.w, 1), Vector2i(0, y + 4))
	o.k(0, 66, o.w, 6, c.darkened(.35))
	o.k(0, 0, o.w, 5, Color("4b2f22"))
	# sàn
	o.k(0, 72, o.w, 8, Color("6b4530"))
	for x in range(0, o.w, 20): o.r(x, 73, 1, 6, Color("4b2f22"))

static func _mo(a: int, d: float) -> Image:
	var i := Image.create_empty(a, 1, false, Image.FORMAT_RGBA8)
	i.fill(Color(0, 0, 0, d))
	return i

static func _phong(loai: String, cap: int) -> Pix:
	var o := Pix.new(160, 80)
	var t: Array = TUONG[D.PHONG[loai].nhom] if D.PHONG.has(loai) else ["4a4550", "da"]
	tuong(o, Color(t[0]).lightened(.05 * (cap - 1)), t[1])
	var d := Pix.new(160, 80)
	var Y := 72
	match loai:
		"dining":
			_cuaso(d, 64, 16)
			for x in [22, 112]: _tranh(d, x, 18, x)
			if cap > 1: _co(d, 44, 8, Color("a8433a"))
			if cap > 1: _co(d, 100, 8, Color("a8433a"))
			if cap > 2: _den_chum(d, 80)
		"kitchen":
			_ke(d, 46, 16, 40, 3)
			for i in 5: _chai(d, 50 + i * 7, 10 + 6, i)
			d.k(8, 42, 34, 30, DA_)
			d.k(14, 54, 22, 14, Color("1d1220"))
			d.e(25, 64, 8, 4, Color("ff8a2d"))
			d.e(25, 65, 4, 3, Color("ffe04d"))
			d.k(18, 5, 14, 37, DA_.darkened(.2))
			d.e(25, 39, 10, 6, Color("3a3540"))
			d.r(15, 36, 20, 2, Color("565060"))
			_ban(d, 56, 54, 42)
			d.e(66, 50, 5, 3, Color("d2553f"))
			d.e(78, 50, 4, 3, XANH_())
			d.k(84, 50, 10, 3, Color("e8dcc0"))
			d.k(108, 44, 42, 28, GO)
			for i in 3: d.k(112 + i * 13, 36, 10, 8, Color("c98a4a").lerp(Color("8fae5a"), i * .5))
			if cap > 1: for i in 3: d.k(112 + i * 12, 14, 3, 12 - i * 2, Color("aab0b8"))
			if cap > 2: d.e(130, 58, 9, 8, Color("f2c46d"))
		"bar":
			_ke(d, 30, 12, 100, 3)
			_ke(d, 30, 30, 100, 3)
			for i in 12:
				_chai(d, 34 + i * 8, 12, i)
				_chai(d, 34 + i * 8, 30, i + 3)
			d.k(24, 52, 112, 20, GO.darkened(.1))
			d.k(20, 49, 120, 4, GO.lightened(.25))
			for x in [8, 146]: _thung(d, x, 60)
			if cap > 1: for x in [44, 108]: d.k(x, 42, 5, 7, Color("f2c46d"))
		"vip":
			d.k(0, 5, 160, 61, Color("6b2440"))
			for x in range(6, 160, 16): d.tg(x + 2, 30, 6, 6, Color("8f3a58"))
			_cuaso(d, 64, 14)
			_den_chum(d, 40)
			_den_chum(d, 122)
			for x in [4, 144]: _co(d, x, 6, Color("f2c46d"))
			for x in [12, 138]:
				d.k(x, 56, 8, 16, Color("e8dcc0"))
				d.e(x + 4, 50, 6, 6, Color("4c8a4a"))
		"reception":
			_co(d, 30, 10, Color("a8433a"))
			_co(d, 116, 10, Color("a8433a"))
			d.k(52, 14, 56, 18, GO)
			for i in 8: d.k(56 + i * 6, 18, 3, 4, Color("f2c46d"))
			_ban(d, 54, 50, 52)
			d.k(56, 54, 48, 18, GO.darkened(.08))
			d.e(66, 47, 4, 3, Color("f2c46d"))
			d.k(82, 45, 14, 5, Color("e8dcc0"))
		"mana":
			for x in [34, 80, 126]: _tinhthe(d, x, 46, 1.0 + .12 * cap, Color("6f8cff"))
			for x in [34, 80, 126]: d.k(x - 13, 64, 27, 8, DA_)
			d.r(20, 69, 120, 1, Color("8fd8ff"))
			if cap > 1: for x in [57, 103]: _tinhthe(d, x, 60, .55, Color("b57bea"))
			if cap > 2: for x in [10, 150]: _tinhthe(d, x, 56, .8, Color("8fd8ff"))
		"fstore":
			_ke(d, 10, 34, 64, 4)
			for i in 4: d.k(13 + i * 15, 24, 12, 10, [Color("c98a4a"), Color("8fae5a"), Color("d2553f"), Color("e0b55a")][i])
			for i in 3: _thung(d, 92 + i * 20, 60)
			for i in 2: _thung(d, 102 + i * 20, 45)
			for i in 3: d.k(12 + i * 21, 54, 19, 18, GO.lightened(.08))
			for i in 3: d.l(13 + i * 21, 55, 29 + i * 21, 70, GO.darkened(.3))
			for x in [100, 118, 136]: d.k(x, 8, 4, 14, Color("b0523c"))
		"water":
			d.k(50, 30, 60, 42, DA_)
			d.k(55, 36, 50, 30, Color("2f6f9e"))
			d.r(55, 38, 50, 2, Color("8fd8ff"))
			for i in 4: d.r(60 + i * 11, 46 + (i % 2) * 6, 6, 1, Color("6fb7e0"))
			d.k(76, 5, 8, 22, Color("8f7a5c"))
			d.k(72, 24, 16, 5, Color("8f7a5c"))
			d.r(78, 29, 4, 9, Color("8fd8ff"))
			for x in [16, 136]: _thung(d, x, 60)
			d.r(0, 14, 160, 3, Color("7a6a50"))
		"treasury":
			d.k(50, 12, 60, 60, Color("7a7f88"))
			d.k(55, 17, 50, 52, Color("5c616b"))
			d.e(80, 42, 13, 13, Color("f2c46d"))
			d.e(80, 42, 8, 8, Color("7a7f88"))
			d.l(80, 32, 80, 52, Color("f2c46d"), 1)
			d.l(70, 42, 90, 42, Color("f2c46d"), 1)
			for x in [24, 134]:
				d.e(x, 70, 18, 9, Color("f2c46d"))
				for i in 8: d.p(x - 10 + i * 3, 64 + (i * 5) % 6, Color("fff1b0"))
			d.r(0, 72, 160, 8, Color(0, 0, 0, 0))
			if cap > 1: d.k(8, 48, 20, 12, GO)
		"farm":
			_cuaso(d, 64, 14)
			for i in 3:
				d.k(8 + i * 50, 60, 44, 12, GO)
				d.r(10 + i * 50, 60, 40, 3, Color("4a3020"))
				for j in 5:
					var x := 13 + i * 50 + j * 8
					d.l(x, 60, x, 50 - (j % 2) * 3, Color("4c8a4a"), 1)
					d.e(x, 49 - (j % 2) * 3, 3, 4, Color("6fae4a"))
					d.p(x, 48 - (j % 2) * 3, [Color("d2553f"), Color("ffd24d"), Color("e08a3a")][i])
			if cap > 1: for x in range(4, 156, 12): d.e(x, 8, 5, 3, Color("4c8a4a"))
		"alchemy":
			_ke(d, 14, 24, 46, 3)
			for i in 6: _chai(d, 17 + i * 7, 24, i * 2)
			d.e(84, 56, 15, 12, Color("3a3540"))
			d.r(70, 46, 28, 3, Color("565060"))
			d.r(73, 47, 22, 2, Color("7be08a"))
			for q in [[78, 40, 2], [88, 36, 3], [84, 28, 2]]: d.e(q[0], q[1], q[2], q[2], Color("a8f0b0"))
			for x in [74, 92]: d.r(x, 66, 3, 6, Color("3a3540"))
			_ban(d, 112, 54, 38)
			for i in 4: _chai(d, 116 + i * 8, 54, i + 1)
			d.k(118, 14, 24, 20, Color("e8dcc0"))
			for i in 4: d.r(121, 18 + i * 4, 17, 1, Color("8a6a5a"))
		"smith":
			d.k(8, 34, 40, 38, DA_)
			d.k(14, 46, 28, 18, Color("1d1220"))
			d.e(28, 60, 11, 5, Color("ff6a2d"))
			d.e(28, 61, 6, 3, Color("ffe04d"))
			d.k(18, 5, 20, 29, DA_.darkened(.15))
			d.k(72, 56, 24, 6, Color("4b5058"))
			d.k(66, 56, 8, 3, Color("4b5058"))
			d.k(78, 62, 12, 10, Color("3b3f47"))
			for i in 4:
				d.k(112 + i * 11, 18, 2, 20, Color("cfd5dc"))
				d.r(110 + i * 11, 36, 6, 2, Color("f2c46d"))
			_thung(d, 124, 60)
			d.k(140, 62, 14, 10, Color("7a7f88"))
		"enchant":
			for rr in [24, 18]:
				for g in 60: d.p(80 + roundi(cos(g * TAU / 60) * rr), 38 + roundi(sin(g * TAU / 60) * rr), Color("c79bff"))
			d.k(66, 60, 28, 12, DA_)
			d.k(70, 56, 20, 4, Color("8f5ad0"))
			d.k(79, 34, 3, 20, Color("dfe6ff"))
			d.r(75, 50, 11, 2, Color("f2c46d"))
			for x in [20, 140]:
				d.k(x - 4, 50, 9, 22, DA_)
				_tinhthe(d, x, 40, .6, Color("c79bff"))
		"research":
			for x in [6, 118]:
				d.k(x, 10, 36, 62, GO)
				for y in 4:
					d.r(x + 2, 13 + y * 15, 32, 12, GO.darkened(.45))
					for i in 8: d.k(x + 3 + i * 4, 15 + y * 15 + (i * 3 + y) % 3, 3, 10 - (i * 3 + y) % 3, [Color("a8433a"), Color("4d6f9e"), Color("5c8a4c"), Color("c9a23a")][(i + y) % 4])
			_ban(d, 56, 54, 48)
			d.k(64, 49, 16, 4, Color("e8dcc0"))
			d.e(94, 44, 7, 7, Color("4d8ab0"))
			d.r(93, 51, 2, 3, Color("f2c46d"))
			d.k(66, 12, 28, 20, Color("2a3550"))
			for q in [[70, 16], [78, 24], [86, 18], [90, 27], [74, 28]]: d.p(q[0], q[1], Color("ffe9a0"))
		"workshop":
			_ban(d, 14, 52, 56)
			d.k(22, 47, 18, 4, Color("c98a4a"))
			d.k(50, 44, 4, 8, Color("7a7f88"))
			d.k(26, 12, 40, 24, GO.darkened(.2))
			for i in 5: d.k(30 + i * 7, 16, 3, 14 - (i % 3) * 3, Color("aab0b8"))
			for i in 4: d.k(96, 64 - i * 6, 46 - i * 6, 6, Color("a8703c").lightened(i * .05))
			for q in [[124, 22, 12], [142, 34, 8]]:
				d.e(q[0], q[1], q[2], q[2], Color("8f7a5c"))
				d.e(q[0], q[1], q[2] * .4, q[2] * .4, Color("4b3a2a"))
		"guard":
			for x in [18, 130]: _co(d, x, 8, Color("4d6f9e"))
			d.k(58, 14, 44, 30, GO.darkened(.1))
			for i in 4: d.k(63 + i * 10, 18, 2, 22, Color("cfd5dc"))
			for x in [44, 112]:
				d.e(x, 30, 8, 9, Color("4d6f9e"))
				d.e(x, 30, 3, 3, Color("f2c46d"))
			d.k(62, 58, 36, 14, GO)
			for x in [12, 140]: d.k(x, 54, 10, 18, Color("7a7f88"))
		"atower":
			d.k(52, 10, 56, 40, Color("6f93b8"))
			d.r(54, 34, 52, 14, Color("4f7a58"))
			d.k(78, 10, 4, 40, DA_)
			for x in [22, 136]:
				d.e(x, 40, 13, 13, Color("e8dcc0"))
				d.e(x, 40, 9, 9, Color("d2553f"))
				d.e(x, 40, 5, 5, Color("e8dcc0"))
				d.e(x, 40, 2, 2, Color("d2553f"))
			for i in 2:
				d.k(44 + i * 60, 56, 10, 16, GO)
				for j in 3: d.r(46 + i * 60 + j * 3, 48, 1, 9, Color("efe6d2"))
		"mtower":
			d.e(80, 34, 17, 17, Color("3f7ad0"))
			d.e(76, 29, 6, 5, Color("bfe2ff"))
			d.k(66, 52, 28, 20, DA_)
			d.k(70, 50, 20, 4, Color("f2c46d"))
			for x in [22, 138]:
				d.k(x - 5, 30, 11, 42, DA_.darkened(.1))
				_tinhthe(d, x, 20, .7, Color("6fb7ff"))
		"trap":
			for i in 14: d.tg(38 + i * 6, 64, 5, 8, Color("cfd5dc"))
			for x in [22, 138]:
				d.l(x, 5, x, 30, Color("7a7f88"))
				d.e(x, 36, 11, 9, Color("aab0b8"))
				d.r(x - 11, 26, 23, 6, Color(0, 0, 0, 0))
			d.k(74, 16, 12, 20, GO)
			d.l(80, 26, 88, 14, Color("7a7f88"), 2)
			d.r(0, 46, 160, 1, Color("7a7f88"))
		"armory":
			for i in 3:
				var x := 12 + i * 50
				d.k(x, 10, 36, 62, GO.darkened(.1))
				d.r(x + 3, 13, 30, 56, GO.darkened(.5))
				d.k(x + 11, 16, 14, 11, Color("aab0b8"))
				d.k(x + 8, 32, 20, 17, [Color("7a7f88"), Color("8a5a3c"), Color("4d6f9e")][i])
				for j in 4: d.k(x + 7 + j * 6, 53, 2, 14, Color("cfd5dc"))
		"bedroom":
			_cuaso(d, 66, 14)
			for i in 3:
				var x := 6 + i * 52
				d.k(x, 60, 44, 8, GO)
				d.k(x, 48, 4, 24, GO.lightened(.1))
				d.r(x + 40, 66, 3, 6, GO)
				d.k(x + 4, 54, 11, 6, Color("f3ead8"))
				d.k(x + 14, 54, 28, 8, [Color("4d6f9e"), Color("a8433a"), Color("5c8a4c")][i])
			for x in [34, 122]: _tranh(d, x, 18, x + 3)
		"train":
			for x in [34, 112]:
				d.r(x + 5, 34, 4, 38, GO)
				d.e(x + 7, 40, 10, 12, Color("c9a565"))
				d.e(x + 7, 24, 6, 6, Color("c9a565"))
				d.r(x - 6, 34, 27, 3, GO)
				d.r(x + 2, 40, 10, 1, Color("a8433a"))
			d.k(66, 40, 28, 5, GO)
			for i in 3: d.k(70 + i * 8, 22, 2, 18, Color("cfd5dc"))
			for x in [8, 146]: d.e(x, 66, 6, 6, Color("4b5058"))
		"recruit":
			d.k(48, 10, 64, 34, GO)
			for i in 6: d.k(52 + (i % 3) * 20, 13 + (i / 3) * 15, 15, 12, Color("e8dcc0"))
			for i in 6: d.r(55 + (i % 3) * 20, 17 + (i / 3) * 15, 9, 1, Color("8a6a5a"))
			_co(d, 20, 8, Color("5c8a4c"))
			_co(d, 126, 8, Color("5c8a4c"))
			_ban(d, 56, 54, 48)
			d.k(70, 50, 14, 3, Color("e8dcc0"))
		"guild":
			for x in [14, 50, 98, 134]: _co(d, x, 6, [Color("a8433a"), Color("4d6f9e")][(x / 12) % 2])
			d.e(80, 26, 14, 14, Color("f2c46d"))
			d.e(80, 26, 10, 10, Color("8a2f3a"))
			d.l(74, 20, 86, 32, Color("dfe6ee"), 2)
			d.l(86, 20, 74, 32, Color("dfe6ee"), 2)
			_ban(d, 30, 54, 100)
			d.k(60, 50, 40, 4, Color("e8dcc0"))
		"hospital":
			d.k(0, 5, 160, 30, Color("a8b5a5"))
			d.k(70, 10, 20, 20, Color("f3ead8"))
			d.r(78, 13, 4, 14, Color("d2553f"))
			d.r(73, 18, 14, 4, Color("d2553f"))
			for i in 3:
				var x := 6 + i * 52
				d.k(x, 60, 44, 6, Color("8f959c"))
				d.k(x, 50, 3, 22, Color("aab0b8"))
				d.r(x + 41, 64, 2, 8, Color("aab0b8"))
				d.k(x + 3, 54, 39, 7, Color("f3ead8"))
				d.k(x + 4, 52, 10, 5, Color.WHITE)
			_ke(d, 108, 24, 40, 3)
			for i in 5: _chai(d, 111 + i * 7, 24, i)
		"trophy":
			d.e(80, 26, 14, 12, Color("7d3a30"))
			d.k(62, 26, 14, 8, Color("7d3a30"))
			d.l(88, 16, 98, 7, Color("efe0c0"), 3)
			d.l(76, 15, 70, 6, Color("efe0c0"), 3)
			d.r(76, 22, 4, 3, Color("ffd24d"))
			for x in [18, 46, 106, 134]:
				d.k(x, 54, 14, 18, DA_.lightened(.1))
				d.k(x + 3, 43, 8, 8, Color("f2c46d"))
				d.r(x + 5, 50, 4, 4, Color("f2c46d"))
			for x in [24, 130]: _co(d, x, 6, Color("8a2f6b"))
	o.dan(d.vien(), 0, 0)
	return o

static func XANH_() -> Color: return Color("6fae4a")
static func _ban(d: Pix, x: int, y: int, a: int) -> void:
	d.k(x, y, a, 4, GO.lightened(.22))
	for q in [x + 2, x + a - 6]: d.k(q, y + 4, 4, 72 - y - 4, GO.darkened(.08))
static func _ke(d: Pix, x: int, y: int, a: int, b: int) -> void:
	d.k(x, y, a, b, GO.lightened(.12))
	for q in [x + 3, x + a - 5]: d.r(q, y + b, 2, 3, GO.darkened(.3))
static func _chai(d: Pix, x: int, y: int, i: int) -> void:
	var c: Color = [Color("6fae4a"), Color("d2553f"), Color("5aa7e8"), Color("f2c46d"), Color("b57bea")][i % 5]
	d.k(x, y - 6, 4, 6, c)
	d.r(x + 1, y - 8, 2, 2, c.lightened(.3))
static func _thung(d: Pix, x: int, y: int) -> void:
	d.k(x, y - 2, 14, 14, Color("95602f"))
	for q in [y, y + 8]: d.r(x, q, 14, 1, Color("4b4048"))
	d.r(x + 4, y - 1, 1, 12, Color("74481f"))
	d.r(x + 9, y - 1, 1, 12, Color("74481f"))
static func _co(d: Pix, x: int, y: int, c: Color) -> void:
	d.r(x - 1, y, 16, 2, Color("f2c46d"))
	d.k(x, y + 2, 14, 22, c)
	d.tg(x + 7, y + 24, 14, 5, c.darkened(.1), false)
	d.e(x + 6.5, y + 12, 3, 4, Color("f2c46d"))
static func _cuaso(d: Pix, x: int, y: int) -> void:
	d.k(x, y, 32, 28, GO)
	d.r(x + 3, y + 3, 26, 22, Color("f7cf7d"))
	d.r(x + 3, y + 15, 26, 10, Color("e8a860"))
	d.r(x + 15, y + 3, 2, 22, GO)
	d.r(x + 3, y + 13, 26, 2, GO)
static func _tranh(d: Pix, x: int, y: int, hat: int) -> void:
	d.k(x, y, 24, 18, Color("c9962f"))
	d.r(x + 2, y + 2, 20, 14, Color.from_hsv((hat * 37 % 100) / 100.0, .4, .55))
	d.tg(x + 9, y + 6, 12, 10, Color.from_hsv((hat * 53 % 100) / 100.0, .35, .35))
	d.e(x + 17, y + 6, 2, 2, Color("ffe9a0"))
static func _den_chum(d: Pix, x: int) -> void:
	d.l(x, 4, x, 12, Color("c9962f"))
	d.k(x - 12, 12, 25, 2, Color("f2c46d"))
	for q in [-12, -4, 4, 11]:
		d.r(x + q, 8, 2, 4, Color("f3ead8"))
		d.r(x + q, 6, 2, 2, Color("ffb13d"))
static func _tinhthe(d: Pix, x: int, y: int, s: float, c: Color) -> void:
	var a := int(16 * s)
	var b := int(18 * s)
	d.tg(x, y - b, a, b, c)
	d.tg(x, y, a, b, c.darkened(.15), false)
	d.l(x - a / 4, y - b / 3, x - a / 4, y + b / 4, c.lightened(.55), maxi(1, int(2 * s)))

# ───────────────────────── Biểu tượng 16×16 ─────────────────────────
static func icon(n: String) -> Texture2D:
	var kh := "ic|" + n
	if not _c.has(kh): _c[kh] = _icon(n).vien().tex()
	return _c[kh]

## Bản phóng đôi cho nút bấm (nút không tự phóng to ảnh).
static func icon2(n: String) -> Texture2D:
	var kh := "ic2|" + n
	if not _c.has(kh):
		var i := icon(n).get_image()
		i.resize(36, 36, Image.INTERPOLATE_NEAREST)
		_c[kh] = ImageTexture.create_from_image(i)
	return _c[kh]

static func _icon(n: String) -> Pix:
	var o := Pix.new(18, 18)
	var vg := Color("f2c46d")
	match n:
		"gold", "coin":
			var c := vg if n == "gold" else Color("c9ced6")
			o.e(8.5, 8.5, 6.5, 6.5, c)
			o.e(8.5, 8.5, 4, 4, c.darkened(.18))
			o.r(8, 6, 2, 6, c.lightened(.5))
		"mana": _tinhthe(o, 8, 8, .42, Color("6f8cff"))
		"food":
			o.e(7, 7, 5.5, 5, Color("c2603c"))
			o.l(10, 10, 14, 14, Color("f3ead8"), 2)
		"water":
			o.e(8.5, 10.5, 4.5, 4.5, Color("4fa6e0"))
			o.tg(8, 2, 8, 7, Color("4fa6e0"))
		"mat":
			o.k(2, 9, 13, 5, Color("a8703c"))
			o.k(4, 4, 10, 5, Color("8f959c"))
		"gem":
			o.tg(8, 3, 12, 4, Color("e86aa8"))
			o.tg(8, 7, 12, 8, Color("c9408a"), false)
		"ticket":
			o.k(2, 5, 14, 8, Color("e0b55a"))
			o.r(11, 6, 1, 6, Color("8a5a2c"))
		"rep": _sao(o, 8, 8, vg)
		"herb", "leaf":
			var c := Color("5cc08a") if n == "herb" else Color("8fd05a")
			o.l(8, 15, 8, 6, c.darkened(.3))
			for q in [[5, 8], [11, 6], [6, 4], [11, 11]]: o.e(q[0], q[1], 3, 2, c)
		"berry":
			for q in [[6, 10], [11, 10], [8, 6]]: o.e(q[0], q[1], 3, 3, Color("7a4ab8"))
			o.r(8, 2, 2, 3, Color("5c8a4c"))
		"dragon", "boss":
			o.e(8, 9, 6, 5, Color("d2483a") if n == "dragon" else Color("8a3ad0"))
			o.e(8, 9, 2, 2, Color("f3ead8"))
		"potion":
			o.e(8.5, 11, 4.5, 4, Color("d2553f"))
			o.k(7, 3, 4, 5, Color("cfe2ea"))
			o.r(7, 2, 4, 2, GO)
		"stew", "soup":
			o.e(8, 8, 6, 3, Color("b0622c") if n == "stew" else Color("5a8cff"))
			o.k(2, 8, 13, 5, Color("8f7a5c"))
			o.r(5, 13, 7, 2, Color("6f5c44"))
		"tea":
			o.k(3, 6, 9, 8, Color("e8e0cc"))
			o.r(4, 6, 7, 2, Color("8fae4a"))
			o.r(12, 8, 3, 1, Color("e8e0cc"))
			o.r(14, 8, 1, 4, Color("e8e0cc"))
			o.r(12, 11, 3, 1, Color("e8e0cc"))
		"cake":
			o.k(3, 8, 12, 6, Color("5a3a78"))
			o.r(3, 6, 12, 3, Color("d8c0f0"))
			o.r(8, 3, 2, 3, Color("d2553f"))
		"steak", "ancient":
			o.e(8, 8.5, 6.5, 4.5, Color("a83c2c") if n == "steak" else Color("7a2ac0"))
			o.e(6, 8, 2, 1.5, Color("f3d8b8"))
			o.r(2, 13, 13, 1, Color("cfd5dc"))
		"sword":
			o.l(4, 12, 13, 3, Color("dfe6ee"), 2)
			o.l(3, 9, 7, 13, vg, 1)
			o.r(2, 13, 3, 3, GO)
		"dagger":
			o.l(7, 10, 12, 5, Color("dfe6ee"), 2)
			o.l(5, 9, 8, 12, vg, 1)
			o.r(4, 12, 2, 2, GO)
		"staff":
			o.l(3, 15, 11, 7, Color("8a5a2c"), 2)
			o.e(12, 5, 3, 3, Color("8f7bff"))
		"bow":
			for q in [[4, 2], [8, 3], [11, 6], [12, 9], [11, 12], [8, 14]]: o.r(q[0], q[1], 3, 2, Color("a8703c"))
			o.l(4, 3, 8, 15, Color("efe6d2"))
		"helm":
			o.e(8.5, 8, 5.5, 5, Color("aab0b8"))
			o.r(3, 9, 12, 5, Color("8f959c"))
			o.r(6, 9, 6, 2, VI)
		"hood":
			o.e(8.5, 8, 6, 6, Color("4d7a5c"))
			o.e(9, 10, 3.5, 4, VI)
		"armor", "robe", "apron":
			var c: Color = {"armor": Color("aab0b8"), "robe": Color("5b55c4"), "apron": Color("efe6d2")}[n]
			o.k(4, 4, 10, 11, c)
			if n != "apron": o.k(1, 4, 4, 5, c)
			if n != "apron": o.k(13, 4, 4, 5, c)
			o.r(7, 4, 4, 2, VI)
			o.r(4, 10, 10, 1, vg)
		"ring":
			o.e(8.5, 10, 5, 5, vg)
			o.e(8.5, 10, 3, 3, Color(0, 0, 0, 0))
			for y in range(8, 13): for x in range(6, 12): if Vector2(x - 8.5, y - 10).length() < 3: o.p(x, y, Color(0, 0, 0, 0))
			o.e(8.5, 4, 2.5, 2.5, Color("6f8cff"))
		"boots":
			o.k(4, 3, 5, 10, Color("8a5a3c"))
			o.k(4, 11, 10, 4, Color("8a5a3c"))
			o.l(2, 4, 0, 2, Color.WHITE, 2)
		"charm":
			o.l(4, 2, 8, 7, vg)
			o.l(13, 2, 9, 7, vg)
			o.e(8.5, 11, 4, 4, Color("6fae4a"))
		"nguoi":
			o.e(8.5, 5.5, 3.5, 3.5, Color("f0c29b"))
			o.k(3, 10, 11, 6, Color("a8433a"))
		"nha":
			o.tg(8, 2, 16, 7, Color("b5432e"))
			o.k(3, 9, 12, 7, Color("c89b5e"))
			o.r(7, 11, 4, 5, VI)
		"cong":
			o.e(8.5, 9, 6.5, 7, DA_)
			o.e(8.5, 10, 4, 5, Color("7b4fe0"))
		"danh":
			o.l(3, 13, 13, 3, Color("dfe6ee"), 2)
			o.l(3, 3, 13, 13, Color("dfe6ee"), 2)
			o.r(2, 13, 3, 3, vg)
			o.r(13, 13, 3, 3, vg)
		"tui":
			o.e(8.5, 10.5, 6, 5, Color("a8703c"))
			o.k(6, 3, 5, 4, Color("a8703c"))
			o.r(5, 6, 7, 1, vg)
	return o
static func _sao(o: Pix, x: int, y: int, c: Color) -> void:
	o.tg(x, y - 7, 6, 6, c)
	o.tg(x, y - 2, 15, 5, c, false)
	o.tg(x - 3, y + 1, 5, 6, c)
	o.tg(x + 3, y + 1, 5, 6, c)
