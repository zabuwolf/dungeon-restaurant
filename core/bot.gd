class_name Bot extends RefCounted
## Tự chơi để kiểm thử.
##   --bot=sim               chơi nhanh không hình, in tiến độ (chạy với --headless)
##                           thêm --hat=0|1|2 để chạy một ván, --hat=can để chỉ đo độ khó phó bản
##   --bot=tay               bấm chuột, phím, kéo thả, lưu và mở lại như người chơi
##   --bot=fps               đo thời gian khung hình với quán đầy phòng, tốc độ x4
##   --bot=ui --shots=<dir>  mở mọi màn hình và chụp ảnh
var s: Sim
var loi := 0
var m: Node

func chay(main: Node) -> void:
	m = main
	Bot_giu.append(self)
	if G.bot == "sim": sim()
	elif G.bot == "ui": await ui()
	elif G.bot == "tay": await tay()
	elif G.bot == "fps": await fps()
	else: print("Không biết bot: ", G.bot)
	if G.bot != "" and FileAccess.file_exists(Sim.LUU): DirAccess.remove_absolute(Sim.LUU)       # chỉ xoá tệp lưu riêng của bot
	print("BOT_XONG loi=%d" % loi)
	m.get_tree().quit(1 if loi else 0)
static var Bot_giu := []

func dung(ok: bool, chu: String) -> void:
	if not ok:
		loi += 1
		print("LOI: ", chu)

# ───────── chơi nhanh ─────────
func xep_viec() -> void:
	var can := ["kitchen", "dining", "mana", "farm", "water", "guard", "kitchen", "smith", "research", "bar", "workshop", "enchant", "treasury", "recruit", "alchemy", "atower", "mtower", "trap", "reception", "train", "vip"]
	for l in can:
		for p in s.st.ph.values():
			if p.loai != l or p.hong: continue
			var co := s.nguoi_o(p).size()
			if co >= mini(s.cho(p), 2 if l != "dining" else 3): continue
			var tot := {}
			for c in s.st.nv.values():
				if c.phong == "" and s.ranh(c) and s.hs(c, p) > 0 and (not tot or s.hs(c, p) > s.hs(tot, p)): tot = c
			if not tot and co == 0 and D.PHONG[l].has("bb"):      # rút đúng nghề từ phòng không bắt buộc nghề đó
				for c in s.st.nv.values():
					if s.ranh(c) and c.lop == D.PHONG[l].bb and s.st.ph.has(c.phong) and not D.PHONG[s.st.ph[c.phong].loai].has("bb"): tot = c
			if tot: s.phan_cong(tot, p)

func xay(l: String) -> bool:
	if s.st.cap < D.PHONG[l].cap or s.st.gold < s.gia_xay(l) + 40: return false
	for f in range(s.st.tmax, s.st.tmin - 1, -1):
		for x in Sim.SO_O: if s.xay_duoc(f, x): return s.xay(l, f, x)
	if s.st.gold > s.gia_tang() + s.gia_xay(l): s.mo_tang(s.st.tmax <= -s.st.tmin)
	return false

func danh(t: Tran) -> bool:
	var n := 0
	while not t.xong and n < 5000:
		t.buoc(.05)
		t.sk.clear()
		n += 1
	dung(t.xong, "trận không kết thúc")
	return t.thang
func top(n: int) -> Array:
	var a: Array = s.st.nv.values().filter(func(c): return s.ranh(c))
	a.sort_custom(func(x, y): return s.suc(x) > s.suc(y))
	a = a.slice(0, n).map(func(c): return c.id)
	var t := {"warrior": 0, "thief": 1, "magician": 2, "hunter": 3}
	a.sort_custom(func(x, y): return t[s.st.nv[x].lop] < t[s.st.nv[y].lop])
	return a

