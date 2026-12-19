extends Control
## Layar Pilih Level menampilkan 3 bab sejarah, status kunci/terbuka,
## medali lencana kehormatan, dan statistik progres permainan.

const BG_TEXTURE_PATH := "res://Assets/UI/MainMenu/bg_demak_senja.png"
const CORNER_TEXTURE_PATH := "res://Assets/UI/MainMenu/ukiran_sudut_jawa.png"


func _ready() -> void:
	theme = AssetLoader.build_theme()
	_build_ui()


func _on_back_pressed() -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)


func _on_level_pressed(scene_path: String) -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(scene_path)


func _build_ui() -> void:
	_build_heritage_backdrop()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 46)
	margin.add_theme_constant_override("margin_right", 46)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Header Panel bergaya Hijau Keraton & Emas
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(16, 8))
	vbox.add_child(header_panel)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	header_panel.add_child(header)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	header.add_child(title_col)

	var title := Label.new()
	title.text = "PILIH LEVEL & KOLEKSI LENCANA"
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#F5DFAA"))
	title_col.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Tiga babak perjuangan Ratu Kalinyamat, dari Keraton Demak hingga Selat Malaka."
	subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color("#D2C19E"))
	title_col.add_child(subtitle)

	if GameManager.is_level_completed(3):
		var ending_btn := Button.new()
		ending_btn.text = "Lihat Ringkasan & Epilog"
		ending_btn.custom_minimum_size = Vector2(226, 44)
		ending_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ending_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		ending_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		ending_btn.add_theme_font_size_override("font_size", 14)
		ending_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
		ending_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD))
		ending_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, Color("#F9DF8C")))
		ending_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK.darkened(0.2), AssetLoader.COLOR_GOLD))
		ending_btn.pressed.connect(_on_level_pressed.bind(SceneManager.SCENE_ENDING))
		header.add_child(ending_btn)

	var back_btn := Button.new()
	back_btn.text = "◀ Menu Utama"
	back_btn.custom_minimum_size = Vector2(172, 44)
	back_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	back_btn.add_theme_font_size_override("font_size", 14)
	back_btn.add_theme_color_override("font_color", Color("#F8E7BF"))
	back_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	back_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	back_btn.add_theme_stylebox_override("pressed", AssetLoader.create_wood_button_style(false, true))
	back_btn.pressed.connect(_on_back_pressed)
	header.add_child(back_btn)

	# Strip Ringkasan Progres Pemain
	var summary_panel := PanelContainer.new()
	summary_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.08, 0.12, 0.10, 0.92), AssetLoader.COLOR_GOLD_MUTED, 6, 1, 10))
	vbox.add_child(summary_panel)

	var summary_lbl := Label.new()
	summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	summary_lbl.add_theme_font_size_override("font_size", 14)
	summary_lbl.add_theme_color_override("font_color", Color("#F5DFAA"))
	summary_lbl.text = "Skor: %d  |  Level: %d/3  |  Arsip: %d/9  |  Lencana: %d/3" % [
		GameManager.total_score,
		GameManager.unlocked_level,
		GameManager.get_archive_count(),
		GameManager.badges.size(),
	]
	summary_panel.add_child(summary_lbl)

	vbox.add_child(_make_gold_divider())

	var cards_row := HBoxContainer.new()
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_row.add_theme_constant_override("separation", 18)
	vbox.add_child(cards_row)

	var level_specs: Array[Dictionary] = [
		{
			"num": 1,
			"era": "BAB I (1546-1549)",
			"title": "Level 1\nPutri dari Demak",
			"desc": "Susun kronologi konflik Demak, telaah kisah Bukit Danaraja, dan ikuti penobatan 1549.",
			"badge": GameManager.BADGE_LEVEL_1,
			"badge_path": "res://Assets/UI/badge_penyelidik.png",
			"motif": "scroll",
			"scene": SceneManager.SCENE_LEVEL_1,
		},
		{
			"num": 2,
			"era": "BAB II (1549-1570)",
			"title": "Level 2\nKejayaan Maritim Jepara",
			"desc": "Kelola niaga commenda di 4 bandar, bongkar muat rempah, seni ukir Mantingan, dan diplomasi Nusantara.",
			"badge": GameManager.BADGE_LEVEL_2,
			"badge_path": "res://Assets/UI/badge_ratu_bandar.png",
			"motif": "ship",
			"scene": SceneManager.SCENE_LEVEL_2,
		},
		{
			"num": 3,
			"era": "BAB III (1551-1579)",
			"title": "Level 3\nArmada ke Malaka",
			"desc": "Pimpin strategi Ekspedisi Malaka 1551 & 1574, tinjau Galeri Warisan, dan selesaikan Evaluasi 10 Soal.",
			"badge": GameManager.BADGE_LEVEL_3,
			"badge_path": "res://Assets/UI/badge_kranige_dame.png",
			"motif": "crown",
			"scene": SceneManager.SCENE_LEVEL_3,
		},
	]

	for spec: Dictionary in level_specs:
		cards_row.add_child(_make_level_card(spec))


