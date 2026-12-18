class_name Sim extends RefCounted
## Toàn bộ luật chơi của nhà hàng. Không phụ thuộc hình ảnh nên chạy được headless (--bot=sim).
signal bao(chu: String, loai: String)          # thông báo: tin, tot, xau, raid
signal tieng(ten: String)
signal bay(h: float, x: float, chu: String, mau: Color)    # chữ bay trên nhà hàng
signal doi                                     # cấu trúc thay đổi, giao diện cần vẽ lại

static var LUU := "user://quan.save" if G.bot == "" else "user://quan_%s.save" % G.bot      # bot không đụng tới quán của người chơi
const XT := 24.0                 # giữa ô cầu thang
const X0 := 48.0                 # mép trái phòng đầu tiên
const RW := 160.0
const SO_O := 5
const DUY_NHAT := ["reception", "treasury", "recruit", "guild", "trophy", "enchant", "research", "armory"]
const GHE := {"dining": [4, 6, 8], "vip": [2, 3, 4]}
var st := {}
var khach: Array = []            # khách đang có mặt
var vt := {}                     # id nhân viên -> {h, x, dir, di, dx, cho, viec}
var bep: Array = []              # món chờ nấu: khách
var raid := {}                   # rỗng = yên bình
var _kt := 3.0
var _bt := 0.0
var _seq := 0
var _nho := {}                   # nhớ tạm hiệu suất, danh sách người làm, sản lượng; làm mới mỗi nửa giây game
var _nho_t := 0.0

func _init() -> void: doi.connect(quen)
func quen() -> void: _nho.clear()

# ───────── khởi tạo, lưu ─────────
func _rong() -> Dictionary:
	return {"gold": 420.0, "mana": 30.0, "food": 110.0, "water": 110.0, "mat": 30.0, "gem": 20, "coin": 0, "ticket": 1, "potion": 1, "nl": {"herb": 4, "leaf": 0, "berry": 0, "dragon": 0, "boss": 0},
		"rep": 3.0, "cap": 1, "t": 8.0, "nv": {}, "ph": {}, "tmin": 0, "tmax": 0, "tb": {}, "menu": {}, "mt": {}, "nghien": {}, "rp": 0.0, "exps": [], "dem": {}, "ngay": {}, "arena": {"diem": 0, "dinh": 0}, "boss": {}, "boss_diem": [], "pb": {},
		"sk": "", "sk_het": 0.0, "sk_toi": 60.0, "raid_toi": 14.0, "raid_lan": 0, "huong": "", "seq": 0, "bond": {}, "congthuc": false, "pity": 0, "xin": {}, "no_luong": 0, "thu_gio": 0.0, "luc": 0, "doi_hinh": {}}

func moi() -> void:
	st = _rong()
	them_phong("dining", 0, 0)
	them_phong("kitchen", 0, 1)
	var a := tao_nv("thief", 1, "halfling")
	var b := tao_nv("warrior", 1, "human")
	var c := tao_nv("magician", 0, "elf")
	var d := tao_nv("hunter", 0, "beastkin")
	for q in [[a, 0], [b, 1], [c, 1], [d, 0]]: q[0].phong = st.ph.keys()[q[1]]
	for q in [[a, "dagger"], [b, "sword"], [c, "staff"], [d, "bow"]]:
		var g := tao_tb(q[1], 0)
		deo(q[0], g.id)
	_sau_nap()

## Quán mẫu cho màn hình chính.
func mau() -> void:
	moi()
	st.cap = 7
	st.rep = 70.0
	st.tmin = -1
	st.tmax = 1
	for q in [["bar", 0, 2], ["mana", 0, 3], ["bedroom", 1, 0], ["alchemy", 1, 1], ["research", 1, 2], ["smith", -1, 0], ["farm", -1, 1], ["treasury", -1, 2]]:
		var p := them_phong(q[0], q[1], q[2])
		p.cap = 2
		for i in 2:
			var can: String = D.PHONG[p.loai].get("bb", ["warrior", "thief", "hunter", "magician"][i])
			var c := tao_nv(can, 1 + i)
			c.phong = p.id
	st.raid_toi = 1e9
	st.sk_toi = 1e9
	for k in ["gold", "mana", "food", "water", "mat"]: st[k] = 1e5
	_sau_nap()

static func co_luu() -> bool: return FileAccess.file_exists(LUU)

func luu() -> void:
	st.luc = int(Time.get_unix_time_from_system())
	var f := FileAccess.open(LUU + ".tam", FileAccess.WRITE)
	if not f: return
	f.store_var(st)
	f.close()
	DirAccess.rename_absolute(LUU + ".tam", LUU)

func nap(duong := "") -> bool:
	if duong == "": duong = LUU
	var f := FileAccess.open(duong, FileAccess.READ)
	if not f: return false
	var d = f.get_var()
	if not d is Dictionary or not d.has("ph"): return false
	st = _rong()
	st.merge(d, true)
	_sau_nap()
	return true

func _sau_nap() -> void:
	_seq = st.seq
	khach.clear()
	bep.clear()
	vt.clear()
	raid = {}
	for id in st.nv: _dat_cho(st.nv[id])
	for k in D.MON: if not st.menu.has(k): st.menu[k] = true
	ngay_moi()

func _dat_cho(c: Dictionary) -> void:
	var p := noi(c)
	var x := randf_range(16, RW - 16)
	vt[c.id] = {"h": float(p.f) if p else 0.0, "x": (X0 + p.x * RW + x) if p else -30.0, "dir": 1, "di": false, "dx": x, "cho": randf() * 4, "viec": {}, "cd": 0.0, "danh": 0.0}

func ma(tien: String) -> String:
	_seq += 1
	st.seq = _seq
	return tien + str(_seq)

func dem(k: String, n := 1.0) -> void:
	st.dem[k] = st.dem.get(k, 0) + n
	if st.ngay.has("dem"): st.ngay.dem[k] = st.ngay.dem.get(k, 0) + n

# ───────── ngày thật: lượt và nhiệm vụ ─────────
func ngay_moi() -> void:
	var h := Time.get_date_string_from_system()
	if st.ngay.get("ngay", "") == h: return
	st.ngay = {"ngay": h, "pb": 3, "boss": 3, "dem": {}, "nhan": {}, "mua": 0}

func nhiem_vu(i: int) -> Dictionary:
	var q: Array = D.NHIEM_VU[i]
	return {"ten": q[2], "co": minf(st.ngay.dem.get(q[0], 0), q[1]), "can": q[1], "gem": q[3] * (2 if co_phong("guild") else 1), "xong": st.ngay.nhan.has(i)}
func nhan_nv(i: int) -> bool:
	var q := nhiem_vu(i)
	if q.xong or q.co < q.can: return false
	st.ngay.nhan[i] = true
	st.gem += q.gem
	tieng.emit("xu")
	return true

# ───────── nhân vật ─────────
func tao_nv(lop := "", hang := 0, toc := "") -> Dictionary:
	var c := _nv(lop, hang, toc)
	them_nv(c)
	return c

static func _nv(lop := "", hang := 0, toc := "") -> Dictionary:
	if lop == "": lop = D.LOP.keys().pick_random()
	if toc == "": toc = D.TOC.keys().pick_random()
	var g := {}
	for k in D.CHI:
		g[k] = randi_range(D.HANG_CHI[hang][0], D.HANG_CHI[hang][1]) + D.TOC[toc].cong.get(k, 0)
		if k == D.LOP[lop].chinh: g[k] += 2
		g[k] = clampi(g[k], 1, 10)
	var t: Array = D.TINH.keys()
	t.shuffle()
	return {"id": "", "ten": D.TEN_NV.pick_random(), "toc": toc, "lop": lop, "hat": randi() % 100000, "hang": hang, "cap": 1, "xp": 0.0, "bac": 0, "goc": g, "tinh": t.slice(0, 2 if hang >= 2 else (1 if randf() < .7 or hang == 1 else 0)),
		"tb": {}, "hp": 1.0, "suc": 1.0, "vui": 70.0, "phong": "", "giuong": "", "di": "", "thuong": false, "cay": {"lam": 0, "danh": 0}, "buon": 0.0}

func them_nv(c: Dictionary) -> void:
	c.id = ma("n")
	st.nv[c.id] = c
	_dat_cho(c)
	doi.emit()

func sa_thai(c: Dictionary) -> void:
	for o in c.tb.values(): if st.tb.has(o): st.tb[o].ai = ""
	st.nv.erase(c.id)
	vt.erase(c.id)
	for k in st.doi_hinh: st.doi_hinh[k].erase(c.id)
	doi.emit()

func tran_nv() -> int:
	var n := 6
	for p in st.ph.values(): if p.loai == "bedroom": n += 2 * p.cap
	return n

func chi(c: Dictionary, k: String) -> float:
	var v: float = c.goc[k] + D.LOP[c.lop].lon[k] * (c.cap - 1) + c.bac * .5
	for o in c.tb.values():
		if st.tb.has(o): v += st.tb[o].chi.get(k, 0)
	return v

func tran_cap(c: Dictionary) -> int: return 10 + 10 * c.bac
static func xp_can(cap: int) -> float: return 14.0 * pow(cap, 1.45)

func them_xp(c: Dictionary, x: float) -> void:
	if c.toc == "human": x *= 1.1
	if c.cap >= tran_cap(c): return
	c.xp += x
	while c.cap < tran_cap(c) and c.xp >= xp_can(c.cap):
		c.xp -= xp_can(c.cap)
		c.cap += 1
		var v: Dictionary = vt.get(c.id, {})
		if v and c.di == "": bay.emit(v.h, v.x, "Cấp %d" % c.cap, UI.GOLD)
		tieng.emit("len_cap")
	if c.cap >= tran_cap(c): c.xp = 0.0

func diem_cay(c: Dictionary) -> int: return mini(6, c.cap / 3) - c.cay.lam - c.cay.danh
func hoc(c: Dictionary, n: String) -> bool:
	if diem_cay(c) <= 0 or c.cay[n] >= 3: return false
	c.cay[n] += 1
	quen()
	return true

func gia_bac(c: Dictionary) -> Dictionary: return {"gold": 500 * (c.bac + 1) * (c.bac + 1), "mat": 60 * (c.bac + 1)}
func len_bac(c: Dictionary) -> bool:
	if c.bac >= 4 or c.cap < tran_cap(c) or not tra(gia_bac(c)): return false
	c.bac += 1
	tieng.emit("len_cap")
	return true

