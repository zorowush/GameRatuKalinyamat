extends Control
## Layar Akhir Permainan & Rangkuman Edukasi Sejarah Ratu Kalinyamat.
## Menampilkan total skor, persentase evaluasi, 3 lencana, epilog 2023, dan referensi S1-S4.

const REF_PATH := "res://Data/Historical_Data/references.json"
const BG_TEXTURE_PATH := "res://Assets/UI/MainMenu/bg_demak_senja.png"
const CORNER_TEXTURE_PATH := "res://Assets/UI/MainMenu/ukiran_sudut_jawa.png"


func _ready() -> void:
	theme = AssetLoader.build_theme()
	AudioManager.stop_ambience()
	AudioManager.play_bgm("bgm_ending")
	_build_ui()


func _build_ui() -> void:
	var ref_loaded: Variant = AssetLoader.load_json_file(REF_PATH)
	var ref_dict: Dictionary = ref_loaded if ref_loaded is Dictionary else {}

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

	# Banner Judul Utama
	var title_panel := PanelContainer.new()
	title_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(9, 8))
	vbox.add_child(title_panel)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 1)
	title_panel.add_child(title_box)

	var heading := Label.new()
	heading.text = "JEJAK SANG RATU: WARISAN KEJAYAAN JEPARA"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font", AssetLoader.get_font_display(true))
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", Color("#F5DFAA"))
	title_box.add_child(heading)

	var subheading := Label.new()
	subheading.text = "Ringkasan Skor, Lencana Kehormatan, dan Epilog Pahlawan Nasional"
	subheading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subheading.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	subheading.add_theme_font_size_override("font_size", 12)
	subheading.add_theme_color_override("font_color", Color("#D2C19E"))
	title_box.add_child(subheading)

	# Strip Ringkasan Skor & Evaluasi
	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color("#382014"), AssetLoader.COLOR_GOLD, 8, 2, 8))
	vbox.add_child(stats_panel)

	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 36)
	stats_panel.add_child(stats_row)

	stats_row.add_child(_make_stat_item("TOTAL SKOR", "%d Poin" % GameManager.total_score))
	stats_row.add_child(_make_stat_item("EVALUASI AKHIR", "%d/%d (%.0f%%)" % [GameManager.quiz_correct, GameManager.quiz_total, GameManager.quiz_percentage]))
	stats_row.add_child(_make_stat_item("ARSIP SEJARAH", "%d / 9 Arsip" % GameManager.get_archive_count()))
	stats_row.add_child(_make_stat_item("LENCANA", "%d / 3 Diraih" % GameManager.badges.size()))

	# Konten Terbagi: Koleksi Lencana + Epilog & Referensi
	var mid_row := HBoxContainer.new()
	mid_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_row.add_theme_constant_override("separation", 14)
	vbox.add_child(mid_row)

	# Kiri: Koleksi Lencana Kehormatan
	var badge_panel := PanelContainer.new()
	badge_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badge_panel.size_flags_stretch_ratio = 0.80
	badge_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))
	mid_row.add_child(badge_panel)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 8)
	badge_panel.add_child(bv)

	var bh := Label.new()
	bh.text = "KOLEKSI LENCANA KEHORMATAN"
	bh.add_theme_font_override("font", AssetLoader.get_font_display(true))
	bh.add_theme_font_size_override("font_size", 16)
	bh.add_theme_color_override("font_color", Color("#F5DFAA"))
	bv.add_child(bh)

	bv.add_child(_make_gold_divider())

	var badge_defs: Array[Dictionary] = [
		{"name": GameManager.BADGE_LEVEL_1, "cond": "Selesaikan Level 1 (Putri dari Demak)", "path": "res://Assets/UI/badge_penyelidik.png", "motif": "scroll"},
		{"name": GameManager.BADGE_LEVEL_2, "cond": "Selesaikan Level 2 (Kejayaan Maritim Jepara)", "path": "res://Assets/UI/badge_ratu_bandar.png", "motif": "ship"},
		{"name": GameManager.BADGE_LEVEL_3, "cond": "Evaluasi Akhir Level 3 ≥ 70%", "path": "res://Assets/UI/badge_kranige_dame.png", "motif": "crown"},
	]

	for bdef: Dictionary in badge_defs:
		var bname: String = str(bdef.get("name", ""))
		var owned: bool = GameManager.has_badge(bname)
		var bcard := PanelContainer.new()
		var bcol: Color = AssetLoader.COLOR_SEA_TEAL_DARK if owned else AssetLoader.COLOR_JADE_SURFACE
		bcard.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(bcol, AssetLoader.COLOR_GOLD if owned else Color("#5C5047"), 8, 2, 10))
		bv.add_child(bcard)

		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 10)
		bcard.add_child(brow)

		var bicon := TextureRect.new()
		bicon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bicon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bicon.custom_minimum_size = Vector2(58, 58)
		bicon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bicon.texture = AssetLoader.load_texture_or_placeholder(
			str(bdef.get("path", "")),
			Vector2i(128, 128),
			AssetLoader.COLOR_TERRACOTTA if owned else Color("#3E322C"),
			AssetLoader.COLOR_GOLD,
			str(bdef.get("motif", "crest"))
		)
		bicon.modulate = Color.WHITE if owned else Color(0.45, 0.42, 0.38, 0.85)
		brow.add_child(bicon)

		var binfo := VBoxContainer.new()
		binfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		binfo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		binfo.add_theme_constant_override("separation", 2)
		brow.add_child(binfo)

		var btitle := Label.new()
		btitle.text = ("%s (Diraih)" % bname) if owned else ("%s (Belum diraih)" % bname)
		btitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btitle.add_theme_font_override("font", AssetLoader.get_font_display(true))
		btitle.add_theme_font_size_override("font_size", 14)
		btitle.add_theme_color_override("font_color", Color("#F9D877") if owned else Color("#A59487"))
		binfo.add_child(btitle)

		var bcond := Label.new()
		bcond.text = str(bdef.get("cond", ""))
		bcond.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bcond.add_theme_font_override("font", AssetLoader.get_font_ui(false))
		bcond.add_theme_font_size_override("font_size", 12)
		bcond.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM_DARK)
		binfo.add_child(bcond)

	# Kanan: Epilog Sejarah & Referensi
	var ep_panel := PanelContainer.new()
	ep_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_panel.size_flags_stretch_ratio = 1.30
	ep_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))
	mid_row.add_child(ep_panel)

	var ep_outer := VBoxContainer.new()
	ep_outer.add_theme_constant_override("separation", 6)
	ep_panel.add_child(ep_outer)

	var ep_h := Label.new()
	ep_h.text = "EPILOG SEJARAH & PENGAKUAN PAHLAWAN NASIONAL"
	ep_h.add_theme_font_override("font", AssetLoader.get_font_display(true))
	ep_h.add_theme_font_size_override("font_size", 16)
	ep_h.add_theme_color_override("font_color", Color("#F5DFAA"))
	ep_outer.add_child(ep_h)

	ep_outer.add_child(_make_gold_divider())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ep_outer.add_child(scroll)

	var ep_box := VBoxContainer.new()
	ep_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_box.add_theme_constant_override("separation", 9)
	scroll.add_child(ep_box)

	var ep_parchment := PanelContainer.new()
	ep_parchment.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(12, 4))
	ep_box.add_child(ep_parchment)

	var ep_text := RichTextLabel.new()
	ep_text.bbcode_enabled = true
	ep_text.fit_content = true
	ep_text.scroll_active = false
	ep_text.add_theme_font_override("normal_font", AssetLoader.get_font_serif(false, false))
	ep_text.add_theme_font_override("bold_font", AssetLoader.get_font_serif(true, false))
	ep_text.add_theme_font_override("italics_font", AssetLoader.get_font_serif(false, true))
	ep_text.add_theme_font_override("bold_italics_font", AssetLoader.get_font_serif(true, true))
	ep_text.add_theme_font_size_override("normal_font_size", 14)
	ep_text.add_theme_font_size_override("bold_font_size", 14)
	ep_text.add_theme_font_size_override("italics_font_size", 14)
	ep_text.add_theme_font_size_override("bold_italics_font_size", 14)
	ep_text.add_theme_constant_override("line_separation", 1)
	ep_text.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	ep_text.text = (
		"Ratu Kalinyamat (Retna Kencana) memimpin Jepara pada 1549/1550 hingga wafat tahun [b]1579[/b] dan dimakamkan di [b]Masjid Mantingan[/b] (1559 M / 1481 Saka, candrasengkala [i]Rupa Brahmana Warna Sari[/i]).\n"
		+ "[font_size=7]\n[/font_size]"
		+ "Ia memajukan niaga [i]commenda[/i] di 4 pelabuhan (Jepara, Juana, Rembang, Lasem), seni ukir Mantingan, Benteng Kalinyamat (5-6 km), serta aliansi Johor, Hitu, dan Aceh. Keberanian armada 1551 dan 1574 ke Malaka membuatnya dijuluki [i]Rainha de Japara[/i] dan [i]De Kranige Dame[/i].\n"
		+ "[font_size=7]\n[/font_size]"
		+ "[color=#74281C][b]Penghargaan Negara:[/b] Pada [b]10 November 2023[/b], Pemerintah RI resmi menetapkan Ratu Kalinyamat sebagai [b]Pahlawan Nasional Republik Indonesia[/b].[/color]"
	)
	ep_parchment.add_child(ep_text)

	var ref_h := Label.new()
	ref_h.text = "Referensi Sejarah Utama (S1-S4):"
	ref_h.add_theme_font_override("font", AssetLoader.get_font_display(true))
	ref_h.add_theme_font_size_override("font_size", 14)
	ref_h.add_theme_color_override("font_color", Color("#F5DFAA"))
	ep_box.add_child(ref_h)

	var ref_grid := GridContainer.new()
	ref_grid.columns = 2
	ref_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ref_grid.add_theme_constant_override("h_separation", 10)
	ref_grid.add_theme_constant_override("v_separation", 8)
	ep_box.add_child(ref_grid)

	var refs: Variant = ref_dict.get("references", [])
	if refs is Array:
		var ref_arr: Array = refs
		for r: Variant in ref_arr:
			if r is Dictionary:
				var r_dict: Dictionary = r
				var r_card := PanelContainer.new()
				r_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				r_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
				r_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(8, AssetLoader.COLOR_TAG_FAKTA))
				ref_grid.add_child(r_card)

				var rl := Label.new()
				rl.text = "[%s] %s" % [str(r_dict.get("code", "")), str(r_dict.get("citation", ""))]
				rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rl.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
				rl.add_theme_font_size_override("font_size", 12)
				rl.add_theme_constant_override("line_spacing", 1)
				rl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
				r_card.add_child(rl)

	# Aksi Bawah
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 16)
	vbox.add_child(footer)

	var replay_btn := Button.new()
	replay_btn.text = "Main Lagi dari Awal"
	replay_btn.custom_minimum_size = Vector2(252, 44)
	replay_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	replay_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	replay_btn.add_theme_font_size_override("font_size", 14)
	replay_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	replay_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_TERRACOTTA_DARK, AssetLoader.COLOR_GOLD_MUTED))
	replay_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_TERRACOTTA, AssetLoader.COLOR_GOLD))
	replay_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_TERRACOTTA_DARK.darkened(0.2), AssetLoader.COLOR_GOLD))
	var reset_dialog := ConfirmationDialog.new()
	reset_dialog.name = "ConfirmReplayDialog"
	reset_dialog.title = "Main Lagi dari Awal?"
	reset_dialog.dialog_text = "Skor, arsip, lencana, dan progres level akan dihapus. Lanjutkan?"
	reset_dialog.ok_button_text = "Ya, Mulai Ulang"
	reset_dialog.cancel_button_text = "Batal"
	reset_dialog.confirmed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.reset_progress()
		MissionManager.reset_runtime_steps()
		SceneManager.change_scene(SceneManager.SCENE_LEVEL_1)
	)
	add_child(reset_dialog)
	replay_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		reset_dialog.popup_centered()
	)
	footer.add_child(replay_btn)

	var select_btn := Button.new()
	select_btn.text = "Pilih Level & Ulangi Kuis"
	select_btn.custom_minimum_size = Vector2(232, 44)
	select_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	select_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	select_btn.add_theme_font_size_override("font_size", 14)
	select_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	select_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD))
	select_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, Color("#F9DF8C")))
	select_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK.darkened(0.2), AssetLoader.COLOR_GOLD))
	select_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		SceneManager.change_scene(SceneManager.SCENE_LEVEL_SELECT)
	)
	footer.add_child(select_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Kembali ke Menu Utama"
	menu_btn.custom_minimum_size = Vector2(232, 44)
	menu_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	menu_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	menu_btn.add_theme_font_size_override("font_size", 14)
	menu_btn.add_theme_color_override("font_color", Color("#F8E7BF"))
	menu_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	menu_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	menu_btn.add_theme_stylebox_override("pressed", AssetLoader.create_wood_button_style(false, true))
	menu_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)
	)
	footer.add_child(menu_btn)


func _make_stat_item(label_text: String, value_text: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	var l := Label.new()
	l.text = label_text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM_DARK)
	col.add_child(l)
	var v := Label.new()
	v.text = value_text
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_theme_font_override("font", AssetLoader.get_font_display(true))
	v.add_theme_font_size_override("font_size", 18)
	v.add_theme_color_override("font_color", Color("#F9D877"))
	col.add_child(v)
	return col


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
