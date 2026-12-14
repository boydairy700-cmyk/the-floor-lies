extends RefCounted
# All player-facing strings. English is the primary language; Arabic is secondary.

const T := {
	"play": {"en": "PLAY", "ar": "ابدأ"},
	"continue": {"en": "CONTINUE · LEVEL %d", "ar": "تابع · المستوى %d"},
	"levels": {"en": "LEVELS", "ar": "المستويات"},
	"tagline": {"en": "A trap platformer · 12 levels", "ar": "لعبة أفخاخ · 12 مستوى"},
	"level": {"en": "LEVEL %d", "ar": "المستوى %d"},
	"hint": {"en": "Buttons below · left, right, jump", "ar": "الأزرار تحت · يمين ويسار وقفز"},
	"paused": {"en": "PAUSED", "ar": "متوقف"},
	"resume": {"en": "RESUME", "ar": "تابع"},
	"restart": {"en": "RESTART", "ar": "من جديد"},
	"menu": {"en": "MENU", "ar": "القائمة"},
	"cleared": {"en": "CLEARED", "ar": "خلصت"},
	"finale_line": {"en": "The floor was lying the whole time.", "ar": "الأرض كانت تكذب من البداية."},
	"attempts": {"en": "Total attempts: %d", "ar": "مجموع المحاولات: %d"},
	"again": {"en": "PLAY AGAIN", "ar": "من جديد"},
	"not_this": {"en": "NOT THIS ONE", "ar": "مو هذا"},
}

static func t(key: String, lang: String) -> String:
	if not T.has(key):
		return key
	var e: Dictionary = T[key]
	return e.get(lang, e["en"])
