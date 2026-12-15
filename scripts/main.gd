extends Node2D
# The Floor Lies — app shell: screens, HUD, touch controls, save, screenshots.

const LV = preload("res://scripts/levels.gd")
const Game = preload("res://scripts/game.gd")
const STR = preload("res://scripts/strings.gd")

const C_BG0 := Color(0.031, 0.039, 0.078)
const C_BG1 := Color(0.078, 0.094, 0.165)
const C_GOLD := Color(0.961, 0.769, 0.318)
var accent_D := Color(0.804, 0.596, 0.196)
const C_CREAM := Color(1.0, 0.918, 0.761)
const C_MINT := Color(0.243, 0.878, 0.690)
const C_RED := Color(0.894, 0.341, 0.180)
const C_TEXT := Color(0.949, 0.937, 0.902)
const C_MUTED := Color(0.545, 0.596, 0.722)
const C_PANEL := Color(0.086, 0.102, 0.169)

var game: Node2D
var state := "menu"
var level_index := 0
var total_deaths := 0
var unlocked := 1
var muted := false
var music_muted := false
var music: AudioStreamPlayer
var cap_fx: AudioEffectCapture
var cap_buf: Array[Vector2] = []
var cap_out := ""
var colour := "amber"
var accent := Color(1.0, 0.78, 0.28)
const COLOURS := ["amber", "orange", "lime", "cyan", "pink"]
var lang := "en"
var logo: Texture2D
var art: Texture2D
var art_card: Texture2D
var load_t := 0.0
var intro_t := 0.0
var press := {}          # finger index -> target id
var anim := {}           # target id -> 0..1 press animation
var hover := Vector2.ZERO
var menu_t := 0.0
var fade := 0.0
var demo_dir := 0.0
var demo_jump := false
var demo_active := false
var shots_dir := ""
var f_reg: Font
var f_bold: Font
var f_x: Font
var f_ar_reg: Font
var f_ar_bold: Font
var f_ar_x: Font
var f_en_reg: Font
var f_en_bold: Font
var f_en_x: Font
var players: Array = []
var snd := {}
var vignette: Texture2D
var at_mode := false
var at_out := ""
var at_cap: AudioEffectCapture
var at_buf := PackedVector2Array()
var at_peak := 0.0
var at_names: Array = []
var at_i := 0
var at_frames := 0

func _ready() -> void:
	f_ar_reg = load("res://fonts/Almarai-Regular.ttf")
	f_ar_bold = load("res://fonts/Almarai-Bold.ttf")
	f_ar_x = load("res://fonts/Almarai-ExtraBold.ttf")
	f_en_reg = load("res://fonts_en/NotoSans-Regular.ttf")
	f_en_bold = load("res://fonts_en/NotoSans-Bold.ttf")
	f_en_x = load("res://fonts_en/NotoSans-Black.ttf")
	logo = load("res://img/logo_wordmark.png")
	art = load("res://img/load_bg.jpg")
	art_card = load("res://img/load_card.png")
	vignette = load("res://img/vignette.png")
	var gl := CanvasLayer.new()
	gl.layer = -1
	add_child(gl)
	game = Node2D.new()
	game.set_script(Game)
	gl.add_child(game)
	game.position = Vector2(0, -88)
	_load_save()
	_apply_lang()
	_setup_audio()
	game.set_colour(colour)
	accent = _colour_swatch(colour)
	accent_D = accent.darkened(0.28)
	state = "load"
	load_t = 0.0
	for i in 8:
		var pl := AudioStreamPlayer.new()
		pl.volume_db = -1.0
		add_child(pl)
		players.append(pl)
	await get_tree().create_timer(0.35).timeout
	play_sfx("ui")
	music = AudioStreamPlayer.new()
	music.volume_db = -15.0
	add_child(music)
	var mt = load("res://audio/music_dark_place.ogg")
	if mt != null:
		if mt is AudioStreamOggVorbis:
			mt.loop = true
		music.stream = mt
		music.play()
		music.stream_paused = music_muted
	_parse_args()

func _parse_args() -> void:
	if OS.get_cmdline_user_args().size() > 0:
		state = "menu"
	for a in OS.get_cmdline_user_args():
		if a == "--animstrip":
			_run_animstrip()
			return
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
			_run_shots()
		elif a == "--doortest":
			_run_doortest()
			return
		elif a == "--validate":
			_run_validate()
			return
		elif a == "--hidetest":
			shots_dir = "/tmp/hide"
			_run_hidetest()
			return
		elif a == "--tour":
			shots_dir = "/tmp/tour"
			_run_tour()
			return
		elif a.begins_with("--worldtest="):
			shots_dir = a.substr(12)
			_run_worldtest()
			return
		elif a.begins_with("--puzzleshot="):
			shots_dir = a.substr(13)
			_run_puzzleshot()
			return
		elif a.begins_with("--chaseshot="):
			shots_dir = a.substr(12)
			_run_chaseshot()
			return
		elif a.begins_with("--loadshot="):
			shots_dir = a.substr(11)
			_run_loadshot()
			return
		elif a.begins_with("--worldshots="):
			shots_dir = a.substr(13)
			_run_worldshots()
		elif a.begins_with("--cap="):
			cap_out = a.substr(6)
		elif a.begins_with("--bot="):
			_run_bot(a.substr(6))
		elif a == "--finale":
			_run_finale_shot()
		elif a.begins_with("--audiotest="):
			_run_audio_test(a.substr(12))

func _wav_header(n: int, ch: int, rate: int, bits: int) -> PackedByteArray:
	var h := PackedByteArray()
	h.resize(44)
	h.encode_u32(0, 0x46464952)
	h.encode_u32(4, 36 + n)
	h.encode_u32(8, 0x45564157)
	h.encode_u32(12, 0x20746d66)
	h.encode_u32(16, 16)
	h.encode_u16(20, 1)
	h.encode_u16(22, ch)
	h.encode_u32(24, rate)
	h.encode_u32(28, rate * ch * bits / 8)
	h.encode_u16(32, ch * bits / 8)
	h.encode_u16(34, bits)
	h.encode_u32(36, 0x61746164)
	h.encode_u32(40, n)
	return h

func _run_audio_test(out_path: String) -> void:
	at_out = out_path
	at_cap = AudioEffectCapture.new()
	at_cap.buffer_length = 6.0
	AudioServer.add_bus_effect(0, at_cap)
	at_names = snd.keys()
	at_names.sort()
	at_mode = true
	at_i = 0
	at_frames = 0
	print("AUDIOTEST rate=", int(AudioServer.get_mix_rate()), " loaded=", snd.size(), " players=", players.size(), " muted=", muted, " master_db=", AudioServer.get_bus_volume_db(0))
	for n in at_names:
		var st: AudioStreamWAV = snd[n]
		var d: PackedByteArray = st.data
		var pk := 0
		var i := 0
		while i + 1 < d.size():
			var v: int = d.decode_s16(i)
			pk = max(pk, abs(v))
			i += 2
		print("AUDIOTEST stream ", n, " bytes=", d.size(), " rate=", st.mix_rate, " fmt=", st.format, " peak=", pk, " len=", st.get_length())
	play_sfx(String(at_names[0]))