func luong(c: Dictionary) -> float: return D.LUONG[c.hang] * (1 + .14 * (c.cap - 1)) * (1.5 if "greedy" in c.tinh else 1.0)
func tong_luong() -> float:
	var s := 0.0
	for c in st.nv.values(): s += luong(c)
	return s

func _tb_co(c: Dictionary, loai: String) -> float:
	for o in c.tb.values():
		if st.tb.has(o) and st.tb[o].loai == loai: return (.1 + .06 * st.tb[o].q) * (1 + .05 * st.tb[o].cong)
	return 0.0

## Chỉ số chiến đấu. dich = đối thủ Arena: không hưởng nghiên cứu, phòng của người chơi.
func dau(c: Dictionary, dich := false) -> Dictionary:
	var l: Dictionary = D.LOP[c.lop]
	var chinh := chi(c, l.chinh)
	var he := 1.0
	if st.nghien.has("giap") and not dich: he += .1
	if st.huong == "battle" and not dich: he += .1
	var r := {"hp": (60 + chi(c, "E") * 14 + c.cap * 8) * (1.25 if c.lop == "warrior" else 1.0), "atk": 6 + chinh * 3 + c.cap * 1.5, "def": chi(c, "S") * .8 + chi(c, "E") * .6, "res": chi(c, "I") * .9,
		"spd": .7 + chi(c, "A") * .03, "crit": .05 + chi(c, "P") * .008 + (.1 if c.lop == "thief" else 0.0), "ne": minf(.35, chi(c, "A") * .008), "hoi": 0.0}
	for o in c.tb.values():
		if not st.tb.has(o): continue
		var t: Dictionary = st.tb[o]
		var m: float = 1 + .12 * t.cong
		r.atk += t.atk * m * (1.0 if not t.loai in ["sword", "staff", "bow", "dagger"] or t.loai == l.vk else .5)
		r.def += t.giap * m
		r.res += t.khang * m
		r.hp += t.hp * m
		if t.loai == "dagger": r.crit += .05
	if c.cay.danh >= 1: r.hp *= 1.15
	if c.cay.danh >= 2: r.atk *= 1.15
	if dich:
		r.atk += c.vk * 8
		r.def += c.vk * 7
		r.res += c.vk * 7
		r.hp += c.vk * 30
	else:
		for p in st.ph.values(): if p.loai == "armory" and not p.hong: r.atk *= 1 + .04 * p.cap
	if c.hang == 4:
		match c.lop:
			"warrior": r.hoi = .02
			"magician": r.atk *= 1.25
			"thief": r.ne += .2
			"hunter": r.crit += .25
	r.hp *= he
	r.atk *= he
	r.suc = sqrt(r.hp * r.atk * r.spd) * (1 + r.crit * .3)
	return r
func suc(c: Dictionary) -> float: return dau(c).suc
func suc_doi(ids: Array) -> float:
	var s := 0.0
	for i in ids: if st.nv.has(i): s += suc(st.nv[i])
	return s
func ranh(c: Dictionary) -> bool: return c.di == "" and not c.thuong

func bond(a: String, b: String) -> int:
	var v: float = st.bond.get(a + "|" + b if a < b else b + "|" + a, 0.0)
	return 2 if v >= 200 else (1 if v >= 60 else 0)

# ───────── trang bị ─────────
func tao_tb(loai := "", q := -1) -> Dictionary:
	if loai == "": loai = D.VK.keys().pick_random()
	if q < 0: q = _quay([55.0, 28.0, 12.0, 4.0, 1.0])
	var m: float = [1.0, 1.4, 1.9, 2.7, 3.8][q]
	var t := {"id": ma("g"), "loai": loai, "q": q, "cong": 0, "atk": 0.0, "giap": 0.0, "khang": 0.0, "hp": 0.0, "chi": {}, "ai": ""}
	match loai:
		"sword": t.atk = 8.0 * m; t.giap = 3 * m; t.chi = {"S": 1 + q / 2}
		"staff": t.atk = 10.0 * m; t.khang = 3 * m; t.chi = {"I": 1 + q / 2}
		"bow": t.atk = 9.0 * m; t.chi = {"P": 1 + q / 2}
		"dagger": t.atk = 7.5 * m; t.chi = {"A": 1 + q / 2}
		"helm": t.giap = 5 * m; t.hp = 15 * m
		"hood": t.giap = 2.5 * m; t.khang = 2.5 * m; t.chi = {"P": 1 + q / 2}
		"armor": t.giap = 8 * m; t.hp = 30 * m
		"robe": t.khang = 9 * m; t.hp = 18 * m; t.chi = {"I": 1 + q / 2}
		"apron": t.hp = 10 * m; t.chi = {"S": 1 + q / 2}
		"ring": t.khang = 3 * m; t.chi = {"I": 1 + q / 2}
		"boots": t.chi = {"A": 1 + q / 2}
		"charm": t.chi = {"C": 1 + q / 2}
	if q >= 1:         # chỉ số phụ
		var k: String = D.CHI.pick_random()
		t.chi[k] = t.chi.get(k, 0) + maxi(1, q - 1)
	st.tb[t.id] = t
	return t
static func ten_tb(t: Dictionary) -> String: return D.VK[t.loai][0] + (" +%d" % t.cong if t.cong else "")
func tran_tb() -> int:
	var n := 40
	for p in st.ph.values(): if p.loai == "armory": n += 20 * p.cap
	return n
func deo(c: Dictionary, id: String) -> void:
	var t: Dictionary = st.tb[id]
	var o: String = D.VK[t.loai][1]
	if o == "acc": o = "acc1" if not c.tb.has("acc1") else ("acc2" if not c.tb.has("acc2") else "acc1")
	if t.ai != "" and st.nv.has(t.ai): thao(st.nv[t.ai], id)
	if c.tb.has(o): thao(c, c.tb[o])
	c.tb[o] = id
	t.ai = c.id
	quen()
func thao(c: Dictionary, id: String) -> void:
	for o in c.tb.keys(): if c.tb[o] == id: c.tb.erase(o)
	if st.tb.has(id): st.tb[id].ai = ""
	quen()
func diem_tb(t: Dictionary, c: Dictionary) -> float:
	var s: float = (t.atk * 2 * (1.0 if not D.VK[t.loai][1] == "weapon" or t.loai == D.LOP[c.lop].vk else .5) + t.giap + t.khang + t.hp * .2) * (1 + .12 * t.cong)
	for k in t.chi: s += t.chi[k] * (5 if k == D.LOP[c.lop].chinh else 2)
	return s
func tu_deo(c: Dictionary) -> void:
	for o in D.O_DO:
		var tot = null
		var d: float = diem_tb(st.tb[c.tb[o]], c) if c.tb.has(o) else 0.0
		for t in st.tb.values():
			var oo: String = D.VK[t.loai][1]
			if t.ai == "" and (oo == o or (oo == "acc" and o.begins_with("acc"))) and diem_tb(t, c) > d:
				d = diem_tb(t, c)
				tot = t
		if tot:
			if c.tb.has(o): thao(c, c.tb[o])
			c.tb[o] = tot.id
			tot.ai = c.id
func gia_ren() -> Dictionary: return {"mat": 40, "gold": 60}
func ren(loai: String) -> Dictionary:
	var p := phong_loai("smith")
	if not p or hs_phong(p) <= 0 or st.tb.size() >= tran_tb() or not tra(gia_ren()): return {}
	var h := minf(hs_phong(p), 6)
	var t := tao_tb(loai, _quay([60.0 - h * 6, 28.0, 9.0 + h * 2, 2.5 + h, .5 + h * .4]))
	dem("ren")
	tieng.emit("trung")
	return t
func ra_da(id: String) -> void:
	var t: Dictionary = st.tb.get(id, {})
	if not t or t.ai != "": return
	st.mat = minf(st.mat + 10 * (t.q + 1) + 6 * t.cong, tran("mat"))
	st.tb.erase(id)
func gia_cuong(t: Dictionary) -> Dictionary: return {"mana": 20 * (t.cong + 1), "mat": 15 * (t.cong + 1) * (1 + t.q / 2), "gold": 50 * (t.cong + 1)}
func ti_le_cuong(t: Dictionary) -> float:
	var p := phong_loai("enchant")
	return clampf(1.05 - .09 * t.cong + (hs_phong(p) * .05 if p else 0.0), .1, 1.0)
## -1 không làm được, 0 xịt, 1 thành công
func cuong(t: Dictionary) -> int:
	var p := phong_loai("enchant")
	if not p or hs_phong(p) <= 0 or t.cong >= 10: return -1
	var r := ti_le_cuong(t)
	if not tra(gia_cuong(t)): return -1
	if randf() < r:
		t.cong += 1
		tieng.emit("phep")
		return 1
	tieng.emit("error")
	return 0

static func _quay(a: Array) -> int:
	var s := 0.0
	for x in a: s += maxf(x, 0)
	var r := randf() * s
	for i in a.size():
		r -= maxf(a[i], 0)
		if r <= 0: return i
	return 0

# ───────── tài nguyên ─────────
func tran(k: String) -> float:
	if k == "gold":
		var v := 4000.0
		for p in st.ph.values(): if p.loai == "treasury": v += 12000 * p.cap * p.cap
		return v + st.cap * 1500
	var b: float = 180.0 + st.cap * 20
	for p in st.ph.values():
		if p.loai == "fstore" and not p.hong: b += 180 * p.cap
	return b * (1.4 if st.nghien.has("kho") else 1.0) * (3.0 if k == "mat" else 1.0)
func co(g: Dictionary) -> bool:
	for k in g: if (st.nl[k] if st.nl.has(k) else st[k]) < g[k]: return false
	return true
func tra(g: Dictionary) -> bool:
	if not co(g):
		bao.emit("Chưa đủ tài nguyên.", "xau")
		tieng.emit("error")
		return false
	for k in g:
		if st.nl.has(k): st.nl[k] -= g[k]
		else: st[k] -= g[k]
	return true
func cong(g: Dictionary) -> void:
	for k in g:
		if st.nl.has(k): st.nl[k] += int(g[k])
		elif k in ["gem", "coin", "ticket", "potion"]: st[k] += int(g[k])
		elif k == "rep": them_rep(g[k])
		else: st[k] = clampf(st[k] + g[k], 0, maxf(tran(k), st[k]))
