extends Control
## Tantangan 2C: Bongkar Muat Rempah Dermaga Jepara.
## Mini-game arkade menangkap komoditas niaga commenda dari derek pelabuhan & kapal jung abad XVI,
## menghindari muatan rusak (karung basah air laut & kayu lapuk), dengan kombo Slendro x1..x3.

signal challenge_completed(success: bool)
signal challenge_closed()

const DATA_PATH := "res://Data/Historical_Data/level2_spice_catch.json"
const STEP_ID := "l2_challenge_spice"
const PLAYFIELD_DEFAULT_SIZE := Vector2(920.0, 450.0)
const BASKET_HALF_WIDTH := 56.0
const BASKET_HEIGHT := 34.0
const BASKET_SPEED := 640.0
const CRANE_Y := 34.0

var _data: Dictionary = {}
var _commodities: Array[Dictionary] = []
var _hazards: Array[Dictionary] = []

var _duration_seconds: float = 45.0
var _target_score: int = 160
var _max_durability: int = 3
var _completion_bonus: int = 35

var _time_left: float = 45.0
var _score: int = 0
var _durability: int = 3
var _streak: int = 0
var _combo: int = 1
var _best_combo: int = 1
var _caught_count: int = 0
var _game_ended: bool = false
var _game_won: bool = false
var _bonus_awarded: bool = false
# Tetap true setelah pemain pernah menang, walau sesi berikutnya kalah atau ditutup
var _won_once: bool = false
var _waiting_to_start: bool = true
var _countdown_timer: float = 0.0
var _hud_last_secs: int = -1
var _hud_last_combo: int = -1
var _hud_last_dur: int = -1

var _anim_time: float = 0.0
var _spawn_timer: float = 0.45
var _crane_x: float = 460.0
var _crane_prev_x: float = 460.0
var _crane_swing: float = 0.0
var _crane_dir: float = 1.0
var _crane_speed: float = 215.0
var _crane_turn_timer: float = 1.8
var _basket_x: float = 460.0
var _basket_prev_x: float = 460.0
var _basket_tilt: float = 0.0
var _basket_flash_timer: float = 0.0
var _basket_flash_color: Color = Color.WHITE
var _mouse_control_active: bool = false
var _mouse_target_x: float = 460.0
var _active_touch_id: int = -1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _falling_items: Array[Dictionary] = []
var _floating_texts: Array[Dictionary] = []
var _next_preview_item: Dictionary = {}
var _next_preview_is_hazard: bool = false

var _timer_label: Label
var _score_label: Label
var _combo_panel: PanelContainer
var _combo_label: Label
var _durability_icons: Array[Control] = []
var _playfield: Control
var _ticker_badge_panel: PanelContainer
var _ticker_badge_label: Label
var _ticker_label: Label

var _summary_overlay: Control
var _summary_title: Label
var _summary_body: RichTextLabel
var _summary_retry_btn: Button
var _summary_close_btn: Button
var _summary_confirm_btn: Button
var _start_overlay: Control
var _start_btn: Button
var _countdown_label: Label


func _ready() -> void:
	_rng.randomize()
	theme = AssetLoader.build_theme()
	_load_config()
	_build_ui()
	_reset_session()


func _load_config() -> void:
	var loaded: Variant = AssetLoader.load_json_file(DATA_PATH)
	_data = loaded if loaded is Dictionary else {}
	_duration_seconds = float(_data.get("duration_seconds", 45))
	_target_score = int(_data.get("target_score", 160))
	_max_durability = maxi(1, int(_data.get("max_durability", 3)))
	_completion_bonus = int(_data.get("completion_bonus_score", 35))

	_commodities.clear()
	var raw_comm: Variant = _data.get("commodities", [])
	if raw_comm is Array:
		for item in raw_comm:
			if item is Dictionary:
				_commodities.append(item)
	if _commodities.is_empty():
		_commodities.append({
			"id": "cengkih_pala",
			"name": "Cengkih & Pala Maluku",
			"short_label": "Rempah",
			"points": 15,
			"historical_note": "Pedagang commenda Jepara menukar beras Jawa dengan cengkih dan pala Maluku.",
			"source_tag": "FAKTA",
			"reference": "Hayati dkk. (2000) (S1)",
		})

	_hazards.clear()
	var raw_haz: Variant = _data.get("hazards", [])
	if raw_haz is Array:
		for item in raw_haz:
			if item is Dictionary:
				_hazards.append(item)
	if _hazards.is_empty():
		_hazards.append({
			"id": "karung_basah",
			"name": "Karung Basah Air Laut",
			"short_label": "Karung Basah",
			"damage": 1,
			"historical_note": "Rembesan air laut berisiko merusak mutu muatan bongkar di dermaga.",
			"source_tag": "FIKSI GAME",
			"reference": "Simulasi bongkar muat berdasarkan konteks maritim Hayati dkk. (2000) (S1)",
		})


func _reset_session(auto_start: bool = false) -> void:
	_time_left = _duration_seconds
	_score = 0
	_durability = _max_durability
	_streak = 0
	_combo = 1
	_best_combo = 1
	_caught_count = 0
	_game_ended = false
	_game_won = false
	_waiting_to_start = not auto_start
	_countdown_timer = 1.2 if (auto_start and DisplayServer.get_name() != "headless") else 0.0
	_spawn_timer = 0.40
	_falling_items.clear()
	_floating_texts.clear()

	var pw: float = _get_playfield_size().x
	_crane_x = pw * 0.5
	_crane_prev_x = _crane_x
	_crane_swing = 0.0
	_crane_dir = 1.0
	_crane_speed = 215.0
	_crane_turn_timer = 1.5
	_basket_x = pw * 0.5
	_basket_prev_x = _basket_x
	_mouse_target_x = _basket_x
	_mouse_control_active = false
	_active_touch_id = -1
	_basket_tilt = 0.0
	_basket_flash_timer = 0.0
	_hud_last_secs = -1
	_hud_last_combo = -1
	_hud_last_dur = -1

	_roll_next_drop_preview()
	_update_hud_labels()
	_set_ticker(
		str(_data.get("source_tag", "FAKTA")),
		_extract_source_code(str(_data.get("reference", "S1"))),
		str(_data.get("instruction", "Tangkap komoditas kapal jung dan hindari muatan rusak!"))
	)
	if _summary_overlay != null:
		_summary_overlay.visible = false
	if _start_overlay != null:
		_start_overlay.visible = _waiting_to_start
	if _countdown_label != null:
		_countdown_label.visible = _countdown_timer > 0.0
	if _playfield != null:
		_playfield.queue_redraw()


