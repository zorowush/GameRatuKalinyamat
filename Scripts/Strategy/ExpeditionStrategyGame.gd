extends Control
## Tantangan 3A: Meja Dewan Perang Ekspedisi Malaka 1551 & 1574 + Refleksi Objektif.
## Menampilkan Peta Armada Selat Malaka (NusantaraMapWidget), 3 Semangat Armada,
## serta refleksi sebab kegagalan historis tanpa memalsukan sejarah.

signal challenge_completed(success: bool)
signal challenge_closed()

const DATA_PATH := "res://Data/Historical_Data/level3_expedition.json"
const MAP_WIDGET_SCRIPT := preload("res://Scripts/UI/NusantaraMapWidget.gd")

var _data: Dictionary = {}
var _scenarios: Array = []
var _idx: int = 0
var _spirit: int = 3
var _max_spirit: int = 3
var _answered: bool = false
var _in_reflection: bool = false

var _map_widget: Control
var _phase_pills: Array[PanelContainer] = []
var _fleet_label: Label
var _spirit_label: Label
var _era_label: Label
var _tag_panel: PanelContainer
var _tag_label: Label
var _situation_label: Label
var _options_box: VBoxContainer
var _reflection_checks: Dictionary = {}
var _feedback_label: RichTextLabel
var _action_btn: Button
var _retry_btn: Button


func _ready() -> void:
	theme = AssetLoader.build_theme()
	var loaded: Variant = AssetLoader.load_json_file(DATA_PATH)
	_data = loaded if loaded is Dictionary else {}
	var raw_sc: Variant = _data.get("scenarios", [])
	_scenarios = raw_sc if raw_sc is Array else []
	_max_spirit = int(_data.get("max_spirit", 3))
	_spirit = _max_spirit
	_build_ui()
	_show_scenario()


func _update_spirit_display() -> void:
	var hearts := ""
	for i in range(_max_spirit):
		hearts += "★ " if i < _spirit else "☆ "
	_spirit_label.text = "Semangat Armada: %s(%d/%d)" % [hearts, _spirit, _max_spirit]


func _show_scenario() -> void:
	_in_reflection = false
	_answered = false
	_retry_btn.visible = false
	_update_spirit_display()
	_update_war_timeline()

	if _idx >= _scenarios.size():
		_show_reflection_phase()
		return

	if _map_widget != null:
		_map_widget.call("set_expedition_progress", _idx, _scenarios.size())

	var sc: Dictionary = _scenarios[_idx]
	_era_label.text = "Babak %d/%d: %s" % [_idx + 1, _scenarios.size(), str(sc.get("era", ""))]
	_situation_label.text = str(sc.get("situation", ""))
	if _fleet_label != null:
		var is_1551 := str(sc.get("id", "")).contains("1551")
		_fleet_label.text = (
			"Kekuatan Armada 1551: 40 Kapal Jepara (200 Kapal Sekutu Johor)  |  4.000-5.000 Prajurit"
			if is_1551
			else "Kekuatan Armada 1574: 300 Kapal Jepara (80 Jung Besar)  |  15.000 Prajurit"
		)
		_fleet_label.visible = true

	var tag := str(sc.get("source_tag", "FAKTA")).to_upper()
	_tag_label.text = tag
	_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))

	for c in _options_box.get_children():
		_options_box.remove_child(c)
		c.queue_free()

	var opt_focus_sb := AssetLoader.create_focus_ring_style(AssetLoader.COLOR_GOLD, 4, 2)

	var options: Array = sc.get("options", [])
	for i in range(options.size()):
		var opt: Dictionary = options[i]
		var btn := Button.new()
		btn.text = "%s. %s" % [char(65 + i), str(opt.get("text", ""))]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		btn.add_theme_font_size_override("font_size", 13)
		btn.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		btn.add_theme_color_override("font_focus_color", AssetLoader.COLOR_INK)
		btn.add_theme_color_override("font_hover_color", Color("#F8F1E3"))
		btn.add_theme_color_override("font_pressed_color", Color("#F8F1E3"))
		btn.add_theme_stylebox_override("normal", AssetLoader.create_parchment_card_style(10, AssetLoader.COLOR_TERRACOTTA))
		btn.add_theme_stylebox_override("focus", opt_focus_sb)
		btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
		btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD))
		btn.pressed.connect(_on_scenario_option.bind(i))
		_options_box.add_child(btn)

	_feedback_label.text = "[color=#614937][i]Tentukan keputusan taktis Dewan Perang berdasarkan catatan sejarah Ekspedisi Malaka.[/i][/color]"
	_action_btn.visible = false


