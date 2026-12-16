extends Control
## Menu Utama game: seluruh elemen visual (latar Demak Senja, keraton di bukit,
## jong layar tanja di laut, ornamen sudut, logo, dan tombol heksagonal) tersusun
## di MainMenu.tscn agar tetap bisa digeser dan disunting langsung di Editor 2D Godot.

const OCEAN_FX_RECT := Rect2(760.0, 465.0, 500.0, 130.0)

var _play_texture_btn: BaseButton
var _continue_btn: Button
var _stats_label: Label
var _mute_button: Button
var _fullscreen_button: Button
var _reset_button: Button
var _confirm_dialog: ConfirmationDialog

var _boat_node: Control
var _boat_base_pos: Vector2 = Vector2.ZERO
var _logo_node: Control
var _logo_base_y: float = 0.0
var _anim_time: float = 0.0
var _ocean_motes: Array[Dictionary] = []
var _ocean_shimmers: Array[Dictionary] = []


func _ready() -> void:
	theme = AssetLoader.build_theme()
	AudioManager.play_bgm("bgm_menu")
	_init_ocean_fx()
	_bind_scene_nodes()
	_refresh_status()


func _process(delta: float) -> void:
	_anim_time += delta
	if _boat_node != null and _boat_node.visible:
		# Kapal jong mengayun tenang di sekitar posisi yang diletakkan di Editor 2D
		_boat_node.position.y = _boat_base_pos.y + sin(_anim_time * 1.55) * 2.2
		_boat_node.position.x = _boat_base_pos.x + sin(_anim_time * 0.72) * 2.6
	if _logo_node != null and _logo_node.visible:
		_logo_node.position.y = _logo_base_y + sin(_anim_time * 1.3) * 2.0
	queue_redraw()


func _draw() -> void:
	# Kilau lembut matahari senja & riak air terbatas di perairan kanan (OCEAN_FX_RECT)
	for shimmer in _ocean_shimmers:
		var y: float = float(shimmer["y"])
		var x_base: float = float(shimmer["x"])
		var w: float = float(shimmer["w"])
		var speed: float = float(shimmer["speed"])
		var phase: float = float(shimmer["phase"])
		var pulse: float = 0.5 + 0.5 * sin(_anim_time * speed + phase)
		var drift: float = sin(_anim_time * 0.55 + phase) * 8.0
		var x1: float = clampf(x_base + drift, OCEAN_FX_RECT.position.x + 4.0, OCEAN_FX_RECT.end.x - w - 4.0)
		var x2: float = clampf(x1 + w, OCEAN_FX_RECT.position.x + 8.0, OCEAN_FX_RECT.end.x - 4.0)
		var col := Color(0.98, 0.87, 0.62, 0.07 + pulse * 0.13)
		draw_line(Vector2(x1, y), Vector2(x2, y), col, 1.4, true)

	for mote in _ocean_motes:
		var phase: float = float(mote["phase"])
		var speed: float = float(mote["speed"])
		var radius: float = float(mote["r"])
		var raw_x: float = float(mote["x"]) + sin(_anim_time * speed * 0.7 + phase) * float(mote["amp_x"])
		var raw_y: float = float(mote["y"]) + cos(_anim_time * speed + phase) * float(mote["amp_y"])
		var px: float = clampf(raw_x, OCEAN_FX_RECT.position.x + radius + 2.0, OCEAN_FX_RECT.end.x - radius - 2.0)
		var py: float = clampf(raw_y, OCEAN_FX_RECT.position.y + radius + 2.0, OCEAN_FX_RECT.end.y - radius - 2.0)
		var alpha: float = 0.14 + 0.24 * (0.5 + 0.5 * sin(_anim_time * (speed * 1.4) + phase))
		var pos := Vector2(px, py)
		draw_circle(pos, radius * 2.2, Color(0.98, 0.84, 0.54, alpha * 0.24))
		draw_circle(pos, radius, Color(1.0, 0.93, 0.74, alpha))