func _get_playfield_size() -> Vector2:
	if _playfield != null and _playfield.size.x >= 200.0 and _playfield.size.y >= 150.0:
		return _playfield.size
	return PLAYFIELD_DEFAULT_SIZE


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_time += delta

	if _game_ended:
		if _playfield != null:
			_playfield.queue_redraw()
		return

	var psize: Vector2 = _get_playfield_size()
	var pw: float = psize.x
	var ph: float = psize.y

	if _waiting_to_start:
		_crane_x = pw * 0.5 + sin(_anim_time * 0.9) * 110.0
		_crane_swing = sin(_anim_time * 2.1) * 0.06
		if _playfield != null:
			_playfield.queue_redraw()
		return

	if _countdown_timer > 0.0:
		_countdown_timer = maxf(0.0, _countdown_timer - delta)
		if _countdown_label != null:
			if _countdown_timer > 0.0:
				var num := clampi(ceili(_countdown_timer / 0.4), 1, 3)
				_countdown_label.text = str(num)
				_countdown_label.visible = true
			else:
				_countdown_label.visible = false
		_crane_x = pw * 0.5 + sin(_anim_time * 1.1) * 90.0
		_crane_swing = sin(_anim_time * 2.4) * 0.06
		var cd_move: float = 0.0
		if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			cd_move -= 1.0
		if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			cd_move += 1.0
		if absf(cd_move) > 0.01:
			_mouse_control_active = false
			_basket_x = clampf(_basket_x + cd_move * BASKET_SPEED * delta, BASKET_HALF_WIDTH + 14.0, pw - BASKET_HALF_WIDTH - 14.0)
		elif _mouse_control_active:
			_basket_x = clampf(lerpf(_basket_x, _mouse_target_x, minf(1.0, delta * 24.0)), BASKET_HALF_WIDTH + 14.0, pw - BASKET_HALF_WIDTH - 14.0)
		if _playfield != null:
			_playfield.queue_redraw()
		return

	_time_left = maxf(0.0, _time_left - delta)

	# Gerakkan derek kayu pelabuhan di rel atas
	_crane_turn_timer -= delta
	if _crane_turn_timer <= 0.0:
		_crane_turn_timer = _rng.randf_range(1.1, 2.5)
		if _rng.randf() < 0.38:
			_crane_dir *= -1.0
		_crane_speed = _rng.randf_range(185.0, 275.0)

	_crane_prev_x = _crane_x
	_crane_x += _crane_dir * _crane_speed * delta
	var crane_margin: float = 74.0
	if _crane_x <= crane_margin:
		_crane_x = crane_margin
		_crane_dir = 1.0
	elif _crane_x >= pw - crane_margin:
		_crane_x = pw - crane_margin
		_crane_dir = -1.0
	var crane_vx: float = (_crane_x - _crane_prev_x) / maxf(0.001, delta)
	var target_swing: float = clampf(-crane_vx * 0.00048, -0.16, 0.16) + sin(_anim_time * 3.1) * 0.055
	_crane_swing = lerpf(_crane_swing, target_swing, minf(1.0, delta * 9.0))

	# Kontrol keranjang (A/D, Panah Kiri/Kanan, Mouse X, atau Sentuh-Geser HP)
	var move_dir: float = 0.0
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_dir -= 1.0
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_dir += 1.0

	_basket_prev_x = _basket_x
	if absf(move_dir) > 0.01:
		_mouse_control_active = false
		_basket_x += move_dir * BASKET_SPEED * delta
	elif _mouse_control_active:
		_basket_x = lerpf(_basket_x, _mouse_target_x, minf(1.0, delta * 24.0))

	_basket_x = clampf(_basket_x, BASKET_HALF_WIDTH + 14.0, pw - BASKET_HALF_WIDTH - 14.0)
	var vx: float = (_basket_x - _basket_prev_x) / maxf(0.001, delta)
	_basket_tilt = lerpf(_basket_tilt, clampf(vx * 0.00025, -0.14, 0.14), minf(1.0, delta * 14.0))

	if _basket_flash_timer > 0.0:
		_basket_flash_timer = maxf(0.0, _basket_flash_timer - delta)

	# Spawn komoditas / bahaya dari derek
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_from_crane()
		var progress: float = 1.0 - (_time_left / maxf(1.0, _duration_seconds))
		_spawn_timer = lerpf(0.92, 0.58, progress)

	# Perbarui benda jatuh & deteksi tangkapan keranjang
	var basket_y: float = ph - 52.0
	var catch_top: float = basket_y - 20.0
	var catch_bottom: float = basket_y + 18.0
	var remaining: Array[Dictionary] = []

	for item in _falling_items:
		var iy: float = float(item.get("y", 0.0)) + float(item.get("speed", 210.0)) * delta
		var ix: float = float(item.get("x", 0.0))
		var rot: float = float(item.get("rot", 0.0)) + float(item.get("rot_speed", 0.0)) * delta
		item["y"] = iy
		item["rot"] = rot

		var is_haz: bool = bool(item.get("is_hazard", false))
		var data_dict: Dictionary = item.get("data", {})

		if iy >= catch_top and iy <= catch_bottom and absf(ix - _basket_x) <= BASKET_HALF_WIDTH + 10.0:
			_handle_catch(data_dict, is_haz, Vector2(ix, basket_y - 22.0))
			if _game_ended:
				break
			continue

		if iy > ph + 28.0:
			if not is_haz and _streak > 0:
				_streak = 0
				_combo = 1
			continue

		remaining.append(item)

	if not _game_ended:
		_falling_items = remaining

	# Perbarui teks skor melayang
	var active_floats: Array[Dictionary] = []
	for ft in _floating_texts:
		var age: float = float(ft.get("age", 0.0)) + delta
		var life: float = float(ft.get("life", 0.95))
		if age < life:
			ft["age"] = age
			ft["y"] = float(ft.get("y", 0.0)) - 42.0 * delta
			active_floats.append(ft)
	_floating_texts = active_floats

	if not _game_ended and _time_left <= 0.0:
		_finish_game(_score >= _target_score)
	else:
		_update_hud_labels()

	if _playfield != null:
		_playfield.queue_redraw()


func _roll_next_drop_preview() -> void:
	var hazard_chance: float = 0.24
	if _rng.randf() < hazard_chance and not _hazards.is_empty():
		_next_preview_is_hazard = true
		var h_idx: int = _rng.randi_range(0, _hazards.size() - 1)
		_next_preview_item = _hazards[h_idx]
	else:
		_next_preview_is_hazard = false
		_next_preview_item = _pick_weighted_commodity()


func _pick_weighted_commodity() -> Dictionary:
	if _commodities.is_empty():
		return {}
	var roll: float = _rng.randf()
	if _commodities.size() >= 4:
		if roll < 0.34:
			return _commodities[1] # Beras +10
		elif roll < 0.62:
			return _commodities[2] # Kayu Jati +12
		elif roll < 0.88:
			return _commodities[0] # Cengkih & Pala +15
		else:
			return _commodities[3] # Peti Kontrak Commenda +25
	var idx: int = _rng.randi_range(0, _commodities.size() - 1)
	return _commodities[idx]


func _spawn_from_crane() -> void:
	var item_dict: Dictionary = _next_preview_item
	var is_haz: bool = _next_preview_is_hazard
	var speed: float = _rng.randf_range(190.0, 245.0)
	if str(item_dict.get("id", "")) == "peti_commenda":
		speed = _rng.randf_range(235.0, 275.0)
	elif is_haz:
		speed = _rng.randf_range(205.0, 260.0)

	_falling_items.append({
		"x": _crane_x,
		"y": CRANE_Y + 34.0,
		"speed": speed,
		"rot": _rng.randf_range(-0.12, 0.12),
		"rot_speed": _rng.randf_range(-0.9, 0.9),
		"is_hazard": is_haz,
		"data": item_dict,
	})
	_roll_next_drop_preview()


func _handle_catch(item_data: Dictionary, is_hazard: bool, world_pos: Vector2) -> void:
	var tag: String = str(item_data.get("source_tag", "FAKTA")).to_upper()
	var ref_code: String = _extract_source_code(str(item_data.get("reference", "S1")))
	var note: String = str(item_data.get("historical_note", ""))
	_set_ticker(tag, ref_code, note)

	if is_hazard:
		var dmg: int = maxi(1, int(item_data.get("damage", 1)))
		_durability = maxi(0, _durability - dmg)
		_streak = 0
		_combo = 1
		_basket_flash_timer = 0.28
		_basket_flash_color = AssetLoader.COLOR_ERROR
		AudioManager.play_sfx("wrong")
		_spawn_floating_text("-%d Ketahanan!" % dmg, world_pos, Color("#FF9C8A"))
		_update_hud_labels()
		if _durability <= 0:
			_finish_game(false)
		return

	_streak += 1
	if _streak >= 4:
		_combo = 3
	elif _streak >= 2:
		_combo = 2
	else:
		_combo = 1
	_best_combo = maxi(_best_combo, _combo)

	var base_pts: int = maxi(1, int(item_data.get("points", 10)))
	var gained: int = base_pts * _combo
	_score += gained
	_caught_count += 1
	_basket_flash_timer = 0.22
	_basket_flash_color = Color("#F9DF8C")

	var item_id: String = str(item_data.get("id", ""))
	var combo_pitch: float = 1.0 + float(_combo - 1) * 0.07
	if item_id == "peti_commenda" or _combo >= 3:
		AudioManager.play_sfx("badge", combo_pitch)
	elif _combo == 2:
		AudioManager.play_sfx("archive", combo_pitch)
	else:
		AudioManager.play_sfx("correct", combo_pitch)

	var label_txt: String = "+%d" % gained if _combo == 1 else "+%d (x%d!)" % [gained, _combo]
	var col: Color = Color("#8AF0B2") if _combo >= 2 else Color("#F9DF8C")
	_spawn_floating_text(label_txt, world_pos, col)
	_update_hud_labels()

	if _score >= _target_score:
		_finish_game(true)


func _spawn_floating_text(txt: String, pos: Vector2, col: Color) -> void:
	_floating_texts.append({
		"text": txt,
		"x": pos.x,
		"y": pos.y,
		"color": col,
		"age": 0.0,
		"life": 0.90,
	})


func _finish_game(won: bool) -> void:
	if _game_ended:
		return
	_game_ended = true
	_game_won = won
	_active_touch_id = -1
	_falling_items.clear()

	var awarded_now: int = 0
	if won:
		_won_once = true
		AudioManager.play_sfx("badge")
		if not _bonus_awarded and not GameManager.scored_challenges.has(STEP_ID):
			_bonus_awarded = true
			GameManager.scored_challenges[STEP_ID] = true
			if GameManager.has_method("add_score"):
				GameManager.call("add_score", _completion_bonus, "Tantangan 2C Bongkar Muat Rempah")
			else:
				GameManager.total_score += _completion_bonus
				GameManager.score_changed.emit(GameManager.total_score, _completion_bonus, "Tantangan 2C Bongkar Muat Rempah")
				GameManager.save_game()
			awarded_now = _completion_bonus
	else:
		AudioManager.play_sfx("wrong")

	_update_hud_labels()
	_show_summary_modal(won, awarded_now)


func _show_summary_modal(won: bool, awarded_bonus: int) -> void:
	if _summary_overlay == null:
		return
	_summary_overlay.visible = true
	if won:
		_summary_title.text = "BONGKAR MUAT DERMAGA BERHASIL!"
		_summary_title.add_theme_color_override("font_color", Color("#F9DF8C"))
		var bonus_note: String = "+%d Poin Skor Sejarah tercatat!" % awarded_bonus if awarded_bonus > 0 else "Bonus skor tantangan sudah tercatat."
		_summary_body.text = (
			"[center]Muatan kapal jung abad XVI telah dibongkar dengan sigap di Dermaga Jepara.\n\n"
			+ "[b]Skor Muatan:[/b] %d / %d   •   [b]Kombo Terbaik:[/b] x%d   •   [b]Sisa Ketahanan:[/b] %d / %d\n"
			+ "[color=#8AF0B2][b]%s[/b][/color][/center]"
		) % [_score, _target_score, _best_combo, _durability, _max_durability, bonus_note]
		_summary_retry_btn.text = "Main Lagi"
		_summary_retry_btn.icon = AssetLoader.get_ui_icon("retry", Color("#FFF7E6"))
		_summary_close_btn.visible = false
		_summary_confirm_btn.visible = true
	else:
		_summary_title.text = "BONGKAR MUAT BELUM TUNTAS"
		_summary_title.add_theme_color_override("font_color", Color("#FF9C8A"))
		var cause: String = "Ketahanan keranjang rotan habis terkena muatan rusak." if _durability <= 0 else "Waktu bongkar muat habis sebelum target %d poin tercapai." % _target_score
		if _won_once:
			cause += "\n[color=#8AF0B2]Kemenangan sebelumnya tetap tersimpan. Tekan Selesai untuk melanjutkan.[/color]"
		_summary_body.text = (
			"[center]%s\n\n"
			+ "[b]Skor Muatan:[/b] %d / %d   •   [b]Kombo Terbaik:[/b] x%d\n"
			+ "[i]Tips: Bidik Peti Kontrak Commenda (+25) & Cengkih-Pala (+15) secara beruntun untuk mengaktifkan kombo x2 dan x3![/i][/center]"
		) % [cause, _score, _target_score, _best_combo]
		_summary_retry_btn.text = "Coba Lagi"
		_summary_retry_btn.icon = AssetLoader.get_ui_icon("retry", Color("#FFF7E6"))
		_summary_close_btn.visible = not _won_once
		_summary_confirm_btn.visible = _won_once


