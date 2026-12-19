extends Control
## Tantangan 2A: Simulasi Peta Niaga Commenda Nusantara (terinspirasi 80 Days).
## Kiri: Peta Laut Nusantara interaktif (klik pelabuhan langsung di peta + kapal berlayar).
## Kanan: Manifest Muatan Commenda di atas lembaran perkamen.

signal challenge_completed(success: bool)
signal challenge_closed()

const DATA_PATH := "res://Data/Historical_Data/level2_trade.json"
const MAP_WIDGET_SCRIPT := preload("res://Scripts/UI/NusantaraMapWidget.gd")

var _data: Dictionary = {}
var _turns: Array = []
var _turn_idx: int = 0
var _turn_answered: bool = false

var _map_widget: Control
var _progress_label: Label
var _commodity_label: Label
var _origin_label: Label
var _desc_label: Label
var _tag_panel: PanelContainer
var _tag_label: Label
var _ports_row: HBoxContainer
var _step_pills: Array[PanelContainer] = []
var _feedback_label: RichTextLabel
var _next_btn: Button


func _ready() -> void:
	theme = AssetLoader.build_theme()
	var loaded: Variant = AssetLoader.load_json_file(DATA_PATH)
	_data = loaded if loaded is Dictionary else {}
	var raw_turns: Variant = _data.get("turns", [])
	_turns = raw_turns if raw_turns is Array else []
	_build_ui()
	_show_turn()


func _show_turn() -> void:
	if _turn_idx >= _turns.size():
		challenge_completed.emit(true)
		return

	_turn_answered = false
	var turn: Dictionary = _turns[_turn_idx]
	_progress_label.text = "GILIRAN NIAGA %d / %d" % [_turn_idx + 1, _turns.size()]
	_commodity_label.text = str(turn.get("commodity", ""))
	_origin_label.text = "Pelabuhan Muat: " + str(turn.get("origin_port", ""))
	_desc_label.text = str(turn.get("description", ""))

	var tag := str(turn.get("source_tag", "FAKTA")).to_upper()
	_tag_label.text = tag
	_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))

	if _map_widget != null:
		_map_widget.call("reset_route")
		_map_widget.call("set_external_hover", "")
		_map_widget.set("interactive_enabled", true)

	_update_step_pills()
	_feedback_label.text = "[color=#614937][i]Baca petunjuk muatan di kartu kanan, lalu klik pelabuhan tujuan pada Peta atau tombol bandar di bawah.[/i][/color]"
	_next_btn.visible = false
	_reset_port_button_styles()
	_set_port_buttons_disabled(false)


func _update_step_pills() -> void:
	for i in range(_step_pills.size()):
		var pill: PanelContainer = _step_pills[i]
		var lbl := pill.get_child(0) as Label
		if i < _turn_idx:
			pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD, 10, 1, 4))
			lbl.add_theme_color_override("font_color", Color("#FFF6E3"))
		elif i == _turn_idx:
			pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD, 10, 2, 4))
			lbl.add_theme_color_override("font_color", Color("#F9DF8C"))
		else:
			pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color("#E5D6BA"), Color("#A9926E"), 10, 1, 4))
			lbl.add_theme_color_override("font_color", Color("#5C4835"))


func _reset_port_button_styles() -> void:
	for child in _ports_row.get_children():
		if child is Button:
			var b := child as Button
			b.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD_MUTED))
			b.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, AssetLoader.COLOR_GOLD))
			b.add_theme_stylebox_override("focus", AssetLoader.create_focus_ring_style(AssetLoader.COLOR_GOLD, 6, 2))
			b.add_theme_color_override("font_color", Color("#FFF6E3"))
			b.add_theme_color_override("font_focus_color", Color("#FFF6E3"))
			b.add_theme_color_override("font_hover_color", Color("#FFF8E8"))


