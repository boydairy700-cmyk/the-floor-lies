extends Node2D


const LV = preload("res://scripts/levels.gd")

const T: = 40.0
const PW: = 28.0
const PH: = 36.0

const GRAV: = 2050.0
const SPEED: = 268.0
const ACCEL: = 2700.0
const FRIC: = 3400.0
const JUMP_V: = -700.0
const DOG_W: = 96.0
const DOG_H: = 60.0
const MAX_FALL: = 1050.0
const COYOTE: = 0.09
const BUFFER: = 0.12


const C_BG0: = Color(0.031, 0.039, 0.078)
const C_BG1: = Color(0.078, 0.094, 0.165)
const C_FAR: = Color(0.098, 0.118, 0.196)
const C_GOLD: = Color(0.961, 0.769, 0.318)
const C_CREAM: = Color(1.0, 0.918, 0.761)
const C_MINT: = Color(0.243, 0.878, 0.69)
const C_RED: = Color(0.894, 0.341, 0.18)
const C_SPIKE: = Color(0.812, 0.329, 0.404)
const C_SPIKE2: = Color(1.0, 0.706, 0.643)
const C_TEXT: = Color(0.949, 0.937, 0.902)

signal level_cleared


const WORLDS: = [
	{
		"key": "chasm", "name": "THE CHASM", 
		"tile": Color(0.048, 0.044, 0.05), "tile2": Color(0.072, 0.066, 0.072), 
		"lip": Color(1.0, 0.62, 0.26), "lip2": Color(1.0, 0.82, 0.5), 
		"dark": Color(0.039, 0.035, 0.043), 
		"glow": Color(1.0, 0.502, 0.157), 
	}, 
	{
		"key": "hall", "name": "THE HALL", 
		"tile": Color(0.178, 0.174, 0.186), "tile2": Color(0.212, 0.206, 0.216), 
		"lip": Color(1.0, 0.82, 0.42), "lip2": Color(1.0, 0.92, 0.62), 
		"dark": Color(0.043, 0.047, 0.059), 
		"glow": Color(1.0, 0.855, 0.545), 
	}, 
	{
		"key": "vault", "name": "THE VAULT", 
		"tile": Color(0.14, 0.162, 0.184), "tile2": Color(0.17, 0.196, 0.218), 
		"lip": Color(0.82, 0.89, 0.92), "lip2": Color(0.95, 0.98, 0.99), 
		"dark": Color(0.031, 0.039, 0.047), 
		"glow": Color(0.8, 0.9, 0.93), 
	}, 
	{
		"key": "upside", "name": "THE UPSIDE DOWN", 
		"tile": Color(0.118, 0.096, 0.148), "tile2": Color(0.152, 0.122, 0.186), 
		"lip": Color(0.86, 0.62, 1.0), "lip2": Color(0.96, 0.8, 1.0), 
		"dark": Color(0.036, 0.026, 0.052), 
		"glow": Color(0.76, 0.52, 1.0), 
	}, 
	{
		"key": "desert", "name": "THE DESERT", 
		"tile": Color(0.196, 0.156, 0.104), "tile2": Color(0.232, 0.186, 0.126), 
		"lip": Color(1.0, 0.78, 0.42), "lip2": Color(1.0, 0.9, 0.62), 
		"dark": Color(0.086, 0.062, 0.04), 
		"glow": Color(1.0, 0.76, 0.4), 
	}, 
]
var world: = 0
var wtile: = Color(0.137, 0.161, 0.271)
var wtile2: = Color(0.157, 0.184, 0.302)
var wlip: = Color(0.243, 0.29, 0.463)
var wlip2: = Color(0.302, 0.353, 0.549)
var wdark: = Color(0.055, 0.067, 0.114)
var wglow: = Color(0.961, 0.769, 0.318)

func world_for(idx: int) -> int:
	if idx < 7:
		return 0
	if idx < 14:
		return 1
	if idx < 21:
		return 2
	if idx < 25:
		return 2
	if idx < 27:
		return 3
	if idx < 29:
		return 4
	return 2

func _apply_world() -> void :
	var w: Dictionary = WORLDS[world]
	wtile = w["tile"]
	wtile2 = w["tile2"]
	wlip = w["lip"]
	wlip2 = w["lip2"]
	wdark = w["dark"]
	wglow = w["glow"]

var level_index: = 0
var data: Dictionary = {}
var tiles: Dictionary = {}
var traps: Array = []
var parts: Array = []
var arrows: Array = []
var door: Rect2 = Rect2()
var door_home: Rect2 = Rect2()
var door_vel: = Vector2.ZERO
var menu_mode: = false
var lang: = "en"
var door_alpha: = 1.0
var door_scale: = 1.0
var door_reveal: Rect2 = Rect2()
var reveal_on: = true

var p: Dictionary = {}
var state: = "play"
var state_t: = 0.0
var deaths: = 0
var shake: = 0.0
var flash: = 0.0
var flash_col: = Color(1, 1, 1)
var freeze: = 0.0
var t: = 0.0
var dust: = []
var props: Array = []
var taunt_t: = 0.0

var ctl_left: = false
var ctl_right: = false
var ctl_jump: = false
var prev_jump: = false
var jumps: = 0
var ctl_prev_left: = false
var ctl_prev_right: = false

# local co-op (two people, one phone)
var ctl2_left: = false
var ctl2_right: = false
var ctl2_jump: = false
var prev_jump2: = false
var coop_mode: = false
var coop: = false
var puzzles: Array = []
var gate_rects: Array = []
var gate_open: Array = []
var gate_style: Array = []

var f_reg: Font
var f_bold: Font
var f_x: Font

func _ready() -> void :
	f_reg = load("res://fonts/Almarai-Regular.ttf")
	f_bold = load("res://fonts/Almarai-Bold.ttf")
	f_x = load("res://fonts/Almarai-ExtraBold.ttf")
	for i in 26:
		dust.append({
			"pos": Vector2(randf() * 1280.0, randf() * 720.0), 
			"v": Vector2(randf_range(-8.0, 8.0), randf_range(-16.0, -4.0)), 
			"s": randf_range(0.6, 2.0), 
			"a": randf_range(0.05, 0.22), 
		})
	z_index = 0

func set_lang(l: String) -> void :
	if l != lang:
		lang = l

func controls(left: bool, right: bool, jump: bool) -> void :
	ctl_left = left
	ctl_right = right
	ctl_jump = jump

func controls2(left: bool, right: bool, jump: bool) -> void :
	ctl2_left = left
	ctl2_right = right
	ctl2_jump = jump

func set_coop(on: bool) -> void :
	coop_mode = on

var level_list: Array = []

func set_levels(l: Array) -> void :
	level_list = l

func _levels() -> Array:
	return level_list if not level_list.is_empty() else LV.all()

func two() -> bool:
	return twin or coop

func load_level(idx: int, keep_deaths: = true) -> void :
	level_index = idx
	data = _levels()[idx]
	world = int(data.get("world", world_for(idx)))
	_apply_world()
	tiles.clear()
	traps.clear()
	parts.clear()
	arrows.clear()
	door = Rect2(data["door"].position * T, data["door"].size * T)
	door_home = door
	door_vel = Vector2.ZERO
	door_alpha = 1.0
	door_scale = 1.0
	if data.has("door_reveal"):
		var dr: Rect2 = data["door_reveal"]
		door_reveal = Rect2(dr.position * T, dr.size * T)
	else:
		door_reveal = Rect2()
	reveal_on = door_reveal.size == Vector2.ZERO
	state = "play"
	state_t = 0.0
	shake = 0.0
	flash = 0.0
	freeze = 0.0
	taunt_t = 0.0
	if not keep_deaths:
		deaths = 0
	for r in data["solid"]:
		_add_tiles(r, "solid")
	for r in data["crumble"]:
		_add_tiles(r, "crumble")
	for r in data["vanish"]:
		_add_tiles(r, "vanish")
	for r in data.get("secret", []):
		_add_tiles(r, "secret")
	for s in data["spikes"]:
		_add_tiles(s["rect"], "spike")
	for tr in data["traps"]:
		var nt: Dictionary = tr.duplicate(true)
		nt["fired"] = false
		nt["warn_t"] = 0.0
		nt["k"] = 0.0
		nt["state"] = "idle"
		nt["hz"] = []
		nt["timer"] = 0.0
		nt["rot"] = 0.0
		if nt["type"] == "saw":
			nt["dir"] = 1.0
		if nt["type"] == "saw":
			var nfrom: Vector2 = nt["from"]
			nt["pos"] = nfrom * T
		if nt["type"] == "arrow":
			nt["timer"] = float(nt["first"])
		if nt["type"] == "plate":
			nt["timer"] = 0.0
			nt["was_up"] = false
		if nt["type"] == "dog":
			nt["dpos"] = Vector2.ZERO
			nt["dvel"] = Vector2.ZERO
			nt["leg"] = 0.0
			nt["bark_t"] = 0.0
			nt["lost"] = 0.0
			nt["home_y"] = float(nt["row"]) * T - DOG_H
		traps.append(nt)
	puzzles.clear()
	gate_rects.clear()
	gate_open.clear()
	gate_style.clear()
	for g in data.get("gates", []):
		var gr: Rect2 = g["rect"] if typeof(g) == TYPE_DICTIONARY else g
		var gstyle: String = String(g.get("style", "bars")) if typeof(g) == TYPE_DICTIONARY else "bars"
		gate_rects.append(Rect2(gr.position * T, gr.size * T))
		gate_style.append(gstyle)
		gate_open.append(false)
		_add_tiles(gr, "gate")
		for gy in range(int(gr.position.y), int(gr.position.y + gr.size.y)):
			for gx in range(int(gr.position.x), int(gr.position.x + gr.size.x)):
				var gk: = Vector2i(gx, gy)
				if tiles.has(gk):
					tiles[gk]["gstyle"] = gstyle
	for pl in data.get("plates", []):
		var prr: Rect2 = pl["rect"]
		puzzles.append({
			"kind": "plate", 
			"rect": Rect2(prr.position * T, prr.size * T), 
			"gate": int(pl.get("gate", 0)), 
			"latch": bool(pl.get("latch", false)), 
			"hold": float(pl.get("hold", 0.0)), 
			"timer": 0.0, 
			"latched": false, 
			"on": false, 
			"press": 0.0, 
		})
	for ro in data.get("ropes", []):
		var rrr: Rect2 = ro["rect"]
		puzzles.append({
			"kind": "rope", 
			"rect": Rect2(rrr.position * T, rrr.size * T), 
			"gate": int(ro.get("gate", 0)), 
			"latch": false, 
			"latched": false, 
			"on": false, 
			"pull": 0.0, 
		})
	twin = bool(data.get("twin", false))
	coop = coop_mode and bool(data.get("coop", false))
	q = {}
	p_in_door = false
	q_in_door = false
	gdir = -1.0 if bool(data.get("flip", false)) else 1.0
	wind_amp = float(data.get("wind", 0.0))
	wind_t = 0.0
	wind = 0.0
	reversed = bool(data.get("reverse", false))
	bg_name = String(data.get("bg", ""))
	if bg_name == "":
		bg_name = String(WORLDS[world]["key"])
	hides = []
	for hr in data.get("hides", []):
		var hrr: Rect2 = hr
		hides.append(Rect2(hrr.position * T, hrr.size * T))
	for i in 6:
		_dog_tex(i)
	var sp: Vector2i = data["spawn"]
	p = {
		"pos": Vector2(sp.x * T + (T - PW) * 0.5, sp.y * T + (T - PH)), 
		"vel": Vector2.ZERO, 
		"ground": false, 
		"coyote": 0.0, 
		"buffer": 0.0, 
		"face": 1.0, 
		"walk": 0.0, 
		"sx": 1.0, 
		"sy": 1.0, 
		"lean": 0.0, 
		"blink": 2.0, 
		"trail": [], 
		"air": 0.0, 
	}
	if twin or coop:
		q = p.duplicate(true)
		var sq: Vector2i = data.get("spawn2", sp)
		q["pos"] = Vector2(sq.x * T + (T - PW) * 0.5, sq.y * T + (T - PH))
		q["vel"] = Vector2.ZERO
		q["face"] = 1.0 if coop else -1.0
		var d2: Rect2 = data.get("door2", data["door"])
		door2 = Rect2(d2.position * T, d2.size * T)
	else:
		door2 = door
	_build_props()
	prev_jump = ctl_jump
	ctl_prev_left = ctl_left
	ctl_prev_right = ctl_right
	queue_redraw()

