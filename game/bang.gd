class_name Bang extends PanelContainer
## Bảng lớn cho các tab: Nhân viên, Dungeon, Chiến đấu, Cửa hàng, Quản lý.
var tab := ""
var phu := ""                    # tab con
var ch: Choi
var s: Sim
var nv := ""                     # nhân viên đang xem
var loc := ""                    # lọc theo class
var xep := "hang"
var vung := "forest"
var thoi := 0
var mon := ""
var pb := "gold"
var kho := 0
var bo := "dragon"
var rloc := "sword"
var _than := UI.doc(10)
var _song: Array = []
var _ky := ""
var _dich: Array = []
var _cuon: Array = []
const PHU := {"cong": [["exp", "Expedition"], ["pb", "Daily Dungeon"]], "danh": [["raid", "Monster Raid"], ["arena", "Arena 3v3"], ["boss", "Raid Boss"]], "tui": [["hang", "Hàng hoá"], ["tuyen", "Tuyển dụng"], ["arena", "Đổi Arena Coin"]], "quanly": [["nv", "Nhiệm vụ"], ["menu", "Thực đơn"], ["mt", "Ma thuật"], ["ren", "Trang bị"], ["nghien", "Nghiên cứu"], ["huong", "Hướng phát triển"]]}
const TEN := {"nguoi": "Nhân viên", "cong": "Dungeon", "danh": "Chiến đấu", "tui": "Cửa hàng", "quanly": "Quản lý quán"}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	offset_left = 40 + G.le()
	offset_right = -40 - G.le()
	offset_top = 64
	offset_bottom = -78
	add_theme_stylebox_override("panel", UI.sb(Color(.14, .09, .13, .985), 8, UI.VIEN, 1, 18))
	if phu == "" and PHU.has(tab): phu = PHU[tab][0][0]
	if nv == "" or not s.st.nv.has(nv): nv = s.st.nv.keys()[0] if s.st.nv.size() else ""
	add_child(_than)
	ve()

func ve() -> void:
	var cu := []
	for c in _cuon: cu.append(c.scroll_vertical if is_instance_valid(c) else 0)
	_cuon.clear()
	_song.clear()
	UI.xoa(_than)
	var h := UI.ngang(8)
	h.add_child(UI.lab(TEN[tab], 30, UI.GOLD, G.f_title))
	var c := Control.new()
	c.custom_minimum_size.x = 14
	h.add_child(c)
	for q in PHU.get(tab, []):
		h.add_child(UI.btn(q[1], func():
			phu = q[0]
			_cuon.clear()
			ve(), 15, 0, phu == q[0]))
	h.add_child(UI.dan())
	h.add_child(UI.btn("✕", func(): ch.mo_tab("nha"), 16, 42))
	_than.add_child(h)
	call("_" + tab)
	_ky = ky()
	for i in mini(cu.size(), _cuon.size()):
		var sc: ScrollContainer = _cuon[i]
		sc.set_deferred.call_deferred("scroll_vertical", cu[i])

func ky() -> String:
	var a := [s.st.nv.size(), s.st.exps.size(), s.st.cap, s.st.ngay, s.st.sk, s.raid.is_empty()]
	for e in s.st.exps: a.append([e.xong, e.log.size()])
	if tab == "nguoi" and s.st.nv.has(nv):
		var c: Dictionary = s.st.nv[nv]
		a.append([c.cap, c.tb, c.cay, c.bac, c.phong, c.giuong, c.di, c.thuong])
	return str(a)
## Gọi 4 lần mỗi giây: vẽ lại khi dữ liệu đổi, còn số chạy thì chỉ đổi chữ.
func theo_doi() -> void:
	for q in _song: if is_instance_valid(q[0]): q[0].text = q[1].call()
	if _ky != ky() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): ve()

func cuon(v: Control) -> ScrollContainer:
	var sc := UI.cuon(v)
	_cuon.append(sc)
	return sc
func song(l: Control, f: Callable) -> Control:
	l.text = f.call()
	_song.append([l, f])
	return l
func gia_nut(ten: String, g: Dictionary, fn: Callable, w := 0, mo := true) -> Button:
	var b := UI.btn(ten + (": " if ten != "" else "") + Sim.ke(g), func():
		fn.call()
		if is_inside_tree(): ve(), 15, w, true)
	b.disabled = not mo or not s.co(g)
	return b
func khoa(cap: int, ten: String) -> bool:
	if s.st.cap >= cap: return false
	_than.add_child(UI.lab("%s mở ở nhà hàng cấp %d. Hoàn thành các mục tiêu bên trái màn hình Nhà hàng để lên cấp." % [ten, cap], 18, UI.MO, null, 700))
	return true

# ───────── Nhân viên ─────────
func _viec(c: Dictionary) -> String:
	if c.di != "": return "Expedition"
	if c.thuong: return "Bị thương"
	if c.giuong != "" and s.st.ph.has(c.giuong): return "Nghỉ ở " + D.PHONG[s.st.ph[c.giuong].loai].ten
	return D.PHONG[s.st.ph[c.phong].loai].ten if s.st.ph.has(c.phong) else "Đang rảnh"