func _update_war_timeline() -> void:
	var active_step := _scenarios.size() if _in_reflection else _idx
	for i in range(_phase_pills.size()):
		var pill: PanelContainer = _phase_pills[i]
		var lbl := pill.get_child(0) as Label
		if i < active_step or (_in_reflection and _answered):
			pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD, 8, 1, 5))
			lbl.add_theme_color_override("font_color", Color("#FFF6E3"))
		elif i == active_step:
			pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD, 8, 2, 5))
			lbl.add_theme_color_override("font_color", Color("#F9DF8C"))
		else:
			pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color("#E5D6BA"), Color("#A9926E"), 8, 1, 5))
			lbl.add_theme_color_override("font_color", Color("#5C4835"))


func _apply_disabled_option_styles(chosen_idx: int, correct_idx: int) -> void:
	var children := _options_box.get_children()
	for i in range(children.size()):
		if children[i] is Button:
			var b := children[i] as Button
			b.disabled = true
			if i == correct_idx:
				b.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
				b.add_theme_color_override("font_disabled_color", Color("#FFF8E8"))
			elif i == chosen_idx:
				b.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(AssetLoader.COLOR_ERROR, AssetLoader.COLOR_CREAM))
				b.add_theme_color_override("font_disabled_color", Color("#FFF8E8"))
			else:
				b.add_theme_stylebox_override("disabled", AssetLoader.create_panel_style(Color("#EAE0CC"), Color("#B8A586"), 4, 1, 10))
				b.add_theme_color_override("font_disabled_color", Color("#4F3B2B"))


func _on_scenario_option(opt_idx: int) -> void:
	if _answered or _in_reflection:
		return
	var sc: Dictionary = _scenarios[_idx]
	var options: Array = sc.get("options", [])
	var chosen: Dictionary = options[opt_idx]
	var step_id := "l3_exp_" + str(sc.get("id", str(_idx)))

	if bool(chosen.get("is_correct", false)):
		_answered = true
		var gained := GameManager.add_challenge_score(step_id, true)
		AudioManager.play_sfx("correct")
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_feedback_label.text = "[color=#1B6A42][b]KEPUTUSAN STRATEGIS TEPAT (%s)![/b][/color] " % pts_note + str(chosen.get("feedback", ""))
		_apply_disabled_option_styles(opt_idx, opt_idx)
		_action_btn.visible = true
		_action_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
		_action_btn.text = "Masuk ke Refleksi Sejarah" if _idx == _scenarios.size() - 1 else "Skenario Berikutnya"
	else:
		_spirit = maxi(0, _spirit - 1)
		_update_spirit_display()
		GameManager.add_challenge_score(step_id, false)
		AudioManager.play_sfx("wrong")
		if _spirit == 0:
			_feedback_label.text = "[color=#9E2F24][b]Semangat Armada Habis (0 Poin).[/b][/color] " + str(chosen.get("feedback", "")) + " Tekan 'Pulihkan Armada & Coba Lagi' untuk mengulang babak ini!"
			_apply_disabled_option_styles(opt_idx, -1)
			_retry_btn.visible = true
		else:
			_feedback_label.text = "[color=#9E2F24][b]Keputusan Berisiko (0 Poin, -1 Semangat).[/b][/color] " + str(chosen.get("feedback", "")) + " Coba pilih strategi lain!"