func _add_tiles(r: Rect2, kind: String) -> void :
	for y in range(int(r.position.y), int(r.position.y + r.size.y)):
		for x in range(int(r.position.x), int(r.position.x + r.size.x)):
			var k: = Vector2i(x, y)
			if not tiles.has(k):
				tiles[k] = {
					"kind": kind, 
					"solid": kind == "solid" or kind == "crumble" or kind == "vanish" or kind == "gate", 
					"st": 0.0, 
					"off": Vector2.ZERO, 
					"vy": 0.0, 
					"a": 1.0, 
					"seed": randf() * 6.283, 
				}

func restart() -> void :
	load_level(level_index)


func _process(delta: float) -> void :
	# a phone that hitches must not lose a jump or tunnel through a floor: the
	# whole step is built for 60fps, so never advance it by more than a 30fps
	# frame at a time
	delta = minf(delta, 1.0 / 30.0)
	t += delta
	if wind_amp != 0.0:
		wind_t += delta
		wind = wind_amp * sin(wind_t * 0.62) * (0.55 + 0.45 * sin(wind_t * 0.21))
	for d in dust:
		d["pos"] += d["v"] * delta + Vector2(wind * delta * 0.9, 0.0)
		if d["pos"].x < -20.0:
			d["pos"].x = 1300.0
		elif d["pos"].x > 1300.0:
			d["pos"].x = -20.0
		if d["pos"].y < -10:
			d["pos"] = Vector2(randf() * 1280.0, 740.0)
		if d["pos"].x < -10:
			d["pos"].x = 1290.0
		elif d["pos"].x > 1290:
			d["pos"].x = -10.0
	if p.is_empty() or menu_mode:
		queue_redraw()
		return
	if freeze > 0.0:
		freeze -= delta
		shake = max(0.0, shake - delta * 2.0)
		queue_redraw()
		return
	if taunt_t > 0.0:
		taunt_t -= delta
	match state:
		"play":
			var sl: = ctl_left
			var sr: = ctl_right
			var sj: = ctl_jump
			_step_player(delta)
			if twin and not q.is_empty():
				var saved: Dictionary = p
				var pj: = prev_jump
				p = q
				ctl_left = sr
				ctl_right = sl
				prev_jump = pj
				_step_player(delta)
				prev_jump = pj
				p = saved
				ctl_left = sl
				ctl_right = sr
			elif coop and not q.is_empty():
				var savedc: Dictionary = p
				var pjc: = prev_jump
				p = q
				ctl_left = ctl2_left
				ctl_right = ctl2_right
				ctl_jump = ctl2_jump
				prev_jump = prev_jump2
				_step_player(delta)
				prev_jump2 = prev_jump
				prev_jump = pjc
				p = savedc
				ctl_left = sl
				ctl_right = sr
				ctl_jump = sj
			_step_traps(delta)
			_step_puzzles(delta)
			if door_reveal.size != Vector2.ZERO:
				reveal_on = _on_pad(door_reveal)
			_step_arrows(delta)
			_check_hit()
		"dead":
			state_t += delta
			if state_t > 0.62:
				load_level(level_index)
		"won":
			state_t += delta
			p["sx"] = lerp(p["sx"], 0.6, delta * 8.0)
			p["sy"] = lerp(p["sy"], 0.6, delta * 8.0)
			door_scale = lerp(door_scale, 1.18, delta * 6.0)
			if state_t > 0.55:
				state = "done"
				emit_signal("level_cleared")
	_step_particles(delta)
	if lose_t > 0.0:
		lose_t -= delta
		if lose_t <= 0.0:
			_sfx("lose", -3.0)
	shake = max(0.0, shake - delta * 2.6)
	flash = max(0.0, flash - delta * 3.4)
	position = Vector2(0, -88) + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake * 16.0
	queue_redraw()

func _step_player(dt: float) -> void :
	var dir: = 0.0
	if ctl_left:
		dir -= 1.0
	if ctl_right:
		dir += 1.0
	if reversed:
		dir = - dir
	if dir != 0.0:
		p["vel"].x = move_toward(p["vel"].x, dir * SPEED, ACCEL * dt)
		p["face"] = dir
		p["walk"] += dt * 13.0
	else:
		p["vel"].x = move_toward(p["vel"].x, 0.0, FRIC * dt)
		p["walk"] = lerp(p["walk"], 0.0, dt * 6.0)
	var jump_edge: = ctl_jump and not prev_jump
	if jump_edge:
		p["buffer"] = BUFFER
	p["buffer"] = max(0.0, p["buffer"] - dt)
	if p["ground"]:
		p["coyote"] = COYOTE
		p["air"] = 0.0
	else:
		p["coyote"] = max(0.0, p["coyote"] - dt)
		p["air"] += dt
	if p["buffer"] > 0.0 and p["coyote"] > 0.0:
		p["vel"].y = JUMP_V * gdir
		p["buffer"] = 0.0
		p["coyote"] = 0.0
		p["ground"] = false
		p["sx"] = 0.78
		p["sy"] = 1.24
		_puff(p["pos"] + Vector2(PW * 0.5, PH), 5, Color(0.6, 0.66, 0.85, 0.5), 60.0)
		shake = max(shake, 0.1)
		jumps += 1
		_sfx("jump")
		_puff(p["pos"] + Vector2(PW * 0.5, PH), 5, Color(0.62, 0.68, 0.86, 0.5), 70.0)
	if ctl_jump == false and p["vel"].y * gdir < -260.0:
		p["vel"].y = -260.0 * gdir
	p["vel"].y = min(MAX_FALL, p["vel"].y + GRAV * gdir * dt) if gdir > 0.0 else max( - MAX_FALL, p["vel"].y + GRAV * gdir * dt)
	if wind != 0.0:
		p["vel"].x = clamp(p["vel"].x + wind * dt, - SPEED * 1.8, SPEED * 1.8)

	var was_ground: bool = p["ground"]

	p["pos"].x += p["vel"].x * dt
	_resolve_axis(true)

	p["pos"].y += p["vel"].y * dt
	var landed: = _resolve_axis(false)
	p["ground"] = landed
	if landed and not was_ground:
		var impact: float = clamp( - p["vel"].y / 900.0, 0.0, 1.0) if false else clamp(abs(p["vel"].y) / 900.0, 0.0, 1.0)
		p["sx"] = 1.0 + 0.3 * impact
		p["sy"] = 1.0 - 0.26 * impact
		p["land_t"] = 0.14
		if impact > 0.25:
			_puff(p["pos"] + Vector2(PW * 0.5, PH), int(4 + 6 * impact), Color(0.62, 0.68, 0.86, 0.45), 90.0)
			parts.append({"pos": p["pos"] + Vector2(PW * 0.5, PH), "vel": Vector2.ZERO, "life": 0.26, "max": 0.26, "s": 6.0 + 10.0 * impact, "col": Color(0.62, 0.7, 0.92, 0.55), "kind": "ring", "rot": 0.0, "spin": 0.0, "grav": 0.0})
			shake = max(shake, 0.12 * impact)
			_sfx("land")
	if landed:
		p["vel"].y = min(p["vel"].y, 0.0)

	p["pos"].x = clamp(p["pos"].x, 0.0, 1280.0 - PW)
	p["sx"] = lerp(p["sx"], 1.0, dt * 11.0)
	p["sy"] = lerp(p["sy"], 1.0, dt * 11.0)
	p["lean"] = lerp(p["lean"], clamp(p["vel"].x / SPEED, -1.0, 1.0) * 0.13, dt * 9.0)
	var dust_t: float = float(p.get("dust_t", 0.0)) - dt
	if p["ground"] and abs(p["vel"].x) > 90.0:
		if dust_t <= 0.0:
			dust_t = 0.12
			_puff(p["pos"] + Vector2(PW * 0.5 - p["face"] * 8.0, PH - 2.0), 1, Color(0.58, 0.64, 0.84, 0.3), 26.0)
	else:
		dust_t = 0.0
	p["dust_t"] = dust_t
	p["land_t"] = max(0.0, float(p.get("land_t", 0.0)) - dt)
	_step_anim(dt)
	p["blink"] -= dt
	if p["blink"] < -0.12:
		p["blink"] = randf_range(1.8, 4.2)
	var trail: Array = p["trail"]
	if p["vel"].length() > 190.0:
		trail.push_front({"pos": p["pos"], "life": 0.22})
	if trail.size() > 7:
		trail.resize(7)
	for tr in trail:
		tr["life"] -= dt
	while trail.size() > 0 and trail[trail.size() - 1]["life"] <= 0.0:
		trail.pop_back()
	prev_jump = ctl_jump
	if p["pos"].y > 18.0 * T + 80.0:
		_die("fall")
	if gdir < 0.0 and p["pos"].y < -90.0:
		_die("fall")

func _resolve_axis(horizontal: bool) -> bool:
	var r: = Rect2(p["pos"], Vector2(PW, PH))
	var hit: = false
	var grounded: = false
	for k in _near_tiles(r):
		var tl: Dictionary = tiles[k]
		if not tl["solid"]:
			continue
		var tr: = Rect2(Vector2(k.x * T, k.y * T) + tl["off"], Vector2(T, T))
		if not r.intersects(tr):
			continue
		hit = true
		if horizontal:
			if p["vel"].x > 0.0:
				p["pos"].x = tr.position.x - PW - 0.01
			elif p["vel"].x < 0.0:
				p["pos"].x = tr.end.x + 0.01
			p["vel"].x = 0.0
			r = Rect2(p["pos"], Vector2(PW, PH))
		else:
			if p["vel"].y > 0.0:
				p["pos"].y = tr.position.y - PH - 0.01
				if gdir > 0.0:
					grounded = true
				_touch_tile(k)
			elif p["vel"].y < 0.0:
				p["pos"].y = tr.end.y + 0.01
				if gdir < 0.0:
					grounded = true
					_touch_tile(k)
			p["vel"].y = 0.0
			r = Rect2(p["pos"], Vector2(PW, PH))
	return grounded if not horizontal else hit

func _near_tiles(r: Rect2) -> Array:
	var out: Array = []
	var x0: = int(floor(r.position.x / T))
	var x1: = int(floor((r.end.x - 0.01) / T))
	var y0: = int(floor(r.position.y / T))
	var y1: = int(floor((r.end.y - 0.01) / T))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var k: = Vector2i(x, y)
			if tiles.has(k):
				out.append(k)
	return out

func _touch_tile(k: Vector2i) -> void :
	var tl: Dictionary = tiles[k]
	if tl["kind"] == "crumble" and tl["st"] == 0.0:
		tl["st"] = 0.001
		_sfx("crack")
	elif tl["kind"] == "vanish" and tl["st"] == 0.0:
		tl["st"] = 0.001

func _step_tiles(dt: float) -> void :
	for k in tiles.keys():
		var tl: Dictionary = tiles[k]
		match tl["kind"]:
			"crumble":
				if tl["st"] > 0.0:
					tl["st"] += dt
					if tl["st"] > 0.38:
						tl["solid"] = false
						tl["vy"] += 1900.0 * dt
						tl["off"].y += tl["vy"] * dt
						tl["a"] = max(0.0, tl["a"] - dt * 0.8)
			"vanish":
				if tl["st"] > 0.0:
					tl["st"] += dt
					if tl["st"] > 0.62:
						tl["solid"] = false
						tl["a"] = max(0.0, tl["a"] - dt * 4.0)
						tl["off"].y += dt * 30.0

