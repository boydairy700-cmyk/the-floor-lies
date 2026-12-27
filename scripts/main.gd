extends Node2D


const LV = preload("res://scripts/levels.gd")
const Game = preload("res://scripts/game.gd")
const STR = preload("res://scripts/strings.gd")

const C_BG0: = Color(0.031, 0.039, 0.078)
const C_BG1: = Color(0.078, 0.094, 0.165)
const C_GOLD: = Color(0.961, 0.769, 0.318)
var accent_D: = Color(0.804, 0.596, 0.196)
const C_CREAM: = Color(1.0, 0.918, 0.761)
const C_MINT: = Color(0.243, 0.878, 0.69)
const C_RED: = Color(0.894, 0.341, 0.18)
const C_TEXT: = Color(0.949, 0.937, 0.902)
const C_MUTED: = Color(0.545, 0.596, 0.722)
const C_PANEL: = Color(0.086, 0.102, 0.169)
const VERSION: = "1.9.1"
# pads whose driver name matches one of these are never bound to a player: some
# phones and headsets expose a fake pad (a fingerprint reader, a GPIO key node)
# that would otherwise sit in a player slot doing nothing
const PHANTOM_PADS: = ["fpc", "fingerprint", "uinput", "gpio-keys", "gpio_keys", "goodix"]

var game: Node2D
var state: = "menu"
var mode: = "solo"
var level_index: = 0
var total_deaths: = 0
var unlocked: = 47
var muted: = false
var music_muted: = false
var music: AudioStreamPlayer
var cap_fx: AudioEffectCapture
var cap_buf: Array[Vector2] = []
var cap_out: = ""
var colour: = "amber"
var accent: = Color(1.0, 0.78, 0.28)
const COLOURS: = ["amber", "orange", "lime", "cyan", "pink"]
var lang: = "en"
var logo: Texture2D
var art: Texture2D
var art_card: Texture2D
var load_t: = 0.0
var intro_t: = 0.0
var press: = {}
var anim: = {}
var hover: = Vector2.ZERO
var menu_t: = 0.0
var fade: = 0.0
var demo_dir: = 0.0
var demo_jump: = false
var demo_active: = false
var shots_dir: = ""
var diag: = false
var last_touch_ms: = 0
var last_input_ms: = 0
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
var snd: = {}
var vignette: Texture2D
var at_mode: = false
var at_out: = ""
var at_cap: AudioEffectCapture
var at_buf: = PackedVector2Array()
var at_peak: = 0.0
var at_names: Array = []
var at_i: = 0
var at_frames: = 0
var voice_player: AudioStreamPlayer
var voice_t: = 0.0
var drive: Array = []
var voice_text: = ""

func _ready() -> void :
	f_ar_reg = load("res://fonts/Almarai-Regular.ttf")
	f_ar_bold = load("res://fonts/Almarai-Bold.ttf")
	f_ar_x = load("res://fonts/Almarai-ExtraBold.ttf")
	f_en_reg = load("res://fonts_en/NotoSans-Regular.ttf")
	f_en_bold = load("res://fonts_en/NotoSans-Bold.ttf")
	f_en_x = load("res://fonts_en/NotoSans-Black.ttf")
	logo = load("res://img/logo_art.jpg")
	art = load("res://img/load_bg.jpg")
	art_card = load("res://img/load_card.png")
	vignette = load("res://img/vignette.png")
	var gl: = CanvasLayer.new()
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
		var pl: = AudioStreamPlayer.new()
		pl.volume_db = -1.0
		add_child(pl)
		players.append(pl)
	await get_tree().create_timer(0.35).timeout
	play_sfx("ui")
	music = AudioStreamPlayer.new()
	music.volume_db = -15.0
	add_child(music)
	for key in ["chasm", "hall", "vault", "upside", "desert"]:
		var tr = load("res://audio/music_%s.ogg" % key)
		if tr != null:
			if tr is AudioStreamOggVorbis:
				tr.loop = true
			music_bank[key] = tr
	voice_player = AudioStreamPlayer.new()
	voice_player.volume_db = 0.0
	add_child(voice_player)
	_play_music_for(2)
	if not Input.joy_connection_changed.is_connected(_on_joy_conn):
		Input.joy_connection_changed.connect(_on_joy_conn)
	for d in Input.get_connected_joypads():
		_on_joy_conn(d, true)
	_parse_args()

func _parse_args() -> void :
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
		elif a.begins_with("--secretshot="):
			shots_dir = a.substr(13)
			_run_secretshot(shots_dir)
			return
		elif a.begins_with("--soloplay="):
			shots_dir = a.substr(12)
			_run_soloplay(shots_dir)
			return
		elif a.begins_with("--stageshots="):
			shots_dir = a.substr(14)
			_run_stageshots(shots_dir)
			return
		elif a == "--parity":
			_run_parity()
			return
		elif a.begins_with("--w1shots="):
			_run_w1shots(a.substr(10))
			return
		elif a.begins_with("--srcshot="):
			_run_srcshot(a.substr(10))
			return
		elif a == "--joytest":
			_run_joytest()
			return
		elif a == "--touchtest":
			_run_touchtest()
			return
		elif a == "--coopcheck":
			_run_coopcheck()
			return
		elif a.begins_with("--coopclip="):
			shots_dir = a.substr(11)
			clip_stages = [0, 1]
			clip_budget = 26.0
			_run_coopplay(shots_dir)
			return
		elif a.begins_with("--coopplay="):
			shots_dir = a.substr(12)
			_run_coopplay(shots_dir)
			return
		elif a.begins_with("--coopshots="):
			shots_dir = a.substr(13)
			_run_coopshots(shots_dir)
			return
		elif a == "--hidetest":
			shots_dir = "/tmp/hide"
			_run_hidetest()
			return
		elif a == "--twintest":
			_run_twintest()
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
	var h: = PackedByteArray()
	h.resize(44)
	h.encode_u32(0, 1179011410)
	h.encode_u32(4, 36 + n)
	h.encode_u32(8, 1163280727)
	h.encode_u32(12, 544501094)
	h.encode_u32(16, 16)
	h.encode_u16(20, 1)
	h.encode_u16(22, ch)
	h.encode_u32(24, rate)
	h.encode_u32(28, rate * ch * bits / 8)
	h.encode_u16(32, ch * bits / 8)
	h.encode_u16(34, bits)
	h.encode_u32(36, 1635017060)
	h.encode_u32(40, n)
	return h

func _run_audio_test(out_path: String) -> void :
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
		var pk: = 0
		var i: = 0
		while i + 1 < d.size():
			var v: int = d.decode_s16(i)
			pk = max(pk, abs(v))
			i += 2
		print("AUDIOTEST stream ", n, " bytes=", d.size(), " rate=", st.mix_rate, " fmt=", st.format, " peak=", pk, " len=", st.get_length())
	play_sfx(String(at_names[0]))

func _at_tick() -> void :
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

func _at_finish() -> void :
	at_mode = false
	var rate: int = int(AudioServer.get_mix_rate())
	var rms: = 0.0
	for v in at_buf:
		rms += v.x * v.x
	rms = sqrt(rms / max(1.0, float(at_buf.size())))
	print("AUDIOTEST frames=", at_buf.size(), " peak=", at_peak, " rms=", rms, " secs=", float(at_buf.size()) / float(rate))
	var data: = PackedByteArray()
	data.resize(at_buf.size() * 4)
	for i in at_buf.size():
		var s16: = int(clamp(at_buf[i].x, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 4, s16)
		data.encode_s16(i * 4 + 2, s16)
	var f: = FileAccess.open(at_out, FileAccess.WRITE)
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

func _setup_audio() -> void :
	var names: = ["jump", "land", "die", "win", "warn", "spike", "slam", "crack", "doorrun", "swap", "fake", "shoot", "slide", "ui", "saw", "foot_a", "foot_b", "die_fall", "die_spike", "die_trap", "die_arrow", "lose", "win_big", 
		"saw_grind", "knife_fall", "wall_drop", "spike_tick", "arrow_shot", "stone_slide", "creak", "swap_whoosh", 
		"dog_bark", "dog_growl"]
	for n in names:
		var path: = "res://audio/%s.wav" % n
		var st = load(path)
		if st != null:
			snd[n] = st
		else:
			push_warning("audio missing: " + path)
	AudioServer.set_bus_mute(0, false)
	AudioServer.set_bus_volume_db(0, 0.0)
	print("AUDIO loaded=", snd.size(), "/", names.size())

var music_bank: = {}
var music_key: = ""
const MUSIC_BY_WORLD: = ["chasm", "hall", "vault", "upside", "desert"]

func _play_music_for(w: int) -> void :
	var key: String = MUSIC_BY_WORLD[clampi(w, 0, MUSIC_BY_WORLD.size() - 1)]
	if key == music_key:
		return
	if not music_bank.has(key):
		return
	music_key = key
	music.stream = music_bank[key]
	music.play()
	music.stream_paused = music_muted

func _apply_lang() -> void :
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

func lv_list() -> Array:
	return LV.coop_all() if mode == "coop" else LV.all()

func lv_count() -> int:
	return lv_list().size()

func lv_open(i: int) -> bool:
	# proof build: every stage is open so the new World 1 block can be played at once
	return true

func lvl_name(i: int) -> String:
	var d: Dictionary = lv_list()[i]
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
		return 0.3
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

func play_sfx(name: String, db: float = 3.0) -> void :
	if muted:
		return
	if not snd.has(name):
		return
	var now: = float(Time.get_ticks_msec()) / 1000.0
	if sfx_last.has(name) and now - float(sfx_last[name]) < sfx_gap(name):
		return
	sfx_last[name] = now
	for pl in players:
		if not pl.playing:
			pl.stream = snd[name]
			pl.volume_db = db
			pl.play()
			return

func _load_save() -> void :
	var f: = FileAccess.open("user://save.json", FileAccess.READ)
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

func _save() -> void :
	var f: = FileAccess.open("user://save.json", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"unlocked": unlocked, "mute": muted, "lang": lang, "colour": colour, "music_mute": music_muted, "ver": 7}))


func start_level(idx: int) -> void :
	level_index = idx
	game.set_coop(mode == "coop")
	game.set_levels(lv_list())
	game.load_level(idx, false)
	game.controls(false, false, false)
	game.controls2(false, false, false)
	state = "play"
	intro_t = 1.6
	press.clear()
	_voice_for_level()

func _voice_for_level() -> void :
	voice_t = 0.0
	voice_text = ""
	var d: Dictionary = game.data
	var key: String = String(d.get("voice", ""))
	if key == "" or muted:
		return
	var path: = "res://audio/voice/%s_%s.wav" % [key, "ar" if lang == "ar" else "en"]
	if not ResourceLoader.exists(path):
		path = "res://audio/voice/%s_en.wav" % key
		if not ResourceLoader.exists(path):
			return
	var st: AudioStream = load(path)
	if st == null:
		return
	voice_player.stream = st
	voice_player.play()
	voice_t = st.get_length() + 0.6
	voice_text = String(d.get("taunt", "")) if lang == "ar" else String(d.get("taunt_en", ""))