func them_rep(v: float) -> void:
	if v > 0:
		v *= (1.15 - st.rep / 110.0) * clampf((st.cap * 8 + 24 - st.rep) / 20.0, .06, 1)      # quán còn nhỏ thì khó nổi tiếng hơn
		for p in st.ph.values(): if p.loai == "trophy" and not p.hong: v *= 1 + .1 * p.cap
	st.rep = clampf(st.rep + v, 1, 100)

# ───────── phòng ─────────
func them_phong(loai: String, f: int, x: int) -> Dictionary:
	var p := {"id": ma("p"), "loai": loai, "f": f, "x": x, "cap": 1, "hp": 1.0, "hong": false}
	st.ph[p.id] = p
	doi.emit()
	return p
func o(f: int, x: int) -> Dictionary:
	for p in st.ph.values(): if p.f == f and p.x == x: return p
	return {}
func xay_duoc(f: int, x: int) -> bool: return f >= st.tmin and f <= st.tmax and x < SO_O and not o(f, x) and (x == 0 or not o(f, x - 1).is_empty())
## Phòng chỉ được xây một cái, hoặc Bedroom đã đủ 5 (giữ số nhân viên luôn là thứ phải cân nhắc).
func het_cho(loai: String) -> bool:
	var n := 0
	for p in st.ph.values(): if p.loai == loai: n += 1
	return n >= (1 if loai in DUY_NHAT else (5 if loai == "bedroom" else 99))
func gia_xay(loai: String) -> int:
	var n := 0
	for p in st.ph.values(): if p.loai == loai: n += 1
	return int(D.PHONG[loai].gia * (1 + .6 * n))
func xay(loai: String, f: int, x: int) -> bool:
	if st.cap < D.PHONG[loai].cap or not xay_duoc(f, x) or het_cho(loai) or not tra({"gold": gia_xay(loai)}): return false
	them_phong(loai, f, x)
	dem("nangcap")
	tieng.emit("xay")
	return true
func gia_nang(p: Dictionary) -> Dictionary: return {"gold": int(D.PHONG[p.loai].gia * [1.8, 6.5][p.cap - 1]), "mat": [25, 80][p.cap - 1]} if p.cap < 3 else {}
func nang(p: Dictionary) -> bool:
	if p.cap >= 3 or p.hong or not tra(gia_nang(p)): return false
	p.cap += 1
	dem("nangcap")
	tieng.emit("xay")
	doi.emit()
	return true
func gia_sua(p: Dictionary) -> Dictionary:
	var g := .5 if co_phong("workshop") else 1.0
	return {"gold": ceili((1 - p.hp) * D.PHONG[p.loai].gia * .4 * p.cap * g), "mat": ceili((1 - p.hp) * 14 * p.cap * g)}
func sua(p: Dictionary) -> bool:
	if raid or not tra(gia_sua(p)): return false
	p.hp = 1.0
	p.hong = false
	tieng.emit("xay")
	doi.emit()
	return true
func pha_duoc(p: Dictionary) -> bool:
	if raid or (p.x + 1 < SO_O and o(p.f, p.x + 1)): return false
	if p.loai in ["dining", "kitchen"]:
		var n := 0
		for q in st.ph.values(): if q.loai == p.loai: n += 1
		return n > 1
	return true
func pha(p: Dictionary) -> void:
	if not pha_duoc(p): return
	for c in st.nv.values():
		if c.phong == p.id: c.phong = ""
		if c.giuong == p.id: c.giuong = ""
	for k in khach: if k.ph == p.id: _ve(k, false)
	st.ph.erase(p.id)
	cong({"gold": D.PHONG[p.loai].gia * .4})
	doi.emit()
func gia_tang() -> int: return 220 * int(pow(st.tmax - st.tmin + 1, 1.7))
func mo_tang(len: bool) -> bool:
	if (len and st.tmax >= 4) or (not len and st.tmin <= -4) or not tra({"gold": gia_tang()}): return false
	if len: st.tmax += 1
	else: st.tmin -= 1
	tieng.emit("xay")
	doi.emit()
	return true
func co_phong(l: String) -> bool:
	for p in st.ph.values(): if p.loai == l: return true
	return false
func phong_loai(l: String) -> Dictionary:
	var t := {}
	for p in st.ph.values(): if p.loai == l and not p.hong and (not t or hs_phong(p) > hs_phong(t)): t = p
	return t
func cho(p: Dictionary) -> int:
	var n: int = D.PHONG[p.loai].cho
	return n + (1 if p.cap >= 2 else 0) if n else 0
func la_giuong(p: Dictionary) -> bool: return p.loai in ["bedroom", "hospital"]
func nguoi_o(p: Dictionary) -> Array:
	var a := []
	var k := "giuong" if la_giuong(p) else "phong"
	for c in st.nv.values(): if c[k] == p.id: a.append(c)
	return a
func noi(c: Dictionary) -> Dictionary:
	if raid and c.get("tam", "") != "" and st.ph.has(c.tam): return st.ph[c.tam]
	return st.ph.get(c.giuong if c.giuong != "" else c.phong, {})

## Trả về "" nếu được, hoặc lý do không được.
func phan_cong(c: Dictionary, p: Dictionary) -> String:
	var r := _phan_cong(c, p)
	quen()
	return r
func _phan_cong(c: Dictionary, p: Dictionary) -> String:
	if c.di != "": return "%s đang đi Expedition." % c.ten
	if raid:
		c.tam = p.id
		return ""
	var r: Dictionary = D.PHONG[p.loai]
	if r.cho == 0: return "%s không cần nhân viên." % r.ten
	if p.loai == "hospital" and c.hp >= 1: return "%s đang khoẻ." % c.ten
	if la_giuong(p):
		if c.giuong != p.id and nguoi_o(p).size() >= cho(p): return "Hết giường."
		c.giuong = p.id
		return ""
	if c.thuong: return "%s bị thương, cần chữa trị trước." % c.ten
	if r.has("bb") and c.lop != r.bb: return "%s chỉ dành cho %s." % [r.ten, D.LOP[r.bb].ten]
	if p.loai == "vip" and c.cap < 8: return "VIP Dining cần nhân viên cấp 8 trở lên."
	var ng := nguoi_o(p)
	if c.phong == p.id:
		c.giuong = ""
		return ""
	if ng.size() >= cho(p):       # phòng đầy: đổi chỗ với người kém nhất
		var y: Dictionary = ng[0]
		for q in ng: if hs(q, p) < hs(y, p): y = q
		var cu: Dictionary = st.ph.get(c.phong, {})
		y.phong = c.phong if cu and not (D.PHONG[cu.loai].has("bb") and D.PHONG[cu.loai].bb != y.lop) and not (cu.loai == "vip" and y.cap < 8) else ""
	c.phong = p.id
	c.giuong = ""
	return ""

## Hiệu suất của một người trong một phòng, 1.0 là mức trung bình.
func hs(c: Dictionary, p: Dictionary) -> float:
	var k: String = c.id + p.id
	if not _nho.has(k): _nho[k] = _hs(c, p)
	return _nho[k]
func _hs(c: Dictionary, p: Dictionary) -> float:
	if c.di != "" or c.thuong or p.hong: return 0.0
	var r: Dictionary = D.PHONG[p.loai]
	if r.has("bb") and c.lop != r.bb: return 0.0
	var v := 5.0
	match p.loai:
		"kitchen": v = maxf(chi(c, "S"), chi(c, "I"))
		"dining", "vip": v = chi(c, "C") * .6 + chi(c, "A") * .4
		_: if r.chi != "": v = chi(c, r.chi)
	v /= 5.0
	if p.loai in D.LOP[c.lop].hop: v *= 1.2
	if "hard" in c.tinh: v *= 1.15
	if "gourmet" in c.tinh and p.loai == "kitchen": v *= 1.25
	if "manas" in c.tinh and p.loai == "mana": v *= 1.3
	if "owl" in c.tinh and dem_khong(): v *= 1.25
	if c.hang == 4 and c.lop == "magician" and p.loai == "mana": v *= 1.25
	if c.cay.lam >= 1: v *= 1.1
	if c.cay.lam >= 3: v *= 1.2
	match p.loai:
		"kitchen": v *= 1 + _tb_co(c, "apron")
		"mana": v *= 1 + _tb_co(c, "ring")
		"dining", "vip", "bar": v *= 1 + _tb_co(c, "boots")
	if c.suc < .25: v *= .5
	v *= clampf(.55 + c.vui / 140.0, .55, 1.15)
	for q in st.nv.values():
		if q.id != c.id and q.phong == p.id and bond(c.id, q.id) > 0:
			v *= 1 + .05 * bond(c.id, q.id)
			break
	if raid and "coward" in c.tinh: v *= .75
	return v
func lam_viec(p: Dictionary) -> Array:
	if not _nho.has(p.id): _nho[p.id] = _lam_viec(p)
	return _nho[p.id]
func _lam_viec(p: Dictionary) -> Array:
	var a := []
	for c in st.nv.values():
		if c.phong == p.id and c.giuong == "" and c.di == "" and not c.thuong and (not raid or c.get("tam", "") in ["", p.id]): a.append(c)
	return a
func hs_phong(p: Dictionary) -> float:
	if not p or p.hong: return 0.0
	var v := 0.0
	for c in lam_viec(p): v += hs(c, p)
	v *= D.HE_CAP[p.cap - 1]
	if D.PHONG[p.loai].has("mana") and st.mana <= 1: v *= .35
	return v

## Sản lượng mỗi giờ trong game theo tài nguyên.
func san_luong() -> Dictionary:
	if not _nho.has("sl"): _nho.sl = _san_luong()
	return _nho.sl
func _san_luong() -> Dictionary:
	var r := {"mana": 0.0, "food": 0.0, "water": 0.0, "mat": 0.0, "rp": 0.0, "potion": 0.0, "tieu": 0.0}
	for p in st.ph.values():
		var v := hs_phong(p)
		match p.loai:
			"mana": r.mana += v * 14 * (1.25 if st.nghien.has("mana_loc") else 1.0) * (1.25 if st.huong == "magic" else 1.0)
			"farm": r.food += v * 9 * (1.25 if st.nghien.has("gieo") else 1.0)
			"water": r.water += v * 10 * (1.25 if st.nghien.has("gieo") else 1.0)
			"workshop": r.mat += v * 3
			"research": r.rp += v * 2
			"alchemy": r.potion += v * .06
		if D.PHONG[p.loai].has("mana") and lam_viec(p).size(): r.tieu += D.PHONG[p.loai].mana
	for k in D.MA_THUAT: if st.mt.get(k, false): r.tieu += D.MA_THUAT[k][1]
	return r
