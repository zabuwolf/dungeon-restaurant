extends Node
## Autoload: cài đặt, âm thanh, font dùng chung.
const CAI := "user://cai_dat.json"
var vol := 0.8
var nhac := 0.6
var bot := ""          # --bot=check | sim | ui: tự chạy để kiểm thử
var shots := ""        # --shots=<thư mục> lưu ảnh chụp
var f_body: Font = preload("res://fonts/BeVietnamPro-Regular.ttf")
var f_bold: Font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
var f_title: Font = preload("res://fonts/PlayfairDisplay.ttf")
var _cache := {}
var _mus: AudioStreamPlayer
var _cur := ""
var _luc := {}

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bot="): bot = a.substr(6)
		if a.begins_with("--shots="): shots = a.substr(8)
	_mus = AudioStreamPlayer.new()
	add_child(_mus)
	if FileAccess.file_exists(CAI):
		var d = JSON.parse_string(FileAccess.get_file_as_string(CAI))
		if d is Dictionary:
			vol = d.get("vol", .8)
			nhac = d.get("nhac", .6)
	apply_vol()

func apply_vol() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(vol, .0001)))
	_mus.volume_db = linear_to_db(maxf(nhac * .5, .0001))
	if bot != "": AudioServer.set_bus_mute(0, true)

func save() -> void:
	if bot != "": return
	var f := FileAccess.open(CAI, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"vol": vol, "nhac": nhac}))

func stream(n: String, loop := false) -> AudioStream:
	var k := n + str(loop)
	if not _cache.has(k):
		var s: AudioStreamWAV = load("res://audio/%s.wav" % n)
		if loop:
			s = s.duplicate()
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_end = int(s.get_length() * s.mix_rate)
		_cache[k] = s
	return _cache[k]

## Cùng một tiếng không phát dồn dập (game tua nhanh 4x).
func sfx(n: String, db := 0.0, pitch := 1.0) -> void:
	if bot != "": return
	var t := Time.get_ticks_msec()
	if t - _luc.get(n, -999) < 70: return
	_luc[n] = t
	var p := AudioStreamPlayer.new()
	p.stream = stream(n)
	p.pitch_scale = pitch * randf_range(.97, 1.03)
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func music(n: String) -> void:
	if n == _cur or bot != "": return
	_cur = n
	_mus.stream = stream(n, true)
	_mus.play()

func so(x: float) -> String:
	if x >= 1000000: return "%.1fM" % (x / 1000000)
	if x >= 10000: return "%.1fK" % (x / 1000)
	return str(int(x))

func gio(s: float) -> String:
	var t := int(ceilf(maxf(s, 0)))
	return "%d:%02d" % [t / 60, t % 60]

## Lề ngang tránh tai thỏ.
func le() -> float:
	if not OS.has_feature("mobile"): return 0.0
	var w := DisplayServer.window_get_size()
	var r := DisplayServer.get_display_safe_area()
	return maxf(0, maxi(r.position.x, w.x - r.end.x)) * get_viewport().get_visible_rect().size.x / maxf(w.x, 1)