func simulate_catch_item_for_test(is_hazard: bool) -> void:
	_waiting_to_start = false
	_countdown_timer = 0.0
	if _start_overlay != null:
		_start_overlay.visible = false
	if _game_ended:
		return
	var psize: Vector2 = _get_playfield_size()
	var pos: Vector2 = Vector2(_basket_x, psize.y - 56.0)
	if is_hazard:
		var haz: Dictionary = _hazards[0] if not _hazards.is_empty() else {"id": "karung_basah", "damage": 1, "source_tag": "FIKSI GAME", "reference": "S1", "historical_note": "Uji bahaya"}
		_handle_catch(haz, true, pos)
	else:
		var comm: Dictionary = _commodities[0] if not _commodities.is_empty() else {"id": "cengkih_pala", "points": 15, "source_tag": "FAKTA", "reference": "S1", "historical_note": "Uji komoditas"}
		_handle_catch(comm, false, pos)


func force_win_for_test() -> void:
	_waiting_to_start = false
	_countdown_timer = 0.0
	if _start_overlay != null:
		_start_overlay.visible = false
	_score = maxi(_score, _target_score)
	if not _game_ended:
		_finish_game(true)


func _on_start_pressed() -> void:
	AudioManager.play_sfx("click")
	AudioManager.play_bgm("bgm_minigame")
	_waiting_to_start = false
	_countdown_timer = 1.2 if DisplayServer.get_name() != "headless" else 0.0
	if _start_overlay != null:
		_start_overlay.visible = false
	if _countdown_label != null:
		_countdown_label.text = "3"
		_countdown_label.visible = (_countdown_timer > 0.0)


func _on_win_confirm_pressed() -> void:
	AudioManager.play_sfx("click")
	challenge_completed.emit(true)


func _on_retry_pressed() -> void:
	AudioManager.play_sfx("click")
	AudioManager.play_bgm("bgm_minigame")
	_reset_session(true)


func _update_hud_labels() -> void:
	if _timer_label == null:
		return
	var secs: int = maxi(0, ceili(_time_left))
	_score_label.text = "Skor: %d / %d" % [_score, _target_score]

	# Hanya perbarui teks/gaya saat nilainya berubah (hemat performa di HP & Web)
	if secs != _hud_last_secs:
		_hud_last_secs = secs
		_timer_label.text = "Waktu: %dd" % secs
		var timer_col: Color = Color("#FF9C8A") if secs <= 10 else Color("#F5DFAA")
		_timer_label.add_theme_color_override("font_color", timer_col)

	if _combo != _hud_last_combo:
		_hud_last_combo = _combo
		_combo_label.text = "Kombo x%d" % _combo
		var combo_bg: Color = Color("#2C3B31")
		var combo_border: Color = AssetLoader.COLOR_GOLD_MUTED
		if _combo == 2:
			combo_bg = Color("#6D4A16")
			combo_border = AssetLoader.COLOR_GOLD
		elif _combo >= 3:
			combo_bg = AssetLoader.COLOR_SUCCESS
			combo_border = Color("#F9DF8C")
		_combo_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(combo_bg, combo_border, 10, 1, 5))

	if _durability != _hud_last_dur:
		_hud_last_dur = _durability
		for i in range(_durability_icons.size()):
			var icon_ctrl: Control = _durability_icons[i]
			icon_ctrl.set_meta("active", i < _durability)
			icon_ctrl.queue_redraw()


func _extract_source_code(ref_text: String) -> String:
	for code in ["S1", "S2", "S3", "S4"]:
		if ref_text.contains(code):
			return code
	return "S1"


func _set_ticker(tag: String, ref_code: String, note_text: String) -> void:
	if _ticker_badge_label == null or _ticker_label == null:
		return
	var upper_tag: String = tag.to_upper()
	_ticker_badge_label.text = "%s • %s" % [upper_tag, ref_code]
	_ticker_badge_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(upper_tag))
	_ticker_label.text = note_text


func _on_playfield_gui_input(event: InputEvent) -> void:
	if _game_ended or _waiting_to_start:
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			_active_touch_id = st.index
			_mouse_control_active = true
			_mouse_target_x = st.position.x
			if _playfield != null:
				_playfield.accept_event()
		elif st.index == _active_touch_id:
			_active_touch_id = -1
			if _playfield != null:
				_playfield.accept_event()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if _active_touch_id == -1 or sd.index == _active_touch_id:
			_active_touch_id = sd.index
			_mouse_control_active = true
			_mouse_target_x = sd.position.x
			if _playfield != null:
				_playfield.accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		_mouse_control_active = true
		_mouse_target_x = mm.position.x
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_mouse_control_active = true
			_mouse_target_x = mb.position.x


func _draw_durability_icon(icon_ctrl: Control) -> void:
	var is_active: bool = bool(icon_ctrl.get_meta("active", true))
	var w: float = icon_ctrl.size.x
	var h: float = icon_ctrl.size.y
	var cx: float = w * 0.5
	var cy: float = h * 0.5
	var body_col: Color = Color("#D99B43") if is_active else Color("#3E342D")
	var rim_col: Color = Color("#F8DF95") if is_active else Color("#6B5B4E")
	var line_col: Color = Color("#5A3516") if is_active else Color("#241C16")

	# Ikon keranjang muatan kecil
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(cx - 9.0, cy - 4.0),
		Vector2(cx + 9.0, cy - 4.0),
		Vector2(cx + 6.5, cy + 8.0),
		Vector2(cx - 6.5, cy + 8.0),
	])
	icon_ctrl.draw_colored_polygon(pts, body_col)
	icon_ctrl.draw_polyline(pts + PackedVector2Array([pts[0]]), line_col, 1.5)
	icon_ctrl.draw_rect(Rect2(cx - 10.5, cy - 7.0, 21.0, 4.0), rim_col)
	icon_ctrl.draw_rect(Rect2(cx - 10.5, cy - 7.0, 21.0, 4.0), line_col, false, 1.2)
	if not is_active:
		icon_ctrl.draw_line(Vector2(cx - 7.0, cy - 7.0), Vector2(cx + 7.0, cy + 8.0), AssetLoader.COLOR_ERROR, 2.0)


func _draw_playfield() -> void:
	if _playfield == null:
		return
	var psize: Vector2 = _get_playfield_size()
	var pw: float = psize.x
	var ph: float = psize.y

	# 1. Langit senja keemasan abad XVI, matahari terbenam, awan bergerak & siluet Gunung Muria
	_draw_sunset_sky_and_muria(pw, ph)

	# 2. Perairan laut pelabuhan berombak pirus & kilau senja
	_draw_harbor_water_back(pw, ph)

	# 3. Kapal Jung Jawa multi-geladak Abad XVI dengan layar tanja & panji merah-emas (0 salib)
	_draw_jung_ship(ph)

	# 4. Puncak gelombang pirus di garis lambung & buih pantai
	_draw_harbor_water_crests(pw, ph)

	# 5. Dermaga kayu jati Jepara & tiang tambat
	_draw_harbor_dock(pw, ph)

	# 6. Balok derek kayu pelabuhan, katrol, tali berayun, kait besi & pratinjau muatan berikutnya
	_draw_harbor_crane(pw, ph)

	# 7. Benda jatuh (komoditas & muatan rusak) beroutline sepia gelap #261810
	for item in _falling_items:
		var ix: float = float(item.get("x", 0.0))
		var iy: float = float(item.get("y", 0.0))
		var rot: float = float(item.get("rot", 0.0))
		var is_haz: bool = bool(item.get("is_hazard", false))
		var data_dict: Dictionary = item.get("data", {})
		_draw_falling_item(Vector2(ix, iy), rot, is_haz, data_dict, 1.0, true)

	# 8. Keranjang rotan pemain di dermaga + aura & partikel kombo x2/x3
	_draw_woven_basket(Vector2(_basket_x, ph - 52.0))

	# 9. Teks skor melayang
	var f_ui: Font = AssetLoader.get_font_display(true)
	for ft in _floating_texts:
		var age: float = float(ft.get("age", 0.0))
		var life: float = maxf(0.1, float(ft.get("life", 0.9)))
		var alpha: float = clampf(1.0 - (age / life), 0.0, 1.0)
		var fcol: Color = ft.get("color", Color.WHITE)
		fcol.a = alpha
		var fpos: Vector2 = Vector2(float(ft.get("x", 0.0)) - 70.0, float(ft.get("y", 0.0)))
		var txt: String = str(ft.get("text", ""))
		_playfield.draw_string(f_ui, fpos + Vector2(1, 1), txt, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 18, Color(0.05, 0.03, 0.02, alpha))
		_playfield.draw_string(f_ui, fpos, txt, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 18, fcol)