func _on_cleared() -> void :
	total_deaths += game.deaths
	if mode == "solo":
		unlocked = clampi(max(unlocked, level_index + 2), 1, LV.all().size())
		_save()
	if level_index + 1 < lv_count():
		start_level(level_index + 1)
	else:
		state = "finale"
		press.clear()


func _input(event: InputEvent) -> void :
	if demo_active:
		return
	last_input_ms = Time.get_ticks_msec()
	if event is InputEventScreenTouch:
		touch_seen = true
		last_touch_ms = last_input_ms
		if event.pressed:
			_touch_begin(event.index, _fix_pos(event.position))
		else:
			_touch_end(event.index)
	elif event is InputEventScreenDrag:
		touch_seen = true
		last_touch_ms = last_input_ms
		_touch_move(event.index, _fix_pos(event.position))
	elif event is InputEventMouseButton:
		# last-resort path for a device that only ever reports a mouse; it stops
		# being used the moment a real touch arrives, so the two never double-fire
		if not touch_seen and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_touch_begin(-1, _fix_pos(event.position))
			else:
				_touch_end(-1)
	elif event is InputEventKey:
		var k: int = event.keycode
		if event.pressed and not event.echo and (k == KEY_ESCAPE or k == KEY_P):
			_toggle_pause()
		elif event.pressed and not event.echo and k == KEY_R and state == "play":
			game.restart()
		var ktgt: String = _key_target(k)
		if ktgt != "":
			if event.pressed and not event.echo:
				press[100000 + k] = ktgt
			else:
				press.erase(100000 + k)
	elif event is InputEventJoypadButton:
		var jd: int = event.device
		joy_seen[jd] = Time.get_ticks_msec()
		if not joy_state.has(jd):
			joy_state[jd] = {"jump": false, "b_left": false, "b_right": false}
		match event.button_index:
			JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_DPAD_UP:
				joy_state[jd]["jump"] = event.pressed
			JOY_BUTTON_DPAD_LEFT:
				joy_state[jd]["b_left"] = event.pressed
			JOY_BUTTON_DPAD_RIGHT:
				joy_state[jd]["b_right"] = event.pressed
	elif event is InputEventJoypadMotion:
		joy_seen[event.device] = Time.get_ticks_msec()
		if event.axis == JOY_AXIS_LEFT_X:
			joy_axis[event.device] = event.axis_value

var touch_seen: = false

func _touch_begin(idx: int, pos: Vector2) -> void :
	var tgt: String = _hit(pos)
	if tgt == "":
		press.erase(idx)
		return
	press[idx] = tgt
	_press_action(tgt)

func _touch_end(idx: int) -> void :
	press.erase(idx)

func _touch_move(idx: int, pos: Vector2) -> void :
	var tgt: String = _hit(pos)
	if String(press.get(idx, "")) == tgt:
		return
	press.erase(idx)
	if tgt != "":
		press[idx] = tgt

# Godot maps touch into the 1280x720 design space for us. If a device ever hands
# us raw window pixels instead, map them so the buttons still line up.
func _fix_pos(p: Vector2) -> Vector2:
	if p.x >= 0.0 and p.y >= 0.0 and p.x <= 1280.0 and p.y <= 720.0:
		return p
	var ws: Vector2i = DisplayServer.window_get_size()
	if ws.x <= 0 or ws.y <= 0:
		return p
	var sc: float = min(float(ws.x) / 1280.0, float(ws.y) / 720.0)
	if sc <= 0.0:
		return p
	var off: = Vector2((float(ws.x) - 1280.0 * sc) * 0.5, (float(ws.y) - 720.0 * sc) * 0.5)
	return (p - off) / sc

func _notification(what: int) -> void :
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		press.clear()
		if game != null:
			game.controls(false, false, false)
			game.controls2(false, false, false)

func _hit(pos: Vector2) -> String:
	if Rect2(500, 660, 280, 52).has_point(pos):
		return "testsnd"
	if state == "play":
		if _c(pos, 1232, 56, 62):
			return "pause"
		if _c(pos, 1136, 56, 56):
			return "restart"
		if mode == "coop":
			if _c(pos, 96, 656, 74):
				return "left"
			if _c(pos, 232, 656, 74):
				return "right"
			if _c(pos, 368, 640, 84):
				return "jump"
			if _c(pos, 912, 640, 84):
				return "jump2"
			if _c(pos, 1048, 656, 74):
				return "left2"
			if _c(pos, 1184, 656, 74):
				return "right2"
			return ""
		if Rect2(0, 536, 208, 184).has_point(pos):
			return "left"
		if Rect2(200, 536, 208, 184).has_point(pos):
			return "right"
		if Rect2(1020, 500, 260, 220).has_point(pos):
			return "jump"
		return ""
	if state == "menu":
		if Rect2(540, 658, 200, 44).has_point(pos):
			return "diag"
		if _c(pos, 1216, 56, 34):
			return "mute"
		if _c(pos, 1216, 132, 34):
			return "music"
		if Rect2(34, 34, 104, 46).has_point(pos):
			return "lang"
		if Rect2(150, 34, 104, 46).has_point(pos):
			return "colour"
		if Rect2(440, 366, 400, 84).has_point(pos):
			return "play"
		if Rect2(330, 464, 290, 60).has_point(pos):
			return "coop"
		if Rect2(660, 464, 290, 60).has_point(pos):
			return "levels"
		if Rect2(440, 536, 400, 52).has_point(pos):
			return "online"
		return ""
	if state == "levels":
		if Rect2(40, 36, 56, 56).has_point(pos):
			return "back"
		if mode == "coop":
			if Rect2(390, 536, 500, 56).has_point(pos):
				return "src0"
			if Rect2(390, 606, 500, 56).has_point(pos):
				return "src1"
		for i in lv_count():
			if _level_cell(i).has_point(pos):
				if lv_open(i):
					return "lv%d" % i
		return ""
	if state == "online":
		if Rect2(470, 470, 340, 84).has_point(pos):
			return "menu"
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

func _press_action(tgt: String) -> void :
	anim[tgt] = 1.0
	match tgt:
		"diag":
			diag = not diag
			press.clear()
		"play":
			play_sfx("ui")
			mode = "solo"
			start_level(clampi(unlocked - 1, 0, LV.all().size() - 1))
		"coop":
			play_sfx("ui")
			mode = "coop"
			state = "levels"
			press.clear()
		"online":
			play_sfx("ui")
			state = "online"
			press.clear()
		"levels":
			play_sfx("ui")
			mode = "solo"
			state = "levels"
			press.clear()
		"back":
			play_sfx("ui")
			state = "menu"
			mode = "solo"
		"colour":
			var i: = COLOURS.find(colour)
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
			elif tgt.begins_with("coop"):
				play_sfx("ui")
				start_level(0)
			elif tgt == "src0":
				play_sfx("ui")
				_cycle_src(0)
			elif tgt == "src1":
				play_sfx("ui")
				_cycle_src(1)

func _toggle_pause() -> void :
	if state == "play":
		state = "pause"
	elif state == "pause":
		state = "play"

func _has(tgt: String) -> bool:
	for k in press.keys():
		if press[k] == tgt:
			return true
	return false


func _process(delta: float) -> void :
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
	if voice_t > 0.0:
		voice_t = max(0.0, voice_t - delta)
	if game and game.has_signal("level_cleared"):
		if not game.is_connected("level_cleared", Callable(self, "_on_cleared")):
			game.connect("level_cleared", Callable(self, "_on_cleared"))
	if game != null and (state == "play" or state == "pause"):
		_play_music_for(game.world)
	if state == "play" and drive.size() >= 1:
		game.controls(drive[0]["dir"] < -0.1, drive[0]["dir"] > 0.1, bool(drive[0]["jump"]))
		if drive.size() >= 2:
			game.controls2(drive[1]["dir"] < -0.1, drive[1]["dir"] > 0.1, bool(drive[1]["jump"]))
		else:
			game.controls2(false, false, false)
	elif state == "play":
		var l: bool = _has("left") or demo_dir < -0.1
		var r: bool = _has("right") or demo_dir > 0.1
		var j: bool = _has("jump") or demo_jump
		if _joy_live(joy_dev[0]):
			var d0: = _joy_dir(joy_dev[0])
			l = l or d0 < -0.1
			r = r or d0 > 0.1
			j = j or _joy_jump(joy_dev[0])
		game.controls(l, r, j)
		if mode == "coop":
			var l2: bool = _has("left2")
			var r2: bool = _has("right2")
			var j2: bool = _has("jump2")
			if _joy_live(joy_dev[1]):
				var d1: = _joy_dir(joy_dev[1])
				l2 = l2 or d1 < -0.1
				r2 = r2 or d1 > 0.1
				j2 = j2 or _joy_jump(joy_dev[1])
			game.controls2(l2, r2, j2)
		else:
			game.controls2(false, false, false)
		if intro_t > 0.0:
			game.controls(false, false, false)
			game.controls2(false, false, false)
	else:
		game.controls(false, false, false)
		game.controls2(false, false, false)
	game.menu_mode = state != "play" and state != "pause"
	if game.has_method("set_lang"):
		game.set_lang(lang)
	queue_redraw()




var stretch_full: = false

func _sync_stretch() -> void :
	var want: bool = state == "load"
	if want == stretch_full:
		return
	stretch_full = want
	var w: = get_window()
	if w:
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if want else Window.CONTENT_SCALE_ASPECT_KEEP


func _draw_loading() -> void :
	var k: float = clamp(load_t / 1.7, 0.0, 1.0)
	var a: float = min(1.0, k * 3.0)
	var vw: float = get_viewport_rect().size.x
	var cx: float = vw * 0.5
	draw_rect(Rect2(0, 0, vw, 720), Color(0.045, 0.03, 0.02), true)
	if art:
		var bsc: float = 1.0 + 0.05 * k
		var bw: float = vw * bsc
		var bh: float = 720.0 * bsc
		draw_texture_rect(art, Rect2(cx - bw * 0.5, 360.0 - bh * 0.5, bw, bh), false, Color(1, 1, 1, a))
	if art_card:
		var ch: float = 690.0 * (1.0 + 0.02 * k)
		var cw: float = ch * float(art_card.get_width()) / float(art_card.get_height())
		draw_texture_rect(art_card, Rect2(cx - cw * 0.5, 336.0 - ch * 0.5, cw, ch), false, Color(1, 1, 1, a))

	var gi: = 12
	for i in gi:
		var f: float = float(i) / float(gi)
		var al: float = 0.62 * (f * f)
		draw_rect(Rect2(0, 566.0 + f * 154.0, vw, 14.0), Color(0.02, 0.015, 0.012, al), true)
	for i in 6:
		var f2: float = float(i) / 6.0
		var e: float = 0.3 * (1.0 - f2) * (1.0 - f2)
		draw_rect(Rect2(f2 * 96.0, 0, 16.0, 720), Color(0.01, 0.01, 0.012, e), true)
		draw_rect(Rect2(vw - f2 * 96.0 - 16.0, 0, 16.0, 720), Color(0.01, 0.01, 0.012, e), true)
	draw_rect(Rect2(0, 0, vw, 720), Color(0.02, 0.02, 0.03, 0.26 * (1.0 - k)), true)

	var bw: = 420.0
	var bx: = cx - bw * 0.5
	var by: = 652.0
	draw_rect(Rect2(bx, by, bw, 3.0), Color(1, 1, 1, 0.1), true)
	draw_rect(Rect2(bx, by, bw * k, 3.0), Color(1.0, 0.8, 0.45, 0.95), true)
	for i in 3:
		var r: float = fmod(k * 3.0 + float(i) * 0.33, 1.0)
		draw_circle(Vector2(bx + bw * r, by - 22.0), 2.2, Color(1.0, 0.82, 0.5, 0.5))
	draw_string(f_reg, Vector2(0, by + 34.0), "LOADING" if lang == "en" else "جار التحميل", 
		HORIZONTAL_ALIGNMENT_CENTER, vw, 18, Color(1, 1, 1, 0.45))