func _at_tick() -> void:
	at_frames += 1
	if at_cap:
		for v in at_cap.get_buffer(at_cap.get_frames_available()):
			at_buf.append(v)
			at_peak = max(at_peak, abs(v.x))
	if at_frames % 40 == 0:
		at_i += 1
		if at_i < at_names.size():
			play_sfx(String(at_names[at_i]))
		else:
			_at_finish()

func _at_finish() -> void:
	at_mode = false
	var rate: int = int(AudioServer.get_mix_rate())
	var rms := 0.0
	for v in at_buf:
		rms += v.x * v.x
	rms = sqrt(rms / max(1.0, float(at_buf.size())))
	print("AUDIOTEST frames=", at_buf.size(), " peak=", at_peak, " rms=", rms, " secs=", float(at_buf.size()) / float(rate))
	var data := PackedByteArray()
	data.resize(at_buf.size() * 4)
	for i in at_buf.size():
		var s16 := int(clamp(at_buf[i].x, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 4, s16)
		data.encode_s16(i * 4 + 2, s16)
	var f := FileAccess.open(at_out, FileAccess.WRITE)
	if f == null:
		print("AUDIOTEST cannot write ", at_out)
	else:
		f.store_buffer(_wav_header(data.size(), 2, rate, 16))
		f.store_buffer(data)
		f.close()
		print("AUDIOTEST wrote ", at_out)
	get_tree().quit()

func v_or(b: PackedVector2Array, i: int) -> float:
	return b[i].x

func _setup_audio() -> void:
	var names := ["jump", "land", "die", "win", "warn", "spike", "slam", "crack", "doorrun", "swap", "fake", "shoot", "slide", "ui", "saw", "foot_a", "foot_b", "die_fall", "die_spike", "die_trap", "die_arrow", "lose", "win_big",
		"saw_grind", "knife_fall", "wall_drop", "spike_tick", "arrow_shot", "stone_slide", "creak", "swap_whoosh",
		"dog_bark", "dog_growl"]
	for n in names:
		var path := "res://audio/%s.wav" % n
		var st = load(path)
		if st != null:
			snd[n] = st
		else:
			push_warning("audio missing: " + path)
	AudioServer.set_bus_mute(0, false)
	AudioServer.set_bus_volume_db(0, 0.0)
	print("AUDIO loaded=", snd.size(), "/", names.size())

func _apply_lang() -> void:
	if lang == "ar":
		f_reg = f_ar_reg
		f_bold = f_ar_bold
		f_x = f_ar_x
	else:
		f_reg = f_en_reg
		f_bold = f_en_bold
		f_x = f_en_x
	if game and game.has_method("set_lang"):
		game.set_lang(lang)

func L(key: String) -> String:
	return STR.t(key, lang)

func lvl_name(i: int) -> String:
	var d: Dictionary = LV.all()[i]
	return d["name_en"] if lang == "en" else d["name"]

var sfx_last: Dictionary = {}

func sfx_gap(name: String) -> float:
	if name.begins_with("foot"):
		return 0.34
	if name == "spike" or name == "warn":
		return 0.55
	if name == "saw_grind":
		return 0.42
	if name == "knife_fall":
		return 0.30
	if name.begins_with("die"):
		return 0.7
	if name == "dog_bark":
		return 0.9
	if name == "dog_growl":
		return 0.8
	if name == "spike_tick":
		return 0.5
	if name == "arrow_shot":
		return 0.35
	if name == "stone_slide":
		return 0.6
	if name == "swap_whoosh":
		return 0.4
	if name == "creak":
		return 0.7
	if name == "wall_drop":
		return 0.6
	if name == "ui":
		return 0.05
	return 0.12

func play_sfx(name: String, db: float = 3.0) -> void:
	if muted:
		return
	if not snd.has(name):
		return
	var now := float(Time.get_ticks_msec()) / 1000.0
	if sfx_last.has(name) and now - float(sfx_last[name]) < sfx_gap(name):
		return
	sfx_last[name] = now
	for pl in players:
		if not pl.playing:
			pl.stream = snd[name]
			pl.volume_db = db
			pl.play()
			return

func _load_save() -> void:
	var f := FileAccess.open("user://save.json", FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) == TYPE_DICTIONARY:
		unlocked = clampi(int(d.get("unlocked", 1)), 1, LV.all().size())
		muted = bool(d.get("mute", false))
		music_muted = bool(d.get("music_mute", false))
		if int(d.get("ver", 0)) < 7:
			muted = false
		lang = str(d.get("lang", "en"))
		colour = str(d.get("colour", "amber"))
		if not COLOURS.has(colour):
			colour = "amber"
		if lang != "ar":
			lang = "en"

func _save() -> void:
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"unlocked": unlocked, "mute": muted, "lang": lang, "colour": colour, "music_mute": music_muted, "ver": 7}))

# ------------------------------------------------------------------ flow
func start_level(idx: int) -> void:
	level_index = idx
	game.load_level(idx, false)
	game.controls(false, false, false)
	state = "play"
	intro_t = 1.6
	press.clear()

func _on_cleared() -> void:
	total_deaths += game.deaths
	unlocked = clampi(max(unlocked, level_index + 2), 1, LV.all().size())
	_save()
	if level_index + 1 < LV.all().size():
		start_level(level_index + 1)
	else:
		state = "finale"
		press.clear()

# ------------------------------------------------------------------ input
func _input(event: InputEvent) -> void:
	if demo_active:
		return
	if event is InputEventScreenTouch:
		var idx: int = event.index
		if event.pressed:
			var tgt := _hit(event.position)
			if tgt != "":
				press[idx] = tgt
				_press_action(tgt)
		else:
			press.erase(idx)
	elif event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.keycode
		if k == KEY_ESCAPE or k == KEY_P:
			_toggle_pause()
		elif k == KEY_R and state == "play":
			game.restart()

func _hit(pos: Vector2) -> String:
	if Rect2(500, 660, 280, 52).has_point(pos):
		return "testsnd"
	if state == "play":
		if _c(pos, 1232, 56, 44):
			return "pause"
		if _c(pos, 1136, 56, 40):
			return "restart"
		if _c(pos, 112, 640, 96):
			return "left"
		if _c(pos, 296, 640, 96):
			return "right"
		if _c(pos, 1148, 626, 116):
			return "jump"
		return ""
	if state == "menu":
		if _c(pos, 1216, 56, 34):
			return "mute"
		if _c(pos, 1216, 132, 34):
			return "music"
		if Rect2(34, 34, 104, 46).has_point(pos):
			return "lang"
		if Rect2(400, 452, 480, 92).has_point(pos):
			return "play"
		if Rect2(510, 556, 260, 64).has_point(pos):
			return "levels"
		if Rect2(396, 556, 96, 64).has_point(pos):
			return "colour"
		return ""
	if state == "levels":
		if Rect2(40, 36, 56, 56).has_point(pos):
			return "back"
		for i in LV.all().size():
			if _level_cell(i).has_point(pos):
				if i < unlocked:
					return "lv%d" % i
		return ""
	if state == "pause":
		if Rect2(490, 300, 300, 78).has_point(pos):
			return "resume"
		if Rect2(490, 396, 300, 68).has_point(pos):
			return "restart2"
		if Rect2(490, 480, 300, 68).has_point(pos):
			return "menu"
		return ""
	if state == "finale":
		if Rect2(470, 470, 340, 84).has_point(pos):
			return "again"
		if Rect2(510, 570, 260, 64).has_point(pos):
			return "menu"
		return ""
	return ""