func quyet() -> void:
	if s.raid:
		if s.raid.tt == "danh" and not luoi: s.tong_dong_vien()
		return
	while s.len_duoc(): 
		s.len_cap()
		print("  t=%5.0fs cấp %-2d rep %.0f vàng %.0f khách %d bỏ %d nv %d raid %d lực3 %d" % [giay, s.st.cap, s.st.rep, s.st.gold, s.st.dem.get("khach", 0), s.st.dem.get("bo", 0), s.st.nv.size(), s.st.dem.get("raid", 0), s.suc_doi(top(3))])
	if s.st.xin: s.nhan_xin(true)
	for p in s.st.ph.values(): if p.hp < 1 and s.co(s.gia_sua(p)): s.sua(p)
	for l in ["mana", "bedroom", "water", "farm", "recruit", "guard", "fstore", "hospital", "smith", "treasury", "bar", "research", "workshop", "armory", "enchant", "vip", "guild", "trophy", "atower", "train", "reception"]: 
		if not s.co_phong(l):
			xay(l)
			break
	if s.st.nv.size() >= s.tran_nv() and s.st.cap >= 6 and s.st.gold > 900: xay("bedroom")
	if s.st.nv.size() >= s.tran_nv() and s.st.cap >= 3:
		for p in s.st.ph.values():
			if p.loai == "bedroom" and p.cap < 3 and s.co(s.gia_nang(p)):
				s.nang(p)
				break
	if s.co_phong("recruit") and s.st.nv.size() < s.tran_nv():
		if s.st.ticket > 0: s.tuyen(true)
		elif s.st.gold > s.gia_tuyen() + 150: s.tuyen(false)
	if s.st.gold > 700:
		for p in s.st.ph.values():
			if p.loai in ["dining", "kitchen", "mana", "farm", "water", "guard", "treasury"] and p.cap < 3 and s.co(s.gia_nang(p)):
				s.nang(p)
				break
	if s.st.food < 20 and s.st.gold > 100: s.mua(Sim.HANG_BAN[0])
	if s.st.water < 20 and s.st.gold > 100: s.mua(Sim.HANG_BAN[1])
	for c in s.st.nv.values():
		s.tu_deo(c)
		if c.cap >= s.tran_cap(c) and s.co(s.gia_bac(c)): s.len_bac(c)
		for n in ["lam", "danh"]: if s.diem_cay(c) > 0: s.hoc(c, n)
	for e in s.st.exps.duplicate(): if e.xong: s.nhan_exp(e)
	if s.st.cap >= 4 and s.st.exps.is_empty() and s.st.nv.size() >= 6 and s.st.raid_toi > 8:
		var v := "forest"
		var d := top(3).filter(func(i): return s.st.nv[i].suc > .45 and s.st.nv[i].hp > .6)
		for k in D.VUNG: if s.st.cap >= D.VUNG[k].cap and s.suc_doi(d) > D.VUNG[k].suc * .95: v = k
		if d.size(): s.gui(v, 0, d)
	if s.co_phong("smith") and s.st.mat > 80 and s.st.gold > 300 and s.st.tb.size() < 38: s.ren(D.VK.keys().pick_random())
	if s.st.tb.size() > 34: for t in s.st.tb.values(): if t.ai == "" and t.q < 2: s.ra_da(t.id)
	for k in D.NGHIEN: s.nghien(k)
	if s.st.cap >= 6 and s.st.huong == "": s.chon_huong("royal")
	s.st.mt.den = s.st.mana > 60
	s.st.mt.khien = s.st.cap >= 5 and s.st.mana > 80
	if s.st.cap >= 7 and s.st.dem.get("tran_a", 0) < giay / 240 and top(3).size() == 3:
		s.dem("tran_a")
		var d: Dictionary = s.arena_dich()[0]
		s.arena_xong(d, danh(s.arena_tran(top(3), d)))
	if s.st.cap >= 8 and s.st.ngay.pb > 0 and top(4).size() == 4 and s.st.dem.get("thua_pb", 0) < giay / 600:
		var k: String = D.PHO_BAN.keys().pick_random()
		var kh := 0
		while kh < 4 and s.sao_pb(k) > kh and s.suc_doi(top(4)) > s.suc_pb(kh + 1): kh += 1
		s.st.doi_hinh.pb = top(4)
		var ok := danh(s.pb_tran(k, kh, top(4)))
		if not ok: s.dem("thua_pb")
		s.pb_xong(k, kh, ok)
	if s.st.cap >= 9 and s.st.ngay.boss > 0 and top(6).size() == 6:
		s.st.doi_hinh.boss = top(6)
		var t := s.boss_tran("dragon", top(6))
		danh(t)
		s.boss_xong("dragon", t)
		print("    boss: %d sát thương, %.0fs, lực %d" % [t.st_boss, t.t, s.suc_doi(top(6))])
	xep_viec()