func mt(k: String) -> bool: return st.mt.get(k, false) and st.mana > 1
func dem_khong() -> bool:
	var h := fmod(st.t, 24)
	return h < 6 or h >= 19

# ───────── bước thời gian ─────────
func buoc(dt: float) -> void:
	_nho_t -= dt
	if _nho_t <= 0:
		_nho_t = .5
		quen()
	var g := dt / D.GIO
	st.t += g
	_san_xuat(g)
	_nhan_vien(dt, g)
	_khach(dt)
	_tham_hiem(dt)
	if raid: _raid(dt)
	elif st.cap >= 5:
		st.raid_toi -= g * (1.8 if st.sk == "dicu" else 1.0)
		if st.raid_toi <= 0: bat_raid()
	if fmod(st.t, 24) < g: _tra_luong()
	if int(st.t) != int(st.t - g): _moi_gio()

func _moi_gio() -> void:
	ngay_moi()
	st.thu_gio *= .92
	if st.sk != "" and st.t > st.sk_het:
		bao.emit("%s đã kết thúc." % D.SU_KIEN_QUAN[st.sk][0], "tin")
		st.sk = ""
	if st.cap >= 3 and st.t > st.sk_toi and st.sk == "" and not raid:
		var a: Array = D.SU_KIEN_QUAN.keys()
		if st.cap < 4: a.erase("dicu")
		if st.cap < 6: a.erase("vo")
		su_kien(a.pick_random())
	for p in st.ph.values():
		var a := lam_viec(p)
		if la_giuong(p): continue
		for i in a.size():
			them_xp(a[i], 1.6 if p.loai != "train" else 9.0 * p.cap)
			if p.loai == "train" and randf() < .006 * p.cap:
				var k: String = D.LOP[a[i].lop].chinh
				a[i].goc[k] += 1
				bao.emit("%s tập luyện tiến bộ: %s +1." % [a[i].ten, D.CHI_TEN[k]], "tot")
			for j in range(i + 1, a.size()):
				var k: String = a[i].id + "|" + a[j].id if a[i].id < a[j].id else a[j].id + "|" + a[i].id
				var cu := bond(a[i].id, a[j].id)
				st.bond[k] = st.bond.get(k, 0.0) + 1
				if bond(a[i].id, a[j].id) > cu: bao.emit("%s và %s đã thành bạn thân. Làm chung hiệu quả hơn." % [a[i].ten, a[j].ten], "tot")

func su_kien(k: String) -> void:
	st.sk = k
	st.sk_het = st.t + 24
	st.sk_toi = st.t + randf_range(60, 100)
	bao.emit("%s: %s" % D.SU_KIEN_QUAN[k], "tot" if k != "vo" else "raid")
	tieng.emit("chuong")
	if k == "vo": bat_raid(1.7)

func _tra_luong() -> void:
	var s := tong_luong()
	if st.gold >= s:
		st.gold -= s
		st.no_luong = 0
		for c in st.nv.values(): c.vui = minf(100, c.vui + 4)
		bao.emit("Đã trả lương ngày: %d Gold." % s, "tin")
	else:
		st.gold = 0.0
		st.no_luong += 1
		for c in st.nv.values(): c.vui = maxf(0, c.vui - 18)
		bao.emit("Không đủ Gold trả lương! Nhân viên đang bất mãn.", "xau")

func _san_xuat(g: float) -> void:
	var r := san_luong()
	for k in ["mana", "food", "water", "mat"]: st[k] = maxf(st[k], minf(st[k] + r[k] * g, tran(k)))
	st.mana = maxf(0, st.mana - r.tieu * g)
	st.rp += r.rp * g
	if r.potion > 0 and st.nl.herb >= 1:
		st.pot_do = st.get("pot_do", 0.0) + r.potion * g
		if st.pot_do >= 1:
			st.pot_do -= 1
			st.nl.herb -= 1
			st.potion += 1

func _di(a: Dictionary, h: float, x: float, v: float) -> bool:
	if absf(a.h - h) > .001:
		if absf(a.x - XT) > 1.5 and absf(a.h - roundf(a.h)) < .001:
			a.dir = signi(int(XT - a.x)) if absf(XT - a.x) >= 1 else a.dir
			a.x = move_toward(a.x, XT, v)
		else: a.h = move_toward(a.h, h, v / 80.0)
		a.di = true
		return false
	a.h = h
	if absf(a.x - x) < .5:
		a.di = false
		return true
	a.dir = 1 if x > a.x else -1
	a.x = move_toward(a.x, x, v)
	a.di = true
	return false

func _nhan_vien(dt: float, g: float) -> void:
	var bo := []
	for c in st.nv.values():
		var v: Dictionary = vt[c.id]
		v.danh = maxf(0, v.danh - dt)
		if c.di != "":
			_di(v, 0, -230, 46 * dt)
			continue
		var p := noi(c)
		# sức, máu, tâm trạng
		var nghi: bool = c.giuong != "" and p and p.id == c.giuong
		var tc := 1 - minf(.5, chi(c, "E") * .03)
		if nghi and p.loai == "bedroom": c.suc = minf(1, c.suc + .13 * D.HE_CAP[p.cap - 1] * g)
		elif c.phong == "" or nghi: c.suc = minf(1, c.suc + .03 * g)
		elif not raid: c.suc = maxf(0, c.suc - .024 * tc * (.7 if c.cay.lam >= 2 else 1.0) * g)
		if not raid: c.hp = minf(1, c.hp + (.16 * D.HE_CAP[p.cap - 1] if nghi and p.loai == "hospital" else .02) * g)
		if c.thuong and c.hp >= .6:
			c.thuong = false
			bao.emit("%s đã bình phục." % c.ten, "tot")
		if c.giuong != "" and not raid and c.suc >= .98 and c.hp >= .98: c.giuong = ""
		if c.giuong == "" and not raid:
			if c.thuong or c.hp < .35: _tim_giuong(c, ["hospital", "bedroom"])
			elif c.suc < .18: _tim_giuong(c, ["bedroom"])
		var muc: float = 55.0 + st.cap * 2.0
		if p and not nghi and p.loai in D.LOP[c.lop].hop: muc += 10
		if c.suc < .2: muc -= 25
		if c.phong == "" and not nghi: muc -= 5
		muc -= 25 * st.no_luong
		c.vui = move_toward(c.vui, clampf(muc, 0, 100), .7 * g)
		c.buon = c.buon + g if c.vui < 12 else 0.0
		if c.buon > 48 and st.nv.size() > 2 and not raid: bo.append(c)
		if raid and raid.tt == "danh" and not c.thuong: continue        # đang chiến đấu, _raid điều khiển
		# đi lại
		var chay := 40.0 * dt
		if not p:
			if v.cho <= 0:
				v.dx = randf_range(20, 140)
				v.cho = randf_range(3, 9)
			v.cho -= dt
			_di(v, 0, X0 + v.dx, chay * .6)
		elif v.viec:
			var k: Dictionary = v.viec
			if k.tt != "san" or k.ph != p.id:
				v.viec = {}
			elif not v.get("cam", false):
				if _di(v, p.f, X0 + p.x * RW + 8, chay * (.5 + .55 * hs(c, p))): v.cam = true
			elif _di(v, p.f, k.x - 9 * (1 if k.x > v.x else -1), chay * (.5 + .55 * hs(c, p))): _bung(k, c)
		else:
			v.cho -= dt
			if v.cho <= 0:
				v.cho = randf_range(2, 7)
				v.dx = randf_range(14, RW - 14)
			_di(v, p.f, X0 + p.x * RW + v.dx, chay * (.55 if absf(v.h - p.f) < .01 and v.x > X0 + p.x * RW and v.x < X0 + p.x * RW + RW else 1.4))
	for c in bo:
		if st.t < st.get("nghi_toi", 0.0): break         # mỗi ngày nhiều nhất một người bỏ đi
		st.nghi_toi = st.t + 24
		bao.emit("%s bất mãn quá lâu và đã nghỉ việc." % c.ten, "xau")
		sa_thai(c)

func _tim_giuong(c: Dictionary, loai: Array) -> void:
	for l in loai:
		for p in st.ph.values():
			if p.loai == l and not p.hong and nguoi_o(p).size() < cho(p):
				c.giuong = p.id
				return

func uong_potion(c: Dictionary) -> bool:
	if st.potion < 1 or (c.hp >= 1 and not c.thuong): return false
	st.potion -= 1
	c.hp = minf(1, c.hp + .5)
	c.thuong = c.thuong and c.hp < .5
	tieng.emit("phep")
	return true

# ───────── khách ─────────
func mon_co() -> Array:
	var a := []
	for k in D.MON:
		var m: Dictionary = D.MON[k]
		if st.cap >= m.cap and st.menu[k] and (not m.has("congthuc") or st.congthuc) and st.food >= m.food and st.water >= m.water and (not m.has("nl") or st.nl[m.nl] > 0): a.append(k)
	return a
func khoang_khach() -> float:
	var v: float = 15.0 - st.rep * .085 - st.cap * .3
	if st.sk == "le": v *= .5
	return maxf(v, 3.2)

func _ghe_trong(sang: bool) -> Array:
	for l in (["vip", "dining"] if sang else ["dining"]):
		for p in st.ph.values():
			if p.loai != l or p.hong: continue
			var dung := {}
			for k in khach: if k.ph == p.id: dung[k.ghe] = true
			for i in GHE[l][p.cap - 1]: if not dung.has(i): return [p, i]
	return []
static func x_ghe(p: Dictionary, i: int) -> float:
	var n: int = GHE[p.loai][p.cap - 1]
	return X0 + p.x * RW + 24 + i * (RW - 44) / (n - 1)

func _them_khach() -> void:
	var ts := []
	var ks: Array = D.KHACH.keys()
	for k in ks:
		var w: float = D.KHACH[k].ts if st.rep >= D.KHACH[k].rep else 0.0
		if st.sk == "tiec" and k == "noble": w = 25
		if (st.huong == "adv" and k == "adventurer") or (st.huong == "magic" and k == "mage") or (st.huong == "royal" and k == "noble") or (st.huong == "monster" and k == "monster"): w *= 2.2
		ts.append(w)
	var l: String = ks[_quay(ts)]
	var r: Dictionary = D.KHACH[l]
	var kn: float = r.kien * randf_range(.85, 1.2)
	var rc := phong_loai("reception")
	if rc: kn *= 1.15 + .12 * minf(hs_phong(rc), 4)
	khach.append({"loai": l, "hat": randi() % 10000, "h": 0.0, "x": -220.0, "dir": 1, "di": true, "tt": "vao", "ph": "", "ghe": -1, "mon": "", "kien": kn, "km": kn, "t": 0.0, "lau": 0.0})

