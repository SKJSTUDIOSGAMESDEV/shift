extends RefCounted
class_name DesertSocialDB

# ==========================================
# SOCIAL DB — AI-GENERATED HINDI COMMENTS (REAL-TIME)
# Google article func original jaisa hi rakha hai (error-free)
# ==========================================

# ---------- ORIGINAL GOOGLE ARTICLES (UNCHANGED) ----------
const GOOGLE_ARTICLES: Array[Dictionary] = [
	{
		"title": "Desert Survival & Hydration Guide",
		"url": "https://www.google.com/search?q=desert+survival+hydration",
		"body": "Din mein garmi ki wajah se pyaas (H2O) 2.4x tezi se ghat-ti hai. Bag mein hamesha Fresh Coconut 🥥 aur Mineral Water rakhein. Water 25% se kam hone par chakkar (Dizzy) aate hain aur HP kam hone lagti hai."
	},
	{
		"title": "YouTube & Instagram Monetization Rules",
		"url": "https://www.google.com/search?q=creator+monetization+1000+subs",
		"body": "YouTube Studio aur Instagram par monetization on karne ke liye kam se kam 1,000 Subscribers aur 1,000 Total Views zaroori hain. Upload ke 5-6 minute baad dhire-dhire views aur subscribers badhte hain. Purani videos 12 minute baad EXPIRE ho jaati hain."
	},
	{
		"title": "Vehicle Maintenance & Amazon Delivery",
		"url": "https://www.google.com/search?q=vehicle+parts+radiator+repair",
		"body": "Amazon App se car doors, bonnet, tyres, radiator, battery aur repair kit order karein. Order aapke aage safe ground par drop hoga. Bonnet khol kar radiator mein pani aur engine mein oil dalna na bhulein."
	},
	{
		"title": "Venomous Creatures & Antivenom",
		"url": "https://www.google.com/search?q=scorpion+snake+antivenom+treatment",
		"body": "Registan mein bichhu (Scorpion) aur saanp ke kaatne par khoon mein zeher failta hai. Turant Bag ya Quick-Bar se Antivenom Injection 💉 lagayein."
	}
]

# ---------- USERNAME POOLS ----------
const AI_USER_PREFIX: Array[String] = [
	"desi", "offroad", "thar", "sandy", "nomad", "mechanic", "auto",
	"vlogger", "tech", "desert", "car", "travel", "rohan", "aman",
	"raju", "sultan", "raider", "gamer", "shaukeen", "dhamaal",
	"nagpur", "rajasthan", "biker", "jodhpur", "jaipur", "bikaner",
	"marwar", "mewar", "dune", "camel", "oasis", "raat", "dhoop",
	"sand", "storm", "mirage", "sunset", "star"
]
const AI_USER_SUFFIX: Array[String] = [
	"gamer", "rider", "lover", "king", "vlogs", "99", "07", "bhai",
	"op", "legend", "trails", "life", "pro", "guru", "mechanic",
	"sultan", "raider", "yt", "ig", "xd", "69", "007", "143",
	"786", "bhaiya", "ji", "sa", "wala", "pure", "desi"
]

# ---------- HINDI WORD POOLS ----------
const H_SUBJECT: Array[String] = [
	"bhai", "yaar", "dost", "boss", "ustaad", "sultan", "bhaiya",
	"veere", "janab", "bhai sahab", "bhai log"
]
const H_EXCLAIM: Array[String] = [
	"kya baat hai", "kya scene hai", "kya jhakaas", "kya dhamaka",
	"kya kamaal", "arre wah", "waah waah", "subhanallah", "mashaallah",
	"ekdum faadu", "ekdum kadak", "ekdum mast", "full paisa vasool",
	"zabardast", "lajawaab", "shaandaar"
]
const H_VERB: Array[String] = [
	"chalaya hai", "dikhaya hai", "banaya hai", "kiya hai",
	"nikala hai", "maara hai", "sambhala hai", "udaya hai"
]
const H_TOPIC: Array[String] = [
	"driving skills", "desert view", "van ki condition", "camera angle",
	"engine heat", "radiator control", "tyre condition", "sunset shot",
	"survival mode", "raat ka scorpion", "saanp se bachna",
	"monetization", "subscriber growth", "part 2 ka wait",
	"coconut hydration", "antivenom injection", "bonnet kholna",
	"battery check", "amazon delivery", "offroad stunt", "stunt",
	"thar ki awaaz", "dune bashing", "sand storm", "raat ki driving",
	"petrol ki khapat", "trip ka plan", "campfire", "chai break",
	"vlog ki editing", "background music", "thumbnail"
]
const H_ADJ: Array[String] = [
	"mast", "kadak", "op", "zabardast", "kamaal", "dhamaka",
	"lajawaab", "cinematic", "epic", "hardcore", "professional",
	"insane", "next-level", "solid", "shaandar", "behtareen",
	"faadu", "jhakaas", "top-class", "first-class", "gajab", "ekdum"
]
const H_EMOJI: Array[String] = [
	"🔥", "❤️", "😂", "👍", "💯", "😍", "✨", "💪", "🚀", "🏜️",
	"🥥", "📸", "🌞", "🐍", "🦂", "🚗", "🏍️", "🎥", "⭐", "🌵",
	"☀️", "🌙", "💧", "🔋", "🛠️", "🐪", "🌪️", "🏕️", "🤙"
]
const H_QUESTION: Array[String] = [
	"next video kab aayegi", "part 2 jaldi banao", "location kya hai",
	"camera kaunsa use kiya", "fuel kitna laga", "tyre kaunse hain",
	"monetization on ho gaya", "bhai tips do na", "kya scene hai aage ka",
	"aur kuch dikhao", "collab karein", "trip kab plan hai",
	"subscribe kar diya bhai", "editing kaun karta hai", "song ka naam kya hai"
]
const H_WARNING: Array[String] = [
	"radiator mein pani check karte rehna dhoop mein",
	"raat ko scorpion aur saanp se bach ke rehna",
	"H2O 25% se neeche mat jaane dena",
	"bag mein coconut aur antivenom rakho",
	"engine oil aur battery monitor karte raho",
	"sunset ke baad turant camp lagao",
	"tyre pressure roz check karo",
	"dhoop mein 12 baje driving mat karo",
	"paani ki bottle hamesha full rakho"
]
const H_HYPE: Array[String] = [
	"full video mast thi", "subscribe kar diya bhai",
	"like aur share kiya", "bell icon daba diya",
	"watch time full diya", "aaj ka best video",
	"bhai ne kamaal kar diya", "yahi content chahiye",
	"aisi hi videos laao", "next level content"
]
const H_FILLER: Array[String] = [
	"bhai", "yaar", "matlab", "waise", "sach mein", "kasam se",
	"bilkul", "pakka", "ekdum", "haan bhai", "arre"
]

