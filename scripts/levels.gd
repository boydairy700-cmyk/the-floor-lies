extends RefCounted




static func frame() -> Array:
	return [
		Rect2(0, 0, 32, 1), 
		Rect2(0, 0, 1, 18), 
		Rect2(31, 0, 1, 18), 
	]

static func all() -> Array:
	var out: Array = []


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


	out.append({
		"name": "سنّان", 
		"name_en": "Two Teeth", 
		"taunt": "اثنان أسنان. واحد يكفي.", 
		"taunt_en": "Two teeth. One is enough.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [Rect2(12, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "spike_up", "rect": Rect2(8, 16, 2, 1), "trigger_x": 6.0, "warn": 0.45, "hold": 1.3}, 
			{"type": "spike_up", "rect": Rect2(20, 16, 2, 1), "trigger_x": 18.0, "warn": 0.45, "hold": 1.3}, 
		], 
	})


	out.append({
		"name": "الطويلة", 
		"name_en": "The Long Way", 
		"taunt": "خذ نفسك.", 
		"taunt_en": "Take your time.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 9, 1), Rect2(12, 17, 20, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "saw", "from": Vector2(10, 16.55), "to": Vector2(24, 16.55), "speed": 210.0, "r": 31.0}, 
		], 
	})


	out.append({
		"name": "فوق وتحت", 
		"name_en": "Above and Below", 
		"taunt": "الأرض والسقف اتفقوا عليك.", 
		"taunt_en": "The floor and the ceiling agreed on you.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [Rect2(24, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "spike_down", "rect": Rect2(10, 1, 3, 1), "trigger_x": 8.0, "warn": 0.45, "fall_to": 16.2, "hold": 1.1}, 
			{"type": "spike_up", "rect": Rect2(18, 16, 2, 1), "trigger_x": 16.0, "warn": 0.45, "hold": 1.3}, 
		], 
	})


	out.append({
		"name": "مطرقتان", 
		"name_en": "Two Hammers", 
		"taunt": "لا توقف في النص.", 
		"taunt_en": "Don't stop in the middle.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], 
		"vanish": [Rect2(16, 17, 3, 1)], 
		"spikes": [], 
		"traps": [
			{"type": "crush", "rect": Rect2(12, 3, 2, 2), "trigger_x": 10.0, "warn": 0.35, "drop_to": 16.6, "hold": 0.85}, 
			{"type": "crush", "rect": Rect2(22, 3, 2, 2), "trigger_x": 20.0, "warn": 0.35, "drop_to": 16.6, "hold": 0.85}, 
		], 
	})


	out.append({
		"name": "الهرب", 
		"name_en": "The Run", 
		"taunt": "الباب تعب من الانتظار.", 
		"taunt_en": "The door got tired of waiting.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [Rect2(15, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "door_run", "offset": Vector2(2, 0), "trigger_x": 9.0, "speed": 760.0}, 
			{"type": "spike_up", "rect": Rect2(20, 16, 2, 1), "trigger_x": 18.0, "warn": 0.4, "hold": 1.2}, 
		], 
	})


	out.append({
		"name": "الدبابيس", 
		"name_en": "Pins", 
		"taunt": "ثلاث مرات. بسرعة.", 
		"taunt_en": "Three times. Fast.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "spike_up", "rect": Rect2(7, 16, 2, 1), "trigger_x": 5.5, "warn": 0.35, "hold": 0.9}, 
			{"type": "spike_up", "rect": Rect2(15, 16, 2, 1), "trigger_x": 13.5, "warn": 0.35, "hold": 0.9}, 
			{"type": "spike_up", "rect": Rect2(23, 16, 2, 1), "trigger_x": 21.5, "warn": 0.35, "hold": 0.9}, 
		], 
	})


	out.append({
		"name": "ثلاث فجوات", 
		"name_en": "Three Gaps", 
		"taunt": "الأرض تتقطع كل ما تثق فيها.", 
		"taunt_en": "The floor breaks every time you trust it.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 6, 1), Rect2(9, 17, 7, 1), Rect2(18, 17, 6, 1), Rect2(26, 17, 6, 1)], 
		"crumble": [Rect2(4, 17, 1, 1), Rect2(12, 17, 1, 1), Rect2(20, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "الكلب", 
		"name_en": "The Dog", 
		"taunt": "لا تنظر خلفك.", 
		"taunt_en": "Don't look back.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 9, 1), Rect2(11, 17, 9, 1), Rect2(22, 17, 10, 1)], 
		"crumble": [Rect2(16, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "dog", "from": -1.0, "row": 17, "trigger_x": 4.0, "speed": 250.0}, 
		], 
	})


	out.append({
		"name": "المفتاح", 
		"name_en": "The Switch", 
		"taunt": "الأرض هنا لا تحمل أحداً. لكن هناك زر.", 
		"taunt_en": "The floor here holds no one. There is a button.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 12, 1), Rect2(20, 17, 12, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "plate", "rect": Rect2(8, 16, 2, 1), "bridge": Rect2(12, 17, 8, 1), "hold": 4.2}, 
			{"type": "spike_up", "rect": Rect2(25, 16, 2, 1), "trigger_x": 23.0, "warn": 0.5, "hold": 1.2}, 
		], 
	})


	out.append({
		"name": "اختبئ", 
		"name_en": "Hide", 
		"taunt": "هو ما يشوفك. هو يسمعك.", 
		"taunt_en": "It cannot see you. It hears you.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"bg": "horror", 
		"solid": frame() + [Rect2(0, 17, 32, 1), Rect2(0, 0, 32, 7), Rect2(13, 7, 2, 3), Rect2(24, 7, 2, 3)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"hides": [Rect2(6, 15, 3, 2), Rect2(15, 15, 3, 2), Rect2(23, 15, 3, 2)], 
		"traps": [
			{"type": "dog", "from": -1.0, "row": 17, "trigger_x": 4.0, "speed": 258.0}, 
		], 
	})


	out.append({
		"name": "في الظلام", 
		"name_en": "In the Dark", 
		"taunt": "الظلمة تخبّيك. الحركة تكشفك.", 
		"taunt_en": "The dark hides you. Moving gives you away.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"bg": "horror", 
		"solid": frame() + [Rect2(0, 17, 32, 1), Rect2(0, 0, 32, 6), Rect2(8, 6, 2, 3), Rect2(20, 6, 2, 4)], 
		"crumble": [Rect2(13, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"hides": [Rect2(10, 15, 2, 2), Rect2(19, 15, 2, 2)], 
		"traps": [
			{"type": "dog", "from": -1.0, "row": 17, "trigger_x": 3.0, "speed": 262.0}, 
		], 
	})


	out.append({
		"name": "المرآة", 
		"name_en": "The Mirror", 
		"taunt": "اليمين يسار. اليسار يمين. بس.", 
		"taunt_en": "Right is left. Left is right. That is all.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"reverse": true, 
		"solid": frame() + [Rect2(0, 17, 11, 1), Rect2(13, 17, 9, 1), Rect2(24, 17, 8, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "مرآة مكسورة", 
		"name_en": "Broken Mirror", 
		"taunt": "معكوس، والأرض تحته ما تثبت.", 
		"taunt_en": "Reversed, and the floor under it does not hold.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"reverse": true, 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [Rect2(12, 17, 1, 1), Rect2(18, 17, 1, 1), Rect2(24, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "المقلوب", 
		"name_en": "Upside Down", 
		"taunt": "الجاذبية هنا صاعدة. الأرض فوق راسك.", 
		"taunt_en": "Gravity pulls up. The floor is over your head.", 
		"spawn": Vector2i(2, 6), 
		"door": Rect2(29, 4, 1, 2), 
		"flip": true, 
		"solid": [Rect2(0, 0, 1, 18), Rect2(31, 0, 1, 18), Rect2(0, 3, 10, 1), Rect2(12, 3, 10, 1), Rect2(24, 3, 8, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "السقف", 
		"name_en": "The Ceiling", 
		"taunt": "كل شي مقلوب. حتى الأشواك.", 
		"taunt_en": "Everything is upside down. Even the spikes.", 
		"spawn": Vector2i(2, 6), 
		"door": Rect2(29, 4, 1, 2), 
		"flip": true, 
		"solid": [Rect2(0, 0, 1, 18), Rect2(31, 0, 1, 18), Rect2(0, 3, 9, 1), Rect2(11, 3, 7, 1), Rect2(20, 3, 12, 1), Rect2(15, 4, 2, 2)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [{"rect": Rect2(5, 4, 2, 1)}, {"rect": Rect2(23, 4, 2, 1)}], 
		"traps": [], 
	})


	out.append({
		"name": "الريح", 
		"name_en": "The Wind", 
		"taunt": "الريح تدفعك. اقفز وقت ما تهدأ.", 
		"taunt_en": "The wind pushes you. Jump when it drops.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"wind": 92.0, 
		"solid": frame() + [Rect2(0, 17, 12, 1), Rect2(13, 17, 9, 1), Rect2(24, 17, 8, 1), Rect2(4, 16, 3, 1), Rect2(15, 16, 3, 1), Rect2(25, 16, 3, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "العاصفة", 
		"name_en": "Sandstorm", 
		"taunt": "ما تشوف الطريق. الريح تشوفك.", 
		"taunt_en": "You cannot see the path. The wind sees you.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"wind": 120.0, 
		"solid": frame() + [Rect2(0, 17, 10, 1), Rect2(11, 17, 9, 1), Rect2(21, 17, 11, 1), Rect2(3, 16, 2, 1), Rect2(12, 16, 3, 1), Rect2(23, 16, 4, 1)], 
		"crumble": [Rect2(15, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "التوأم", 
		"name_en": "The Twins", 
		"taunt": "اثنين منك، وزر واحد. لازم توصلون كلكم.", 
		"taunt_en": "Two of you, one button. Both of you have to make it.", 
		"spawn": Vector2i(2, 16), 
		"spawn2": Vector2i(29, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"door2": Rect2(2, 15, 1, 2), 
		"twin": true, 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [Rect2(12, 17, 1, 1), Rect2(19, 17, 1, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "الأرض الرقيقة", 
		"name_en": "Thin Floor", 
		"taunt": "كل بلاطة تنكسر بعد خطوة. لا توقف.", 
		"taunt_en": "Every tile breaks after one step. Do not stop.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 6, 1), Rect2(26, 17, 6, 1)], 
		"crumble": [], 
		"vanish": [Rect2(6, 17, 20, 1)], 
		"spikes": [], 
		"traps": [], 
	})


	out.append({
		"name": "الحقيقة", 
		"name_en": "The Truth", 
		"taunt": "كل شيء كذب عليك. حتى هذا.", 
		"taunt_en": "Everything lied to you. Even this.", 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(27, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 10, 1), Rect2(13, 17, 19, 1)], 
		"crumble": [Rect2(19, 17, 1, 1)], 
		"vanish": [Rect2(24, 17, 2, 1)], 
		"spikes": [], 
		"traps": [
			{"type": "saw", "from": Vector2(11, 16.55), "to": Vector2(21, 16.55), "speed": 260.0, "r": 31.0}, 
			{"type": "spike_down", "rect": Rect2(15, 1, 2, 1), "trigger_x": 13.5, "warn": 0.4, "fall_to": 16.2, "hold": 1.0}, 
			{"type": "spike_up", "rect": Rect2(23, 16, 2, 1), "trigger_x": 21.5, "warn": 0.4, "hold": 1.2}, 
		], 
	})
	# ---------------------------------------------------------------- 33
	# The one stage with a secret: the exit is behind a wall that only looks
	# solid, and the door it shows you up on the ledge runs away.
	out.append({
		"name": "السرّ", 
		"name_en": "The Secret", 
		"taunt": "اتحداك تعرف كيف تطلع من هالمرجلة.", 
		"taunt_en": "I dare you to find your way out of this level.", 
		"voice": "secret", 
		"world": 1, 
		"spawn": Vector2i(7, 16), 
		"door": Rect2(1, 15, 1, 2), 
		"door_reveal": Rect2(0, 13, 5, 4), 
		"solid": frame() + [
			Rect2(0, 17, 32, 1), 
			Rect2(5, 8, 1, 7), 
			Rect2(18, 12, 14, 1), 
			Rect2(8, 16, 2, 1), 
			Rect2(11, 15, 2, 1), 
			Rect2(14, 14, 3, 1), 
		], 
		"secret": [Rect2(5, 15, 1, 2)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [
			{"type": "fake_door", "rect": Rect2(26, 10, 1, 2), "trigger_x": 22.0, "warn": 0.0}, 
		], 
	})
	# ---------------------------------------------------------------- 34
	# Return trip: the latch is behind you, the exit is past the pit.
	out.append({
		"name": "المزلاج", 
		"name_en": "The Latch", 
		"taunt": "الباب بعيد، والزر وراك.", 
		"taunt_en": "The door is far. The button is behind you.", 
		"world": 2, 
		"spawn": Vector2i(28, 16), 
		"door": Rect2(2, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 14, 1), Rect2(17, 17, 15, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"gates": [Rect2(8, 13, 1, 4)], 
		"plates": [{"rect": Rect2(26, 16, 1, 1), "gate": 0, "latch": true}], 
		"ropes": [], 
		"solve": [
			{"to": Vector2i(26, 16)}, 
			{"to": Vector2i(17, 16)}, 
			{"to": Vector2i(2, 16)}, 
		], 
	})

	# ---------------------------------------------------------------- 35
	# A climb, not a corridor: the exit sits on a tower you have to stair up.
	out.append({
		"name": "البرج", 
		"name_en": "The Tower", 
		"taunt": "فوق. كله فوق.", 
		"taunt_en": "Up. All of it is up.", 
		"world": 0, 
		"spawn": Vector2i(3, 16), 
		"door": Rect2(26, 10, 1, 2), 
		"solid": frame() + [
			Rect2(0, 17, 32, 1), 
			Rect2(12, 16, 2, 1), 
			Rect2(15, 15, 2, 1), 
			Rect2(18, 14, 2, 1), 
			Rect2(21, 13, 2, 1), 
			Rect2(24, 12, 7, 1), 
			Rect2(24, 11, 1, 1), 
			Rect2(30, 11, 1, 1), 
		], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [
			{"to": Vector2i(12, 15)}, 
			{"to": Vector2i(15, 14)}, 
			{"to": Vector2i(18, 13)}, 
			{"to": Vector2i(21, 12)}, 
			{"to": Vector2i(25, 11)}, 
			{"to": Vector2i(26, 11)}, 
		], 
	})

	# ---------------------------------------------------------------- 36
	# Timed plate: the gate shuts itself, so you have to run.
	out.append({
		"name": "الحق", 
		"name_en": "Hold It", 
		"taunt": "الزر ما يصبر.", 
		"taunt_en": "The button will not wait.", 
		"world": 4, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"gates": [Rect2(22, 13, 1, 4)], 
		"plates": [{"rect": Rect2(4, 16, 1, 1), "gate": 0, "hold": 4.0}], 
		"ropes": [], 
		"solve": [
			{"to": Vector2i(4, 16)}, 
			{"to": Vector2i(28, 16)}, 
		], 
	})

	# ---------------------------------------------------------------- 37
	# Stepping stones over a pit, and the last stretch is a bridge you switch on.
	out.append({
		"name": "الجزيرة", 
		"name_en": "The Island", 
		"taunt": "الطريق تحتك، مو قدامك.", 
		"taunt_en": "The way is under you, not ahead of you.", 
		"world": 1, 
		"spawn": Vector2i(5, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [
			Rect2(0, 17, 8, 1), 
			Rect2(24, 17, 8, 1), 
			Rect2(10, 16, 1, 1), 
			Rect2(12, 15, 1, 1), 
			Rect2(14, 15, 2, 1), 
		], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"gates": [{"rect": Rect2(17, 17, 7, 1), "style": "bridge"}], 
		"plates": [{"rect": Rect2(14, 14, 1, 1), "gate": 0, "latch": true}], 
		"ropes": [], 
		"solve": [
			{"to": Vector2i(10, 15)}, 
			{"to": Vector2i(12, 14)}, 
			{"to": Vector2i(14, 14)}, 
			{"to": Vector2i(20, 16)}, 
			{"to": Vector2i(28, 16)}, 
		], 
	})
	out.append_array(world1())
	return out

# ---------------------------------------------------------------- co-op
# Two people, one phone. Each stage is built around a thing only two players
# can do: one holds a plate or a rope so the other can pass, and the one who
# passed has to give the first player a way through. `solve` is the intended
# solution, in order, and `--coopcheck` replays it to prove the wiring works.


# ---------------------------------------------------------------- WORLD 1
# Ten hand-built stages that teach one thing: the floor lies to you.
# Every stage is authored for a single idea and escalates from the last.
static func world1() -> Array:
	var out: Array = []

	# 1 - one lie. The first crumble you ever meet.
	out.append({
		"name": "أول كذبة", 
		"name_en": "First Lie", 
		"taunt": "الأرض تنكسر تحتك. امش ولا توقف.", 
		"taunt_en": "The floor breaks under you. Walk, do not stop.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 15, 1), Rect2(18, 17, 14, 1)], 
		"crumble": [Rect2(15, 17, 3, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(28, 16)}], 
	})

	# 2 - two lies with real ground between them, so the lesson repeats.
	out.append({
		"name": "كذبتان", 
		"name_en": "Two Lies", 
		"taunt": "مرتين، وتتعلم.", 
		"taunt_en": "Twice, and you learn.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 10, 1), Rect2(13, 17, 7, 1), Rect2(23, 17, 9, 1)], 
		"crumble": [Rect2(10, 17, 3, 1), Rect2(20, 17, 3, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(28, 16)}], 
	})

	# 3 - the floor is simply not there. A crumble and a hole, same run.
	out.append({
		"name": "خطوتان", 
		"name_en": "Two Steps", 
		"taunt": "بعض الأرض ما موجودة أصلا.", 
		"taunt_en": "Some of the floor was never there.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 10, 1), Rect2(13, 17, 7, 1), Rect2(23, 17, 9, 1)], 
		"crumble": [Rect2(20, 17, 3, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(28, 16)}], 
	})

	# 4 - a bridge that leaves while you are on it.
	out.append({
		"name": "جسر يختفي", 
		"name_en": "Vanishing Bridge", 
		"taunt": "الجسر ما يحب ينتظر.", 
		"taunt_en": "The bridge does not like to wait.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 12, 1), Rect2(16, 17, 16, 1)], 
		"crumble": [], 
		"vanish": [Rect2(12, 17, 4, 1)], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(28, 16)}], 
	})

	# 5 - two kinds of lie in one run: crumble behind you, vanish ahead.
	out.append({
		"name": "أرض مزدوجة", 
		"name_en": "Double Floor", 
		"taunt": "نص الأرض ينكسر، ونصها يختفي.", 
		"taunt_en": "Half the floor breaks. Half of it leaves.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 8, 1), Rect2(12, 17, 8, 1), Rect2(23, 17, 9, 1)], 
		"crumble": [Rect2(8, 17, 4, 1)], 
		"vanish": [Rect2(20, 17, 3, 1)], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(28, 16)}], 
	})

	# 6 - three lies in a row, each with real ground to recover on.
	out.append({
		"name": "ثلاث كذبات", 
		"name_en": "Three Lies", 
		"taunt": "ثلاث مرات، وكل مرة أسرع.", 
		"taunt_en": "Three times, and each one is faster.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 7, 1), Rect2(10, 17, 6, 1), Rect2(19, 17, 5, 1), Rect2(26, 17, 6, 1)], 
		"crumble": [Rect2(7, 17, 3, 1), Rect2(16, 17, 3, 1), Rect2(24, 17, 2, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(29, 16)}], 
	})

	# 7 - a wall with steps. The floor is not the only way up.
	out.append({
		"name": "طابقين", 
		"name_en": "Two Floors", 
		"taunt": "الباب فوق. الأرض تحت.", 
		"taunt_en": "The door is up there. The floor is down here.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(28, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 20, 1), Rect2(21, 17, 11, 1), Rect2(20, 12, 1, 5), Rect2(15, 15, 2, 1), Rect2(17, 13, 2, 1), Rect2(19, 12, 3, 1)], 
		"crumble": [], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(15, 14)}, {"to": Vector2i(17, 12)}, {"to": Vector2i(20, 11)}, {"to": Vector2i(24, 16)}, {"to": Vector2i(28, 16)}], 
	})

	# 8 - gravity pulls up, and the ceiling has a soft spot.
	out.append({
		"name": "السقف أرض", 
		"name_en": "The Ceiling Is Floor", 
		"taunt": "اقلب نفسك. حتى السقف يكذب.", 
		"taunt_en": "Flip yourself. Even the ceiling lies.", 
		"world": 0, 
		"spawn": Vector2i(2, 6), 
		"door": Rect2(29, 4, 1, 2), 
		"flip": true, 
		"solid": [Rect2(0, 0, 1, 18), Rect2(31, 0, 1, 18), Rect2(0, 3, 32, 1)], 
		"crumble": [Rect2(15, 3, 2, 1)], 
		"vanish": [], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(29, 5)}], 
	})

	# 9 - two bridges that leave, with a real hole between them.
	out.append({
		"name": "جسران", 
		"name_en": "Two Bridges", 
		"taunt": "اثنين يختفون، وواحد ما كان موجود.", 
		"taunt_en": "Two of them leave, and one was never there.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 6, 1), Rect2(10, 17, 6, 1), Rect2(20, 17, 12, 1)], 
		"crumble": [], 
		"vanish": [Rect2(6, 17, 4, 1), Rect2(16, 17, 4, 1)], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(29, 16)}], 
	})

	# 10 - the signature stage: every lie of the world in one run.
	out.append({
		"name": "الكذبة الطويلة", 
		"name_en": "The Long Lie", 
		"taunt": "كل شي كذب في هذي الغرفة. اوصل.", 
		"taunt_en": "Everything lied in this room. Get to the door.", 
		"world": 0, 
		"spawn": Vector2i(2, 16), 
		"door": Rect2(29, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 8, 1), Rect2(11, 17, 6, 1), Rect2(20, 17, 4, 1), Rect2(26, 17, 6, 1)], 
		"crumble": [Rect2(8, 17, 3, 1)], 
		"vanish": [Rect2(17, 17, 3, 1)], 
		"spikes": [], 
		"traps": [], 
		"solve": [{"to": Vector2i(29, 16)}], 
	})

	return out

static func coop_all() -> Array:
	var out: Array = []

	# 1 - hold a plate for the other
	out.append({
		"coop": true, "world": 2, 
		"name": "امسك الباب", 
		"name_en": "Hold the Gate", 
		"taunt": "ما تقدر تعدي لحالك.", 
		"taunt_en": "You cannot pass this one alone.", 
		"spawn": Vector2i(2, 16), "spawn2": Vector2i(4, 16), 
		"door": Rect2(28, 15, 1, 2), "door2": Rect2(30, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], "vanish": [], "spikes": [], "traps": [], 
		"gates": [Rect2(16, 13, 1, 4)], 
		"plates": [
			{"rect": Rect2(9, 16, 1, 1), "gate": 0}, 
			{"rect": Rect2(22, 16, 1, 1), "gate": 0}, 
		], 
		"ropes": [], 
		"solve": [
			{"who": 1, "to": Vector2i(9, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(22, 16), "gates": [true]}, 
			{"who": 1, "to": Vector2i(28, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(30, 16), "gates": [false]}, 
		], 
	})

	# 2 - a rope held, a plate latched: the one who got through frees the other
	out.append({
		"coop": true, "world": 0, 
		"name": "اسحب معي", 
		"name_en": "Pull Together", 
		"taunt": "الحبل في إيدك، والباب في إيده.", 
		"taunt_en": "You hold the rope. He holds the door.", 
		"spawn": Vector2i(2, 16), "spawn2": Vector2i(4, 16), 
		"door": Rect2(28, 15, 1, 2), "door2": Rect2(30, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], "vanish": [], "spikes": [], "traps": [], 
		"gates": [Rect2(18, 13, 1, 4)], 
		"plates": [
			{"rect": Rect2(24, 16, 1, 1), "gate": 0, "latch": true}, 
		], 
		"ropes": [
			{"rect": Rect2(6, 15, 1, 2), "gate": 0}, 
		], 
		"solve": [
			{"who": 1, "to": Vector2i(6, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(24, 16), "gates": [true]}, 
			{"who": 1, "to": Vector2i(28, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(30, 16), "gates": [true]}, 
		], 
	})

	# 3 - two locks, a relay across both
	out.append({
		"coop": true, "world": 1, 
		"name": "قفلين", 
		"name_en": "Two Locks", 
		"taunt": "قفلين، وإيدين.", 
		"taunt_en": "Two locks. Two hands.", 
		"spawn": Vector2i(2, 16), "spawn2": Vector2i(4, 16), 
		"door": Rect2(28, 15, 1, 2), "door2": Rect2(30, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], "vanish": [], "spikes": [], "traps": [], 
		"gates": [Rect2(12, 13, 1, 4), Rect2(22, 13, 1, 4)], 
		"plates": [
			{"rect": Rect2(8, 16, 1, 1), "gate": 0}, 
			{"rect": Rect2(16, 16, 1, 1), "gate": 0, "latch": true}, 
			{"rect": Rect2(20, 16, 1, 1), "gate": 1, "latch": true}, 
		], 
		"ropes": [], 
		"solve": [
			{"who": 1, "to": Vector2i(8, 16), "gates": [true, false]}, 
			{"who": 2, "to": Vector2i(16, 16), "gates": [true, false]}, 
			{"who": 2, "to": Vector2i(20, 16), "gates": [true, true]}, 
			{"who": 1, "to": Vector2i(28, 16), "gates": [true, true]}, 
			{"who": 2, "to": Vector2i(30, 16), "gates": [true, true]}, 
		], 
	})

	# 4 - a rope that puts a bridge back over the gap
	out.append({
		"coop": true, "world": 0, 
		"name": "جسر الحبل", 
		"name_en": "The Rope Bridge", 
		"taunt": "الفجوة تحتك، والحبل بعيد.", 
		"taunt_en": "The gap is under you. The rope is behind you.", 
		"spawn": Vector2i(2, 16), "spawn2": Vector2i(4, 16), 
		"door": Rect2(28, 15, 1, 2), "door2": Rect2(30, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 12, 1), Rect2(19, 17, 13, 1)], 
		"crumble": [], "vanish": [], "spikes": [], "traps": [], 
		"gates": [{"rect": Rect2(12, 17, 7, 1), "style": "bridge"}], 
		"plates": [
			{"rect": Rect2(24, 16, 1, 1), "gate": 0, "latch": true}, 
		], 
		"ropes": [
			{"rect": Rect2(9, 15, 1, 2), "gate": 0}, 
		], 
		"solve": [
			{"who": 1, "to": Vector2i(9, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(24, 16), "gates": [true]}, 
			{"who": 1, "to": Vector2i(28, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(30, 16), "gates": [true]}, 
		], 
	})

	# 5 - same idea with spikes in the way
	out.append({
		"coop": true, "world": 4, 
		"name": "نار متقاطعة", 
		"name_en": "Crossfire", 
		"taunt": "الشوك ما يفرق بينكم.", 
		"taunt_en": "The spikes do not care whose foot it is.", 
		"spawn": Vector2i(2, 16), "spawn2": Vector2i(4, 16), 
		"door": Rect2(28, 15, 1, 2), "door2": Rect2(30, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], "vanish": [], 
		"spikes": [], 
		"traps": [], 
		"gates": [Rect2(18, 13, 1, 4)], 
		"plates": [
			{"rect": Rect2(7, 16, 1, 1), "gate": 0}, 
			{"rect": Rect2(15, 16, 1, 1), "gate": 0, "latch": true}, 
		], 
		"ropes": [], 
		"solve": [
			{"who": 1, "to": Vector2i(7, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(15, 16), "gates": [true]}, 
			{"who": 1, "to": Vector2i(28, 16), "gates": [true]}, 
			{"who": 2, "to": Vector2i(30, 16), "gates": [true]}, 
		], 
	})

	# 6 - everything at once, longer
	out.append({
		"coop": true, "world": 2, 
		"name": "الطريق الطويل", 
		"name_en": "The Long Way", 
		"taunt": "طريقين، وباب واحد لكل واحد.", 
		"taunt_en": "Two roads, one door each.", 
		"spawn": Vector2i(2, 16), "spawn2": Vector2i(4, 16), 
		"door": Rect2(28, 15, 1, 2), "door2": Rect2(30, 15, 1, 2), 
		"solid": frame() + [Rect2(0, 17, 32, 1)], 
		"crumble": [], "vanish": [], 
		"spikes": [], 
		"traps": [], 
		"gates": [Rect2(12, 13, 1, 4), Rect2(24, 13, 1, 4)], 
		"plates": [
			{"rect": Rect2(6, 16, 1, 1), "gate": 0}, 
			{"rect": Rect2(18, 16, 1, 1), "gate": 0, "latch": true}, 
			{"rect": Rect2(21, 16, 1, 1), "gate": 1, "latch": true}, 
		], 
		"ropes": [], 
		"solve": [
			{"who": 1, "to": Vector2i(6, 16), "gates": [true, false]}, 
			{"who": 2, "to": Vector2i(18, 16), "gates": [true, false]}, 
			{"who": 2, "to": Vector2i(21, 16), "gates": [true, true]}, 
			{"who": 1, "to": Vector2i(28, 16), "gates": [true, true]}, 
			{"who": 2, "to": Vector2i(30, 16), "gates": [true, true]}, 
		], 
	})

	return out