func _khach(dt: float) -> void:
	_kt -= dt
	if _kt <= 0 and not raid:
		_kt = khoang_khach() * randf_range(.6, 1.4)
		var q := 0
		for k in khach: if k.tt in ["vao", "cho"]: q += 1
		if q < 5 + (3 if co_phong("reception") else 0): _them_khach()
	var hang := 0
	for k in khach.duplicate():
		var v := 34.0 * dt
		match k.tt:
			"vao", "cho":
				var g := _ghe_trong(D.KHACH[k.loai].get("sang", false)) if k.x > -60 else []
				if g:
					k.ph = g[0].id
					k.ghe = g[1]
					k.tt = "toi"
				else:
					if _di(k, 0, 10 - hang * 13, v): k.tt = "cho"
					hang += 1
					if k.tt == "cho": _cho(k, dt)
			"toi":
				var p: Dictionary = st.ph[k.ph]
				if _di(k, p.f, x_ghe(p, k.ghe), v * 1.25):
					k.tt = "goi"
					k.t = .0
			"goi":
				k.t += dt
				if k.t > 1.2:
					var a := mon_co()
					if a.is_empty(): _cho(k, dt * 3)
					else:
						var w := []
						for m in a: w.append(sqrt(D.MON[m].gia) * (4.0 if k.loai in D.MON[m].thich else 1.0))
						k.mon = a[_quay(w)]
						var m: Dictionary = D.MON[k.mon]
						st.food -= m.food
						st.water -= m.water
						if m.has("nl"): st.nl[m.nl] -= 1
						k.tt = "doi"
						k.t = 0.0
						k.lau = 0.0
						k.bep = ""
						bep.append(k)
			"doi": _cho(k, dt)
			"san":
				k.t += dt
				_cho(k, dt * .7)
				if k.tt == "san" and k.t > 16 and lam_viec(st.ph[k.ph]).is_empty(): _bung(k, {})
			"an":
				k.t += dt
				if k.t > 6: _tra_tien(k)
			"bar":
				var p: Dictionary = st.ph.get(k.bar, {})
				if not p: _ve(k, true)
				elif _di(k, p.f, X0 + p.x * RW + 30 + (k.hat % 100), v * 1.2):
					k.t += dt
					if k.t > 5:
						var tien: float = 7 * D.KHACH[k.loai].tien * (.6 + .5 * minf(hs_phong(p), 5))
						_thu(tien, k)
						_ve(k, true)
			"ve": if _di(k, 0, -230, v * (2.2 if raid else 1.3)): khach.erase(k)
	# phục vụ: giao việc cho nhân viên rảnh trong phòng
	for k in khach:
		if k.tt != "san" or k.get("ai", "") != "": continue
		for c in lam_viec(st.ph[k.ph]):
			if not vt[c.id].viec and not raid:
				vt[c.id].viec = k
				vt[c.id].cam = false
				k.ai = c.id
				break
	for k in khach:
		if k.tt == "san" and k.get("ai", "") != "" and (not vt.has(k.ai) or not is_same(vt[k.ai].viec, k)): k.ai = ""
	_nau(dt)

func _cho(k: Dictionary, dt: float) -> void:
	k.kien -= dt
	if k.kien > 0: return
	bay.emit(k.h, k.x, "Bỏ về", UI.DO)
	dem("bo")
	them_rep(-.35)
	_ve(k, false)

func _ve(k: Dictionary, _vui: bool) -> void:
	bep.erase(k)
	k.tt = "ve"
	k.ph = ""
	k.ghe = -1

func _nau(dt: float) -> void:
	if raid: return
	for p in st.ph.values():
		if p.loai != "kitchen" or p.hong: continue
		for c in lam_viec(p):
			var k = null
			for q in bep:
				if q.bep == c.id:
					k = q
					break
			if k == null:
				for q in bep:
					if q.bep == "" or not st.nv.has(q.bep) or st.nv[q.bep].phong != p.id or st.nv[q.bep].giuong != "" or st.nv[q.bep].di != "":
						k = q
						k.bep = c.id
						break
			if k == null: continue
			var v: float = hs(c, p) * D.HE_CAP[p.cap - 1] * (1.5 if mt("bep") else 1.0) * (1.2 if st.nghien.has("bep_lua") else 1.0)
			k.lau += dt * v
			if k.lau >= D.MON[k.mon].lau:
				bep.erase(k)
				k.tt = "san"
				k.t = 0.0
				k.ai = ""
				k.ngon = "gourmet" in c.tinh
				them_xp(c, 1.5 + D.MON[k.mon].gia * .03)

func _bung(k: Dictionary, c: Dictionary) -> void:
	k.tt = "an"
	k.t = 0.0
	k.charm = 0.0
	if c:
		vt[c.id].viec = {}
		vt[c.id].cam = false
		them_xp(c, 1.5)
		k.charm = _tb_co(c, "charm")

func _tra_tien(k: Dictionary) -> void:
	var m: Dictionary = D.MON[k.mon]
	var p: Dictionary = st.ph[k.ph]
	var s: float = .42 + .45 * k.kien / k.km + (.15 if k.loai in m.thich else 0.0) + (.1 if mt("den") else 0.0) + (.05 if k.get("ngon", false) else 0.0) + .04 * (p.cap - 1)
	var tien: float = m.gia * D.KHACH[k.loai].tien * (.65 + .5 * s) * (1.8 if p.loai == "vip" else 1.0) * (1 + k.charm)
	if k.loai == "monster": tien *= randf_range(.5, 2.2)
	if st.nghien.has("gia_vi"): tien *= 1.15
	if st.huong == "royal": tien *= 1.12
	for c in lam_viec(p): if "greedy" in c.tinh: tien *= 1.08
	_thu(tien, k)
	them_rep((s - .45) * .62)
	dem("khach")
	if st.cap >= 3 and s > .85 and st.xin.is_empty() and st.nv.size() < tran_nv() and randf() < .02:
		st.xin = _nv("", _quay([30.0, 40.0, 22.0, 7.0, 1.0]))
		bao.emit("Một vị khách quý mến quán và muốn xin vào làm!", "tot")
	k.ph = ""
	k.ghe = -1
	var b := phong_loai("bar")
	if b and randf() < .55 and lam_viec(b).size():
		k.tt = "bar"
		k.bar = b.id
		k.t = 0.0
	else: _ve(k, true)

func _thu(t: float, k: Dictionary) -> void:
	var b := phong_loai("treasury")
	if b: t *= 1.05 + .05 * minf(hs_phong(b), 5)
	st.gold = maxf(st.gold, minf(st.gold + t, tran("gold")))
	st.thu_gio += t * .08
	dem("thu", t)
	bay.emit(k.h, k.x, "+%d" % t, UI.GOLD)
	tieng.emit("xu")

# ───────── tuyển dụng ─────────
func gia_tuyen() -> int:
	var g: float = 160.0 + st.nv.size() * 22
	var p := phong_loai("recruit")
	if p: g *= 1 - minf(.3, hs_phong(p) * .06)
	if st.sk == "hoi": g *= .7
	return int(g)
func tuyen(ve: bool) -> Dictionary:
	if not co_phong("recruit") or st.nv.size() >= tran_nv():
		bao.emit("Cần Recruitment Room và còn chỗ ở. Xây hoặc nâng cấp Bedroom để thêm chỗ.", "xau")
		return {}
	if not tra({"ticket": 1} if ve else {"gold": gia_tuyen()}): return {}
	var tl: Array = (D.TI_LE_VE if ve else D.TI_LE_VANG).duplicate()
	if st.sk == "hoi": for i in [2, 3, 4]: tl[i] *= 1.6
	st.pity += 1
	var h := _quay(tl)
	if st.pity >= 40: h = maxi(h, 3)
	if h >= 3: st.pity = 0
	var c := _nv("", h)
	them_nv(c)
	dem("tuyen")
	tieng.emit("thang" if h >= 2 else "unlock")
	return c
func nhan_xin(dong_y: bool) -> void:
	if st.xin and dong_y and st.nv.size() < tran_nv():
		them_nv(st.xin)
		tieng.emit("unlock")
	st.xin = {}
	doi.emit()

# ───────── Expedition ─────────
func so_doi() -> int: return 1 + (1 if st.cap >= 8 else 0) + (1 if co_phong("guild") else 0)
func gui(vung: String, thoi: int, doi_: Array, mon := "") -> String:
	if st.exps.size() >= so_doi(): return "Đã hết đội có thể gửi."
	if doi_.is_empty() or doi_.size() > 4: return "Chọn từ 1 đến 4 nhân viên."
	if st.cap < D.VUNG[vung].cap: return "Khu vực chưa mở."
	if raid: return "Đang có Raid, chưa thể rời quán."
	for i in doi_:
		var c: Dictionary = st.nv[i]
		if not ranh(c): return "%s chưa sẵn sàng." % c.ten
		if c.suc < .3: return "%s đang kiệt sức." % c.ten
	var m: Dictionary = D.MON.get(mon, {})
	if m:
		var g := {"food": m.food * doi_.size(), "water": m.water * doi_.size()}
		if m.has("nl"): g[m.nl] = 1
		if not tra(g): return "Không đủ nguyên liệu nấu món mang theo."
	var lau: float = D.THOI[thoi][0] * (.8 if mt("cong") else 1.0)
	var e := {"id": ma("e"), "vung": vung, "thoi": thoi, "lau": lau, "con": lau, "doi": doi_.duplicate(), "mon": m.get("buff", ""), "log": [], "bo": 0.0, "them": {}, "cuu": false, "sk": [3, 5, 8][thoi], "skx": 0, "xong": false}
	st.exps.append(e)
	for i in doi_:
		st.nv[i].di = e.id
		st.nv[i].giuong = ""
		vt[i].viec = {}
		if m.get("buff", "") == "suc": st.nv[i].suc = 1.0
	_log(e, "Đội lên đường tới %s." % D.VUNG[vung].ten)
	tieng.emit("whoosh")
	doi.emit()
	return ""
