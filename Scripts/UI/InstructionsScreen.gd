extends Control
## Layar Petunjuk Bermain: kontrol arena, alur 7 tantangan sejarah (Level 1-3),
## sistem skor & lencana, serta pemisahan label sumber (FAKTA / TRADISI / FIKSI GAME).

const BG_TEXTURE_PATH := "res://Assets/UI/MainMenu/bg_demak_senja.png"
const CORNER_TEXTURE_PATH := "res://Assets/UI/MainMenu/ukiran_sudut_jawa.png"


func _ready() -> void:
	theme = AssetLoader.build_theme()
	_build_ui()


func _on_back_pressed() -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)


func _build_ui() -> void:
	_build_heritage_backdrop()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	# Header Panel bergaya Hijau Keraton & Emas
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))
	vbox.add_child(header_panel)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	header_panel.add_child(header)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	header.add_child(title_col)

	var title := Label.new()
	title.text = "PETUNJUK BERMAIN & PANDUAN EKSPLORASI"
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#F5DFAA"))
	title_col.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Kontrol Permainan, 7 Tantangan Sejarah, Skor, dan Label Sumber"
	subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color("#D2C19E"))
	title_col.add_child(subtitle)

	var back_btn := Button.new()
	back_btn.text = "◀ Kembali ke Menu Utama"
	back_btn.custom_minimum_size = Vector2(228, 44)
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

	vbox.add_child(_make_gold_divider())

	var grid := HBoxContainer.new()
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("separation", 12)
	vbox.add_child(grid)

	# Kolom 1: Kontrol & Navigasi
	grid.add_child(_make_info_card(
		"1. Kontrol & Navigasi",
		"[color=#74281C][b]Gerak Karakter:[/b][/color]\n"
		+ "- WASD, Panah, atau klik langsung lantai arena (tahan [b]Shift[/b] untuk berjalan cepat).\n"
		+ "[font_size=6]\n[/font_size]"
		+ "[color=#74281C][b]Kontrol HP (Layar Sentuh):[/b][/color]\n"
		+ "- Analog Virtual (kiri) & tombol [b][E] Aksi[/b] (kanan). Atur lewat tombol Menu (ikon garis tiga).\n"
		+ "[font_size=6]\n[/font_size]"
		+ "[color=#74281C][b]Interaksi Objek:[/b][/color]\n"
		+ "- Dekati tokoh, gulungan, atau tantangan lalu tekan [b]E[/b] atau klik ikonnya.\n"
		+ "[font_size=6]\n[/font_size]"
		+ "[color=#74281C][b]Peta Mini & Pengaturan:[/b][/color]\n"
		+ "- Tekan [b]M[/b] atau klik [i]Peta [M][/i]. Atur layar penuh & volume di [b]Menu[/b].\n"
		+ "[font_size=6]\n[/font_size]"
		+ "[color=#74281C][b]Dialog & Jeda:[/b][/color]\n"
		+ "- [b]Enter / E[/b] untuk lanjut dialog, [b]ESC[/b] untuk Pause."
	))

	# Kolom 2: 7 Tantangan, Skor & Lencana
	grid.add_child(_make_info_card(
		"2. 7 Tantangan, Skor & Lencana",
		"[color=#74281C][b]7 Tantangan Sejarah:[/b][/color]\n"
		+ "- [b]1A Kronologi Demak:[/b] Urutkan 5 peristiwa suksesi.\n"
		+ "- [b]1B Bukit Danaraja:[/b] Bedakan sejarah dan mitos.\n"
		+ "- [b]2A Niaga Commenda:[/b] Dagang ke 4 bandar Nusantara.\n"
		+ "- [b]2B Diplomasi:[/b] Sambut utusan Johor, Hitu, dan Aceh.\n"
		+ "- [b]2C Bongkar Muat:[/b] Tangkap rempah dermaga (target 160).\n"
		+ "- [b]3A Strategi Malaka:[/b] Taktik & refleksi 1551 dan 1574.\n"
		+ "- [b]3B Warisan & Kuis:[/b] Relief Mantingan & 10 soal akhir.\n"
		+ "[font_size=6]\n[/font_size]"
		+ "[color=#74281C][b]Skor:[/b][/color] Misi +30, Tantangan +10, Rempah +35, Arsip +5, Salah 0 (bisa ulang).\n"
		+ "[font_size=6]\n[/font_size]"
		+ "[color=#74281C][b]3 Lencana:[/b][/color] Penyelidik Sejarah (Lv 1), Ratu Bandar (Lv 2), De Kranige Dame (Lv 3, nilai >= 70%)."
	))

	# Kolom 3: Transparansi Sumber Sejarah
	grid.add_child(_make_source_transparency_card())