func _nguoi() -> void:
	var h := UI.ngang(18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	_than.add_child(h)
	var trai := UI.doc(8)
	trai.size_flags_horizontal = SIZE_FILL
	trai.custom_minimum_size.x = 350
	h.add_child(trai)
	var l := UI.ngang(4)
	trai.add_child(l)
	for q in [["", "Tất cả"], ["warrior", "Warrior"], ["magician", "Magician"], ["thief", "Thief"], ["hunter", "Hunter"]]:
		l.add_child(UI.btn(q[1], func():
			loc = q[0]
			ve(), 12, 0, loc == q[0]))
	var l2 := UI.ngang(4)
	trai.add_child(l2)
	l2.add_child(UI.lab("Xếp theo", 13, UI.MO))
	for q in [["hang", "Độ hiếm"], ["cap", "Cấp"], ["suc", "Lực chiến"], ["viec", "Công việc"]]:
		l2.add_child(UI.btn(q[1], func():
			xep = q[0]
			ve(), 12, 0, xep == q[0]))
	var ds: Array = s.st.nv.values().filter(func(c): return loc == "" or c.lop == loc)
	match xep:
		"hang": ds.sort_custom(func(a, b): return a.hang * 1000 + a.cap > b.hang * 1000 + b.cap)
		"cap": ds.sort_custom(func(a, b): return a.cap > b.cap)
		"suc": ds.sort_custom(func(a, b): return s.suc(a) > s.suc(b))
		"viec": ds.sort_custom(func(a, b): return _viec(a) < _viec(b))
	var v := UI.doc(5)
	trai.add_child(cuon(v))
	for c in ds:
		var b := UI.btn("", func():
			nv = c.id
			ve())
		b.custom_minimum_size.y = 54
		if c.id == nv: b.add_theme_stylebox_override("normal", UI.sb(Color("5d3a3c"), 5, UI.GOLD, 1, 8))
		var hh := UI.ngang(8)
		hh.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 5)
		hh.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(hh)
		hh.add_child(UI.anh(Pix.nguoi(c)[0], Vector2(40, 42)))
		var vv := UI.doc(0)
		vv.mouse_filter = MOUSE_FILTER_IGNORE
		hh.add_child(vv)
		vv.add_child(UI.lab("%s  %s" % [c.ten, D.HANG[c.hang]], 15, UI.PHAM[c.hang], G.f_bold))
		vv.add_child(UI.lab("%s cấp %d, %s" % [D.LOP[c.lop].ten, c.cap, _viec(c)], 12, UI.MO))
		hh.add_child(UI.lab(str(int(s.suc(c))), 15, UI.GOLD, G.f_bold))
		v.add_child(b)
	if not s.st.nv.has(nv): return
	var c: Dictionary = s.st.nv[nv]
	var p := UI.doc(10)
	h.add_child(cuon(p))
	var d := UI.ngang(16)
	p.add_child(d)
	var kh := UI.hop(D.LOP[c.lop].mau.darkened(.45), UI.PHAM[c.hang], 6)
	kh.add_child(UI.anh(Pix.nguoi(c)[0], Vector2(108, 114)))
	d.add_child(kh)
	var tt := UI.doc(3)
	d.add_child(tt)
	tt.add_child(UI.lab(c.ten + "  " + "★".repeat(c.bac), 26, UI.PHAM[c.hang], G.f_title))
	tt.add_child(UI.lab("%s, %s %s. %s" % [D.HANG_TEN[c.hang], D.TOC[c.toc].ten, D.LOP[c.lop].ten, D.LOP[c.lop].he], 15))
	tt.add_child(UI.lab("Cấp %d/%d" % [c.cap, s.tran_cap(c)] + ("" if c.cap >= s.tran_cap(c) else "   %d/%d XP" % [c.xp, Sim.xp_can(c.cap)]), 14, UI.MO))
	var b3 := UI.ngang(12)
	tt.add_child(b3)
	for q in [["Máu", c.hp, UI.XANH], ["Sức", c.suc, UI.LAM], ["Vui", c.vui / 100.0, UI.GOLD]]:
		b3.add_child(UI.lab(q[0], 13, UI.MO))
		b3.add_child(UI.thanh(q[1], q[2], 90))
	tt.add_child(UI.lab("%s. Lương %d Gold mỗi ngày." % [_viec(c), s.luong(c)], 14))
	var nt := UI.ngang(8)
	p.add_child(nt)
	nt.add_child(UI.btn("Tự trang bị tốt nhất", func():
		s.tu_deo(c)
		ve(), 15))
	if c.hp < 1 or c.thuong: nt.add_child(gia_nut("Hồi máu", {"potion": 1}, func(): s.uong_potion(c)))
	if c.bac < 4: nt.add_child(gia_nut("Thăng bậc" if c.cap >= s.tran_cap(c) else "Thăng bậc ở cấp %d" % s.tran_cap(c), s.gia_bac(c), func(): s.len_bac(c), 0, c.cap >= s.tran_cap(c)))
	if s.st.nv.size() > 2 and c.di == "" and not s.raid: nt.add_child(UI.btn("Cho nghỉ việc", func(): ch.hoi("Cho %s nghỉ việc?" % c.ten, "Nhân viên rời quán vĩnh viễn. Trang bị được trả về túi.", "Cho nghỉ", func():
		s.sa_thai(c)
		nv = s.st.nv.keys()[0]
		ve()), 15))
	var hai := UI.ngang(22)
	p.add_child(hai)
	# chỉ số
	var a := UI.doc(4)
	hai.add_child(a)
	a.add_child(UI.lab("Chỉ số", 17, UI.GOLD, G.f_bold))
	for k in D.CHI:
		var x := UI.ngang(8)
		x.add_child(UI.lab(k, 15, UI.GOLD if k == D.LOP[c.lop].chinh else UI.KEM, G.f_bold, 18))
		x.add_child(UI.lab(D.CHI_TEN[k], 14, UI.KEM, null, 96))
		x.add_child(UI.thanh(s.chi(c, k) / 20.0, UI.GOLD if k == D.LOP[c.lop].chinh else Color("b98a6a"), 110))
		x.add_child(UI.lab("%.0f" % s.chi(c, k), 14, UI.KEM, G.f_bold))
		a.add_child(x)
	var dd := s.dau(c)
	a.add_child(UI.lab("Lực chiến %d" % dd.suc, 17, UI.GOLD, G.f_bold))
	a.add_child(UI.lab("HP %d, sát thương %d, giáp %d, kháng phép %d\nChí mạng %d%%, né %d%%, %.1f đòn mỗi giây" % [dd.hp, dd.atk, dd.def, dd.res, dd.crit * 100, dd.ne * 100, dd.spd], 13, UI.MO, null, 300))
	# trang bị
	var e := UI.doc(5)
	hai.add_child(e)
	e.add_child(UI.lab("Trang bị (chạm để đổi)", 17, UI.GOLD, G.f_bold))
	for o in D.O_DO:
		var t: Dictionary = s.st.tb.get(c.tb.get(o, ""), {})
		var b := UI.btn("%s: %s" % [D.O_DO[o], Sim.ten_tb(t) if t else "trống"], func(): _chon_tb(c, o), 14, 270)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if t:
			b.add_theme_color_override("font_color", UI.PHAM[t.q])
			b.icon = Pix.icon2(t.loai)
			b.texture_filter = TEXTURE_FILTER_NEAREST
			b.tooltip_text = mo_tb(t)
		e.add_child(b)
	# đặc điểm
	p.add_child(UI.lab("Đặc điểm", 17, UI.GOLD, G.f_bold))
	p.add_child(UI.lab("%s: %s" % [D.TOC[c.toc].ten, D.TOC[c.toc].mo], 14, UI.KEM, null, -1))
	p.add_child(UI.lab("Kỹ năng %s: %s" % D.LOP[c.lop].kn, 14, UI.KEM, null, -1))
	for q in c.tinh: p.add_child(UI.lab("%s: %s" % D.TINH[q], 14, UI.KEM, null, -1))
	if c.hang == 4: p.add_child(UI.lab("%s: %s" % D.DOC_QUYEN[c.lop], 14, UI.PHAM[4], null, -1))
	for q in s.st.nv.values(): if q.id != c.id and s.bond(c.id, q.id): p.add_child(UI.lab("Bạn thân với %s: làm chung phòng hiệu suất +%d%%." % [q.ten, 5 * s.bond(c.id, q.id)], 14, UI.LAM, null, -1))
	# cây kỹ năng
	p.add_child(UI.lab("Cây kỹ năng, còn %d điểm (mỗi 3 cấp được 1 điểm)" % s.diem_cay(c), 17, UI.GOLD, G.f_bold))
	var g := UI.ngang(14)
	p.add_child(g)
	for n in D.CAY:
		var x := UI.doc(5)
		g.add_child(x)
		x.add_child(UI.lab(D.CAY[n][0], 14, UI.MO))
		for i in 3:
			var q: Array = D.CAY[n][1][i]
			var b := UI.btn("%s%s: %s" % ["✓ " if c.cay[n] > i else "", q[0], q[1]], func():
				if s.hoc(c, n): G.sfx("unlock", -4)
				ve(), 13, 0, c.cay[n] == i and s.diem_cay(c) > 0)
			b.disabled = c.cay[n] != i or s.diem_cay(c) <= 0
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			if c.cay[n] > i: b.add_theme_color_override("font_disabled_color", UI.XANH)
			x.add_child(b)

