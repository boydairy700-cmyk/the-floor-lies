extends RefCounted
# Level data for الأرض تكذب (The Floor Lies).
# Tile space: 32 x 18 tiles of 40 px = 1280 x 720.
# Every rect is in tiles: Rect2(x, y, w, h). Row 0 is the ceiling, row 17 the floor.

static func frame() -> Array:
	return [
		Rect2(0, 0, 32, 1),
		Rect2(0, 0, 1, 18),
		Rect2(31, 0, 1, 18),
	]

static func all() -> Array:
	var out: Array = []

	# ---------------------------------------------------------------- 1
	out.append({
		"name": "البداية",
		"name_en": "The Start",
		"taunt": "أرض عادية. ماذا يمكن أن يحدث؟",
		"taunt_en": "A normal floor. What could go wrong?",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 12, 1), Rect2(14, 17, 18, 1)],
		"crumble": [Rect2(21, 17, 1, 1)],
		"vanish": [],
		"spikes": [],
		"traps": [],
	})

	# ---------------------------------------------------------------- 2
	out.append({
		"name": "الفجوة",
		"name_en": "The Gap",
		"taunt": "الفجوة بسيطة. القفزة بسيطة.",
		"taunt_en": "The gap is simple. The jump is simple.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 10, 1), Rect2(13, 17, 19, 1)],
		"crumble": [Rect2(12, 17, 1, 1)],
		"vanish": [Rect2(18, 17, 3, 1)],
		"spikes": [],
		"traps": [],
	})

	# ---------------------------------------------------------------- 3
	out.append({
		"name": "الباب الهارب",
		"name_en": "Running Door",
		"taunt": "الباب ما يحب الزحمة.",
		"taunt_en": "The door doesn't like crowds.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(22, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 32, 1)],
		"crumble": [],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "door_run", "offset": Vector2(5, 0), "trigger_x": 13.0, "speed": 900.0},
		],
	})

	# ---------------------------------------------------------------- 4
	out.append({
		"name": "تحت الأرض",
		"name_en": "Underground",
		"taunt": "الأرض هادئة اليوم.",
		"taunt_en": "The floor is quiet today.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 32, 1)],
		"crumble": [Rect2(19, 17, 1, 1)],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "spike_up", "rect": Rect2(12, 16, 3, 1), "trigger_x": 9.0, "warn": 0.5, "hold": 1.5},
			{"type": "spike_up", "rect": Rect2(23, 16, 2, 1), "trigger_x": 20.0, "warn": 0.45, "hold": 1.6},
		],
	})

	# ---------------------------------------------------------------- 5
	out.append({
		"name": "السقف",
		"name_en": "The Ceiling",
		"taunt": "انظر فوق قبل ما تنظر قدام.",
		"taunt_en": "Look up before you look ahead.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 20, 1), Rect2(23, 17, 9, 1)],
		"crumble": [Rect2(9, 17, 1, 1)],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "spike_down", "rect": Rect2(12, 1, 3, 1), "trigger_x": 8.0, "warn": 0.45, "fall_to": 16.2, "hold": 1.1},
			{"type": "spike_down", "rect": Rect2(26, 1, 2, 1), "trigger_x": 22.0, "warn": 0.4, "fall_to": 16.0, "hold": 1.2},
		],
	})

	# ---------------------------------------------------------------- 6
	out.append({
		"name": "المطرقة",
		"name_en": "The Hammer",
		"taunt": "لا تستعجل.",
		"taunt_en": "Don't rush.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 32, 1)],
		"crumble": [Rect2(20, 17, 2, 1)],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "crush", "rect": Rect2(13, 3, 3, 2), "trigger_x": 11.0, "warn": 0.4, "drop_to": 16.6, "hold": 0.9},
			{"type": "crush", "rect": Rect2(25, 3, 2, 2), "trigger_x": 23.0, "warn": 0.35, "drop_to": 16.6, "hold": 0.9},
		],
	})

	# ---------------------------------------------------------------- 7
	out.append({
		"name": "المنشار",
		"name_en": "The Saw",
		"taunt": "شي يتحرك تحت.",
		"taunt_en": "Something moves down there.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 32, 1)],
		"crumble": [Rect2(17, 17, 2, 1)],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "saw", "from": Vector2(11, 16.55), "to": Vector2(25, 16.55), "speed": 240.0, "r": 31.0},
		],
	})

	# ---------------------------------------------------------------- 8
	out.append({
		"name": "بابين",
		"name_en": "Two Doors",
		"taunt": "بابين. واحد بس صادق.",
		"taunt_en": "Two doors. Only one is honest.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 32, 1)],
		"crumble": [],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "fake_door", "rect": Rect2(17, 15, 1, 2), "trigger_x": 14.0, "warn": 0.0},
			{"type": "spike_up", "rect": Rect2(26, 16, 2, 1), "trigger_x": 23.5, "warn": 0.5, "hold": 1.6},
		],
	})

	# ---------------------------------------------------------------- 9
	out.append({
		"name": "الأسهم",
		"name_en": "Arrows",
		"taunt": "الجدار ما يحبك.",
		"taunt_en": "The wall doesn't like you.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 11, 1), Rect2(15, 17, 17, 1)],
		"crumble": [Rect2(11, 17, 4, 1)],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "arrow", "from": Vector2(30.0, 16.35), "dir": Vector2(-1, 0), "speed": 430.0,
				"interval": 1.35, "trigger_x": 6.0, "first": 0.8},
		],
	})

	# ---------------------------------------------------------------- 10
	out.append({
		"name": "الأرض تتحرك",
		"name_en": "Floor Moves",
		"taunt": "كل شي مؤقت.",
		"taunt_en": "Everything is temporary.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 10, 1), Rect2(15, 17, 17, 1)],
		"crumble": [],
		"vanish": [Rect2(18, 17, 3, 1)],
		"spikes": [],
		"traps": [
			{"type": "slide", "rect": Rect2(10, 17, 5, 1), "dx": -5.0, "trigger_x": 9.0, "dur": 0.45},
		],
	})

	# ---------------------------------------------------------------- 11
	out.append({
		"name": "الغرفة الصغيرة",
		"name_en": "Small Room",
		"taunt": "لا مساحة. لا وقت.",
		"taunt_en": "No room. No time.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [Rect2(0, 17, 32, 1)],
		"crumble": [],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "crush", "rect": Rect2(8, 2, 4, 2), "trigger_x": 5.0, "warn": 0.4, "drop_to": 16.6, "hold": 1.0},
			{"type": "spike_up", "rect": Rect2(15, 16, 4, 1), "trigger_x": 12.0, "warn": 0.5, "hold": 1.4},
			{"type": "door_swap", "to": Vector2(6, 15), "trigger_near": 4.0},
		],
	})

	# ---------------------------------------------------------------- 12
	out.append({
		"name": "الحقيقة",
		"name_en": "The Truth",
		"taunt": "آخر كذبة.",
		"taunt_en": "The last lie.",
		"spawn": Vector2i(2, 16),
		"door": Rect2(27, 15, 1, 2),
		"solid": frame() + [
			Rect2(0, 17, 10, 1), Rect2(13, 17, 19, 1),
			Rect2(11, 8, 8, 1),
		],
		"crumble": [
			Rect2(10, 17, 3, 1),
			Rect2(19, 15, 1, 1), Rect2(20, 13, 1, 1), Rect2(21, 11, 1, 1), Rect2(22, 9, 1, 1),
		],
		"vanish": [],
		"spikes": [],
		"traps": [
			{"type": "spike_up", "rect": Rect2(15, 16, 3, 1), "trigger_x": 13.5, "warn": 0.5, "hold": 1.5},
			{"type": "door_swap", "to": Vector2(14, 6), "trigger_near": 4.0},
		],
	})
	return out