func _on_port_chosen(port_name: String) -> void:
	if _turn_answered or _turn_idx >= _turns.size():
		return
	var turn: Dictionary = _turns[_turn_idx]
	var correct_port := str(turn.get("correct_port", ""))
	var step_id := "l2_trade_" + str(turn.get("id", str(_turn_idx)))

	if port_name == correct_port:
		_turn_answered = true
		var gained := GameManager.add_challenge_score(step_id, true)
		AudioManager.play_sfx("correct")
		if _map_widget != null:
			_map_widget.call("sail_to_port", port_name, true)
			_map_widget.set("interactive_enabled", false)
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_feedback_label.text = "[color=#1B6A42][b]RUTE NIAGA TEPAT (%s)![/b][/color] " % pts_note + str(turn.get("feedback_correct", ""))
		for child in _ports_row.get_children():
			if child is Button:
				var b := child as Button
				var is_chosen_port := b.text.ends_with(port_name)
				if is_chosen_port:
					b.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
					b.add_theme_color_override("font_disabled_color", Color("#FFF6E3"))
				else:
					b.add_theme_stylebox_override("disabled", AssetLoader.create_panel_style(Color("#E8DEC8"), Color("#B9A483"), 4, 1, 8))
					b.add_theme_color_override("font_disabled_color", Color("#5B4736"))
		_set_port_buttons_disabled(true)
		_next_btn.visible = true
		if _turn_idx == _turns.size() - 1:
			_next_btn.text = "Selesai & Simpan Hasil"
			_next_btn.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9"))
		else:
			_next_btn.text = "Giliran Berikutnya"
			_next_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	else:
		GameManager.add_challenge_score(step_id, false)
		AudioManager.play_sfx("wrong")
		if _map_widget != null:
			_map_widget.call("sail_to_port", port_name, false)
		_feedback_label.text = "[color=#9E2F24][b]Rute Belum Tepat (0 Poin).[/b][/color] " + str(turn.get("feedback_wrong", "")) + " Coba arahkan jung ke bandar lain!"


func _on_next_pressed() -> void:
	AudioManager.play_sfx("click")
	_turn_idx += 1
	_show_turn()