func _c(pos: Vector2, x: float, y: float, r: float) -> bool:
	return pos.distance_to(Vector2(x, y)) <= r

func _press_action(tgt: String) -> void:
	anim[tgt] = 1.0
	match tgt:
		"play":
			play_sfx("ui")
			start_level(clampi(unlocked - 1, 0, LV.all().size() - 1))
		"levels":
			play_sfx("ui")
			state = "levels"
		"back":
			play_sfx("ui")
			state = "menu"
		"colour":
			var i := COLOURS.find(colour)
			colour = COLOURS[(i + 1) % COLOURS.size()]
			game.set_colour(colour)
			accent = _colour_swatch(colour)
			accent_D = accent.darkened(0.28)
			_save()
			play_sfx("ui")
			return
		"music":
			music_muted = not music_muted
			if music:
				music.stream_paused = music_muted
			_save()
			play_sfx("ui")
			return
		"testsnd":
			muted = false
			play_sfx("win")
			game.flash = 0.2
			game.flash_col = Color(1, 1, 1)
			return
		"mute":
			muted = not muted
			_save()
		"lang":
			lang = "ar" if lang == "en" else "en"
			_apply_lang()
			_save()
		"pause":
			play_sfx("ui")
			_toggle_pause()
		"restart":
			play_sfx("ui")
			game.restart()
		"resume":
			play_sfx("ui")
			state = "play"
		"restart2":
			play_sfx("ui")
			game.restart()
			state = "play"
		"menu":
			play_sfx("ui")
			state = "menu"
			press.clear()
		"again":
			play_sfx("ui")
			total_deaths = 0
			start_level(0)
		_:
			if tgt.begins_with("lv"):
				play_sfx("ui")
				start_level(int(tgt.substr(2)))

func _toggle_pause() -> void:
	if state == "play":
		state = "pause"
	elif state == "pause":
		state = "play"

func _has(tgt: String) -> bool:
	for k in press.keys():
		if press[k] == tgt:
			return true
	return false

# ------------------------------------------------------------------ update
func _process(delta: float) -> void:
	_sync_stretch()
	if state == "load":
		load_t += delta
		if load_t > 1.7:
			state = "menu"
			load_t = 0.0
			play_sfx("ui")
		queue_redraw()
		return
	if at_mode:
		_at_tick()
	menu_t += delta
	for k in anim.keys():
		anim[k] = max(0.0, anim[k] - delta * 5.0)
	if intro_t > 0.0:
		intro_t = max(0.0, intro_t - delta)
	if game and game.has_signal("level_cleared"):
		if not game.is_connected("level_cleared", Callable(self, "_on_cleared")):
			game.connect("level_cleared", Callable(self, "_on_cleared"))
	if state == "play":
		var l := _has("left") or demo_dir < -0.1
		var r := _has("right") or demo_dir > 0.1
		var j := _has("jump") or demo_jump
		game.controls(l, r, j)
		if intro_t > 0.0:
			game.controls(false, false, false)
	else:
		game.controls(false, false, false)
	game.menu_mode = state != "play" and state != "pause"
	if game.has_method("set_lang"):
		game.set_lang(lang)
	queue_redraw()

# The game is a fixed 1280x720 canvas; on a tall phone that leaves black side bars.
# The loading screen is the one screen that must fill the frame, so it alone
# switches the window to a full-bleed viewport and back.
var stretch_full := false

func _sync_stretch() -> void:
	var want: bool = state == "load"
	if want == stretch_full:
		return
	stretch_full = want
	var w := get_window()
	if w:
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if want else Window.CONTENT_SCALE_ASPECT_KEEP

# ------------------------------------------------------------------ draw
func _draw_loading() -> void:
	var k: float = clamp(load_t / 1.7, 0.0, 1.0)
	var a: float = min(1.0, k * 3.0)
	var vw: float = get_viewport_rect().size.x
	var cx: float = vw * 0.5
	draw_rect(Rect2(0, 0, vw, 720), Color(0.045, 0.030, 0.020), true)
	if art:
		var bsc: float = 1.0 + 0.05 * k
		var bw: float = vw * bsc
		var bh: float = 720.0 * bsc
		draw_texture_rect(art, Rect2(cx - bw * 0.5, 360.0 - bh * 0.5, bw, bh), false, Color(1, 1, 1, a))
	if art_card:
		var ch: float = 690.0 * (1.0 + 0.02 * k)
		var cw: float = ch * float(art_card.get_width()) / float(art_card.get_height())
		draw_texture_rect(art_card, Rect2(cx - cw * 0.5, 336.0 - ch * 0.5, cw, ch), false, Color(1, 1, 1, a))
	# dark base under the progress line, and a soft darkening of the frame edges
	var gi := 12
	for i in gi:
		var f: float = float(i) / float(gi)
		var al: float = 0.62 * (f * f)
		draw_rect(Rect2(0, 566.0 + f * 154.0, vw, 14.0), Color(0.02, 0.015, 0.012, al), true)
	for i in 6:
		var f2: float = float(i) / 6.0
		var e: float = 0.30 * (1.0 - f2) * (1.0 - f2)
		draw_rect(Rect2(f2 * 96.0, 0, 16.0, 720), Color(0.01, 0.01, 0.012, e), true)
		draw_rect(Rect2(vw - f2 * 96.0 - 16.0, 0, 16.0, 720), Color(0.01, 0.01, 0.012, e), true)
	draw_rect(Rect2(0, 0, vw, 720), Color(0.02, 0.02, 0.03, 0.26 * (1.0 - k)), true)
	# gold progress line
	var bw := 420.0
	var bx := cx - bw * 0.5
	var by := 652.0
	draw_rect(Rect2(bx, by, bw, 3.0), Color(1, 1, 1, 0.10), true)
	draw_rect(Rect2(bx, by, bw * k, 3.0), Color(1.0, 0.80, 0.45, 0.95), true)
	for i in 3:
		var r: float = fmod(k * 3.0 + float(i) * 0.33, 1.0)
		draw_circle(Vector2(bx + bw * r, by - 22.0), 2.2, Color(1.0, 0.82, 0.5, 0.5))
	draw_string(f_reg, Vector2(0, by + 34.0), "LOADING" if lang == "en" else "جار التحميل",
		HORIZONTAL_ALIGNMENT_CENTER, vw, 18, Color(1, 1, 1, 0.45))

