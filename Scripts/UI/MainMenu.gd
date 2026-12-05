extends Control
## Menu Utama game — seluruh elemen visual (latar, keraton, pendopo, masjid, perahu,
## ornamen sudut, logo, dan tombol) kini tersusun langsung di MainMenu.tscn agar bisa
## digeser, diubah ukuran, atau disembunyikan langsung melalui Editor 2D Godot.

var _play_texture_btn: BaseButton
var _continue_btn: Button
var _stats_label: Label
var _mute_button: Button
var _reset_button: Button
var _confirm_dialog: ConfirmationDialog

var _boat_node: Control
var _boat_base_pos: Vector2 = Vector2.ZERO
var _logo_node: Control
var _logo_base_y: float = 0.0
var _anim_time: float = 0.0


func _ready() -> void:
	theme = AssetLoader.build_theme()
	AudioManager.play_bgm("bgm_menu")
	_bind_scene_nodes()
	_refresh_status()


func _process(delta: float) -> void:
	_anim_time += delta
	if _boat_node != null and _boat_node.visible:
		# Kapal mengayun tenang di sekitar posisi yang diletakkan di Editor 2D
		_boat_node.position.y = _boat_base_pos.y + sin(_anim_time * 1.6) * 2.0
		_boat_node.position.x = _boat_base_pos.x + sin(_anim_time * 0.7) * 2.5
	if _logo_node != null and _logo_node.visible:
		_logo_node.position.y = _logo_base_y + sin(_anim_time * 1.3) * 2.0


func _bind_scene_nodes() -> void:
	# Elemen animasi (posisi awal diambil dari tata letak Editor 2D, tidak ditimpa kode)
	_boat_node = get_node_or_null("PerahuLayar") as Control
	if _boat_node != null:
		_boat_base_pos = _boat_node.position

	_logo_node = get_node_or_null("CenterColumn/LogoHolder/Logo") as Control
	if _logo_node != null:
		_logo_base_y = _logo_node.position.y

	# Bar utilitas pojok kanan atas (ikon speaker & reset kontras tinggi)
	_mute_button = get_node_or_null("UtilBar/MuteButton") as Button
	if _mute_button != null:
		_mute_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		_mute_button.icon = AssetLoader.get_ui_icon("speaker_on")
		_mute_button.pressed.connect(_on_mute_pressed)

	_reset_button = get_node_or_null("UtilBar/ResetButton") as Button
	if _reset_button != null:
		_reset_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		_reset_button.icon = AssetLoader.get_ui_icon("reset", Color("#F5C396"))
		_reset_button.pressed.connect(_on_reset_pressed)

	# Terapkan bobot font variabel (tanpa menimpa ukuran/warna/teks yang diedit di Inspector)
	var subtitle := get_node_or_null("CenterColumn/Subtitle") as Label
	if subtitle != null:
		subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))

	var tagline := get_node_or_null("CenterColumn/Tagline") as Label
	if tagline != null:
		tagline.add_theme_font_override("font", AssetLoader.get_font_display(false))

	var footer := get_node_or_null("CenterColumn/Footer") as Label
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

	var level_btn := get_node_or_null("CenterColumn/MenuButtons/LevelSelectButton") as Button
	if level_btn != null:
		level_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
		level_btn.pressed.connect(_on_level_select_pressed)

	var instructions_btn := get_node_or_null("CenterColumn/MenuButtons/InstructionsButton") as BaseButton
	if instructions_btn != null:
		_bind_image_button_feedback(instructions_btn, _on_instructions_pressed)

	var about_btn := get_node_or_null("CenterColumn/MenuButtons/AboutButton") as BaseButton
	if about_btn != null:
		_bind_image_button_feedback(about_btn, _on_about_pressed)

	var quit_btn := get_node_or_null("CenterColumn/MenuButtons/QuitButton") as BaseButton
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


func _bind_image_button_feedback(btn: BaseButton, on_pressed: Callable) -> void:
	btn.pressed.connect(on_pressed)
	if btn is TextureButton:
		btn.mouse_entered.connect(func(): btn.modulate = Color(1.16, 1.13, 1.05, 1.0))
		btn.mouse_exited.connect(func(): btn.modulate = Color(1, 1, 1, 1))
		btn.button_down.connect(func(): btn.modulate = Color(0.88, 0.84, 0.78, 1.0))
		btn.button_up.connect(func(): btn.modulate = Color(1.12, 1.09, 1.03, 1.0))


func _refresh_status() -> void:
	var has_save := GameManager.has_save_progress()
	if _play_texture_btn != null and _continue_btn != null:
		_play_texture_btn.visible = not has_save
		_continue_btn.visible = has_save
	if _stats_label != null:
		var badge_str := ", ".join(GameManager.badges) if not GameManager.badges.is_empty() else "Belum ada"
		_stats_label.text = "Skor: %d   •   Level: %d/3   •   Arsip: %d/9   •   Lencana: %d/3" % [
			GameManager.total_score,
			GameManager.unlocked_level,
			GameManager.get_archive_count(),
			GameManager.badges.size(),
		]
		_stats_label.tooltip_text = "Lencana: %s" % badge_str
	if _mute_button != null:
		var muted := AudioManager.is_muted()
		_mute_button.text = "Mati" if muted else "Audio"
		_mute_button.icon = AssetLoader.get_ui_icon("speaker_off" if muted else "speaker_on")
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


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().quit()