func _step_traps(dt: float) -> void :
	_step_tiles(dt)
	var px: float = p["pos"].x + PW * 0.5
	var py: float = p["pos"].y + PH * 0.5
	for tr in traps:
		tr["hz"] = []
		match tr["type"]:
			"spike_up":
				var rect: Rect2 = tr["rect"]
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
					tr["warn_t"] = tr["warn"]
					tr["state"] = "warn"
					_sfx("warn")
				if tr["fired"]:
					if tr["state"] == "warn":
						tr["warn_t"] -= dt
						if tr["warn_t"] <= 0.0:
							tr["state"] = "up"
							tr["k"] = 0.0
							shake = max(shake, 0.35)
							_sfx("spike_tick")
							_puff(Vector2(rect.position.x * T, rect.position.y * T), 8, Color(0.85, 0.4, 0.45, 0.5), 140.0)
					elif tr["state"] == "up":
						tr["k"] = min(1.0, tr["k"] + dt * 11.0)
						tr["timer"] += dt
						if tr["k"] >= 1.0 and tr["timer"] > tr["hold"]:
							tr["state"] = "down"
					elif tr["state"] == "down":
						tr["k"] = max(0.0, tr["k"] - dt * 5.0)
						if tr["k"] <= 0.0:
							tr["state"] = "idle"
							tr["fired"] = false
					var h: float = tr["k"] * T
					if h > 4.0:
						tr["hz"] = [Rect2(rect.position.x * T + 6.0, (rect.position.y + 1) * T - h, rect.size.x * T - 12.0, h)]
			"spike_down":
				var rect2: Rect2 = tr["rect"]
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
					tr["warn_t"] = tr["warn"]
					tr["state"] = "warn"
					_sfx("warn")
				if tr["fired"]:
					var top: float = rect2.position.y * T
					if tr["state"] == "warn":
						tr["warn_t"] -= dt
						tr["k"] = 0.0
						if tr["warn_t"] <= 0.0:
							tr["state"] = "fall"
							_sfx("knife_fall")
					elif tr["state"] == "fall":
						tr["k"] = min(1.0, tr["k"] + dt * 7.5)
						shake = max(shake, 0.2)
						if tr["k"] >= 1.0:
							tr["state"] = "hold"
							tr["timer"] = 0.0
							shake = max(shake, 0.45)
							_sfx("spike_tick")
					elif tr["state"] == "hold":
						tr["timer"] += dt
						if tr["timer"] > tr["hold"]:
							tr["state"] = "rise"
					elif tr["state"] == "rise":
						tr["k"] = max(0.0, tr["k"] - dt * 3.0)
						if tr["k"] <= 0.0:
							tr["state"] = "idle"
							tr["fired"] = false
					var y_end: float = tr["fall_to"] * T
					var y_now: float = lerp(top, y_end, tr["k"])
					tr["y_now"] = y_now
					tr["hz"] = [Rect2(rect2.position.x * T + 6.0, y_now, rect2.size.x * T - 12.0, rect2.size.y * T)]
			"crush":
				var rect3: Rect2 = tr["rect"]
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
					tr["warn_t"] = tr["warn"]
					tr["state"] = "warn"
					_sfx("warn")
				if tr["fired"]:
					var top2: float = rect3.position.y * T
					if tr["state"] == "warn":
						tr["warn_t"] -= dt
						tr["k"] = 0.0
						if tr["warn_t"] <= 0.0:
							tr["state"] = "fall"
					elif tr["state"] == "fall":
						tr["k"] = min(1.0, tr["k"] + dt * 6.0)
						if tr["k"] >= 1.0:
							tr["state"] = "hold"
							tr["timer"] = 0.0
							shake = max(shake, 0.7)
							flash = max(flash, 0.25)
							flash_col = Color(1.0, 0.75, 0.6)
							_sfx("wall_drop")
							_puff(Vector2(rect3.position.x * T, tr["drop_to"] * T), 14, Color(0.7, 0.6, 0.5, 0.5), 220.0)
					elif tr["state"] == "hold":
						tr["timer"] += dt
						if tr["timer"] > tr["hold"]:
							tr["state"] = "rise"
					elif tr["state"] == "rise":
						tr["k"] = max(0.0, tr["k"] - dt * 2.2)
						if tr["k"] <= 0.0:
							tr["state"] = "idle"
							tr["fired"] = false
					var y_end2: float = tr["drop_to"] * T - rect3.size.y * T
					var y_now2: float = lerp(top2, y_end2, tr["k"])
					tr["y_now"] = y_now2
					tr["hz"] = [Rect2(rect3.position.x * T, y_now2, rect3.size.x * T, rect3.size.y * T)]
			"saw":
				if p["pos"].distance_to(tr["pos"]) < 300.0:
					saw_t -= dt
					if saw_t <= 0.0:
						saw_t = 0.42
						_sfx("saw_grind")
				var sp: float = tr["speed"]
				var from: Vector2 = tr["from"] * T
				var to: Vector2 = tr["to"] * T
				var pos: Vector2 = tr["pos"]
				var span: = from.distance_to(to)
				pos += (to - from).normalized() * sp * dt * tr["dir"]
				if pos.distance_to(from) > span:
					pos = to
					tr["dir"] = -1.0
				elif pos.distance_to(to) > span:
					pos = from
					tr["dir"] = 1.0
				tr["pos"] = pos
				tr["rot"] += dt * 9.0 * tr["dir"]
				var r: float = tr["r"]
				tr["hz"] = [Rect2(pos - Vector2(r, r) * 0.82, Vector2(r, r) * 1.64)]
				if int(t * 20.0) % 4 == 0:
					_puff(pos + Vector2(0, r * 0.7), 1, Color(0.75, 0.6, 0.4, 0.35), 40.0)
			"arrow":
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
				if tr["fired"]:
					tr["timer"] -= dt
					if tr["timer"] <= 0.0:
						tr["timer"] = tr["interval"]
						var af: Vector2 = tr["from"]
						var ad: Vector2 = tr["dir"]
						arrows.append({
							"pos": af * T, 
							"vel": ad * float(tr["speed"]), 
							"life": 3.0, 
						})
						_sfx("arrow_shot")
			"slide":
				var rect4: Rect2 = tr["rect"]
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
					tr["state"] = "slide"
					tr["timer"] = 0.0
					_sfx("stone_slide")
				if tr["state"] == "slide":
					tr["timer"] += dt
					var k: float = clamp(tr["timer"] / tr["dur"], 0.0, 1.0)
					var dx: float = tr["dx"] * T * k
					for y in range(int(rect4.position.y), int(rect4.position.y + rect4.size.y)):
						for x in range(int(rect4.position.x), int(rect4.position.x + rect4.size.x)):
							var kk: = Vector2i(x, y)
							if tiles.has(kk):
								tiles[kk]["off"].x = dx
								if k >= 1.0:
									tiles[kk]["solid"] = false
									tiles[kk]["kind"] = "crumble"
									tiles[kk]["st"] = 0.3
			"plate":
				var prc: Rect2 = tr["rect"]
				var pad: = Rect2(prc.position * T, prc.size * T)
				var standing: = Rect2(p["pos"], Vector2(PW, PH)).intersects(pad)
				if standing:
					tr["timer"] = float(tr["hold"])
				else:
					tr["timer"] = max(0.0, float(tr["timer"]) - dt)
				var up: bool = float(tr["timer"]) > 0.0
				if up and not bool(tr["was_up"]):
					_sfx("stone_slide")
					shake = max(shake, 0.12)
				tr["was_up"] = up
				var br: Rect2 = tr["bridge"]
				for by in range(int(br.position.y), int(br.position.y + br.size.y)):
					for bx in range(int(br.position.x), int(br.position.x + br.size.x)):
						var bk: = Vector2i(bx, by)
						if up:
							if not tiles.has(bk):
								tiles[bk] = {"kind": "bridge", "solid": true, "st": 0.0, "off": Vector2.ZERO, "vy": 0.0, "a": 0.0, "seed": randf() * 6.283}
							tiles[bk]["solid"] = true
							tiles[bk]["a"] = min(1.0, float(tiles[bk]["a"]) + dt * 7.0)
						elif tiles.has(bk):
							tiles[bk]["solid"] = false
							tiles[bk]["a"] = max(0.0, float(tiles[bk]["a"]) - dt * 5.0)
							if float(tiles[bk]["a"]) <= 0.0:
								tiles.erase(bk)
			"dog":
				tr["cool"] = max(0.0, float(tr.get("cool", 0.0)) - dt)
				if not tr["fired"] and float(tr["cool"]) <= 0.0 and px > float(tr["trigger_x"]) * T:
					tr["fired"] = true
					tr["dpos"] = Vector2(float(tr["from"]) * T, float(tr["home_y"]))
					tr["dvel"] = Vector2(float(tr["speed"]), 0.0)
					tr["leg"] = 0.0
					tr["bark_t"] = 0.5
					shake = max(shake, 0.3)
					_sfx("dog_bark")
				if tr["fired"]:
					var dp: Vector2 = tr["dpos"]
					var dv: Vector2 = tr["dvel"]
					tr["leg"] = float(tr["leg"]) + dt * 14.0
					var hidden: = false
					for hr in hides:
						var hr2: Rect2 = hr
						if hr2.has_point(p["pos"] + Vector2(PW, PH) * 0.5) and abs(p["vel"].x) < 34.0:
							hidden = true
					if hidden:
						tr["lost"] = float(tr["lost"]) + dt
						dv.x = move_toward(dv.x, 0.0, 1200.0 * dt)
						if float(tr["lost"]) > 1.25:
							tr["fired"] = false
							tr["lost"] = 0.0
							tr["hz"] = []
							tr["cool"] = 2.6
							_sfx("creak")
							continue
					else:
						tr["lost"] = 0.0
						dv.x = float(tr["speed"])
					dv.y += GRAV * 0.92 * dt
					var dfeet: float = dp.y + DOG_H
					var wall: = Vector2i(int(floor((dp.x + DOG_W + 4.0) / T)), int(floor((dfeet - 10.0) / T)))
					var dnx: float = dp.x + dv.x * dt
					if tiles.has(wall) and tiles[wall]["solid"]:
						dnx = dp.x
					dp.x = dnx
					dp.y += dv.y * dt
					var dgx: = Vector2i(int(floor((dp.x + DOG_W * 0.5) / T)), int(floor((dp.y + DOG_H + 2.0) / T)))
					var dground: = false
					if dv.y >= 0.0 and tiles.has(dgx) and tiles[dgx]["solid"] and dp.y + DOG_H >= dgx.y * T - 2.0:
						dp.y = dgx.y * T - DOG_H
						dv.y = 0.0
						dground = true
					if dground:
						var dahead: = Vector2i(int(floor((dp.x + DOG_W + 40.0) / T)), int(floor((dp.y + DOG_H + 6.0) / T)))
						if not (tiles.has(dahead) and tiles[dahead]["solid"]):
							dv.y = JUMP_V * 1.12
					tr["dpos"] = dp
					tr["dvel"] = dv
					tr["hz"] = [Rect2(dp + Vector2(12.0, 4.0), Vector2(DOG_W - 24.0, DOG_H - 6.0))]
					tr["bark_t"] = float(tr["bark_t"]) - dt
					if float(tr["bark_t"]) <= 0.0:
						tr["bark_t"] = randf_range(0.95, 1.6)
						_sfx("dog_growl")
					if dp.y > 900.0:
						tr["dpos"] = Vector2(dp.x, float(tr["home_y"]))
						tr["dvel"] = Vector2(float(tr["speed"]), 0.0)
			"door_run":
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
					var offv: Vector2 = tr["offset"]
					door_vel = offv.normalized() * float(tr["speed"])
					_sfx("stone_slide")
				if tr["fired"] and door_vel.length() > 1.0:
					var step: Vector2 = door_vel * dt
					var offv2: Vector2 = tr["offset"]
					var target: Vector2 = door_home.position + offv2 * T

					while target.x > door_home.position.x:
						var cx: = int(round(target.x / T))
						var cy: = int(round(target.y / T))
						if not tiles.has(Vector2i(cx, cy)) or not tiles.has(Vector2i(cx, cy + 1)) or not tiles.has(Vector2i(cx, cy + 2)):
							target.x -= T
						else:
							break
					if door.position.distance_to(target) < step.length() + 2.0:
						door.position = target
						door_vel = Vector2.ZERO
					else:
						door.position += step
			"door_swap":
				if not tr["fired"] and px > door.position.x - tr["trigger_near"] * T:
					tr["fired"] = true
					_puff(door.position + door.size * 0.5, 16, Color(0.25, 0.9, 0.7, 0.5), 200.0)
					door_alpha = 0.0
					var tov: Vector2 = tr["to"]
					door.position = tov * T
					_sfx("swap_whoosh")
					shake = max(shake, 0.3)
			"fake_door":
				var rect5: Rect2 = tr["rect"]
				var fpos: = Vector2(rect5.position.x * T, rect5.position.y * T)
				if not tr["fired"] and px > tr["trigger_x"] * T:
					tr["fired"] = true
					tr["state"] = "open"
					_puff(fpos + Vector2(T * 0.5, T), 18, Color(0.25, 0.9, 0.7, 0.5), 220.0)
					_sfx("creak")
					shake = max(shake, 0.4)
					_add_float_text("NOT THIS ONE" if lang == "en" else "مو هذا", fpos + Vector2(T * 0.5, -10.0), C_MINT)
				if tr["state"] == "open":
					tr["k"] = min(1.0, tr["k"] + dt * 3.0)
					var h2: float = tr["k"] * T * 0.85
					if h2 > 6.0:
						tr["hz"] = [Rect2(fpos.x + 6.0, fpos.y + 2.0 * T - h2, T - 12.0, h2)]

	door_alpha = min(1.0, door_alpha + dt * 2.5)
	door_scale = lerp(door_scale, 1.0, dt * 6.0)