func _draw() -> void:
	if state == "load":
		_draw_loading()
		return
	if state == "play" or state == "pause":
		_draw_hud()
		if state == "pause":
			_draw_pause()
	elif state == "menu":
		_draw_menu()
	elif state == "levels":
		_draw_levels()
	elif state == "finale":
		_draw_finale()
	if vignette:
		draw_texture_rect(vignette, Rect2(0, 0, 1280, 720), false, Color(1, 1, 1, 1))

func _draw_menu() -> void:
	# backdrop floor strip
	draw_rect(Rect2(0, 600, 1280, 120), Color(0.055, 0.052, 0.058), true)
	draw_rect(Rect2(0, 600, 1280, 4), Color(1.0, 0.62, 0.26, 0.9), true)
	var fall := fmod(menu_t, 4.2)
	for i in 32:
		var x := float(i) * 40.0
		var off := 0.0
		if i == 12 or i == 20:
			if fall > 2.6:
				off = pow(fall - 2.6, 2.0) * 120.0
		if off < 200.0:
			draw_rect(Rect2(x + 1, 600 + off + 1, 38, 38), Color(0.085, 0.081, 0.090), true)
			draw_rect(Rect2(x + 1, 600 + off + 1, 38, 3), Color(0.85, 0.60, 0.30, 0.55), true)
	_draw_menu_hero()
	# logo
	if logo:
		var lw: float = 520.0 * (1.0 + 0.006 * sin(menu_t * 1.3))
		var lh: float = lw * float(logo.get_height()) / float(logo.get_width())
		var lx: float = 640.0 - lw * 0.5
		var ly: float = 52.0
		draw_texture_rect(logo, Rect2(lx + 3, ly + 8, lw, lh), false, Color(0, 0, 0, 0.45))
		draw_texture_rect(logo, Rect2(lx, ly, lw, lh), false, Color(1, 1, 1, 1))
		draw_string(f_reg, Vector2(0, ly + lh + 36.0), L("tagline"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, C_MUTED)
	# start button
	var label := L("play") if unlocked <= 1 else L("continue") % unlocked
	_draw_pill(Rect2(400, 452, 480, 92), label, "play", 34 if lang == "en" else 38, true)
	_draw_pill(Rect2(510, 556, 260, 64), L("levels"), "levels", 26 if lang == "en" else 30, false)
	_draw_colour_pill()
	# language + sound
	_draw_lang_pill()
	_draw_sound(Vector2(1216, 56))
	_draw_music(Vector2(1216, 132))
	draw_string(f_reg, Vector2(0, 690), "v1.5", HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 20, Color(C_MUTED.r, C_MUTED.g, C_MUTED.b, 0.7))

func _draw_menu_hero() -> void:
	var bx := 150.0
	var by := 600.0 + sin(menu_t * 2.6) * 1.5
	draw_set_transform(Vector2(bx, by + 2.0), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 20.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tex: Texture2D = game.char_texture("idle_0")
	if tex:
		draw_texture_rect(tex, Rect2(bx - 24, by - 60, 48, 58), false)

func _draw_music(c: Vector2) -> void:
	draw_circle(c, 30.0, Color(1, 1, 1, 0.05))
	draw_arc(c, 30.0, 0.0, TAU, 40, Color(1, 1, 1, 0.14), 2.0)
	var col := Color(1, 1, 1, 0.7)
	draw_line(c + Vector2(-6, 6), c + Vector2(-6, -9), col, 2.5)
	draw_line(c + Vector2(-6, -9), c + Vector2(6, -12), col, 2.5)
	draw_line(c + Vector2(6, -12), c + Vector2(6, 3), col, 2.5)
	draw_circle(c + Vector2(-9, 7), 3.6, col)
	draw_circle(c + Vector2(3, 4), 3.6, col)
	if music_muted:
		draw_line(c + Vector2(8, -8), c + Vector2(16, 8), C_RED, 2.5)

func _draw_colour_pill() -> void:
	var r := Rect2(396, 556, 96, 64)
	var a: float = anim.get("colour", 0.0)
	draw_pill_shape(r, 32.0, Color(1, 1, 1, 0.10 + a * 0.10))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), 30.0, Color(0.07, 0.08, 0.14, 0.9))
	var sw := _colour_swatch(colour)
	draw_circle(r.position + r.size * 0.5, 20.0, sw)
	draw_arc(r.position + r.size * 0.5, 20.0, 0.0, TAU, 32, Color(1, 1, 1, 0.35), 2.0)

func _colour_swatch(c: String) -> Color:
	match c:
		"orange": return Color(1.0, 0.55, 0.16)
		"lime": return Color(0.66, 0.88, 0.30)
		"cyan": return Color(0.36, 0.80, 0.88)
		"pink": return Color(1.0, 0.50, 0.62)
	return Color(1.0, 0.78, 0.28)

func _draw_audio_debug() -> void:
	var db: float = AudioServer.get_bus_volume_db(0)
	var mu: bool = AudioServer.is_bus_mute(0)
	var playing := 0
	for pl in players:
		if pl.playing:
			playing += 1
	var lines := [
		"MIX %d Hz" % int(AudioServer.get_mix_rate()),
		"BUS0 mute=%s  vol=%.1f dB" % [str(mu), db],
		"SOUNDS loaded %d / 23" % snd.size(),
		"PLAYING %d of %d" % [playing, players.size()],
		"MUTED flag %s" % str(muted),
	]
	draw_rect(Rect2(14, 14, 430, 158), Color(0.02, 0.03, 0.07, 0.82), true)
	draw_rect(Rect2(14, 14, 430, 158), Color(0.45, 0.5, 0.7, 0.5), false, 1.5)
	for i in lines.size():
		draw_string(f_reg, Vector2(26, 42 + i * 27), lines[i], HORIZONTAL_ALIGNMENT_LEFT, 410, 18, Color(0.85, 0.9, 1.0))
	var r := Rect2(500, 660, 280, 52)
	draw_pill_shape(r, 26.0, Color(1, 1, 1, 0.10))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), 24.0, Color(0.07, 0.08, 0.14, 0.92))
	draw_string(f_bold, Vector2(r.position.x, r.position.y + 34), "TEST SOUND", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 22, accent)

func _draw_lang_pill() -> void:
	var r := Rect2(34, 34, 104, 46)
	draw_pill_shape(r, 23.0, Color(1, 1, 1, 0.10))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), 21.0, Color(0.07, 0.08, 0.14, 0.9))
	var lbl := "عربي" if lang == "en" else "EN"
	draw_string(f_bold if lang == "en" else f_ar_bold, Vector2(r.position.x, r.position.y + 31), lbl, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 22, C_TEXT)

func _draw_sound(c: Vector2) -> void:
	draw_circle(c, 30.0, Color(1, 1, 1, 0.05))
	draw_arc(c, 30.0, 0.0, TAU, 40, Color(1, 1, 1, 0.14), 2.0)
	var col := Color(1, 1, 1, 0.7)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -5), c + Vector2(-3, -5), c + Vector2(3, -11), c + Vector2(3, 11), c + Vector2(-3, 5), c + Vector2(-9, 5)]), col)
	if muted:
		draw_line(c + Vector2(8, -8), c + Vector2(16, 8), C_RED, 2.5)
	else:
		draw_arc(c + Vector2(4, 0), 9.0, -0.9, 0.9, 12, col, 2.0)
		draw_arc(c + Vector2(4, 0), 14.0, -0.9, 0.9, 14, Color(1, 1, 1, 0.4), 2.0)