var giay := 0.0
var luoi := false        # ván 2: không điều quân khi có Raid, để đo độ nguy hiểm
func sim() -> void:
	var chon := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--hat="): chon = a.substr(6)
	for hat in 3:
		if chon != "" and chon != str(hat): continue
		seed(100 + hat)
		s = Sim.new()
		s.moi()
		s.bao.connect(func(c, l): if l == "raid" or "cướp" in c or "đã gục" in c or "phá hỏng" in c or "nghỉ việc" in c or "đẩy lùi" in c: print("    [%.0fs] %s" % [giay, c]))
		print("VÁN ", hat)
		giay = 0.0
		luoi = hat == 2
		var t0 := Time.get_ticks_msec()
		var kt := 0.0
		while giay < 3 * 3600:
			s.buoc(.1)
			giay += .1
			kt += .1
			if kt >= 4:
				kt = 0
				quyet()
				if fmod(giay, 3600) < 4: s.st.ngay.ngay = ""     # coi mỗi giờ chơi là một ngày mới
				_kiem()
		print("  hết: cấp %d rep %.0f vàng %.0f nv %d phòng %d khách %d bỏ %d (%d ms)" % [s.st.cap, s.st.rep, s.st.gold, s.st.nv.size(), s.st.ph.size(), s.st.dem.get("khach", 0), s.st.dem.get("bo", 0), Time.get_ticks_msec() - t0])
		print("  mục tiêu: ", s.muc_tieu().map(func(q): return "%s %.0f/%.0f" % [q.ten, q.co, q.can]), " thép %.0f food %.0f water %.0f mana %.0f tb %d" % [s.st.mat, s.st.food, s.st.water, s.st.mana, s.st.tb.size()])
		dung(s.st.cap >= 8, "ván %d chỉ lên được cấp %d" % [hat, s.st.cap])
		_luu_nap(hat)
	if chon in ["", "can"]:
		s = Sim.new()
		s.moi()
		_can_tran()

func _kiem() -> void:
	for k in ["gold", "mana", "food", "water", "mat"]: dung(s.st[k] >= 0 and not is_nan(s.st[k]), "%s = %s" % [k, s.st[k]])
	for k in s.st.nl: dung(s.st.nl[k] >= 0, k + " âm")
	for p in s.st.ph.values(): dung(s.nguoi_o(p).size() <= maxi(s.cho(p), 0), "%s quá người" % p.loai)
	for c in s.st.nv.values():
		dung(c.hp > 0 and c.hp <= 1.001 and s.vt.has(c.id), "nhân viên hỏng trạng thái")
		for o in c.tb.values(): dung(s.st.tb.has(o) and s.st.tb[o].ai == c.id, "trang bị lệch chủ")
	dung(s.khach.size() < 60, "khách kẹt: %d" % s.khach.size())

