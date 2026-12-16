@tool
extends EditorPlugin

var dock: Control
var player: AudioStreamPlayer
var mode_opt: OptionButton
var rpm_slider: HSlider
var cyl_spin: SpinBox
var bass_slider: HSlider
var grit_slider: HSlider
var rattle_slider: HSlider
var pop_slider: HSlider
var dur_spin: SpinBox
var save_path_edit: LineEdit
var status_lbl: Label

var rpm_val_lbl: Label
var sample_rate: int = 22050

func _enter_tree() -> void:
	_build_ui()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)

func _exit_tree() -> void:
	if is_instance_valid(player):
		player.stop()
		player.queue_free()
	if is_instance_valid(dock):
		remove_control_from_docks(dock)
		dock.queue_free()

func _build_ui() -> void:
	dock = VBoxContainer.new()
	dock.name = "EngineSound"
	dock.custom_minimum_size = Vector2(240, 0)

	var title := Label.new()
	title.text = "Engine Sound Maker"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dock.add_child(title)

	# Mode
	var mode_row := HBoxContainer.new()
	var mode_lbl := Label.new()
	mode_lbl.text = "Mode:"
	mode_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_opt = OptionButton.new()
	mode_opt.add_item("Idle", 0)
	mode_opt.add_item("Accelerate / Rev", 1)
	mode_opt.add_item("Engine Braking", 2)
	mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(mode_lbl)
	mode_row.add_child(mode_opt)
	dock.add_child(mode_row)

	# Cylinders
	var cyl_row := HBoxContainer.new()
	var cyl_lbl := Label.new()
	cyl_lbl.text = "Cylinders:"
	cyl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cyl_spin = SpinBox.new()
	cyl_spin.min_value = 1
	cyl_spin.max_value = 12
	cyl_spin.value = 4
	cyl_row.add_child(cyl_lbl)
	cyl_row.add_child(cyl_spin)
	dock.add_child(cyl_row)

	# RPM
	var rpm_hdr := HBoxContainer.new()
	var rl := Label.new()
	rl.text = "RPM:"
	rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rpm_val_lbl = Label.new()
	rpm_val_lbl.text = "900"
	rpm_hdr.add_child(rl)
	rpm_hdr.add_child(rpm_val_lbl)
	dock.add_child(rpm_hdr)

	rpm_slider = _add_slider(dock, 600, 6000, 900, 10)
	rpm_slider.value_changed.connect(func(v): rpm_val_lbl.text = str(int(v)))

	# Bass / Rumble
	bass_slider = _add_labeled_slider(dock, "Bass / Rumble", 0.0, 1.5, 0.75)
	# Exhaust Grit
	grit_slider = _add_labeled_slider(dock, "Exhaust Grit (Distortion)", 0.5, 5.0, 2.2)
	# Mechanical Rattle
	rattle_slider = _add_labeled_slider(dock, "Mechanical Rattle", 0.0, 0.5, 0.12)
	# Braking Pop / Burble
	pop_slider = _add_labeled_slider(dock, "Braking Burble / Pop", 0.0, 1.0, 0.35)

	# Duration
	var dur_row := HBoxContainer.new()
	var dur_lbl := Label.new()
	dur_lbl.text = "Duration (sec):"
	dur_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dur_spin = SpinBox.new()
	dur_spin.min_value = 0.5
	dur_spin.max_value = 10.0
	dur_spin.step = 0.5
	dur_spin.value = 2.5
	dur_row.add_child(dur_lbl)
	dur_row.add_child(dur_spin)
	dock.add_child(dur_row)

	# Save Path
	var path_lbl := Label.new()
	path_lbl.text = "Save Path (.wav):"
	dock.add_child(path_lbl)
	save_path_edit = LineEdit.new()
	save_path_edit.text = "res://engine_idle.wav"
	dock.add_child(save_path_edit)

	# Buttons
	var btn_row := HBoxContainer.new()
	var play_btn := Button.new()
	play_btn.text = "Preview Play"
	play_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play_btn.pressed.connect(_on_preview_pressed)

	var stop_btn := Button.new()
	stop_btn.text = "Stop"
	stop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stop_btn.pressed.connect(_on_stop_pressed)

	btn_row.add_child(play_btn)
	btn_row.add_child(stop_btn)
	dock.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "Generate & Save .WAV"
	save_btn.pressed.connect(_on_save_pressed)
	dock.add_child(save_btn)

	status_lbl = Label.new()
	status_lbl.text = "Ready."
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dock.add_child(status_lbl)

	# Editor Audio Preview Player
	player = AudioStreamPlayer.new()
	add_child(player)