func _step_puzzles(dt: float) -> void :
	if puzzles.is_empty():
		return
	var powered: Array = []
	for i in gate_rects.size():
		powered.append(false)
	for pz in puzzles:
		var on: bool = _on_pad(pz["rect"])
		if pz["kind"] == "plate":
			if on and bool(pz["latch"]):
				pz["latched"] = true
			if on and float(pz.get("hold", 0.0)) > 0.0:
				pz["timer"] = float(pz["hold"])
			if float(pz.get("timer", 0.0)) > 0.0:
				pz["timer"] = max(0.0, float(pz["timer"]) - dt)
				on = true
			if bool(pz["latched"]):
				on = true
			var was: bool = bool(pz["on"])
			pz["press"] = move_toward(float(pz["press"]), 1.0 if on else 0.0, dt * 9.0)
			if on and not was:
				_sfx("stone_slide", -5.0)
				shake = max(shake, 0.07)
		else:
			pz["pull"] = move_toward(float(pz["pull"]), 1.0 if on else 0.0, dt * 8.0)
		pz["on"] = on
		var gi: int = int(pz["gate"])
		if gi >= 0 and gi < powered.size() and on:
			powered[gi] = true
	for i in gate_rects.size():
		if powered[i] != gate_open[i]:
			gate_open[i] = powered[i]
			_sfx("stone_slide" if powered[i] else "wall_drop", -4.0)
			shake = max(shake, 0.1)
		_apply_gate(i, powered[i], dt)

func _apply_gate(i: int, open: bool, dt: float) -> void :
	var r: Rect2 = gate_rects[i]
	var x0: = int(r.position.x / T)
	var x1: = int((r.position.x + r.size.x) / T)
	var y0: = int(r.position.y / T)
	var y1: = int((r.position.y + r.size.y) / T)
	for y in range(y0, y1):
		for x in range(x0, x1):
			var k: = Vector2i(x, y)
			if not tiles.has(k):
				continue
			var tl: Dictionary = tiles[k]
			if tl["kind"] != "gate":
				continue
			if String(gate_style[i]) == "bridge":
				tl["solid"] = open
				tl["a"] = move_toward(float(tl["a"]), 1.0 if open else 0.0, dt * 6.0)
				continue
			tl["solid"] = not open
			tl["off"].y = move_toward(float(tl["off"].y), - T if open else 0.0, dt * 320.0)
			tl["a"] = move_toward(float(tl["a"]), 0.0 if open else 1.0, dt * 5.0)

func solid_at(px: float, py: float) -> bool:
	var k: = Vector2i(int(floor(px / T)), int(floor(py / T)))
	if not tiles.has(k):
		return false
	return bool(tiles[k]["solid"])

func _on_pad(rect: Rect2) -> bool:
	if not p.is_empty() and Rect2(p["pos"], Vector2(PW, PH)).intersects(rect):
		return true
	if not q.is_empty() and Rect2(q["pos"], Vector2(PW, PH)).intersects(rect):
		return true
	return false

func _step_arrows(dt: float) -> void :
	var keep: Array = []
	for a in arrows:
		a["pos"] += a["vel"] * dt
		a["life"] -= dt
		var alive: bool = a["life"] > 0.0 and a["pos"].x > -60.0 and a["pos"].x < 1340.0
		if alive:
			keep.append(a)
	arrows = keep

func door_probe() -> bool:
	state = "play"
	door_alpha = 1.0
	var feet_y: float = door.position.y + door.size.y - PH
	p["pos"] = Vector2(door.position.x + door.size.x * 0.5 - PW * 0.5, feet_y)
	p["vel"] = Vector2.ZERO
	p["ground"] = true
	_check_hit()
	var ok: bool = state == "won"
	state = "play"
	return ok

func _check_hit() -> void :
	_check_hit_one(false)
	if two() and not q.is_empty():
		var saved: Dictionary = p
		p = q
		_check_hit_one(true)
		p = saved
	if two() and p_in_door and q_in_door:
		_win()
	return

func _check_hit_one(is_q: bool) -> void :
	var pr: = Rect2(p["pos"] + Vector2(4, 4), Vector2(PW - 8, PH - 8))
	for k in _near_tiles(pr):
		var tl: Dictionary = tiles[k]
		if tl["kind"] == "spike":
			var tr: = Rect2(Vector2(k.x * T, k.y * T) + tl["off"], Vector2(T, T))
			if pr.intersects(tr.grow(-10.0)):
				_die("spike")
				return
	for tr in traps:
		for hz in tr["hz"]:
			if pr.intersects(hz):
				_die("trap")
				return
	for a in arrows:
		var ar: = Rect2(a["pos"] - Vector2(14, 5), Vector2(28, 10))
		if pr.intersects(ar):
			_die("arrow")
			return
	var dref: Rect2 = door2 if is_q else door
	if door_alpha > 0.5:
		var hit_rect: = Rect2(dref.position.x + 6.0, dref.position.y - 72.0, dref.size.x - 12.0, dref.size.y + 72.0)
		if pr.intersects(hit_rect):
			if two():
				if is_q:
					q_in_door = true
				else:
					p_in_door = true
			else:
				_win()
			return

		var pcx: float = p["pos"].x + PW * 0.5
		var feet: float = p["pos"].y + PH
		if p["ground"] and abs(pcx - (dref.position.x + dref.size.x * 0.5)) < 24.0 and abs(feet - (dref.position.y + dref.size.y)) < 10.0:
			if two():
				if is_q:
					q_in_door = true
				else:
					p_in_door = true
			else:
				_win()
			return

func _die(cause: String) -> void :
	if state != "play":
		return
	death_cause = cause
	state = "dead"
	state_t = 0.0
	deaths += 1
	shake = 1.0
	flash = 0.55
	flash_col = Color(1.0, 0.42, 0.32)
	freeze = 0.06
	var c: Vector2 = p["pos"] + Vector2(PW, PH) * 0.5
	for i in 16:
		parts.append({
			"pos": c, 
			"vel": Vector2(randf_range(-320.0, 320.0), randf_range(-420.0, 60.0)), 
			"life": randf_range(0.45, 0.85), 
			"max": 0.85, 
			"s": randf_range(4.0, 9.0), 
			"col": C_CREAM if i % 3 != 0 else C_GOLD, 
			"kind": "shard", 
			"rot": randf() * 6.28, 
			"spin": randf_range(-14.0, 14.0), 
			"grav": 1500.0, 
		})
	parts.append({"pos": c, "vel": Vector2.ZERO, "life": 0.35, "max": 0.35, "s": 10.0, "col": Color(1, 1, 1, 0.7), "kind": "ring", "rot": 0.0, "spin": 0.0, "grav": 0.0})
	match cause:
		"fall": _sfx("die_fall")
		"spike": _sfx("die_spike")
		"arrow": _sfx("die_arrow")
		_: _sfx("die_trap")
	lose_t = 0.45

func _win() -> void :
	if state != "play":
		return
	state = "won"
	state_t = 0.0
	shake = max(shake, 0.2)
	flash = 0.35
	flash_col = Color(0.6, 1.0, 0.85)
	var c: Vector2 = door.position + door.size * 0.5
	for i in 18:
		parts.append({
			"pos": c, 
			"vel": Vector2(randf_range(-260.0, 260.0), randf_range(-340.0, -40.0)), 
			"life": randf_range(0.5, 1.0), 
			"max": 1.0, 
			"s": randf_range(3.0, 7.0), 
			"col": C_MINT, 
			"kind": "dot", 
			"rot": 0.0, 
			"spin": 0.0, 
			"grav": 700.0, 
		})
	if level_index >= _levels().size() - 1:
		_sfx("win_big")
	else:
		_sfx("win")


func _puff(pos: Vector2, n: int, col: Color, spread: float) -> void :
	for i in n:
		parts.append({
			"pos": pos + Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 2.0)), 
			"vel": Vector2(randf_range( - spread, spread), randf_range( - spread * 0.8, -8.0)), 
			"life": randf_range(0.22, 0.5), 
			"max": 0.5, 
			"s": randf_range(2.0, 5.0), 
			"col": col, 
			"kind": "dot", 
			"rot": 0.0, 
			"spin": 0.0, 
			"grav": 220.0, 
		})

func _add_float_text(txt: String, pos: Vector2, col: Color) -> void :
	parts.append({"pos": pos, "vel": Vector2(0, -34.0), "life": 1.1, "max": 1.1, "s": 30.0, "col": col, "kind": "text", "rot": 0.0, "spin": 0.0, "grav": 0.0, "txt": txt})

func _step_particles(dt: float) -> void :
	var keep: Array = []
	for pa in parts:
		pa["life"] -= dt
		if pa["life"] <= 0.0:
			continue
		pa["pos"] += pa["vel"] * dt
		pa["vel"].y += pa["grav"] * dt
		pa["rot"] += pa["spin"] * dt
		keep.append(pa)
	parts = keep


func _draw() -> void :
	_draw_bg()
	if p.is_empty() or menu_mode:
		return
	_draw_tiles()
	if world == 0:
		_draw_chasm_edges()
	_draw_hides()
	_draw_puzzles()
	_draw_traps_back()
	if two():
		door_tint = Color(1.0, 0.78, 0.34)
		_draw_door()
		var savedd: = door
		var savedt: = door_tint
		door = door2
		door_tint = Color(0.45, 0.85, 1.0)
		_draw_door()
		door = savedd
		door_tint = savedt
	else:
		_draw_door()
	_draw_traps_front()
	_draw_arrows()
	if two() and not q.is_empty():
		var saved2: Dictionary = p
		var sc: = char_colour
		p = q
		char_colour = "cyan"
		_draw_player()
		p = saved2
		char_colour = sc
	_draw_player()
	_draw_particles()
	var grade: = [Color(1.0, 0.45, 0.12, 0.055), Color(1.0, 0.8, 0.45, 0.045), Color(0.35, 0.65, 0.85, 0.055), Color(0.62, 0.34, 0.95, 0.065), Color(1.0, 0.72, 0.34, 0.055)]
	draw_rect(Rect2(0, 0, 1280, 720), grade[world], true)
	if flash > 0.001:
		draw_rect(Rect2(0, 0, 1280, 720), Color(flash_col.r, flash_col.g, flash_col.b, flash * 0.55))

func _draw_hides() -> void :
	for hr in hides:
		var r: Rect2 = hr
		var rr: = Rect2(r.position, r.size)
		draw_rect(rr, Color(0.0, 0.0, 0.0, 0.62), true)
		draw_rect(Rect2(rr.position, Vector2(rr.size.x, 2.0)), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.22), true)
		draw_rect(Rect2(rr.position + Vector2(rr.size.x - 2.0, 0), Vector2(2.0, rr.size.y)), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.14), true)
		draw_rect(Rect2(rr.position + Vector2(0, 0), Vector2(2.0, rr.size.y)), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.14), true)
	if reversed:
		var bx: = 640.0
		for i in 2:
			var d2: float = -1.0 if i == 0 else 1.0
			var x2: float = bx + d2 * 22.0
			draw_line(Vector2(x2 - d2 * 8.0, 24.0), Vector2(x2 + d2 * 3.0, 31.0), Color(1.0, 0.72, 0.34, 0.75), 2.5)
			draw_line(Vector2(x2 + d2 * 3.0, 31.0), Vector2(x2 - d2 * 8.0, 38.0), Color(1.0, 0.72, 0.34, 0.75), 2.5)
		draw_line(Vector2(bx - 26.0, 31.0), Vector2(bx + 26.0, 31.0), Color(1.0, 0.72, 0.34, 0.35), 2.0)
	if wind_amp != 0.0:
		var strength: float = clamp(abs(wind) / max(1.0, wind_amp), 0.0, 1.0)
		var dirn: float = sign(wind)
		var cx: = 640.0
		for i in 4:
			var k: = float(i) / 3.0
			var x: float = cx + dirn * (18.0 + k * 26.0)
			var a: float = (0.1 + 0.3 * strength) * (1.0 - k * 0.35)
			draw_line(Vector2(x - dirn * 7.0, 26.0), Vector2(x + dirn * 4.0, 33.0), Color(1.0, 0.92, 0.75, a), 2.0)
			draw_line(Vector2(x + dirn * 4.0, 33.0), Vector2(x - dirn * 7.0, 40.0), Color(1.0, 0.92, 0.75, a), 2.0)

func _draw_bg() -> void :
	if bg_name == "desert":
		_bg_desert()
	elif bg_name == "horror":
		_bg_horror()
	else:
		match world:
			0:
				_bg_chasm()
			1:
				_bg_hall()
			_:
				_bg_vault()
	for d in dust:
		draw_circle(d["pos"], d["s"], Color(0.92, 0.88, 0.78, d["a"]))