func _luu_nap(hat: int) -> void:
	var tep := "user://thu%d.save" % hat
	var f := FileAccess.open(tep, FileAccess.WRITE)
	f.store_var(s.st)
	f.close()
	var b := Sim.new()
	dung(b.nap(tep), "không nạp được file lưu")
	for k in s.st: if k != "ngay": dung(str(b.st[k]) == str(s.st[k]), "nạp lại khác dữ liệu gốc ở '%s'" % k)
	for i in 600: b.buoc(.1)
	DirAccess.remove_absolute(tep)
	for k in ["gold", "mana", "food", "water", "mat"]: b.st[k] = 5.0       # kho đang đầy thì không thu thêm là đúng luật, nên rút bớt trước khi đo
	var r := b.offline(7200)
	print("  vắng 2 giờ: ", r)
	dung(r.size() > 1, "offline không sinh gì")

## Tỉ lệ thắng phó bản khi lực chiến bằng mức khuyến nghị.
func _can_tran() -> void:
	for kh in 5:
		for he in [.7, 1.0, 1.4]:
			var w := 0
			var thua := {}
			for i in 18:
				var t := Sim.new()
				t.moi()
				t.st.nv.clear()
				var ids := []
				for l in ["warrior", "thief", "magician", "hunter"]:
					var c := t.tao_nv(l, 2)
					t.deo(c, t.tao_tb(D.LOP[l].vk, 2).id)
					ids.append(c.id)
				var cap := 1
				while t.suc_doi(ids) < s.suc_pb(kh) * he and cap < 60:
					cap += 1
					for j in ids: t.st.nv[j].cap = cap
				if danh(t.pb_tran(D.PHO_BAN.keys()[i % 6], kh, ids)): w += 1
				else: thua[D.PHO_BAN.keys()[i % 6]] = thua.get(D.PHO_BAN.keys()[i % 6], 0) + 1
			printraw("  phó bản %s x%.1f thắng %d/18 thua %s" % [D.KHO[kh], he, w, thua])
		print("")

# ───────── chụp giao diện ─────────
func chup(ten: String, cho := .5) -> void:
	await m.get_tree().create_timer(cho).timeout
	await RenderingServer.frame_post_draw
	if G.shots != "": m.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [G.shots, ten])
	print("chụp ", ten)

## Dựng quán lớn đủ loại phòng.
func lon() -> void:
	for k in ["gold", "mana", "food", "water", "mat"]: s.st[k] = 900.0
	s.st.gold = 60000.0
	s.st.rep = 72.0
	s.st.cap = 12
	s.st.gem = 200
	s.st.coin = 300
	s.st.ticket = 10
	s.st.rp = 200.0
	s.st.raid_toi = 99.0
	s.st.sk_toi = 1e9
	for k in s.st.nl: s.st.nl[k] = 12
	for i in 2:
		s.mo_tang(true)
		s.mo_tang(false)
	for l in D.PHONG: if not s.co_phong(l) and l != "trap": xay(l)
	for p in s.st.ph.values(): p.cap = 1 + p.x % 3
	for i in 16:
		var c := s.tao_nv(["warrior", "magician", "thief", "hunter"][i % 4], i % 5)
		c.cap = 12
		s.deo(c, s.tao_tb(D.LOP[c.lop].vk, i % 5).id)
	for i in 8: s.tao_tb()
	s.st.gold = 60000.0
	xep_viec()