func _draw() -> void :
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
	elif state == "online":
		_draw_online()
	elif state == "finale":
		_draw_finale()
	if vignette:
		draw_texture_rect(vignette, Rect2(0, 0, 1280, 720), false, Color(1, 1, 1, 1))

func _draw_menu() -> void :

	draw_rect(Rect2(0, 600, 1280, 120), Color(0.055, 0.052, 0.058), true)
	draw_rect(Rect2(0, 600, 1280, 4), Color(1.0, 0.62, 0.26, 0.9), true)
	var fall: = fmod(menu_t, 4.2)
	for i in 32:
		var x: = float(i) * 40.0
		var off: = 0.0
		if i == 12 or i == 20:
			if fall > 2.6:
				off = pow(fall - 2.6, 2.0) * 120.0
		if off < 200.0:
			draw_rect(Rect2(x + 1, 600 + off + 1, 38, 38), Color(0.085, 0.081, 0.09), true)
			draw_rect(Rect2(x + 1, 600 + off + 1, 38, 3), Color(0.85, 0.6, 0.3, 0.55), true)
	_draw_menu_hero()

	if logo:
		var lw: = 300.0
		var lh: = lw * float(logo.get_height()) / float(logo.get_width())
		var lx: float = 640.0 - lw * 0.5
		var ly: = 18.0
		var a2: float = 1.0
		var plate: = Rect2(lx - 8.0, ly - 8.0, lw + 16.0, lh + 16.0)
		draw_pill_shape(plate, 16.0, Color(0.02, 0.02, 0.03, 0.55 * a2))
		draw_texture_rect(logo, Rect2(lx + 2, ly + 6, lw, lh), false, Color(0, 0, 0, 0.4))
		draw_texture_rect(logo, Rect2(lx, ly, lw, lh), false, Color(1, 1, 1, a2))
		draw_string(f_reg, Vector2(0, ly + lh + 30.0), L("tagline"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 24, C_MUTED)

	var label: = L("play") if unlocked <= 1 else L("continue") % unlocked
	_draw_pill(Rect2(440, 366, 400, 84), label, "play", 32 if lang == "en" else 36, true)
	_draw_pill(Rect2(330, 464, 290, 60), L("coop"), "coop", 24 if lang == "en" else 26, false)
	_draw_pill(Rect2(660, 464, 290, 60), L("levels"), "levels", 24 if lang == "en" else 26, false)
	_draw_online_pill(Rect2(440, 536, 400, 52), L("online"), "online", 22 if lang == "en" else 24)

	_draw_lang_pill()
	_draw_colour_pill_at(Rect2(150, 34, 104, 46))
	_draw_sound(Vector2(1216, 56))
	_draw_music(Vector2(1216, 132))
	draw_string(f_reg, Vector2(0, 690), "v" + VERSION, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 20, Color(C_MUTED.r, C_MUTED.g, C_MUTED.b, 0.7))
	if diag:
		_draw_diag()

# tap the version line to show what this device is reporting: if the touch
# controls ever stop working again, a photo of this panel says why
func _draw_diag() -> void :
	var now: int = Time.get_ticks_msec()
	var lines: Array = []
	var ws: Vector2i = DisplayServer.window_get_size()
	lines.append("v%s   window %dx%d" % [VERSION, ws.x, ws.y])
	lines.append("touch: %s   last input %s" % ["yes" if touch_seen else "no", "-" if last_input_ms == 0 else "%dms" % (now - last_input_ms)])
	var pads: Array = Input.get_connected_joypads()
	if pads.is_empty():
		lines.append("pads: none")
	for d in pads:
		lines.append("pad %d: %s%s" % [d, Input.get_joy_name(d), " (ignored)" if _is_phantom_pad(d) else ""])
	lines.append("bound: P1=%s P2=%s  live P1=%s" % [str(joy_dev[0]), str(joy_dev[1]), "yes" if _joy_live(joy_dev[0]) else "no"])
	var w: float = 620.0
	var h: float = 26.0 + 22.0 * lines.size()
	var box: = Rect2(16, 720.0 - h - 12.0, w, h)
	draw_rect(box, Color(0.03, 0.04, 0.07, 0.88), true)
	draw_rect(box, Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.5), false, 1.5)
	for i in lines.size():
		draw_string(f_reg, Vector2(box.position.x + 12.0, box.position.y + 26.0 + 22.0 * i), String(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, w - 24.0, 16, C_CREAM)

func _draw_menu_hero() -> void :
	var bx: = 150.0
	var by: = 600.0 + sin(menu_t * 2.6) * 1.5
	draw_set_transform(Vector2(bx, by + 2.0), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 20.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tex: Texture2D = game.char_texture("idle_0")
	if tex:
		draw_texture_rect(tex, Rect2(bx - 24, by - 60, 48, 58), false)

func _draw_music(c: Vector2) -> void :
	draw_circle(c, 30.0, Color(1, 1, 1, 0.05))
	draw_arc(c, 30.0, 0.0, TAU, 40, Color(1, 1, 1, 0.14), 2.0)
	var col: = Color(1, 1, 1, 0.7)
	draw_line(c + Vector2(-6, 6), c + Vector2(-6, -9), col, 2.5)
	draw_line(c + Vector2(-6, -9), c + Vector2(6, -12), col, 2.5)
	draw_line(c + Vector2(6, -12), c + Vector2(6, 3), col, 2.5)
	draw_circle(c + Vector2(-9, 7), 3.6, col)
	draw_circle(c + Vector2(3, 4), 3.6, col)
	if music_muted:
		draw_line(c + Vector2(8, -8), c + Vector2(16, 8), C_RED, 2.5)

func _draw_colour_pill() -> void :
	_draw_colour_pill_at(Rect2(396, 556, 96, 64))

func _draw_colour_pill_at(r: Rect2) -> void :
	var a: float = anim.get("colour", 0.0)
	draw_pill_shape(r, 32.0, Color(1, 1, 1, 0.1 + a * 0.1))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), 30.0, Color(0.07, 0.08, 0.14, 0.9))
	var sw: = _colour_swatch(colour)
	draw_circle(r.position + r.size * 0.5, 18.0, sw)
	draw_arc(r.position + r.size * 0.5, 18.0, 0.0, TAU, 32, Color(1, 1, 1, 0.35), 2.0)

func _draw_online_pill(r: Rect2, label: String, id: String, fs: int) -> void :
	var a: float = anim.get(id, 0.0)
	draw_pill_shape(r, r.size.y * 0.5, Color(1, 1, 1, 0.07 + a * 0.08))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), r.size.y * 0.5 - 2.0, Color(0.07, 0.08, 0.14, 0.92))
	draw_string(f_bold, Vector2(r.position.x, r.position.y + r.size.y * 0.62), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 74.0, fs, C_TEXT)
	var tag: = Rect2(r.end.x - 78.0, r.position.y + 12.0, 64.0, r.size.y - 24.0)
	draw_pill_shape(tag, tag.size.y * 0.5, Color(accent.r, accent.g, accent.b, 0.18))
	draw_string(f_reg, Vector2(tag.position.x, tag.position.y + tag.size.y * 0.68), L("soon"), HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, 13, accent)

func _draw_online() -> void :
	draw_string(f_x, Vector2(0, 150), L("online"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 54, C_CREAM)
	draw_line(Vector2(560, 176), Vector2(720, 176), Color(accent.r, accent.g, accent.b, 0.4), 2.0)
	var lines: Array = L("online_body").split("\n")
	var y: = 236.0
	for ln in lines:
		draw_string(f_reg, Vector2(0, y), ln, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 24, C_TEXT)
		y += 34.0
	draw_pill_shape(Rect2(40, 640, 56, 56), 28.0, Color(1, 1, 1, 0.06))
	draw_colored_polygon(PackedVector2Array([Vector2(78, 656), Vector2(78, 680), Vector2(62, 668)]), C_TEXT)
	_draw_pill(Rect2(470, 470, 340, 84), L("menu"), "menu", 30, true)


func _colour_swatch(c: String) -> Color:
	match c:
		"orange": return Color(1.0, 0.55, 0.16)
		"lime": return Color(0.66, 0.88, 0.3)
		"cyan": return Color(0.36, 0.8, 0.88)
		"pink": return Color(1.0, 0.5, 0.62)
	return Color(1.0, 0.78, 0.28)

func _draw_audio_debug() -> void :
	var db: float = AudioServer.get_bus_volume_db(0)
	var mu: bool = AudioServer.is_bus_mute(0)
	var playing: = 0
	for pl in players:
		if pl.playing:
			playing += 1
	var lines: = [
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
	var r: = Rect2(500, 660, 280, 52)
	draw_pill_shape(r, 26.0, Color(1, 1, 1, 0.1))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), 24.0, Color(0.07, 0.08, 0.14, 0.92))
	draw_string(f_bold, Vector2(r.position.x, r.position.y + 34), "TEST SOUND", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 22, accent)

func _draw_lang_pill() -> void :
	var r: = Rect2(34, 34, 104, 46)
	draw_pill_shape(r, 23.0, Color(1, 1, 1, 0.1))
	draw_pill_shape(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), 21.0, Color(0.07, 0.08, 0.14, 0.9))
	var lbl: = "عربي" if lang == "en" else "EN"
	draw_string(f_bold if lang == "en" else f_ar_bold, Vector2(r.position.x, r.position.y + 31), lbl, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 22, C_TEXT)

func _draw_sound(c: Vector2) -> void :
	draw_circle(c, 30.0, Color(1, 1, 1, 0.05))
	draw_arc(c, 30.0, 0.0, TAU, 40, Color(1, 1, 1, 0.14), 2.0)
	var col: = Color(1, 1, 1, 0.7)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -5), c + Vector2(-3, -5), c + Vector2(3, -11), c + Vector2(3, 11), c + Vector2(-3, 5), c + Vector2(-9, 5)]), col)
	if muted:
		draw_line(c + Vector2(8, -8), c + Vector2(16, 8), C_RED, 2.5)
	else:
		draw_arc(c + Vector2(4, 0), 9.0, -0.9, 0.9, 12, col, 2.0)
		draw_arc(c + Vector2(4, 0), 14.0, -0.9, 0.9, 14, Color(1, 1, 1, 0.4), 2.0)