func _draw_sunset_sky_and_muria(pw: float, ph: float) -> void:
	var sky_h: float = ph - 78.0
	var stops: Array[Color] = [
		Color("#182A3A"),
		Color("#2B4B5C"),
		Color("#6B5B50"),
		Color("#C17843"),
		Color("#ECAF5E"),
	]
	var bands: int = 26
	var band_h: float = sky_h / float(bands)
	for bi in range(bands):
		var t: float = float(bi) / float(bands - 1)
		var scaled: float = t * float(stops.size() - 1)
		var idx: int = mini(stops.size() - 2, int(floor(scaled)))
		var frac: float = scaled - float(idx)
		var c: Color = stops[idx].lerp(stops[idx + 1], frac)
		_playfield.draw_rect(Rect2(0.0, float(bi) * band_h, pw, band_h + 1.5), c)

	# Matahari senja keemasan di sisi kanan cakrawala
	var sun_pos: Vector2 = Vector2(pw * 0.74, sky_h - 38.0)
	_playfield.draw_circle(sun_pos, 118.0, Color(0.98, 0.78, 0.40, 0.10))
	_playfield.draw_circle(sun_pos, 76.0, Color(0.99, 0.82, 0.44, 0.18))
	_playfield.draw_circle(sun_pos, 44.0, Color(1.0, 0.88, 0.54, 0.34))
	_playfield.draw_circle(sun_pos, 26.0, Color(1.0, 0.94, 0.74, 0.82))

	# Awan senja Nusantara bergerak perlahan
	var cloud_specs: Array = [
		[110.0, 62.0, 1.05, 8.0],
		[395.0, 88.0, 0.82, 5.5],
		[650.0, 52.0, 1.15, 7.0],
		[840.0, 102.0, 0.90, 4.5],
	]
	for cs in cloud_specs:
		var base_x: float = float(cs[0])
		var cy: float = float(cs[1])
		var sc: float = float(cs[2])
		var spd: float = float(cs[3])
		var cx: float = fposmod(base_x + _anim_time * spd, pw + 220.0) - 110.0
		_draw_sunset_cloud(Vector2(cx, cy), sc)

	# Lapisan jauh pegunungan Gunung Muria
	var far_muria: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, sky_h),
		Vector2(0.0, sky_h - 48.0),
		Vector2(95.0, sky_h - 76.0),
		Vector2(185.0, sky_h - 58.0),
		Vector2(305.0, sky_h - 102.0),
		Vector2(415.0, sky_h - 68.0),
		Vector2(540.0, sky_h - 116.0),
		Vector2(665.0, sky_h - 62.0),
		Vector2(795.0, sky_h - 82.0),
		Vector2(pw, sky_h - 54.0),
		Vector2(pw, sky_h),
	])
	_playfield.draw_colored_polygon(far_muria, Color(0.22, 0.27, 0.30, 0.58))

	# Lapisan dekat tanjung & lereng Gunung Muria + garis cahaya senja
	var near_ridge: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, sky_h),
		Vector2(0.0, sky_h - 30.0),
		Vector2(140.0, sky_h - 56.0),
		Vector2(265.0, sky_h - 36.0),
		Vector2(445.0, sky_h - 74.0),
		Vector2(595.0, sky_h - 34.0),
		Vector2(745.0, sky_h - 46.0),
		Vector2(860.0, sky_h - 24.0),
		Vector2(pw, sky_h - 38.0),
		Vector2(pw, sky_h),
	])
	_playfield.draw_colored_polygon(near_ridge, Color(0.11, 0.17, 0.19, 0.86))
	var rim_pts: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, sky_h - 30.0),
		Vector2(140.0, sky_h - 56.0),
		Vector2(265.0, sky_h - 36.0),
		Vector2(445.0, sky_h - 74.0),
		Vector2(595.0, sky_h - 34.0),
		Vector2(745.0, sky_h - 46.0),
		Vector2(860.0, sky_h - 24.0),
		Vector2(pw, sky_h - 38.0),
	])
	_playfield.draw_polyline(rim_pts, Color(0.86, 0.62, 0.36, 0.36), 1.6)


func _draw_sunset_cloud(pos: Vector2, sc: float) -> void:
	# Awan senja Nusantara berlapis halus tanpa irisan lingkaran tumpang-tindih
	var base_pts: PackedVector2Array = PackedVector2Array([
		pos + Vector2(-42.0 * sc, 5.0 * sc),
		pos + Vector2(-34.0 * sc, -4.0 * sc),
		pos + Vector2(-18.0 * sc, -7.0 * sc),
		pos + Vector2(-4.0 * sc, -14.0 * sc),
		pos + Vector2(15.0 * sc, -12.0 * sc),
		pos + Vector2(28.0 * sc, -4.0 * sc),
		pos + Vector2(44.0 * sc, 2.0 * sc),
		pos + Vector2(40.0 * sc, 8.0 * sc),
		pos + Vector2(-38.0 * sc, 8.0 * sc),
	])
	_playfield.draw_colored_polygon(base_pts, Color(0.72, 0.50, 0.43, 0.28))
	var lit_pts: PackedVector2Array = PackedVector2Array([
		pos + Vector2(-32.0 * sc, 1.0 * sc),
		pos + Vector2(-18.0 * sc, -6.0 * sc),
		pos + Vector2(-4.0 * sc, -13.0 * sc),
		pos + Vector2(14.0 * sc, -11.0 * sc),
		pos + Vector2(27.0 * sc, -3.0 * sc),
		pos + Vector2(36.0 * sc, 2.0 * sc),
		pos + Vector2(-28.0 * sc, 2.0 * sc),
	])
	_playfield.draw_colored_polygon(lit_pts, Color(0.99, 0.87, 0.68, 0.30))


func _draw_harbor_water_back(pw: float, ph: float) -> void:
	var water_top: float = ph - 82.0
	_playfield.draw_rect(Rect2(0.0, water_top, pw, 48.0), Color("#0F3B49"))
	_playfield.draw_rect(Rect2(0.0, water_top + 14.0, pw, 34.0), Color("#165363"))
	# Pantulan cahaya matahari senja di air sisi kanan
	var sun_x: float = pw * 0.74
	for ri in range(6):
		var ry: float = water_top + 6.0 + float(ri) * 6.5
		var half_w: float = 44.0 - float(ri) * 4.5 + sin(_anim_time * 2.3 + float(ri)) * 6.0
		var rx_shift: float = sin(_anim_time * 1.8 + float(ri) * 1.1) * 5.0
		_playfield.draw_line(
			Vector2(sun_x - half_w + rx_shift, ry),
			Vector2(sun_x + half_w + rx_shift, ry),
			Color(0.99, 0.83, 0.46, 0.28 - float(ri) * 0.03),
			2.2
		)


func _draw_harbor_water_crests(pw: float, ph: float) -> void:
	var water_top: float = ph - 74.0
	var layer_colors: Array[Color] = [
		Color(0.11, 0.42, 0.49, 0.65),
		Color(0.16, 0.52, 0.59, 0.55),
		Color(0.24, 0.64, 0.70, 0.40),
	]
	for li in range(3):
		var base_y: float = water_top + float(li) * 11.0
		var poly: PackedVector2Array = PackedVector2Array()
		var crest_pts: PackedVector2Array = PackedVector2Array()
		var step: float = 28.0
		var x: float = 0.0
		while x <= pw + step:
			var cx: float = minf(x, pw)
			var wy: float = base_y + sin(cx * 0.032 + _anim_time * (2.1 + float(li) * 0.45) + float(li) * 1.7) * 3.2
			poly.append(Vector2(cx, wy))
			crest_pts.append(Vector2(cx, wy))
			x += step
		poly.append(Vector2(pw, ph - 34.0))
		poly.append(Vector2(0.0, ph - 34.0))
		_playfield.draw_colored_polygon(poly, layer_colors[li])
		_playfield.draw_polyline(crest_pts, Color(0.75, 0.96, 0.98, 0.34 - float(li) * 0.06), 1.6)


func _draw_harbor_dock(pw: float, ph: float) -> void:
	var dock_y: float = ph - 38.0
	_playfield.draw_rect(Rect2(0.0, dock_y, pw, 38.0), Color("#4A2C19"))
	_playfield.draw_rect(Rect2(0.0, dock_y, pw, 7.0), Color("#7E5130"))
	_playfield.draw_line(Vector2(0.0, dock_y), Vector2(pw, dock_y), Color("#261810"), 2.0)
	_playfield.draw_line(Vector2(0.0, dock_y + 7.0), Vector2(pw, dock_y + 7.0), Color("#261810"), 1.5)
	for px in range(0, int(pw), 46):
		_playfield.draw_line(Vector2(float(px), dock_y), Vector2(float(px), ph), Color("#261810"), 2.0)
		_playfield.draw_line(Vector2(float(px) + 3.0, dock_y + 2.0), Vector2(float(px) + 3.0, dock_y + 6.0), Color("#9E6C42"), 1.2)
	for post_x in [72.0, 272.0, 472.0, 672.0, 858.0]:
		_playfield.draw_rect(Rect2(post_x - 7.0, dock_y - 10.0, 14.0, 48.0), Color("#3D2314"))
		_playfield.draw_rect(Rect2(post_x - 7.0, dock_y - 10.0, 14.0, 48.0), Color("#261810"), false, 1.8)
		_playfield.draw_rect(Rect2(post_x - 8.5, dock_y - 12.0, 17.0, 5.0), Color("#6D4325"))
		_playfield.draw_circle(Vector2(post_x, dock_y - 3.0), 3.0, AssetLoader.COLOR_GOLD)


