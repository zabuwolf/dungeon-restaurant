class_name TranXem extends Control
## Màn chiến đấu: vẽ Tran, nút kỹ năng, kết quả.
var t: Tran
var ten := ""
var nen := Color("3a2d4a")
var xong_fn: Callable            # gọi một lần khi kết thúc, nhận Tran, trả về [tiêu đề, dòng mô tả]
var dong_fn: Callable
var toc := 1.0
var _bay: Array = []
var _ban: Array = []
var _nut: Array = []          # [đơn vị, thanh máu, thanh năng lượng, nút, khung]. Không dùng đơn vị làm khoá vì nội dung nó đổi liên tục
var _ket := false
var _tg := 0.0
var _rung := 0.0
var _dot := 1
var _lop := Control.new()
var _tieu := UI.lab("", 24, UI.GOLD, G.f_title)
var _han := UI.lab("", 18, UI.KEM, G.f_bold)

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_NEAREST
	G.music("nhac_dau")
	_lop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_lop.mouse_filter = MOUSE_FILTER_IGNORE
	_lop.texture_filter = TEXTURE_FILTER_LINEAR
	_lop.draw.connect(_ve_chu)
	add_child(_lop)
	var tr := UI.ngang(12)
	tr.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	tr.offset_left = 24 + G.le()
	tr.offset_right = -24 - G.le()
	tr.offset_top = 14
	add_child(tr)
	tr.add_child(_tieu)
	tr.add_child(UI.dan())
	tr.add_child(_han)
	var b := UI.btn("", func(): pass, 16, 150)
	var cap := func(): b.text = "Kỹ năng: " + ("Tự động" if t.tu_dong else "Tự bấm")
	cap.call()
	b.pressed.connect(func():
		t.tu_dong = not t.tu_dong
		cap.call())
	tr.add_child(b)
	var b2 := UI.btn("x1", func(): pass, 16, 54)
	b2.pressed.connect(func():
		toc = 1.0 if toc >= 3 else toc + 1
		b2.text = "x%d" % toc)
	tr.add_child(b2)
	var d := UI.ngang(10)
	d.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	d.grow_horizontal = GROW_DIRECTION_BOTH
	d.grow_vertical = GROW_DIRECTION_BEGIN
	d.offset_bottom = -16
	d.offset_top = -16
	add_child(d)
	for u in t.dv:
		if u.phe != 0: continue
		var p := UI.hop(Color(.12, .07, .12, .88), UI.VIEN, 8)
		var v := UI.doc(4)
		p.add_child(v)
		var h := UI.ngang(6)
		v.add_child(h)
		h.add_child(UI.anh(Pix.nguoi(u.ng)[0], Vector2(34, 36)))
		h.add_child(UI.lab(u.ten, 15, UI.PHAM[u.ng.hang], G.f_bold))
		var hp := UI.thanh(1, UI.XANH, 150, 8)
		var ng := UI.thanh(0, UI.LAM, 150, 6)
		v.add_child(hp)
		v.add_child(ng)
		var k := UI.btn(D.LOP[u.lop].kn[0], func(): u.bam = true, 15, 150)
		k.tooltip_text = D.LOP[u.lop].kn[1]
		v.add_child(k)
		d.add_child(p)
		_nut.append([u, hp, ng, k, p])

func _process(d: float) -> void:
	_tg += d
	_rung = maxf(0, _rung - d * 3)
	if not t.xong:
		var n := d * toc
		while n > 0 and not t.xong:
			t.buoc(minf(n, .05))
			n -= .05
	for e in t.sk:
		match e.k:
			"chu":
				_bay.append({"u": e.u, "x": e.u.x, "y": e.u.y, "s": e.s, "m": e.mau, "t": 0.0, "to": e.get("to", false), "dx": randf_range(-16, 16)})
				G.sfx("trung", -12)
			"kn":
				_bay.append({"u": e.u, "x": e.u.x, "y": e.u.y, "s": e.s, "m": Color("ffd0f5"), "t": -.5, "to": true, "dx": 0.0})
				_rung = .5
				G.sfx("phep", -4)
			"ban": _ban.append({"a": _cho(e.a) - Vector2(0, 55), "b": _cho(e.b) - Vector2(0, 55), "t": 0.0, "phep": e.phep})
			"dot": _dot += 1
	t.sk.clear()
	for b in _bay.duplicate():
		b.t += d
		if b.t > .9: _bay.erase(b)
	for b in _ban.duplicate():
		b.t += d * 5
		if b.t > 1: _ban.erase(b)
	_tieu.text = ten + ("   Đợt %d/%d" % [_dot, t.so_dot] if t.so_dot > 1 else "")
	_han.text = "Còn %s" % G.gio(t.han - t.t)
	for q in _nut:
		var u: Dictionary = q[0]
		q[1].value = u.hp / u.max
		q[2].value = u.nang
		q[3].disabled = u.nang < 1 or u.hp <= 0 or t.tu_dong
		q[4].modulate.a = 1.0 if u.hp > 0 else .45
	queue_redraw()
	_lop.queue_redraw()
	if t.xong and not _ket:
		_ket = true
		await get_tree().create_timer(.7).timeout
		_ket_qua()