func _log(e: Dictionary, s: String) -> void: e.log.append("[%s] %s" % [G.gio(e.lau - e.con), s])

func _tham_hiem(dt: float) -> void:
	for e in st.exps:
		if e.xong: continue
		e.con -= dt
		while e.skx < e.sk and e.lau - e.con >= e.lau * (e.skx + 1) / (e.sk + 1.0): _su_kien_exp(e)
		if e.con <= 0: _ve_exp(e)

func _su_kien_exp(e: Dictionary) -> void:
	e.skx += 1
	var s: Dictionary = D.SU_KIEN.pick_random()
	var bac: int = D.VUNG.keys().find(e.vung)
	var tot := {}
	var d := -1.0
	for i in e.doi:
		var v := chi(st.nv[i], s.chi) + (3 if e.mon == s.chi else 0) + (2 if s.k in ["ruong", "mat"] and "treasure" in st.nv[i].tinh else 0)
		if v > d:
			d = v
			tot = st.nv[i]
	if tot.lop == "thief" and s.k in ["ruong", "bay", "mat"]: d += 2
	if tot.lop == "magician" and s.k == "phep": d += 2
	if tot.lop == "hunter" and s.k == "phuc": d += 2
	var dc := 7.0 + bac * 1.7 + (3.5 if s.k == "boss" else 0.0)
	var ok := d + randf_range(0, 8) >= dc
	_log(e, "%s. %s (%s %d): %s" % [s.ten, tot.ten, D.CHI_TEN[s.chi], d, s.duoc if ok else s.hong])
	var he: float = 1 + bac * .7
	if ok:
		match s.k:
			"ruong": e.bo += .25
			"mat": e.bo += .3
			"boss": e.bo += .6
			"bay": e.bo += .08
			"thuong": e.them.gold = e.them.get("gold", 0) + 60 * he
			"phuc": e.them.mat = e.them.get("mat", 0) + 8 * he
			"npc": e.them.rep = e.them.get("rep", 0) + .6
			"phep": e.them.mana = e.them.get("mana", 0) + 18 * he
			"cuu": e.cuu = e.cuu or randf() < .45
		if s.k == "boss" and randf() < .4: e.them.ticket = e.them.get("ticket", 0) + 1
	elif s.k in ["ruong", "phuc", "boss", "bay", "phep"]:
		var y := clampf(D.VUNG[e.vung].suc / maxf(suc_doi(e.doi), 1), .3, 2.0)
		for i in e.doi: st.nv[i].hp = maxf(.04, st.nv[i].hp - randf_range(.06, .16) * y * (1.4 if s.k == "boss" else 1.0))

func _ve_exp(e: Dictionary) -> void:
	e.xong = true
	var vg: Dictionary = D.VUNG[e.vung]
	var r := suc_doi(e.doi) / float(vg.suc)
	var he: float = D.THOI[e.thoi][2] * clampf(r, .25, 1.25) * (1 + e.bo)
	if st.nghien.has("ban_do"): he *= 1.25
	if st.huong == "adv": he *= 1.2
	if st.sk == "dicu": he *= 1.4
	var thu := {}
	for k in vg.loot:
		var v: float = vg.loot[k] * he * randf_range(.85, 1.15) * (1.4 if st.huong == "monster" and st.nl.has(k) else 1.0)
		thu[k] = maxi(1, int(v))
	for k in e.them: thu[k] = thu.get(k, 0) + e.them[k]
	if randf() < .25 * D.THOI[e.thoi][2] * clampf(r, .3, 1) and st.tb.size() < tran_tb():
		var t := tao_tb("", _quay([50.0, 30.0, 12.0 + vg.cap, vg.cap * .7, vg.cap * .15]))
		e.tb = t.id
		_log(e, "Nhặt được %s (%s)." % [ten_tb(t), D.HANG_TEN[t.q]])
	for i in e.doi:
		var c: Dictionary = st.nv[i]
		c.hp = maxf(.04, c.hp - .22 * clampf(1.5 - r, .1, 1.5) * randf_range(.6, 1.3) * sqrt(D.THOI[e.thoi][2]))
		c.suc = maxf(.02, c.suc - [.2, .35, .6][e.thoi])
		c.di = ""
		them_xp(c, vg.suc * .14 * D.THOI[e.thoi][2] * clampf(r, .4, 1))
		if c.hp < .25:
			c.thuong = true
			_log(e, "%s bị thương, cần tới Hospital." % c.ten)
		vt[i].h = 0.0
		vt[i].x = -230.0
	_log(e, "Đội đã về tới quán." if r >= .7 else "Đội về quán trong tình trạng tơi tả. Cần lực chiến mạnh hơn.")
	e.thu = thu
	if e.cuu and st.nv.size() < tran_nv() and st.xin.is_empty(): st.xin = _nv("", _quay([35.0, 38.0, 20.0, 6.0, 1.0]))
	dem("exp")
	if st.cap >= 5 and randf() < .2: st.raid_toi = minf(st.raid_toi, randf_range(1, 3))
	bao.emit("Expedition ở %s đã về. Vào tab Dungeon để nhận đồ." % vg.ten, "tot")
	tieng.emit("chuong")
	doi.emit()
func nhan_exp(e: Dictionary) -> void:
	cong(e.thu)
	st.exps.erase(e)
	tieng.emit("pickup")
	doi.emit()

# ───────── Monster Raid ─────────
func he_raid() -> float: return 1 + .2 * (st.cap - 4) + .012 * pow(st.cap - 4, 2) + .02 * st.raid_lan
func bat_raid(he := 1.0) -> void:
	if raid: return
	var ds := []
	for k in D.QUAI: if st.cap >= D.QUAI[k].cap: ds.append(k)
	var q: float = (2.0 + (st.cap - 4) * 2.5 + st.rep * .03 + mini(st.raid_lan, 20) * .08) * he
	if st.raid_lan == 0: q = 2.0
	var cho_ := []
	while q > 0 and cho_.size() < 18:
		var k: String = ds.pick_random() if randf() < .65 else "goblin"
		if D.QUAI[k].gia > q + .6: k = "goblin"
		cho_.append(k)
		q -= D.QUAI[k].gia
	raid = {"tt": "bao", "t": 10.0, "cho": cho_, "quai": [], "tong": cho_.size(), "ha": 0, "pha": 0, "ban": [], "cd": 0.0, "khien": mt("khien"), "mat": {}}
	for k in khach: if k.tt != "ve": _ve(k, true)
	for c in st.nv.values():
		c.tam = ""
		vt[c.id].viec = {}
	bao.emit("MONSTER RAID! %d quái đang kéo tới. Bố trí phòng thủ ngay!" % cho_.size(), "raid")
	tieng.emit("bao_dong")
	doi.emit()

func tong_dong_vien() -> void:
	var p := o(0, 0)
	if not raid or not p: return
	for c in st.nv.values():
		var cu := noi(c)
		if ranh(c) and c.hp > .2 and not (cu and cu.loai in ["atower", "mtower", "guard"]): c.tam = p.id

static func st_sat(atk: float, giap: float) -> float: return atk * 50 / (50 + maxf(giap, 0))

func _raid(dt: float) -> void:
	raid.t -= dt
	if raid.tt == "bao":
		if raid.t > 0: return
		raid.tt = "danh"
		raid.t = 110.0
	raid.cd -= dt
	if raid.cho.size() and raid.cd <= 0:
		raid.cd = 1.1
		_them_quai(raid.cho.pop_front(), -200, 0)
	for b in raid.ban.duplicate():
		b.t -= dt
		if b.t <= 0: raid.ban.erase(b)
	var ta := []
	for c in st.nv.values(): if ranh(c) and c.hp > 0: ta.append(c)
	_ta_danh(ta, dt)
	_quai_danh(ta, dt)
	if raid.quai.is_empty() and raid.cho.is_empty(): _het_raid(true)
	elif raid.t <= 0 or raid.pha >= 3: _het_raid(false)

func _them_quai(k: String, x: float, h: float, he := 1.0) -> Dictionary:
	var m: Dictionary = D.QUAI["slime" if k == "slime_s" else k]
	var hp: float = m.hp * he_raid() * he * (.75 if raid.khien else 1.0)
	var q := {"k": k, "hp": hp, "max": hp, "h": h, "x": x, "dir": 1, "di": true, "dich": "", "cd": randf(), "cham": 0.0, "bay": {}, "danh": 0.0, "atk": m.atk * he_raid() * he}
	if k == "mimic":             # Mimic giả làm rương ngay trong phòng
		var ds: Array = st.ph.values().filter(func(p): return not p.hong)
		if ds:
			var p: Dictionary = ds.pick_random()
			q.h = float(p.f)
			q.x = X0 + p.x * RW + 80
			q.dich = p.id
	raid.quai.append(q)
	return q

func _dau_raid(c: Dictionary) -> Dictionary:
	if not raid.has("ds"): raid.ds = {}
	if not raid.ds.has(c.id):
		var d := dau(c)
		if "brave" in c.tinh: d.atk *= 1.25
		if "coward" in c.tinh: d.atk *= .75
		if c.suc < .2: d.atk *= .7
		raid.ds[c.id] = d
	return raid.ds[c.id]

func _trung(q: Dictionary, s: float, phep: bool, mau := Color.WHITE) -> void:
	var m: Dictionary = D.QUAI["slime" if q.k == "slime_s" else q.k]
	s = st_sat(s, m.res if phep else m.def)
	q.hp -= s
	bay.emit(q.h, q.x, str(int(maxf(s, 1))), mau)
	if q.hp > 0 or not raid.quai.has(q): return
	raid.quai.erase(q)
	raid.ha += 1
	tieng.emit("trung")
	if q.k == "slime": for i in 2: _them_quai("slime_s", q.x + (i * 16 - 8), q.h, .35)