func _make_level_card(spec: Dictionary) -> PanelContainer:
	var lv_num: int = int(spec.get("num", 1))
	var unlocked: bool = GameManager.is_level_unlocked(lv_num)
	var completed: bool = GameManager.is_level_completed(lv_num)
	var badge_name: String = str(spec.get("badge", ""))
	var has_badge: bool = GameManager.has_badge(badge_name)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var border_col: Color = AssetLoader.COLOR_GOLD if unlocked else Color("#5C5047")
	var bg_col: Color = AssetLoader.COLOR_JADE_DARK if unlocked else Color(0.10, 0.12, 0.11, 0.94)
	panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(bg_col, border_col, 8, 2, 18))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)

	var era_lbl := Label.new()
	era_lbl.text = str(spec.get("era", ""))
	era_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	era_lbl.add_theme_font_override("font", AssetLoader.get_font_display(false))
	era_lbl.add_theme_font_size_override("font_size", 11)
	era_lbl.add_theme_color_override("font_color", Color("#D8B86A") if unlocked else Color("#8A7E72"))
	col.add_child(era_lbl)

	# Pedestal Medali Lencana Kehormatan
	var medal_holder := PanelContainer.new()
	medal_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	medal_holder.add_theme_stylebox_override(
		"panel",
		AssetLoader.create_panel_style(
			Color(0.09, 0.13, 0.11, 0.95),
			AssetLoader.COLOR_GOLD if has_badge else Color("#665A4C"),
			56,
			2,
			8
		)
	)
	col.add_child(medal_holder)

	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(96, 96)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var placeholder_bg: Color = AssetLoader.COLOR_SEA_TEAL_DARK if unlocked else Color("#38302A")
	icon.texture = AssetLoader.load_texture_or_placeholder(
		str(spec.get("badge_path", "")),
		Vector2i(128, 128),
		placeholder_bg,
		AssetLoader.COLOR_GOLD,
		str(spec.get("motif", "crest"))
	)
	icon.modulate = Color.WHITE if has_badge else Color(0.45, 0.42, 0.38, 0.85)
	medal_holder.add_child(icon)

	var title_lbl := Label.new()
	title_lbl.text = str(spec.get("title", ""))
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title_lbl.add_theme_font_size_override("font_size", 19)
	title_lbl.add_theme_color_override("font_color", Color("#F5DFAA") if unlocked else Color("#9E8D80"))
	col.add_child(title_lbl)

	col.add_child(_make_gold_divider())

	# Kartu Narasi Perkamen agar kontras baca tinggi
	var desc_card := PanelContainer.new()
	desc_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_card.add_theme_stylebox_override(
		"panel",
		AssetLoader.create_parchment_card_style(12, AssetLoader.COLOR_GOLD_DARK if unlocked else Color("#7A6B5C"))
	)
	col.add_child(desc_card)

	var desc_lbl := Label.new()
	desc_lbl.text = str(spec.get("desc", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	desc_lbl.add_theme_font_size_override("font_size", 14)
	desc_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK if unlocked else AssetLoader.COLOR_INK_MUTED)
	desc_card.add_child(desc_lbl)

	var badge_lbl := Label.new()
	badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	badge_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	badge_lbl.add_theme_font_size_override("font_size", 13)
	if has_badge:
		badge_lbl.text = "Lencana Diraih: %s" % badge_name
		badge_lbl.add_theme_color_override("font_color", Color("#F9D877"))
	else:
		badge_lbl.text = "Lencana: %s (Belum diraih)" % badge_name
		badge_lbl.add_theme_color_override("font_color", Color("#C4B399"))
	col.add_child(badge_lbl)

	var play_btn := Button.new()
	play_btn.custom_minimum_size = Vector2(0, 44)
	play_btn.disabled = not unlocked
	play_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_FORBIDDEN
	play_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	play_btn.add_theme_font_size_override("font_size", 15)
	if not unlocked:
		play_btn.text = "Terkunci (Selesaikan Level %d)" % (lv_num - 1)
		play_btn.add_theme_color_override("font_disabled_color", Color("#9C9082"))
		play_btn.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(Color("#2B2520"), Color("#5C5047")))
	elif completed:
		play_btn.text = "Mainkan Ulang"
		play_btn.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9"))
		play_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
		play_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD))
		play_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, Color("#F9DF8C")))
		play_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK.darkened(0.2), AssetLoader.COLOR_GOLD))
	else:
		play_btn.text = "Mulai Level %d" % lv_num
		play_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
		play_btn.add_theme_color_override("font_color", Color("#F8E7BF"))
		play_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
		play_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
		play_btn.add_theme_stylebox_override("pressed", AssetLoader.create_wood_button_style(false, true))
	play_btn.pressed.connect(_on_level_pressed.bind(str(spec.get("scene", ""))))
	col.add_child(play_btn)

	return panel