func _set_port_buttons_disabled(disabled_state: bool) -> void:
	for child in _ports_row.get_children():
		if child is Button:
			child.disabled = disabled_state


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
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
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
	vbox.add_child(header)

	var title := Label.new()
	title.text = str(_data.get("title", "Tantangan 2A: Simulasi Niaga Commenda"))
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.icon = AssetLoader.get_ui_icon("close", Color("#FFF7E6"))
	close_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	close_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		# Giliran terakhir sudah dijawab benar: menutup panel tetap dihitung selesai
		if _turn_answered and _turn_idx >= _turns.size() - 1:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	header.add_child(close_btn)

	# Strip informasi sistem Commenda
	var info_box := PanelContainer.new()
	info_box.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(9, AssetLoader.COLOR_SEA_TEAL))
	vbox.add_child(info_box)

	var info_lbl := Label.new()
	info_lbl.text = str(_data.get("commenda_info", ""))
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	info_lbl.add_theme_font_size_override("font_size", 13)
	info_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	info_box.add_child(info_lbl)

	# Split utama: Kiri = Peta Laut Nusantara Interaktif, Kanan = Manifest Muatan Commenda
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	vbox.add_child(split)

	var map_frame := PanelContainer.new()
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.size_flags_stretch_ratio = 1.22
	map_frame.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 4, 2, 4))
	split.add_child(map_frame)

	_map_widget = MAP_WIDGET_SCRIPT.new()
	_map_widget.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_widget.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_widget.custom_minimum_size = Vector2(460, 260)
	var ports: Array = _data.get("ports", ["Malaka", "Maluku", "Banten", "Makassar"])
	_map_widget.call("configure_trade_mode", ports)
	_map_widget.connect("port_clicked", _on_port_chosen)
	map_frame.add_child(_map_widget)

	# Kanan: Manifest Muatan
	var turn_card := PanelContainer.new()
	turn_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	turn_card.size_flags_stretch_ratio = 0.95
	turn_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(14, AssetLoader.COLOR_GOLD_DARK))
	split.add_child(turn_card)

	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 8)
	turn_card.add_child(tv)

	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 6)
	tv.add_child(th)

	_progress_label = Label.new()
	_progress_label.add_theme_font_override("font", AssetLoader.get_font_display(false))
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.add_theme_color_override("font_color", AssetLoader.COLOR_GOLD_DARK)
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(_progress_label)

	_tag_panel = PanelContainer.new()
	th.add_child(_tag_panel)
	_tag_label = Label.new()
	_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_tag_label.add_theme_font_size_override("font_size", 11)
	_tag_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_tag_panel.add_child(_tag_label)

	# Indikator 6 langkah giliran
	var stepper_row := HBoxContainer.new()
	stepper_row.add_theme_constant_override("separation", 6)
	tv.add_child(stepper_row)
	_step_pills.clear()
	for si in range(6):
		var sp := PanelContainer.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sp_lbl := Label.new()
		sp_lbl.text = str(si + 1)
		sp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sp_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		sp_lbl.add_theme_font_size_override("font_size", 11)
		sp.add_child(sp_lbl)
		stepper_row.add_child(sp)
		_step_pills.append(sp)

	_commodity_label = Label.new()
	_commodity_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_commodity_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_commodity_label.add_theme_font_size_override("font_size", 20)
	_commodity_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	tv.add_child(_commodity_label)

	_origin_label = Label.new()
	_origin_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_origin_label.add_theme_font_size_override("font_size", 13)
	_origin_label.add_theme_color_override("font_color", AssetLoader.COLOR_SEA_TEAL_DARK)
	tv.add_child(_origin_label)

	var trule := ColorRect.new()
	trule.custom_minimum_size = Vector2(0, 1)
	trule.color = AssetLoader.COLOR_PARCHMENT_RULE
	tv.add_child(trule)

	var clue_card := PanelContainer.new()
	clue_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	clue_card.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color("#FBF4E5"), Color("#C8B38E"), 6, 1, 12))
	tv.add_child(clue_card)

	var clue_v := VBoxContainer.new()
	clue_v.add_theme_constant_override("separation", 5)
	clue_card.add_child(clue_v)

	var clue_head := Label.new()
	clue_head.text = "PETUNJUK PELAYARAN:"
	clue_head.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	clue_head.add_theme_font_size_override("font_size", 11)
	clue_head.add_theme_color_override("font_color", AssetLoader.COLOR_GOLD_DARK)
	clue_v.add_child(clue_head)

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	_desc_label.add_theme_font_size_override("font_size", 15)
	_desc_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	_desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	clue_v.add_child(_desc_label)

	var prompt_banner := PanelContainer.new()
	prompt_banner.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 1, 9))
	tv.add_child(prompt_banner)
	var prompt_lbl := Label.new()
	prompt_lbl.text = "Kirim ke bandar mana? Klik pin di Peta atau pilih tombol di bawah."
	prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	prompt_lbl.add_theme_font_size_override("font_size", 12)
	prompt_lbl.add_theme_color_override("font_color", Color("#F5DFAA"))
	prompt_banner.add_child(prompt_lbl)

	# Tombol Pelabuhan Tujuan
	_ports_row = HBoxContainer.new()
	_ports_row.add_theme_constant_override("separation", 10)
	vbox.add_child(_ports_row)

	for p in ports:
		var pname := str(p)
		var btn := Button.new()
		btn.text = pname
		btn.icon = AssetLoader.get_ui_icon("anchor", Color("#F9DF8C"))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 42)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		btn.add_theme_font_size_override("font_size", 14)
		btn.pressed.connect(_on_port_chosen.bind(pname))
		btn.mouse_entered.connect(func():
			if _map_widget != null and not _turn_answered:
				_map_widget.call("set_external_hover", pname)
		)
		btn.mouse_exited.connect(func():
			if _map_widget != null:
				_map_widget.call("set_external_hover", "")
		)
		_ports_row.add_child(btn)
	_reset_port_button_styles()

	_feedback_label = RichTextLabel.new()
	_feedback_label.bbcode_enabled = true
	_feedback_label.custom_minimum_size = Vector2(0, 56)
	_feedback_label.add_theme_font_size_override("normal_font_size", 14)
	_feedback_label.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	vbox.add_child(_feedback_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(footer)

	_next_btn = Button.new()
	_next_btn.text = "Giliran Berikutnya"
	_next_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	_next_btn.custom_minimum_size = Vector2(230, 40)
	_next_btn.visible = false
	_next_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_next_btn.pressed.connect(_on_next_pressed)
	footer.add_child(_next_btn)