func _bg_chasm() -> void :
	for i in 30:
		var f: = float(i) / 29.0
		draw_rect(Rect2(0, f * 720.0, 1280, 720.0 / 30.0 + 1.0), 
			Color(0.014, 0.012, 0.016).lerp(Color(0.075, 0.03, 0.018), f * f * f), true)

	for layer in 3:
		var depth: = float(layer)
		var col: = Color(0.062, 0.052, 0.054).lerp(Color(0.02, 0.017, 0.02), depth * 0.5)
		var step: = 250.0 - depth * 40.0
		var x: = -60.0 + depth * 55.0
		var top: = 170.0 + depth * 52.0
		var base_y: = 646.0 - depth * 10.0
		while x < 1320.0:
			var w: = 118.0 - depth * 20.0
			draw_rect(Rect2(x, top, w, base_y - top), col, true)
			draw_circle(Vector2(x + w * 0.5, top), w * 0.5, col)

			draw_line(Vector2(x, base_y - 3.0), Vector2(x + w, base_y - 3.0), 
				Color(1.0, 0.44, 0.12, 0.14 - depth * 0.035), 3.0)
			draw_line(Vector2(x + 2.0, top + 6.0), Vector2(x + 2.0, base_y - 4.0), 
				Color(1.0, 0.4, 0.1, 0.05 - depth * 0.012), 2.0)
			x += step

	var drift: = sin(t * 0.12) * 4.0
	for i in 4:
		var px: = 90.0 + float(i) * 350.0 + drift
		draw_rect(Rect2(px, 210.0, 44.0, 430.0), Color(0.02, 0.018, 0.022, 0.9), true)
		draw_rect(Rect2(px + 40.0, 210.0, 4.0, 430.0), Color(1.0, 0.42, 0.12, 0.1), true)

	var lava_y: = 658.0
	draw_rect(Rect2(0, lava_y, 1280, 720.0 - lava_y), Color(0.72, 0.23, 0.04, 0.97), true)
	for i in 6:
		var k: = float(i) / 5.0
		draw_rect(Rect2(0, lava_y + k * 52.0, 1280, 14.0), 
			Color(1.0, 0.62 + 0.25 * k, 0.16, 0.22 + 0.26 * k), true)
	for i in 4:
		var pts: = PackedVector2Array()
		for j in 41:
			var x2: = float(j) * 32.0
			pts.append(Vector2(x2, lava_y + 8.0 + float(i) * 13.0 + sin(x2 * 0.014 + t * 1.7 + float(i)) * 4.0))
		draw_polyline(pts, Color(1.0, 0.86, 0.42, 0.22 + 0.1 * sin(t * 2.2 + float(i))), 2.0)

	for i in 9:
		var k2: = float(i) / 9.0
		draw_rect(Rect2(0, lava_y - 24.0 - k2 * 190.0, 1280, 22.0), 
			Color(1.0, 0.4, 0.1, 0.042 * (1.0 - k2)), true)

	for i in 40:
		var ex: = fmod(float(i) * 113.0 + 30.0, 1280.0)
		var sp: = 18.0 + fmod(float(i) * 13.0, 34.0)
		var ey: = 720.0 - fmod(float(i) * 71.0 + t * sp, 760.0)
		var al: float = 0.2 + 0.32 * abs(sin(float(i) * 1.9 + t * 0.7))
		draw_circle(Vector2(ex + sin(t * 0.9 + float(i)) * 12.0, ey), 1.8, 
			Color(1.0, 0.68, 0.26, al))

	var near: = 640.0
	if not p.is_empty():
		near = p["pos"].x + PW * 0.5
	for i in 7:
		var cycle: = 3.4 + float(i) * 0.37
		var phase: = fmod(t * (0.9 + float(i) * 0.07) + float(i) * 0.83, 1.0)
		var rx: = near + sin(float(i) * 2.3 + t * 0.3) * 190.0 - 40.0
		var ry: = 60.0 + phase * 560.0
		var sz: = 6.0 + float(i % 3) * 3.0
		var rot: = float(i) * 0.7 + t * 0.6
		var c: = Vector2(rx, ry)
		var q: = PackedVector2Array([
			c + Vector2(cos(rot), sin(rot)) * sz, 
			c + Vector2(cos(rot + 1.9), sin(rot + 1.9)) * sz * 0.85, 
			c + Vector2(cos(rot + 3.4), sin(rot + 3.4)) * sz, 
			c + Vector2(cos(rot + 4.9), sin(rot + 4.9)) * sz * 0.8])
		draw_colored_polygon(q, Color(0.085, 0.078, 0.086, 0.9))
		draw_polyline(PackedVector2Array([q[0], q[1], q[2]]), Color(1.0, 0.48, 0.14, 0.3), 1.5)


func _bg_desert() -> void :

	for i in 34:
		var f: = float(i) / 33.0
		draw_rect(Rect2(0, f * 720.0, 1280, 720.0 / 34.0 + 1.0), 
			Color(0.235, 0.128, 0.062).lerp(Color(0.56, 0.33, 0.14), f * 0.85), true)

	var sx: = 980.0
	var sy: = 300.0 + sin(t * 0.05) * 6.0
	for i in 6:
		var k: = float(i) / 5.0
		draw_circle(Vector2(sx, sy), 70.0 + k * 130.0, Color(1.0, 0.8, 0.42, 0.03 * (1.0 - k)))
	draw_circle(Vector2(sx, sy), 64.0, Color(1.0, 0.93, 0.74, 0.88))

	for layer in 3:
		var depth: = float(layer)
		var base_y: = 470.0 + depth * 78.0
		var amp: = 46.0 - depth * 10.0
		var col: = Color(0.36, 0.205, 0.098).lerp(Color(0.155, 0.088, 0.048), depth * 0.55)
		var pts: = PackedVector2Array()
		var phase: = float(layer) * 2.1
		for j in 65:
			var x: = float(j) * 20.0
			var y: = base_y - sin(x * 0.0042 + phase) * amp - sin(x * 0.011 + phase * 2.0) * amp * 0.3
			pts.append(Vector2(x, y))
		pts.append(Vector2(1280.0, 720.0))
		pts.append(Vector2(0.0, 720.0))
		draw_colored_polygon(pts, col)

		for j in range(1, 64):
			if int(j) % 2 == 0:
				continue
			var a2: Vector2 = pts[j]
			var b2: Vector2 = pts[j + 1]
			draw_line(a2, b2, Color(1.0, 0.86, 0.58, 0.1 - depth * 0.025), 2.0)

	var wpush: = wind * 0.12
	for i in 70:
		var bx: = fmod(float(i) * 191.0 + t * (90.0 + wpush) * (0.6 + fmod(float(i), 7.0) * 0.09), 1340.0) - 30.0
		var by: = 120.0 + fmod(float(i) * 97.0, 560.0)
		var ln: = 16.0 + fmod(float(i) * 7.0, 26.0)
		draw_line(Vector2(bx, by), Vector2(bx + ln, by - 2.0), Color(1.0, 0.9, 0.72, 0.1 + 0.06 * abs(sin(float(i)))), 1.6)

	for i in 5:
		var k2: = float(i) / 5.0
		draw_rect(Rect2(0, 560.0 + k2 * 150.0, 1280, 34.0), Color(1.0, 0.85, 0.6, 0.03 * (1.0 - k2)), true)

func _bg_horror() -> void :

	for i in 26:
		var f: = float(i) / 25.0
		draw_rect(Rect2(0, f * 720.0, 1280, 720.0 / 26.0 + 1.0), 
			Color(0.02, 0.018, 0.024).lerp(Color(0.006, 0.006, 0.01), f), true)

	draw_rect(Rect2(0, 0, 1280, 210), Color(0.008, 0.007, 0.01), true)
	for i in 12:
		var x: = float(i) * 108.0 + fmod(sin(t * 0.07 + float(i)) * 4.0, 20.0)
		draw_rect(Rect2(x, 0, 26.0, 150.0 + fmod(float(i) * 37.0, 60.0)), Color(0.014, 0.013, 0.018), true)

	for i in 7:
		var cx: = 90.0 + float(i) * 180.0 + sin(t * 0.11 + float(i)) * 6.0
		var cl: = 120.0 + fmod(float(i) * 53.0, 90.0)
		draw_line(Vector2(cx, 60.0), Vector2(cx, 60.0 + cl), Color(0.1, 0.09, 0.1, 0.55), 2.0)
		draw_circle(Vector2(cx, 60.0 + cl), 3.2, Color(0.12, 0.11, 0.12, 0.6))

	for i in 4:
		var fy: = 430.0 + float(i) * 62.0
		var off: = fmod(t * (9.0 + float(i) * 4.0), 1400.0)
		for j in 6:
			var fx: = -200.0 + float(j) * 300.0 + off
			draw_set_transform(Vector2(fx, fy), 0.0, Vector2(1.0, 0.22))
			draw_circle(Vector2.ZERO, 210.0 - float(i) * 26.0, Color(0.055, 0.052, 0.07, 0.12))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for i in 3:
		var ex: = 210.0 + float(i) * 430.0
		var ey: = 300.0 + fmod(float(i) * 71.0, 60.0)
		var blink: float = 0.35 + 0.65 * abs(sin(t * 0.4 + float(i) * 2.3))
		draw_circle(Vector2(ex, ey), 3.4, Color(1.0, 0.55, 0.3, 0.3 * blink))
		draw_circle(Vector2(ex + 13.0, ey), 3.4, Color(1.0, 0.55, 0.3, 0.3 * blink))

	for i in 6:
		var k3: = float(i) / 6.0
		draw_rect(Rect2(0, 660.0 + k3 * 60.0, 1280, 14.0), Color(0.55, 0.08, 0.06, 0.05 * (1.0 - k3)), true)

	for i in 8:
		var k4: = float(i) / 8.0
		draw_rect(Rect2(k4 * 150.0, 0, 20.0, 720), Color(0.0, 0.0, 0.0, 0.1 * (1.0 - k4)), true)
		draw_rect(Rect2(1280.0 - k4 * 150.0 - 20.0, 0, 20.0, 720), Color(0.0, 0.0, 0.0, 0.1 * (1.0 - k4)), true)

func _draw_chasm_edges() -> void :
	var keys: = tiles.keys()
	keys.sort()
	for k in keys:
		var tl: Dictionary = tiles[k]
		var a: float = tl["a"]
		if a <= 0.01 or tl["kind"] == "spike":
			continue
		var r: = Rect2(Vector2(k.x * T, k.y * T) + tl["off"], Vector2(T, T))
		var open_below: = not tiles.has(Vector2i(k.x, k.y + 1))

		draw_rect(Rect2(r.position + Vector2(1, 0), Vector2(T - 2, 2.0)), 
			Color(1.0, 0.66, 0.28, a * 0.95), true)
		draw_rect(Rect2(r.position + Vector2(1, -4), Vector2(T - 2, 4.0)), 
			Color(1.0, 0.48, 0.14, a * 0.13), true)

		var cc: = Color(1.0, 0.4, 0.12, a * 0.3)
		draw_line(r.position + Vector2(8, 5), r.position + Vector2(14, 19), cc, 1.4)
		draw_line(r.position + Vector2(14, 19), r.position + Vector2(10, 33), cc, 1.4)
		draw_line(r.position + Vector2(27, 9), r.position + Vector2(32, 25), cc, 1.2)

		if open_below:
			draw_rect(Rect2(r.position + Vector2(1, T - 7), Vector2(T - 2, 7.0)), 
				Color(1.0, 0.42, 0.12, a * 0.26), true)
			draw_rect(Rect2(r.position + Vector2(1, T - 3), Vector2(T - 2, 3.0)), 
				Color(1.0, 0.72, 0.34, a * 0.55), true)


