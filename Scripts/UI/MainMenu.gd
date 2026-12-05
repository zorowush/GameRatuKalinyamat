extends Control
## Menu Utama game — dirancang mengikuti tata letak berlapis mockup `scene 1 main menu.png`
## (BG Demak Senja, Keraton, Pendopo, Masjid Tajug, Pohon Kelapa, Perahu Layar Tanja,
## Logo Emas, 4 Ukiran Sudut, serta tombol navigasi lengkap + bar Audio/Reset/Progres).

const UI_DIR := "res://Assets/UI/MainMenu/"

var _play_texture_btn: TextureButton
var _continue_btn: Button
var _stats_label: Label
var _mute_button: Button
var _reset_button: Button
var _confirm_dialog: ConfirmationDialog

var _palm_node: TextureRect
var _boat_node: TextureRect
var _boat_base_pos: Vector2 = Vector2.ZERO
var _logo_node: TextureRect
var _logo_base_y: float = 0.0
var _anim_time: float = 0.0


func _ready() -> void:
	theme = AssetLoader.build_theme()
	AudioManager.play_bgm("bgm_menu")
	_build_ui()
	_refresh_status()


func _process(delta: float) -> void:
	_anim_time += delta
	if _boat_node != null:
		# Kapal mengayun tenang di atas air tanpa keluar dari garis perairan
		_boat_node.position.y = _boat_base_pos.y + sin(_anim_time * 1.6) * 2.0
		_boat_node.position.x = _boat_base_pos.x + sin(_anim_time * 0.7) * 2.5
	if _logo_node != null:
		_logo_node.position.y = _logo_base_y + sin(_anim_time * 1.3) * 2.0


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


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _add_layer_img(path: String, pos: Vector2, sz: Vector2, flip_h: bool = false, flip_v: bool = false, alpha: float = 1.0) -> TextureRect:
	var tr := TextureRect.new()
	# PENTING: expand_mode wajib di-set SEBELUM size, jika tidak ukuran minimum
	# tetap = ukuran asli tekstur dan gambar tampil kebesaran.
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture = _load_tex(path)
	tr.position = pos
	tr.size = sz
	tr.flip_h = flip_h
	tr.flip_v = flip_v
	tr.modulate = Color(1, 1, 1, alpha)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tr)
	return tr


func _make_image_button(btn_name: String, tex_path: String, fallback_text: String, btn_size: Vector2, on_pressed: Callable) -> Control:
	var tex := _load_tex(tex_path)
	if tex != null:
		var tb := TextureButton.new()
		tb.name = btn_name
		tb.texture_normal = tex
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.custom_minimum_size = btn_size
		tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tb.mouse_entered.connect(func(): tb.modulate = Color(1.16, 1.13, 1.05, 1.0))
		tb.mouse_exited.connect(func(): tb.modulate = Color(1, 1, 1, 1))
		tb.button_down.connect(func(): tb.modulate = Color(0.88, 0.84, 0.78, 1.0))
		tb.button_up.connect(func(): tb.modulate = Color(1.12, 1.09, 1.03, 1.0))
		tb.pressed.connect(on_pressed)
		return tb

	var fb := Button.new()
	fb.name = btn_name
	fb.text = fallback_text
	fb.custom_minimum_size = btn_size
	fb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fb.pressed.connect(on_pressed)
	return fb


