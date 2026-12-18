class_name Nha extends Control
## Khung nhìn nhà hàng: mặt cắt kiểu Fallout Shelter. Chỉ đọc Sim để vẽ; thao tác chuột/chạm phát tín hiệu.
signal chon_phong(p: Dictionary)
signal chon_o(f: int, x: int)
signal chon_nv(c: Dictionary)
signal mo_tang(len: bool)
signal tha(c: Dictionary, p: Dictionary)
const H := 80.0
var s: Sim
var xem := false                 # chế độ nền cho màn hình chính: không nhận thao tác
var z := 2.0
var tam := Vector2(168, -45)     # điểm thế giới nằm giữa màn hình
var dang_chon := ""              # id phòng đang mở bảng
var bay: Array = []
var _t := 0.0
var _lop := Control.new()
var _nhan = null                 # vị trí bắt đầu nhấn
var _keo := false
var _giu := {}                   # nhân viên đang kéo
var _chuot := Vector2.ZERO
var _ngon := {}                  # ngón tay đang chạm (phóng to bằng hai ngón)
var _sao: Array = []
static var _tx := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_IGNORE if xem else MOUSE_FILTER_STOP
	_lop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_lop.mouse_filter = MOUSE_FILTER_IGNORE
	_lop.texture_filter = TEXTURE_FILTER_LINEAR
	_lop.draw.connect(_ve_lop)
	add_child(_lop)
	if xem: tam = Vector2(70, -30)
	s.bay.connect(func(h, x, c, m): if bay.size() < 40: bay.append({"h": h, "x": x + randf_range(-5, 5), "c": c, "m": m, "t": 0.0}))
	for i in 60: _sao.append(Vector2(randf(), randf() * .6))
	if _tx.is_empty(): _tao_anh()

static func _tao_anh() -> void:
	# ô cầu thang
	var o := Pix.new(48, 80)
	Pix.tuong(o, Color("5a4538"), "da")
	for i in 10:
		o.k(6 + i * 3, 66 - i * 8 + 4, 11, 4, Pix.GO.lightened(.15))
	o.l(5, 72, 34, -6, Color("4b2f22"), 2)
	_tx.thang = o.tex()
	# đất và cỏ
	var d := Pix.new(64, 64)
	d.r(0, 0, 64, 64, Color("3b2a2e"))
	var rd := RandomNumberGenerator.new()
	rd.seed = 4
	for i in 26: d.e(rd.randi() % 64, rd.randi() % 64, 1 + rd.randi() % 4, 1 + rd.randi() % 3, Color("4a363a") if rd.randf() > .4 else Color("33242a"))
	_tx.dat = d.tex()
	var c := Pix.new(64, 14)
	c.r(0, 4, 64, 10, Color("4c7a3c"))
	c.r(0, 9, 64, 5, Color("3a5c30"))
	for i in 22: c.l(i * 3, 5, i * 3 + (i % 3) - 1, 1 + i % 3, Color("6a9c4c"))
	_tx.co = c.tex()
	# mái ngói
	var m := Pix.new(160, 22)
	for y in 5:
		for x in 22: m.k(x * 8 - (y % 2) * 4, 2 + y * 4, 8, 5, Color("a8442f").darkened((x * 7 + y * 3) % 5 * .04))
	m.k(0, 0, 160, 3, Color("6b2c22"))
	_tx.mai = m.tex()
	# cổng hầm ngục
	var g := Pix.new(90, 84)
	g.e(45, 50, 43, 46, Color("5c5866"))
	for q in [[10, 30], [24, 12], [60, 10], [74, 28], [6, 55], [80, 56], [42, 6]]: g.k(q[0], q[1], 13, 9, Color("6f6a7a"))
	g.e(45, 58, 25, 34, Color("1a0f22"))
	g.r(20, 60, 51, 24, Color("1a0f22"))
	g.e(45, 62, 17, 25, Color("4b2f8a"))
	g.e(45, 64, 10, 18, Color("8f6bff"))
	g.r(0, 80, 90, 4, Color(0, 0, 0, 0))
	for x in [12, 74]:
		g.r(x, 46, 3, 14, Pix.GO)
		g.e(x + 1, 43, 3, 5, Color("ffb13d"))
	_tx.cong = g.vien().tex()
	# cây
	var cy := Pix.new(54, 84)
	cy.k(24, 48, 7, 34, Color("5a3c28"))
	for q in [[27, 24, 19, 20], [15, 36, 13, 12], [40, 37, 12, 12]]: cy.e(q[0], q[1], q[2], q[3], Color("41693a"))
	_tx.cay = cy.vien().tex()
	# biển hiệu
	var b := Pix.new(92, 26)
	b.k(0, 4, 92, 20, Color("7a4a28"))
	b.k(3, 7, 86, 14, Color("a8703c"))
	for x in [12, 78]: b.r(x, 0, 1, 5, Color("3a2418"))
	_tx.bien = b.vien().tex()
	# quầng sáng
	var i := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64: for x in 64: i.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1 - Vector2(x - 31.5, y - 31.5).length() / 32, 0, 1), 2)))
	_tx.quang = ImageTexture.create_from_image(i)

