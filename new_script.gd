extends Node

# 🎯 टारगेट FPS (लो-एंड डिवाइस के लिए 60 या 30 रखें)
const TARGET_FPS: int = 60
const LOW_END_FPS: int = 30

# 📉 डायनामिक रेजोल्यूशन स्केलिंग की लिमिट्स
const MIN_SCALE: float = 0.5
const MAX_SCALE: float = 1.0
const SCALE_STEP: float = 0.05

var current_scale: float = 1.0
var is_low_end_mode: bool = false

func _ready() -> void:
	# गेम शुरू होते ही बेस सेटिंग्स अप्लाई करें
	apply_mobile_optimizations()
	
	# हर 1 सेकंड में परफॉर्मेंस चेक करें (हर फ्रेम में नहीं)
	var timer = Timer.new()
	timer.wait_time = 1.0
	timer.autostart = true
	timer.timeout.connect(_on_performance_check)
	add_child(timer)

func apply_mobile_optimizations() -> void:
	# 1. FPS कैप सेट करें (बैटरी और CPU लोड कम करने के लिए)
	Engine.max_fps = TARGET_FPS
	
	# 2. फिजिक्स टिक रेट कम करें (60 से 30, CPU बचाने के लिए)
	Engine.physics_ticks_per_second = 30
	
	# 3. 3D रेजोल्यूशन स्केलिंग (GPU लोड कम करने के लिए)
	# यह रनटाइम में बदला जा सकता है, इसलिए ProjectSettings की जरूरत नहीं
	get_viewport().scaling_3d_scale = 0.75
	
	# 4. एनर्जी सेविंग (स्क्रीन को ऑन रखें, लेकिन बैकग्राउंड में FPS कम करें)
	ProjectSettings.set_setting("display/window/energy_saving/keep_screen_on", true)

	print("✅ मोबाइल ऑप्टिमाइज़ेशन लागू किए गए।")

func _on_performance_check() -> void:
	# करंट FPS चेक करें
	var current_fps = Engine.get_frames_per_second()
	
	# अगर FPS टारगेट से बहुत कम है, तो क्वालिटी कम करें
	if current_fps < TARGET_FPS - 10 and not is_low_end_mode:
		enable_low_end_mode()
	# अगर FPS अच्छा है, तो क्वालिटी बढ़ाएं
	elif current_fps > TARGET_FPS - 5 and is_low_end_mode:
		disable_low_end_mode()

func enable_low_end_mode() -> void:
	is_low_end_mode = true
	Engine.max_fps = LOW_END_FPS
	Engine.physics_ticks_per_second = 20
	get_viewport().scaling_3d_scale = MIN_SCALE
	print("⚠️ लो-एंड मोड सक्रिय: FPS और रेजोल्यूशन कम किया गया।")

func disable_low_end_mode() -> void:
	is_low_end_mode = false
	Engine.max_fps = TARGET_FPS
	Engine.physics_ticks_per_second = 30
	get_viewport().scaling_3d_scale = 0.75
	print("✅ लो-एंड मोड निष्क्रिय: परफॉर्मेंस बहाल।")

# डायनामिक रेजोल्यूशन स्केलिंग (जरूरत पड़ने पर मैन्युअल रूप से कॉल करें)
func adjust_resolution_scale(amount: float) -> void:
	current_scale = clampf(current_scale + amount, MIN_SCALE, MAX_SCALE)
	get_viewport().scaling_3d_scale = current_scale