# ---------- INTERNAL AI ENGINE ----------

static func _pick(arr: Array) -> String:
	return arr[randi() % arr.size()]

static func _maybe(prob: float = 0.5) -> bool:
	return randf() < prob

static func _cap(s: String) -> String:
	if s.is_empty():
		return s
	return s.substr(0, 1).to_upper() + s.substr(1)

static func _ai_username() -> String:
	return "@" + _pick(AI_USER_PREFIX) + "_" + _pick(AI_USER_SUFFIX)

static func _build_hindi_comment(mood: String) -> String:
	var parts: Array[String] = []

	match mood:
		"praise":
			parts.append(_pick(H_SUBJECT))
			parts.append(_pick(H_EXCLAIM))
			parts.append(_pick(H_TOPIC) + " " + _pick(H_VERB))
			if _maybe(0.7):
				parts.append(_pick(H_EMOJI))
		"hype":
			parts.append(_pick(H_EXCLAIM))
			parts.append(_pick(H_TOPIC) + " ekdum " + _pick(H_ADJ))
			parts.append(_pick(H_HYPE))
			if _maybe(0.6):
				parts.append(_pick(H_EMOJI))
		"question":
			parts.append(_pick(H_SUBJECT))
			parts.append(_pick(H_QUESTION) + "?")
			if _maybe(0.4):
				parts.append(_pick(H_EMOJI))
		"warning":
			parts.append(_pick(H_SUBJECT))
			parts.append(_pick(H_WARNING))
			if _maybe(0.5):
				parts.append(_pick(H_EMOJI))
		"casual":
			parts.append(_pick(H_FILLER))
			parts.append(_pick(H_TOPIC) + " " + _pick(H_ADJ) + " laga")
			if _maybe(0.6):
				parts.append(_pick(H_EMOJI))
		"compare":
			parts.append(_pick(H_TOPIC) + " " + _pick(H_ADJ) + " tha")
			parts.append("pichli video se bhi " + _pick(H_ADJ))
			if _maybe(0.5):
				parts.append(_pick(H_EMOJI))
		"story":
			parts.append(_pick(H_FILLER) + " maine bhi " + _pick(H_TOPIC) + " try kiya")
			parts.append("par " + _pick(H_TOPIC) + " " + _pick(H_ADJ) + " nahi tha")
			if _maybe(0.5):
				parts.append(_pick(H_EMOJI))
		_:
			parts.append(_pick(H_TOPIC) + " " + _pick(H_ADJ))

	if _maybe(0.3):
		parts.append(_pick(H_EMOJI))

	return _cap(" ".join(parts)).strip_edges()

# ---------- PUBLIC API ----------

static func get_random_yt_comment() -> String:
	var moods: Array[String] = ["praise", "hype", "question", "warning", "casual", "compare", "story"]
	var mood: String = moods[randi() % moods.size()]
	return _ai_username() + ": " + _build_hindi_comment(mood)

static func get_random_insta_comment() -> String:
	var moods: Array[String] = ["praise", "hype", "question", "warning", "casual", "compare", "story"]
	var mood: String = moods[randi() % moods.size()]
	return _ai_username() + ": " + _build_hindi_comment(mood)

# ---------- GOOGLE ARTICLE (ORIGINAL, ERROR-FREE) ----------
static func get_random_google_article() -> Dictionary:
	return GOOGLE_ARTICLES[randi() % GOOGLE_ARTICLES.size()]
