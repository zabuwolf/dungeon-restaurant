class_name Tran extends RefCounted
## Bộ máy chiến đấu cho Arena, Daily Dungeon, Raid Boss. Tự động đánh, kỹ năng chủ động do người chơi bấm (hoặc tự động).
const RONG := 100.0
var dv: Array = []               # mọi đơn vị
var dot: Array = []              # các đợt quái còn lại
var so_dot := 1
var t := 0.0
var han := 90.0
var tu_dong := true
var xong := false
var thang := false
var st_boss := 0.0
var sk: Array = []               # sự kiện hình ảnh, khung nhìn đọc rồi xoá
var _cd_boss := 7.0

static func tu_nv(s: Sim, c: Dictionary, phe: int, vi_tri: int) -> Dictionary:
	var d := s.dau(c, c.has("vk"))
	var l: Dictionary = D.LOP[c.lop]
	var u := _dv(c.ten, phe, vi_tri, d.hp, d.atk, d.def, d.res, d.spd, l.tam > 1, l.phep)
	u.crit = d.crit
	u.ne = d.ne
	u.hoi = d.hoi
	u.lop = c.lop
	u.id = c.id
	u.ng = c
	u.tk = c.cay.danh >= 3
	return u
static func tu_quai(k: String, phe: int, vi_tri: int, he: float) -> Dictionary:
	var m: Dictionary = D.QUAI[k]
	var u := _dv(m.ten, phe, vi_tri, m.hp * he * 1.15, m.atk * pow(he, .75), m.def * sqrt(he), m.res * sqrt(he), m.spd, m.tam > 1, m.get("phep", false))
	u.quai = k
	u.hoi = m.get("hoi", 0.0)
	return u
static func tu_boss(k: String, bac: int, hp_con: float) -> Dictionary:
	var m: Dictionary = D.BOSS[k]
	var he := 1 + .5 * bac
	var u := _dv(m.ten, 1, 0, m.hp * he, m.atk * (1 + .3 * bac), m.def * (1 + .15 * bac), m.res * (1 + .15 * bac), .8, true, m.get("phep", false))
	u.hp = hp_con
	u.boss = k
	u.hoi = m.get("hoi", 0.0)
	u.x = 78.0
	u.y = 1.0
	return u
static func _dv(ten: String, phe: int, i: int, hp: float, atk: float, def: float, res: float, spd: float, xa: bool, phep: bool) -> Dictionary:
	var x := 34.0 - i * (11.0 if i < 3 else 8.0)
	return {"ten": ten, "phe": phe, "hp": hp, "max": hp, "atk": atk, "def": def, "res": res, "spd": spd, "xa": xa, "phep": phep, "x": x if phe == 0 else RONG - x, "y": float([1, 0, 2, 1, 0, 2][i % 6]), "cd": randf() * .5, "nang": randf() * .3, "crit": .05, "ne": .03, "hoi": 0.0, "lop": "", "id": "", "cham": 0.0, "danh": 0.0, "di": false, "dau": 0.0, "tk": false}

func song(phe: int) -> Array: return dv.filter(func(u): return u.phe == phe and u.hp > 0)

func buoc(dt: float) -> void:
	if xong: return
	t += dt
	for u in dv:
		if u.hp <= 0: continue
		u.cd -= dt * (.55 if u.cham > 0 else 1.0)
		u.cham = maxf(0, u.cham - dt)
		u.danh = maxf(0, u.danh - dt)
		u.dau = maxf(0, u.dau - dt)
		if u.hoi > 0: u.hp = minf(u.max, u.hp + u.max * u.hoi * dt)
		if u.has("boss"):
			_boss(u, dt)
		elif u.lop != "":
			u.nang = minf(1, u.nang + dt / (8.0 if not u.tk else 6.0))
			if u.nang >= 1 and (u.phe == 1 or tu_dong or u.get("bam", false)): _ky_nang(u)
		var dich := song(1 - u.phe)
		if dich.is_empty(): continue
		var m: Dictionary = dich[0]
		for q in dich: if absf(q.x - u.x) < absf(m.x - u.x): m = q
		var tam := 46.0 if u.xa else 7.0
		if m.has("boss") and not u.xa: tam = 14.0
		if absf(m.x - u.x) > tam:
			u.x = move_toward(u.x, m.x, 17 * dt * (.5 if u.cham > 0 else 1.0))
			u.di = true
		else:
			u.di = false
			if u.cd <= 0:
				u.cd = 1.0 / u.spd
				u.danh = .25
				if u.xa: sk.append({"k": "ban", "a": u, "b": m, "phep": u.phep})
				sat(u, m, 1.0)
	_ket()

