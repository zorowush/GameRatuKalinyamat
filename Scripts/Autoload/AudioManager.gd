extends Node
## Mengelola BGM (.ogg / .mp3 dengan dual-deck true crossfade & seamless loop),
## lapisan Ambient per lokasi, Dynamic Ducking + Low-Pass Filter halus saat dialog/pause,
## serta SFX Polyphony Pool bernuansa pentatonik Jawa dengan dukungan aman Web (HTML5).

signal mute_changed(is_muted: bool)
signal volumes_changed(bgm_volume: float, sfx_volume: float)

const TRACK_ALIASES := {}
const SFX_POOL_SIZE := 6
const DUCK_CLEAR_HZ := 20500.0
const DUCK_DIALOGUE_HZ := 4200.0
const DUCK_PAUSE_HZ := 1600.0

var _bgm_player_a: AudioStreamPlayer
var _bgm_player_b: AudioStreamPlayer
var _bgm_player: AudioStreamPlayer
var _amb_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_index: int = 0
var _sfx_player: AudioStreamPlayer
var _step_player: AudioStreamPlayer

var _bgm_tween: Tween
var _amb_tween: Tween
var _duck_tween: Tween

var _current_bgm_name: String = ""
var _current_amb_name: String = ""
var _web_audio_unlocked: bool = false
var _muted: bool = false
var _synth_sfx: Dictionary = {}
var _duck_reasons: Dictionary = {}
var _duck_bus_db: float = 0.0
var _duck_cutoff_hz: float = DUCK_CLEAR_HZ


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bgm_bus := _resolve_bus_name("BGM")
	var amb_bus := _resolve_bus_name("Ambience")
	var sfx_bus := _resolve_bus_name("SFX")

	_bgm_player_a = AudioStreamPlayer.new()
	_bgm_player_a.name = "BGMPlayerA"
	_bgm_player_a.bus = bgm_bus
	add_child(_bgm_player_a)

	_bgm_player_b = AudioStreamPlayer.new()
	_bgm_player_b.name = "BGMPlayerB"
	_bgm_player_b.bus = bgm_bus
	add_child(_bgm_player_b)

	_bgm_player = _bgm_player_a

	_amb_player = AudioStreamPlayer.new()
	_amb_player.name = "AmbiencePlayer"
	_amb_player.bus = amb_bus
	add_child(_amb_player)

	for i in range(SFX_POOL_SIZE):
		var sp := AudioStreamPlayer.new()
		sp.name = "SFXPlayer%d" % i
		sp.bus = sfx_bus
		add_child(sp)
		_sfx_pool.append(sp)
	_sfx_player = _sfx_pool[0]

	_step_player = AudioStreamPlayer.new()
	_step_player.name = "StepPlayer"
	_step_player.bus = sfx_bus
	add_child(_step_player)

	_muted = bool(GameManager.player_settings.get("muted", false))
	_apply_volumes()
	_apply_duck_values(0.0, DUCK_CLEAR_HZ)
	_build_fallback_sfx()


func _exit_tree() -> void:
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = null
	if _amb_tween != null and _amb_tween.is_valid():
		_amb_tween.kill()
	_amb_tween = null
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = null

	for deck in [_bgm_player_a, _bgm_player_b, _amb_player, _step_player]:
		if deck != null:
			deck.stop()
			deck.stream = null
	_bgm_player = null

	for sp in _sfx_pool:
		if sp != null:
			sp.stop()
			sp.stream = null
	_sfx_pool.clear()
	_sfx_player = null

	_synth_sfx.clear()
	_duck_reasons.clear()
	_apply_duck_values(0.0, DUCK_CLEAR_HZ)


func _resolve_bus_name(bus_name: String) -> StringName:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return StringName(bus_name)
	return &"Master"


func unlock_web_audio() -> void:
	_web_audio_unlocked = true
	if _muted:
		return
	if not _current_bgm_name.is_empty() and _bgm_player != null and not _bgm_player.playing:
		play_bgm(_current_bgm_name)
	if not _current_amb_name.is_empty() and _amb_player != null and not _amb_player.playing:
		play_ambience(_current_amb_name)