func _draw_pill(r: Rect2, label: String, id: String, fs: int, primary: bool) -> void:
	var a: float = anim.get(id, 0.0)
	var sc: float = 1.0 - a * 0.035
	var c: Vector2 = r.position + r.size * 0.5
	draw_set_transform(c, 0.0, Vector2(sc, sc))
	var rr := Rect2(-r.size * 0.5, r.size)
	if primary:
		draw_pill_shape(Rect2(rr.position + Vector2(0, 5), rr.size), r.size.y * 0.5, Color(0, 0, 0, 0.38))
		draw_pill_shape(rr, r.size.y * 0.5, accent_D)
		draw_pill_shape(Rect2(rr.position + Vector2(2, 2), rr.size - Vector2(4, 4)), r.size.y * 0.5 - 2.0, accent)
		draw_pill_gloss(Rect2(rr.position + Vector2(3, 3), rr.size - Vector2(6, 6)), 0.42, Color(1, 0.98, 0.88, 0.20))
		draw_string(f_x, Vector2(-r.size.x * 0.5, 16), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, Color(0.14, 0.10, 0.03))
	else:
		draw_pill_shape(rr, r.size.y * 0.5, Color(1, 1, 1, 0.13 + a * 0.10))
		draw_pill_shape(Rect2(rr.position + Vector2(2, 2), rr.size - Vector2(4, 4)), r.size.y * 0.5 - 2.0, Color(0.07, 0.08, 0.14, 0.92))
		draw_string(f_bold, Vector2(-r.size.x * 0.5, 11), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, C_TEXT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_pill_gloss(r: Rect2, frac: float, col: Color) -> void:
	var rad2: float = r.size.y * 0.5
	var yl: float = r.position.y + r.size.y * frac
	var lc := Vector2(r.position.x + rad2, r.position.y + rad2)
	var rc := Vector2(r.end.x - rad2, r.position.y + rad2)
	var t: float = asin(clamp((lc.y - yl) / rad2, 0.0, 1.0))
	var pts := PackedVector2Array()
	for i in range(13):
		var a: float = lerp(PI + t, PI * 1.5, float(i) / 12.0)
		pts.append(lc + Vector2(cos(a), sin(a)) * rad2)
	for i in range(13):
		var a2: float = lerp(PI * 1.5, TAU - t, float(i) / 12.0)
		pts.append(rc + Vector2(cos(a2), sin(a2)) * rad2)
	draw_colored_polygon(pts, col)

func draw_pill_shape(r: Rect2, rad: float, col: Color) -> void:
	var rr2: float = min(rad, min(r.size.x, r.size.y) * 0.5)
	var pts := PackedVector2Array()
	var steps := 10
	var corners := [
		[Vector2(r.position.x + rr2, r.position.y + rr2), PI, PI * 1.5],
		[Vector2(r.end.x - rr2, r.position.y + rr2), PI * 1.5, TAU],
		[Vector2(r.end.x - rr2, r.end.y - rr2), 0.0, PI * 0.5],
		[Vector2(r.position.x + rr2, r.end.y - rr2), PI * 0.5, PI],
	]
	for c in corners:
		var ctr: Vector2 = c[0]
		for i in range(steps + 1):
			var a: float = lerp(c[1], c[2], float(i) / float(steps))
			pts.append(ctr + Vector2(cos(a), sin(a)) * rr2)
	draw_colored_polygon(pts, col)

func _level_cell(i: int) -> Rect2:
	var cols := 6
	var w := 132.0
	var h := 104.0
	var gap := 22.0
	var rows := int(ceil(float(LV.all().size()) / float(cols)))
	if rows > 4:
		h = 88.0
		gap = 12.0
	var total := float(cols) * w + float(cols - 1) * gap
	var x0 := (1280.0 - total) * 0.5
	var row := int(i / cols)
	var col := i % cols
	var y0 := 190.0 if rows <= 4 else 176.0
	return Rect2(x0 + float(col) * (w + gap), y0 + float(row) * (h + gap), w, h)

func _draw_levels() -> void:
	draw_string(f_x, Vector2(0, 120), L("levels"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 58, C_CREAM)
	draw_line(Vector2(560, 146), Vector2(720, 146), Color(accent.r, accent.g, accent.b, 0.4), 2.0)
	# back
	draw_circle(Vector2(68, 64), 28.0, Color(1, 1, 1, 0.06))
	draw_arc(Vector2(68, 64), 28.0, 0.0, TAU, 40, Color(1, 1, 1, 0.14), 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(76, 50), Vector2(76, 78), Vector2(58, 64)]), C_TEXT)
	var names: Array = LV.all()
	for i in names.size():
		var cell := _level_cell(i)
		var open: bool = i < unlocked
		var a: float = anim.get("lv%d" % i, 0.0)
		var bg: Color = Color(0.106, 0.125, 0.204) if open else Color(0.086, 0.098, 0.153)
		if open:
			draw_rect(Rect2(cell.position + Vector2(0, 3), cell.size), Color(0, 0, 0, 0.3), true)
			draw_pill_shape(cell, 18.0, bg.lerp(Color(0.16, 0.19, 0.29), a))
			draw_pill_shape(Rect2(cell.position + Vector2(1, 1), Vector2(cell.size.x - 2, 3)), 2.0, Color(0.85, 0.60, 0.30, 0.55))
			draw_string(f_x, Vector2(cell.position.x, cell.position.y + cell.size.y * 0.54), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 40 if cell.size.y > 96 else 34, accent)
			draw_string(f_reg, Vector2(cell.position.x + 6, cell.position.y + cell.size.y * 0.85), lvl_name(i), HORIZONTAL_ALIGNMENT_CENTER, cell.size.x - 12, 17 if cell.size.y > 96 else 15, C_MUTED)
		else:
			draw_pill_shape(cell, 18.0, bg)
			draw_string(f_x, Vector2(cell.position.x, cell.position.y + 50), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 34, Color(0.3, 0.33, 0.43))
			var lc: Vector2 = cell.position + Vector2(cell.size.x * 0.5, cell.size.y - 26.0)
			draw_rect(Rect2(lc + Vector2(-7, -2), Vector2(14, 12)), Color(0.34, 0.37, 0.47), true)
			draw_arc(lc + Vector2(0, -3), 6.0, PI, TAU, 12, Color(0.34, 0.37, 0.47), 2.5)