func _build_heritage_backdrop() -> void:
	var base_bg := ColorRect.new()
	base_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	base_bg.color = AssetLoader.COLOR_BG_DEEP
	base_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base_bg)

	if ResourceLoader.exists(BG_TEXTURE_PATH):
		var tex: Texture2D = load(BG_TEXTURE_PATH) as Texture2D
		if tex != null:
			var bg_img := TextureRect.new()
			bg_img.set_anchors_preset(Control.PRESET_FULL_RECT)
			bg_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bg_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			bg_img.texture = tex
			bg_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(bg_img)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.06, 0.09, 0.07, 0.84)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	if ResourceLoader.exists(CORNER_TEXTURE_PATH):
		var corner_tex: Texture2D = load(CORNER_TEXTURE_PATH) as Texture2D
		if corner_tex != null:
			var corners: Array[Dictionary] = [
				{"al": 0.0, "ar": 0.0, "at": 0.0, "ab": 0.0, "ol": 14.0, "ot": 14.0, "or": 94.0, "ob": 94.0, "fh": false, "fv": false},
				{"al": 1.0, "ar": 1.0, "at": 0.0, "ab": 0.0, "ol": -94.0, "ot": 14.0, "or": -14.0, "ob": 94.0, "fh": true, "fv": false},
				{"al": 0.0, "ar": 0.0, "at": 1.0, "ab": 1.0, "ol": 14.0, "ot": -94.0, "or": 94.0, "ob": -14.0, "fh": false, "fv": true},
				{"al": 1.0, "ar": 1.0, "at": 1.0, "ab": 1.0, "ol": -94.0, "ot": -94.0, "or": -14.0, "ob": -14.0, "fh": true, "fv": true},
			]
			for c: Dictionary in corners:
				var tr := TextureRect.new()
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.texture = corner_tex
				tr.anchor_left = float(c["al"])
				tr.anchor_right = float(c["ar"])
				tr.anchor_top = float(c["at"])
				tr.anchor_bottom = float(c["ab"])
				tr.offset_left = float(c["ol"])
				tr.offset_top = float(c["ot"])
				tr.offset_right = float(c["or"])
				tr.offset_bottom = float(c["ob"])
				tr.flip_h = bool(c["fh"])
				tr.flip_v = bool(c["fv"])
				tr.modulate = Color(1.0, 1.0, 1.0, 0.42)
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(tr)


func _make_gold_divider() -> VBoxContainer:
	var rule_box := VBoxContainer.new()
	rule_box.add_theme_constant_override("separation", 2)
	rule_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top_line := ColorRect.new()
	top_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_line.custom_minimum_size = Vector2(0, 2)
	top_line.color = Color(0.83, 0.64, 0.30, 0.65)
	top_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(top_line)

	var bottom_line := ColorRect.new()
	bottom_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_line.custom_minimum_size = Vector2(0, 1)
	bottom_line.color = Color(0.83, 0.64, 0.30, 0.32)
	bottom_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(bottom_line)

	return rule_box