func mo_tb(t: Dictionary) -> String:
	var a := []
	var m: float = 1 + .12 * t.cong
	for q in [["atk", "Sát thương"], ["giap", "Giáp"], ["khang", "Kháng phép"], ["hp", "HP"]]: if t[q[0]] > 0: a.append("%s +%d" % [q[1], t[q[0]] * m])
	for k in t.chi: a.append("%s +%d" % [D.CHI_TEN[k], t.chi[k]])
	return D.VK_MO[t.loai] + ". " + ", ".join(a)

func _chon_tb(c: Dictionary, o: String) -> void:
	var v := ch._hop(D.O_DO[o], "")
	var ds := []
	for t in s.st.tb.values():
		var oo: String = D.VK[t.loai][1]
		if (oo == o or (oo == "acc" and o.begins_with("acc"))) and t.ai != c.id: ds.append(t)
	ds.sort_custom(func(a, b): return s.diem_tb(a, c) > s.diem_tb(b, c))
	var l := UI.doc(5)
	var sc := UI.cuon(l)
	sc.custom_minimum_size = Vector2(620, 320)
	v.add_child(sc)
	if ds.is_empty(): l.add_child(UI.lab("Chưa có món nào hợp ô này. Rèn ở Blacksmith, mua ở Cửa hàng hoặc tìm trong Dungeon.", 16, UI.MO, null, 600))
	for t in ds:
		l.add_child(the_tb(t, [UI.btn("Đeo", func():
			if c.tb.has(o): s.thao(c, c.tb[o])
			if t.ai != "" and s.st.nv.has(t.ai): s.thao(s.st.nv[t.ai], t.id)
			c.tb[o] = t.id
			t.ai = c.id
			G.sfx("pickup", -4)
			ch._dong_hop()
			ve(), 14, 70, true)]))
	if c.tb.has(o): v.add_child(UI.btn("Tháo món đang đeo", func():
		s.thao(c, c.tb[o])
		ch._dong_hop()
		ve(), 16))
	v.add_child(UI.btn("Đóng", ch._dong_hop, 16))

func the_tb(t: Dictionary, nut: Array) -> Control:
	var p := UI.hop(UI.NEN2, UI.PHAM[t.q].darkened(.35), 7)
	var h := UI.ngang(10)
	p.add_child(h)
	h.add_child(UI.anh(Pix.icon(t.loai), Vector2(36, 36)))
	var v := UI.doc(0)
	h.add_child(v)
	v.add_child(UI.lab("%s  (%s)%s" % [Sim.ten_tb(t), D.HANG_TEN[t.q], ", %s đang đeo" % s.st.nv[t.ai].ten if s.st.nv.has(t.ai) else ""], 15, UI.PHAM[t.q], G.f_bold))
	v.add_child(UI.lab(mo_tb(t), 12, UI.MO, null, -1))
	for b in nut: h.add_child(b)
	return p

# ───────── chọn đội ─────────
func doi(k: String, toi_da: int) -> Array:
	if not s.st.doi_hinh.has(k): s.st.doi_hinh[k] = []
	var a: Array = s.st.doi_hinh[k]
	for i in a.duplicate(): if not s.st.nv.has(i) or not s.ranh(s.st.nv[i]): a.erase(i)
	while a.size() > toi_da: a.pop_back()
	return a

func chon_doi(cha: Control, k: String, toi_da: int, hang: Array = []) -> void:
	var a := doi(k, toi_da)
	var l := UI.ngang(8)
	cha.add_child(l)
	l.add_child(UI.lab("Đội %d/%d, lực chiến %d" % [a.size(), toi_da, s.suc_doi(a)], 17, UI.GOLD, G.f_bold))
	l.add_child(UI.dan())
	l.add_child(UI.btn("Chọn mạnh nhất", func():
		var ds: Array = s.st.nv.values().filter(func(c): return s.ranh(c) and c.suc > .3 and c.hp > .4)
		ds.sort_custom(func(x, y): return s.suc(x) > s.suc(y))
		a.clear()
		for c in ds.slice(0, toi_da): a.append(c.id)
		_xep_hang(a)
		ve(), 13))
	l.add_child(UI.btn("Bỏ chọn", func():
		a.clear()
		ve(), 13))
	if hang and a.size():
		var hh := UI.ngang(6)
		cha.add_child(hh)
		for i in a.size():
			var i2: int = i
			hh.add_child(UI.btn("%s: %s%s" % [hang[mini(i, hang.size() - 1)], s.st.nv[a[i]].ten, "  ◀" if i > 0 else ""], func():
				if i2 > 0:
					var x = a[i2]
					a[i2] = a[i2 - 1]
					a[i2 - 1] = x
					ve(), 13))
	var g := UI.luoi(3, 6)
	cha.add_child(cuon(g))
	var ds: Array = s.st.nv.values()
	ds.sort_custom(func(x, y): return s.suc(x) > s.suc(y))
	for c in ds:
		var co: bool = c.id in a
		var b := UI.btn("", func():
			if co: a.erase(c.id)
			elif a.size() < toi_da: a.append(c.id)
			else: ch.tin("Đội đã đủ người.", "xau")
			ve())
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(170, 56)
		b.disabled = not s.ranh(c)
		if co: b.add_theme_stylebox_override("normal", UI.sb(Color("5d3a3c"), 5, UI.GOLD, 2, 8))
		var h := UI.ngang(6)
		h.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 4)
		h.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(h)
		h.add_child(UI.anh(Pix.nguoi(c)[0], Vector2(38, 42)))
		var v := UI.doc(0)
		v.mouse_filter = MOUSE_FILTER_IGNORE
		h.add_child(v)
		v.add_child(UI.lab("%s  %d" % [c.ten, s.suc(c)], 13, UI.PHAM[c.hang], G.f_bold))
		v.add_child(UI.lab("%s %d" % [D.LOP[c.lop].ten, c.cap], 12, UI.MO))
		v.add_child(UI.lab(_viec(c) if not s.ranh(c) else "Máu %d%%, sức %d%%" % [c.hp * 100, c.suc * 100], 11, UI.MO if c.suc > .3 and c.hp > .4 else UI.DO.lightened(.2)))
		g.add_child(b)