func _draw_jung_ship(ph: float) -> void:
	var ship_origin: Vector2 = Vector2(146.0, ph - 74.0 + sin(_anim_time * 1.6) * 2.6)
	var pitch: float = sin(_anim_time * 1.15) * 0.016
	var outline: Color = Color("#261810")
	_playfield.draw_set_transform(ship_origin, pitch, Vector2.ONE)

	# Lambung Jung Jawa multi-geladak (berujung haluan lancip di kanan, buritan tinggi di kiri)
	var hull_low: PackedVector2Array = PackedVector2Array([
		Vector2(-114.0, -34.0),
		Vector2(44.0, -30.0),
		Vector2(108.0, -52.0),
		Vector2(84.0, 10.0),
		Vector2(-92.0, 12.0),
	])
	_playfield.draw_colored_polygon(hull_low, Color("#4D2A17"))
	_playfield.draw_polyline(hull_low + PackedVector2Array([hull_low[0]]), outline, 2.2)

	# Papan geladak atas & lis emas kerajaan
	var gunwale: PackedVector2Array = PackedVector2Array([
		Vector2(-114.0, -34.0),
		Vector2(44.0, -30.0),
		Vector2(108.0, -52.0),
		Vector2(100.0, -40.0),
		Vector2(42.0, -21.0),
		Vector2(-108.0, -24.0),
	])
	_playfield.draw_colored_polygon(gunwale, Color("#734224"))
	_playfield.draw_line(Vector2(-106.0, -21.0), Vector2(42.0, -18.0), Color("#D4A24C"), 2.0)
	_playfield.draw_line(Vector2(42.0, -18.0), Vector2(98.0, -38.0), Color("#D4A24C"), 2.0)

	# Cucur haluan miring (bowsprit tanpa bentuk salib)
	_playfield.draw_line(Vector2(96.0, -48.0), Vector2(128.0, -64.0), outline, 5.0)
	_playfield.draw_line(Vector2(96.0, -48.0), Vector2(128.0, -64.0), Color("#7B4A2A"), 2.8)

	# Anjungan buritan bertingkat (stern castle) dengan jendela lentera hangat
	_playfield.draw_rect(Rect2(-112.0, -62.0, 56.0, 28.0), Color("#5E341D"))
	_playfield.draw_rect(Rect2(-112.0, -62.0, 56.0, 28.0), outline, false, 2.0)
	_playfield.draw_rect(Rect2(-116.0, -68.0, 62.0, 7.0), Color("#854E2B"))
	_playfield.draw_rect(Rect2(-116.0, -68.0, 62.0, 7.0), outline, false, 1.8)
	for wx in [-102.0, -86.0, -70.0]:
		_playfield.draw_rect(Rect2(wx, -52.0, 8.0, 10.0), Color("#F6C35A"))
		_playfield.draw_rect(Rect2(wx, -52.0, 8.0, 10.0), outline, false, 1.2)

	# Tali temali miring antar tiang (diagonal stays, nol siluet salib)
	_playfield.draw_line(Vector2(-32.0, -168.0), Vector2(126.0, -62.0), Color(0.24, 0.15, 0.10, 0.65), 1.3)
	_playfield.draw_line(Vector2(-32.0, -168.0), Vector2(-108.0, -66.0), Color(0.24, 0.15, 0.10, 0.65), 1.3)
	_playfield.draw_line(Vector2(34.0, -142.0), Vector2(126.0, -62.0), Color(0.24, 0.15, 0.10, 0.65), 1.3)

	# 3 Tiang & Layar Tanja miring khas Nusantara + Panji merah-emas berkibar
	var masts: Array = [
		[-82.0, 96.0, 42.0],
		[-28.0, 146.0, 68.0],
		[34.0, 120.0, 54.0],
	]
	for mast_data in masts:
		var mx: float = float(mast_data[0])
		var mh: float = float(mast_data[1])
		var sw: float = float(mast_data[2])
		var base_mast_y: float = -66.0 if mx < -60.0 else -32.0
		var top_y: float = base_mast_y - mh

		_playfield.draw_line(Vector2(mx, base_mast_y), Vector2(mx, top_y), outline, 5.2)
		_playfield.draw_line(Vector2(mx, base_mast_y), Vector2(mx, top_y), Color("#633A20"), 3.0)

		# Layar Tanja miring (trapesium/paralelogram bersudut ~20 derajat, nol salib)
		var p_tl: Vector2 = Vector2(mx - sw * 0.30, top_y + 16.0)
		var p_tr: Vector2 = Vector2(mx + sw * 0.72, top_y + 30.0)
		var p_br: Vector2 = Vector2(mx + sw * 0.58, base_mast_y - 16.0)
		var p_bl: Vector2 = Vector2(mx - sw * 0.24, base_mast_y - 26.0)
		var sail: PackedVector2Array = PackedVector2Array([p_tl, p_tr, p_br, p_bl])
		_playfield.draw_colored_polygon(sail, Color(0.93, 0.86, 0.73, 0.88))
		# Sisi terang tertimpa senja
		var sail_lit: PackedVector2Array = PackedVector2Array([
			p_tl.lerp(p_tr, 0.42),
			p_tr,
			p_br,
			p_bl.lerp(p_br, 0.45),
		])
		_playfield.draw_colored_polygon(sail_lit, Color(0.99, 0.87, 0.67, 0.48))
		# Garis bilah bambu layar tanja
		for ri in [0.33, 0.66]:
			var l_pt: Vector2 = p_tl.lerp(p_bl, float(ri))
			var r_pt: Vector2 = p_tr.lerp(p_br, float(ri))
			_playfield.draw_line(l_pt, r_pt, Color(0.56, 0.39, 0.22, 0.65), 1.4)
		_playfield.draw_polyline(sail + PackedVector2Array([p_tl]), outline, 1.8)

		# Panji merah-emas Jepara di puncak tiang
		var wave_dx: float = sin(_anim_time * 3.8 + mx * 0.1) * 3.2
		var flag: PackedVector2Array = PackedVector2Array([
			Vector2(mx, top_y),
			Vector2(mx + 26.0, top_y + 3.0 + wave_dx),
			Vector2(mx + 20.0, top_y + 7.5 + wave_dx * 0.7),
			Vector2(mx + 26.0, top_y + 12.0 + wave_dx),
			Vector2(mx, top_y + 13.0),
		])
		_playfield.draw_colored_polygon(flag, Color("#A8241C"))
		_playfield.draw_polyline(flag + PackedVector2Array([flag[0]]), Color("#F4C860"), 1.3)

	_playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_harbor_crane(pw: float, ph: float) -> void:
	var outline: Color = Color("#261810")
	# Tiang penyangga kanan & kiri + penyiku kayu diagonal
	_playfield.draw_rect(Rect2(pw - 38.0, 18.0, 18.0, ph - 56.0), Color("#462A18"))
	_playfield.draw_rect(Rect2(pw - 38.0, 18.0, 18.0, ph - 56.0), outline, false, 2.0)
	_playfield.draw_rect(Rect2(24.0, 18.0, 14.0, 36.0), Color("#462A18"))
	_playfield.draw_rect(Rect2(24.0, 18.0, 14.0, 36.0), outline, false, 2.0)
	# Penopang miring sudut (diagonal brace)
	_playfield.draw_line(Vector2(pw - 38.0, 62.0), Vector2(pw - 76.0, 30.0), outline, 8.0)
	_playfield.draw_line(Vector2(pw - 38.0, 62.0), Vector2(pw - 76.0, 30.0), Color("#5E3921"), 5.0)
	_playfield.draw_line(Vector2(38.0, 50.0), Vector2(68.0, 30.0), outline, 7.0)
	_playfield.draw_line(Vector2(38.0, 50.0), Vector2(68.0, 30.0), Color("#5E3921"), 4.2)

	# Balok lintasan kayu jati + rel besi atas
	_playfield.draw_rect(Rect2(20.0, 18.0, pw - 40.0, 12.0), Color("#633C23"))
	_playfield.draw_rect(Rect2(20.0, 18.0, pw - 40.0, 4.0), Color("#855533"))
	_playfield.draw_rect(Rect2(20.0, 18.0, pw - 40.0, 12.0), outline, false, 2.0)

	# Troli katrol kayu & kuningan meluncur di rel atas
	_playfield.draw_rect(Rect2(_crane_x - 25.0, 13.0, 50.0, 21.0), Color("#7D4D29"))
	_playfield.draw_rect(Rect2(_crane_x - 25.0, 13.0, 50.0, 21.0), outline, false, 2.0)
	for wheel_dx in [-14.0, 14.0]:
		var wc: Vector2 = Vector2(_crane_x + float(wheel_dx), 23.5)
		_playfield.draw_circle(wc, 5.2, Color("#E5B456"))
		_playfield.draw_arc(wc, 5.2, 0.0, TAU, 16, outline, 1.5)
		_playfield.draw_circle(wc, 1.8, outline)

	# Tali tambang & bandul kait besi yang berayun membawa pratinjau komoditas berikutnya
	var pivot: Vector2 = Vector2(_crane_x, 34.0)
	var rope_len: float = 24.0
	var hook_pos: Vector2 = pivot + Vector2(sin(_crane_swing) * rope_len, cos(_crane_swing) * rope_len)
	_playfield.draw_line(pivot, hook_pos, outline, 4.0)
	_playfield.draw_line(pivot, hook_pos, Color("#DFC89C"), 2.2)

	_playfield.draw_arc(hook_pos + Vector2(0.0, 4.0), 5.5, -0.2, PI * 1.45, 14, outline, 4.0)
	_playfield.draw_arc(hook_pos + Vector2(0.0, 4.0), 5.5, -0.2, PI * 1.45, 14, Color("#AEB9C0"), 2.2)
	_playfield.draw_circle(hook_pos, 3.0, AssetLoader.COLOR_GOLD)

	if not _game_ended and not _next_preview_item.is_empty():
		var preview_pos: Vector2 = hook_pos + Vector2(sin(_crane_swing) * 10.0, 19.0)
		_draw_falling_item(preview_pos, _crane_swing * 0.65, _next_preview_is_hazard, _next_preview_item, 0.68, false)


