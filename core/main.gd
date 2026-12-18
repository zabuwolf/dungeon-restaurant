extends Node
## Vào game: màn logo, màn hình chính, rồi nhà hàng.
const I := preload("res://game/info.gd")
var cur: Node

func _ready() -> void:
	get_window().title = I.TEN
	get_tree().set_auto_accept_quit(false)
	if G.bot == "check":
		for d in ["core", "game"]:
			for f in DirAccess.get_files_at("res://" + d):
				if f.ends_with(".gd"): print("OK " if (load("res://%s/%s" % [d, f]) as GDScript).can_instantiate() else "LOI ", f)
		get_tree().quit()
	elif G.bot != "": Bot.new().chay(self)
	else: menu()

func _notification(w: int) -> void:
	if w in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED]:
		if cur is Choi: cur.s.luu()
		if w == NOTIFICATION_WM_CLOSE_REQUEST: get_tree().quit()

func doi(n: Node) -> void:
	if cur:
		remove_child(cur)
		cur.queue_free()
	cur = n
	add_child(n)

func menu() -> void:
	G.music("nhac_quan")
	doi(Bia.new())

func vao(moi: bool) -> void:
	var s := Sim.new()
	if moi or not s.nap(): s.moi()
	var c := Choi.new()
	c.s = s
	doi(c)

class Bia extends Control:
	var t := 0.0
	var canh := Sim.new()
	var nha: Nha
	func _ready() -> void:
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		canh.mau()
		nha = Nha.new()
		nha.s = canh
		nha.xem = true
		add_child(nha)
		var g := Gradient.new()
		g.colors = [Color(.08, .04, .09, .96), Color(.08, .04, .09, .8), Color(.08, .04, .09, 0)]
		g.offsets = [0, .34, .62]
		var gt := GradientTexture2D.new()
		gt.gradient = g
		var bg := TextureRect.new()
		bg.texture = gt
		bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(bg)
		var v := UI.doc(12)
		v.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE)
		v.offset_left = maxf(64, G.le() + 24)
		v.offset_right = v.offset_left + 440
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		add_child(v)
		v.add_child(UI.lab(I.DIA, 18, UI.GOLD, G.f_bold))
		var tl := UI.lab("Dungeon\nRestaurant", 66, UI.KEM, G.f_title)
		tl.add_theme_constant_override("line_spacing", -18)
		v.add_child(tl)
		v.add_child(UI.lab(I.MO_TA, 17, Color("d9cbb4"), null, 420))
		var m := get_parent()
		var co := Sim.co_luu()
		if co: v.add_child(UI.btn("Tiếp tục", func(): m.vao(false), 22, 300, true))
		v.add_child(UI.btn("Mở quán mới", func():
			if co: xac_nhan(m)
			else: m.vao(true), 22 if not co else 18, 300, not co))
		for q in [["Cách chơi", cach], ["Cài đặt", cai], ["Ghi công", cong]]: v.add_child(UI.btn(q[0], q[1], 18, 300))
		if not OS.has_feature("mobile"): v.add_child(UI.btn("Thoát", func(): get_tree().quit(), 18, 300))
		for c in v.get_children():
			if c is Button: c.size_flags_horizontal = SIZE_SHRINK_BEGIN
	func _process(d: float) -> void:
		canh.buoc(minf(d, .05))
	func tam(ten: String) -> VBoxContainer:
		var c := ColorRect.new()
		c.color = Color(.05, .03, .06, .88)
		c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(c)
		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		c.add_child(cc)
		var p := UI.hop(UI.NEN, UI.VIEN, 28)
		cc.add_child(p)
		var v := UI.doc(14)
		p.add_child(v)
		v.add_child(UI.lab(ten, 34, UI.GOLD, G.f_title))
		v.set_meta("dong", c)
		return v
	func dong(v: Control, ten := "Đóng") -> void:
		v.add_child(UI.btn(ten, func(): v.get_meta("dong").queue_free(), 18, 300))
	func xac_nhan(m: Node) -> void:
		var v := tam("Mở quán mới?")
		v.add_child(UI.lab("Quán đang chơi sẽ bị xoá và không lấy lại được.", 18, UI.KEM, null, 480))
		v.add_child(UI.btn("Xoá và mở quán mới", func(): m.vao(true), 18, 300, true))
		dong(v, "Giữ quán cũ")
	func cach() -> void:
		var v := tam("Cách chơi")
		var gr := UI.luoi(2, 12)
		v.add_child(gr)
		for c in I.CACH:
			gr.add_child(UI.lab(c[0], 17, UI.GOLD, G.f_bold))
			gr.add_child(UI.lab(c[1], 17))
		v.add_child(UI.lab("Bảng mục tiêu bên trái cho biết việc cần làm để lên cấp nhà hàng và mở tính năng mới.", 17, UI.MO, null, 560))
		dong(v)
	func cai() -> void:
		var v := tam("Cài đặt")
		UI.cai_dat(v)
		dong(v)
	func cong() -> void:
		var v := tam("Ghi công")
		v.add_child(UI.lab(I.GHI_CONG, 17, UI.KEM, null, 640))
		dong(v)