func _xep_hang(a: Array) -> void:
	var t := {"warrior": 0, "thief": 1, "magician": 2, "hunter": 3}
	a.sort_custom(func(x, y): return t[s.st.nv[x].lop] < t[s.st.nv[y].lop])

func hai_cot(w := 430) -> Array:
	var h := UI.ngang(20)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	_than.add_child(h)
	var a := UI.doc(8)
	a.size_flags_horizontal = SIZE_FILL
	a.custom_minimum_size.x = w
	var b := UI.doc(8)
	h.add_child(a)
	h.add_child(b)
	return [a, b]

# ───────── Dungeon ─────────
func _cong() -> void:
	if phu == "exp": _exp()
	else: _pb()

func _exp() -> void:
	if khoa(4, "Dungeon Expedition"): return
	var cc := hai_cot(440)
	var v := UI.doc(7)
	cc[0].add_child(cuon(v))
	for e in s.st.exps:
		var p := UI.hop(UI.NEN2, UI.GOLD if e.xong else UI.VIEN, 10)
		v.add_child(p)
		var x := UI.doc(4)
		p.add_child(x)
		x.add_child(UI.lab(D.VUNG[e.vung].ten, 17, UI.GOLD, G.f_bold))
		var ten := []
		for i in e.doi: if s.st.nv.has(i): ten.append(s.st.nv[i].ten)
		x.add_child(UI.lab(", ".join(ten), 13, UI.MO, null, 400))
		for l in e.log.slice(-5): x.add_child(UI.lab(l, 13, UI.KEM, null, 400))
		if e.xong:
			x.add_child(UI.lab("Thu được: " + Sim.ke(e.thu) + (", " + Sim.ten_tb(s.st.tb[e.tb]) if e.has("tb") and s.st.tb.has(e.tb) else ""), 14, UI.XANH, null, 400))
			x.add_child(UI.btn("Nhận chiến lợi phẩm", func():
				s.nhan_exp(e)
				ve(), 15, 0, true))
		else: x.add_child(song(UI.lab("", 15, UI.LAM, G.f_bold), func(): return "Còn %s" % G.gio(e.con)))
	v.add_child(UI.lab("Khu vực", 17, UI.GOLD, G.f_bold))
	for k in D.VUNG:
		var q: Dictionary = D.VUNG[k]
		var mo: bool = s.st.cap >= q.cap
		var b := UI.btn("", func():
			vung = k
			ve())
		b.disabled = not mo
		b.custom_minimum_size.y = 58
		b.add_theme_stylebox_override("normal", UI.sb(q.mau.darkened(.4), 5, UI.GOLD if vung == k else UI.VIEN, 2 if vung == k else 1, 8))
		var x := UI.doc(0)
		x.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 7)
		x.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(x)
		x.add_child(UI.lab("%s   %s" % [q.ten, "nguy hiểm: %s, lực chiến %d" % [q.nguy.to_lower(), q.suc] if mo else "mở ở cấp %d" % q.cap], 14, UI.KEM if mo else UI.MO, G.f_bold))
		x.add_child(UI.lab(", ".join(q.loot.keys().map(func(i): return Sim.TEN_TN.get(i, D.NL.get(i, i)))), 12, UI.MO))
		v.add_child(b)
	var r: Control = cc[1]
	r.add_child(UI.lab("Đội đi %s  (%d/%d đội đang đi)" % [D.VUNG[vung].ten, s.st.exps.size(), s.so_doi()], 17, UI.KEM, G.f_bold))
	var t := UI.ngang(6)
	r.add_child(t)
	t.add_child(UI.lab("Thời lượng", 14, UI.MO))
	for i in 3: t.add_child(UI.btn("%s, %s" % [D.THOI[i][1], G.gio(D.THOI[i][0] * (.8 if s.mt("cong") else 1.0))], func():
		thoi = i
		ve(), 13, 0, thoi == i))
	var m := UI.ngang(6)
	r.add_child(m)
	m.add_child(UI.lab("Bữa ăn mang theo", 14, UI.MO))
	m.add_child(UI.btn("Không", func():
		mon = ""
		ve(), 13, 0, mon == ""))
	for k in s.mon_co(): m.add_child(_nut_mon(k))
	chon_doi(r, "exp", 4)
	var sd := s.suc_doi(doi("exp", 4))
	var tl := sd / float(D.VUNG[vung].suc)
	r.add_child(UI.lab("Khuyến nghị lực chiến %d. %s" % [D.VUNG[vung].suc, "Đội thừa sức." if tl >= 1.25 else ("Đội vừa sức." if tl >= .9 else "Đội còn yếu: ít chiến lợi phẩm và dễ bị thương.")], 14, UI.XANH if tl >= .9 else UI.DO.lightened(.2)))
	r.add_child(UI.btn("Khởi hành", func():
		var l := s.gui(vung, thoi, doi("exp", 4), mon)
		if l != "": ch.tin(l, "xau")
		else: s.st.doi_hinh.exp = []
		ve(), 18, 0, true))