func _ta_danh(ta: Array, dt: float) -> void:
	for c in ta:
		var v: Dictionary = vt[c.id]
		var p := noi(c)
		var d := _dau_raid(c)
		v.cd -= dt
		if c.giuong != "" and c.get("tam", "") == "" and c.hp < .3: continue
		var l: Dictionary = D.LOP[c.lop]
		if p and p.loai in ["atower", "mtower"] and not p.hong and absf(v.h - p.f) < .01:
			_di(v, p.f, X0 + p.x * RW + 60 + 20 * (c.hat % 3), 60 * dt)
			if v.cd <= 0 and raid.quai.size():
				var q: Dictionary = raid.quai.pick_random()
				v.cd = 1.5 / d.spd
				v.danh = .3
				raid.ban.append({"a": [v.h, v.x], "b": [q.h, q.x], "t": .25, "phep": p.loai == "mtower"})
				_trung(q, d.atk * .7 * D.HE_CAP[p.cap - 1] * (1.2 if p.loai in l.hop else 1.0), p.loai == "mtower", Color("9fd8ff"))
			continue
		# mục tiêu: cùng phòng; lính gác và người không có phòng thì đuổi theo quái gần nhất
		var gac: bool = not p or p.loai == "guard" or c.get("tam", "") != ""
		var t = null
		var xa := 1e9
		for q in raid.quai:
			if not gac and (absf(q.h - v.h) > .4 or (p and (q.x < X0 + p.x * RW - 24 or q.x > X0 + p.x * RW + RW + 24))): continue
			var k := absf(q.x - v.x) + absf(q.h - v.h) * 500
			if k < xa:
				xa = k
				t = q
		var tam: float = 22.0 if l.tam == 1 else 110.0
		if t != null:
			if absf(t.h - v.h) < .05 and absf(t.x - v.x) <= tam:
				v.di = false
				v.dir = 1 if t.x > v.x else -1
				if v.cd <= 0:
					v.cd = 1.0 / d.spd
					v.danh = .25
					if l.tam > 1: raid.ban.append({"a": [v.h, v.x], "b": [t.h, t.x], "t": .2, "phep": l.phep})
					else: tieng.emit("chem")
					var ch: bool = randf() < d.crit
					_trung(t, d.atk * randf_range(.85, 1.15) * (1.8 if ch else 1.0) * (1.2 if p and p.loai == "guard" else 1.0), l.phep, UI.GOLD if ch else Color.WHITE)
			else: _di(v, roundf(t.h) if absf(t.h - v.h) > .05 else v.h, t.x, 62 * dt)
		elif p: _di(v, p.f, X0 + p.x * RW + v.dx, 60 * dt)
		else: _di(v, 0, X0 + 30, 60 * dt)

func _quai_danh(ta: Array, dt: float) -> void:
	for q in raid.quai.duplicate():
		if q.hp <= 0: continue
		var m: Dictionary = D.QUAI["slime" if q.k == "slime_s" else q.k]
		q.cd -= dt
		q.danh = maxf(0, q.danh - dt)
		q.cham = maxf(0, q.cham - dt)
		if m.has("hoi"): q.hp = minf(q.max, q.hp + q.max * m.hoi * dt)
		for p in st.ph.values():           # bẫy
			if p.loai == "trap" and not p.hong and absf(q.h - p.f) < .05 and q.x > X0 and not q.bay.has(p.id):
				q.bay[p.id] = true
				q.cham = 4.0
				_trung(q, 45 * D.HE_CAP[p.cap - 1] * (1 + .5 * hs_phong(p)), false, Color("ffb37a"))
		if q.hp <= 0: continue
		var tam: float = 20.0 if m.tam == 1 else 90.0
		var t = null
		var xa := tam
		for c in ta:
			var v: Dictionary = vt[c.id]
			if c.hp > 0 and absf(v.h - q.h) < .3 and absf(v.x - q.x) <= xa:
				xa = absf(v.x - q.x)
				t = c
		if t != null:
			q.di = false
			q.dir = 1 if vt[t.id].x > q.x else -1
			if q.cd <= 0:
				q.cd = 1.0 / m.spd
				q.danh = .25
				var d := _dau_raid(t)
				if m.tam > 1: raid.ban.append({"a": [q.h, q.x], "b": [vt[t.id].h, vt[t.id].x], "t": .2, "phep": true})
				if randf() < d.ne: bay.emit(vt[t.id].h, vt[t.id].x, "Né", UI.KEM)
				else:
					var s := st_sat(q.atk * randf_range(.85, 1.15), d.res if m.get("phep", false) else d.def)
					t.hp -= s / d.hp
					bay.emit(vt[t.id].h, vt[t.id].x, str(int(s)), UI.DO)
					if t.hp <= 0:
						t.hp = .04
						t.thuong = true
						ta.erase(t)
						bao.emit("%s đã gục!" % t.ten, "xau")
			continue
		if not st.ph.has(q.dich) or st.ph[q.dich].hong:
			var ds := []
			var w := []
			for p in st.ph.values():
				if p.hong: continue
				ds.append(p)
				w.append({"treasury": 5.0, "fstore": 4.0, "mana": 4.0, "dining": 3.0, "kitchen": 3.0}.get(p.loai, 1.0) / (1.0 + absf(p.f - q.h)))
			if ds.is_empty(): continue
			q.dich = ds[_quay(w)].id
		var p: Dictionary = st.ph[q.dich]
		if _di(q, p.f, X0 + p.x * RW + 40 + int(q.max * 7) % 80, m.chay * dt * (.45 if q.cham > 0 else 1.0)):
			if q.cd <= 0:
				q.cd = 1.0 / m.spd
				q.danh = .25
				p.hp -= q.atk / (330.0 * (1 + .35 * (p.cap - 1)) * he_raid() * (1.6 if st.nghien.has("tuong") else 1.0))
				tieng.emit("trung")
				if p.hp <= 0: _vo(p)

func _vo(p: Dictionary) -> void:
	p.hp = 0.0
	p.hong = true
	raid.pha += 1
	var mat := {}
	match p.loai:
		"treasury": mat = {"gold": st.gold * .25}
		"fstore": mat = {"food": st.food * .35, "water": st.water * .2}
		"mana": mat = {"mana": st.mana * .5}
		"dining", "vip": them_rep(-2)
		_: mat = {"gold": st.gold * .05}
	for k in mat:
		st[k] -= mat[k]
		raid.mat[k] = raid.mat.get(k, 0) + mat[k]
	bao.emit("%s đã bị phá hỏng!" % D.PHONG[p.loai].ten, "xau")
	tieng.emit("sap")
	doi.emit()

func _het_raid(thang: bool) -> void:
	var mat: Dictionary = raid.mat
	raid = {}
	quen()
	for c in st.nv.values(): c.tam = ""
	st.raid_toi = randf_range(34, 58) - st.rep * .12
	if thang:
		st.raid_lan += 1
		dem("raid")
		var thu := {"gold": 60 + 35 * (st.cap - 4) + 3 * st.rep, "mat": 14 + 5 * st.cap, "rep": 1.8}
		if randf() < .5: thu.herb = randi_range(2, 5)
		if randf() < .25: thu.ticket = 1
		var them := ""
		if randf() < .4 and st.tb.size() < tran_tb():
			var t := tao_tb("", _quay([45.0, 32.0, 14.0, 5.0 + st.cap * .4, 1.0]))
			them = ", %s" % ten_tb(t)
		cong(thu)
		bao.emit("Đã đẩy lùi Monster Raid! Nhận %d Gold, %d Materials%s." % [thu.gold, thu.mat, them], "tot")
		tieng.emit("thang")
	else:
		them_rep(-3)
		bao.emit("Quái đã cướp phá rồi rút đi. Sửa các phòng hỏng để hoạt động lại." + ("" if mat.is_empty() else " Mất " + ke(mat) + "."), "xau")
		tieng.emit("thua")
	doi.emit()

const TEN_TN := {"gold": "Gold", "mana": "Mana", "food": "Food", "water": "Water", "mat": "Materials", "gem": "Gem", "coin": "Arena Coin", "ticket": "Vé tuyển", "potion": "Potion", "rep": "Reputation"}
static func ke(g: Dictionary) -> String:
	var a := []
	for k in g: a.append("%s %s" % [G.so(g[k]) if k != "rep" else "+%.1f" % g[k], TEN_TN.get(k, D.NL.get(k, k))])
	return ", ".join(a)

# ───────── Daily Dungeon, Arena, Raid Boss ─────────
func suc_pb(kho: int) -> int: return int(330 * pow(D.KHO_HE[kho], .88))
func sao_pb(k: String) -> int: return st.pb.get(k, 0)           # độ khó cao nhất đã vượt, tính từ 1
func pb_tran(k: String, kho: int, ids: Array) -> Tran:
	var t := Tran.new()
	for i in ids.size(): t.dv.append(Tran.tu_nv(self, st.nv[ids[i]], 0, i))
	var he: float = 1.45 * D.KHO_HE[kho]
	for d in 3:
		var w := []
		for i in 2 + (1 if d > 0 else 0): 
			# quái hạng nặng được giảm hệ số để mọi phó bản khó ngang nhau
			w.append(Tran.tu_quai(D.PHO_BAN[k][2][i % 2], 1, i, he * (.85 + .15 * d) * pow(1.9 / D.QUAI[D.PHO_BAN[k][2][i % 2]].gia, .62)))
		t.dot.append(w)
	t.so_dot = 3
	t.dv.append_array(t.dot.pop_front())
	return t
func pb_thuong(k: String, kho: int) -> Dictionary:
	var h: float = [1.0, 1.7, 2.8, 4.5, 7.0][kho]
	match k:
		"gold": return {"gold": int(450 * h)}
		"mana": return {"mana": int(140 * h), "herb": int(4 * h)}
		"hunt": return {"mat": int(90 * h), "food": int(50 * h)}
		"alch": return {"herb": int(6 * h), "berry": int(4 * h), "leaf": int(4 * h), "potion": int(1 + h / 2)}
		"relic": return {"gem": int(8 * h), "ticket": 1 + kho / 2}
	return {"mat": int(30 * h)}
func pb_xong(k: String, kho: int, thang: bool) -> Dictionary:
	dem("tran")
	if not thang: return {}
	st.ngay.pb -= 1
	st.pb[k] = maxi(sao_pb(k), kho + 1)
	dem("phoban")
	var r := pb_thuong(k, kho)
	cong(r)
	if k == "armory": for i in 2: r["tb%d" % i] = tao_tb("", _quay([50.0 - kho * 12, 32.0, 14.0 + kho * 5, 3.0 + kho * 3, .5 + kho * 1.5])).id
	for c in st.nv.values(): if c.id in st.doi_hinh.get("pb", []): them_xp(c, 40 * (kho + 1) * 1.5)
	return r

