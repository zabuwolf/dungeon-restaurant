class_name Choi extends Control
## Màn chơi chính: chạy Sim, HUD, bảng phòng, thanh tab, thông báo.
var s: Sim
var nha: Nha
var toc := 1
var dung := false
var bang: Bang                   # bảng tab đang mở
var chien: TranXem               # trận đang đánh
var _song: Array = []            # [nhãn, hàm trả chữ] cập nhật liên tục ở HUD
var _song_p: Array = []          # như trên, của bảng phòng
var _mt := UI.doc(5)
var _ben := PanelContainer.new() # bảng phòng bên phải
var _cho_xay := Vector2i.ZERO
var _loai_ben := ""              # "", phong, xay
var _tin := UI.doc(6)
var _xin := PanelContainer.new()
var _raid := PanelContainer.new()
var _raid_chu := UI.lab("", 18, UI.KEM, G.f_bold)
var _luu := 0.0
var _cham_ := 0.0
var _ky := ""
var _tab := {}
var _menu: Control
const TAB := [["nha", "Nhà hàng"], ["nguoi", "Nhân viên"], ["cong", "Dungeon"], ["danh", "Chiến đấu"], ["tui", "Cửa hàng"]]

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	G.music("nhac_quan")
	nha = Nha.new()
	nha.s = s
	add_child(nha)
	s.bao.connect(tin)
	s.tieng.connect(func(n): G.sfx(n, -10.0 if n in ["xu", "chem", "trung"] else -3.0))
	nha.chon_phong.connect(mo_phong)
	nha.chon_o.connect(func(f, x): mo_xay(f, x))
	nha.chon_nv.connect(func(c): mo_tab("nguoi", c.id))
	nha.mo_tang.connect(func(len_):
		hoi("Mở thêm một tầng %s?" % ("trên" if len_ else "hầm"), "Giá %s Gold." % G.so(s.gia_tang()), "Mở tầng", func(): s.mo_tang(len_)))
	nha.tha.connect(func(c, p): phan(c, p))
	_hud()
	var vang := {}
	if s.st.luc > 0: vang = s.offline(Time.get_unix_time_from_system() - s.st.luc)
	if vang.size() > 1:
		var g: float = vang.giay
		vang.erase("giay")
		thong("Chào mừng trở lại", "Bạn đã vắng mặt %d phút. Quán vẫn làm việc và thu được:\n\n%s" % [int(g / 60), Sim.ke(vang)])
	elif s.st.luc == 0 and s.st.dem.is_empty():
		thong("Khai trương!", "Bốn Adventurer đã nhận lời làm việc cho bạn: hai người phục vụ trong Dining Hall, hai người nấu ở Kitchen.\n\nKhách sẽ tự tìm tới. Hãy nhìn bảng Mục tiêu bên trái để biết cần làm gì. Chạm vào một phòng để nâng cấp hoặc đổi người, chạm vào ô có dấu + để xây phòng mới.")