func _nut_mon(k: String) -> Button:
	var b := UI.btn("", func():
		mon = k
		ve(), 13, 42, mon == k)
	b.icon = Pix.icon2(k)
	b.texture_filter = TEXTURE_FILTER_NEAREST
	b.tooltip_text = "%s: %s" % [D.MON[k].ten, "hồi đầy sức cho cả đội" if D.MON[k].buff == "suc" else "%s +3 khi gặp sự kiện" % D.CHI_TEN[D.MON[k].buff]]
	return b

func _pb() -> void:
	if khoa(8, "Daily Dungeon"): return
	var cc := hai_cot(440)
	var v := UI.doc(7)
	cc[0].add_child(cuon(v))
	v.add_child(UI.lab("Còn %d lượt hôm nay. Thua không mất lượt." % s.st.ngay.pb, 15, UI.KEM, G.f_bold))
	for k in D.PHO_BAN:
		var q: Array = D.PHO_BAN[k]
		v.add_child(UI.btn("%s: %s%s" % [q[0], q[1], "   đã vượt " + D.KHO[s.sao_pb(k) - 1] if s.sao_pb(k) else ""], func():
			pb = k
			kho = mini(kho, s.sao_pb(k))
			ve(), 15, 0, pb == k))
	if s.st.ngay.pb <= 0: v.add_child(gia_nut("Thêm 1 lượt (%d/3)" % s.st.ngay.mua, {"gem": 20}, func():
		if s.tra({"gem": 20}):
			s.st.ngay.pb += 1
			s.st.ngay.mua += 1, 0, s.st.ngay.mua < 3))
	var r: Control = cc[1]
	var h := UI.ngang(6)
	r.add_child(h)
	for i in 5:
		var b := UI.btn(D.KHO[i], func():
			kho = i
			ve(), 14, 0, kho == i)
		b.disabled = i > s.sao_pb(pb)
		h.add_child(b)
	r.add_child(UI.lab("Thưởng: %s%s. Khuyến nghị lực chiến %d." % [Sim.ke(s.pb_thuong(pb, kho)), " và 2 trang bị" if pb == "armory" else "", s.suc_pb(kho)], 15, UI.KEM, null, -1))
	chon_doi(r, "pb", 4)
	var n := UI.ngang(8)
	r.add_child(n)
	var b := UI.btn("Vào phó bản", func():
		var a := doi("pb", 4)
		if a.is_empty():
			ch.tin("Chưa chọn đội.", "xau")
			return
		var k := pb
		var d := kho
		ch.danh(s.pb_tran(k, d, a), "%s, %s" % [D.PHO_BAN[k][0], D.KHO[d]], Color("4a3d5c"), func(t): return ["Chiến thắng!" if t.thang else "Thất bại", _thuong(s.pb_xong(k, d, t.thang)) if t.thang else "Đội cần mạnh hơn. Lượt chơi được giữ lại."]), 18, 220, true)
	b.disabled = s.st.ngay.pb <= 0
	n.add_child(b)
	if s.sao_pb(pb) > kho:
		var b2 := UI.btn("Auto Clear", func():
			ch.thong("Auto Clear", "Nhận: " + _thuong(s.pb_xong(pb, kho, true)))
			ve(), 18, 160)
		b2.disabled = s.st.ngay.pb <= 0
		n.add_child(b2)

func _thuong(r: Dictionary) -> String:
	var a := {}
	var t := []
	for k in r:
		if str(k).begins_with("tb"): t.append("%s (%s)" % [Sim.ten_tb(s.st.tb[r[k]]), D.HANG_TEN[s.st.tb[r[k]].q]])
		else: a[k] = r[k]
	return "Nhận " + ", ".join(([Sim.ke(a)] if a else []) + t) + "."

# ───────── Chiến đấu ─────────
func _danh() -> void: call("_t_" + phu)

func _t_raid() -> void:
	if khoa(5, "Monster Raid"): return
	var v := UI.doc(10)
	_than.add_child(cuon(v))
	v.add_child(song(UI.lab("", 18, UI.KEM, G.f_bold), func(): return "Quái đang tấn công! Đóng bảng này để chỉ huy." if s.raid else "Đã đẩy lùi %d đợt. Trinh sát báo: đợt tiếp theo trong khoảng %d giờ nữa." % [s.st.dem.get("raid", 0), maxi(1, int(ceilf(s.st.raid_toi / 6) * 6))]))
	v.add_child(UI.lab("Khi có báo động, khách sơ tán và bạn có 10 giây để kéo nhân viên vào vị trí. Nhân viên đánh quái trong phòng mình đứng; người ở Guard Room hoặc được kéo tới sẽ đuổi theo quái. Mất 3 phòng hoặc hết giờ là thất bại.", 15, UI.MO, null, -1))
	var b := UI.btn("Dụ quái tới ngay", func():
		ch.mo_tab("nha")
		s.bat_raid(), 16, 240, true)
	b.size_flags_horizontal = SIZE_SHRINK_BEGIN
	b.disabled = not s.raid.is_empty()
	v.add_child(b)
	v.add_child(UI.lab("Quái đã biết", 17, UI.GOLD, G.f_bold))
	var g := UI.luoi(3)
	v.add_child(g)
	var mo := {"goblin": "Yếu nhưng đi theo đàn.", "skeleton": "Giáp dày, sợ phép.", "slime": "Chết thì tách làm hai.", "orc": "Sát thương cao.", "wolf": "Rất nhanh, áp sát ngay.", "mimic": "Giả làm rương, hiện ra ngay trong phòng.", "mage": "Bắn phép từ xa.", "troll": "Máu nhiều và tự hồi phục.", "demon": "Phép cực mạnh."}
	for k in D.QUAI:
		var q: Dictionary = D.QUAI[k]
		var p := UI.hop()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_child(p)
		var h := UI.ngang(8)
		p.add_child(h)
		var biet: bool = s.st.cap >= q.cap
		var a := UI.anh(Pix.quai(k)[0], Vector2(60, 56))
		if not biet: a.modulate = Color(0, 0, 0, .7)
		h.add_child(a)
		var x := UI.doc(0)
		h.add_child(x)
		x.add_child(UI.lab(q.ten if biet else "Chưa gặp", 15, UI.KEM, G.f_bold))
		x.add_child(UI.lab(mo[k] if biet else "Xuất hiện từ cấp %d." % q.cap, 13, UI.MO, null, -1))