func _init_ocean_fx() -> void:
	_ocean_shimmers.clear()
	_ocean_motes.clear()

	# Baris kilau air di atas perairan terbuka (di atas garis pantai diagonal)
	var shimmer_rows: Array = [
		{"y": 474.0, "x": 805.0, "w": 66.0, "speed": 1.1, "phase": 0.2},
		{"y": 486.0, "x": 1030.0, "w": 84.0, "speed": 0.9, "phase": 1.1},
		{"y": 499.0, "x": 885.0, "w": 58.0, "speed": 1.3, "phase": 2.3},
		{"y": 512.0, "x": 1120.0, "w": 78.0, "speed": 1.0, "phase": 0.8},
		{"y": 526.0, "x": 960.0, "w": 72.0, "speed": 1.2, "phase": 3.1},
		{"y": 540.0, "x": 1075.0, "w": 86.0, "speed": 0.85, "phase": 1.9},
		{"y": 556.0, "x": 1005.0, "w": 64.0, "speed": 1.15, "phase": 2.7},
		{"y": 574.0, "x": 1135.0, "w": 70.0, "speed": 1.05, "phase": 0.5},
	]
	for item in shimmer_rows:
		var d: Dictionary = item
		_ocean_shimmers.append(d)

	# Partikel cahaya senja keemasan di atas pantulan laut kanan
	var rng := RandomNumberGenerator.new()
	rng.seed = 154907
	for i in range(18):
		var my: float = rng.randf_range(OCEAN_FX_RECT.position.y + 8.0, OCEAN_FX_RECT.end.y - 10.0)
		var shore_min_x: float = lerpf(775.0, 995.0, clampf((my - 535.0) / 60.0, 0.0, 1.0))
		var mx: float = rng.randf_range(shore_min_x, OCEAN_FX_RECT.end.x - 14.0)
		_ocean_motes.append({
			"x": mx,
			"y": my,
			"r": rng.randf_range(1.4, 2.7),
			"amp_x": rng.randf_range(4.0, 11.0),
			"amp_y": rng.randf_range(3.0, 7.0),
			"speed": rng.randf_range(0.6, 1.25),
			"phase": rng.randf_range(0.0, TAU),
		})


func _bind_scene_nodes() -> void:
	# Elemen animasi (posisi awal diambil dari tata letak Editor 2D, tidak ditimpa kode)
	_boat_node = get_node_or_null("PerahuLayar") as Control
	if _boat_node != null:
		_boat_base_pos = _boat_node.position

	_logo_node = get_node_or_null("CenterColumn/LogoHolder/Logo") as Control
	if _logo_node != null:
		_logo_base_y = _logo_node.position.y

	# Bar utilitas pojok kanan atas (Audio, Layar, Reset)
	_mute_button = get_node_or_null("UtilBar/MuteButton") as Button
	if _mute_button != null:
		_mute_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		_mute_button.icon = AssetLoader.get_ui_icon("speaker_on")
		_mute_button.pressed.connect(_on_mute_pressed)

	_fullscreen_button = get_node_or_null("UtilBar/FullscreenButton") as Button
	if _fullscreen_button != null:
		_fullscreen_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		_fullscreen_button.icon = _build_fullscreen_icon(Color("#F9DF8C"))
		_fullscreen_button.pressed.connect(_on_fullscreen_pressed)

	_reset_button = get_node_or_null("UtilBar/ResetButton") as Button
	if _reset_button != null:
		_reset_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		_reset_button.icon = AssetLoader.get_ui_icon("reset", Color("#F5C396"))
		_reset_button.pressed.connect(_on_reset_pressed)

	# Terapkan bobot font variabel (tanpa menimpa ukuran/warna/teks yang diedit di Inspector)
	var subtitle: Label = get_node_or_null("CenterColumn/Subtitle") as Label
	if subtitle != null:
		subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))

	var tagline: Label = get_node_or_null("CenterColumn/Tagline") as Label
	if tagline != null:
		tagline.add_theme_font_override("font", AssetLoader.get_font_display(false))

	var footer: Label = get_node_or_null("CenterColumn/Footer") as Label
	if footer != null:
		footer.add_theme_font_override("font", AssetLoader.get_font_display(true))

	_stats_label = get_node_or_null("CenterColumn/StatusPanel/StatsLabel") as Label
	if _stats_label != null:
		_stats_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))

	# Tombol menu utama
	_play_texture_btn = get_node_or_null("CenterColumn/MenuButtons/PlayButton") as BaseButton
	if _play_texture_btn != null:
		_bind_image_button_feedback(_play_texture_btn, _on_play_pressed)

	_continue_btn = get_node_or_null("CenterColumn/MenuButtons/ContinueButton") as Button
	if _continue_btn != null:
		_continue_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
		_continue_btn.pressed.connect(_on_play_pressed)

	var level_btn: Button = get_node_or_null("CenterColumn/MenuButtons/LevelSelectButton") as Button
	if level_btn != null:
		level_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
		level_btn.pressed.connect(_on_level_select_pressed)

	var instructions_btn: BaseButton = get_node_or_null("CenterColumn/MenuButtons/InstructionsButton") as BaseButton
	if instructions_btn != null:
		_bind_image_button_feedback(instructions_btn, _on_instructions_pressed)

	var about_btn: BaseButton = get_node_or_null("CenterColumn/MenuButtons/AboutButton") as BaseButton
	if about_btn != null:
		_bind_image_button_feedback(about_btn, _on_about_pressed)

	var quit_btn: BaseButton = get_node_or_null("CenterColumn/MenuButtons/QuitButton") as BaseButton
	if quit_btn != null:
		if OS.has_feature("web"):
			quit_btn.visible = false
		else:
			_bind_image_button_feedback(quit_btn, _on_quit_pressed)

	# Dialog konfirmasi reset
	_confirm_dialog = get_node_or_null("ConfirmResetDialog") as ConfirmationDialog
	if _confirm_dialog == null:
		_confirm_dialog = ConfirmationDialog.new()
		_confirm_dialog.name = "ConfirmResetDialog"
		_confirm_dialog.title = "Konfirmasi Reset Progres"
		_confirm_dialog.dialog_text = "Apakah Anda yakin ingin menghapus seluruh skor, arsip, lencana, dan progres level yang tersimpan?"
		_confirm_dialog.ok_button_text = "Ya, Reset"
		_confirm_dialog.cancel_button_text = "Batal"
		add_child(_confirm_dialog)
	_confirm_dialog.confirmed.connect(_on_reset_confirmed)