func _ket_qua() -> void:
	var r: Array = xong_fn.call(t)
	G.sfx("thang" if t.thang else "thua")
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(cc)
	var p := UI.hop(UI.NEN, UI.GOLD, 28)
	cc.add_child(p)
	var v := UI.doc(14)
	p.add_child(v)
	var a := UI.lab(r[0], 40, UI.GOLD, G.f_title)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var b := UI.lab(r[1], 18, UI.KEM, null, 460)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	v.add_child(UI.btn("Tiếp tục", func():
		G.music("nhac_quan")
		dong_fn.call()
		queue_free(), 20, 300, true))

func _cho(u: Dictionary) -> Vector2: return Vector2(size.x * (.04 + .92 * u.x / 100.0), size.y * .5 + u.y * size.y * .085)

func _draw() -> void:
	var tr := nen.darkened(.55)
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, size.y * .5), Vector2(0, size.y * .5)], [tr, tr, nen, nen])
	for l in 3:          # ba dãy núi đá chồng nhau
		var pts := PackedVector2Array()
		for i in 49:
			var x := i / 48.0
			pts.append(Vector2(x * size.x, size.y * (.47 - (.27 - .075 * l) * (.55 + .28 * sin(x * 9 + l * 2.4) + .17 * absf(sin(x * 31 + l * 5))))))
		pts.append(Vector2(size.x, size.y * .48))
		pts.append(Vector2(0, size.y * .48))
		draw_colored_polygon(pts, nen.darkened(.46 - .11 * l))
	draw_rect(Rect2(0, size.y * .47, size.x, size.y), nen.darkened(.28))
	for i in 9: draw_rect(Rect2(0, size.y * .47 + i * i * 5, size.x, 2), nen.darkened(.4))
	for i in 24: draw_rect(Rect2(fmod(i * 197.0, size.x), size.y * (.5 + .4 * fmod(i * .37, 1.0)), 26 + i % 5 * 8, 5), nen.darkened(.2))
	var ds := t.dv.duplicate()
	ds.sort_custom(func(a, b): return a.y < b.y)
	var r := Vector2(sin(_tg * 60), cos(_tg * 47)) * _rung * 8
	for u in ds:
		var p := _cho(u) + r
		var kh: Array
		var sc := 3.6
		if u.has("boss"):
			kh = Pix.boss(u.boss)
			sc = 4.2
		elif u.has("quai"): kh = Pix.quai(u.quai)
		else: kh = Pix.nguoi(u.ng)
		var f := 0
		if kh.size() == 2: f = int(_tg * 2) % 2
		else: f = 4 if u.danh > 0 else (2 + int(_tg * 7) % 2 if u.di else int(_tg * 2 + u.x) % 2)
		var a: Vector2 = kh[f].get_size() * sc
		var chet: bool = u.hp <= 0
		draw_set_transform(p, 0, Vector2(1, .3))
		draw_circle(Vector2.ZERO, a.x * .34, Color(0, 0, 0, .3))
		draw_set_transform(Vector2.ZERO)
		if chet and u.phe == 1: continue
		var trai: bool = u.phe == 1 and not u.has("boss")
		var mau := Color(1, .45, .4) if u.dau > 0 else (Color(.6, .8, 1) if u.cham > 0 else Color.WHITE)
		if chet:
			draw_set_transform(p, -PI / 2)
			draw_texture_rect(kh[0], Rect2(-8, -a.y * .55, a.x, a.y), false, Color(.5, .5, .55, .8))
			draw_set_transform(Vector2.ZERO)
			continue
		draw_texture_rect(kh[f], Rect2(p.x - a.x / 2, p.y - a.y + 6, a.x * (-1 if trai else 1), a.y), false, mau)
	for b in _ban:
		var q: Vector2 = b.a.lerp(b.b, b.t)
		if b.phep:
			draw_texture_rect(Nha._tx.quang, Rect2(q - Vector2(26, 26), Vector2(52, 52)), false, Color(.75, .55, 1))
			draw_rect(Rect2(q - Vector2(5, 5), Vector2(10, 10)), Color.WHITE)
		else: draw_line(q, q - (b.b - b.a).normalized() * 34, Color("f3ead8"), 4)

func _ve_chu() -> void:
	for u in t.dv:
		if u.hp <= 0: continue
		var cao := 345.0 if u.has("boss") else 130.0
		var p := _cho(u) - Vector2(0, cao)
		if u.has("boss"): p = Vector2(size.x * .5, 92)
		var w := 520.0 if u.has("boss") else 70.0
		_lop.draw_rect(Rect2(p.x - w / 2 - 1, p.y - 1, w + 2, 9 if w < 100 else 18), Color(.08, .04, .08, .9))
		_lop.draw_rect(Rect2(p.x - w / 2, p.y, w * u.hp / u.max, 7 if w < 100 else 16), UI.XANH if u.phe == 0 else UI.DO)
		if u.has("boss"): _c(p + Vector2(0, 36), "%s   %s / %s" % [u.ten, G.so(u.hp), G.so(u.max)], 17, UI.KEM)
	for b in _bay:
		var p := _cho(b) - Vector2(-b.dx, 120 + maxf(b.t, 0) * 50)
		_c(p, b.s, 28 if b.to else 19, Color(b.m, 1 - maxf(0, b.t - .5) * 2.4))
func _c(p: Vector2, s: String, sz: int, c: Color) -> void:
	var w := G.f_bold.get_string_size(s, 0, -1, sz).x
	_lop.draw_string_outline(G.f_bold, p - Vector2(w / 2, 0), s, 0, -1, sz, 7, Color(.08, .04, .08, c.a))
	_lop.draw_string(G.f_bold, p - Vector2(w / 2, 0), s, 0, -1, sz, c)