func _process(d: float) -> void:
	_t += d
	for b in bay.duplicate():
		b.t += d
		if b.t > 1.1: bay.erase(b)
	if not xem:
		var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
		if k: tam += k * 420 * d / z
		tam.x = clampf(tam.x, -160, 860)
		tam.y = clampf(tam.y, -(s.st.tmax + 1.6) * H, (-s.st.tmin + .8) * H)
	queue_redraw()
	_lop.queue_redraw()

func ra(x: float, y: float) -> Vector2: return (Vector2(x, y) - tam) * z + size / 2
func vao(p: Vector2) -> Vector2: return (p - size / 2) / z + tam
func phong(d: float, tai: Vector2) -> void:
	var cu := vao(tai)
	z = clampf(z * d, 1.1, 4.5)
	tam += cu - vao(tai)
func toi(p: Dictionary) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "tam", Vector2(Sim.X0 + p.x * Sim.RW + 130, -p.f * H - 20), .35)

# ───────── thao tác ─────────
func _gui_input(e: InputEvent) -> void:
	if xem: return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: phong(1.1, e.position)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: phong(1 / 1.1, e.position)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			_chuot = e.position
			if e.pressed:
				_nhan = e.position
				_keo = false
				_giu = _nv_tai(e.position)
			elif _nhan != null:
				if _keo and _giu:
					var p := _o_tai(e.position)
					var q := s.o(p.x, p.y)
					if q: tha.emit(_giu, q)
				elif not _keo: _bam(e.position)
				_nhan = null
				_giu = {}
				_keo = false
	elif e is InputEventMouseMotion:
		_chuot = e.position
		if _nhan != null and _ngon.size() < 2:
			if not _keo and e.position.distance_to(_nhan) > 9: _keo = true
			if _keo and not _giu: tam -= e.relative / z
	elif e is InputEventMagnifyGesture: phong(e.factor, e.position)
	elif e is InputEventPanGesture: tam += e.delta * 14 / z

func _input(e: InputEvent) -> void:
	if xem: return
	if e is InputEventScreenTouch:
		if e.pressed: _ngon[e.index] = e.position
		else: _ngon.erase(e.index)
	elif e is InputEventScreenDrag and _ngon.size() == 2 and _ngon.has(e.index):
		var a: Array = _ngon.values()
		var cu: float = a[0].distance_to(a[1])
		_ngon[e.index] = e.position
		a = _ngon.values()
		phong(a[0].distance_to(a[1]) / maxf(cu, 1), (a[0] + a[1]) / 2)
		_giu = {}
		_keo = true

func _o_tai(p: Vector2) -> Vector2i:
	var w := vao(p)
	return Vector2i(int(floorf((8 - w.y) / H)), int(floorf((w.x - Sim.X0) / Sim.RW)))
func _nv_tai(p: Vector2) -> Dictionary:
	var w := vao(p)
	var tot := {}
	var xa := 13.0
	for c in s.st.nv.values():
		if c.di != "": continue
		var v: Dictionary = s.vt[c.id]
		var dy: float = -v.h * H - w.y
		if dy > -4 and dy < 34 and absf(v.x - w.x) < xa:
			xa = absf(v.x - w.x)
			tot = c
	return tot