func sat(a: Dictionary, b: Dictionary, he: float) -> void:
	if b.hp <= 0: return
	if he <= 1.0 and randf() < b.ne:
		sk.append({"k": "chu", "u": b, "s": "Né", "mau": UI.KEM})
		return
	var c: bool = randf() < a.crit
	var v := Sim.st_sat(a.atk * he * randf_range(.88, 1.12) * (1.8 if c else 1.0), b.res if a.phep else b.def)
	b.hp -= v
	b.dau = .15
	if b.has("boss"): st_boss += v
	sk.append({"k": "chu", "u": b, "s": str(int(maxf(v, 1))), "mau": UI.GOLD if c else (Color.WHITE if b.phe == 1 else UI.DO), "to": c})
	if b.hp <= 0:
		b.hp = 0.0
		sk.append({"k": "chet", "u": b})

func _ky_nang(u: Dictionary) -> void:
	var dich := song(1 - u.phe)
	if dich.is_empty(): return
	u.nang = 0.0
	u.bam = false
	u.danh = .35
	var m := 1.4 if u.tk else 1.0
	sk.append({"k": "kn", "u": u, "s": D.LOP[u.lop].kn[0]})
	match u.lop:
		"warrior":
			var co := false
			for q in dich:
				if absf(q.x - u.x) < 18:
					sat(u, q, 1.5 * m)
					co = true
			if not co: u.nang = .8
		"magician":
			for q in dich:
				sat(u, q, 1.1 * m)
				q.cham = 3.0
		"thief":
			var y: Dictionary = dich[0]
			for q in dich: if q.hp < y.hp: y = q
			u.x = clampf(y.x + (6 if u.phe == 0 else -6), 4, 96)
			sat(u, y, 2.6 * m)
		"hunter":
			for i in 4:
				dich = song(1 - u.phe)
				if dich.is_empty(): break
				var q: Dictionary = dich.pick_random()
				sk.append({"k": "ban", "a": u, "b": q, "phep": false})
				sat(u, q, .8 * m)

func _boss(u: Dictionary, dt: float) -> void:
	_cd_boss -= dt
	if _cd_boss > 0: return
	_cd_boss = 7.5
	var dich := song(0)
	match u.boss:
		"lord", "lich":
			if song(1).size() < 4:
				sk.append({"k": "kn", "u": u, "s": "Triệu hồi"})
				for i in 2:
					var q := tu_quai("demon" if u.boss == "lord" else "skeleton", 1, 0, u.atk / (95.0 if u.boss == "lord" else 45.0))
					q.hp *= .5
					q.max = q.hp
					q.x = 62.0
					q.y = float(i * 2)
					dv.append(q)
			else: for q in dich: sat(u, q, .7)
		"golem":
			sk.append({"k": "kn", "u": u, "s": "Địa Chấn"})
			for q in dich:
				sat(u, q, .7)
				q.cham = 3.0
		_:
			sk.append({"k": "kn", "u": u, "s": {"dragon": "Hơi Thở Rồng", "hydra": "Mưa Axit", "world": "Nuốt Chửng"}[u.boss]})
			for q in dich: sat(u, q, 1.0 if u.boss != "world" else 1.3)

func _ket() -> void:
	if song(1).is_empty():
		if dot.is_empty():
			xong = true
			thang = true
		else:
			dv = song(0)
			dv.append_array(dot.pop_front())
			for u in song(0): u.hp = minf(u.max, u.hp + u.max * .12)
			sk.append({"k": "dot"})
	elif song(0).is_empty() or t >= han: xong = true