func _t_arena() -> void:
	if khoa(7, "Arena 3v3"): return
	var cc := hai_cot(440)
	var v: Control = cc[0]
	var h := s.hang_arena()
	v.add_child(UI.lab("Hạng %s (%s)" % [D.RANG_VN[h], D.RANG[h]], 22, UI.GOLD, G.f_title))
	v.add_child(UI.lab("%d điểm%s. %d Arena Coin." % [s.st.arena.diem, ", lên hạng ở %d" % ((h + 1) * 200) if h < 7 else "", s.st.coin], 15))
	v.add_child(UI.lab("Đối thủ do máy điều khiển, mạnh dần theo điểm hạng của bạn.", 13, UI.MO, null, 420))
	if _dich.is_empty(): _dich = s.arena_dich()
	for d in _dich:
		var p := UI.hop()
		v.add_child(p)
		var x := UI.ngang(8)
		p.add_child(x)
		for c in d.doi:
			var a := UI.anh(Pix.nguoi(c)[0], Vector2(42, 46))
			a.tooltip_text = "%s cấp %d" % [D.LOP[c.lop].ten, c.cap]
			x.add_child(a)
		var y := UI.doc(0)
		x.add_child(y)
		y.add_child(UI.lab(d.ten, 15, UI.KEM, G.f_bold))
		y.add_child(UI.lab("Lực chiến %d, thắng +%d điểm" % [d.suc, d.diem], 13, UI.MO))
		x.add_child(UI.btn("Đấu", func():
			var a := doi("arena", 3)
			if a.size() < 3:
				ch.tin("Cần chọn đủ 3 người.", "xau")
				return
			ch.danh(s.arena_tran(a, d), "Arena: " + d.ten, Color("6a4a3a"), func(t):
				_dich = []
				return ["Chiến thắng!" if t.thang else "Thất bại", ("+%d điểm hạng. " % d.diem if t.thang else "−12 điểm hạng. ") + _thuong(s.arena_xong(d, t.thang))]), 16, 80, true))
	v.add_child(UI.btn("Tìm đối thủ khác", func():
		_dich = []
		ve(), 14))
	cc[1].add_child(UI.lab("Người đứng trước đỡ đòn cho người phía sau. Chạm vào tên để đưa lên một bậc.", 14, UI.MO, null, -1))
	chon_doi(cc[1], "arena", 3, ["Trước", "Giữa", "Sau"])

func _t_boss() -> void:
	if khoa(9, "Raid Boss"): return
	var cc := hai_cot(470)
	var v := UI.doc(6)
	cc[0].add_child(cuon(v))
	for k in D.BOSS:
		var q: Dictionary = D.BOSS[k]
		var tt := s.boss_tt(k)
		var b := UI.btn("", func():
			bo = k
			ve())
		b.custom_minimum_size.y = 76
		b.add_theme_stylebox_override("normal", UI.sb(q.mau.darkened(.55), 5, UI.GOLD if bo == k else UI.VIEN, 2 if bo == k else 1, 8))
		var h := UI.ngang(8)
		h.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 6)
		h.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(h)
		h.add_child(UI.anh(Pix.boss(k)[0], Vector2(80, 64)))
		var x := UI.doc(2)
		x.mouse_filter = MOUSE_FILTER_IGNORE
		h.add_child(x)
		x.add_child(UI.lab("%s, bậc %d" % [q.ten, tt.bac + 1], 15, UI.KEM, G.f_bold))
		x.add_child(UI.lab(q.mo, 12, UI.MO))
		x.add_child(UI.thanh(tt.hp / s.boss_max(k), UI.DO, 260))
		v.add_child(b)
	if s.st.boss_diem.size():
		v.add_child(UI.lab("Kỷ lục sát thương của bạn", 16, UI.GOLD, G.f_bold))
		for i in s.st.boss_diem.size(): v.add_child(UI.lab("%d. %s: %s  (%s)" % [i + 1, D.BOSS[s.st.boss_diem[i].k].ten, G.so(s.st.boss_diem[i].st), s.st.boss_diem[i].ngay], 14))
	var r: Control = cc[1]
	r.add_child(UI.lab("Còn %d lượt hôm nay. Mỗi lượt 60 giây, HP của Boss được giữ lại giữa các lượt." % s.st.ngay.boss, 15, UI.KEM, null, -1))
	chon_doi(r, "boss", 6, ["Trước", "Trước", "Giữa", "Giữa", "Sau", "Sau"])
	var b := UI.btn("Thách đấu %s" % D.BOSS[bo].ten, func():
		var a := doi("boss", 6)
		if a.is_empty():
			ch.tin("Chưa chọn đội.", "xau")
			return
		var k := bo
		ch.danh(s.boss_tran(k, a), D.BOSS[k].ten, D.BOSS[k].mau.darkened(.3), func(t):
			var r2 := s.boss_xong(k, t)
			return ["Đã hạ %s!" % D.BOSS[k].ten if t.thang else "Hết lượt", "Gây %s sát thương. %s" % [G.so(t.st_boss), _thuong(r2)]]), 18, 0, true)
	b.disabled = s.st.ngay.boss <= 0
	r.add_child(b)

# ───────── Cửa hàng ─────────
func _tui() -> void:
	if phu == "tuyen": _tuyen()
	else: _hang(Sim.HANG_BAN if phu == "hang" else Sim.HANG_ARENA)