func _show_reflection_phase() -> void:
	_in_reflection = true
	_answered = false
	_retry_btn.visible = false
	_update_war_timeline()
	if _fleet_label != null:
		_fleet_label.text = "Evaluasi Historiografi: Bandingkan 4 faktor nyata penyebab kegagalan militer di Selat Malaka."
	if _map_widget != null:
		_map_widget.call("set_expedition_progress", _scenarios.size(), _scenarios.size())
	var ref_data: Dictionary = _data.get("reflection", {})

	_era_label.text = str(ref_data.get("title", "Refleksi Sebab Kegagalan Ekspedisi"))
	_situation_label.text = str(ref_data.get("prompt", ""))
	var tag := str(ref_data.get("source_tag", "FAKTA")).to_upper()
	_tag_label.text = tag
	_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))

	for c in _options_box.get_children():
		_options_box.remove_child(c)
		c.queue_free()
	_reflection_checks.clear()

	var factors: Array = ref_data.get("factors", [])
	for f in factors:
		if f is Dictionary:
			var fid := str(f.get("id", ""))
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(9, AssetLoader.COLOR_GOLD_DARK))
			_options_box.add_child(card)
			var cb := CheckBox.new()
			cb.text = str(f.get("text", ""))
			cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cb.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
			cb.add_theme_font_size_override("font_size", 15)
			card.add_child(cb)
			_reflection_checks[fid] = {"box": cb, "is_true": bool(f.get("is_true", false))}

	_feedback_label.text = "[color=#614937][i]Centang semua faktor historis yang benar (hati-hati terhadap pernyataan keliru), lalu klik 'Periksa Refleksi'.[/i][/color]"
	_action_btn.visible = true
	_action_btn.text = "Periksa Refleksi"
	_action_btn.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9"))


func _on_action_pressed() -> void:
	AudioManager.play_sfx("click")
	if not _in_reflection:
		_idx += 1
		_show_scenario()
		return

	if _answered:
		challenge_completed.emit(true)
		return

	var all_correct := true
	for fid in _reflection_checks.keys():
		var entry: Dictionary = _reflection_checks[fid]
		var cb: CheckBox = entry["box"]
		var expected: bool = bool(entry["is_true"])
		if cb.button_pressed != expected:
			all_correct = false
			break

	var ref_data: Dictionary = _data.get("reflection", {})
	if all_correct:
		_answered = true
		var gained := GameManager.add_challenge_score("l3_exp_reflection", true)
		AudioManager.play_sfx("correct")
		for fid in _reflection_checks.keys():
			(_reflection_checks[fid]["box"] as CheckBox).disabled = true
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_feedback_label.text = "[color=#1B6A42][b]REFLEKSI OBJEKTIF TEPAT (%s)![/b][/color] " % pts_note + str(ref_data.get("summary", ""))
		_action_btn.text = "Selesaikan Tantangan 3A"
		_action_btn.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9"))
	else:
		GameManager.add_challenge_score("l3_exp_reflection", false)
		AudioManager.play_sfx("wrong")
		_feedback_label.text = "[color=#9E2F24][b]Pilihan faktor belum sepenuhnya tepat (0 Poin).[/b][/color] Evaluasi kembali mana faktor militer, koordinasi, logistik, dan cuaca yang benar-benar tercatat dalam sejarah."