func _draw_pill(r: Rect2, label: String, id: String, fs: int, primary: bool) -> void :
	var a: float = anim.get(id, 0.0)
	var sc: float = 1.0 - a * 0.035
	var c: Vector2 = r.position + r.size * 0.5
	draw_set_transform(c, 0.0, Vector2(sc, sc))
	var rr: = Rect2( - r.size * 0.5, r.size)
	if primary:
		draw_pill_shape(Rect2(rr.position + Vector2(0, 5), rr.size), r.size.y * 0.5, Color(0, 0, 0, 0.38))
		draw_pill_shape(rr, r.size.y * 0.5, accent_D)
		draw_pill_shape(Rect2(rr.position + Vector2(2, 2), rr.size - Vector2(4, 4)), r.size.y * 0.5 - 2.0, accent)
		draw_pill_gloss(Rect2(rr.position + Vector2(3, 3), rr.size - Vector2(6, 6)), 0.42, Color(1, 0.98, 0.88, 0.2))
		draw_string(f_x, Vector2( - r.size.x * 0.5, 16), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, Color(0.14, 0.1, 0.03))
	else:
		draw_pill_shape(rr, r.size.y * 0.5, Color(1, 1, 1, 0.13 + a * 0.1))
		draw_pill_shape(Rect2(rr.position + Vector2(2, 2), rr.size - Vector2(4, 4)), r.size.y * 0.5 - 2.0, Color(0.07, 0.08, 0.14, 0.92))
		draw_string(f_bold, Vector2( - r.size.x * 0.5, 11), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, C_TEXT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_pill_gloss(r: Rect2, frac: float, col: Color) -> void :
	var rad2: float = r.size.y * 0.5
	var yl: float = r.position.y + r.size.y * frac
	var lc: = Vector2(r.position.x + rad2, r.position.y + rad2)
	var rc: = Vector2(r.end.x - rad2, r.position.y + rad2)
	var t: float = asin(clamp((lc.y - yl) / rad2, 0.0, 1.0))
	var pts: = PackedVector2Array()
	for i in range(13):
		var a: float = lerp(PI + t, PI * 1.5, float(i) / 12.0)
		pts.append(lc + Vector2(cos(a), sin(a)) * rad2)
	for i in range(13):
		var a2: float = lerp(PI * 1.5, TAU - t, float(i) / 12.0)
		pts.append(rc + Vector2(cos(a2), sin(a2)) * rad2)
	draw_colored_polygon(pts, col)

func draw_pill_shape(r: Rect2, rad: float, col: Color) -> void :
	var rr2: float = min(rad, min(r.size.x, r.size.y) * 0.5)
	var pts: = PackedVector2Array()
	var steps: = 10
	var corners: = [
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
	var cols: = 6
	var w: = 132.0
	var h: = 104.0
	var gap: = 22.0
	var rows: = int(ceil(float(lv_count()) / float(cols)))
	if rows > 4:
		h = 88.0
		gap = 12.0
	if rows > 5:
		cols = 7
		w = 128.0
		rows = int(ceil(float(lv_count()) / float(cols)))
	if rows > 5:
		cols = 8
		w = 118.0
		rows = int(ceil(float(lv_count()) / float(cols)))
	if rows > 5:
		h = 68.0
		gap = 6.0
	var total: = float(cols) * w + float(cols - 1) * gap
	var x0: = (1280.0 - total) * 0.5
	var row: = int(i / cols)
	var col: = i % cols
	var y0: = 190.0 if rows <= 4 else (166.0 if rows > 5 else 176.0)
	return Rect2(x0 + float(col) * (w + gap), y0 + float(row) * (h + gap), w, h)

func _draw_levels() -> void :
	var title: = L("coop_levels") if mode == "coop" else L("levels")
	draw_string(f_x, Vector2(0, 120), title, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 58, C_CREAM)
	draw_line(Vector2(560, 146), Vector2(720, 146), Color(accent.r, accent.g, accent.b, 0.4), 2.0)
	if mode == "coop":
		draw_string(f_reg, Vector2(0, 172), L("coop_hint"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 20, C_MUTED)
		_draw_src_pill(Rect2(390, 536, 500, 56), 0)
		_draw_src_pill(Rect2(390, 606, 500, 56), 1)

	draw_circle(Vector2(68, 64), 28.0, Color(1, 1, 1, 0.06))
	draw_arc(Vector2(68, 64), 28.0, 0.0, TAU, 40, Color(1, 1, 1, 0.14), 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(76, 50), Vector2(76, 78), Vector2(58, 64)]), C_TEXT)
	var names: Array = lv_list()
	for i in names.size():
		var cell: = _level_cell(i)
		var open: bool = lv_open(i)
		var a: float = anim.get("lv%d" % i, 0.0)
		var bg: Color = Color(0.106, 0.125, 0.204) if open else Color(0.086, 0.098, 0.153)
		if open:
			draw_rect(Rect2(cell.position + Vector2(0, 3), cell.size), Color(0, 0, 0, 0.3), true)
			draw_pill_shape(cell, 18.0, bg.lerp(Color(0.16, 0.19, 0.29), a))
			draw_pill_shape(Rect2(cell.position + Vector2(1, 1), Vector2(cell.size.x - 2, 3)), 2.0, Color(0.85, 0.6, 0.3, 0.55))
			draw_string(f_x, Vector2(cell.position.x, cell.position.y + cell.size.y * 0.50), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 40 if cell.size.y > 96 else (30 if cell.size.y < 80 else 34), accent)
			_draw_level_name(lvl_name(i), cell)
		else:
			draw_pill_shape(cell, 18.0, bg)
			draw_string(f_x, Vector2(cell.position.x, cell.position.y + 50), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 34, Color(0.3, 0.33, 0.43))
			var lc: Vector2 = cell.position + Vector2(cell.size.x * 0.5, cell.size.y - 26.0)
			draw_rect(Rect2(lc + Vector2(-7, -2), Vector2(14, 12)), Color(0.34, 0.37, 0.47), true)
			draw_arc(lc + Vector2(0, -3), 6.0, PI, TAU, 12, Color(0.34, 0.37, 0.47), 2.5)

func _fit_size(txt: String, width: float, start: int, floor_size: int) -> int:
	var sz: int = start
	while sz > floor_size and f_reg.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
		sz -= 1
	return sz

func _draw_level_name(nm: String, cell: Rect2) -> void:
	var w: float = cell.size.x - 10.0
	var base: int = 17 if cell.size.y > 96 else 15
	var sz: int = _fit_size(nm, w, base, 12)
	var x: float = cell.position.x + 5.0
	if f_reg.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x <= w:
		draw_string(f_reg, Vector2(x, cell.position.y + cell.size.y * 0.85), nm, HORIZONTAL_ALIGNMENT_CENTER, w, sz, C_MUTED)
		return
	sz = 12
	var words: PackedStringArray = nm.split(" ")
	var l1: String = ""
	var l2: String = ""
	for wd in words:
		var cand: String = (l1 + " " + wd).strip_edges()
		if l1 == "" or f_reg.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x <= w:
			l1 = cand
		else:
			l2 = (l2 + " " + wd).strip_edges()
	if l2 == "":
		sz = _fit_size(nm, w, 12, 9)
		draw_string(f_reg, Vector2(x, cell.position.y + cell.size.y * 0.85), nm, HORIZONTAL_ALIGNMENT_CENTER, w, sz, C_MUTED)
		return
	draw_string(f_reg, Vector2(x, cell.position.y + cell.size.y * 0.70), l1, HORIZONTAL_ALIGNMENT_CENTER, w, sz, C_MUTED)
	draw_string(f_reg, Vector2(x, cell.position.y + cell.size.y * 0.93), l2, HORIZONTAL_ALIGNMENT_CENTER, w, sz, C_MUTED)

func _draw_hud() -> void :
	if game.reversed:
		var label: String = "REVERSED" if lang == "en" else "التحكم معكوس"
		var w: = 240.0
		var r: = Rect2(640.0 - w * 0.5, 44.0, w, 40.0)
		draw_rect(r, Color(0.1, 0.06, 0.02, 0.8), true)
		draw_rect(r, Color(1.0, 0.72, 0.3, 0.85), false, 2.0)
		draw_string(f_bold, Vector2(r.position.x, r.position.y + 28.0), label, HORIZONTAL_ALIGNMENT_CENTER, w, 22, Color(1.0, 0.8, 0.45))
	var nm: String = lvl_name(level_index)

	var pw: = 330.0
	var pr: = Rect2(640.0 - pw * 0.5, 18.0, pw, 46.0)
	draw_pill_shape(pr, 23.0, Color(0.05, 0.06, 0.11, 0.55))
	draw_string(f_bold, Vector2(pr.position.x - 22.0, pr.position.y + 31), nm, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 24, C_TEXT)
	draw_circle(Vector2(pr.end.x - 26.0, pr.position.y + 23.0), 15.0, Color(accent.r, accent.g, accent.b, 0.16))
	draw_string(f_x, Vector2(pr.end.x - 26.0 - 15.0, pr.position.y + 31.0), str(level_index + 1), HORIZONTAL_ALIGNMENT_CENTER, 30.0, 21, accent)

	draw_pill_shape(Rect2(28, 20, 108, 42), 21.0, Color(0.05, 0.06, 0.11, 0.55))
	draw_circle(Vector2(52, 41), 9.0, C_CREAM)
	draw_circle(Vector2(49, 39), 2.0, Color(0.1, 0.1, 0.16))
	draw_circle(Vector2(55, 39), 2.0, Color(0.1, 0.1, 0.16))
	draw_string(f_bold, Vector2(66, 51), str(game.deaths), HORIZONTAL_ALIGNMENT_LEFT, 60.0, 24, C_TEXT)

	var pa: float = anim.get("pause", 0.0)
	draw_circle(Vector2(1244, 44), 26.0, Color(1, 1, 1, 0.06 + pa * 0.08))
	draw_arc(Vector2(1244, 44), 26.0, 0.0, TAU, 40, Color(1, 1, 1, 0.16), 2.0)
	draw_rect(Rect2(1237, 34, 5, 20), C_TEXT, true)
	draw_rect(Rect2(1246, 34, 5, 20), C_TEXT, true)

	var ra: float = anim.get("restart", 0.0)
	draw_circle(Vector2(1180, 44), 22.0, Color(1, 1, 1, 0.05 + ra * 0.08))
	draw_arc(Vector2(1180, 44), 22.0, 0.0, TAU, 36, Color(1, 1, 1, 0.14), 2.0)
	draw_arc(Vector2(1180, 44), 9.0, -2.4, 2.2, 18, C_TEXT, 2.6)
	draw_colored_polygon(PackedVector2Array([Vector2(1180, 31), Vector2(1174, 40), Vector2(1186, 40)]), C_TEXT)
	draw_rect(Rect2(0, 600, 1280, 120), Color(0.031, 0.039, 0.078, 0.62), true)
	draw_rect(Rect2(0, 600, 1280, 3), Color(1.0, 0.62, 0.26, 0.55), true)
	_draw_controls()

	if voice_t > 0.0 and voice_text != "":
		var va: float = clamp(voice_t / 0.4, 0.0, 1.0)
		var vw: float = clamp(f_bold.get_string_size(voice_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 56.0, 360.0, 1120.0)
		var vr: = Rect2(640.0 - vw * 0.5, 556.0, vw, 46.0)
		draw_pill_shape(vr, 23.0, Color(0.04, 0.04, 0.07, 0.82 * va))
		draw_string(f_bold, Vector2(vr.position.x, vr.position.y + 31.0), voice_text, HORIZONTAL_ALIGNMENT_CENTER, vr.size.x, 24, Color(C_CREAM.r, C_CREAM.g, C_CREAM.b, va))
	if intro_t > 0.0:
		var a: float = clamp(intro_t / 0.45, 0.0, 1.0)
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.025, 0.05, 0.45 * a), true)
		draw_string(f_x, Vector2(0, 330), L("level") % (level_index + 1), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 44, Color(accent.r, accent.g, accent.b, a))
		draw_string(f_x, Vector2(0, 400), nm, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 62, Color(C_CREAM.r, C_CREAM.g, C_CREAM.b, a))
		if level_index == 0:
			draw_string(f_reg, Vector2(0, 470), L("hint"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, Color(C_MUTED.r, C_MUTED.g, C_MUTED.b, a))

func _draw_controls() -> void :
	if mode == "coop":
		_draw_controls_coop()
		return
	_draw_arrow_btn(Vector2(112, 640), -1.0, anim.get("left", 0.0), 80.0)
	_draw_arrow_btn(Vector2(296, 640), 1.0, anim.get("right", 0.0), 80.0)
	var ja: float = anim.get("jump", 0.0)
	var c: = Vector2(1148, 626)
	draw_circle(c, 92.0, Color(1, 1, 1, 0.065 + ja * 0.1))
	draw_arc(c, 92.0, 0.0, TAU, 64, Color(1, 1, 1, 0.2 + ja * 0.2), 3.0)
	var g: = C_TEXT if ja < 0.5 else accent
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -32), c + Vector2(-27, 6), c + Vector2(27, 6)]), g)
	draw_rect(Rect2(c + Vector2(-9, 4), Vector2(18, 26)), g, true)