func _build_fullscreen_icon(col: Color) -> Texture2D:
	# Ikon 4 sudut bingkai layar penuh (24x24 RGBA tanpa garis silang)
	var sz: int = 24
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for i in range(6):
		for t in range(2):
			# Kiri atas
			img.set_pixel(4 + i, 4 + t, col)
			img.set_pixel(4 + t, 4 + i, col)
			# Kanan atas
			img.set_pixel(sz - 5 - i, 4 + t, col)
			img.set_pixel(sz - 5 - t, 4 + i, col)
			# Kiri bawah
			img.set_pixel(4 + i, sz - 5 - t, col)
			img.set_pixel(4 + t, sz - 5 - i, col)
			# Kanan bawah
			img.set_pixel(sz - 5 - i, sz - 5 - t, col)
			img.set_pixel(sz - 5 - t, sz - 5 - i, col)
	return ImageTexture.create_from_image(img)


func _is_fullscreen_active() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _bind_image_button_feedback(btn: BaseButton, on_pressed: Callable) -> void:
	btn.pressed.connect(on_pressed)
	if btn is TextureButton:
		btn.mouse_entered.connect(func(): btn.modulate = Color(1.16, 1.13, 1.05, 1.0))
		btn.mouse_exited.connect(func(): btn.modulate = Color(1, 1, 1, 1))
		btn.button_down.connect(func(): btn.modulate = Color(0.88, 0.84, 0.78, 1.0))
		btn.button_up.connect(func(): btn.modulate = Color(1.12, 1.09, 1.03, 1.0))


func _refresh_status() -> void:
	var has_save: bool = GameManager.has_save_progress()
	if _play_texture_btn != null and _continue_btn != null:
		_play_texture_btn.visible = not has_save
		_continue_btn.visible = has_save
	if _stats_label != null:
		var badge_str: String = ", ".join(GameManager.badges) if not GameManager.badges.is_empty() else "Belum ada"
		_stats_label.text = "Skor: %d  |  Level: %d/3  |  Arsip: %d/9  |  Lencana: %d/3" % [
			GameManager.total_score,
			GameManager.unlocked_level,
			GameManager.get_archive_count(),
			GameManager.badges.size(),
		]
		_stats_label.tooltip_text = "Lencana: %s" % badge_str
	if _mute_button != null:
		var muted: bool = AudioManager.is_muted()
		_mute_button.text = "Mati" if muted else "Audio"
		_mute_button.icon = AssetLoader.get_ui_icon("speaker_off" if muted else "speaker_on")
	if _fullscreen_button != null:
		var is_fs: bool = _is_fullscreen_active()
		_fullscreen_button.text = "Jendela" if is_fs else "Layar"
		_fullscreen_button.tooltip_text = "Kembali ke mode jendela" if is_fs else "Tampilkan layar penuh (Fullscreen)"
	if _reset_button != null:
		_reset_button.disabled = not has_save and not GameManager.opening_cutscene_seen


func _on_play_pressed() -> void:
	AudioManager.unlock_web_audio()
	AudioManager.play_sfx("click")
	SceneManager.change_scene(GameManager.get_play_entry_scene())


func _on_level_select_pressed() -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(SceneManager.SCENE_LEVEL_SELECT)


func _on_instructions_pressed() -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(SceneManager.SCENE_INSTRUCTIONS)


func _on_about_pressed() -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(SceneManager.SCENE_ABOUT)


func _on_reset_pressed() -> void:
	AudioManager.play_sfx("click")
	if _confirm_dialog != null:
		_confirm_dialog.popup_centered()


func _on_reset_confirmed() -> void:
	AudioManager.play_sfx("click")
	GameManager.reset_progress()
	MissionManager.reset_runtime_steps()
	_refresh_status()


func _on_mute_pressed() -> void:
	AudioManager.toggle_mute()
	AudioManager.play_sfx("click")
	_refresh_status()


func _on_fullscreen_pressed() -> void:
	AudioManager.play_sfx("click")
	if DisplayServer.get_name() == "headless":
		return
	if _is_fullscreen_active():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_refresh_status()


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().quit()