func _bg_hall() -> void :
	for i in 26:
		var f: = float(i) / 25.0
		draw_rect(Rect2(0, f * 720.0, 1280, 32.0), 
			Color(0.028, 0.026, 0.03).lerp(Color(0.13, 0.108, 0.082), f), true)

	for i in 5:
		var cx: = 128.0 + float(i) * 256.0
		var w: = 190.0
		var top: = 150.0
		draw_rect(Rect2(cx - w * 0.5, top, w, 500.0), Color(0.048, 0.043, 0.04, 0.95), true)
		draw_circle(Vector2(cx, top), w * 0.5, Color(0.048, 0.043, 0.04, 0.95))
		draw_arc(Vector2(cx, top), w * 0.5, PI, TAU, 28, Color(0.92, 0.74, 0.42, 0.16), 3.0)
		draw_line(Vector2(cx - w * 0.5, top), Vector2(cx - w * 0.5, 650.0), Color(0.92, 0.74, 0.42, 0.1), 2.0)
		draw_line(Vector2(cx + w * 0.5, top), Vector2(cx + w * 0.5, 650.0), Color(0.92, 0.74, 0.42, 0.1), 2.0)

	draw_rect(Rect2(596.0, 190.0, 88.0, 340.0), Color(1.0, 0.84, 0.52, 0.075), true)
	draw_circle(Vector2(640.0, 190.0), 44.0, Color(1.0, 0.84, 0.52, 0.075))
	draw_arc(Vector2(640.0, 190.0), 44.0, PI, TAU, 24, Color(1.0, 0.9, 0.62, 0.35), 3.0)
	draw_line(Vector2(596.0, 190.0), Vector2(596.0, 530.0), Color(1.0, 0.9, 0.62, 0.3), 3.0)
	draw_line(Vector2(684.0, 190.0), Vector2(684.0, 530.0), Color(1.0, 0.9, 0.62, 0.3), 3.0)
	draw_line(Vector2(596.0, 360.0), Vector2(684.0, 360.0), Color(1.0, 0.9, 0.62, 0.18), 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(596, 190), Vector2(684, 190), Vector2(880, 700), Vector2(400, 700)]), 
		Color(1.0, 0.86, 0.58, 0.055))

	for i in 2:
		var bx: = 214.0 + float(i) * 852.0
		var sway: = sin(t * 0.8 + float(i) * 2.0) * 6.0
		var pts: = PackedVector2Array([
			Vector2(bx, 26.0), Vector2(bx + 124.0, 26.0), Vector2(bx + 124.0 + sway, 300.0), 
			Vector2(bx + 92.0 + sway, 272.0), Vector2(bx + 62.0 + sway, 322.0), 
			Vector2(bx + 30.0 + sway, 276.0), Vector2(bx + sway, 330.0)])
		draw_colored_polygon(pts, Color(0.07, 0.078, 0.115, 0.97))
		draw_line(Vector2(bx + 62.0, 40.0), Vector2(bx + 62.0 + sway * 0.5, 268.0), 
			Color(0.92, 0.74, 0.42, 0.2), 3.0)
		draw_circle(Vector2(bx + 62.0, 118.0), 19.0, Color(0.92, 0.74, 0.42, 0.14))
		draw_arc(Vector2(bx + 62.0, 118.0), 19.0, 0.0, TAU, 22, Color(0.92, 0.74, 0.42, 0.3), 2.0)
		draw_line(Vector2(bx + 62.0, 104.0), Vector2(bx + 62.0, 132.0), Color(0.92, 0.74, 0.42, 0.26), 2.0)

	draw_rect(Rect2(0, 596.0, 1280, 124.0), Color(0.14, 0.11, 0.07, 0.42), true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(430, 600), Vector2(850, 600), Vector2(980, 720), Vector2(300, 720)]), 
		Color(1.0, 0.82, 0.5, 0.045))
	for i in 16:
		var dx: = fmod(float(i) * 97.0 + t * 7.0, 1280.0)
		var dy: = 110.0 + fmod(float(i) * 61.0 + t * 10.0, 470.0)
		draw_circle(Vector2(dx, dy), 1.3, Color(1.0, 0.9, 0.7, 0.2))


func _bg_vault() -> void :
	for i in 26:
		var f: = float(i) / 25.0
		draw_rect(Rect2(0, f * 720.0, 1280, 32.0), 
			Color(0.01, 0.014, 0.02).lerp(Color(0.045, 0.07, 0.09), f), true)

	for i in 8:
		var x: = 40.0 + float(i) * 165.0
		draw_rect(Rect2(x, 0, 26.0, 640.0), Color(0.055, 0.07, 0.082, 0.85), true)
		draw_rect(Rect2(x + 22.0, 0, 4.0, 640.0), Color(0.7, 0.86, 0.92, 0.08), true)

	for i in 7:
		var cx: = 110.0 + float(i) * 175.0
		var sway: = sin(t * 0.5 + float(i) * 1.4) * 6.0
		var y: = 0.0
		while y < 250.0:
			var yy: = y
			draw_circle(Vector2(cx + sway * (y / 250.0), yy), 3.0, Color(0.3, 0.3, 0.28, 0.55))
			draw_circle(Vector2(cx + sway * (y / 250.0), yy), 1.4, Color(0.02, 0.02, 0.02, 0.9))
			y += 15.0

	for i in 6:
		var cxx: = 130.0 + float(i) * 200.0 + sin(t * 0.28 + float(i)) * 20.0
		var cyy: = 190.0 + float(i % 3) * 105.0 + sin(t * 0.45 + float(i) * 1.7) * 12.0
		var sz: = 42.0 + float(i % 2) * 20.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(cxx - sz, cyy), Vector2(cxx, cyy - sz * 0.5), 
			Vector2(cxx + sz, cyy), Vector2(cxx, cyy + sz * 0.5)]), 
			Color(0.07, 0.078, 0.088, 0.97))
		draw_polyline(PackedVector2Array([
			Vector2(cxx - sz, cyy), Vector2(cxx, cyy - sz * 0.5), Vector2(cxx + sz, cyy)]), 
			Color(1.0, 0.86, 0.56, 0.22), 2.0)
		draw_line(Vector2(cxx + sz, cyy), Vector2(cxx, cyy + sz * 0.5), Color(0.0, 0.0, 0.0, 0.4), 2.0)

	draw_rect(Rect2(0, 596.0, 1280, 124.0), Color(0.012, 0.02, 0.028, 0.96), true)
	for i in 14:
		var y2: = 600.0 + float(i) * 8.0
		var a: float = 0.05 + 0.05 * abs(sin(t * 0.8 + float(i) * 0.7))
		draw_rect(Rect2(0, y2, 1280, 2.0), Color(1.0, 0.86, 0.58, a), true)
	for i in 9:
		var rx: = 70.0 + float(i) * 140.0
		var h: = 40.0 + fmod(float(i) * 23.0, 60.0)
		draw_rect(Rect2(rx + sin(t * 0.6 + float(i)) * 6.0, 600.0, 8.0, h), 
			Color(1.0, 0.84, 0.52, 0.05 + 0.04 * abs(sin(t + float(i)))), true)
	var bx: = fmod(t * 34.0, 1600.0) - 220.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(bx, 0), Vector2(bx + 80.0, 0), 
		Vector2(bx + 250.0, 620.0), Vector2(bx - 50.0, 620.0)]), 
		Color(1.0, 0.88, 0.62, 0.03))


func _build_props() -> void :
	props.clear()
	var rng: = RandomNumberGenerator.new()
	rng.seed = 4021 + level_index * 7919
	props.append({"kind": "pipe", "y": 40.0 + rng.randf() * 12.0, "x0": 40.0, "x1": 1240.0})
	var n: = 2 + rng.randi_range(0, 1)
	for i in n:
		var x: = 150.0 + (float(i) + 0.5) * (980.0 / float(n)) + rng.randf_range(-50.0, 50.0)
		props.append({"kind": "lamp", "x": x, "len": rng.randf_range(40.0, 110.0), "ph": rng.randf() * 6.283, "big": i == 0})
	for i in 6:
		props.append({"kind": "seam", "x": 90.0 + float(i) * 200.0 + rng.randf_range(-24.0, 24.0), "a": rng.randf_range(0.03, 0.07)})
	for i in 3:
		props.append({"kind": "plate", "x": rng.randf_range(140.0, 1100.0), "y": rng.randf_range(150.0, 420.0), "w": rng.randf_range(60.0, 140.0), "h": rng.randf_range(40.0, 90.0)})

func _draw_props() -> void :

	for gy in 8:
		for gx in 16:
			var rx: = float(gx) * 80.0
			var ry: = 40.0 + float(gy) * 80.0
			var alt: = (gx + gy) % 2 == 0
			draw_rect(Rect2(rx + 1, ry + 1, 78, 78), Color(0.3, 0.36, 0.55, 0.02 if alt else 0.008), true)
			draw_rect(Rect2(rx, ry + 78, 80, 1), Color(0.0, 0.0, 0.0, 0.1), true)
			draw_rect(Rect2(rx + 78, ry, 1, 80), Color(0.0, 0.0, 0.0, 0.1), true)

	for pr in props:
		if pr["kind"] == "seam":
			draw_line(Vector2(pr["x"], 40.0), Vector2(pr["x"], 680.0), Color(0.5, 0.6, 0.9, pr["a"]), 2.0)

	for pr in props:
		if pr["kind"] == "plate":
			var r: = Rect2(pr["x"], pr["y"], pr["w"], pr["h"])
			draw_rect(r, Color(0.09, 0.11, 0.19, 0.55), true)
			draw_rect(Rect2(r.position, Vector2(r.size.x, 2.0)), Color(0.35, 0.42, 0.62, 0.18), true)
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 2.0), Vector2(r.size.x, 2.0)), Color(0, 0, 0, 0.25), true)
			for i in 3:
				draw_circle(r.position + Vector2(8.0, 8.0 + float(i) * 8.0), 1.6, Color(0.6, 0.7, 0.95, 0.22))

	for pr in props:
		if pr["kind"] == "pipe":
			var y: float = pr["y"]
			draw_rect(Rect2(pr["x0"], y, pr["x1"] - pr["x0"], 12.0), Color(0.13, 0.16, 0.25), true)
			draw_rect(Rect2(pr["x0"], y, pr["x1"] - pr["x0"], 3.0), Color(0.28, 0.34, 0.5, 0.8), true)
			draw_rect(Rect2(pr["x0"], y + 10.0, pr["x1"] - pr["x0"], 3.0), Color(0, 0, 0, 0.35), true)
			var bx: = 120.0
			while bx < 1220.0:
				draw_rect(Rect2(bx, y - 3.0, 8.0, 18.0), Color(0.1, 0.12, 0.19), true)
				bx += 220.0

	for pr in props:
		if pr["kind"] == "lamp":
			var sway: float = sin(t * 0.7 + pr["ph"]) * 5.0
			var top: = Vector2(pr["x"], 52.0)
			var bulb: = Vector2(pr["x"] + sway, 52.0 + pr["len"])
			draw_line(top, bulb, Color(0.22, 0.26, 0.38), 2.0)
			var glow: float = 0.55 + 0.45 * sin(t * 1.6 + pr["ph"])

			var spread: float = 150.0 if pr["big"] else 105.0
			var floor_y: = 690.0
			for j in 5:
				var kk: = float(j) / 4.0
				var sp2: float = spread * (0.35 + 0.65 * kk)
				var cone: = PackedVector2Array([
					bulb + Vector2(-6, 4), bulb + Vector2(6, 4), 
					Vector2(bulb.x + sp2, floor_y), Vector2(bulb.x - sp2, floor_y)])
				draw_colored_polygon(cone, Color(1.0, 0.88, 0.62, 0.012 + 0.006 * glow))
			for i in 6:
				var k: = float(i) / 6.0
				draw_circle(bulb, 6.0 + k * 40.0, Color(1.0, 0.85, 0.55, 0.035 * (1.0 - k) * glow))
			draw_circle(bulb, 5.0, Color(1.0, 0.93, 0.72, 0.95))
			draw_rect(Rect2(bulb + Vector2(-7, -9), Vector2(14, 6)), Color(0.2, 0.24, 0.34), true)

func _draw_tiles() -> void :
	var keys: = tiles.keys()
	keys.sort()
	for k in keys:
		var tl: Dictionary = tiles[k]
		var a: float = tl["a"]
		if a <= 0.01:
			continue
		var base: Vector2 = Vector2(k.x * T, k.y * T) + tl["off"]
		match tl["kind"]:
			"solid", "crumble", "vanish", "bridge", "secret":
				var shakeoff: = Vector2.ZERO
				if tl["st"] > 0.0 and tl["st"] < 0.38:
					shakeoff = Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0))
				var r: = Rect2(base + shakeoff, Vector2(T, T))
				var tint: = 0.0
				if not tiles.has(Vector2i(k.x, k.y + 1)) and tl["off"].y < 1.0:
					draw_rect(Rect2(r.position + Vector2(1, T - 2), Vector2(T - 2, 7)), Color(0, 0, 0, 0.3 * a), true)
				if tl["kind"] == "crumble":
					tint = 0.1
				elif tl["kind"] == "vanish":
					tint = -0.06
				var body: Color = wtile.lerp(wtile2, 0.5 + 0.5 * sin(tl["seed"] + float(k.x) * 0.6))
				body = body.lightened(tint) if tint > 0.0 else body.darkened( - tint)
				body.a = a
				draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(T - 2, T - 2)), body, true)
				if tl["kind"] == "bridge":
					body = Color(0.2, 0.17, 0.15)
					draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(T - 4, T - 4)), Color(0.1, 0.09, 0.08, a), true)
					draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(T - 4, 3)), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, a * 0.75), true)
				var lip: Color = wlip.lerp(wlip2, 0.5 + 0.5 * sin(tl["seed"]))
				lip.a = a * 0.95
				draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(T - 2, 3)), lip, true)
				draw_rect(Rect2(r.position + Vector2(1, T - 4), Vector2(T - 2, 3)), Color(wdark.r, wdark.g, wdark.b, a * 0.6), true)
				if not tiles.has(Vector2i(k.x, k.y + 1)) and tl["off"].y < 1.0:
					draw_rect(Rect2(r.position + Vector2(1, T - 2), Vector2(T - 2, 7)), Color(0, 0, 0, 0.3 * a), true)
				if tl["kind"] == "crumble":
					var cc: = Color(wdark.r, wdark.g, wdark.b, a * (0.55 if tl["st"] > 0.0 else 0.28))
					draw_line(r.position + Vector2(9, 6), r.position + Vector2(16, 18), cc, 1.6)
					draw_line(r.position + Vector2(16, 18), r.position + Vector2(12, 34), cc, 1.6)
					draw_line(r.position + Vector2(24, 8), r.position + Vector2(30, 22), cc, 1.4)
				elif tl["kind"] == "vanish":
					var vc: = Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, a * 0.18)
					draw_line(r.position + Vector2(8, 8), r.position + Vector2(32, 32), vc, 1.2)
					draw_line(r.position + Vector2(32, 8), r.position + Vector2(8, 32), vc, 1.2)
			"gate":
				var gr: = Rect2(base, Vector2(T, T))
				var bstyle: String = String(tl.get("gstyle", "bars"))
				if bstyle == "bridge":
					draw_rect(Rect2(gr.position + Vector2(0, 8), Vector2(T, 18)), Color(0.24, 0.2, 0.15, a), true)
					draw_rect(Rect2(gr.position + Vector2(1, 8), Vector2(T - 2, 3)), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.8 * a), true)
					draw_rect(Rect2(gr.position + Vector2(1, 23), Vector2(T - 2, 2)), Color(0, 0, 0, 0.35 * a), true)
				else:
					draw_rect(gr, Color(0.06, 0.07, 0.11, 0.9 * a), true)
					for i in 3:
						var bx: float = gr.position.x + 7.0 + float(i) * 12.0
						draw_rect(Rect2(bx, gr.position.y + 2, 5, T - 4), Color(0.5, 0.42, 0.27, a), true)
						draw_rect(Rect2(bx, gr.position.y + 2, 5, 5), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, a), true)
			"spike":
				if gdir < 0.0:
					draw_set_transform(base + Vector2(0, T), 0.0, Vector2(1.0, -1.0))
					_draw_spike_cell(Vector2.ZERO, 1.0)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					_draw_spike_cell(base, 1.0)