func _draw_controls_coop() -> void :
	var c2: = Color(0.45, 0.86, 1.0)
	draw_string(f_reg, Vector2(60, 706), "P1", HORIZONTAL_ALIGNMENT_LEFT, 40.0, 15, Color(accent.r, accent.g, accent.b, 0.8))
	draw_string(f_reg, Vector2(1170, 706), "P2", HORIZONTAL_ALIGNMENT_RIGHT, 40.0, 15, Color(c2.r, c2.g, c2.b, 0.8))
	_draw_arrow_btn_c(Vector2(96, 656), -1.0, anim.get("left", 0.0), 62.0, accent)
	_draw_arrow_btn_c(Vector2(232, 656), 1.0, anim.get("right", 0.0), 62.0, accent)
	_draw_jump_btn(Vector2(368, 640), 70.0, anim.get("jump", 0.0), accent)
	_draw_jump_btn(Vector2(912, 640), 70.0, anim.get("jump2", 0.0), c2)
	_draw_arrow_btn_c(Vector2(1048, 656), -1.0, anim.get("left2", 0.0), 62.0, c2)
	_draw_arrow_btn_c(Vector2(1184, 656), 1.0, anim.get("right2", 0.0), 62.0, c2)

func _draw_arrow_btn_c(c: Vector2, dir: float, a: float, rad: float, col: Color) -> void :
	draw_circle(c, rad, Color(1, 1, 1, 0.05 + a * 0.1))
	draw_arc(c, rad, 0.0, TAU, 56, Color(col.r, col.g, col.b, 0.2 + a * 0.3), 3.0)
	draw_circle(c, rad * 0.52, Color(1, 1, 1, 0.045 + a * 0.09))
	var g: = C_TEXT if a < 0.5 else col
	for i in 2:
		var off: = float(i) * 13.0
		var tip: = c + Vector2((6.0 + off) * dir, 0)
		draw_line(tip, c + Vector2((-6.0 + off) * dir, -13.0), g, 5.0)
		draw_line(tip, c + Vector2((-6.0 + off) * dir, 13.0), g, 5.0)

func _draw_jump_btn(c: Vector2, rad: float, a: float, col: Color) -> void :
	draw_circle(c, rad, Color(1, 1, 1, 0.065 + a * 0.1))
	draw_arc(c, rad, 0.0, TAU, 64, Color(col.r, col.g, col.b, 0.24 + a * 0.28), 3.0)
	var g: = C_TEXT if a < 0.5 else col
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -26), c + Vector2(-22, 5), c + Vector2(22, 5)]), g)
	draw_rect(Rect2(c + Vector2(-7, 3), Vector2(14, 21)), g, true)

func _draw_arrow_btn(c: Vector2, dir: float, a: float, rad: float = 40.0) -> void :
	draw_circle(c, rad, Color(1, 1, 1, 0.05 + a * 0.1))
	draw_arc(c, rad, 0.0, TAU, 56, Color(1, 1, 1, 0.16 + a * 0.2), 3.0)

	draw_circle(c, rad * 0.52, Color(1, 1, 1, 0.045 + a * 0.09))
	draw_arc(c, rad * 0.52, 0.0, TAU, 40, Color(1, 1, 1, 0.1 + a * 0.14), 2.0)
	var g: = C_TEXT if a < 0.5 else accent

	for i in 2:
		var off: = float(i) * 13.0
		var tip: = c + Vector2((6.0 + off) * dir, 0)
		draw_line(tip, c + Vector2((-6.0 + off) * dir, -13.0), g, 5.0)
		draw_line(tip, c + Vector2((-6.0 + off) * dir, 13.0), g, 5.0)