# ───────── HUD ─────────
func _hud() -> void:
	var le := G.le()
	var tr := PanelContainer.new()
	tr.add_theme_stylebox_override("panel", UI.sb(Color(.11, .07, .11, .92), 0, Color.TRANSPARENT, 0, 8))
	tr.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	add_child(tr)
	var h := UI.ngang(13)
	tr.add_child(h)
	if le > 0: _dem(h, le)
	for k in ["gold", "mana", "food", "water", "mat", "gem", "ticket"]:
		var o := UI.ngang(5)
		o.tooltip_text = Sim.TEN_TN[k]
		o.mouse_filter = MOUSE_FILTER_PASS
		o.add_child(UI.anh(Pix.icon(k), Vector2(24, 24)))
		var l := UI.lab("", 16, UI.KEM, G.f_bold)
		o.add_child(l)
		h.add_child(o)
		_song.append([l, func():
			var v: float = s.st[k]
			if k in ["mana", "food", "water"]: l.add_theme_color_override("font_color", UI.DO.lightened(.2) if v < 15 else UI.KEM)
			return G.so(v) + ("/" + G.so(s.tran(k)) if k in ["mana", "food", "water"] else "")])
	h.add_child(UI.dan())
	var rp := UI.ngang(5)
	rp.add_child(UI.anh(Pix.icon("rep"), Vector2(24, 24)))
	var rl := UI.lab("", 16, UI.GOLD, G.f_bold)
	rp.add_child(rl)
	h.add_child(rp)
	_song.append([rl, func(): return "Reputation %d" % s.st.rep])
	var nl := UI.lab("", 16, UI.KEM, G.f_bold)
	h.add_child(nl)
	_song.append([nl, func(): return "Nhân viên %d/%d" % [s.st.nv.size(), s.tran_nv()]])
	var gl := UI.lab("", 16, UI.MO, G.f_bold)
	h.add_child(gl)
	_song.append([gl, func(): return "Ngày %d, %02d:00" % [int(s.st.t / 24) + 1, int(fmod(s.st.t, 24))]])
	var bd := UI.btn("II", func(): pass, 15, 40)
	bd.pressed.connect(func(): dung = not dung)
	h.add_child(bd)
	_song.append([bd, func(): return "▶" if dung else "II"])
	var bt := UI.btn("x1", func(): toc = {1: 2, 2: 4, 4: 1}[toc], 15, 46)
	h.add_child(bt)
	_song.append([bt, func(): return "x%d" % toc])
	h.add_child(UI.btn("Menu", menu, 15, 62))
	if le > 0: _dem(h, le)
	# mục tiêu
	var p := UI.hop(Color(.11, .07, .11, .86), UI.VIEN, 12)
	p.custom_minimum_size.x = 272
	p.size_flags_vertical = SIZE_SHRINK_BEGIN
	p.add_child(_mt)
	var cot := VBoxContainer.new()         # cột cao hết màn hình để khung tự co theo nội dung
	cot.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE)
	cot.offset_left = 14 + le
	cot.offset_right = 286 + le
	cot.offset_top = 66
	cot.mouse_filter = MOUSE_FILTER_IGNORE
	cot.add_child(p)
	add_child(cot)
	# tin nhắn
	_tin.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_tin.grow_horizontal = GROW_DIRECTION_BOTH
	_tin.offset_top = 66
	_tin.mouse_filter = MOUSE_FILTER_IGNORE
	_tin.alignment = BoxContainer.ALIGNMENT_BEGIN
	# tab
	var td := PanelContainer.new()
	td.add_theme_stylebox_override("panel", UI.sb(Color(.11, .07, .11, .94), 8, UI.VIEN, 1, 6))
	td.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	td.grow_horizontal = GROW_DIRECTION_BOTH
	td.grow_vertical = GROW_DIRECTION_BEGIN
	td.offset_bottom = -10
	td.offset_top = -10
	var th := UI.ngang(6)
	td.add_child(th)
	for q in TAB:
		var b := UI.btn(q[1], func(): mo_tab(q[0]), 17, 146)
		b.icon = Pix.icon2(q[0])
		b.texture_filter = TEXTURE_FILTER_NEAREST
		b.add_theme_constant_override("icon_max_width", 32)
		b.custom_minimum_size.y = 48
		th.add_child(b)
		_tab[q[0]] = b
	# bảng phòng
	_ben.set_anchors_and_offsets_preset(PRESET_RIGHT_WIDE)
	_ben.offset_left = -366 - le
	_ben.offset_right = -12 - le
	_ben.offset_top = 62
	_ben.offset_bottom = -78
	_ben.add_theme_stylebox_override("panel", UI.sb(Color(.14, .09, .13, .96), 8, UI.VIEN, 1, 14))
	_ben.visible = false
	add_child(_ben)
	# báo động raid
	_raid.add_theme_stylebox_override("panel", UI.sb(Color(.4, .09, .08, .94), 8, UI.DO, 2, 12))
	_raid.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	_raid.grow_horizontal = GROW_DIRECTION_BOTH
	_raid.grow_vertical = GROW_DIRECTION_BEGIN
	_raid.offset_bottom = -84
	_raid.offset_top = -84
	_raid.visible = false
	var rh := UI.ngang(14)
	_raid.add_child(rh)
	_raid_chu.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rh.add_child(_raid_chu)
	rh.add_child(UI.btn("Tổng động viên", func(): s.tong_dong_vien(), 16, 150, true))
	add_child(_raid)
	# người xin việc
	_xin.add_theme_stylebox_override("panel", UI.sb(Color(.14, .09, .13, .96), 8, UI.GOLD, 1, 12))
	_xin.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	_xin.grow_vertical = GROW_DIRECTION_BEGIN
	_xin.offset_left = 14 + le
	_xin.offset_bottom = -84
	_xin.offset_top = -84
	_xin.visible = false
	add_child(_xin)
	add_child(td)
	_tin.z_index = 20
	add_child(_tin)