func _draw_hud() -> void:
	var nm: String = lvl_name(level_index)
	# level pill
	var pw := 330.0
	var pr := Rect2(640.0 - pw * 0.5, 18.0, pw, 46.0)
	draw_pill_shape(pr, 23.0, Color(0.05, 0.06, 0.11, 0.55))
	draw_string(f_bold, Vector2(pr.position.x - 22.0, pr.position.y + 31), nm, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 24, C_TEXT)
	draw_circle(Vector2(pr.end.x - 26.0, pr.position.y + 23.0), 15.0, Color(accent.r, accent.g, accent.b, 0.16))
	draw_string(f_x, Vector2(pr.end.x - 26.0 - 15.0, pr.position.y + 31.0), str(level_index + 1), HORIZONTAL_ALIGNMENT_CENTER, 30.0, 21, accent)
	# deaths
	draw_pill_shape(Rect2(28, 20, 108, 42), 21.0, Color(0.05, 0.06, 0.11, 0.55))
	draw_circle(Vector2(52, 41), 9.0, C_CREAM)
	draw_circle(Vector2(49, 39), 2.0, Color(0.1, 0.1, 0.16))
	draw_circle(Vector2(55, 39), 2.0, Color(0.1, 0.1, 0.16))
	draw_string(f_bold, Vector2(66, 51), str(game.deaths), HORIZONTAL_ALIGNMENT_LEFT, 60.0, 24, C_TEXT)
	# pause
	var pa: float = anim.get("pause", 0.0)
	draw_circle(Vector2(1244, 44), 26.0, Color(1, 1, 1, 0.06 + pa * 0.08))
	draw_arc(Vector2(1244, 44), 26.0, 0.0, TAU, 40, Color(1, 1, 1, 0.16), 2.0)
	draw_rect(Rect2(1237, 34, 5, 20), C_TEXT, true)
	draw_rect(Rect2(1246, 34, 5, 20), C_TEXT, true)
	# restart
	var ra: float = anim.get("restart", 0.0)
	draw_circle(Vector2(1180, 44), 22.0, Color(1, 1, 1, 0.05 + ra * 0.08))
	draw_arc(Vector2(1180, 44), 22.0, 0.0, TAU, 36, Color(1, 1, 1, 0.14), 2.0)
	draw_arc(Vector2(1180, 44), 9.0, -2.4, 2.2, 18, C_TEXT, 2.6)
	draw_colored_polygon(PackedVector2Array([Vector2(1180, 31), Vector2(1174, 40), Vector2(1186, 40)]), C_TEXT)
	draw_rect(Rect2(0, 600, 1280, 120), Color(0.031, 0.039, 0.078, 0.62), true)
	draw_rect(Rect2(0, 600, 1280, 3), Color(1.0, 0.62, 0.26, 0.55), true)
	_draw_controls()
	# intro card
	if intro_t > 0.0:
		var a: float = clamp(intro_t / 0.45, 0.0, 1.0)
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.025, 0.05, 0.45 * a), true)
		draw_string(f_x, Vector2(0, 330), L("level") % (level_index + 1), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 44, Color(accent.r, accent.g, accent.b, a))
		draw_string(f_x, Vector2(0, 400), nm, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 62, Color(C_CREAM.r, C_CREAM.g, C_CREAM.b, a))
		if level_index == 0:
			draw_string(f_reg, Vector2(0, 470), L("hint"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, Color(C_MUTED.r, C_MUTED.g, C_MUTED.b, a))

func _draw_controls() -> void:
	_draw_arrow_btn(Vector2(112, 640), -1.0, anim.get("left", 0.0), 80.0)
	_draw_arrow_btn(Vector2(296, 640), 1.0, anim.get("right", 0.0), 80.0)
	var ja: float = anim.get("jump", 0.0)
	var c := Vector2(1148, 626)
	draw_circle(c, 92.0, Color(1, 1, 1, 0.065 + ja * 0.10))
	draw_arc(c, 92.0, 0.0, TAU, 64, Color(1, 1, 1, 0.20 + ja * 0.2), 3.0)
	var g := C_TEXT if ja < 0.5 else accent
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -32), c + Vector2(-27, 6), c + Vector2(27, 6)]), g)
	draw_rect(Rect2(c + Vector2(-9, 4), Vector2(18, 26)), g, true)

func _draw_arrow_btn(c: Vector2, dir: float, a: float, rad: float = 40.0) -> void:
	draw_circle(c, rad, Color(1, 1, 1, 0.050 + a * 0.10))
	draw_arc(c, rad, 0.0, TAU, 56, Color(1, 1, 1, 0.16 + a * 0.2), 3.0)
	# thumb pad
	draw_circle(c, rad * 0.52, Color(1, 1, 1, 0.045 + a * 0.09))
	draw_arc(c, rad * 0.52, 0.0, TAU, 40, Color(1, 1, 1, 0.10 + a * 0.14), 2.0)
	var g := C_TEXT if a < 0.5 else accent
	# chevron, drawn twice for a solid directional read
	for i in 2:
		var off := float(i) * 13.0
		var tip := c + Vector2((6.0 + off) * dir, 0)
		draw_line(tip, c + Vector2((-6.0 + off) * dir, -13.0), g, 5.0)
		draw_line(tip, c + Vector2((-6.0 + off) * dir, 13.0), g, 5.0)