func _draw_pause() -> void :
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.025, 0.05, 0.72), true)
	draw_string(f_x, Vector2(0, 240), L("paused"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 60, C_CREAM)
	_draw_pill(Rect2(490, 300, 300, 78), L("resume"), "resume", 32, true)
	_draw_pill(Rect2(490, 396, 300, 68), L("restart"), "restart2", 26, false)
	_draw_pill(Rect2(490, 480, 300, 68), L("menu"), "menu", 26, false)

func _draw_finale() -> void :
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.025, 0.05, 0.86), true)
	draw_string(f_x, Vector2(0, 250), L("cleared"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 84, C_CREAM)
	draw_string(f_bold, Vector2(0, 330), L("finale_line"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 32, C_MUTED)
	draw_string(f_reg, Vector2(0, 390), L("attempts") % total_deaths, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, 26, accent)
	_draw_pill(Rect2(470, 470, 340, 84), L("again"), "again", 30, true)
	_draw_pill(Rect2(510, 570, 260, 64), L("menu"), "menu", 26, false)


func _run_shots() -> void :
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

func _run_animstrip() -> void :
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
	var t0: = 0.0
	var k: = 0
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

func _strip_cap(name: String) -> void :
	await RenderingServer.frame_post_draw
	var img: = get_viewport().get_texture().get_image()
	img.save_png("/tmp/strip/%s.png" % name)
	var pl = game.p
	print("STRIP %s anim=%s frame=%d spd=%d ground=%s x=%d y=%d" % [name, String(pl.get("anim_name", "")), int(pl.get("anim_frame", 0)), int(abs(pl["vel"].x)), str(pl["ground"]), int(pl["pos"].x), int(pl["pos"].y)])

func _run_finale_shot() -> void :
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

func _cap_start() -> void :
	cap_fx = AudioEffectCapture.new()
	cap_fx.buffer_length = 30.0
	AudioServer.add_bus_effect(0, cap_fx)
	print("CAP start rate=", int(AudioServer.get_mix_rate()))

func _cap_drain() -> void :
	if cap_fx:
		for v in cap_fx.get_buffer(cap_fx.get_frames_available()):
			cap_buf.append(v)

func _cap_write() -> void :
	var rate: int = int(AudioServer.get_mix_rate())
	var pk: = 0.0
	for v in cap_buf:
		pk = max(pk, abs(v.x))
	var data: = PackedByteArray()
	data.resize(cap_buf.size() * 4)
	for i in cap_buf.size():
		var s16: = int(clamp(cap_buf[i].x, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 4, s16)
		data.encode_s16(i * 4 + 2, s16)
	var f: = FileAccess.open(cap_out, FileAccess.WRITE)
	if f == null:
		print("CAP cannot write ", cap_out)
	else:
		f.store_buffer(_wav_header(data.size(), 2, rate, 16))
		f.store_buffer(data)
		f.close()
		print("CAP wrote ", cap_out, " frames=", cap_buf.size(), " peak=", pk)

func _cell_blocked(d: Dictionary, cx: int, cy: int) -> bool:
	var v: = Vector2(float(cx) + 0.5, float(cy) + 0.5)
	for key in ["solid", "crumble", "vanish"]:
		for r in d[key]:
			if (r as Rect2).has_point(v):
				return true
	return false

func _run_doortest() -> void :
	var bad: = 0
	for i in LV.all().size():
		start_level(i)
		game.traps.clear()
		var ok: bool = game.door_probe()
		if not ok:
			bad += 1
		print("DOOR %2d %s %s" % [i + 1, "ok" if ok else "FAIL", lvl_name(i)])
	print("DOORTEST done, %d failures" % bad)
	get_tree().quit()


func _coop_place(who: int, tile: Vector2i) -> void :
	var a: Dictionary = game.q if who == 2 else game.p
	a["pos"] = Vector2(float(tile.x) * 40.0 + 6.0, 17.0 * 40.0 - 36.0)
	a["vel"] = Vector2.ZERO
	a["ground"] = true


func _spike_ahead(a: Dictionary, dirn: float) -> bool:
	if dirn == 0.0:
		return false
	var d: Dictionary = game.data
	var feet: float = a["pos"].y + 36.0
	for sp in d.get("spikes", []):
		var r: Rect2 = sp["rect"]
		var sx: float = r.position.x * 40.0
		var ex: float = (r.position.x + r.size.x) * 40.0
		var sy: float = r.position.y * 40.0
		if abs(feet - (sy + 40.0)) > 26.0:
			continue
		var fast: bool = abs(float(a["vel"].x)) > 170.0
		if dirn > 0.0 and a["pos"].x + 28.0 < sx and sx - (a["pos"].x + 28.0) < 95.0 and fast:
			return true
		if dirn < 0.0 and a["pos"].x > ex and a["pos"].x - ex < 95.0 and fast:
			return true
	return false

func _run_coopplay(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "coop"
	var lv: Array = LV.coop_all()
	if clip_stages.size() > 0:
		var sel: Array = []
		for k in clip_stages:
			sel.append(lv[k])
		lv = sel
	await get_tree().create_timer(0.4).timeout
	var bad: = 0
	var t_all: = 0.0
	for i in lv.size():
		var d: Dictionary = lv[i]
		game.set_coop(true)
		game.set_levels(lv)
		game.load_level(i, false)
		state = "play"
		intro_t = 0.0
		drive = [{"dir": 0.0, "jump": false}, {"dir": 0.0, "jump": false}]
		var ok: = true
		var note: = ""
		var steps: Array = d.get("solve", [])
		for si in steps.size():
			var s: Dictionary = steps[si]
			var who: int = int(s["who"])
			var tx: float = float(s["to"].x) * 40.0 + 6.0
			var reached: = false
			var el: = 0.0
			while el < 7.0:
				await get_tree().process_frame
				el += get_process_delta_time()
				t_all += get_process_delta_time()
				var a: Dictionary = game.q if who == 2 else game.p
				var dx: float = tx - a["pos"].x
				var dirn: = 0.0
				if abs(dx) > 4.0:
					dirn = 1.0 if dx > 0.0 else -1.0
				drive[who - 1]["dir"] = dirn
				drive[who - 1]["jump"] = _spike_ahead(a, dirn)
				if String(game.state) == "won":
					reached = true
					break
				if abs(dx) <= 6.0 and bool(a["ground"]):
					reached = true
					break
				if String(state) != "play" or String(game.state) == "dead":
					break
			drive[who - 1]["dir"] = 0.0
			drive[who - 1]["jump"] = false
			if not reached:
				ok = false
				var stuck: Dictionary = game.q if who == 2 else game.p
				note = "step %d: player %d stuck at x=%d y=%d (want %d, gstate=%s)" % [si + 1, who, int(stuck["pos"].x), int(stuck["pos"].y), int(s["to"].x), game.state]
				break
			var want: Array = s.get("gates", [])
			for gi in want.size():
				if bool(game.gate_open[gi]) != bool(want[gi]):
					ok = false
					note = "step %d: gate %d open=%s want=%s" % [si + 1, gi, game.gate_open[gi], want[gi]]
					break
			if not ok:
				break
		if ok and String(game.state) != "won":
			var w: = 0.0
			while w < 1.2:
				await get_tree().process_frame
				w += get_process_delta_time()
			if String(game.state) != "won":
				ok = false
				note = "both at doors but no win (state=%s)" % game.state
		print("COOPPLAY %2d %s %s %s" % [i + 1, "ok" if ok else "FAIL", d["name_en"], note])
		if not ok:
			bad += 1
		if t_all > clip_budget:
			print("COOPPLAY stopped early, time budget")
			break
	print("COOPPLAY done, %d failures" % bad)
	demo_active = false
	drive = []
	get_tree().quit()



func _run_secretshot(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "solo"
	lang = "en"
	_apply_lang()
	start_level(32)
	await get_tree().create_timer(0.7).timeout
	await _cap("secret_taunt_en")
	demo_dir = -1.0
	await get_tree().create_timer(2.4).timeout
	demo_dir = 0.0
	await get_tree().create_timer(0.3).timeout
	await _cap("secret_inside")
	lang = "ar"
	_apply_lang()
	start_level(32)
	await get_tree().create_timer(0.7).timeout
	await _cap("secret_taunt_ar")
	demo_active = false
	get_tree().quit()


func _run_parity() -> void :
	mode = "solo"
	var ok_music: = true
	for w in 5:
		var key: String = MUSIC_BY_WORLD[w]
		var has: bool = music_bank.has(key)
		var ln: = 0.0
		if has:
			ln = float(music_bank[key].get_length())
		print("PARITY music world=%d key=%s loaded=%s len=%.1f" % [w, key, str(has), ln])
		if not has or ln < 5.0:
			ok_music = false
	game.set_coop(false)
	game.set_levels(LV.all())
	game.load_level(29, false)
	state = "play"
	var d: Rect2 = game.door2
	game.q["pos"] = Vector2(d.position.x + 6.0, d.position.y + d.size.y - 36.0)
	game.q["vel"] = Vector2.ZERO
	game.p["pos"] = Vector2(game.door.position.x + 6.0, game.door.position.y + game.door.size.y - 36.0)
	game.p["vel"] = Vector2.ZERO
	game._check_hit()
	var ok_twin: bool = String(game.state) == "won"
	print("PARITY twins both_in_doors_clears=%s state=%s twin=%s" % [str(ok_twin), game.state, str(game.twin)])
	print("PARITY done music=%s twins=%s" % ["ok" if ok_music else "FAIL", "ok" if ok_twin else "FAIL"])
	get_tree().quit()


func _gap_ahead(a: Dictionary, dirn: float) -> bool:
	if dirn == 0.0:
		return false
	var x: float = a["pos"].x + (28.0 if dirn > 0.0 else 0.0) + dirn * 10.0
	var y: float = a["pos"].y + 36.0 + 6.0
	return not game.solid_at(x, y)

func _walk_to(tx: int, ty: int, max_t: float) -> bool:
	var el: = 0.0
	var hold: = 0.0
	var target_x: float = float(tx) * 40.0 + 6.0
	var feet_target: float = float(ty + 1) * 40.0
	while el < max_t:
		await get_tree().process_frame
		el += get_process_delta_time()
		var a: Dictionary = game.p
		var dx: float = target_x - a["pos"].x
		var dirn: = 0.0
		if abs(dx) > 4.0:
			dirn = 1.0 if dx > 0.0 else -1.0
		var jump: = false
		if hold > 0.0:
			hold -= get_process_delta_time()
			jump = true
		elif bool(a["ground"]):
			var feet: float = a["pos"].y + 36.0
			if feet > feet_target + 8.0 and abs(dx) < 88.0:
				jump = true
			elif _spike_ahead(a, dirn) or _gap_ahead(a, dirn):
				jump = true
			if jump:
				hold = 0.26
		if not bool(a["ground"]) and abs(dx) < 26.0 and float(a["vel"].y) > 0.0:
			dirn = 0.0
		drive = [{"dir": dirn, "jump": jump}]
		if String(game.state) == "won":
			drive = []
			return true
		if String(game.state) == "dead":
			drive = []
			return false
		if abs(dx) <= 6.0 and bool(a["ground"]) and abs((a["pos"].y + 36.0) - feet_target) < 10.0:
			drive = []
			return true
	drive = []
	return false

func _run_soloplay(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "solo"
	var all: Array = LV.all()
	var bad: = 0
	for i in all.size():
		var d: Dictionary = all[i]
		var steps: Array = d.get("solve", [])
		if steps.is_empty():
			continue
		game.set_coop(false)
		game.set_levels(all)
		game.load_level(i, false)
		state = "play"
		intro_t = 0.0
		drive = []
		var ok: = true
		var note: = ""
		for si in steps.size():
			var to: Vector2i = steps[si]["to"]
			var got: bool = await _walk_to(to.x, to.y, 9.0)
			if not got:
				var a2: Dictionary = game.p
				note = "step %d: stuck at x=%d y=%d (want %d,%d, gstate=%s)" % [si + 1, int(a2["pos"].x), int(a2["pos"].y), to.x, to.y, game.state]
				ok = false
				break
		print("SOLOPLAY %2d %s %s %s" % [i + 1, "ok" if ok else "FAIL", d["name_en"], note])
		if not ok:
			bad += 1
	print("SOLOPLAY done, %d failures" % bad)
	demo_active = false
	get_tree().quit()


func _run_stageshots(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "solo"
	for i in [32, 33, 34, 35, 36]:
		start_level(i)
		await get_tree().create_timer(1.9).timeout
		await _cap("stage_%02d" % (i + 1))
	state = "levels"
	await get_tree().create_timer(0.5).timeout
	await _cap("levelselect")
	demo_active = false
	get_tree().quit()

func _run_coopcheck() -> void :
	mode = "coop"
	var lv: Array = LV.coop_all()
	var bad: = 0
	for i in lv.size():
		var d: Dictionary = lv[i]
		game.set_coop(true)
		game.set_levels(lv)
		game.load_level(i, false)
		state = "play"
		var ok: = true
		var note: = ""
		var steps: Array = d.get("solve", [])
		for si in steps.size():
			var s: Dictionary = steps[si]
			_coop_place(int(s["who"]), s["to"])
			for k in 6:
				game._step_puzzles(0.05)
			var want: Array = s.get("gates", [])
			for gi in want.size():
				var got: bool = bool(game.gate_open[gi])
				if got != bool(want[gi]):
					ok = false
					note = "step %d gate %d open=%s want=%s" % [si + 1, gi, got, want[gi]]
					break
			if not ok:
				break
		if ok:
			game._check_hit()
			if String(game.state) != "won":
				ok = false
				note = "doors did not trigger a win (state=%s)" % game.state
		print("COOP %2d %s %s %s" % [i + 1, "ok" if ok else "FAIL", d["name_en"], note])
		if not ok:
			bad += 1
	print("COOPCHECK done, %d failures" % bad)
	get_tree().quit()

func _run_coopshots(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "coop"
	var lv: Array = LV.coop_all()
	await get_tree().create_timer(0.6).timeout
	for i in lv.size():
		var d: Dictionary = lv[i]
		game.set_coop(true)
		game.set_levels(lv)
		game.load_level(i, false)
		state = "play"
		intro_t = 0.0
		var steps: Array = d.get("solve", [])
		var last: Dictionary = {}
		for s in steps:
			last = s
			_coop_place(int(s["who"]), s["to"])
			for k in 8:
				await get_tree().process_frame
			game._step_puzzles(0.05)
		# show the stage with both players in place, mid puzzle
		if steps.size() >= 2:
			_coop_place(int(steps[0]["who"]), steps[0]["to"])
			_coop_place(int(steps[1]["who"]), steps[1]["to"])
		for k in 10:
			await get_tree().process_frame
		await _cap("coop_%02d" % (i + 1))
	await get_tree().create_timer(0.2).timeout
	demo_active = false
	get_tree().quit()

func _run_coopcheck_placeholder() -> void :
	pass

func _run_validate() -> void :
	var bad: = 0
	var all: Array = LV.all()
	for i in all.size():
		var d: Dictionary = all[i]
		var door: Rect2 = d["door"]
		var dx: = int(door.position.x)
		var dy: = int(door.position.y)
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
				var fx: = dx + int(off.x)
				var fy: = dy + int(off.y)
				if _cell_blocked(d, fx, fy) or _cell_blocked(d, fx, fy + 1):
					issues.append("door_run lands inside stone at x=%d" % fx)
				if not _cell_blocked(d, fx, fy + 2):
					issues.append("door_run lands over a hole at x=%d" % fx)
			if String(t.get("type", "")) == "door_swap":
				var tov: Vector2 = t["to"]
				var sx: = int(tov.x)
				var sy: = int(tov.y)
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

func _run_loadshot() -> void :
	DirAccess.make_dir_recursive_absolute(shots_dir)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--winsize="):
			var wh: = a.substr(10).split("x")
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

func _run_chaseshot() -> void :
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.5).timeout
	start_level(19)
	demo_dir = 1.0
	for i in 22:
		var t0: = 0.0
		while t0 < 0.28:
			await get_tree().process_frame
			t0 += get_process_delta_time()
			if game.p["ground"] and ( not game.floor_ahead(0.45) or game.hazard_ahead(1.6)):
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

func _run_puzzleshot() -> void :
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
		var t0: = 0.0
		while t0 < 0.24:
			await get_tree().process_frame
			t0 += get_process_delta_time()
			if game.p["ground"] and ( not game.floor_ahead(0.45) or game.hazard_ahead(1.6)):
				demo_jump = true
			else:
				demo_jump = false
		print("PUZZLE run px=%.0f st=%s" % [game.p["pos"].x, game.state])
		await _cap("puzzle_run_%02d" % i)
		if game.state != "play":
			break
	get_tree().quit()

func _run_worldtest() -> void :
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.5).timeout
	for spec in [[22, "hide"], [23, "dark"], [24, "upside"], [25, "ceiling"], [26, "wind"], [27, "storm"]]:
		var idx: int = int(spec[0])
		var nm: String = String(spec[1])
		start_level(idx)
		demo_dir = 1.0
		var shots: = 0
		var t0: = 0.0
		while t0 < 4.2:
			await get_tree().process_frame
			var dt2: = get_process_delta_time()
			t0 += dt2
			if game.p["ground"] and ( not game.floor_ahead(0.45) or game.hazard_ahead(1.6)):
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

func _run_hidetest() -> void :
	DirAccess.make_dir_recursive_absolute(shots_dir)
	await get_tree().create_timer(0.6).timeout
	start_level(21)
	demo_dir = 1.0
	while game.p["pos"].x < 270.0:
		await get_tree().process_frame
	demo_dir = 0.0
	var t0: = 0.0
	while t0 < 2.6:
		await get_tree().process_frame
		t0 += get_process_delta_time()
		if int(t0 * 4.0) != int((t0 - get_process_delta_time()) * 4.0):
			print("HIDE t=%.2f px=%.0f dog=%.0f" % [t0, game.p["pos"].x, game.dog_x()])
	await _cap("hide_in_zone")

	demo_dir = 1.0
	var t1: = 0.0
	while t1 < 2.0:
		await get_tree().process_frame
		t1 += get_process_delta_time()
		if int(t1 * 4.0) != int((t1 - get_process_delta_time()) * 4.0):
			print("AFTER t=%.2f px=%.0f dog=%.0f" % [t1, game.p["pos"].x, game.dog_x()])
	await _cap("hide_out")
	get_tree().quit()

func _run_twintest() -> void :
	await get_tree().create_timer(0.5).timeout
	start_level(29)

	game.q["pos"] = Vector2(600.0, 644.0)
	game.q["vel"] = Vector2.ZERO
	demo_dir = 1.0
	var t0: = 0.0
	while t0 < 9.0:
		await get_tree().process_frame
		t0 += get_process_delta_time()
		game.q["pos"] = Vector2(600.0, 644.0)
		game.q["vel"] = Vector2.ZERO
		if game.p["ground"] and (game.gap_ahead_any(0.35) or game.hazard_ahead_any(1.4)):
			demo_jump = true
		else:
			demo_jump = false
	print("TWINTEST p_at_door=%s q_at_door=%s state=%s px=%.0f" % [str(game.p_in_door), str(game.q_in_door), game.state, game.p["pos"].x])
	get_tree().quit()

func _run_tour() -> void :
	if cap_out != "":
		_cap_start()
	await get_tree().create_timer(0.4).timeout
	for spec in [[29, 7.0], [30, 6.0], [26, 5.5], [27, 5.5]]:
		var idx: int = int(spec[0])
		var dur: float = float(spec[1])
		start_level(idx)
		intro_t = 0.0
		_drive_reset()
		var t0: = 0.0
		while t0 < dur:
			await get_tree().process_frame
			var d3: = get_process_delta_time()
			t0 += d3
			_drive_step(d3)
			if game.state != "play":
				break
			_cap_drain()
	if cap_out != "":
		_cap_write()
	get_tree().quit()

func _run_worldshots() -> void :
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

var drive_px: = -1.0
var drive_stall: = 0.0
var drive_qx: = -1.0
var drive_qstall: = 0.0
var drive_hold: = 0.0

func _drive_reset() -> void :
	drive_px = -1.0
	drive_stall = 0.0
	drive_qx = -1.0
	drive_qstall = 0.0
	drive_hold = 0.0

func _drive_step(dt: float) -> void :
	if game == null or state != "play":
		demo_jump = false
		return
	var g: = game
	if drive_px < 0.0 or g.p["pos"].x > drive_px + 8.0:
		drive_px = g.p["pos"].x
		drive_stall = 0.0
	else:
		drive_stall += dt
	if game.twin and not game.q.is_empty():
		var qx: float = game.q["pos"].x
		if drive_qx < 0.0 or abs(qx - drive_qx) > 8.0:
			drive_qx = qx
			drive_qstall = 0.0
		else:
			drive_qstall += dt
	else:
		drive_qstall = 0.0
	var gap: bool = g.gap_ahead_any(0.35)
	var haz: bool = g.hazard_ahead_any(1.4)
	var trap: bool = g.trap_ahead(1.5)
	var dir: = -1.0 if g.reversed else 1.0
	var jump: = false
	var stop: = false
	if trap:

		stop = true
	elif g.band_ahead(1.2):

		jump = true
	elif gap:
		if g.wind < -20.0:
			stop = true
		else:
			jump = true
	elif haz or drive_stall > 0.3 or drive_qstall > 0.3:
		jump = true
	if stop:
		dir = 0.0
	demo_dir = dir
	if jump and bool(g.p["ground"]):
		drive_hold = 0.3
	drive_hold = max(0.0, drive_hold - dt)
	demo_jump = drive_hold > 0.0

func _run_bot(rng_str: String) -> void :
	var parts: = rng_str.split("-")
	var a: = int(parts[0])
	var b: = int(parts[1])
	var last_deaths: = -1
	demo_active = true
	if cap_out != "":
		_cap_start()
	await get_tree().create_timer(0.2).timeout
	for i in range(a, b + 1):
		start_level(i)
		_drive_reset()
		last_deaths = game.deaths
		var t0: = 0.0
		var cleared: = false
		while t0 < 20.0:
			await get_tree().process_frame
			var dtb: = get_process_delta_time()
			_cap_drain()
			t0 += dtb
			if i == 29 and fmod(t0, 0.25) < dtb:
				print("  TRACE t=%.2f p=%.0f q=%.0f pd=%s qd=%s st=%s" % [t0, game.p["pos"].x, (game.q["pos"].x if not game.q.is_empty() else -1.0), str(game.p_in_door), str(game.q_in_door), game.state])
			if game.deaths != last_deaths:
				last_deaths = game.deaths
				print("  DIED level=%d at px=%.0f py=%.0f qx=%.0f qy=%.0f cause=%s" % [i, game.p["pos"].x, game.p["pos"].y, (game.q["pos"].x if not game.q.is_empty() else -1.0), (game.q["pos"].y if not game.q.is_empty() else -1.0), game.death_cause])
			_drive_step(dtb)
			if level_index != i:
				cleared = true
				break
		demo_jump = false
		print("BOT level=%d cleared=%s deaths=%d t=%.1f px=%.0f st=%s" % [i, str(cleared), game.deaths, t0, game.p["pos"].x, game.state])
	if cap_out != "":
		_cap_write()
	get_tree().quit()

func _cap(name: String) -> void :
	await RenderingServer.frame_post_draw
	var img: = get_viewport().get_texture().get_image()
	var p: = "%s/%s.png" % [shots_dir, name]
	img.save_png(p)
	print("cap ", p, " window=", get_window().size, " vp=", get_viewport_rect().size, " img=", img.get_size())

var clip_stages: Array = []
var clip_budget: float = 95.0

func _run_w1shots(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "solo"
	lang = "en"
	_apply_lang()
	state = "levels"
	await get_tree().create_timer(0.9).timeout
	await _cap("w1_levelselect")
	lang = "ar"
	_apply_lang()
	await get_tree().create_timer(0.4).timeout
	await _cap("w1_levelselect_ar")
	lang = "en"
	_apply_lang()
	await get_tree().create_timer(0.2).timeout
	for i in [37, 41, 44, 46]:
		start_level(i)
		await get_tree().create_timer(1.6).timeout
		await _cap("w1_stage_%02d" % (i + 1))
	get_tree().quit()

func _run_srcshot(dir: String) -> void :
	demo_active = true
	DirAccess.make_dir_recursive_absolute(dir)
	shots_dir = dir
	mode = "coop"
	state = "levels"
	lang = "en"
	_apply_lang()
	joy_dev = [3, -1]
	await get_tree().create_timer(0.9).timeout
	await _cap("coop_sources_en")
	lang = "ar"
	_apply_lang()
	await get_tree().create_timer(0.4).timeout
	await _cap("coop_sources_ar")
	get_tree().quit()

var tt_win: Vector2i = Vector2i.ZERO
var tt_scale: = 1.0
var tt_off: = Vector2.ZERO
var tt_bad: = 0

func _tt_setup() -> void :
	tt_win = DisplayServer.window_get_size()
	tt_scale = min(float(tt_win.x) / 1280.0, float(tt_win.y) / 720.0)
	tt_off = Vector2((float(tt_win.x) - 1280.0 * tt_scale) * 0.5, (float(tt_win.y) - 720.0 * tt_scale) * 0.5)

# push a finger in WINDOW coordinates, the way the OS delivers a real touch, so
# the stretch/letterbox transform is exercised exactly as it is on a phone
func _tt_push(pressed: bool, pos: Vector2, idx: int = 0) -> void :
	var e: = InputEventScreenTouch.new()
	e.index = idx
	e.position = tt_off + pos * tt_scale
	e.pressed = pressed
	get_window().push_input(e, false)

func _tt_tap(pos: Vector2) -> void :
	_tt_push(true, pos)
	await get_tree().process_frame
	await get_tree().process_frame
	_tt_push(false, pos)

func _tt_hold(pos: Vector2, secs: float) -> void :
	_tt_push(true, pos)
	var t0: float = game.t if game != null else 0.0
	var guard: int = 0
	while game != null and game.t - t0 < secs and guard < 600:
		await get_tree().process_frame
		guard += 1
	_tt_push(false, pos)

func _tt_game_wait(secs: float) -> void :
	var t0: float = game.t if game != null else 0.0
	var guard: int = 0
	while game != null and game.t - t0 < secs and guard < 600:
		await get_tree().process_frame
		guard += 1

func _tt_check(label: String, ok: bool) -> void :
	print("TOUCHTEST %s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		tt_bad += 1

func _run_touchtest() -> void :
	demo_active = false
	tt_bad = 0
	press.clear()
	state = "menu"
	mode = "solo"
	joy_dev = [-1, -1]
	await get_tree().create_timer(0.4).timeout
	_tt_setup()
	print("TOUCHTEST window=%s design_scale=%.4f offset=%s fps=%d" % [str(tt_win), tt_scale, str(tt_off), Engine.get_frames_per_second()])
	await _tt_tap(Vector2(640, 408))
	await get_tree().create_timer(0.25).timeout
	_tt_check("menu PLAY starts a level (state=%s)" % state, state == "play")
	# movement is measured on stage 1, which is flat and hazard-free
	start_level(0)
	await get_tree().create_timer(2.0).timeout
	var px0: float = game.p["pos"].x
	await _tt_hold(Vector2(296, 640), 1.0)
	var px1: float = game.p["pos"].x
	_tt_check("right button walks right (%.1f -> %.1f)" % [px0, px1], px1 - px0 > 60.0)
	await get_tree().create_timer(0.5).timeout
	var px2: float = game.p["pos"].x
	await _tt_hold(Vector2(112, 640), 0.8)
	var px3: float = game.p["pos"].x
	_tt_check("left button walks left (%.1f -> %.1f)" % [px2, px3], px2 - px3 > 40.0)
	# fresh stage so the jump starts from a live, grounded player
	start_level(0)
	await get_tree().create_timer(2.0).timeout
	var y0: float = game.p["pos"].y
	var ymin: float = y0
	var j0: int = game.jumps
	_tt_push(true, Vector2(1148, 626))
	for i in 30:
		await get_tree().process_frame
		ymin = min(ymin, game.p["pos"].y)
	_tt_push(false, Vector2(1148, 626))
	# count the jump itself: on a slow software renderer a frame can swallow the
	# whole arc, so the peak y is not a reliable signal
	_tt_check("jump button jumps (jumps %d -> %d, y %.1f -> %.1f, ground=%s)" % [j0, game.jumps, y0, ymin, str(game.p["ground"])], game.jumps > j0)
	await _tt_tap(Vector2(1232, 56))
	await get_tree().create_timer(0.25).timeout
	_tt_check("pause button opens pause (state=%s)" % state, state == "pause")
	await _tt_tap(Vector2(640, 339))
	await get_tree().create_timer(0.25).timeout
	_tt_check("resume button returns to play (state=%s)" % state, state == "play")
	joy_dev[0] = 0
	joy_state[0] = {"jump": false, "b_left": false, "b_right": false}
	joy_axis[0] = 0.0
	joy_seen.erase(0)
	await get_tree().create_timer(0.3).timeout
	var q0: float = game.p["pos"].x
	await _tt_hold(Vector2(296, 640), 0.9)
	var q1: float = game.p["pos"].x
	_tt_check("touch still walks with an idle pad bound (%.1f -> %.1f)" % [q0, q1], q1 - q0 > 60.0)
	var jb: = InputEventJoypadButton.new()
	jb.device = 0
	jb.button_index = JOY_BUTTON_DPAD_RIGHT
	jb.pressed = true
	_input(jb)
	var w0: float = game.p["pos"].x
	await _tt_game_wait(0.8)
	var w1: float = game.p["pos"].x
	jb.pressed = false
	_input(jb)
	_tt_check("a live pad still walks (%.1f -> %.1f)" % [w0, w1], w1 - w0 > 40.0)
	joy_dev = [-1, -1]
	joy_state.clear()
	joy_axis.clear()
	joy_seen.clear()
	press.clear()
	state = "levels"
	mode = "solo"
	await get_tree().create_timer(0.4).timeout
	var first: int = max(0, lv_count() - 10)
	for i in range(first, lv_count()):
		var r: Rect2 = _level_cell(i)
		await _tt_tap(r.get_center())
		await get_tree().create_timer(0.2).timeout
		_tt_check("stage %d %s reachable by touch" % [i + 1, lvl_name(i)], state == "play" and level_index == i)
		state = "levels"
		press.clear()
		await get_tree().create_timer(0.05).timeout
	print("TOUCHTEST done, %d failures" % tt_bad)
	get_tree().quit()

func _run_joytest() -> void :
	demo_active = false
	mode = "coop"
	joy_dev = [1, 2]
	joy_state.clear()
	joy_axis.clear()
	var bad: int = 0
	var lv: Array = LV.coop_all()
	game.set_coop(true)
	game.set_levels(lv)
	game.load_level(0, false)
	state = "play"
	intro_t = 0.0
	press.clear()
	await get_tree().create_timer(0.35).timeout
	# A: pad 1 jumps, pad 2 runs right, and neither drags the other
	var jb: = InputEventJoypadButton.new()
	jb.device = 1
	jb.button_index = JOY_BUTTON_A
	jb.pressed = true
	_input(jb)
	var jm: = InputEventJoypadMotion.new()
	jm.device = 2
	jm.axis = JOY_AXIS_LEFT_X
	jm.axis_value = 1.0
	_input(jm)
	var p0: float = game.p["pos"].x
	var q0: float = game.q["pos"].x
	var y0: float = game.p["pos"].y
	var t: = 0.0
	while t < 0.45:
		await get_tree().process_frame
		t += get_process_delta_time()
	var a_jump: bool = game.p["pos"].y < y0 - 2.0 or game.p["vel"].y < -50.0
	var a_p2: bool = game.q["pos"].x > q0 + 3.0
	var a_p1x: bool = abs(game.p["pos"].x - p0) < 8.0
	print("JOYTEST A pad1 jump=%s | pad2 right=%s | p1 not dragged=%s" % [a_jump, a_p2, a_p1x])
	if not (a_jump and a_p2 and a_p1x):
		bad += 1
	jb.pressed = false
	_input(jb)
	jm.axis_value = 0.0
	_input(jm)
	# B: a bound pad must not take the touch buttons away
	var px: float = game.p["pos"].x
	press[999] = "left"
	t = 0.0
	while t < 0.4:
		await get_tree().process_frame
		t += get_process_delta_time()
	var b_touch: bool = game.p["pos"].x < px - 3.0
	print("JOYTEST B touch works while pad bound=%s" % b_touch)
	if not b_touch:
		bad += 1
	press.clear()
	# C: touch still works when no pad is bound (to the right, so B's leftward
	# walk cannot already have pinned the player against the wall)
	joy_dev = [-1, -1]
	px = game.p["pos"].x
	press[999] = "right"
	t = 0.0
	while t < 0.4:
		await get_tree().process_frame
		t += get_process_delta_time()
	var c_touch: bool = game.p["pos"].x > px + 3.0
	print("JOYTEST C touch works unbound=%s" % c_touch)
	if not c_touch:
		bad += 1
	press.clear()
	# D: keyboard drives P2 in co-op
	var qx: float = game.q["pos"].x
	var ke: = InputEventKey.new()
	ke.keycode = KEY_RIGHT
	ke.pressed = true
	_input(ke)
	t = 0.0
	while t < 0.4:
		await get_tree().process_frame
		t += get_process_delta_time()
	var d_kb: bool = game.q["pos"].x > qx + 3.0
	print("JOYTEST D keyboard moves p2=%s" % d_kb)
	if not d_kb:
		bad += 1
	ke.pressed = false
	_input(ke)
	press.clear()
	# E: a disconnecting pad frees its slot and touch takes over again
	_on_joy_conn(1, true)
	_on_joy_conn(2, true)
	var e_bind: bool = joy_dev[0] == 1 and joy_dev[1] == 2
	_on_joy_conn(2, false)
	var e_free: bool = joy_dev[1] == -1
	print("JOYTEST E autobind=%s release on disconnect=%s" % [e_bind, e_free])
	if not (e_bind and e_free):
		bad += 1
	print("JOYTEST done, %d failures" % bad)
	get_tree().quit()

var joy_dev: Array = [-1, -1]
var joy_state: Dictionary = {}
var joy_axis: Dictionary = {}
var joy_seen: Dictionary = {}

# A pad only owns the controls while it is actually being used: recently sent an
# event, or is holding a direction/button. A pad that is merely connected (phones
# and headsets can report one) must never take the touch buttons away.
func _joy_live(dev: int) -> bool:
	if dev < 0:
		return false
	if Time.get_ticks_msec() - int(joy_seen.get(dev, -1000000)) < 2000:
		return true
	var st: Dictionary = joy_state.get(dev, {})
	if bool(st.get("jump", false)) or bool(st.get("b_left", false)) or bool(st.get("b_right", false)):
		return true
	return abs(float(joy_axis.get(dev, 0.0))) > 0.25

func _key_target(k: int) -> String:
	if state != "play":
		return ""
	if mode == "coop":
		match k:
			KEY_A:
				return "left"
			KEY_D:
				return "right"
			KEY_W, KEY_SPACE:
				return "jump"
			KEY_LEFT:
				return "left2"
			KEY_RIGHT:
				return "right2"
			KEY_UP:
				return "jump2"
	else:
		match k:
			KEY_A, KEY_LEFT:
				return "left"
			KEY_D, KEY_RIGHT:
				return "right"
			KEY_W, KEY_UP, KEY_SPACE:
				return "jump"
	return ""

func _is_phantom_pad(device: int) -> bool:
	var nm: String = Input.get_joy_name(device).to_lower()
	if nm == "":
		return false
	for b in PHANTOM_PADS:
		if nm.find(b) >= 0:
			return true
	return false

func _on_joy_conn(device: int, connected: bool) -> void:
	if connected and _is_phantom_pad(device):
		return
	if connected:
		for i in 2:
			if joy_dev[i] == device:
				return
		for i in 2:
			if joy_dev[i] < 0:
				joy_dev[i] = device
				return
	else:
		for i in 2:
			if joy_dev[i] == device:
				joy_dev[i] = -1
		joy_state.erase(device)
		joy_axis.erase(device)

func _cycle_src(i: int) -> void:
	var opts: Array = [-1]
	for d in Input.get_connected_joypads():
		if not _is_phantom_pad(d):
			opts.append(d)
	var at: int = opts.find(joy_dev[i])
	if at < 0:
		at = 0
	joy_dev[i] = int(opts[(at + 1) % opts.size()])

func _joy_dir(dev: int) -> float:
	if dev < 0:
		return 0.0
	var x: float = float(joy_axis.get(dev, 0.0))
	if abs(x) < 0.25:
		var st: Dictionary = joy_state.get(dev, {})
		x = (1.0 if bool(st.get("b_right", false)) else 0.0) - (1.0 if bool(st.get("b_left", false)) else 0.0)
	return signf(x)

func _joy_jump(dev: int) -> bool:
	if dev < 0:
		return false
	var st: Dictionary = joy_state.get(dev, {})
	return bool(st.get("jump", false))

func _draw_src_pill(r: Rect2, i: int) -> void:
	var dev: int = joy_dev[i]
	var nm: String = "P1" if i == 0 else "P2"
	var txt: String = ""
	if dev < 0:
		txt = "%s  %s" % [nm, "TOUCH / KEYS" if lang == "en" else "لمس / مفاتيح"]
	else:
		txt = "%s  %s %d" % [nm, "PAD" if lang == "en" else "يد", dev + 1]
	draw_pill_shape(r, 16.0, Color(0.12, 0.14, 0.22))
	draw_string(f_bold, Vector2(r.position.x, r.position.y + 37.0), txt, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 24, C_CREAM)