func _dem(h: Control, w: float) -> void:
	var c := Control.new()
	c.custom_minimum_size.x = w
	h.add_child(c)

func _process(d: float) -> void:
	if chien == null and not dung and _menu == null:
		var n := d * toc
		while n > 0:
			s.buoc(minf(n, .05))
			n -= .05
	for a in [_song, _song_p]:
		for q in a: if is_instance_valid(q[0]): q[0].text = q[1].call()
	_cham_ -= d
	if _cham_ <= 0:
		_cham_ = .25
		_cap_nhat()
	_luu += d
	if _luu > 15:
		_luu = 0
		s.luu()
	for k in _tab: _tab[k].modulate = Color.WHITE if (bang and bang.tab == k) or (not bang and k == "nha") else Color(.78, .74, .74)

func _cap_nhat() -> void:
	# mục tiêu
	var mt := s.muc_tieu()
	var ky := str([s.st.cap, mt, s.st.sk])
	if ky != _ky:
		_ky = ky
		UI.xoa(_mt)
		_mt.add_child(UI.lab("Nhà hàng cấp %d" % s.st.cap, 20, UI.GOLD, G.f_title))
		for q in mt:
			var h := UI.ngang(8)
			h.add_child(UI.lab("✓" if q.xong else "○", 15, UI.XANH if q.xong else UI.MO, null, 0))
			h.add_child(UI.lab(q.ten, 15, UI.MO if q.xong else UI.KEM, null, -1))
			if q.can > 1 and not q.xong: h.add_child(UI.lab("%s/%s" % [G.so(q.co), G.so(q.can)], 15, UI.MO))
			_mt.add_child(h)
		if s.len_duoc(): _mt.add_child(UI.btn("Lên cấp %d" % (s.st.cap + 1), func():
			var c: int = s.st.cap + 1
			if s.len_cap(): thong("Nhà hàng cấp %d" % c, "Mở khoá: %s.\n\nThưởng %d Gold, 10 Gem%s." % [D.MO_KHOA.get(c, "sức chứa lớn hơn"), 80 * c, ", 1 vé tuyển" if c % 2 == 0 else ""]), 17, 0, true))
		else: _mt.add_child(UI.lab("Cấp sau mở: " + D.MO_KHOA.get(s.st.cap + 1, "sức chứa lớn hơn"), 13, UI.MO, null, 246))
		if s.st.sk != "": _mt.add_child(UI.lab("%s: %s" % D.SU_KIEN_QUAN[s.st.sk], 14, UI.LAM, null, 246))
		_mt.add_child(UI.btn("Quản lý quán", func(): mo_tab("quanly"), 15))
	# raid
	_raid.visible = not s.raid.is_empty()
	if s.raid:
		_raid_chu.text = "Quái tới cửa sau %d giây. Kéo nhân viên vào vị trí!" % ceilf(s.raid.t) if s.raid.tt == "bao" else "Còn %d quái. Phòng hỏng %d/3. Kéo nhân viên tới chỗ cần giữ." % [s.raid.quai.size() + s.raid.cho.size(), s.raid.pha]
	# xin việc
	if s.st.xin.is_empty(): _xin.visible = false
	elif not _xin.visible:
		_xin.visible = true
		UI.xoa(_xin)
		var c: Dictionary = s.st.xin
		var v := UI.doc(6)
		_xin.add_child(v)
		v.add_child(UI.lab("Xin vào làm", 14, UI.MO))
		var h := UI.ngang(8)
		v.add_child(h)
		h.add_child(UI.anh(Pix.nguoi(c)[0], Vector2(52, 56)))
		var v2 := UI.doc(0)
		h.add_child(v2)
		v2.add_child(UI.lab(c.ten, 18, UI.PHAM[c.hang], G.f_bold))
		v2.add_child(UI.lab("%s %s, %s" % [D.TOC[c.toc].ten, D.LOP[c.lop].ten, D.HANG_TEN[c.hang]], 14))
		var b := UI.ngang(6)
		v.add_child(b)
		b.add_child(UI.btn("Nhận", func():
			if s.st.nv.size() >= s.tran_nv(): tin("Hết chỗ ở. Xây hoặc nâng cấp Bedroom trước.", "xau")
			else: s.nhan_xin(true), 15, 90, true))
		b.add_child(UI.btn("Từ chối", func(): s.nhan_xin(false), 15, 90))
	if _loai_ben == "phong":
		if not s.st.ph.has(nha.dang_chon): dong_ben()
		elif _ky_phong() != _ben.get_meta("ky", ""): _ve_phong()
	if bang: bang.theo_doi()

