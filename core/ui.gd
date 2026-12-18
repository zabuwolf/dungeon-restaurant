class_name UI
## Kiểu dáng và các mảnh giao diện dùng chung.
const GOLD := Color("f2c46d")
const KEM := Color("f1e6d0")
const MO := Color("b9a68c")
const NEN := Color("241722")
const NEN2 := Color("35222f")
const VIEN := Color("6d4a3c")
const DO := Color("d2553f")
const XANH := Color("7fbf5a")
const LAM := Color("6fb7e0")
const PHAM := [Color("b8b0a4"), Color("7fbf5a"), Color("5aa7e8"), Color("b57bea"), Color("ffb13d")]

static func sb(c: Color, r := 5, bc := Color.TRANSPARENT, bw := 0, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.border_color = bc
	s.set_border_width_all(bw)
	s.set_content_margin_all(pad)
	return s

static func lab(t: String, sz := 16, c := KEM, f: Font = null, w := 0) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", c)
	l.add_theme_font_override("font", f if f else G.f_body)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if w != 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if w > 0: l.custom_minimum_size.x = w
		else: l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func btn(s: String, fn: Callable, sz := 16, w := 0, chinh := false) -> Button:
	var b := Button.new()
	b.text = s
	b.add_theme_font_override("font", G.f_bold)
	b.add_theme_font_size_override("font_size", sz)
	b.custom_minimum_size = Vector2(w, 38)
	b.focus_mode = Control.FOCUS_NONE
	var nen := Color("8c3b2a") if chinh else Color("4a2f36")
	for q in [["normal", nen, VIEN], ["hover", nen.lightened(.12), GOLD], ["pressed", nen.darkened(.2), GOLD], ["disabled", Color("2c2029"), Color("40303a")]]:
		b.add_theme_stylebox_override(q[0], sb(q[1], 5, q[2], 1, 8))
	b.add_theme_color_override("font_color", KEM)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("87766f"))
	b.pressed.connect(func(): G.sfx("tick"))
	b.pressed.connect(fn)
	return b

static func hop(c := NEN2, vien := VIEN, pad := 10) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(c, 6, vien, 1, pad))
	return p

static func doc(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v

static func ngang(sep := 8) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func luoi(cot: int, sep := 10) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cot
	g.add_theme_constant_override("h_separation", sep)
	g.add_theme_constant_override("v_separation", sep)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return g

static func cuon(con: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(con)
	return s

static func dan() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func anh(t: Texture2D, s: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.custom_minimum_size = s
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func thanh(v: float, c: Color, w := 100, h := 8) -> Control:
	var p := ProgressBar.new()
	p.max_value = 1
	p.step = .001
	p.value = v
	p.show_percentage = false
	p.custom_minimum_size = Vector2(w, h)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("background", sb(Color("160e16"), 3, Color.TRANSPARENT, 0, 0))
	p.add_theme_stylebox_override("fill", sb(c, 3, Color.TRANSPARENT, 0, 0))
	return p

static func xoa(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

static func cai_dat(b: Control) -> void:
	for s in [["Âm lượng chung", "vol"], ["Nhạc nền", "nhac"]]:
		var h := ngang()
		h.add_child(lab(s[0], 17, KEM, null, 170))
		var sl := HSlider.new()
		sl.max_value = 1
		sl.step = .05
		sl.value = G.get(s[1])
		sl.custom_minimum_size = Vector2(210, 34)
		sl.value_changed.connect(func(x):
			G.set(s[1], x)
			G.apply_vol()
			G.save())
		h.add_child(sl)
		b.add_child(h)