func ui() -> void:
	seed(7)
	m.menu()
	await chup("00_menu", 6)
	m.vao(true)
	var ch: Choi = m.cur
	await chup("01_dau", 14)
	ch.mo_xay(0, 2)
	await chup("02_xay")
	ch.mo_phong(ch.s.st.ph.values()[1])
	await chup("03_phong")
	ch.dong_ben()
	s = ch.s
	lon()
	ch.nha.z = 1.25
	ch.nha.tam = Vector2(470, -20)
	await chup("04_lon", 12)
	ch.nha.z = 2.6
	ch.nha.tam = Vector2(330, -30)
	await chup("05_gan", 1)
	for f in [2, 1, -1, -2]:
		ch.nha.z = 1.5
		ch.nha.tam = Vector2(450, -f * 80 - 20)
		await chup("06_tang%d" % f, .4)
	for q in [["nguoi", ""], ["cong", "exp"], ["cong", "pb"], ["danh", "raid"], ["danh", "arena"], ["danh", "boss"], ["tui", "hang"], ["tui", "tuyen"], ["quanly", "nv"], ["quanly", "menu"], ["quanly", "mt"], ["quanly", "ren"], ["quanly", "nghien"], ["quanly", "huong"]]:
		ch.mo_tab(q[0], q[1])
		if q[1] == "tuyen": ch.bang._moi = s.st.nv.keys()[-1]
		if q[1] in ["exp", "pb", "arena", "boss"]:
			s.st.doi_hinh[q[1]] = top({"exp": 4, "pb": 4, "arena": 3, "boss": 6}[q[1]])
		ch.bang.ve()
		await chup("10_%s_%s" % q)
	var d: Dictionary = s.arena_dich()[0]
	ch.danh(s.arena_tran(top(3), d), "Arena: " + d.ten, Color("6a4a3a"), func(t): return ["Chiến thắng!" if t.thang else "Thất bại", ch.bang._thuong(s.arena_xong(d, t.thang))])
	await chup("20_arena", 3.5)
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(ch.chien) and not ch.chien._ket and Time.get_ticks_msec() - t0 < 100000: await m.get_tree().process_frame
	dung(ch.chien._ket, "trận Arena không kết thúc")
	await chup("21_ketqua", 1.6)
	ch.chien.dong_fn.call()
	for c in ch.get_children(): if c is TranXem: c.queue_free()
	for b in D.BOSS:
		ch.danh(s.boss_tran(b, top(6)), D.BOSS[b].ten, D.BOSS[b].mau.darkened(.3), func(t): return ["", ""])
		await chup("22_boss_" + b, 2.6)
		ch.chien.queue_free()
		ch.chien = null
	ch.mo_tab("nha")
	ch.nha.z = 2.0
	ch.nha.tam = Vector2(330, -40)
	s.bat_raid()
	s.raid.cho = D.QUAI.keys()
	await chup("30_baodong", 1.5)
	s.raid.t = 0.0
	s.tong_dong_vien()
	await chup("31_raid", 8)
	await chup("32_raid", 5)
	ch.menu()
	await chup("40_tamdung")

# ───────── đo khung hình ─────────
func fps() -> void:
	seed(7)
	m.vao(true)
	var ch: Choi = m.cur
	s = ch.s
	lon()
	for c in s.st.nv.values(): c.suc = 1.0
	s.st.sk = "le"
	s.st.sk_het = 1e9
	ch.toc = 4
	ch.nha.z = 1.25
	ch.nha.tam = Vector2(470, -20)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await m.get_tree().create_timer(6).timeout
	for q in ["bình thường", "đang Raid"]:
		if q != "bình thường":
			s.st.raid_lan = 5
			s.bat_raid()
			s.raid.t = 0.0
			await m.get_tree().create_timer(1).timeout
		var a := []
		var t := Time.get_ticks_usec()
		var t0 := t
		while t - t0 < 5000000:
			await m.get_tree().process_frame
			var n := Time.get_ticks_usec()
			a.append((n - t) / 1000.0)
			t = n
		a.sort()
		print("%s: %d khách, %d nhân viên, trung vị %.1f ms, 99%% dưới %.1f ms, chậm nhất %.1f ms" % [q, s.khach.size(), s.st.nv.size(), a[a.size() / 2], a[int(a.size() * .99)], a[-1]])
		dung(a[int(a.size() * .99)] < 16.7, "khung hình chậm hơn 60 fps")