func _draw_pause() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.025, 0.05, 0.72), true)
	draw_string(f_x, Vector2(0, 240), L("paused"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 60, C_CREAM)
	_draw_pill(Rect2(490, 300, 300, 78), L("resume"), "resume", 32, true)
	_draw_pill(Rect2(490, 396, 300, 68), L("restart"), "restart2", 26, false)
	_draw_pill(Rect2(490, 480, 300, 68), L("menu"), "menu", 26, false)

func _draw_finale() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.025, 0.05, 0.86), true)
	draw_string(f_x, Vector2(0, 250), L("cleared"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 84, C_CREAM)
	draw_string(f_bold, Vector2(0, 330), L("finale_line"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 32, C_MUTED)
	draw_string(f_reg, Vector2(0, 390), L("attempts") % total_deaths, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, accent)
	_draw_pill(Rect2(470, 470, 340, 84), L("again"), "again", 30, true)
	_draw_pill(Rect2(510, 570, 260, 64), L("menu"), "menu", 26, false)

# ------------------------------------------------------------------ demo capture
func _run_shots() -> void:
	demo_active = true
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(1.0).timeout
	await _cap("01_menu")
	lang = "ar"
	_apply_lang()
	await get_tree().create_timer(0.35).timeout
	await _cap("01b_menu_ar")
	lang = "en"
	_apply_lang()
	colour = "cyan"
	game.set_colour(colour)
	accent = _colour_swatch(colour)
	accent_D = accent.darkened(0.28)
	await get_tree().create_timer(0.3).timeout
	await _cap("01c_menu_cyan")
	colour = "amber"
	game.set_colour(colour)
	accent = _colour_swatch(colour)
	accent_D = accent.darkened(0.28)
	await get_tree().create_timer(0.25).timeout
	start_level(0)
	await get_tree().create_timer(1.9).timeout
	demo_dir = 1.0
	await get_tree().create_timer(0.85).timeout
	await _cap("02_level1")
	demo_jump = true
	await get_tree().create_timer(0.22).timeout
	demo_jump = false
	await get_tree().create_timer(0.18).timeout
	await _cap("03_level1_jump")
	demo_dir = 0.0
	start_level(3)
	await get_tree().create_timer(1.75).timeout
	demo_dir = 1.0
	await get_tree().create_timer(1.05).timeout
	demo_dir = 0.0
	await get_tree().create_timer(0.55).timeout
	await _cap("04_spikes_up")
	start_level(6)
	await get_tree().create_timer(1.75).timeout
	demo_dir = 1.0
	await get_tree().create_timer(1.0).timeout
	demo_dir = 0.0
	await get_tree().create_timer(0.15).timeout
	await _cap("05_saw")
	start_level(8)
	await get_tree().create_timer(1.75).timeout
	demo_dir = 1.0
	await get_tree().create_timer(1.9).timeout
	demo_dir = 0.0
	await get_tree().create_timer(0.1).timeout
	await _cap("06_arrows")
	state = "levels"
	await get_tree().create_timer(0.4).timeout
	await _cap("07_levels")
	demo_active = false
	get_tree().quit()

func _run_animstrip() -> void:
	demo_active = true
	DirAccess.make_dir_recursive_absolute("/tmp/strip")
	await get_tree().create_timer(0.8).timeout
	start_level(0)
	await get_tree().create_timer(0.7).timeout
	for i in 12:
		await _strip_cap("idle_%02d" % i)
		await get_tree().create_timer(0.05).timeout
	demo_dir = 1.0
	await get_tree().create_timer(0.4).timeout
	for i in 14:
		await _strip_cap("run_%02d" % i)
		await get_tree().create_timer(0.05).timeout
	demo_dir = 1.0
	var t0 := 0.0
	var k := 0
	while t0 < 7.0:
		await get_tree().process_frame
		t0 += get_process_delta_time()
		if state == "play":
			demo_dir = 1.0
			demo_jump = fmod(t0, 0.52) < 0.06
		k += 1
		if k % 2 == 0:
			await _strip_cap("jump_%03d" % int(round(t0 * 100.0)))
		demo_jump = false
	demo_dir = 0.0
	get_tree().quit()

func _strip_cap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("/tmp/strip/%s.png" % name)
	var pl = game.p
	print("STRIP %s anim=%s frame=%d spd=%d ground=%s x=%d y=%d" % [name, String(pl.get("anim_name", "")), int(pl.get("anim_frame", 0)), int(abs(pl["vel"].x)), str(pl["ground"]), int(pl["pos"].x), int(pl["pos"].y)])

func _run_finale_shot() -> void:
	demo_active = true
	shots_dir = "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(shots_dir)
	start_level(11)
	await get_tree().create_timer(0.8).timeout
	_on_cleared()
	await get_tree().create_timer(0.6).timeout
	await _cap("08_finale")
	state = "pause"
	await get_tree().create_timer(0.3).timeout
	await _cap("09_pause")
	get_tree().quit()

func _cap_start() -> void:
	cap_fx = AudioEffectCapture.new()
	cap_fx.buffer_length = 30.0
	AudioServer.add_bus_effect(0, cap_fx)
	print("CAP start rate=", int(AudioServer.get_mix_rate()))

func _cap_drain() -> void:
	if cap_fx:
		for v in cap_fx.get_buffer(cap_fx.get_frames_available()):
			cap_buf.append(v)

func _cap_write() -> void:
	var rate: int = int(AudioServer.get_mix_rate())
	var pk := 0.0
	for v in cap_buf:
		pk = max(pk, abs(v.x))
	var data := PackedByteArray()
	data.resize(cap_buf.size() * 4)
	for i in cap_buf.size():
		var s16 := int(clamp(cap_buf[i].x, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 4, s16)
		data.encode_s16(i * 4 + 2, s16)
	var f := FileAccess.open(cap_out, FileAccess.WRITE)
	if f == null:
		print("CAP cannot write ", cap_out)
	else:
		f.store_buffer(_wav_header(data.size(), 2, rate, 16))
		f.store_buffer(data)
		f.close()
		print("CAP wrote ", cap_out, " frames=", cap_buf.size(), " peak=", pk)

func _cell_blocked(d: Dictionary, cx: int, cy: int) -> bool:
	var v := Vector2(float(cx) + 0.5, float(cy) + 0.5)
	for key in ["solid", "crumble", "vanish"]:
		for r in d[key]:
			if (r as Rect2).has_point(v):
				return true
	return false

func _run_doortest() -> void:
	var bad := 0
	for i in LV.all().size():
		start_level(i)
		game.traps.clear()
		var ok: bool = game.door_probe()
		if not ok:
			bad += 1
		print("DOOR %2d %s %s" % [i + 1, "ok" if ok else "FAIL", lvl_name(i)])
	print("DOORTEST done, %d failures" % bad)
	get_tree().quit()

func _run_validate() -> void:
	var bad := 0
	var all: Array = LV.all()
	for i in all.size():
		var d: Dictionary = all[i]
		var door: Rect2 = d["door"]
		var dx := int(door.position.x)
		var dy := int(door.position.y)
		var issues: Array = []
		if dx < 1 or dx > 30:
			issues.append("door out of bounds x=%d" % dx)
		for cy in [dy, dy + 1]:
			if _cell_blocked(d, dx, cy):
				issues.append("door cell blocked at y=%d" % cy)
		var flip: bool = bool(d.get("flip", false))
		if flip:
			if not _cell_blocked(d, dx, dy - 1):
				issues.append("no ceiling over door")
		elif not _cell_blocked(d, dx, dy + 2):
			issues.append("no floor under door")
		for tr in d["traps"]:
			var t: Dictionary = tr
			if String(t.get("type", "")) == "door_run":
				var off: Vector2 = t["offset"]
				var fx := dx + int(off.x)
				var fy := dy + int(off.y)
				if _cell_blocked(d, fx, fy) or _cell_blocked(d, fx, fy + 1):
					issues.append("door_run lands inside stone at x=%d" % fx)
				if not _cell_blocked(d, fx, fy + 2):
					issues.append("door_run lands over a hole at x=%d" % fx)
			if String(t.get("type", "")) == "door_swap":
				var tov: Vector2 = t["to"]
				var sx := int(tov.x)
				var sy := int(tov.y)
				if _cell_blocked(d, sx, sy) or _cell_blocked(d, sx, sy + 1):
					issues.append("door_swap lands inside stone at x=%d" % sx)
		var sp: Vector2i = d["spawn"]
		if flip:
			if _cell_blocked(d, sp.x, sp.y) or _cell_blocked(d, sp.x, sp.y + 1):
				issues.append("spawn blocked")
		elif _cell_blocked(d, sp.x, sp.y) or _cell_blocked(d, sp.x, sp.y - 1):
			issues.append("spawn blocked")
		if issues.is_empty():
			print("LEVEL %2d ok  %s" % [i + 1, d["name_en"]])
		else:
			bad += 1
			print("LEVEL %2d FAIL %s -> %s" % [i + 1, d["name_en"], ", ".join(issues)])
	print("VALIDATE done, %d problem levels" % bad)
	get_tree().quit()

func _run_loadshot() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--winsize="):
			var wh := a.substr(10).split("x")
			if wh.size() == 2:
				get_window().size = Vector2i(int(wh[0]), int(wh[1]))
				await get_tree().process_frame
				await get_tree().process_frame
	state = "load"
	load_t = 0.0
	await get_tree().create_timer(0.6).timeout
	await _cap("load_a")
	await get_tree().create_timer(0.75).timeout
	await _cap("load_b")
	get_tree().quit()

func _run_chaseshot() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.5).timeout
	start_level(19)
	demo_dir = 1.0
	for i in 22:
		var t0 := 0.0
		while t0 < 0.28:
			await get_tree().process_frame
			t0 += get_process_delta_time()
			if game.p["ground"] and not game.floor_ahead(0.45):
				demo_jump = true
			else:
				demo_jump = false
		print("CHASE i=%d px=%.0f dog=%.0f st=%s" % [i, game.p["pos"].x, game.dog_x(), game.state])
		await _cap("chase_%02d" % i)
		if game.state != "play":
			break
	state = "levels"
	await get_tree().create_timer(0.5).timeout
	await _cap("lv_grid")
	get_tree().quit()

func _run_puzzleshot() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.5).timeout
	start_level(20)
	demo_dir = 1.0
	while game.p["pos"].x < 340.0:
		await get_tree().process_frame
	demo_dir = 0.0
	for i in 4:
		await get_tree().create_timer(0.18).timeout
		print("PUZZLE press px=%.0f bridge=%s" % [game.p["pos"].x, str(game.bridge_up(0))])
		await _cap("puzzle_press_%d" % i)
	demo_dir = 1.0
	for i in 10:
		var t0 := 0.0
		while t0 < 0.24:
			await get_tree().process_frame
			t0 += get_process_delta_time()
			if game.p["ground"] and not game.floor_ahead(0.45):
				demo_jump = true
			else:
				demo_jump = false
		print("PUZZLE run px=%.0f st=%s" % [game.p["pos"].x, game.state])
		await _cap("puzzle_run_%02d" % i)
		if game.state != "play":
			break
	get_tree().quit()

func _run_worldtest() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.5).timeout
	for spec in [[22, "hide"], [23, "dark"], [24, "upside"], [25, "ceiling"], [26, "wind"], [27, "storm"]]:
		var idx: int = int(spec[0])
		var nm: String = String(spec[1])
		start_level(idx)
		demo_dir = 1.0
		var shots := 0
		var t0 := 0.0
		while t0 < 4.2:
			await get_tree().process_frame
			var dt2 := get_process_delta_time()
			t0 += dt2
			if game.p["ground"] and not game.floor_ahead(0.45):
				demo_jump = true
			else:
				demo_jump = false
			if shots < 3 and t0 > 0.8 + float(shots) * 1.1:
				print("WT %s px=%.0f py=%.0f g=%s wind=%.0f dog=%.0f st=%s" % [nm, game.p["pos"].x, game.p["pos"].y, str(game.p["ground"]), game.wind, game.dog_x(), game.state])
				await _cap("%s_%d" % [nm, shots])
				shots += 1
			if game.state != "play":
				print("WT %s ended st=%s px=%.0f" % [nm, game.state, game.p["pos"].x])
				break
	get_tree().quit()