func hang_arena(d := -1) -> int: return clampi((st.arena.diem if d < 0 else d) / 200, 0, 7)
func arena_dich() -> Array:
	var a := []
	for i in 3:
		var m: int = maxi(0, st.arena.diem + [-60, 40, 160][i])
		var cap := int(5 + m / 45.0)
		var doi_ := []
		for j in 3:
			var c := _nv(["warrior", ["thief", "hunter", "warrior"].pick_random(), ["magician", "hunter"].pick_random()][j], _quay([50.0 - m / 12.0, 35.0, 8 + m / 50.0, m / 80.0, m / 300.0]))
			c.cap = maxi(1, cap + randi_range(-1, 1))
			c.vk = 1.0 + m / 280.0
			c.id = ""
			c.cay.danh = mini(3, cap / 8)
			doi_.append(c)
		var s := 0.0
		for c in doi_: s += dau(c, true).suc
		a.append({"ten": "%s của %s" % [["Đội", "Quán", "Hội"].pick_random(), D.TEN_NV.pick_random()], "doi": doi_, "suc": s, "diem": [14, 22, 32][i]})
	return a
func arena_tran(ids: Array, dich: Dictionary) -> Tran:
	var t := Tran.new()
	for i in ids.size(): t.dv.append(Tran.tu_nv(self, st.nv[ids[i]], 0, i))
	for i in dich.doi.size(): t.dv.append(Tran.tu_nv(self, dich.doi[i], 1, i))
	return t
func arena_xong(dich: Dictionary, thang: bool) -> Dictionary:
	dem("tran")
	var cu := hang_arena()
	var r := {"coin": int((10 + cu * 4 if thang else 3) * (1.25 if st.huong == "battle" else 1.0))}
	if thang:
		st.arena.diem += dich.diem
		dem("arena")
		if hang_arena() > hang_arena(st.arena.dinh):      # lần đầu lên hạng
			r.ticket = 1
			r.gem = 10 + 5 * hang_arena()
	else: st.arena.diem = maxi(0, st.arena.diem - 12)
	st.arena.dinh = maxi(st.arena.dinh, st.arena.diem)
	cong(r)
	for c in st.nv.values(): if c.id in st.doi_hinh.get("arena", []): them_xp(c, 25 + cu * 8)
	return r

func boss_tt(k: String) -> Dictionary:
	if not st.boss.has(k): st.boss[k] = {"bac": 0, "hp": float(D.BOSS[k].hp)}
	return st.boss[k]
func boss_max(k: String) -> float: return D.BOSS[k].hp * (1 + .5 * boss_tt(k).bac)
func boss_tran(k: String, ids: Array) -> Tran:
	var t := Tran.new()
	for i in ids.size(): t.dv.append(Tran.tu_nv(self, st.nv[ids[i]], 0, i))
	t.dv.append(Tran.tu_boss(k, boss_tt(k).bac, boss_tt(k).hp))
	t.han = 60.0
	return t
func boss_xong(k: String, t: Tran) -> Dictionary:
	dem("tran")
	st.ngay.boss -= 1
	var s := t.st_boss
	dem("boss", s)
	st.boss_diem.append({"k": k, "st": int(s), "ngay": Time.get_date_string_from_system()})
	st.boss_diem.sort_custom(func(a, b): return a.st > b.st)
	st.boss_diem = st.boss_diem.slice(0, 8)
	var r := {"mat": int(20 + s / 60), "gold": int(80 + s / 18)}
	for c in st.nv.values(): if c.id in st.doi_hinh.get("boss", []): them_xp(c, 60 + s / 60)
	var b := boss_tt(k)
	b.hp = 0.0
	for u in t.dv: if u.has("boss"): b.hp = maxf(0, u.hp)
	if b.hp <= 0:
		r.merge({"gem": 30 + 10 * b.bac, "ticket": 2, "boss": 4 + b.bac, "dragon": 6 if k == "dragon" else 2, "rep": 2.0}, true)
		if k == "dragon" and not st.congthuc:
			st.congthuc = true
			bao.emit("Học được công thức Ancient Dragon Steak!", "tot")
		b.bac += 1
		b.hp = boss_max(k)
		cong(r)
		r.tb0 = tao_tb("", _quay([0.0, 10.0, 45.0, 35.0, 10.0])).id
	else: cong(r)
	return r

# ───────── Cửa hàng ─────────
const HANG_BAN := [
	{"ten": "60 Food", "gia": {"gold": 55}, "cho": {"food": 60}, "ic": "food"}, {"ten": "60 Water", "gia": {"gold": 45}, "cho": {"water": 60}, "ic": "water"}, {"ten": "40 Mana", "gia": {"gold": 70}, "cho": {"mana": 40}, "ic": "mana"}, {"ten": "30 Materials", "gia": {"gold": 100}, "cho": {"mat": 30}, "ic": "mat"},
	{"ten": "5 Mana Herb", "gia": {"gold": 80}, "cho": {"herb": 5}, "ic": "herb", "cap": 3}, {"ten": "5 Mystic Leaf", "gia": {"gold": 110}, "cho": {"leaf": 5}, "ic": "leaf", "cap": 5}, {"ten": "5 Shadow Berry", "gia": {"gold": 130}, "cho": {"berry": 5}, "ic": "berry", "cap": 6}, {"ten": "3 Dragon Meat", "gia": {"gold": 280}, "cho": {"dragon": 3}, "ic": "dragon", "cap": 9},
	{"ten": "1 Potion", "gia": {"gold": 120}, "cho": {"potion": 1}, "ic": "potion"}, {"ten": "Rương trang bị", "gia": {"gold": 350}, "cho": {"ruong": 0}, "ic": "tui", "cap": 4}, {"ten": "1 vé tuyển", "gia": {"gem": 30}, "cho": {"ticket": 1}, "ic": "ticket", "cap": 3}, {"ten": "600 Gold", "gia": {"gem": 20}, "cho": {"gold": 600}, "ic": "gold"}]
const HANG_ARENA := [{"ten": "1 vé tuyển", "gia": {"coin": 40}, "cho": {"ticket": 1}, "ic": "ticket"}, {"ten": "Rương Rare trở lên", "gia": {"coin": 60}, "cho": {"ruong": 2}, "ic": "tui"}, {"ten": "3 Potion", "gia": {"coin": 25}, "cho": {"potion": 3}, "ic": "potion"}, {"ten": "120 Materials", "gia": {"coin": 30}, "cho": {"mat": 120}, "ic": "mat"}]
func gia_ban(h: Dictionary) -> Dictionary:
	var g: Dictionary = h.gia.duplicate()
	if st.sk == "doan" and g.has("gold"): g.gold = int(g.gold * .6)
	return g
## Trả về chuỗi mô tả món nhận được, rỗng nếu không mua được.
func mua(h: Dictionary) -> String:
	for k in h.cho:
		if k in ["food", "water", "mana", "mat", "gold"] and st[k] >= tran(k):
			bao.emit("Kho %s đã đầy." % TEN_TN[k], "xau")
			return ""
	if h.cho.has("ruong") and st.tb.size() >= tran_tb():
		bao.emit("Túi trang bị đã đầy.", "xau")
		return ""
	if not tra(gia_ban(h)): return ""
	tieng.emit("pickup")
	if h.cho.has("ruong"):
		var t := tao_tb("", _quay([45.0, 35.0, 15.0, 4.0, 1.0] if h.cho.ruong == 0 else [0.0, 0.0, 70.0, 25.0, 5.0]))
		return "%s (%s)" % [ten_tb(t), D.HANG_TEN[t.q]]
	cong(h.cho)
	return ke(h.cho)

# ───────── lên cấp, nghiên cứu, hướng ─────────
func muc_tieu() -> Array:
	var a := []
	var ds: Array = D.LEN_CAP.get(st.cap, [["khach", 500 + (st.cap - 10) * 250, "Phục vụ %d khách" % (500 + (st.cap - 10) * 250)], ["raid", (st.cap - 8) * 3, "Đẩy lùi %d Monster Raid" % ((st.cap - 8) * 3)], ["rep", mini(95, 66 + (st.cap - 10) * 5), "Reputation %d" % mini(95, 66 + (st.cap - 10) * 5)]])
	for q in ds:
		var v := 0.0
		match q[0]:
			"rep": v = st.rep
			"phong": v = 1.0 if co_phong(q[1]) else 0.0
			"nguoi": v = st.nv.size()
			"capnv": for c in st.nv.values(): v = maxf(v, c.cap)
			_: v = st.dem.get(q[0], 0)
		var can: float = 1.0 if q[0] == "phong" else float(q[1])
		a.append({"ten": q[2], "co": minf(floorf(v + .0001), can), "can": can, "xong": v >= can})
	return a
func len_duoc() -> bool: return st.cap < 20 and muc_tieu().all(func(q): return q.xong)
func len_cap() -> bool:
	if not len_duoc(): return false
	st.cap += 1
	cong({"gold": 80 * st.cap, "gem": 10, "ticket": 1 if st.cap % 2 else 0})
	if st.cap == 5: st.raid_toi = 8.0
	tieng.emit("len_cap")
	bao.emit("Nhà hàng lên cấp %d! Mở khoá: %s." % [st.cap, D.MO_KHOA.get(st.cap, "sức chứa lớn hơn")], "tot")
	doi.emit()
	return true
func nghien(k: String) -> bool:
	if st.nghien.has(k) or st.rp < D.NGHIEN[k][2]: return false
	st.rp -= D.NGHIEN[k][2]
	st.nghien[k] = true
	tieng.emit("len_cap")
	return true
func chon_huong(k: String) -> bool:
	if st.cap < 6 or st.huong == k: return false
	if st.huong != "" and not tra({"gold": 2000}): return false
	st.huong = k
	return true

# ───────── vắng mặt ─────────
## Sản xuất ngoại tuyến tối đa 8 giờ, hiệu suất 25%. Expedition chạy đủ thời gian. Trả về chiến lợi phẩm.
func offline(giay: float) -> Dictionary:
	giay = clampf(giay, 0, 8 * 3600)
	if giay < 60: return {}
	var g := giay / D.GIO * .25
	var cu := {}
	for k in ["gold", "mana", "food", "water", "mat"]: cu[k] = st[k]
	_san_xuat(g)
	st.gold = maxf(st.gold, minf(st.gold + st.thu_gio * g * .6, tran("gold")))
	for c in st.nv.values():
		if c.di != "": continue
		c.suc = minf(1, c.suc + .05 * g)
		c.hp = minf(1, c.hp + .05 * g)
		if c.hp >= .6: c.thuong = false
	_tham_hiem(giay)
	var r := {"giay": giay}
	for k in cu: if st[k] - cu[k] >= 1: r[k] = int(st[k] - cu[k])
	return r