func _create_dark_menu_button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _build_ui() -> void:
	# === LAYER 0: Latar Pesisir Demak Senja (1280x720) ===
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.texture = AssetLoader.load_texture_or_placeholder(
		UI_DIR + "bg_demak_senja.png", Vector2i(320, 180), AssetLoader.COLOR_DARK_BROWN, AssetLoader.COLOR_GOLD, "crest"
	)
	add_child(bg)

	# === LAYER 1: Arsitektur Pesisir (Tanpa duplikasi pohon kelapa karena BG_Demak_Senja sudah memiliki pohon kelapa) ===
	# Kiri: Kompleks Keraton & Pendopo duduk mantap di daratan rumput sebelah kanan pohon kelapa
	_add_layer_img(UI_DIR + "bangunan_keraton.png", Vector2(118, 240), Vector2(320, 240))
	_add_layer_img(UI_DIR + "bangunan_pendopo.png", Vector2(288, 336), Vector2(180, 138))

	# Kanan: Masjid Tajug berdiri di daratan tanjung kanan, Perahu mengapung tenang di perairan terbuka di kirinya
	_add_layer_img(UI_DIR + "bangunan_masjid_tajug.png", Vector2(965, 212), Vector2(280, 234))
	_boat_node = _add_layer_img(UI_DIR + "perahu_layar_tanja.png", Vector2(835, 412), Vector2(88, 98))
	_boat_base_pos = _boat_node.position

	# Vegetasi foreground kiri-bawah dan kanan-bawah
	_add_layer_img(UI_DIR + "vegetasi_daun_tropis.png", Vector2(-36, 518), Vector2(305, 224), false, false, 0.94)
	_add_layer_img(UI_DIR + "vegetasi_daun_tropis.png", Vector2(1024, 510), Vector2(298, 224), true, false, 0.94)

	# === LAYER 2: Ornamen 4 Sudut Jawa, Batik Kawung & Gelombang Laut ===
	_add_layer_img(UI_DIR + "ukiran_sudut_jawa.png", Vector2(22, 18), Vector2(116, 116), false, false, 0.92)
	_add_layer_img(UI_DIR + "ukiran_sudut_jawa.png", Vector2(1280 - 138, 18), Vector2(116, 116), true, false, 0.92)
	_add_layer_img(UI_DIR + "ukiran_sudut_jawa.png", Vector2(22, 720 - 134), Vector2(116, 116), false, true, 0.92)
	_add_layer_img(UI_DIR + "ukiran_sudut_jawa.png", Vector2(1280 - 138, 720 - 134), Vector2(116, 116), true, true, 0.92)

	_add_layer_img(UI_DIR + "border_batik_kawung.png", Vector2(56, 616), Vector2(210, 36), false, false, 0.50)
	_add_layer_img(UI_DIR + "border_batik_kawung.png", Vector2(1014, 616), Vector2(210, 36), true, false, 0.50)

	_add_layer_img(UI_DIR + "motif_gelombang_laut.png", Vector2(334, 678), Vector2(150, 22), false, false, 0.55)
	_add_layer_img(UI_DIR + "motif_gelombang_laut.png", Vector2(796, 678), Vector2(150, 22), true, false, 0.55)

	# === LAYER 3: Bar Utilitas Atas (Pojok Kanan Atas — Ikon Speaker & Reset Kontras Tinggi) ===
	var util_row := HBoxContainer.new()
	util_row.position = Vector2(854, 24)
	util_row.size = Vector2(280, 40)
	util_row.alignment = BoxContainer.ALIGNMENT_END
	util_row.add_theme_constant_override("separation", 10)
	add_child(util_row)

	var pill_normal := _create_dark_menu_button_style(Color(0.08, 0.12, 0.10, 0.94), Color("#D8B86A"))
	var pill_hover := _create_dark_menu_button_style(Color(0.15, 0.22, 0.18, 0.98), Color("#F5DFAA"))

	_mute_button = Button.new()
	_mute_button.name = "MuteButton"
	_mute_button.custom_minimum_size = Vector2(112, 38)
	_mute_button.icon = AssetLoader.get_ui_icon("speaker_on")
	_mute_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_mute_button.add_theme_font_size_override("font_size", 14)
	_mute_button.add_theme_color_override("font_color", Color("#FFF7E6"))
	_mute_button.add_theme_stylebox_override("normal", pill_normal)
	_mute_button.add_theme_stylebox_override("hover", pill_hover)
	_mute_button.pressed.connect(_on_mute_pressed)
	util_row.add_child(_mute_button)

	_reset_button = Button.new()
	_reset_button.name = "ResetButton"
	_reset_button.text = "Reset"
	_reset_button.custom_minimum_size = Vector2(106, 38)
	_reset_button.icon = AssetLoader.get_ui_icon("reset", Color("#F5C396"))
	_reset_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_reset_button.add_theme_font_size_override("font_size", 14)
	_reset_button.add_theme_color_override("font_color", Color("#FFF0DC"))
	_reset_button.add_theme_color_override("font_disabled_color", Color("#9B8C7B"))
	_reset_button.add_theme_stylebox_override("normal", _create_dark_menu_button_style(Color(0.24, 0.13, 0.10, 0.94), Color("#D48A5A")))
	_reset_button.add_theme_stylebox_override("hover", _create_dark_menu_button_style(Color(0.36, 0.18, 0.13, 0.98), Color("#F5B889")))
	_reset_button.add_theme_stylebox_override("disabled", _create_dark_menu_button_style(Color(0.14, 0.12, 0.11, 0.78), Color("#6E6053")))
	_reset_button.pressed.connect(_on_reset_pressed)
	util_row.add_child(_reset_button)

	# === LAYER 4: Kolom Tengah (Logo, Judul, Tombol, Status) memakai Container ===
	# Semua elemen tengah disusun otomatis oleh VBoxContainer berjangkar di tengah
	# layar, sehingga tidak saling tumpang tindih di resolusi/jendela apa pun.
	var column := VBoxContainer.new()
	column.name = "CenterColumn"
	column.anchor_left = 0.5
	column.anchor_right = 0.5
	column.anchor_top = 0.0
	column.anchor_bottom = 1.0
	column.offset_left = -330
	column.offset_right = 330
	column.offset_top = 26
	column.offset_bottom = -14
	column.alignment = BoxContainer.ALIGNMENT_BEGIN
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)

	# Logo dibungkus holder agar animasi mengapung tidak bentrok dengan container
	var logo_holder := Control.new()
	logo_holder.custom_minimum_size = Vector2(520, 172)
	logo_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(logo_holder)

	_logo_node = TextureRect.new()
	_logo_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_node.texture = _load_tex(UI_DIR + "logo_jejak_sang_ratu.png")
	_logo_node.position = Vector2.ZERO
	_logo_node.size = Vector2(520, 172)
	_logo_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_holder.add_child(_logo_node)
	_logo_base_y = 0.0

	var subtitle := Label.new()
	subtitle.text = "Game Edukasi Sejarah Perjuangan Ratu Kalinyamat"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#EFE5CE"))
	subtitle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	subtitle.add_theme_constant_override("shadow_offset_y", 2)
	column.add_child(subtitle)

	var tagline := Label.new()
	tagline.text = "Adventure  •  Puzzle  •  Strategy"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_override("font", AssetLoader.get_font_display(false))
	tagline.add_theme_font_size_override("font_size", 12)
	tagline.add_theme_color_override("font_color", Color("#D2BE93"))
	column.add_child(tagline)

	# Garis pemisah emas tipis
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(470, 2)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	divider.color = Color(0.83, 0.64, 0.30, 0.55)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(divider)

	# === LAYER 5: Tumpukan Tombol Menu Utama (Tengah Layar) ===
	var menu_vbox := VBoxContainer.new()
	menu_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	menu_vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_vbox.add_theme_constant_override("separation", 8)
	column.add_child(menu_vbox)

	# 1A. Tombol MULAI GAME (gambar asli mockup saat belum ada save)
	var play_ctrl := _make_image_button(
		"PlayButton",
		UI_DIR + "btn_mulai_game.png",
		"MULAI GAME",
		Vector2(360, 58),
		_on_play_pressed
	)
	if play_ctrl is TextureButton:
		_play_texture_btn = play_ctrl
	menu_vbox.add_child(play_ctrl)

	# 1B. Tombol LANJUTKAN PERMAINAN (memakai Panel_Kayu.png saat sudah ada save)
	_continue_btn = Button.new()
	_continue_btn.name = "ContinueButton"
	_continue_btn.text = "◆   LANJUTKAN PERMAINAN   ◆"
	_continue_btn.custom_minimum_size = Vector2(360, 58)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue_btn.add_theme_font_size_override("font_size", 18)
	_continue_btn.add_theme_color_override("font_color", Color("#F8E5B8"))
	_continue_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var wood_tex := _load_tex(UI_DIR + "panel_kayu.png")
	if wood_tex != null:
		var wood_sb := StyleBoxTexture.new()
		wood_sb.texture = wood_tex
		wood_sb.texture_margin_left = 22
		wood_sb.texture_margin_right = 22
		wood_sb.texture_margin_top = 14
		wood_sb.texture_margin_bottom = 14
		_continue_btn.add_theme_stylebox_override("normal", wood_sb)
		var wood_hover := wood_sb.duplicate() as StyleBoxTexture
		wood_hover.modulate_color = Color(1.15, 1.12, 1.05, 1.0)
		_continue_btn.add_theme_stylebox_override("hover", wood_hover)
	_continue_btn.pressed.connect(_on_play_pressed)
	_continue_btn.visible = false
	menu_vbox.add_child(_continue_btn)

	# 2. Tombol PILIH LEVEL & LENCANA (bergaya identik tombol gelap-emas mockup)
	var level_btn := Button.new()
	level_btn.name = "LevelSelectButton"
	level_btn.text = "◆    PILIH LEVEL & LENCANA    ◆"
	level_btn.custom_minimum_size = Vector2(322, 46)
	level_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	level_btn.add_theme_font_size_override("font_size", 15)
	level_btn.add_theme_color_override("font_color", Color("#EFE0BB"))
	level_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	level_btn.add_theme_stylebox_override("normal", _create_dark_menu_button_style(Color(0.15, 0.20, 0.16, 0.92), Color("#A68C52")))
	level_btn.add_theme_stylebox_override("hover", _create_dark_menu_button_style(Color(0.22, 0.28, 0.22, 0.96), Color("#E3BE6C")))
	level_btn.add_theme_stylebox_override("pressed", _create_dark_menu_button_style(Color(0.11, 0.15, 0.12, 0.96), Color("#C9A24B")))
	level_btn.pressed.connect(_on_level_select_pressed)
	menu_vbox.add_child(level_btn)

	# 3. Tombol PETUNJUK (aset asli mockup)
	menu_vbox.add_child(_make_image_button(
		"InstructionsButton",
		UI_DIR + "btn_petunjuk.png",
		"PETUNJUK",
		Vector2(322, 46),
		_on_instructions_pressed
	))

	# 4. Tombol TENTANG GAME (aset asli mockup)
	menu_vbox.add_child(_make_image_button(
		"AboutButton",
		UI_DIR + "btn_tentang_game.png",
		"TENTANG GAME",
		Vector2(322, 46),
		_on_about_pressed
	))

	# 5. Tombol KELUAR (aset asli mockup; disembunyikan otomatis di build Web)
	if not OS.has_feature("web"):
		menu_vbox.add_child(_make_image_button(
			"QuitButton",
			UI_DIR + "btn_keluar.png",
			"KELUAR",
			Vector2(322, 46),
			_on_quit_pressed
		))

	# === LAYER 6: Status Bar Progres Ringkas + Footer 'JEPARA / ABAD KE-16' ===
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(spacer)

	var status_panel := PanelContainer.new()
	status_panel.custom_minimum_size = Vector2(680, 40)
	status_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	status_panel.add_theme_stylebox_override(
		"panel",
		_create_dark_menu_button_style(Color(0.08, 0.11, 0.09, 0.92), Color(0.84, 0.68, 0.34, 0.85))
	)
	column.add_child(status_panel)

	_stats_label = Label.new()
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stats_label.clip_text = true
	_stats_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_stats_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_stats_label.add_theme_font_size_override("font_size", 15)
	_stats_label.add_theme_color_override("font_color", Color("#FFF7E6"))
	status_panel.add_child(_stats_label)

	var footer := Label.new()
	footer.text = "J E P A R A   /   A B A D   K E - 1 6"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_override("font", AssetLoader.get_font_display(true))
	footer.add_theme_font_size_override("font_size", 13)
	footer.add_theme_color_override("font_color", Color("#E9D7AD"))
	column.add_child(footer)

	_confirm_dialog = ConfirmationDialog.new()
	_confirm_dialog.title = "Konfirmasi Reset Progres"
	_confirm_dialog.dialog_text = "Apakah Anda yakin ingin menghapus seluruh skor, arsip, lencana, dan progres level yang tersimpan?"
	_confirm_dialog.ok_button_text = "Ya, Reset"
	_confirm_dialog.cancel_button_text = "Batal"
	_confirm_dialog.confirmed.connect(_on_reset_confirmed)
	add_child(_confirm_dialog)