func _draw_falling_item(
	pos: Vector2,
	rot: float,
	is_hazard: bool,
	item_data: Dictionary,
	scale_factor: float = 1.0,
	show_label: bool = true
) -> void:
	var outline: Color = Color("#261810")
	var item_id: String = str(item_data.get("id", ""))
	_playfield.draw_set_transform(pos, rot, Vector2(scale_factor, scale_factor))

	if is_hazard:
		var haz_rim: Color = Color("#E8473C")
		if item_id == "kayu_lapuk":
			# Papan kayu lapuk retak berserpih + bingkai bahaya merah
			var plank: PackedVector2Array = PackedVector2Array([
				Vector2(-24.0, -9.0),
				Vector2(20.0, -11.0),
				Vector2(25.0, -2.0),
				Vector2(21.0, 9.0),
				Vector2(-21.0, 11.0),
				Vector2(-25.0, 1.0),
			])
			_playfield.draw_colored_polygon(plank, Color("#574A41"))
			_playfield.draw_colored_polygon(PackedVector2Array([
				Vector2(-22.0, -7.0), Vector2(18.0, -9.0), Vector2(18.0, -2.0), Vector2(-22.0, -1.0)
			]), Color("#716257"))
			_playfield.draw_circle(Vector2(10.0, 2.0), 5.0, Color(0.24, 0.30, 0.22, 0.65))
			_playfield.draw_polyline(PackedVector2Array([
				Vector2(-15.0, -6.0), Vector2(-4.0, 2.0), Vector2(8.0, -4.0), Vector2(17.0, 4.0)
			]), outline, 2.0)
			_playfield.draw_polyline(plank + PackedVector2Array([plank[0]]), haz_rim, 2.4)
			_playfield.draw_polyline(plank + PackedVector2Array([plank[0]]), outline, 1.2)
		else:
			# Karung basah gelap berair + tetes air biru + bingkai bahaya merah
			var sack: PackedVector2Array = PackedVector2Array([
				Vector2(-11.0, -16.0),
				Vector2(11.0, -16.0),
				Vector2(19.0, -2.0),
				Vector2(17.0, 14.0),
				Vector2(-17.0, 14.0),
				Vector2(-19.0, -2.0),
			])
			_playfield.draw_colored_polygon(sack, Color("#304652"))
			_playfield.draw_colored_polygon(PackedVector2Array([
				Vector2(-14.0, 0.0), Vector2(13.0, 3.0), Vector2(16.0, 13.0), Vector2(-16.0, 13.0)
			]), Color("#1E2D36"))
			_playfield.draw_polyline(sack + PackedVector2Array([sack[0]]), haz_rim, 2.4)
			_playfield.draw_polyline(sack + PackedVector2Array([sack[0]]), outline, 1.2)
			_playfield.draw_line(Vector2(-11.0, -11.0), Vector2(11.0, -11.0), Color("#5E7A88"), 2.0)
			var drop_shift: float = fposmod(_anim_time * 12.0, 5.0)
			for drop_x in [-8.0, 7.0]:
				var dy: float = 17.0 + drop_shift
				_playfield.draw_circle(Vector2(float(drop_x), dy), 3.0, Color("#70D2ED"))
				_playfield.draw_arc(Vector2(float(drop_x), dy), 3.0, 0.0, TAU, 12, outline, 1.0)

		# Lencana segitiga peringatan merah dengan tanda seru (nol salib)
		var warn_tri: PackedVector2Array = PackedVector2Array([
			Vector2(0.0, -8.0),
			Vector2(8.0, 7.0),
			Vector2(-8.0, 7.0),
		])
		_playfield.draw_colored_polygon(warn_tri, Color("#E8473C"))
		_playfield.draw_polyline(warn_tri + PackedVector2Array([warn_tri[0]]), outline, 1.4)
		_playfield.draw_line(Vector2(0.0, -3.5), Vector2(0.0, 2.0), Color("#FFF4DE"), 2.0)
		_playfield.draw_circle(Vector2(0.0, 4.5), 1.2, Color("#FFF4DE"))
	else:
		match item_id:
			"peti_commenda":
				# Peti Kontrak Commenda berbingkai kuningan emas + kilau bintang (+25)
				_playfield.draw_circle(Vector2.ZERO, 26.0, Color(0.99, 0.84, 0.36, 0.22))
				_playfield.draw_rect(Rect2(-21.0, -15.0, 42.0, 30.0), Color("#6E381B"))
				_playfield.draw_rect(Rect2(-21.0, -15.0, 42.0, 11.0), Color("#944D27"))
				_playfield.draw_rect(Rect2(-19.0, -13.0, 38.0, 3.0), Color("#B86D40"))
				_playfield.draw_rect(Rect2(-21.0, -15.0, 42.0, 30.0), outline, false, 2.2)
				# Sabuk kuningan emas & kunci peti
				_playfield.draw_rect(Rect2(-21.0, -5.0, 42.0, 5.0), Color("#E6B54E"))
				_playfield.draw_rect(Rect2(-15.0, -15.0, 4.0, 30.0), Color("#E6B54E"))
				_playfield.draw_rect(Rect2(11.0, -15.0, 4.0, 30.0), Color("#E6B54E"))
				_playfield.draw_rect(Rect2(-21.0, -5.0, 42.0, 5.0), outline, false, 1.3)
				_playfield.draw_circle(Vector2(0.0, -2.5), 5.5, Color("#FFF0B0"))
				_playfield.draw_arc(Vector2(0.0, -2.5), 5.5, 0.0, TAU, 16, outline, 1.4)
				# Kilau bintang 4-ujung
				var sp_pulse: float = 0.75 + 0.25 * sin(_anim_time * 5.0)
				_draw_sparkle_star(Vector2(-19.0, -17.0), 5.0 * sp_pulse, Color("#FFF2AE"))
				_draw_sparkle_star(Vector2(19.0, -16.0), 4.2 * sp_pulse, Color("#FFF2AE"))
			"kayu_jati":
				# Ikatan 3 gelondong kayu jati Lasem dengan serat cincin kayu (+12)
				for log_y in [-6.0, 5.0]:
					_playfield.draw_rect(Rect2(-22.0, float(log_y) - 6.0, 44.0, 12.0), Color("#865228"))
					_playfield.draw_rect(Rect2(-20.0, float(log_y) - 4.5, 40.0, 3.5), Color("#A66B3A"))
					_playfield.draw_rect(Rect2(-22.0, float(log_y) - 6.0, 44.0, 12.0), outline, false, 1.8)
				_playfield.draw_rect(Rect2(-20.0, -12.0, 40.0, 10.0), Color("#945C2F"))
				_playfield.draw_rect(Rect2(-20.0, -12.0, 40.0, 10.0), outline, false, 1.8)
				# Penampang cincin kayu jati di sisi kiri
				for end_pos in [Vector2(-17.0, -7.0), Vector2(-19.0, 5.0)]:
					_playfield.draw_circle(end_pos, 5.5, Color("#D8A66A"))
					_playfield.draw_arc(end_pos, 5.5, 0.0, TAU, 16, outline, 1.5)
					_playfield.draw_arc(end_pos, 2.8, 0.0, TAU, 12, Color("#7A4922"), 1.2)
				# Tali pengikat rami
				for rope_x in [-4.0, 10.0]:
					_playfield.draw_rect(Rect2(float(rope_x), -12.5, 3.5, 24.0), Color("#DFC493"))
					_playfield.draw_rect(Rect2(float(rope_x), -12.5, 3.5, 24.0), outline, false, 1.2)
			"beras_pesisir":
				# Karung beras goni krem montok berjahit & motif bulir padi (+10)
				var rice: PackedVector2Array = PackedVector2Array([
					Vector2(-12.0, -17.0),
					Vector2(12.0, -17.0),
					Vector2(18.0, -2.0),
					Vector2(16.0, 14.0),
					Vector2(-16.0, 14.0),
					Vector2(-18.0, -2.0),
				])
				_playfield.draw_colored_polygon(rice, Color("#EFE0C4"))
				_playfield.draw_colored_polygon(PackedVector2Array([
					Vector2(-13.0, -15.0), Vector2(4.0, -15.0), Vector2(2.0, 11.0), Vector2(-14.0, 11.0)
				]), Color("#F8EED8"))
				_playfield.draw_polyline(rice + PackedVector2Array([rice[0]]), outline, 2.2)
				_playfield.draw_line(Vector2(-11.0, -11.0), Vector2(11.0, -11.0), Color("#9E6C39"), 2.4)
				# Jahitan tepi karung & motif padi
				for sy in [-6.0, 0.0, 6.0]:
					_playfield.draw_line(Vector2(-14.0, float(sy)), Vector2(-11.0, float(sy) + 2.0), Color("#8B643B"), 1.3)
					_playfield.draw_line(Vector2(14.0, float(sy)), Vector2(11.0, float(sy) + 2.0), Color("#8B643B"), 1.3)
				_playfield.draw_line(Vector2(0.0, -4.0), Vector2(0.0, 8.0), Color("#9C7638"), 1.6)
				for gy in [-2.0, 1.5, 5.0]:
					_playfield.draw_circle(Vector2(-3.0, float(gy)), 2.0, Color("#D6AD54"))
					_playfield.draw_circle(Vector2(3.0, float(gy) - 1.0), 2.0, Color("#D6AD54"))
			_:
				# Kantong rempah cengkih & pala beraroma hangat (+15)
				_playfield.draw_circle(Vector2.ZERO, 24.0, Color(0.95, 0.76, 0.34, 0.18))
				var ruffle: PackedVector2Array = PackedVector2Array([
					Vector2(-11.0, -19.0),
					Vector2(-4.0, -16.0),
					Vector2(0.0, -20.0),
					Vector2(5.0, -16.0),
					Vector2(11.0, -19.0),
					Vector2(8.0, -11.0),
					Vector2(-8.0, -11.0),
				])
				_playfield.draw_colored_polygon(ruffle, Color("#B24A29"))
				_playfield.draw_polyline(ruffle, outline, 1.6)
				var pouch: PackedVector2Array = PackedVector2Array([
					Vector2(-10.0, -11.0),
					Vector2(10.0, -11.0),
					Vector2(19.0, 2.0),
					Vector2(15.0, 14.0),
					Vector2(-15.0, 14.0),
					Vector2(-19.0, 2.0),
				])
				_playfield.draw_colored_polygon(pouch, Color("#983A1E"))
				_playfield.draw_colored_polygon(PackedVector2Array([
					Vector2(-9.0, -9.0), Vector2(1.0, -9.0), Vector2(-2.0, 11.0), Vector2(-14.0, 10.0)
				]), Color("#BD5231"))
				_playfield.draw_polyline(pouch + PackedVector2Array([pouch[0]]), outline, 2.2)
				# Ikatan tali emas & lambang daun-rempah emas hijau
				_playfield.draw_line(Vector2(-10.0, -11.0), Vector2(10.0, -11.0), Color("#F4C860"), 2.8)
				_playfield.draw_circle(Vector2(0.0, 3.0), 6.2, Color("#609C4A"))
				_playfield.draw_arc(Vector2(0.0, 3.0), 6.2, 0.0, TAU, 16, outline, 1.3)
				_playfield.draw_circle(Vector2(0.0, 3.0), 3.0, Color("#F4C860"))

	_playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if show_label:
		var short_lbl: String = str(item_data.get("short_label", ""))
		if not short_lbl.is_empty():
			var f: Font = AssetLoader.get_font_ui(true)
			var lcol: Color = Color("#FF9C8A") if is_hazard else Color("#FFF3D1")
			_playfield.draw_string(f, Vector2(pos.x - 45.0 + 1.0, pos.y + 31.0), short_lbl, HORIZONTAL_ALIGNMENT_CENTER, 90.0, 11, Color(0.06, 0.04, 0.02, 0.90))
			_playfield.draw_string(f, Vector2(pos.x - 45.0, pos.y + 30.0), short_lbl, HORIZONTAL_ALIGNMENT_CENTER, 90.0, 11, lcol)