func _resolve_bgm_stream(track_name: String) -> AudioStream:
	var candidates: Array[String] = [track_name]
	if TRACK_ALIASES.has(track_name):
		candidates.append(str(TRACK_ALIASES[track_name]))
	for cname in candidates:
		for ext in ["ogg", "mp3"]:
			var path := "res://Assets/Audio/BGM/%s.%s" % [cname, ext]
			var stream := AssetLoader.load_audio_or_null(path)
			if stream != null:
				if stream is AudioStreamMP3:
					(stream as AudioStreamMP3).loop = true
				elif stream is AudioStreamOggVorbis:
					(stream as AudioStreamOggVorbis).loop = true
				return stream
	return null


func _resolve_ambience_stream(amb_name: String) -> AudioStream:
	if amb_name.is_empty():
		return null
	var path := "res://Assets/Audio/Ambience/%s.ogg" % amb_name
	var stream := AssetLoader.load_audio_or_null(path)
	if stream != null and stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	return stream


func _get_inactive_bgm_deck() -> AudioStreamPlayer:
	if _bgm_player == _bgm_player_a:
		return _bgm_player_b
	return _bgm_player_a


func play_bgm(track_name: String) -> void:
	_current_bgm_name = track_name
	if _muted:
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		return

	var stream := _resolve_bgm_stream(track_name)
	if stream == null:
		return

	var target_db := _get_target_bgm_db()
	if AudioServer.get_driver_name() == "Dummy" or DisplayServer.get_name() == "headless":
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		if _bgm_player_b != null:
			_bgm_player_b.stop()
		if _bgm_player_a != null:
			_bgm_player_a.stop()
			_bgm_player_a.stream = stream
			_bgm_player_a.volume_db = target_db
			_bgm_player = _bgm_player_a
		return

	if _bgm_player != null and _bgm_player.stream == stream and _bgm_player.playing:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		var other := _get_inactive_bgm_deck()
		if other != null and other.playing:
			other.stop()
		_bgm_player.volume_db = target_db
		return

	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()

	var outgoing := _bgm_player
	var incoming := _get_inactive_bgm_deck()
	if incoming == null:
		incoming = _bgm_player_a

	if outgoing != null and outgoing.playing:
		incoming.stop()
		incoming.stream = stream
		incoming.volume_db = -36.0
		incoming.play()
		_bgm_player = incoming

		_bgm_tween = create_tween().set_parallel(true)
		_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_bgm_tween.tween_property(incoming, "volume_db", target_db, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_bgm_tween.tween_property(outgoing, "volume_db", -38.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_bgm_tween.chain().tween_callback(func():
			if is_instance_valid(outgoing) and outgoing != _bgm_player:
				outgoing.stop()
		)
	else:
		if _bgm_player == null:
			_bgm_player = _bgm_player_a
		_bgm_player.stop()
		_bgm_player.stream = stream
		_bgm_player.volume_db = -28.0
		_bgm_player.play()
		_bgm_tween = create_tween()
		_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, 0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func stop_bgm() -> void:
	_current_bgm_name = ""
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if _bgm_player_a != null:
		_bgm_player_a.stop()
	if _bgm_player_b != null:
		_bgm_player_b.stop()


func play_ambience(amb_name: String) -> void:
	_current_amb_name = amb_name
	if amb_name.is_empty():
		stop_ambience()
		return
	if _muted:
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		return

	var stream := _resolve_ambience_stream(amb_name)
	if stream == null or _amb_player == null:
		return

	var target_db := _get_target_amb_db()
	if AudioServer.get_driver_name() == "Dummy" or DisplayServer.get_name() == "headless":
		if _amb_tween != null and _amb_tween.is_valid():
			_amb_tween.kill()
		_amb_player.stop()
		_amb_player.stream = stream
		_amb_player.volume_db = target_db
		return

	if _amb_player.stream == stream and _amb_player.playing:
		if _amb_tween != null and _amb_tween.is_valid():
			_amb_tween.kill()
		_amb_player.volume_db = target_db
		return

	if _amb_tween != null and _amb_tween.is_valid():
		_amb_tween.kill()

	_amb_player.stop()
	_amb_player.stream = stream
	_amb_player.volume_db = -36.0
	_amb_player.play()
	_amb_tween = create_tween()
	_amb_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_amb_tween.tween_property(_amb_player, "volume_db", target_db, 0.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func stop_ambience() -> void:
	_current_amb_name = ""
	if _amb_tween != null and _amb_tween.is_valid():
		_amb_tween.kill()
	if _amb_player == null:
		return
	if AudioServer.get_driver_name() == "Dummy" or DisplayServer.get_name() == "headless" or not _amb_player.playing:
		_amb_player.stop()
		return
	_amb_tween = create_tween()
	_amb_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_amb_tween.tween_property(_amb_player, "volume_db", -38.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_amb_tween.tween_callback(func():
		if is_instance_valid(_amb_player) and _current_amb_name.is_empty():
			_amb_player.stop()
	)


func set_ducking(reason: String, active: bool) -> void:
	if reason.is_empty():
		return
	if active:
		_duck_reasons[reason] = true
	else:
		_duck_reasons.erase(reason)
	_update_duck_targets()


func clear_ducking() -> void:
	if _duck_reasons.is_empty():
		return
	_duck_reasons.clear()
	_update_duck_targets()


func is_ducked() -> bool:
	return not _duck_reasons.is_empty()


func _update_duck_targets() -> void:
	var target_db := 0.0
	var target_hz := DUCK_CLEAR_HZ
	if _duck_reasons.has("pause"):
		target_db = -6.5
		target_hz = DUCK_PAUSE_HZ
	elif _duck_reasons.has("dialogue") or _duck_reasons.has("modal"):
		target_db = -4.5
		target_hz = DUCK_DIALOGUE_HZ

	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()

	if AudioServer.get_driver_name() == "Dummy" or DisplayServer.get_name() == "headless":
		_apply_duck_values(target_db, target_hz)
		return

	var start_db := _duck_bus_db
	var start_hz := _duck_cutoff_hz
	_duck_tween = create_tween()
	_duck_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_duck_tween.tween_method(func(t: float):
		var db_val := lerpf(start_db, target_db, t)
		var hz_val := lerpf(start_hz, target_hz, t)
		_apply_duck_values(db_val, hz_val)
	, 0.0, 1.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _apply_duck_values(db_val: float, cutoff_val: float) -> void:
	_duck_bus_db = db_val
	_duck_cutoff_hz = cutoff_val
	var bgm_bus := AudioServer.get_bus_index("BGM")
	if bgm_bus < 0:
		return
	AudioServer.set_bus_volume_db(bgm_bus, db_val)
	if AudioServer.get_bus_effect_count(bgm_bus) > 0:
		var eff := AudioServer.get_bus_effect(bgm_bus, 0)
		if eff is AudioEffectLowPassFilter:
			(eff as AudioEffectLowPassFilter).cutoff_hz = cutoff_val


func _resolve_sfx_stream(sfx_name: String) -> AudioStream:
	var stream: AudioStream = null
	var ogg_path := "res://Assets/Audio/SFX/sfx_%s.ogg" % sfx_name
	var wav_path := "res://Assets/Audio/SFX/sfx_%s.wav" % sfx_name
	stream = AssetLoader.load_audio_or_null(ogg_path)
	if stream == null:
		stream = AssetLoader.load_audio_or_null(wav_path)
	if stream == null and _synth_sfx.has(sfx_name):
		stream = _synth_sfx[sfx_name]
	return stream


func play_sfx(sfx_name: String, pitch_scale: float = -1.0) -> void:
	if _muted or get_sfx_volume() <= 0.001 or _sfx_pool.is_empty():
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		_web_audio_unlocked = true

	var stream := _resolve_sfx_stream(sfx_name)
	if stream == null:
		return

	var sp: AudioStreamPlayer = _sfx_pool[_sfx_pool_index]
	_sfx_pool_index = (_sfx_pool_index + 1) % _sfx_pool.size()
	_sfx_player = sp

	var resolved_pitch := 1.0
	if pitch_scale > 0.0:
		resolved_pitch = clampf(pitch_scale, 0.7, 1.5)
	elif sfx_name == "click" or sfx_name == "correct" or sfx_name == "wrong":
		resolved_pitch = randf_range(0.97, 1.03)

	sp.stop()
	sp.stream = stream
	sp.pitch_scale = resolved_pitch
	_apply_volumes()
	if AudioServer.get_driver_name() != "Dummy":
		sp.play()


func play_step_sfx(on_wood: bool) -> void:
	if _muted or get_sfx_volume() <= 0.001 or _step_player == null:
		return
	if AudioServer.get_driver_name() == "Dummy" or DisplayServer.get_name() == "headless":
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		return

	var sfx_name := "step_wood" if on_wood else "step_stone"
	var stream := _resolve_sfx_stream(sfx_name)
	if stream == null:
		return

	_step_player.stop()
	_step_player.stream = stream
	_step_player.pitch_scale = randf_range(0.94, 1.06)
	_apply_volumes()
	_step_player.play()


func set_muted(muted: bool) -> void:
	_muted = muted
	GameManager.player_settings["muted"] = _muted
	GameManager.save_game()
	if _muted:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		if _bgm_player_a != null:
			_bgm_player_a.stop()
		if _bgm_player_b != null:
			_bgm_player_b.stop()
		if _amb_tween != null and _amb_tween.is_valid():
			_amb_tween.kill()
		if _amb_player != null:
			_amb_player.stop()
	else:
		if not _current_bgm_name.is_empty():
			play_bgm(_current_bgm_name)
		if not _current_amb_name.is_empty():
			play_ambience(_current_amb_name)
	mute_changed.emit(_muted)


func toggle_mute() -> bool:
	set_muted(not _muted)
	return _muted


func is_muted() -> bool:
	return _muted


func get_bgm_volume() -> float:
	return clampf(float(GameManager.player_settings.get("bgm_volume", 0.7)), 0.0, 1.0)


func get_sfx_volume() -> float:
	return clampf(float(GameManager.player_settings.get("sfx_volume", 0.85)), 0.0, 1.0)


func set_bgm_volume(linear_vol: float, persist: bool = true) -> void:
	var clamped := clampf(linear_vol, 0.0, 1.0)
	GameManager.player_settings["bgm_volume"] = clamped
	if clamped > 0.01 and _muted:
		set_muted(false)
	if not _muted:
		if _bgm_player != null and _bgm_player.playing:
			if _bgm_tween != null and _bgm_tween.is_valid():
				_bgm_tween.kill()
			_bgm_player.volume_db = _get_target_bgm_db()
		if _amb_player != null and _amb_player.playing:
			if _amb_tween != null and _amb_tween.is_valid():
				_amb_tween.kill()
			_amb_player.volume_db = _get_target_amb_db()
	if persist:
		GameManager.save_game()
	volumes_changed.emit(get_bgm_volume(), get_sfx_volume())


func set_sfx_volume(linear_vol: float, persist: bool = true) -> void:
	var clamped := clampf(linear_vol, 0.0, 1.0)
	GameManager.player_settings["sfx_volume"] = clamped
	if clamped > 0.01 and _muted:
		set_muted(false)
	_apply_volumes()
	if persist:
		GameManager.save_game()
	volumes_changed.emit(get_bgm_volume(), get_sfx_volume())


func _get_target_bgm_db() -> float:
	var bgm_lin := get_bgm_volume()
	if bgm_lin <= 0.001:
		return -80.0
	return linear_to_db(bgm_lin)


func _get_target_amb_db() -> float:
	var amb_lin := get_bgm_volume() * 0.58
	if amb_lin <= 0.001:
		return -80.0
	return linear_to_db(amb_lin)


func _apply_volumes() -> void:
	var sfx_lin := get_sfx_volume()
	var sfx_db := -80.0 if sfx_lin <= 0.001 else linear_to_db(sfx_lin)
	var step_db := -80.0 if sfx_lin <= 0.001 else linear_to_db(sfx_lin * 0.45)
	if _bgm_player != null:
		_bgm_player.volume_db = _get_target_bgm_db()
	if _amb_player != null:
		_amb_player.volume_db = _get_target_amb_db()
	for sp in _sfx_pool:
		if sp != null:
			sp.volume_db = sfx_db
	if _step_player != null:
		_step_player.volume_db = step_db


func _build_fallback_sfx() -> void:
	# Interval pentatonik Jawa (Slendro hangat) dengan amplop bilah saron, gender & gong keraton
	_synth_sfx["click"] = _make_percussive_wav([528.0], 0.055, 0.22, 5.2)
	_synth_sfx["correct"] = _make_percussive_wav([440.0, 528.0, 660.0], 0.115, 0.26, 3.8)
	_synth_sfx["wrong"] = _make_gong_thud_wav()
	_synth_sfx["archive"] = _make_percussive_wav([528.0, 660.0, 880.0], 0.13, 0.26, 3.2)
	_synth_sfx["badge"] = _make_percussive_wav([440.0, 528.0, 660.0, 880.0, 1056.0], 0.135, 0.28, 2.9)
	_synth_sfx["step_stone"] = _make_step_wav(false)
	_synth_sfx["step_wood"] = _make_step_wav(true)
	_synth_sfx["map_toggle"] = _make_map_toggle_wav()


func _make_step_wav(is_wood: bool) -> AudioStreamWAV:
	var sample_rate := 22050
	var duration := 0.042 if is_wood else 0.032
	var total_samples := maxi(1, int(roundf(float(sample_rate) * duration)))
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)

	for i in range(total_samples):
		var t := float(i) / float(sample_rate)
		var progress := float(i) / float(total_samples)
		var attack := minf(1.0, progress * 18.0)
		var wave := 0.0
		if is_wood:
			var freq := lerpf(155.0, 105.0, progress)
			var env := attack * exp(-progress * 8.2)
			wave = (sin(TAU * freq * t) * 0.66 + sin(TAU * 285.0 * t) * 0.34) * 0.24 * env
		else:
			var freq := lerpf(190.0, 92.0, progress)
			var env := attack * exp(-progress * 11.0)
			var tap := sin(TAU * 430.0 * t) * exp(-progress * 18.0) * 0.22
			wave = (sin(TAU * freq * t) * 0.78 + tap) * 0.20 * env
		var s16 := int(clampf(wave, -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav


func _make_map_toggle_wav() -> AudioStreamWAV:
	var sample_rate := 22050
	var duration := 0.068
	var total_samples := maxi(1, int(roundf(float(sample_rate) * duration)))
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1559
	var lp := 0.0

	for i in range(total_samples):
		var t := float(i) / float(sample_rate)
		var progress := float(i) / float(total_samples)
		var attack := minf(1.0, progress * 16.0)
		var env := attack * exp(-progress * 5.8)
		lp = lp * 0.82 + rng.randf_range(-1.0, 1.0) * 0.18
		var parchment := lp * exp(-progress * 9.0) * 0.32
		var freq := 660.0 if progress < 0.45 else 880.0
		var chime := (sin(TAU * freq * t) * 0.68 + sin(TAU * freq * 2.0 * t) * 0.20) * 0.20
		var sample_val := (chime + parchment) * env
		var s16 := int(clampf(sample_val, -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav


func _make_gong_thud_wav() -> AudioStreamWAV:
	var sample_rate := 22050
	var freqs := [220.0, 176.0]
	var samples_per_note := int(sample_rate * 0.145)
	var total_samples := samples_per_note * freqs.size()
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)

	var idx := 0
	for f in freqs:
		var freq := float(f)
		for i in range(samples_per_note):
			var t := float(i) / float(sample_rate)
			var progress := float(i) / float(maxi(1, samples_per_note))
			var attack := minf(1.0, progress * 12.0)
			var env := attack * exp(-progress * 4.4)
			var wave := (
				sin(TAU * freq * t) * 0.62
				+ sin(TAU * freq * 1.48 * t) * 0.24
				+ sin(TAU * freq * 0.5 * t) * 0.14
			)
			var s16 := int(clampf(wave * 0.25 * env, -1.0, 1.0) * 32767.0)
			bytes.encode_s16(idx * 2, s16)
			idx += 1

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav


func _make_percussive_wav(freqs: Array, note_duration: float, amplitude: float, decay_rate: float = 3.8) -> AudioStreamWAV:
	var sample_rate := 22050
	var samples_per_note := int(sample_rate * note_duration)
	var total_samples := samples_per_note * freqs.size()
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)

	var idx := 0
	for f in freqs:
		var freq := float(f)
		for i in range(samples_per_note):
			var t := float(i) / float(sample_rate)
			var progress := float(i) / float(maxi(1, samples_per_note))
			var attack := minf(1.0, progress * 14.0)
			var decay := exp(-progress * decay_rate)
			var env := attack * decay
			# Fundamental + overtone perunggu gamelan hangat (2x & 2.98x detuned ringan)
			var wave := (
				sin(TAU * freq * t) * 0.72
				+ sin(TAU * freq * 2.0 * t) * 0.19
				+ sin(TAU * freq * 2.98 * t) * 0.09
			)
			var sample_val := wave * amplitude * env
			var s16 := int(clampf(sample_val, -1.0, 1.0) * 32767.0)
			bytes.encode_s16(idx * 2, s16)
			idx += 1

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav
