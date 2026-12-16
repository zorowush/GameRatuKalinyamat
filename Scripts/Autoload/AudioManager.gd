extends Node
## Mengelola BGM (.ogg / .mp3 dengan loop & fade mulus) serta SFX (file audio atau
## nada sintetis bernuansa pentatonik Jawa) dengan dukungan aman Web (HTML5).

signal mute_changed(is_muted: bool)
signal volumes_changed(bgm_volume: float, sfx_volume: float)

const TRACK_ALIASES := {
	"bgm_level3": "bgm_cutscene",
}

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _step_player: AudioStreamPlayer
var _bgm_tween: Tween
var _current_bgm_name: String = ""
var _web_audio_unlocked: bool = false
var _muted: bool = false
var _synth_sfx: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	add_child(_bgm_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SFXPlayer"
	add_child(_sfx_player)

	_step_player = AudioStreamPlayer.new()
	_step_player.name = "StepPlayer"
	add_child(_step_player)

	_muted = bool(GameManager.player_settings.get("muted", false))
	_apply_volumes()
	_build_fallback_sfx()


func _exit_tree() -> void:
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = null
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	if _sfx_player != null:
		_sfx_player.stop()
		_sfx_player.stream = null
	if _step_player != null:
		_step_player.stop()
		_step_player.stream = null
	_synth_sfx.clear()


func unlock_web_audio() -> void:
	_web_audio_unlocked = true
	if not _current_bgm_name.is_empty() and not _bgm_player.playing and not _muted:
		play_bgm(_current_bgm_name)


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


func play_bgm(track_name: String) -> void:
	_current_bgm_name = track_name
	if _muted:
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		return

	var stream := _resolve_bgm_stream(track_name)
	if stream == null:
		return
	if _bgm_player.stream == stream and _bgm_player.playing:
		# Batalkan crossfade lama yang mungkin akan mengganti ke lagu lain
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
			_bgm_player.volume_db = _get_target_bgm_db()
		return

	var target_db := _get_target_bgm_db()
	if AudioServer.get_driver_name() == "Dummy" or DisplayServer.get_name() == "headless":
		_bgm_player.stop()
		_bgm_player.stream = stream
		_bgm_player.volume_db = target_db
		return

	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()

	if _bgm_player.playing:
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", -28.0, 0.30)
		_bgm_tween.tween_callback(func():
			if is_instance_valid(_bgm_player):
				_bgm_player.stop()
				_bgm_player.stream = stream
				_bgm_player.volume_db = -24.0
				_bgm_player.play()
		)
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, 0.45)
	else:
		_bgm_player.stream = stream
		_bgm_player.volume_db = -24.0
		_bgm_player.play()
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, 0.45)


func stop_bgm() -> void:
	_current_bgm_name = ""
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if _bgm_player != null:
		_bgm_player.stop()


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


func play_sfx(sfx_name: String) -> void:
	if _muted or get_sfx_volume() <= 0.001:
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		_web_audio_unlocked = true

	var stream := _resolve_sfx_stream(sfx_name)
	if stream == null:
		return

	_sfx_player.stop()
	_sfx_player.stream = stream
	_apply_volumes()
	if AudioServer.get_driver_name() != "Dummy":
		_sfx_player.play()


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
	_apply_volumes()
	_step_player.play()


func set_muted(muted: bool) -> void:
	_muted = muted
	GameManager.player_settings["muted"] = _muted
	GameManager.save_game()
	if _muted:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_player.stop()
	elif not _current_bgm_name.is_empty():
		play_bgm(_current_bgm_name)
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
	if not _muted and _bgm_player != null and _bgm_player.playing:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_player.volume_db = _get_target_bgm_db()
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


func _apply_volumes() -> void:
	var sfx_lin := get_sfx_volume()
	var sfx_db := -80.0 if sfx_lin <= 0.001 else linear_to_db(sfx_lin)
	var step_db := -80.0 if sfx_lin <= 0.001 else linear_to_db(sfx_lin * 0.45)
	if _bgm_player != null:
		_bgm_player.volume_db = _get_target_bgm_db()
	if _sfx_player != null:
		_sfx_player.volume_db = sfx_db
	if _step_player != null:
		_step_player.volume_db = step_db


func _build_fallback_sfx() -> void:
	# Interval pentatonik Jawa (Slendro hangat) dengan amplop percussive seperti bilah saron/kayu
	_synth_sfx["click"] = _make_percussive_wav([528.0], 0.055, 0.22)
	_synth_sfx["correct"] = _make_percussive_wav([440.0, 528.0, 660.0], 0.11, 0.28)
	_synth_sfx["wrong"] = _make_percussive_wav([264.0, 220.0], 0.14, 0.25)
	_synth_sfx["archive"] = _make_percussive_wav([528.0, 660.0, 880.0], 0.11, 0.26)
	_synth_sfx["badge"] = _make_percussive_wav([440.0, 528.0, 660.0, 880.0, 1056.0], 0.12, 0.30)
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
			# Ketukan papan kayu dermaga yang berongga dan hangat (0.042s)
			var freq := lerpf(155.0, 105.0, progress)
			var env := attack * exp(-progress * 8.2)
			wave = (sin(TAU * freq * t) * 0.66 + sin(TAU * 285.0 * t) * 0.34) * 0.24 * env
		else:
			# Langkah lembut di atas batu keraton (0.032s)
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
	var duration := 0.055
	var total_samples := maxi(1, int(roundf(float(sample_rate) * duration)))
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)

	for i in range(total_samples):
		var t := float(i) / float(sample_rate)
		var progress := float(i) / float(total_samples)
		var attack := minf(1.0, progress * 16.0)
		var env := attack * exp(-progress * 6.5)
		var freq := 660.0 if progress < 0.45 else 880.0
		var chime := sin(TAU * freq * t) * 0.72 + sin(TAU * freq * 2.0 * t) * 0.20
		var crisp := sin(TAU * 1760.0 * t) * exp(-progress * 14.0) * 0.14
		var sample_val := (chime + crisp) * 0.22 * env
		var s16 := int(clampf(sample_val, -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav


func _make_percussive_wav(freqs: Array, note_duration: float, amplitude: float) -> AudioStreamWAV:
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
			var decay := exp(-progress * 3.8)
			var env := attack * decay
			# Fundamental + overtone lembut agar terdengar seperti bilah logam/kayu bukan beep polos
			var wave := sin(TAU * freq * t) * 0.78 + sin(TAU * freq * 2.0 * t) * 0.16 + sin(TAU * freq * 3.0 * t) * 0.06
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