func _make_info_card(heading: String, body_bbcode: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)

	var h := Label.new()
	h.text = heading
	h.add_theme_font_override("font", AssetLoader.get_font_display(true))
	h.add_theme_font_size_override("font_size", 17)
	h.add_theme_color_override("font_color", Color("#F5DFAA"))
	col.add_child(h)

	col.add_child(_make_gold_divider())

	var parchment := PanelContainer.new()
	parchment.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parchment.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(11, 4))
	col.add_child(parchment)

	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rt.add_theme_font_override("normal_font", AssetLoader.get_font_serif(false, false))
	rt.add_theme_font_override("bold_font", AssetLoader.get_font_serif(true, false))
	rt.add_theme_font_override("italics_font", AssetLoader.get_font_serif(false, true))
	rt.add_theme_font_override("bold_italics_font", AssetLoader.get_font_serif(true, true))
	rt.add_theme_font_size_override("normal_font_size", 14)
	rt.add_theme_font_size_override("bold_font_size", 14)
	rt.add_theme_font_size_override("italics_font_size", 14)
	rt.add_theme_font_size_override("bold_italics_font_size", 14)
	rt.add_theme_constant_override("line_separation", 2)
	rt.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	rt.text = body_bbcode
	parchment.add_child(rt)
	return panel


func _make_source_transparency_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)

	var h := Label.new()
	h.text = "3. Label Sumber Sejarah"
	h.add_theme_font_override("font", AssetLoader.get_font_display(true))
	h.add_theme_font_size_override("font_size", 17)
	h.add_theme_color_override("font_color", Color("#F5DFAA"))
	col.add_child(h)

	col.add_child(_make_gold_divider())

	var parchment := PanelContainer.new()
	parchment.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parchment.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(11, 4))
	col.add_child(parchment)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parchment.add_child(scroll)

	var p_box := VBoxContainer.new()
	p_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_box.add_theme_constant_override("separation", 6)
	scroll.add_child(p_box)

	var intro := Label.new()
	intro.text = "Setiap dialog dan arsip diberi label agar fakta sejarah terpisah jelas dari cerita rakyat:"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	intro.add_theme_font_size_override("font_size", 14)
	intro.add_theme_constant_override("line_spacing", 2)
	intro.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	p_box.add_child(intro)

	var tag_specs: Array[Dictionary] = [
		{
			"tag": "FAKTA",
			"desc": "Catatan sejarah terverifikasi dari kronik abad ke-16, prasasti, dan kajian akademik S1-S4.",
		},
		{
			"tag": "TRADISI",
			"desc": "Kisah babad Jawa, tutur rakyat, dan tafsir sejarah seperti pertapaan Bukit Danaraja.",
		},
		{
			"tag": "FIKSI GAME",
			"desc": "Tokoh pemandu dan jembatan dialog permainan agar alur belajar lebih mudah diikuti.",
		},
	]

	for tspec: Dictionary in tag_specs:
		var tag_name: String = str(tspec.get("tag", "FAKTA"))
		var tag_color: Color = AssetLoader.get_tag_color(tag_name)
		var sub_card := PanelContainer.new()
		sub_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(9, tag_color))
		p_box.add_child(sub_card)

		var sub_col := VBoxContainer.new()
		sub_col.add_theme_constant_override("separation", 3)
		sub_card.add_child(sub_col)

		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		pill.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag_name))
		sub_col.add_child(pill)

		var pill_lbl := Label.new()
		pill_lbl.text = tag_name
		pill_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		pill_lbl.add_theme_font_size_override("font_size", 11)
		pill_lbl.add_theme_color_override("font_color", Color("#FFF7E6"))
		pill.add_child(pill_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(tspec.get("desc", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
		desc_lbl.add_theme_font_size_override("font_size", 14)
		desc_lbl.add_theme_constant_override("line_spacing", 1)
		desc_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		sub_col.add_child(desc_lbl)

	var note_lbl := Label.new()
	note_lbl.text = "Catatan: Adegan Bukit Danaraja ditampilkan secara simbolis (siluet dan kabut) demi menghormati etika budaya dan edukasi."
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	note_lbl.add_theme_font_size_override("font_size", 13)
	note_lbl.add_theme_constant_override("line_spacing", 1)
	note_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
	p_box.add_child(note_lbl)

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