func tin(chu: String, loai := "tin") -> void:
	if G.bot == "sim": return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.sb(Color(.12, .08, .12, .94), 5, {"tot": UI.XANH, "xau": UI.DO, "raid": UI.DO}.get(loai, UI.VIEN), 1, 8))
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = SIZE_SHRINK_CENTER
	var l := UI.lab(chu, 16, UI.KEM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if G.f_body.get_string_size(chu, 0, -1, 16).x > 520:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 520
	p.add_child(l)
	_tin.add_child(p)
	while _tin.get_child_count() > 4:
		var c := _tin.get_child(0)
		_tin.remove_child(c)
		c.queue_free()
	var t := p.create_tween()
	t.tween_interval(4.5 if loai != "raid" else 6.5)
	t.tween_property(p, "modulate:a", 0.0, .5)
	t.tween_callback(p.queue_free)

# ───────── hộp thoại ─────────
func _hop(ten: String, chu: String) -> VBoxContainer:
	var c := ColorRect.new()
	c.color = Color(.05, .03, .06, .78)
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.z_index = 30
	add_child(c)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.add_child(cc)
	var p := UI.hop(UI.NEN, UI.GOLD, 26)
	cc.add_child(p)
	var v := UI.doc(14)
	p.add_child(v)
	v.add_child(UI.lab(ten, 32, UI.GOLD, G.f_title))
	if chu != "": v.add_child(UI.lab(chu, 18, UI.KEM, null, 500))
	v.set_meta("c", c)
	_menu = c
	return v
func _dong_hop() -> void:
	if _menu: _menu.queue_free()
	_menu = null
func thong(ten: String, chu: String) -> void:
	if G.bot in ["ui", "fps"]: return
	_dong_hop()
	_hop(ten, chu).add_child(UI.btn("Đã hiểu", _dong_hop, 18, 260, true))
func hoi(ten: String, chu: String, nut: String, fn: Callable) -> void:
	_dong_hop()
	var v := _hop(ten, chu)
	v.add_child(UI.btn(nut, func():
		_dong_hop()
		fn.call(), 18, 300, true))
	v.add_child(UI.btn("Huỷ", _dong_hop, 18, 300))
func menu() -> void:
	_dong_hop()
	var v := _hop("Tạm dừng", "")
	v.add_child(UI.btn("Tiếp tục", _dong_hop, 18, 400, true))
	UI.cai_dat(v)
	v.add_child(UI.btn("Lưu và về màn hình chính", func():
		s.luu()
		get_parent().menu(), 18, 400))

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or chien: return
	match e.keycode:
		KEY_ESCAPE:
			if _menu: _dong_hop()
			elif bang: mo_tab("nha")
			elif _ben.visible: dong_ben()
			else: menu()
		KEY_SPACE: dung = not dung
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: if not _menu: mo_tab(TAB[e.keycode - KEY_1][0])

# ───────── tab ─────────
func mo_tab(k: String, them := "") -> void:
	if bang:
		remove_child(bang)
		bang.queue_free()
		bang = null
	if k == "nha": return
	dong_ben()
	bang = Bang.new()
	bang.tab = k
	bang.ch = self
	bang.s = s
	if k == "nguoi" and them != "": bang.nv = them
	elif them != "": bang.phu = them
	add_child(bang)
	move_child(bang, _xin.get_index() + 1)

func danh(t: Tran, ten: String, mau: Color, xong_fn: Callable) -> void:
	chien = TranXem.new()
	chien.t = t
	chien.ten = ten
	chien.nen = mau
	chien.z_index = 25
	chien.xong_fn = xong_fn
	chien.dong_fn = func():
		chien = null
		s.luu()
		if bang: bang.ve()
	add_child(chien)

func phan(c: Dictionary, p: Dictionary) -> void:
	var l := s.phan_cong(c, p)
	if l != "":
		tin(l, "xau")
		G.sfx("error", -4)
	else: G.sfx("pickup", -6)
	if _loai_ben == "phong": _ve_phong()

# ───────── bảng phòng ─────────
func dong_ben() -> void:
	_ben.visible = false
	_loai_ben = ""
	nha.dang_chon = ""
	_song_p.clear()
func mo_phong(p: Dictionary) -> void:
	if p.is_empty():
		dong_ben()
		return
	nha.dang_chon = p.id
	_loai_ben = "phong"
	_ve_phong()
func _ky_phong() -> String:
	var p: Dictionary = s.st.ph[nha.dang_chon]
	var a := []
	for c in s.nguoi_o(p): a.append([c.id, c.giuong, c.di, c.thuong])
	return str([p.cap, p.hong, p.hp < 1, a, s.raid.is_empty(), s.st.cap])

func _khung_ben(ten: String, mo: String) -> VBoxContainer:
	UI.xoa(_ben)
	_song_p.clear()
	_ben.visible = true
	var v := UI.doc(9)
	var h := UI.ngang()
	h.add_child(UI.lab(ten, 23, UI.GOLD, G.f_title, -1))
	h.add_child(UI.btn("✕", dong_ben, 15, 38))
	v.add_child(h)
	v.add_child(UI.lab(mo, 14, UI.MO, null, 300))
	_ben.add_child(v)
	return v

func gia(g: Dictionary) -> String: return Sim.ke(g)

func _ve_phong() -> void:
	var p: Dictionary = s.st.ph[nha.dang_chon]
	var r: Dictionary = D.PHONG[p.loai]
	var v0 := _khung_ben("%s  %s" % [r.ten, ["I", "II", "III"][p.cap - 1]], r.mo)
	_ben.set_meta("ky", _ky_phong())
	var v := UI.doc(8)
	v0.add_child(UI.cuon(v))
	if p.hong or p.hp < 1:
		v.add_child(UI.lab("Phòng đã hỏng và ngừng hoạt động." if p.hong else "Phòng bị hư hại.", 15, UI.DO.lightened(.2)))
		v.add_child(UI.btn("Sửa: " + gia(s.gia_sua(p)), func(): s.sua(p), 15, 0, true))
	# số liệu
	var so := UI.lab("", 15, UI.KEM, null, 300)
	v.add_child(so)
	_song_p.append([so, func(): return _so_lieu(p)])
	# nhân viên
	var n := s.cho(p)
	if n:
		var ng := s.nguoi_o(p)
		v.add_child(UI.lab("Nhân viên %d/%d%s" % [ng.size(), n, "  (chỉ %s)" % D.LOP[r.bb].ten if r.has("bb") else ""], 16, UI.GOLD, G.f_bold))
		for c in ng: v.add_child(the_nv(c, p, true))
		var ung := []
		for c in s.st.nv.values():
			if c in ng or c.di != "" or (c.thuong and p.loai != "hospital") or (r.has("bb") and c.lop != r.bb) or (p.loai == "vip" and c.cap < 8) or (p.loai == "hospital" and c.hp >= 1) or (p.loai == "bedroom" and c.suc > .95): continue
			ung.append(c)
		ung.sort_custom(func(a, b): return s.hs(a, p) > s.hs(b, p))
		if ung.size():
			v.add_child(UI.lab("Có thể điều tới" + (" (phòng đầy sẽ đổi chỗ người kém nhất)" if ng.size() >= n and not s.la_giuong(p) else ""), 14, UI.MO, null, 300))
			for c in ung.slice(0, 12): v.add_child(the_nv(c, p, false))
	# nút riêng
	var nut: Array = {"kitchen": ["Thực đơn", "quanly", "menu"], "mana": ["Hệ thống ma thuật", "quanly", "mt"], "research": ["Nghiên cứu", "quanly", "nghien"], "smith": ["Rèn trang bị", "quanly", "ren"], "enchant": ["Cường hoá trang bị", "quanly", "ren"], "recruit": ["Tuyển dụng", "tui", "tuyen"], "guild": ["Nhiệm vụ", "quanly", "nv"], "armory": ["Túi trang bị", "quanly", "ren"], "trophy": ["Kỷ lục Boss", "danh", "boss"]}.get(p.loai, [])
	if nut: v0.add_child(UI.btn(nut[0], func(): mo_tab(nut[1], nut[2]), 16))
	if p.cap < 3 and not p.hong: v0.add_child(UI.btn("Nâng cấp %s: %s" % [["II", "III"][p.cap - 1], gia(s.gia_nang(p))], func(): s.nang(p), 15, 0, true))
	if s.pha_duoc(p): v0.add_child(UI.btn("Dỡ phòng", func(): hoi("Dỡ %s?" % r.ten, "Bạn nhận lại %d Gold. Công nâng cấp sẽ mất." % int(r.gia * .4), "Dỡ phòng", func():
		s.pha(p)
		dong_ben()), 14))

func _so_lieu(p: Dictionary) -> String:
	var hs := s.hs_phong(p)
	match p.loai:
		"mana": return "Sản xuất %.0f Mana mỗi giờ\nToàn quán tiêu thụ %.0f Mana mỗi giờ" % [hs * 14, s.san_luong().tieu]
		"farm": return "Sản xuất %.0f Food mỗi giờ" % (hs * 9)
		"water": return "Sản xuất %.0f Water mỗi giờ" % (hs * 10)
		"workshop": return "Sản xuất %.1f Materials mỗi giờ" % (hs * 3)
		"research": return "%.1f điểm mỗi giờ, đang có %d điểm" % [hs * 2, s.st.rp]
		"alchemy": return "%.2f Potion mỗi giờ, đang có %d Potion, %d Mana Herb" % [hs * .06, s.st.potion, s.st.nl.herb]
		"kitchen": return "Tốc độ nấu x%.1f\n%d món đang chờ nấu" % [hs, s.bep.size()]
		"dining", "vip":
			var n := 0
			for k in s.khach: if k.ph == p.id: n += 1
			return "Khách %d/%d ghế\nTốc độ phục vụ x%.1f" % [n, Sim.GHE[p.loai][p.cap - 1], hs]
		"treasury": return "Doanh thu toàn quán +%d%%" % int(5 + 5 * minf(hs, 5))
		"bedroom": return "Đang có %d/%d nhân viên trong quán" % [s.st.nv.size(), s.tran_nv()]
		"fstore": return "Sức chứa: %s mỗi loại" % G.so(s.tran("food"))
		"train": return "Mỗi giờ nhận %d kinh nghiệm" % (9 * p.cap)
		"armory": return "Túi trang bị %d/%d, sức tấn công +%d%%" % [s.st.tb.size(), s.tran_tb(), 4 * p.cap]
		"trophy": return "Reputation nhận được +%d%%" % (10 * p.cap)
		"recruit": return "Giá tuyển hiện tại: %d Gold" % s.gia_tuyen()
		"hospital", "guild": return "Đang hoạt động" if not p.hong else "Ngừng hoạt động"
	return "Hiệu suất x%.1f" % hs

func the_nv(c: Dictionary, p: Dictionary, o_day: bool) -> Control:
	var b := UI.btn("", func(): pass, 14)
	b.custom_minimum_size = Vector2(300, 54)
	var h := UI.ngang(8)
	h.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 5)
	h.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(h)
	h.add_child(UI.anh(Pix.nguoi(c)[0], Vector2(40, 42)))
	var v := UI.doc(1)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	h.add_child(v)
	v.add_child(UI.lab("%s  %s %d" % [c.ten, D.LOP[c.lop].ten, c.cap], 14, UI.PHAM[c.hang], G.f_bold))
	var t := ""
	if c.di != "": t = "Đang đi Expedition"
	elif c.thuong: t = "Bị thương, máu %d%%" % (c.hp * 100)
	elif c.giuong != "" and not s.la_giuong(p): t = "Đang nghỉ, sức %d%%" % (c.suc * 100)
	elif s.la_giuong(p): t = "Sức %d%%, máu %d%%" % [c.suc * 100, c.hp * 100]
	else: t = "Hiệu suất x%.1f, sức %d%%" % [s.hs(c, p), c.suc * 100]
	if not o_day and c.phong != "" and s.st.ph.has(c.phong): t += ", " + D.PHONG[s.st.ph[c.phong].loai].ten
	elif not o_day: t += ", đang rảnh"
	var tl := UI.lab(t, 12, UI.MO)
	tl.clip_text = true
	tl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tl.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(tl)
	h.add_child(UI.lab("Rời" if o_day else "Điều tới", 13, UI.GOLD, G.f_bold))
	b.pressed.connect(func():
		if o_day:
			if s.la_giuong(p): c.giuong = ""
			else: c.phong = ""
			s.quen()
			_ve_phong()
		else: phan(c, p))
	return b