func _bam(p: Vector2) -> void:
	if _giu:
		chon_nv.emit(_giu)
		return
	var o := _o_tai(p)
	var w := vao(p)
	if w.x >= 0 and w.x < Sim.X0:
		if o.x == s.st.tmax + 1: mo_tang.emit(true)
		elif o.x == s.st.tmin - 1: mo_tang.emit(false)
		return
	var q := s.o(o.x, o.y)
	if q: chon_phong.emit(q)
	elif o.y >= 0 and o.y < Sim.SO_O and s.xay_duoc(o.x, o.y): chon_o.emit(o.x, o.y)
	else: chon_phong.emit({})

# ───────── vẽ thế giới ─────────
func _draw() -> void:
	var h := fmod(s.st.t, 24)
	var ngay := clampf(minf(h - 5, 20 - h) / 2.0, 0, 1)
	var hh := clampf(1 - absf(h - 6) / 1.6, 0, 1) + clampf(1 - absf(h - 19) / 1.6, 0, 1)
	var tr := Color("171433").lerp(Color("5f9ed0"), ngay).lerp(Color("5a3d6e"), hh * .6)
	var du := Color("35274f").lerp(Color("cfe3e6"), ngay).lerp(Color("f0935a"), hh * .7)
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)], [tr, tr, du, du])
	if ngay < 1:
		for q in _sao: draw_rect(Rect2((q * size).round(), Vector2(2, 2)), Color(1, 1, .9, (1 - ngay) * (.5 + .4 * sin(_t * 2 + q.x * 60))))
	var mt := Vector2(size.x * fposmod((h - 6) / 12.0, 1.0), size.y * (.34 - .2 * sin(fposmod((h - 6) / 12.0, 1.0) * PI)))
	draw_circle(mt, 22, Color("ffe9a8") if h >= 6 and h < 18 else Color("e6e8f5"))
	var chan := ra(0, 0).y
	for l in 3:
		var pts := PackedVector2Array()
		var lech := tam.x * z * (.08 + .1 * l)
		for i in 34:
			var x := i * size.x / 32.0 - size.x / 32
			var k := x + lech
			pts.append(Vector2(x, chan - (230 - l * 62) * (.55 + .3 * sin(k * .0051 + l * 2) + .22 * sin(k * .0132 + l))))
		pts.append(Vector2(size.x + 50, chan + 20))
		pts.append(Vector2(-50, chan + 20))
		draw_colored_polygon(pts, du.lerp(Color("2d3b4a").lerp(Color("2f4a3a"), l * .4), .35 + .2 * l).darkened(.25 * (1 - ngay)))
	var toi_ := Color.WHITE.lerp(Color(.5, .5, .72), 1 - ngay)
	draw_set_transform(size / 2 - tam * z, 0, Vector2(z, z))
	var tr_x := vao(Vector2.ZERO).x
	var ph_x := vao(size).x
	for x in [-290, -120, 880, 960]: draw_texture(_tx.cay, Vector2(x, -82), toi_)
	draw_texture(_tx.cong, Vector2(-262, -80), toi_)
	_quang(Vector2(-217, -24), 70, Color(.6, .4, 1, .28 + .08 * sin(_t * 2)))
	# đất
	var y1 := maxf(vao(size).y, 10)
	draw_texture_rect(_tx.dat, Rect2(floorf(tr_x / 64) * 64, 8, ceilf((ph_x - tr_x) / 64 + 2) * 64, y1), true, toi_)
	draw_texture_rect(_tx.co, Rect2(floorf(tr_x / 64) * 64, -4, ceilf((ph_x - tr_x) / 64 + 2) * 64, 14), true, toi_)
	draw_rect(Rect2(-300, -1, 300, 5), Color("8a7256") * toi_)
	_phong_()
	_nguoi()
	draw_set_transform(Vector2.ZERO)
	if s.raid: draw_rect(Rect2(Vector2.ZERO, size), Color(.8, .1, .05, .06 + .05 * sin(_t * 5)))

func _quang(p: Vector2, r: float, c: Color) -> void: draw_texture_rect(_tx.quang, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)

func _phong_() -> void:
	var st := s.st
	for f in range(st.tmin, st.tmax + 1): draw_texture(_tx.thang, Vector2(0, -f * H - 72))
	if not xem:
		for q in [[st.tmax + 1, st.tmax < 4], [st.tmin - 1, st.tmin > -4]]:
			if q[1]: _o_trong(Rect2(2, -q[0] * H - 70, 44, 76))
	for f in range(st.tmin, st.tmax + 1):
		for x in Sim.SO_O:
			var r := Rect2(Sim.X0 + x * Sim.RW, -f * H - 72, Sim.RW, H)
			var p := s.o(f, x)
			if not p:
				if not xem and s.xay_duoc(f, x): _o_trong(r.grow(-3))
				continue
			var can: bool = D.PHONG[p.loai].cho > 0 and not s.la_giuong(p) and s.lam_viec(p).is_empty()
			var sang := Color(.45, .42, .55) if p.hong else (Color(.66, .63, .74) if can else Color.WHITE)
			draw_texture(Pix.phong(p.loai, p.cap), r.position, sang)
			if p.hong:
				for i in 5: draw_texture_rect(_tx.quang, Rect2(r.position + Vector2(15 + i * 28, 40 - fmod(_t * 14 + i * 13, 44)), Vector2(26, 26)), false, Color(.12, .1, .12, .5))
			elif not can:
				for q in [[20, 20], [140, 20]]: _quang(r.position + Vector2(q[0], q[1]), 46, Color(1, .75, .4, .1 + .015 * sin(_t * 7 + x * 3 + q[0])))
				match p.loai:
					"mana", "enchant", "mtower": _quang(r.position + Vector2(80, 40), 70, Color(.5, .5, 1, .22 + .08 * sin(_t * 2.5)))
					"kitchen": _quang(r.position + Vector2(25, 62), 34, Color(1, .5, .15, .4 + .1 * sin(_t * 11)))
					"smith": _quang(r.position + Vector2(28, 58), 40, Color(1, .4, .1, .45 + .1 * sin(_t * 9)))
					"alchemy": _quang(r.position + Vector2(84, 44), 40, Color(.4, 1, .5, .22 + .08 * sin(_t * 3)))
			if p.loai in ["dining", "vip"]: _ban_ghe(p)
			if p.id == dang_chon: draw_rect(r.grow(-1), UI.GOLD, false, 2)
			if _giu and _keo and _o_tai(_chuot) == Vector2i(f, x): draw_rect(r.grow(-1), Color.WHITE, false, 2)
	# mái
	for x in range(-1, Sim.SO_O):
		for f in range(st.tmax, -1, -1):
			if x < 0 or s.o(f, x):
				var a := Rect2(0, -f * H - 92, 48, 22) if x < 0 else Rect2(Sim.X0 + x * Sim.RW, -f * H - 92, Sim.RW, 22)
				if x < 0 and f != st.tmax: break
				if x < 0: draw_texture_rect_region(_tx.mai, a, Rect2(0, 0, 48, 22))
				else: draw_texture(_tx.mai, a.position)
				break
	draw_rect(Rect2(-5, -st.tmax * H - 72, 5, st.tmax * H + 36), Color("4b2f22"))
	draw_texture(_tx.bien, Vector2(-96, -76))

func _o_trong(r: Rect2) -> void:
	draw_rect(r, Color(.1, .06, .1, .38))
	draw_rect(r, Color(UI.GOLD, .45), false, 1)
	var c := r.get_center()
	draw_rect(Rect2(c - Vector2(7, 1.5), Vector2(14, 3)), Color(UI.GOLD, .8))
	draw_rect(Rect2(c - Vector2(1.5, 7), Vector2(3, 14)), Color(UI.GOLD, .8))

func _ban_ghe(p: Dictionary) -> void:
	var y: float = -p.f * H
	for i in Sim.GHE[p.loai][p.cap - 1]:
		var x := Sim.x_ghe(p, i)
		var c := Pix.GO if p.loai == "dining" else Color("8a3a50")
		draw_rect(Rect2(x - 7, y - 17, 3, 17), c.darkened(.3))
		draw_rect(Rect2(x - 7, y - 8, 10, 3), c.darkened(.2))

func _ban_truoc(p: Dictionary) -> void:
	var y: float = -p.f * H
	for i in Sim.GHE[p.loai][p.cap - 1]:
		var x := Sim.x_ghe(p, i)
		draw_rect(Rect2(x + 1, y - 13, 15, 4), Color("1d1220"))
		draw_rect(Rect2(x + 2, y - 12, 13, 2), Color("c08552") if p.loai == "dining" else Color("f3ead8"))
		draw_rect(Rect2(x + 7, y - 9, 3, 9), Pix.GO.darkened(.25))