func _draw_spike_cell(base: Vector2, up: float) -> void :
	var cols: = 3
	var cw: = T / float(cols)
	for i in cols:
		var x0: float = base.x + float(i) * cw
		var pts: = PackedVector2Array([
			Vector2(x0 + 1.0, base.y + T), 
			Vector2(x0 + cw * 0.5, base.y + 4.0), 
			Vector2(x0 + cw - 1.0, base.y + T), 
		])
		draw_colored_polygon(pts, C_SPIKE)
		var pts2: = PackedVector2Array([
			Vector2(x0 + cw * 0.5, base.y + 4.0), 
			Vector2(x0 + cw * 0.42, base.y + T), 
			Vector2(x0 + cw * 0.5, base.y + T), 
		])
		draw_colored_polygon(pts2, C_SPIKE2)
	draw_rect(Rect2(base.x, base.y + T - 4.0, T, 4.0), Color(wdark.r, wdark.g, wdark.b, 0.9), true)

func _draw_puzzles() -> void :
	for pz in puzzles:
		var r: Rect2 = pz["rect"]
		if pz["kind"] == "plate":
			var press: float = float(pz["press"])
			var up: float = (1.0 - press) * 4.0
			var pad: = Rect2(r.position + Vector2(0, 6.0 + up), Vector2(r.size.x, r.size.y - 6.0))
			rr(pad, 6.0, Color(0.14, 0.15, 0.21))
			var rim: Color = Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.85 if press > 0.5 else 0.4)
			draw_rect(Rect2(pad.position + Vector2(3, 1), Vector2(pad.size.x - 6, 3)), rim, true)
			if press > 0.02:
				draw_circle(pad.position + pad.size * 0.5, 8.0 * press, Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.25 * press))
		else:
			var pull: float = float(pz["pull"])
			var top: Vector2 = Vector2(r.position.x + r.size.x * 0.5, max(0.0, r.position.y - 150.0))
			var hand: Vector2 = Vector2(top.x, r.position.y + r.size.y * 0.86 + pull * 12.0)
			var rope_col: = Color(0.78, 0.7, 0.52, 0.95)
			draw_line(top, hand, rope_col, 3.0)
			var wob: float = sin(t * 3.0) * 2.0 * (1.0 - pull)
			draw_line(top + Vector2(wob, 0), hand + Vector2( - wob, 0), Color(0.55, 0.48, 0.35, 0.7), 1.4)
			var hc: Color = Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.95 if pull > 0.5 else 0.65)
			if pull > 0.05:
				draw_circle(hand, 16.0 * pull, Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.18 * pull))
			rr(Rect2(hand - Vector2(10, 5), Vector2(20, 10)), 5.0, hc)
			draw_line(hand + Vector2(-6, 0), hand + Vector2(6, 0), Color(0.12, 0.1, 0.06, 0.9), 2.0)
			draw_circle(top, 4.0, Color(0.9, 0.85, 0.7, 0.9))

func _draw_traps_back() -> void :
	for tr in traps:
		if tr["type"] == "fake_door" and tr["state"] == "idle":
			var rc3: Rect2 = tr["rect"]
			var c3: Vector2 = rc3.position * T + rc3.size * T * 0.5
			var r3: = Rect2(rc3.position * T, rc3.size * T)
			for i in 4:
				var k3: = float(i) / 4.0
				draw_circle(c3 + Vector2(0, -4), 24.0 * (1.0 + k3), Color(C_MINT.r, C_MINT.g, C_MINT.b, 0.03 * (1.0 - k3)))
			rr(Rect2(r3.position - Vector2(3, 3), r3.size + Vector2(6, 6)), 12.0, Color(0.09, 0.35, 0.3))
			draw_rect(Rect2(r3.position, r3.size), Color(0.03, 0.08, 0.09), true)
			for i in 6:
				var f3: = float(i) / 6.0
				draw_rect(Rect2(r3.position + Vector2(4, 4 + f3 * (r3.size.y - 8.0)), Vector2(r3.size.x - 8.0, (r3.size.y - 8.0) / 6.0 + 1.0)), Color(C_MINT.r, C_MINT.g, C_MINT.b, 0.22), true)
			draw_arc(c3 + Vector2(0, - r3.size.y * 0.5 + r3.size.x * 0.5), r3.size.x * 0.5 - 2.0, PI, TAU, 20, Color(C_MINT.r, C_MINT.g, C_MINT.b, 0.9), 3.0)
			draw_line(r3.position + Vector2(3, r3.size.y * 0.5 - r3.size.x * 0.5), r3.position + Vector2(3, r3.size.y - 3), Color(C_MINT.r, C_MINT.g, C_MINT.b, 0.9), 3.0)
			draw_line(r3.end - Vector2(3, r3.size.y * 0.5 - r3.size.x * 0.5), r3.end - Vector2(3, 3), Color(C_MINT.r, C_MINT.g, C_MINT.b, 0.9), 3.0)
		if tr["type"] == "crush":
			var rect: Rect2 = tr["rect"]
			var y: float = tr.get("y_now", rect.position.y * T)
			var r: = Rect2(rect.position.x * T, y, rect.size.x * T, rect.size.y * T)
			if tr["state"] == "warn":
				var a: = 0.35 + 0.3 * sin(t * 30.0)
				draw_rect(Rect2(r.position.x, r.end.y, r.size.x, 4.0), Color(C_RED.r, C_RED.g, C_RED.b, a), true)
			draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), Color(0.118, 0.133, 0.196), true)
			draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(r.size.x - 4.0, 5.0)), Color(0.29, 0.32, 0.45), true)
			var step: = 18.0
			var xx: = r.position.x + 4.0
			while xx < r.end.x - 4.0:
				draw_line(Vector2(xx, r.end.y - 3.0), Vector2(xx + 12.0, r.position.y + 3.0), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.16), 3.0)
				xx += step
			draw_rect(Rect2(r.position.x + 2.0, r.end.y - 6.0, r.size.x - 4.0, 4.0), Color(wdark.r, wdark.g, wdark.b, 0.8), true)

func _draw_traps_front() -> void :
	for tr in traps:
		match tr["type"]:
			"spike_up":
				for hz in tr["hz"]:
					_draw_spike_band(hz, false)
				if tr["state"] == "warn":
					var rc: Rect2 = tr["rect"]
					var pulse: float = 0.45 + 0.55 * sin(t * 34.0)
					var x0: float = rc.position.x * T
					var w: float = rc.size.x * T
					draw_rect(Rect2(x0 + 2.0, (rc.position.y + 1.0) * T - 3.0, w - 4.0, 3.0), Color(1.0, 0.55, 0.4, pulse), true)
					var nx: = int(max(1.0, round(w / 20.0)))
					for i in nx:
						var bx: float = x0 + (float(i) + 0.5) * (w / float(nx))
						draw_colored_polygon(PackedVector2Array([
							Vector2(bx - 5.0, (rc.position.y + 1.0) * T), 
							Vector2(bx + 5.0, (rc.position.y + 1.0) * T), 
							Vector2(bx, (rc.position.y + 1.0) * T - 9.0 - 3.0 * pulse)]), Color(1.0, 0.62, 0.5, 0.85))
			"spike_down":
				var rc2: Rect2 = tr["rect"]
				if tr["hz"].size() > 0:
					for hz in tr["hz"]:
						_draw_spike_band(hz, true)
				else:
					var tr2: = Vector2(randf_range(-1.5, 1.5), 0.0) if tr["state"] == "warn" else Vector2.ZERO
					_draw_spike_band(Rect2(rc2.position * T + tr2, rc2.size * T), true)
			"plate":
				var prc: Rect2 = tr["rect"]
				var pad: = Rect2(prc.position * T + Vector2(3, T - 9), Vector2(prc.size.x * T - 6, 7))
				var lit: float = clamp(float(tr["timer"]) / 0.4, 0.0, 1.0)
				draw_rect(Rect2(pad.position + Vector2(0, 3), pad.size), Color(0, 0, 0, 0.45), true)
				draw_rect(pad, Color(0.16, 0.14, 0.12).lerp(Color(0.85, 0.62, 0.26), lit), true)
				draw_rect(Rect2(pad.position, Vector2(pad.size.x, 2.0)), Color(C_GOLD.r, C_GOLD.g, C_GOLD.b, 0.55 + 0.45 * lit), true)
				for i in 3:
					var gx: float = pad.position.x + pad.size.x * (float(i) + 0.5) / 3.0
					draw_circle(Vector2(gx, pad.position.y - 3.0), 2.0, Color(1.0, 0.8, 0.4, 0.25 + 0.6 * lit))
			"dog":
				if tr["fired"]:
					var dp: Vector2 = tr["dpos"]
					draw_set_transform(Vector2(dp.x + DOG_W * 0.5, dp.y + DOG_H + 2.0), 0.0, Vector2(1.0, 0.18))
					draw_circle(Vector2.ZERO, DOG_W * 0.42, Color(0.0, 0.0, 0.0, 0.45))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					var tex: Texture2D = _dog_tex(int(float(tr["leg"]) * 0.55) % 6)
					if tex:
						draw_texture_rect(tex, Rect2(dp.x, dp.y - 4.0, DOG_W, 64.0), false, Color(1.0, 1.0, 1.0, 1.0))
			"fake_door":
				for hz in tr["hz"]:
					_draw_spike_band(hz, false)
			"saw":
				var pos: Vector2 = tr["pos"]
				var r: float = tr["r"]
				draw_circle(pos, r + 3.0, Color(0.05, 0.06, 0.1, 0.55))
				var pts: = PackedVector2Array()
				var n: = 12
				for i in n * 2:
					var ang: float = float(i) / float(n * 2) * TAU + tr["rot"]
					var rad: float = r if i % 2 == 0 else r * 0.72
					pts.append(pos + Vector2(cos(ang), sin(ang)) * rad)
				draw_colored_polygon(pts, Color(0.62, 0.66, 0.78))
				draw_circle(pos, r * 0.55, Color(0.16, 0.18, 0.26))
				draw_circle(pos, r * 0.22, C_GOLD)
				draw_arc(pos, r * 0.55, 0.0, TAU, 24, Color(0.3, 0.34, 0.45), 2.0)
			"arrow":
				pass

func _draw_spike_band(r: Rect2, pointing_down: bool) -> void :
	var n: = int(max(1.0, round(r.size.x / 14.0)))
	var step: float = r.size.x / float(n)
	for i in n:
		var x0: float = r.position.x + float(i) * step
		var pts: PackedVector2Array
		if pointing_down:
			pts = PackedVector2Array([
				Vector2(x0 + 1.0, r.position.y), 
				Vector2(x0 + step - 1.0, r.position.y), 
				Vector2(x0 + step * 0.5, r.end.y), 
			])
		else:
			pts = PackedVector2Array([
				Vector2(x0 + 1.0, r.end.y), 
				Vector2(x0 + step - 1.0, r.end.y), 
				Vector2(x0 + step * 0.5, r.position.y), 
			])
		draw_colored_polygon(pts, C_SPIKE)
	draw_rect(Rect2(r.position.x, r.position.y if pointing_down else r.end.y - 3.0, r.size.x, 3.0), Color(C_SPIKE2.r, C_SPIKE2.g, C_SPIKE2.b, 0.5), true)