func mo_xay(f: int, x: int) -> void:
	_cho_xay = Vector2i(f, x)
	_loai_ben = "xay"
	nha.dang_chon = ""
	var v0 := _khung_ben("Xây phòng", "Tầng %s, ô %d. Phòng xây thêm cùng loại sẽ đắt hơn." % ["trệt" if f == 0 else (str(f) if f > 0 else "hầm %d" % -f), x + 1])
	var v := UI.doc(7)
	v0.add_child(UI.cuon(v))
	for mo in [true, false]:
		for nh in D.NHOM:
			var dau := false
			for k in D.PHONG:
				var r: Dictionary = D.PHONG[k]
				if r.nhom != nh or (s.st.cap >= r.cap) != mo or s.het_cho(k) or (not mo and r.cap > s.st.cap + 2): continue
				if not dau: v.add_child(UI.lab(nh if mo else nh + " (chưa mở)", 15, UI.GOLD if mo else UI.MO, G.f_bold))
				dau = true
				var b := UI.btn("", func():
					if s.xay(k, f, x): mo_phong(s.o(f, x)))
				b.disabled = not mo
				b.custom_minimum_size = Vector2(300, 62)
				var h := UI.ngang(8)
				h.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 5)
				h.mouse_filter = MOUSE_FILTER_IGNORE
				b.add_child(h)
				h.add_child(UI.anh(Pix.phong(k, 1), Vector2(92, 46)))
				var vv := UI.doc(0)
				vv.mouse_filter = MOUSE_FILTER_IGNORE
				h.add_child(vv)
				vv.add_child(UI.lab(r.ten, 15, UI.KEM if mo else UI.MO, G.f_bold))
				vv.add_child(UI.lab("%s Gold" % G.so(s.gia_xay(k)) if mo else "Cần nhà hàng cấp %d" % r.cap, 13, (UI.GOLD if s.st.gold >= s.gia_xay(k) else UI.DO.lightened(.2)) if mo else UI.MO))
				b.tooltip_text = r.mo
				v.add_child(b)
				if mo: v.add_child(UI.lab(r.mo, 12, UI.MO, null, 300))