func _hinh(kh: Array, v: Dictionary, danh: bool, lech := 0.0) -> void:
	var f := 4 if danh else ((2 + int(_t * 7 + v.x * .05) % 2) if v.di else (int(_t * 1.6 + v.x) % 2))
	var t: Texture2D = kh[f]
	var a := t.get_size()
	var y: float = -v.h * H - a.y + 2 + lech
	if absf(v.h - roundf(v.h)) > .01: y -= 2
	draw_rect(Rect2(v.x - 8, -v.h * H - 1 + lech, 16, 2), Color(0, 0, 0, .25))
	draw_texture_rect(t, Rect2(roundf(v.x - a.x / 2), roundf(y), a.x * (1 if v.dir >= 0 else -1), a.y), false)

func _nguoi() -> void:
	for k in s.khach:
		var kh := Pix.quai("goblin") if k.loai == "monster" and k.hat % 2 else (Pix.quai("slime_s") if k.loai == "monster" else Pix.nguoi(Pix.khach(k.loai, k.hat)))
		if k.tt in ["goi", "doi", "san", "an"]: k.dir = 1
		_hinh(kh, k, false, -3.0 if k.tt in ["goi", "doi", "san", "an"] else 0.0)
	for p in s.st.ph.values(): if p.loai in ["dining", "vip"]: _ban_truoc(p)
	for k in s.khach: if k.tt == "an": draw_texture_rect(Pix.icon(k.mon), Rect2(k.x + 4, -k.h * H - 21, 10, 10), false)
	for c in s.st.nv.values():
		var v: Dictionary = s.vt[c.id]
		if c.di != "" and v.x < -225: continue
		if _giu and _keo and _giu.id == c.id: continue
		var p := s.noi(c)
		if p and s.la_giuong(p) and not v.di and absf(v.h - p.f) < .01 and not s.raid:     # nằm nghỉ
			var i := s.nguoi_o(p).find(c)
			draw_set_transform(size / 2 - tam * z + Vector2(Sim.X0 + p.x * Sim.RW + 10 + (i % 3) * 52 + (6 if i > 2 else 0), -p.f * H - 2) * z, -PI / 2, Vector2(z, z))
			draw_texture_rect_region(Pix.nguoi(c, true)[0], Rect2(6, -2, 26, 18), Rect2(3, 2, 26, 18))
			draw_set_transform(size / 2 - tam * z, 0, Vector2(z, z))
			continue
		var lam: bool = p and not s.raid and p.loai in ["dining", "kitchen", "bar", "vip", "reception", "farm", "workshop"] and c.di == ""
		_hinh(Pix.nguoi(c, lam), v, v.danh > 0)
		if v.viec and v.get("cam", false) and v.viec.mon != "": draw_texture_rect(Pix.icon(v.viec.mon), Rect2(v.x + 6 * v.dir - 5, -v.h * H - 22, 11, 11), false)
	if not s.raid: 
		if _giu and _keo: _ma_keo()
		return
	for q in s.raid.quai:
		_hinh(Pix.quai(q.k), q, q.danh > 0)
	for b in s.raid.ban:
		var a := Vector2(b.a[1], -b.a[0] * H - 16)
		var c := Vector2(b.b[1], -b.b[0] * H - 16)
		draw_line(a, c, Color("a98bff") if b.phep else Color("f3ead8"), 2 if b.phep else 1)
		if b.phep: _quang(c, 18, Color(.7, .5, 1, .8))
	if _giu and _keo: _ma_keo()

func _ma_keo() -> void:
	var w := vao(_chuot)
	draw_texture(Pix.nguoi(_giu)[1], w - Vector2(16, 26), Color(1, 1, 1, .9))

# ───────── lớp chữ, theo toạ độ màn hình ─────────
func _chu(p: Vector2, t: String, sz: int, c: Color, giua := true) -> void:
	var w := G.f_bold.get_string_size(t, 0, -1, sz).x
	var q := p - Vector2(w / 2 if giua else 0.0, 0)
	_lop.draw_string_outline(G.f_bold, q, t, 0, -1, sz, 5, Color(.08, .04, .08, c.a * .9))
	_lop.draw_string(G.f_bold, q, t, 0, -1, sz, c)