func _on_retry_pressed() -> void:
	AudioManager.play_sfx("click")
	_spirit = _max_spirit
	_show_scenario()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.07, 0.06, 0.82)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var desk := PanelContainer.new()
	desk.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 10))
	margin.add_child(desk)

	var sheet := PanelContainer.new()
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(18, 3))
	desk.add_child(sheet)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	sheet.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)

	var title := Label.new()
	title.text = str(_data.get("title", "Tantangan 3A: Dewan Perang Ekspedisi Malaka"))
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var spirit_pill := PanelContainer.new()
	spirit_pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 5, 1, 7))
	header.add_child(spirit_pill)

	_spirit_label = Label.new()
	_spirit_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_spirit_label.add_theme_font_size_override("font_size", 13)
	_spirit_label.add_theme_color_override("font_color", Color("#F9DF8C"))
	spirit_pill.add_child(_spirit_label)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.icon = AssetLoader.get_ui_icon("close", Color("#FFF7E6"))
	close_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	close_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		# Refleksi akhir sudah benar: menutup panel tetap dihitung selesai
		if _in_reflection and _answered:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	header.add_child(close_btn)

	var timeline_row := HBoxContainer.new()
	timeline_row.add_theme_constant_override("separation", 8)
	vbox.add_child(timeline_row)
	_phase_pills.clear()
	for ptitle in ["1. 1551 Aliansi", "2. 1551 Badai", "3. 1574 Armada", "4. 1574 Logistik", "5. Refleksi"]:
		var pp := PanelContainer.new()
		pp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pl := Label.new()
		pl.text = ptitle
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		pl.add_theme_font_size_override("font_size", 11)
		pp.add_child(pl)
		timeline_row.add_child(pp)
		_phase_pills.append(pp)

	# Split Dewan Perang: Kiri = Peta Armada Selat Malaka, Kanan = Skenario & Pilihan Taktis
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	vbox.add_child(split)

	var map_frame := PanelContainer.new()
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.size_flags_stretch_ratio = 1.02
	map_frame.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 4, 2, 4))
	split.add_child(map_frame)

	_map_widget = MAP_WIDGET_SCRIPT.new()
	_map_widget.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_widget.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_widget.custom_minimum_size = Vector2(410, 260)
	_map_widget.call("configure_expedition_mode")
	map_frame.add_child(_map_widget)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 1.25
	right_col.add_theme_constant_override("separation", 10)
	split.add_child(right_col)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(14, AssetLoader.COLOR_TERRACOTTA))
	right_col.add_child(card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	card.add_child(cv)

	var ch := HBoxContainer.new()
	cv.add_child(ch)

	_era_label = Label.new()
	_era_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_era_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_era_label.add_theme_font_size_override("font_size", 16)
	_era_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	_era_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch.add_child(_era_label)

	_tag_panel = PanelContainer.new()
	_tag_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ch.add_child(_tag_panel)
	_tag_label = Label.new()
	_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_tag_label.add_theme_font_size_override("font_size", 11)
	_tag_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_tag_panel.add_child(_tag_label)

	_situation_label = Label.new()
	_situation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_situation_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	_situation_label.add_theme_font_size_override("font_size", 14)
	_situation_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	cv.add_child(_situation_label)

	var fleet_strip := PanelContainer.new()
	fleet_strip.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 5, 1, 7))
	cv.add_child(fleet_strip)
	_fleet_label = Label.new()
	_fleet_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fleet_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_fleet_label.add_theme_font_size_override("font_size", 12)
	_fleet_label.add_theme_color_override("font_color", Color("#F5DFAA"))
	fleet_strip.add_child(_fleet_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(scroll)

	_options_box = VBoxContainer.new()
	_options_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_options_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_options_box)

	_feedback_label = RichTextLabel.new()
	_feedback_label.bbcode_enabled = true
	_feedback_label.custom_minimum_size = Vector2(0, 62)
	_feedback_label.add_theme_font_size_override("normal_font_size", 14)
	_feedback_label.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	vbox.add_child(_feedback_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	_retry_btn = Button.new()
	_retry_btn.text = "Pulihkan Armada & Coba Lagi"
	_retry_btn.icon = AssetLoader.get_ui_icon("retry", Color("#FFF7E6"))
	_retry_btn.visible = false
	_retry_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	_retry_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	_retry_btn.pressed.connect(_on_retry_pressed)
	footer.add_child(_retry_btn)

	_action_btn = Button.new()
	_action_btn.text = "Lanjut"
	_action_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	_action_btn.custom_minimum_size = Vector2(240, 40)
	_action_btn.visible = false
	_action_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_action_btn.pressed.connect(_on_action_pressed)
	footer.add_child(_action_btn)