func _draw_sparkle_star(center: Vector2, radius: float, col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		center + Vector2(0.0, -radius),
		center + Vector2(radius * 0.28, -radius * 0.28),
		center + Vector2(radius, 0.0),
		center + Vector2(radius * 0.28, radius * 0.28),
		center + Vector2(0.0, radius),
		center + Vector2(-radius * 0.28, radius * 0.28),
		center + Vector2(-radius, 0.0),
		center + Vector2(-radius * 0.28, -radius * 0.28),
	])
	_playfield.draw_colored_polygon(pts, col)


func _draw_woven_basket(pos: Vector2) -> void:
	var hw: float = BASKET_HALF_WIDTH
	var hh: float = BASKET_HEIGHT * 0.5
	var outline: Color = Color("#261810")

	# Bayangan di atas papan dermaga
	_playfield.draw_set_transform(pos + Vector2(0.0, hh + 3.0), 0.0, Vector2(1.0, 0.35))
	_playfield.draw_circle(Vector2.ZERO, hw + 6.0, Color(0.06, 0.03, 0.02, 0.42))
	_playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_playfield.draw_set_transform(pos, _basket_tilt, Vector2.ONE)

	# Aura cahaya keemasan + partikel kilau mengorbit saat Kombo >= 2
	if _combo >= 2:
		var pulse: float = 0.5 + 0.5 * sin(_anim_time * 5.2)
		var aura_alpha: float = 0.20 + pulse * 0.14 if _combo == 2 else 0.28 + pulse * 0.16
		_playfield.draw_circle(Vector2.ZERO, hw * 1.18, Color(0.99, 0.83, 0.34, aura_alpha * 0.55))
		_playfield.draw_circle(Vector2.ZERO, hw * 0.92, Color(1.0, 0.90, 0.52, aura_alpha))
		if _combo >= 3:
			_playfield.draw_arc(Vector2.ZERO, hw * 1.05, 0.0, TAU, 36, Color(0.55, 0.98, 0.72, 0.45 + pulse * 0.25), 2.2)

		var spark_count: int = 6 if _combo == 2 else 10
		for si in range(spark_count):
			var ang: float = _anim_time * 3.0 + float(si) * TAU / float(spark_count)
			var sx: float = cos(ang) * (hw + 14.0)
			var sy: float = sin(ang) * (hh + 12.0)
			var spark_col: Color = Color("#FFF0A3") if (si % 2 == 0 or _combo == 2) else Color("#8AF0B2")
			_draw_sparkle_star(Vector2(sx, sy), 4.5 + 1.5 * sin(_anim_time * 6.0 + float(si)), spark_col)

	# Kilau tangkapan / bahaya singkat
	if _basket_flash_timer > 0.0:
		var glow_col: Color = _basket_flash_color
		glow_col.a = (_basket_flash_timer / 0.28) * 0.45
		_playfield.draw_circle(Vector2.ZERO, hw * 0.96, glow_col)

	# Badan keranjang rotan anyaman tradisional bergradasi & beroutline sepia
	var body: PackedVector2Array = PackedVector2Array([
		Vector2(-hw, -hh),
		Vector2(hw, -hh),
		Vector2(hw - 13.0, hh),
		Vector2(-hw + 13.0, hh),
	])
	_playfield.draw_colored_polygon(body, Color("#C68B45"))
	_playfield.draw_colored_polygon(PackedVector2Array([
		Vector2(-hw + 6.0, 0.0), Vector2(hw - 6.0, 0.0), Vector2(hw - 13.0, hh), Vector2(-hw + 13.0, hh)
	]), Color("#A36B2C"))
	_playfield.draw_polyline(body + PackedVector2Array([body[0]]), outline, 2.4)

	# Pola anyaman rotan diagonal & sorotan
	for wx in range(-int(hw) + 14, int(hw) - 10, 14):
		_playfield.draw_line(Vector2(float(wx), -hh + 4.0), Vector2(float(wx) + 6.0, hh - 2.0), Color("#73451A"), 1.7)
		_playfield.draw_line(Vector2(float(wx) + 6.0, -hh + 4.0), Vector2(float(wx), hh - 2.0), Color("#E3AE62"), 1.4)

	# Bibir keranjang kayu jati berlis emas
	_playfield.draw_rect(Rect2(-hw - 4.0, -hh - 5.0, (hw + 4.0) * 2.0, 9.0), Color("#62371B"))
	_playfield.draw_rect(Rect2(-hw - 2.0, -hh - 3.5, (hw + 2.0) * 2.0, 2.5), Color("#8B532D"))
	_playfield.draw_rect(Rect2(-hw - 4.0, -hh - 5.0, (hw + 4.0) * 2.0, 9.0), outline, false, 2.0)
	_playfield.draw_line(Vector2(-hw - 3.0, -hh + 4.0), Vector2(hw + 3.0, -hh + 4.0), AssetLoader.COLOR_GOLD, 1.6)

	_playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.07, 0.06, 0.80)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var desk := PanelContainer.new()
	desk.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 10))
	margin.add_child(desk)

	var sheet := PanelContainer.new()
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(14, 3))
	desk.add_child(sheet)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	sheet.add_child(vbox)

	# Top bar: Judul, Timer (45d), Skor/Target (0 / 160), Combo pill (x1..x3), 3 Ikon Ketahanan, Tombol Tutup
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)

	var title := Label.new()
	title.text = str(_data.get("title", "Tantangan 2C: Bongkar Muat Rempah Dermaga Jepara"))
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	header.add_child(title)

	var timer_pill := PanelContainer.new()
	timer_pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 1, 6))
	header.add_child(timer_pill)
	_timer_label = Label.new()
	_timer_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_timer_label.add_theme_font_size_override("font_size", 13)
	_timer_label.add_theme_color_override("font_color", Color("#F5DFAA"))
	timer_pill.add_child(_timer_label)

	var score_pill := PanelContainer.new()
	score_pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 1, 6))
	header.add_child(score_pill)
	_score_label = Label.new()
	_score_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_score_label.add_theme_font_size_override("font_size", 13)
	_score_label.add_theme_color_override("font_color", Color("#F9DF8C"))
	score_pill.add_child(_score_label)

	_combo_panel = PanelContainer.new()
	header.add_child(_combo_panel)
	_combo_label = Label.new()
	_combo_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_combo_label.add_theme_font_size_override("font_size", 13)
	_combo_label.add_theme_color_override("font_color", Color("#FFF6E3"))
	_combo_panel.add_child(_combo_label)

	var dur_pill := PanelContainer.new()
	dur_pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 1, 5))
	header.add_child(dur_pill)
	var dur_row := HBoxContainer.new()
	dur_row.add_theme_constant_override("separation", 4)
	dur_pill.add_child(dur_row)

	_durability_icons.clear()
	for i in range(_max_durability):
		var icon := Control.new()
		icon.custom_minimum_size = Vector2(22, 22)
		icon.set_meta("active", true)
		icon.draw.connect(_draw_durability_icon.bind(icon))
		dur_row.add_child(icon)
		_durability_icons.append(icon)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.icon = AssetLoader.get_ui_icon("close", Color("#FFF7E6"))
	close_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	close_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		# Pernah menang: menutup panel tetap dihitung sebagai tantangan selesai
		if _won_once:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	header.add_child(close_btn)

	# Playfield (~920x450)
	var field_frame := PanelContainer.new()
	field_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	field_frame.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 4, 2, 4))
	vbox.add_child(field_frame)

	_playfield = Control.new()
	_playfield.custom_minimum_size = PLAYFIELD_DEFAULT_SIZE
	_playfield.clip_contents = true
	_playfield.mouse_filter = Control.MOUSE_FILTER_STOP
	_playfield.draw.connect(_draw_playfield)
	_playfield.gui_input.connect(_on_playfield_gui_input)
	field_frame.add_child(_playfield)

	# Overlay Briefing Pra-Main + Tombol Mulai agar pemain tidak terburu-buru
	_start_overlay = Control.new()
	_start_overlay.name = "StartBriefingOverlay"
	_start_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_start_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_playfield.add_child(_start_overlay)

	var s_dim := ColorRect.new()
	s_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	s_dim.color = Color(0.04, 0.08, 0.07, 0.72)
	s_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_start_overlay.add_child(s_dim)

	var s_center := CenterContainer.new()
	s_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_start_overlay.add_child(s_center)

	var s_card := PanelContainer.new()
	s_card.custom_minimum_size = Vector2(640, 290)
	s_card.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.07, 0.13, 0.11, 0.96), AssetLoader.COLOR_GOLD, 10, 2, 22))
	s_center.add_child(s_card)

	var sv := VBoxContainer.new()
	sv.alignment = BoxContainer.ALIGNMENT_CENTER
	sv.add_theme_constant_override("separation", 12)
	s_card.add_child(sv)

	var s_title := Label.new()
	s_title.text = "SIAP BONGKAR MUAT DERMAGA JEPARA?"
	s_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	s_title.add_theme_font_size_override("font_size", 21)
	s_title.add_theme_color_override("font_color", Color("#F5DFAA"))
	sv.add_child(s_title)

	var s_cols := HBoxContainer.new()
	s_cols.add_theme_constant_override("separation", 12)
	sv.add_child(s_cols)

	var good_card := PanelContainer.new()
	good_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	good_card.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.11, 0.24, 0.17, 0.95), AssetLoader.COLOR_SUCCESS, 6, 1, 10))
	s_cols.add_child(good_card)
	var good_lbl := Label.new()
	good_lbl.text = "TANGKAP MUATAN BERHARGA:\n• Peti Commenda (+25) & Rempah (+15)\n• Jati (+12) & Beras Jawa (+10)"
	good_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	good_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	good_lbl.add_theme_font_size_override("font_size", 13)
	good_lbl.add_theme_color_override("font_color", Color("#E8F6EC"))
	good_card.add_child(good_lbl)

	var bad_card := PanelContainer.new()
	bad_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bad_card.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.28, 0.11, 0.09, 0.95), AssetLoader.COLOR_ERROR, 6, 1, 10))
	s_cols.add_child(bad_card)
	var bad_lbl := Label.new()
	bad_lbl.text = "HINDARI MUATAN RUSAK:\n• Karung Basah Air Laut (-1 Keranjang)\n• Kayu Lapuk Dermaga (-1 Keranjang)"
	bad_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bad_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	bad_lbl.add_theme_font_size_override("font_size", 13)
	bad_lbl.add_theme_color_override("font_color", Color("#FCEAE6"))
	bad_card.add_child(bad_lbl)

	var s_target := Label.new()
	s_target.text = "Target: %d Poin dalam %d Detik  |  Kontrol: A / D, Panah, Mouse, atau Geser Sentuh" % [_target_score, int(_duration_seconds)]
	s_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_target.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	s_target.add_theme_font_size_override("font_size", 13)
	s_target.add_theme_color_override("font_color", Color("#E4D5B7"))
	sv.add_child(s_target)

	_start_btn = Button.new()
	_start_btn.name = "StartSpiceButton"
	_start_btn.text = "MULAI BONGKAR MUAT"
	_start_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	_start_btn.custom_minimum_size = Vector2(280, 46)
	_start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_start_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_start_btn.add_theme_font_size_override("font_size", 16)
	_start_btn.add_theme_color_override("font_color", Color("#FFF8E8"))
	_start_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_start_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS.lightened(0.15), Color("#FFF0A3")))
	_start_btn.pressed.connect(_on_start_pressed)
	sv.add_child(_start_btn)

	_countdown_label = Label.new()
	_countdown_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_countdown_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_countdown_label.add_theme_font_size_override("font_size", 76)
	_countdown_label.add_theme_color_override("font_color", Color("#F9DF8C"))
	_countdown_label.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.95))
	_countdown_label.add_theme_constant_override("outline_size", 8)
	_countdown_label.visible = false
	_countdown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_playfield.add_child(_countdown_label)

	# Ticker catatan sejarah 1 baris dengan lencana [source_tag • S1]
	var ticker_card := PanelContainer.new()
	ticker_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(8, AssetLoader.COLOR_SEA_TEAL))
	vbox.add_child(ticker_card)

	var ticker_row := HBoxContainer.new()
	ticker_row.add_theme_constant_override("separation", 10)
	ticker_card.add_child(ticker_row)

	_ticker_badge_panel = PanelContainer.new()
	_ticker_badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ticker_row.add_child(_ticker_badge_panel)

	_ticker_badge_label = Label.new()
	_ticker_badge_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_ticker_badge_label.add_theme_font_size_override("font_size", 11)
	_ticker_badge_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_ticker_badge_panel.add_child(_ticker_badge_label)

	_ticker_label = Label.new()
	_ticker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ticker_label.clip_text = true
	_ticker_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_ticker_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	_ticker_label.add_theme_font_size_override("font_size", 14)
	_ticker_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	ticker_row.add_child(_ticker_label)

	var hint_lbl := Label.new()
	hint_lbl.text = "Kontrol: A / D, Panah Kiri / Kanan, atau Geser Mouse / Layar Sentuh  •  Tangkap Rempah (+15), Beras (+10), Jati (+12), & Peti Commenda (+25)"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
	vbox.add_child(hint_lbl)

	# Modal ringkasan Menang / Ulangi
	_summary_overlay = Control.new()
	_summary_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_summary_overlay.visible = false
	add_child(_summary_overlay)

	var modal_dim := ColorRect.new()
	modal_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_dim.color = Color(0.04, 0.05, 0.04, 0.72)
	_summary_overlay.add_child(modal_dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_summary_overlay.add_child(center)

	var modal_card := PanelContainer.new()
	modal_card.custom_minimum_size = Vector2(600, 310)
	modal_card.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(24, 8))
	center.add_child(modal_card)

	var mv := VBoxContainer.new()
	mv.alignment = BoxContainer.ALIGNMENT_CENTER
	mv.add_theme_constant_override("separation", 14)
	modal_card.add_child(mv)

	_summary_title = Label.new()
	_summary_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_summary_title.add_theme_font_size_override("font_size", 22)
	mv.add_child(_summary_title)

	_summary_body = RichTextLabel.new()
	_summary_body.bbcode_enabled = true
	_summary_body.custom_minimum_size = Vector2(0, 130)
	_summary_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_body.add_theme_font_size_override("normal_font_size", 15)
	_summary_body.add_theme_color_override("default_color", AssetLoader.COLOR_CREAM)
	mv.add_child(_summary_body)

	var m_btns := HBoxContainer.new()
	m_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	m_btns.add_theme_constant_override("separation", 14)
	mv.add_child(m_btns)

	_summary_close_btn = Button.new()
	_summary_close_btn.text = "Tutup"
	_summary_close_btn.custom_minimum_size = Vector2(130, 42)
	_summary_close_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD_MUTED))
	_summary_close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		if _won_once:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	m_btns.add_child(_summary_close_btn)

	_summary_retry_btn = Button.new()
	_summary_retry_btn.custom_minimum_size = Vector2(160, 42)
	_summary_retry_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	_summary_retry_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	_summary_retry_btn.pressed.connect(_on_retry_pressed)
	m_btns.add_child(_summary_retry_btn)

	_summary_confirm_btn = Button.new()
	_summary_confirm_btn.text = "Selesai & Simpan Hasil ▶"
	_summary_confirm_btn.custom_minimum_size = Vector2(230, 42)
	_summary_confirm_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_summary_confirm_btn.pressed.connect(_on_win_confirm_pressed)
	m_btns.add_child(_summary_confirm_btn)