func _draw_door() -> void :
	if not reveal_on:
		return
	var a: = door_alpha
	if a <= 0.01:
		return
	var c: Vector2 = door.position + door.size * 0.5
	var sz: Vector2 = door.size * door_scale
	var r: = Rect2(c - sz * 0.5, sz)

	for i in 5:
		var k: = float(i) / 5.0
		draw_circle(c + Vector2(0, -4), sz.x * (1.2 + k * 1.9), Color(door_tint.r, door_tint.g, door_tint.b, 0.055 * (1.0 - k) * a))

	var fr: = Rect2(r.position - Vector2(3, 3), r.size + Vector2(6, 6))
	rr(fr, 12.0, Color(0.09, 0.35, 0.3, a))
	draw_rect(Rect2(r.position, r.size), Color(0.03, 0.08, 0.09, a), true)

	var pulse: float = 0.55 + 0.45 * sin(t * 2.4)
	for i in 6:
		var f: = float(i) / 6.0
		draw_rect(Rect2(r.position + Vector2(4, 4 + f * (r.size.y - 8.0)), Vector2(r.size.x - 8.0, (r.size.y - 8.0) / 6.0 + 1.0)), 
			Color(door_tint.r, door_tint.g, door_tint.b, (0.18 + 0.22 * pulse) * (1.0 - f * 0.5) * a), true)

	for i in 7:
		var k: float = fmod(t * 0.55 + float(i) * 0.143, 1.0)
		var px: float = r.position.x + 8.0 + fmod(float(i) * 47.0, r.size.x - 16.0)
		var py: float = r.end.y - 6.0 - k * (r.size.y - 12.0)
		draw_circle(Vector2(px, py), 1.6 + (1.0 - k) * 1.4, Color(door_tint.r, door_tint.g, door_tint.b, (1.0 - k) * 0.55 * a))

	draw_arc(c + Vector2(0, - sz.y * 0.5 + sz.x * 0.5), sz.x * 0.5 - 2.0, PI, TAU, 20, Color(door_tint.r, door_tint.g, door_tint.b, 0.9 * a), 3.0)
	draw_line(r.position + Vector2(3, sz.y * 0.5 - sz.x * 0.5), r.position + Vector2(3, r.size.y - 3), Color(door_tint.r, door_tint.g, door_tint.b, 0.9 * a), 3.0)
	draw_line(r.end - Vector2(3, sz.y * 0.5 - sz.x * 0.5), r.end - Vector2(3, 3), Color(door_tint.r, door_tint.g, door_tint.b, 0.9 * a), 3.0)

func _draw_arrows() -> void :
	for a in arrows:
		var pos: Vector2 = a["pos"]
		var dir: Vector2 = a["vel"].normalized()
		var tip: Vector2 = pos + dir * 16.0
		var back: Vector2 = pos - dir * 14.0
		var side: Vector2 = Vector2( - dir.y, dir.x) * 5.0
		draw_line(back, tip, Color(0.95, 0.85, 0.7), 3.0)
		draw_colored_polygon(PackedVector2Array([tip, pos + side, pos - side]), Color(1.0, 0.75, 0.45))
		draw_line(back - dir * 3.0, back, C_RED, 3.0)

var gdir: = 1.0
var wind: = 0.0
var wind_amp: = 0.0
var wind_t: = 0.0
var hides: Array = []
var reversed: = false
var bg_name: = ""
var twin: = false
var door_tint: = Color(0.55, 0.92, 0.82)
var q: Dictionary = {}
var door2: = Rect2()
var p_in_door: = false
var q_in_door: = false
var death_cause: = ""
var char_tex: = {}
var saw_t: = 0.0
var foot_i: = 0
var lose_t: = 0.0
var last_anim_idx: = -1
var char_colour: = "amber"

func set_colour(c: String) -> void :
	char_colour = c
	char_tex.clear()
	queue_redraw()

func char_texture(frame: String) -> Texture2D:
	return _char(frame)

const ANIM_FPS: = {"idle": 7.0, "run": 15.0, "jump_up": 1.0, "jump_fall": 1.0, "land": 1.0}
const ANIM_LEN: = {"idle": 3, "run": 6, "jump_up": 1, "jump_fall": 1, "land": 1}

func _step_anim(dt: float) -> void :
	var want: = "idle"
	if not p["ground"]:
		want = "jump_up" if p["vel"].y < 0.0 else "jump_fall"
	elif float(p.get("land_t", 0.0)) > 0.0:
		want = "land"
	elif abs(p["vel"].x) > 20.0:
		want = "run"
	if want != String(p.get("anim_name", "")):
		p["anim_name"] = want
		p["anim_t"] = 0.0
	var at: float = float(p.get("anim_t", 0.0)) + dt
	var fps: float = ANIM_FPS[want]
	var n: int = ANIM_LEN[want]
	p["anim_t"] = at
	var idx: = int(at * fps) % n
	p["anim_frame"] = idx
	if want == "run":
		if idx != last_anim_idx and (idx == 0 or idx == 3):
			foot_i = 1 - foot_i
			_sfx("foot_a" if foot_i == 0 else "foot_b", -7.0)
	last_anim_idx = idx

func _char(name: String) -> Texture2D:
	var key: = "%s_%s" % [char_colour, name]
	if char_tex.has(key):
		return char_tex[key]
	var path: = "res://img/char/%s/char_%s.png" % [char_colour, name]
	var t: Texture2D = load(path)
	char_tex[key] = t
	return t

func _draw_player() -> void :
	var trail: Array = p.get("trail", [])
	for i in trail.size():
		var tr: Dictionary = trail[i]
		var al: float = clamp(tr["life"] / 0.22, 0.0, 1.0) * 0.22
		var tp: Vector2 = tr["pos"] + Vector2(PW, PH) * 0.5
		draw_circle(tp, 11.0 * al * 2.0, Color(C_CREAM.r, C_CREAM.g, C_CREAM.b, al))

	var hc: Vector2 = p["pos"] + Vector2(PW, PH) * 0.5
	for i in 4:
		var k: = float(i) / 4.0
		draw_circle(hc, 18.0 + k * 26.0, Color(1.0, 0.9, 0.7, 0.035 * (1.0 - k)))

	if gdir > 0.0:
		var air: float = clamp((680.0 - (p["pos"].y + PH)) / 120.0, 0.0, 1.0)
		draw_set_transform(p["pos"] + Vector2(PW * 0.5, PH + 3.0), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, 13.0 * (1.0 - air * 0.35), Color(0.0, 0.0, 0.0, 0.28 * (1.0 - air * 0.5)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


	var frame: = "%s_%d" % [p.get("anim_name", "idle"), int(p.get("anim_frame", 0))]
	var ctex: Texture2D = _char(frame)
	if ctex:
		var dh: = 70.0
		var dw: = 60.0
		var feet: Vector2 = p["pos"] + Vector2(PW * 0.5, PH)
		draw_set_transform(feet, 0.0, Vector2(p["sx"] * float(p["face"]), p["sy"] * gdir))
		draw_texture_rect(ctex, Rect2( - dw * 0.5, - dh, dw, dh), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_particles() -> void :
	for pa in parts:
		var a: float = clamp(pa["life"] / pa["max"], 0.0, 1.0)
		match pa["kind"]:
			"dot":
				draw_circle(pa["pos"], pa["s"] * (0.6 + a * 0.7), Color(pa["col"].r, pa["col"].g, pa["col"].b, pa["col"].a * a))
			"shard":
				draw_set_transform(pa["pos"], pa["rot"], Vector2.ONE)
				draw_rect(Rect2(Vector2( - pa["s"] * 0.5, - pa["s"] * 0.5), Vector2(pa["s"], pa["s"] * 0.6)), Color(pa["col"].r, pa["col"].g, pa["col"].b, a))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"ring":
				var k: float = 1.0 - a
				draw_arc(pa["pos"], 8.0 + k * 46.0, 0.0, TAU, 28, Color(pa["col"].r, pa["col"].g, pa["col"].b, a * 0.8), 3.0)
			"text":
				draw_string(f_x, pa["pos"] + Vector2(-120.0, 0), pa["txt"], HORIZONTAL_ALIGNMENT_CENTER, 240.0, int(pa["s"]), Color(pa["col"].r, pa["col"].g, pa["col"].b, a))

func rr(rect: Rect2, rad: float, col: Color) -> void :
	var rr2: float = min(rad, min(rect.size.x, rect.size.y) * 0.5)
	var pts: = PackedVector2Array()
	var steps: = 10
	var corners: = [
		[Vector2(rect.position.x + rr2, rect.position.y + rr2), PI, PI * 1.5], 
		[Vector2(rect.end.x - rr2, rect.position.y + rr2), PI * 1.5, TAU], 
		[Vector2(rect.end.x - rr2, rect.end.y - rr2), 0.0, PI * 0.5], 
		[Vector2(rect.position.x + rr2, rect.end.y - rr2), PI * 0.5, PI], 
	]
	for c in corners:
		var ctr: Vector2 = c[0]
		for i in range(steps + 1):
			var a: float = lerp(c[1], c[2], float(i) / float(steps))
			pts.append(ctr + Vector2(cos(a), sin(a)) * rr2)
	draw_colored_polygon(pts, col)


var dog_tex: = {}

func _dog_tex(i: int) -> Texture2D:
	if dog_tex.has(i):
		return dog_tex[i]
	var tx: Texture2D = load("res://img/dog/dog_%d.png" % i)
	dog_tex[i] = tx
	return tx

func bridge_up(idx: int) -> bool:
	var n: = 0
	for tr in traps:
		if tr["type"] == "plate":
			if n == idx:
				return float(tr["timer"]) > 0.0
			n += 1
	return false

func dog_x() -> float:
	for tr in traps:
		if tr["type"] == "dog" and tr["fired"]:
			return float((tr["dpos"] as Vector2).x)
	return -1.0

func band_ahead(dx_tiles: float, back: float = 0.7) -> bool:
	var probe: = Rect2(p["pos"] + Vector2((dx_tiles - back) * T, -12.0), Vector2((back + 1.0) * T + PW, PH + 24.0))
	for tr in traps:
		var ty: = String(tr["type"])
		if ty == "spike_up" or ty == "fake_door":
			var rc: Rect2 = tr["rect"]
			if Rect2(rc.position * T, rc.size * T).intersects(probe):
				return true
	return false

func trap_ahead(dx_tiles: float) -> bool:
	var probe: = Rect2(p["pos"] + Vector2(dx_tiles * T, -8.0), Vector2(PW + 26.0, PH + 16.0))
	for tr in traps:
		for hz in tr["hz"]:
			if (hz as Rect2).intersects(probe):
				return true
	return false

func gap_ahead_any(dx_tiles: float) -> bool:
	if not floor_ahead(dx_tiles):
		return true
	if twin and not q.is_empty():
		var saved: Dictionary = p
		p = q
		var r: bool = not floor_ahead( - dx_tiles)
		p = saved
		return r
	return false

func hazard_ahead_any(dx_tiles: float) -> bool:
	if hazard_ahead(dx_tiles):
		return true
	if twin and not q.is_empty():
		var saved: Dictionary = p
		p = q
		var r: bool = hazard_ahead( - dx_tiles)
		p = saved
		return r
	return false

func hazard_ahead(dx_tiles: float) -> bool:
	var cx: float = p["pos"].x + PW * 0.5
	var row: int = int(floor((p["pos"].y + PH + 6.0) / T)) if gdir > 0.0 else int(floor((p["pos"].y + 4.0) / T))
	var k: = Vector2i(int(floor((cx + dx_tiles * T) / T)), row)
	if tiles.has(k) and String(tiles[k]["kind"]) == "spike":
		return true
	return false

func floor_ahead(dx_tiles: float) -> bool:
	var fx: float = p["pos"].x + PW * 0.5 + dx_tiles * T
	var fy: float = (p["pos"].y + PH + 6.0) if gdir > 0.0 else (p["pos"].y - 6.0)
	var k: = Vector2i(int(floor(fx / T)), int(floor(fy / T)))
	return tiles.has(k) and tiles[k]["solid"]

func _sfx(name: String, db: float = -1.0) -> void :
	var n: Node = get_parent()
	while n != null and not n.has_method("play_sfx"):
		n = n.get_parent()
	if n:
		n.play_sfx(name, db)