# ───────── chơi bằng chuột, phím ─────────
func cho(t := .3) -> void: await m.get_tree().create_timer(t).timeout
func chuot(p: Vector2, nhan: bool, nut := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = nut
	e.pressed = nhan
	e.position = p
	e.global_position = p
	m.get_viewport().push_input(e, true)
func dua(p: Vector2, tu: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.relative = p - tu
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	m.get_viewport().push_input(e, true)
func bam(p: Vector2) -> void:
	chuot(p, true)
	await cho(.05)
	chuot(p, false)
	await cho(.2)
func phim(k: Key) -> void:
	for n in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.pressed = n
		m.get_viewport().push_input(e, true)
	await cho(.2)
func tim(goc: Node, chu: String) -> Button:
	for b in goc.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.is_queued_for_deletion(): continue
		if b.text.begins_with(chu): return b
		for l in b.find_children("*", "Label", true, false): if l.text.begins_with(chu): return b
	return null
func nut(chu: String) -> bool:
	var b := tim(m, chu)
	dung(b != null and not b.disabled, "không có hoặc không bấm được nút '%s'" % chu)
	if b == null or b.disabled: return false
	await bam(b.get_global_rect().get_center())
	print("  bấm: ", chu)
	return true

func tay() -> void:
	seed(11)
	m.get_tree().root.set_disable_input(false)
	if Sim.co_luu(): DirAccess.remove_absolute(Sim.LUU)
	m.menu()
	await cho(.6)
	dung(tim(m, "Tiếp tục") == null, "chưa có file lưu mà vẫn hiện Tiếp tục")
	await nut("Mở quán mới")
	await nut("Đã hiểu")
	var ch: Choi = m.cur
	s = ch.s
	var bep: Dictionary = s.o(0, 1)
	await bam(ch.nha.ra(Sim.X0 + 200, -60))
	dung(ch.nha.dang_chon == bep.id, "bấm vào Kitchen không mở bảng phòng")
	await nut("Nâng cấp II")
	dung(bep.cap == 2, "nâng cấp Kitchen không thành")
	await phim(KEY_ESCAPE)
	dung(not ch._ben.visible, "Esc không đóng bảng phòng")
	# kéo một người phục vụ sang bếp (bếp cấp II có 3 chỗ)
	ch.dung = true
	var c: Dictionary = s.nguoi_o(s.o(0, 0))[0]
	for q in s.st.nv.values(): if q.id != c.id and absf(s.vt[q.id].x - s.vt[c.id].x) < 16: s.vt[q.id].x += 30
	var a := ch.nha.ra(s.vt[c.id].x, -12)
	var b := ch.nha.ra(Sim.X0 + 250, -40)
	chuot(a, true)
	for i in 8:
		dua(a.lerp(b, (i + 1) / 8.0), a.lerp(b, i / 8.0))
		await cho(.03)
	chuot(b, false)
	await cho()
	dung(c.phong == bep.id, "kéo thả nhân viên không đổi phòng")
	s.phan_cong(c, s.o(0, 0))
	# lăn chuột và kéo nền
	var z := ch.nha.z
	for n in [true, false]: chuot(Vector2(700, 600), n, MOUSE_BUTTON_WHEEL_UP)      # thiếu sự kiện nhả thì engine giữ tiêu điểm chuột
	await cho(.1)
	dung(ch.nha.z > z, "lăn chuột không phóng to")
	var cu := ch.nha.tam
	chuot(Vector2(700, 600), true)
	dua(Vector2(640, 600), Vector2(700, 600))
	dua(Vector2(600, 600), Vector2(640, 600))
	chuot(Vector2(600, 600), false)
	await cho(.1)
	dung(ch.nha.tam.x > cu.x, "kéo nền không di chuyển")
	ch.nha.z = 2.0
	ch.nha.tam = cu
	await cho(.1)
	# xây phòng bằng ô dấu +
	s.st.gold = 400.0
	await bam(ch.nha.ra(Sim.X0 + 2 * Sim.RW + 40, -40))
	await nut("Dining Hall")
	if not s.o(0, 2): await chup("loi_xay")
	dung(s.o(0, 2) and s.o(0, 2).loai == "dining", "xây phòng bằng chuột không thành")
	await phim(KEY_ESCAPE)
	await nut("x1")
	await nut("x2")
	dung(ch.toc == 4, "nút tốc độ sai")
	await phim(KEY_SPACE)
	dung(not ch.dung, "phím cách không bỏ tạm dừng")
	var t0 := Time.get_ticks_msec()
	while not s.len_duoc() and Time.get_ticks_msec() - t0 < 120000: await m.get_tree().process_frame
	print("  đủ điều kiện cấp 2 sau %.0f giây trong game" % ((s.st.t - 8) * D.GIO))
	await chup("50_khach")
	await nut("Lên cấp 2")
	dung(s.st.cap == 2, "không lên được cấp 2")
	await nut("Đã hiểu")
	# mọi tab bằng phím
	for k in [KEY_2, KEY_3, KEY_4, KEY_5]:
		await phim(k)
		dung(ch.bang != null, "phím tab không mở bảng")
	await phim(KEY_1)
	dung(ch.bang == null, "phím 1 không về Nhà hàng")
	# expedition
	s.st.cap = 7
	s.st.raid_toi = 99.0
	for q in s.st.nv.values(): q.suc = 1.0
	await phim(KEY_3)
	await nut("Chọn mạnh nhất")
	await nut("Khởi hành")
	dung(s.st.exps.size() == 1, "không gửi được Expedition")
	if s.st.exps: s.st.exps[0].con = .1
	await cho(1.2)
	var mat: float = s.st.mat
	await nut("Nhận chiến lợi phẩm")
	dung(s.st.exps.is_empty() and s.st.mat > mat, "không nhận được đồ Expedition")
	# arena, tự bấm kỹ năng
	for q in s.st.nv.values():
		q.hp = 1.0
		q.suc = 1.0
		q.thuong = false
		q.cap = 9
	await phim(KEY_4)
	await nut("Arena 3v3")
	await nut("Chọn mạnh nhất")
	await nut("Đấu")
	dung(ch.chien != null, "không vào được trận Arena")
	if ch.chien:
		await nut("Kỹ năng: Tự động")
		var dung_kn := false
		t0 = Time.get_ticks_msec()
		while not ch.chien._ket and Time.get_ticks_msec() - t0 < 100000:
			for q in ch.chien._nut:
				if not q[3].disabled:
					await bam(q[3].get_global_rect().get_center())
					dung_kn = true
					break
			await m.get_tree().process_frame
		dung(dung_kn, "chưa lần nào bấm được kỹ năng")
		await cho(.8)
		await nut("Tiếp tục")
		dung(ch.chien == null, "trận không đóng")
	await phim(KEY_ESCAPE)
	# lưu, về menu, mở lại
	await nut("Menu")
	var truoc := [s.st.cap, s.st.ph.size(), s.st.nv.size(), int(s.st.gold), s.st.dem.duplicate()]
	await nut("Lưu và về màn hình chính")
	await cho(.4)
	await nut("Tiếp tục")
	ch = m.cur
	var sau := [ch.s.st.cap, ch.s.st.ph.size(), ch.s.st.nv.size(), int(ch.s.st.gold), ch.s.st.dem]
	dung(str(truoc) == str(sau), "mở lại khác lúc lưu: %s / %s" % [truoc, sau])
	# vắng mặt 1 giờ
	ch.s.st.luc = 0
	ch.s.luu()
	var d := Sim.new()
	d.nap()
	d.st.luc = int(Time.get_unix_time_from_system()) - 3600
	var f := FileAccess.open(Sim.LUU, FileAccess.WRITE)
	f.store_var(d.st)
	f.close()
	m.vao(false)
	await cho()
	dung(tim(m, "Đã hiểu") != null, "vắng mặt 1 giờ mà không báo thu nhập")
	await chup("51_tro_lai")
	DirAccess.remove_absolute(Sim.LUU)