func _run_hidetest() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.6).timeout
	start_level(21)
	demo_dir = 1.0
	while game.p["pos"].x < 270.0:
		await get_tree().process_frame
	demo_dir = 0.0
	var t0 := 0.0
	while t0 < 2.6:
		await get_tree().process_frame
		t0 += get_process_delta_time()
		if int(t0 * 4.0) != int((t0 - get_process_delta_time()) * 4.0):
			print("HIDE t=%.2f px=%.0f dog=%.0f" % [t0, game.p["pos"].x, game.dog_x()])
	await _cap("hide_in_zone")
	# step out of cover and let it come back
	demo_dir = 1.0
	var t1 := 0.0
	while t1 < 2.0:
		await get_tree().process_frame
		t1 += get_process_delta_time()
		if int(t1 * 4.0) != int((t1 - get_process_delta_time()) * 4.0):
			print("AFTER t=%.2f px=%.0f dog=%.0f" % [t1, game.p["pos"].x, game.dog_x()])
	await _cap("hide_out")
	get_tree().quit()

func _run_tour() -> void:
	if cap_out != "":
		_cap_start()
	await get_tree().create_timer(0.6).timeout
	var nframe := 0
	var next_cap := 0.0
	for spec in [[21, 8.0], [23, 8.0], [25, 8.0], [24, 8.0]]:
		start_level(int(spec[0]))
		demo_dir = 1.0
		var t0 := 0.0
		while t0 < float(spec[1]):
			await get_tree().process_frame
			t0 += get_process_delta_time()
			if game.p["ground"] and not game.floor_ahead(0.45):
				demo_jump = true
			else:
				demo_jump = false
			if game.state != "play":
				break
			_cap_drain()
			if shots_dir != "" and t0 >= next_cap:
				next_cap = t0 + 1.0 / 15.0
				await _cap("f%04d" % nframe)
				nframe += 1
	if cap_out != "":
		_cap_write()
	get_tree().quit()

func _run_worldshots() -> void:
	demo_active = true
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.6).timeout
	await _cap("w_menu")
	for spec in [[1, "w0_gap"], [0, "w0_chasm"], [7, "w1_hall"], [14, "w2_vault"]]:
		start_level(int(spec[0]))
		await get_tree().create_timer(1.6).timeout
		await _cap(String(spec[1]))
		demo_dir = 1.0
		await get_tree().create_timer(1.0).timeout
		await _cap(String(spec[1]) + "_run")
		demo_jump = true
		await get_tree().create_timer(0.2).timeout
		demo_jump = false
		await get_tree().create_timer(0.1).timeout
		await _cap(String(spec[1]) + "_jump")
		demo_dir = 0.0
	get_tree().quit()

func _run_bot(rng_str: String) -> void:
	var parts := rng_str.split("-")
	var a := int(parts[0])
	var b := int(parts[1])
	demo_active = true
	if cap_out != "":
		_cap_start()
	await get_tree().create_timer(0.2).timeout
	for i in range(a, b + 1):
		start_level(i)
		var t0 := 0.0
		var cleared := false
		while t0 < 9.0:
			await get_tree().process_frame
			_cap_drain()
			t0 += get_process_delta_time()
			if state == "play":
				demo_dir = 1.0
				demo_jump = fmod(t0, 0.52) < 0.06
			if level_index != i:
				cleared = true
				break
		demo_jump = false
		print("BOT level=%d cleared=%s deaths=%d t=%.1f" % [i, str(cleared), game.deaths, t0])
	if cap_out != "":
		_cap_write()
	get_tree().quit()

func _cap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var p := "%s/%s.png" % [shots_dir, name]
	img.save_png(p)
	print("cap ", p, " window=", get_window().size, " vp=", get_viewport_rect().size, " img=", img.get_size())