func _thanh(p: Vector2, w: float, v: float, c: Color) -> void:
	_lop.draw_rect(Rect2(p.x - w / 2 - 1, p.y - 1, w + 2, 6), Color(.08, .04, .08, .9))
	_lop.draw_rect(Rect2(p.x - w / 2, p.y, w * clampf(v, 0, 1), 4), c)

func _ve_lop() -> void:
	var sz := clampi(int(6.2 * z), 11, 17)
	_chu(ra(-50, -60), "Dungeon Restaurant", clampi(int(4.2 * z), 7, 18), Color("ffe9b8"))
	if not xem:
		for p in s.st.ph.values():
			var q := ra(Sim.X0 + p.x * Sim.RW + 5, -p.f * H - 72 + 5)
			if q.x > size.x or q.x < -Sim.RW * z or q.y < -20 or q.y > size.y: continue
			var n := s.cho(p)
			_chu(q + Vector2(2, sz), "%s  %s" % [D.PHONG[p.loai].ten, ["I", "II", "III"][p.cap - 1]], sz, Color(1, .95, .84, .95), false)
			if p.hong: _chu(ra(Sim.X0 + p.x * Sim.RW + 80, -p.f * H - 34), "HỎNG. Chạm để sửa", sz + 2, UI.DO.lightened(.2))
			elif n:
				var m := s.nguoi_o(p).size()
				_chu(ra(Sim.X0 + p.x * Sim.RW + 154, -p.f * H - 67) + Vector2(-10, sz), "%d/%d" % [m, n], sz, UI.DO.lightened(.2) if m == 0 and not s.la_giuong(p) else Color(1, .95, .84, .7))
			if p.hp < 1 and not p.hong: _thanh(ra(Sim.X0 + p.x * Sim.RW + 80, -p.f * H - 56), 90 * z / 2, p.hp, UI.DO)
		for q in [[s.st.tmax + 1, s.st.tmax < 4], [s.st.tmin - 1, s.st.tmin > -4]]:
			if q[1]: _chu(ra(24, -q[0] * H - 12), "Mở tầng", maxi(sz - 2, 10), UI.GOLD)
	for k in s.khach:
		if k.tt in ["cho", "goi", "doi", "san"]:
			var q := ra(k.x, -k.h * H - 40)
			_thanh(q, 11 * z, k.kien / k.km, UI.XANH if k.kien > k.km * .5 else (UI.GOLD if k.kien > k.km * .25 else UI.DO))
			if k.mon != "" and k.tt in ["doi", "san"]:
				_lop.draw_circle(q - Vector2(0, 6 * z), 6 * z, Color(1, .97, .9, .92) if k.tt == "doi" else Color("bfe8a0"))
				_lop.draw_texture_rect(Pix.icon(k.mon), Rect2(q - Vector2(5, 11) * z, Vector2(10, 10) * z), false)
			elif k.tt == "goi" and k.t < .1 and s.mon_co().is_empty(): _chu(q - Vector2(0, 5), "Hết món?", sz, UI.DO.lightened(.2))
	for c in s.st.nv.values():
		if c.di != "": continue
		var v: Dictionary = s.vt[c.id]
		var q := ra(v.x, -v.h * H - 38)
		var p := s.noi(c)
		var nam: bool = p and s.la_giuong(p) and not s.raid and not v.di
		if s.raid or c.hp < .95: if not nam: _thanh(q, 11 * z, c.hp, UI.XANH if c.hp > .4 else UI.DO)
		if nam: continue
		if c.thuong: _chu(q - Vector2(0, 4), "Bị thương", sz, UI.DO.lightened(.2))
		elif c.suc < .2 and not s.raid: _chu(q - Vector2(0, 4), "Mệt", sz, UI.LAM)
		elif z > 2.6 and not xem: _chu(q - Vector2(0, 4), c.ten, sz - 2, UI.PHAM[c.hang])
	if s.raid:
		for q in s.raid.quai: _thanh(ra(q.x, -q.h * H - 40), 13 * z, q.hp / q.max, UI.DO)
	if not xem:
		for b in bay: _chu(ra(b.x, -b.h * H - 40 - b.t * 22), b.c, sz + 2, Color(b.m, 1 - maxf(0, b.t - .6) * 2))
