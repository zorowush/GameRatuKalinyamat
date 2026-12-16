extends Control
## Layar Tentang Game, Tim Pengembang & Daftar Pustaka Referensi Sejarah (S1-S4).

const REF_PATH := "res://Data/Historical_Data/references.json"
const BG_TEXTURE_PATH := "res://Assets/UI/MainMenu/bg_demak_senja.png"
const CORNER_TEXTURE_PATH := "res://Assets/UI/MainMenu/ukiran_sudut_jawa.png"


func _ready() -> void:
	theme = AssetLoader.build_theme()
	_build_ui()


func _on_back_pressed() -> void:
	AudioManager.play_sfx("click")
	SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)


func _build_ui() -> void:
	var data: Variant = AssetLoader.load_json_file(REF_PATH)
	var ref_dict: Dictionary = data if data is Dictionary else {}

	_build_heritage_backdrop()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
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
	title.text = "TENTANG GAME & REFERENSI SEJARAH"
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#F5DFAA"))
	title_col.add_child(title)

	var game_title_str: String = str(ref_dict.get("game_title", "Jejak Sang Ratu: Kejayaan Jepara"))
	var subtitle := Label.new()
	subtitle.text = "%s | Game Edukasi Sejarah Nusantara Abad ke-16" % game_title_str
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

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)

	# Panel Tim Pengembang
	var team_panel := PanelContainer.new()
	team_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))
	content.add_child(team_panel)

	var team_box := VBoxContainer.new()
	team_box.add_theme_constant_override("separation", 6)
	team_panel.add_child(team_box)

	var team_heading := Label.new()
	team_heading.text = "TIM PENGEMBANG & KONTEKS AKADEMIK"
	team_heading.add_theme_font_override("font", AssetLoader.get_font_display(true))
	team_heading.add_theme_font_size_override("font_size", 16)
	team_heading.add_theme_color_override("font_color", Color("#F5DFAA"))
	team_box.add_child(team_heading)

	var course_lbl := Label.new()
	course_lbl.text = "%s | Dosen Pengampu: %s" % [
		str(ref_dict.get("course", "Mata Kuliah Game Programming")),
		str(ref_dict.get("lecturer", "A. Faiq Abror")),
	]
	course_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	course_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	course_lbl.add_theme_font_size_override("font_size", 13)
	course_lbl.add_theme_color_override("font_color", Color("#E8C472"))
	team_box.add_child(course_lbl)

	team_box.add_child(_make_gold_divider())

	var members_row := HBoxContainer.new()
	members_row.add_theme_constant_override("separation", 10)
	team_box.add_child(members_row)

	var members: Variant = ref_dict.get("team", [])
	if members is Array:
		var member_arr: Array = members
		for m: Variant in member_arr:
			if m is Dictionary:
				var m_dict: Dictionary = m
				var m_card := PanelContainer.new()
				m_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				m_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(10, AssetLoader.COLOR_GOLD_DARK))
				members_row.add_child(m_card)

				var m_col := VBoxContainer.new()
				m_col.add_theme_constant_override("separation", 2)
				m_card.add_child(m_col)

				var name_lbl := Label.new()
				name_lbl.text = str(m_dict.get("name", ""))
				name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				name_lbl.add_theme_font_override("font", AssetLoader.get_font_display(true))
				name_lbl.add_theme_font_size_override("font_size", 14)
				name_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
				m_col.add_child(name_lbl)

				var role_lbl := Label.new()
				role_lbl.text = str(m_dict.get("role", ""))
				role_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				role_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
				role_lbl.add_theme_font_size_override("font_size", 12)
				role_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_TERRACOTTA_DARK)
				m_col.add_child(role_lbl)

				var scope_lbl := Label.new()
				scope_lbl.text = str(m_dict.get("scope", ""))
				scope_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				scope_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
				scope_lbl.add_theme_font_size_override("font_size", 12)
				scope_lbl.add_theme_constant_override("line_spacing", 1)
				scope_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
				m_col.add_child(scope_lbl)

	# Panel Prinsip Akurasi Sejarah
	var policy_panel := PanelContainer.new()
	policy_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_SEA_TEAL, 8, 2, 11))
	content.add_child(policy_panel)

	var policy_box := VBoxContainer.new()
	policy_box.add_theme_constant_override("separation", 6)
	policy_panel.add_child(policy_box)

	var policy_heading := Label.new()
	policy_heading.text = "PRINSIP AKURASI & TRANSPARANSI SEJARAH"
	policy_heading.add_theme_font_override("font", AssetLoader.get_font_display(true))
	policy_heading.add_theme_font_size_override("font_size", 15)
	policy_heading.add_theme_color_override("font_color", Color("#F5DFAA"))
	policy_box.add_child(policy_heading)

	var policy_card := PanelContainer.new()
	policy_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(10, 4))
	policy_box.add_child(policy_card)

	var policy_lbl := Label.new()
	policy_lbl.text = str(ref_dict.get("historical_policy", ""))
	policy_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	policy_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	policy_lbl.add_theme_font_size_override("font_size", 13)
	policy_lbl.add_theme_constant_override("line_spacing", 1)
	policy_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	policy_card.add_child(policy_lbl)

	# Panel Daftar Pustaka S1-S4
	var ref_panel := PanelContainer.new()
	ref_panel.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(12, 8))
	content.add_child(ref_panel)

	var ref_box := VBoxContainer.new()
	ref_box.add_theme_constant_override("separation", 6)
	ref_panel.add_child(ref_box)

	var ref_heading := Label.new()
	ref_heading.text = "REFERENSI SEJARAH UTAMA (S1-S4)"
	ref_heading.add_theme_font_override("font", AssetLoader.get_font_display(true))
	ref_heading.add_theme_font_size_override("font_size", 16)
	ref_heading.add_theme_color_override("font_color", Color("#F5DFAA"))
	ref_box.add_child(ref_heading)

	ref_box.add_child(_make_gold_divider())

	var refs: Variant = ref_dict.get("references", [])
	if refs is Array:
		var ref_arr: Array = refs
		for r: Variant in ref_arr:
			if r is Dictionary:
				var r_dict: Dictionary = r
				var tag_str: String = str(r_dict.get("source_tag", "FAKTA")).to_upper()
				var ref_card := PanelContainer.new()
				ref_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(8, AssetLoader.get_tag_color(tag_str)))
				ref_box.add_child(ref_card)

				var r_row := HBoxContainer.new()
				r_row.add_theme_constant_override("separation", 10)
				ref_card.add_child(r_row)

				var code_pill := PanelContainer.new()
				code_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				code_pill.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag_str))
				r_row.add_child(code_pill)

				var code_lbl := Label.new()
				code_lbl.text = "%s | %s" % [str(r_dict.get("code", "")), tag_str]
				code_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
				code_lbl.add_theme_font_size_override("font_size", 11)
				code_lbl.add_theme_color_override("font_color", Color("#FFF7E6"))
				code_pill.add_child(code_lbl)

				var r_lbl := Label.new()
				r_lbl.text = str(r_dict.get("citation", ""))
				r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				r_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
				r_lbl.add_theme_font_size_override("font_size", 13)
				r_lbl.add_theme_constant_override("line_spacing", 1)
				r_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
				r_row.add_child(r_lbl)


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