func _add_slider(parent: Control, mn: float, mx: float, val: float, step_v: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.value = val
	s.step = step_v
	parent.add_child(s)
	return s

func _add_labeled_slider(parent: Control, text_label: String, mn: float, mx: float, val: float) -> HSlider:
	var l := Label.new()
	l.text = text_label
	parent.add_child(l)
	return _add_slider(parent, mn, mx, val, 0.05)

func _generate_wav_stream() -> AudioStreamWAV:
	var mode: int = mode_opt.selected
	var cyl: float = float(cyl_spin.value)
	var base_rpm: float = float(rpm_slider.value)
	var bass: float = float(bass_slider.value)
	var grit: float = float(grit_slider.value)
	var rattle: float = float(rattle_slider.value)
	var pop_amt: float = float(pop_slider.value)
	var duration: float = float(dur_spin.value)

	var total_samples: int = int(sample_rate * duration)
	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2) # 16-bit mono

	var phase: float = 0.0
	var sub_phase: float = 0.0
	var pop_timer: float = 0.0
	var pop_env: float = 0.0

	var rng := RandomNumberGenerator.new()
	rng.randomize()

	for i in range(total_samples):
		var t := float(i) / float(sample_rate)
		var progress := float(i) / float(max(total_samples, 1))
		var cur_rpm := base_rpm

		# Mode ke hisaab se RPM curve
		if mode == 1: # Accelerate / Rev
			cur_rpm = lerpf(base_rpm * 0.65, base_rpm * 1.45, progress)
		elif mode == 2: # Engine Braking
			cur_rpm = lerpf(base_rpm * 1.35, base_rpm * 0.55, progress)
			pop_timer -= 1.0 / float(sample_rate)
			if pop_timer <= 0.0:
				if rng.randf() < pop_amt * 0.7:
					pop_env = rng.randf_range(0.5, 1.0)
				pop_timer = rng.randf_range(0.06, 0.22)
			pop_env = maxf(0.0, pop_env - (1.0 / float(sample_rate)) * 16.0)
		else: # Idle (halka natural fluctuation)
			cur_rpm = base_rpm + sin(t * TAU * 1.8) * 18.0 + sin(t * TAU * 4.3) * 8.0

		var freq := (cur_rpm / 60.0) * (cyl * 0.5)
		phase = fmod(phase + freq / float(sample_rate), 1.0)
		sub_phase = fmod(sub_phase + (freq * 0.5) / float(sample_rate), 1.0)

		var saw := phase * 2.0 - 1.0
		var sub := sin(sub_phase * TAU)
		var noise := rng.randf_range(-1.0, 1.0) * rattle
		var pop_sig := pop_env * rng.randf_range(-1.0, 1.0) * 1.4

		var raw := (saw * 0.45 + sub * bass + noise + pop_sig)
		var shaped := tanh(raw * grit) * 0.75

		# Seamless fade at edges taaki loop click na aaye
		var fade := 1.0
		var fade_len := int(sample_rate * 0.04)
		if i < fade_len:
			fade = float(i) / float(fade_len)
		elif i > total_samples - fade_len:
			fade = float(total_samples - i) / float(fade_len)

		var s16 := int(clampf(shaped * fade, -1.0, 1.0) * 32767.0)
		pcm.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.data = pcm
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if mode == 0 else AudioStreamWAV.LOOP_DISABLED
	wav.loop_begin = 0
	wav.loop_end = total_samples
	return wav

func _on_preview_pressed() -> void:
	if not is_instance_valid(player):
		return
	player.stop()
	player.stream = _generate_wav_stream()
	player.play()
	status_lbl.text = "Playing preview..."

func _on_stop_pressed() -> void:
	if is_instance_valid(player):
		player.stop()
	status_lbl.text = "Stopped."

func _on_save_pressed() -> void:
	var path := save_path_edit.text.strip_edges()
	if path == "" or not path.ends_with(".wav"):
		status_lbl.text = "Path .wav par khatam hona chahiye!"
		return
	var wav := _generate_wav_stream()
	var err := wav.save_to_wav(path)
	if err == OK:
		status_lbl.text = "Saved: " + path
		get_editor_interface().get_resource_filesystem().scan()
	else:
		status_lbl.text = "Save failed (code: %d)" % err