func _hang(ds: Array) -> void:
	if phu == "arena": _than.add_child(UI.lab("Đang có %d Arena Coin." % s.st.coin, 16))
	elif s.st.sk == "doan": _than.add_child(UI.lab("Merchant Caravan đang ghé quán: giá Gold giảm 40%.", 16, UI.XANH))
	var nl := UI.ngang(14)
	_than.add_child(nl)
	for k in D.NL:
		nl.add_child(UI.anh(Pix.icon(k), Vector2(22, 22)))
		nl.add_child(UI.lab("%s %d" % [D.NL[k], s.st.nl[k]], 14, UI.MO))
	nl.add_child(UI.anh(Pix.icon("potion"), Vector2(22, 22)))
	nl.add_child(UI.lab("Potion %d" % s.st.potion, 14, UI.MO))
	var g := UI.luoi(4)
	_than.add_child(cuon(g))
	for q in ds:
		var p := UI.hop()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_child(p)
		var v := UI.doc(6)
		p.add_child(v)
		v.add_child(UI.anh(Pix.icon(q.ic), Vector2(54, 54)))
		var l := UI.lab(q.ten, 16, UI.KEM, G.f_bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		if q.get("cap", 0) > s.st.cap: v.add_child(UI.lab("Mở ở cấp %d" % q.cap, 14, UI.MO))
		else: v.add_child(gia_nut("", s.gia_ban(q), func():
			var r := s.mua(q)
			if r != "": ch.tin("Đã mua " + r + ".", "tot")))

func _tuyen() -> void:
	if khoa(3, "Tuyển dụng"): return
	var cc := hai_cot(480)
	var v: Control = cc[0]
	if not s.co_phong("recruit"):
		v.add_child(UI.lab("Hãy xây Recruitment Room trước.", 17, UI.DO.lightened(.2)))
		return
	v.add_child(UI.lab("Nhân viên %d/%d chỗ ở" % [s.st.nv.size(), s.tran_nv()], 16, UI.KEM, G.f_bold))
	for ve_ in [false, true]:
		var p := UI.hop(UI.NEN2, UI.GOLD if ve_ else UI.VIEN, 14)
		v.add_child(p)
		var x := UI.doc(6)
		p.add_child(x)
		x.add_child(UI.lab("Tuyển bằng vé" if ve_ else "Tuyển thường", 20, UI.GOLD, G.f_title))
		var a: Array = D.TI_LE_VE if ve_ else D.TI_LE_VANG
		var h := UI.ngang(10)
		x.add_child(h)
		for i in 5: h.add_child(UI.lab("%s %s%%" % [D.HANG[i], str(a[i])], 14, UI.PHAM[i], G.f_bold))
		x.add_child(gia_nut("Tuyển", {"ticket": 1} if ve_ else {"gold": s.gia_tuyen()}, func():
			var c := s.tuyen(ve_)
			if c: _moi = c.id, 0, s.st.nv.size() < s.tran_nv()))
	v.add_child(UI.lab("Chắc chắn nhận SSR trở lên sau tối đa %d lần tuyển nữa." % (40 - s.st.pity), 14, UI.MO))
	v.add_child(UI.lab("Khách quý hài lòng và người được cứu trong Dungeon cũng có thể xin vào làm.", 14, UI.MO, null, 460))
	if not s.st.nv.has(_moi): return
	var c: Dictionary = s.st.nv[_moi]
	var p := UI.hop(D.LOP[c.lop].mau.darkened(.5), UI.PHAM[c.hang], 20)
	cc[1].add_child(p)
	var x := UI.doc(6)
	p.add_child(x)
	x.add_child(UI.anh(Pix.nguoi(c)[0], Vector2(190, 200)))
	for q in [[c.ten, 30, UI.PHAM[c.hang], G.f_title], ["%s %s, %s" % [D.TOC[c.toc].ten, D.LOP[c.lop].ten, D.HANG_TEN[c.hang]], 17, UI.KEM, G.f_bold], ["   ".join(D.CHI.map(func(k): return "%s %d" % [k, c.goc[k]])), 16, UI.GOLD, G.f_bold], ["\n".join(c.tinh.map(func(k): return "%s: %s" % D.TINH[k])), 14, UI.MO, null]]:
		var l := UI.lab(q[0], q[1], q[2], q[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		x.add_child(l)
	x.add_child(UI.btn("Xem hồ sơ", func(): ch.mo_tab("nguoi", c.id), 15))
var _moi := ""

# ───────── Quản lý ─────────
func _quanly() -> void: call("_q_" + phu)

func _q_nv() -> void:
	var v := UI.doc(8)
	_than.add_child(cuon(v))
	v.add_child(UI.lab("Nhiệm vụ hôm nay", 17, UI.GOLD, G.f_bold))
	for i in D.NHIEM_VU.size():
		var q := s.nhiem_vu(i)
		var p := UI.hop()
		v.add_child(p)
		var h := UI.ngang(12)
		p.add_child(h)
		h.add_child(UI.lab(q.ten, 16, UI.KEM, null, -1))
		h.add_child(UI.thanh(q.co / float(q.can), UI.XANH, 160))
		h.add_child(UI.lab("%d/%d" % [q.co, q.can], 15, UI.MO))
		var b := UI.btn("Đã nhận" if q.xong else "Nhận %d Gem" % q.gem, func():
			s.nhan_nv(i)
			ve(), 14, 120, true)
		b.disabled = q.xong or q.co < q.can
		h.add_child(b)
	v.add_child(UI.lab("Sổ quán", 17, UI.GOLD, G.f_bold))
	var d: Dictionary = s.st.dem
	v.add_child(UI.lab("Tổng lương mỗi ngày: %d Gold. Thu gần đây khoảng %d Gold mỗi giờ.\nĐã phục vụ %d khách, %d khách bỏ về, tổng thu %s Gold.\n%d Expedition, %d Raid đẩy lùi, %d trận Arena thắng, %d Daily Dungeon." % [s.tong_luong(), s.st.thu_gio, d.get("khach", 0), d.get("bo", 0), G.so(d.get("thu", 0)), d.get("exp", 0), d.get("raid", 0), d.get("arena", 0), d.get("phoban", 0)], 15, UI.KEM, null, -1))

func _q_menu() -> void:
	var g := UI.luoi(2)
	_than.add_child(UI.lab("Tắt món để dành nguyên liệu. Khách được ăn món ưa thích sẽ hài lòng hơn.", 15, UI.MO))
	_than.add_child(cuon(g))
	for k in D.MON:
		var m: Dictionary = D.MON[k]
		var mo: bool = s.st.cap >= m.cap and (not m.has("congthuc") or s.st.congthuc)
		var p := UI.hop()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_child(p)
		var h := UI.ngang(12)
		p.add_child(h)
		var a := UI.anh(Pix.icon(k), Vector2(54, 54))
		if not mo: a.modulate = Color(.3, .3, .3)
		h.add_child(a)
		var v := UI.doc(1)
		h.add_child(v)
		v.add_child(UI.lab("%s   %d Gold" % [m.ten, m.gia], 16, UI.KEM, G.f_bold))
		v.add_child(UI.lab("%d Food, %d Water%s" % [m.food, m.water, ", 1 %s (còn %d)" % [D.NL[m.nl], s.st.nl[m.nl]] if m.has("nl") else ""], 13, UI.MO))
		v.add_child(UI.lab("Khách thích: " + ", ".join(m.thich.map(func(i): return D.KHACH[i].ten)), 13, UI.MO, null, -1))
		if mo: h.add_child(UI.btn("Đang bán" if s.st.menu[k] else "Tạm ngưng", func():
			s.st.menu[k] = not s.st.menu[k]
			ve(), 14, 110, s.st.menu[k]))
		else: h.add_child(UI.lab("Cấp %d" % m.cap if s.st.cap < m.cap else "Hạ Ancient Dragon\nđể học công thức", 13, UI.MO))

func _q_mt() -> void:
	if khoa(2, "Hệ thống ma thuật"): return
	var v := UI.doc(8)
	_than.add_child(v)
	v.add_child(song(UI.lab("", 16, UI.KEM, G.f_bold), func():
		var r := s.san_luong()
		return "Mana %d. Sản xuất %.0f mỗi giờ, tiêu thụ %.0f mỗi giờ." % [s.st.mana, r.mana, r.tieu]))
	v.add_child(UI.lab("Khi Mana cạn, các hệ thống này ngừng và phòng ma thuật giảm hiệu suất.", 14, UI.MO))
	for k in D.MA_THUAT:
		var q: Array = D.MA_THUAT[k]
		var p := UI.hop()
		v.add_child(p)
		var h := UI.ngang(12)
		p.add_child(h)
		h.add_child(UI.anh(Pix.icon("mana"), Vector2(36, 36)))
		var x := UI.doc(0)
		h.add_child(x)
		x.add_child(UI.lab(q[0], 16, UI.KEM, G.f_bold))
		x.add_child(UI.lab("%s Tốn %d Mana mỗi giờ." % [q[3], q[1]], 14, UI.MO))
		var b := UI.btn(("Đang bật" if s.st.mt.get(k, false) else "Đang tắt") if s.st.cap >= q[2] else "Cấp %d" % q[2], func():
			s.st.mt[k] = not s.st.mt.get(k, false)
			ve(), 14, 110, s.st.mt.get(k, false))
		b.disabled = s.st.cap < q[2]
		h.add_child(b)

func _q_ren() -> void:
	var cc := hai_cot(400)
	var v: Control = cc[0]
	v.add_child(UI.lab("Rèn trang bị", 18, UI.GOLD, G.f_bold))
	var lo := s.phong_loai("smith")
	if not lo or s.hs_phong(lo) <= 0: v.add_child(UI.lab("Cần Blacksmith (cấp 6) có Warrior đang làm việc.", 14, UI.MO, null, 380))
	var g := UI.luoi(6, 6)
	v.add_child(g)
	for k in D.VK:
		var b := UI.btn("", func():
			rloc = k
			ve(), 14, 56, rloc == k)
		b.custom_minimum_size.y = 52
		b.icon = Pix.icon2(k)
		b.expand_icon = true
		b.texture_filter = TEXTURE_FILTER_NEAREST
		b.tooltip_text = D.VK[k][0]
		g.add_child(b)
	v.add_child(UI.lab("%s: %s." % [D.VK[rloc][0], D.VK_MO[rloc]], 15, UI.KEM, null, 380))
	v.add_child(gia_nut("Rèn", s.gia_ren(), func():
		var t := s.ren(rloc)
		if t: ch.tin("Rèn được %s (%s)." % [Sim.ten_tb(t), D.HANG_TEN[t.q]], "tot"), 0, not lo.is_empty() and s.hs_phong(lo) > 0))
	v.add_child(UI.lab("Phẩm chất tốt hơn khi thợ rèn giỏi hơn và phòng cấp cao hơn.", 13, UI.MO, null, 380))
	var r: Control = cc[1]
	r.add_child(UI.lab("Túi trang bị %d/%d" % [s.st.tb.size(), s.tran_tb()], 18, UI.GOLD, G.f_bold))
	var ph := s.phong_loai("enchant")
	var co: bool = not ph.is_empty() and s.hs_phong(ph) > 0
	if not co: r.add_child(UI.lab("Cường hoá cần Enchanting Room (cấp 8) có Magician.", 13, UI.MO))
	var l := UI.doc(5)
	r.add_child(cuon(l))
	var ds: Array = s.st.tb.values()
	ds.sort_custom(func(a, b): return a.q * 100 + a.cong > b.q * 100 + b.cong)
	for t in ds:
		var nut := []
		if co and t.cong < 10: nut.append(gia_nut("+%d (%d%%)" % [t.cong + 1, s.ti_le_cuong(t) * 100], s.gia_cuong(t), func():
			var k := s.cuong(t)
			if k >= 0: ch.tin("Cường hoá thành công!" if k else "Cường hoá thất bại, vật phẩm vẫn nguyên.", "tot" if k else "xau")))
		if t.ai == "": nut.append(UI.btn("Rã", func():
			s.ra_da(t.id)
			ve(), 13, 46))
		l.add_child(the_tb(t, nut))

func _q_nghien() -> void:
	if khoa(5, "Nghiên cứu"): return
	_than.add_child(song(UI.lab("", 16, UI.KEM, G.f_bold), func(): return "Đang có %d điểm, thêm %.1f mỗi giờ từ Research Room." % [s.st.rp, s.san_luong().rp]))
	var g := UI.luoi(2)
	_than.add_child(cuon(g))
	for k in D.NGHIEN:
		var q: Array = D.NGHIEN[k]
		var p := UI.hop()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_child(p)
		var h := UI.ngang(10)
		p.add_child(h)
		var v := UI.doc(0)
		h.add_child(v)
		v.add_child(UI.lab(q[0], 16, UI.KEM, G.f_bold))
		v.add_child(UI.lab(q[1], 14, UI.MO))
		var co: bool = s.st.nghien.has(k)
		var b := UI.btn("Đã xong" if co else "%d điểm" % q[2], func():
			if not s.nghien(k): ch.tin("Chưa đủ điểm nghiên cứu.", "xau")
			ve(), 14, 110, true)
		b.disabled = co
		h.add_child(b)

func _q_huong() -> void:
	if khoa(6, "Hướng phát triển"): return
	_than.add_child(UI.lab("Chọn một hướng cho quán. Lần đầu miễn phí, đổi hướng tốn 2000 Gold.", 15, UI.MO))
	for k in D.HUONG:
		var q: Array = D.HUONG[k]
		var p := UI.hop(UI.NEN2, UI.GOLD if s.st.huong == k else UI.VIEN)
		_than.add_child(p)
		var h := UI.ngang(10)
		p.add_child(h)
		var v := UI.doc(0)
		h.add_child(v)
		v.add_child(UI.lab(q[0], 17, UI.KEM, G.f_bold))
		v.add_child(UI.lab(q[1], 14, UI.MO))
		var b := UI.btn("Đang theo" if s.st.huong == k else "Chọn", func():
			s.chon_huong(k)
			ve(), 14, 110, true)
		b.disabled = s.st.huong == k
		h.add_child(b)
