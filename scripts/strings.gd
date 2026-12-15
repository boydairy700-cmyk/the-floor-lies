extends RefCounted


const T: = {
	"play": {"en": "PLAY", "ar": "ابدأ"}, 
	"continue": {"en": "CONTINUE · LEVEL %d", "ar": "تابع · المستوى %d"}, 
	"levels": {"en": "LEVELS", "ar": "المستويات"}, 
	"tagline": {"en": "A trap platformer · 32 stages + 6 co-op", "ar": "لعبة أفخاخ · 32 مرحلة + 6 تعاون"}, 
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
	"coop": {"en": "CO-OP · ONE PHONE", "ar": "تعاون · تلفون واحد"}, 
	"coop_levels": {"en": "CO-OP STAGES", "ar": "مراحل التعاون"}, 
	"coop_hint": {"en": "Player 1: left buttons. Player 2: right buttons. Both must reach a door.", "ar": "الأول على أزرار اليسار، والثاني على اليمين. لازم الاثنين يوصلون الباب."}, 
	"online": {"en": "ONLINE CO-OP", "ar": "تعاون أونلاين"}, 
	"soon": {"en": "SOON", "ar": "قريباً"}, 
	"online_body": {"en": "Two phones, one puzzle.\nNot in this build yet: online needs a small relay server\nso the two phones can find each other.\nLocal co-op on one phone works now.", "ar": "تلفونين ولغز واحد.\nما هي في هذي النسخة بعد: الأونلاين يحتاج سيرفر صغير\nعشان التلفونين يلتقون.\nالتعاون على تلفون واحد شغال الحين."}, 
}

static func t(key: String, lang: String) -> String:
	if not T.has(key):
		return key
	var e: Dictionary = T[key]
	return e.get(lang, e["en"])
