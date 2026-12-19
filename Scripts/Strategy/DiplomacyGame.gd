extends Control
## Tantangan 2B: Balai Audiensi & Surat Utusan Kerajaan Nusantara (Johor 1550, Hitu 1565, Aceh 1573).
## Bergaya surat kerajaan lontar berbingkai kayu jati & stempel sumber historis.

signal challenge_completed(success: bool)
signal challenge_closed()

const DATA_PATH := "res://Data/Historical_Data/level2_diplomacy.json"

var _data: Dictionary = {}
var _missions: Array = []
var _idx: int = 0
var _answered: bool = false

var _envoy_label: Label
var _progress_label: Label
var _tag_panel: PanelContainer
var _tag_label: Label
var _petition_label: Label
var _options_box: VBoxContainer
var _feedback_label: RichTextLabel
var _next_btn: Button


func _ready() -> void:
	theme = AssetLoader.build_theme()
	var loaded: Variant = AssetLoader.load_json_file(DATA_PATH)
	_data = loaded if loaded is Dictionary else {}
	var raw_missions: Variant = _data.get("missions", [])
	_missions = raw_missions if raw_missions is Array else []
	_build_ui()
	_show_mission()


func _show_mission() -> void:
	if _idx >= _missions.size():
		challenge_completed.emit(true)
		return

	_answered = false
	var m: Dictionary = _missions[_idx]
	_progress_label.text = "AUDIENSI UTUSAN %d / %d" % [_idx + 1, _missions.size()]
	_envoy_label.text = str(m.get("envoy_name", ""))
	_petition_label.text = str(m.get("petition", ""))

	var tag := str(m.get("source_tag", "FAKTA")).to_upper()
	_tag_label.text = tag
	_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))

	for c in _options_box.get_children():
		_options_box.remove_child(c)
		c.queue_free()

	var opt_focus_sb := AssetLoader.create_focus_ring_style(AssetLoader.COLOR_GOLD, 4, 2)

	var options: Array = m.get("options", [])
	for i in range(options.size()):
		var opt: Dictionary = options[i]
		var btn := Button.new()
		btn.text = "%s. %s" % [char(65 + i), str(opt.get("text", ""))]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		btn.add_theme_color_override("font_focus_color", AssetLoader.COLOR_INK)
		btn.add_theme_color_override("font_hover_color", Color("#F8F1E3"))
		btn.add_theme_color_override("font_pressed_color", Color("#F8F1E3"))
		btn.add_theme_stylebox_override("normal", AssetLoader.create_parchment_card_style(12, AssetLoader.COLOR_GOLD_DARK))
		btn.add_theme_stylebox_override("focus", opt_focus_sb)
		btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
		btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD))
		btn.pressed.connect(_on_option_chosen.bind(i))
		_options_box.add_child(btn)

	_feedback_label.text = "[color=#614937][i]Tentukan titah diplomatik Ratu Kalinyamat untuk surat utusan kerajaan ini.[/i][/color]"
	_next_btn.visible = false


func _on_option_chosen(opt_idx: int) -> void:
	if _answered or _idx >= _missions.size():
		return
	var m: Dictionary = _missions[_idx]
	var options: Array = m.get("options", [])
	var chosen: Dictionary = options[opt_idx]
	var step_id := "l2_dip_" + str(m.get("id", str(_idx)))

	if bool(chosen.get("is_correct", false)):
		_answered = true
		var gained := GameManager.add_challenge_score(step_id, true)
		AudioManager.play_sfx("correct")
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_feedback_label.text = "[color=#1B6A42][b]KEPUTUSAN DIPLOMATIK TEPAT (%s)![/b][/color] " % pts_note + str(chosen.get("feedback", ""))
		var children := _options_box.get_children()
		for ci in range(children.size()):
			if children[ci] is Button:
				var b := children[ci] as Button
				b.disabled = true
				if ci == opt_idx:
					b.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
					b.add_theme_color_override("font_disabled_color", Color("#FFF8E8"))
				else:
					b.add_theme_stylebox_override("disabled", AssetLoader.create_panel_style(Color("#EAE0CC"), Color("#B8A586"), 4, 1, 12))
					b.add_theme_color_override("font_disabled_color", Color("#4F3B2B"))
		_next_btn.visible = true
		if _idx == _missions.size() - 1:
			_next_btn.text = "Selesai Diplomasi"
			_next_btn.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9"))
		else:
			_next_btn.text = "Sambut Utusan Berikutnya"
			_next_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	else:
		GameManager.add_challenge_score(step_id, false)
		AudioManager.play_sfx("wrong")
		_feedback_label.text = "[color=#9E2F24][b]Kurang Tepat (0 Poin).[/b][/color] " + str(chosen.get("feedback", "")) + " Pertimbangkan kembali pilihan lainnya!"


func _on_next_pressed() -> void:
	AudioManager.play_sfx("click")
	_idx += 1
	_show_mission()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.07, 0.06, 0.80)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 70)
	margin.add_theme_constant_override("margin_right", 70)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var desk := PanelContainer.new()
	desk.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 10))
	margin.add_child(desk)

	var sheet := PanelContainer.new()
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(20, 3))
	desk.add_child(sheet)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	sheet.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = str(_data.get("title", "Tantangan 2B: Balai Diplomasi Nusantara"))
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 21)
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
		# Utusan terakhir sudah dijawab benar: menutup panel tetap dihitung selesai
		if _answered and _idx >= _missions.size() - 1:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	header.add_child(close_btn)

	# Surat Utusan Kerajaan
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(16, AssetLoader.COLOR_SEA_TEAL))
	vbox.add_child(card)

	var card_row := HBoxContainer.new()
	card_row.add_theme_constant_override("separation", 16)
	card.add_child(card_row)

	var pwrap := PanelContainer.new()
	pwrap.custom_minimum_size = Vector2(104, 104)
	pwrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pwrap.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_DARK, 4, 2, 4))
	card_row.add_child(pwrap)

	var envoy_portrait := TextureRect.new()
	envoy_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	envoy_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	envoy_portrait.custom_minimum_size = Vector2(92, 92)
	envoy_portrait.texture = AssetLoader.load_texture_or_placeholder(
		"res://Assets/Characters/portrait_utusan.png", Vector2i(96, 96), AssetLoader.COLOR_SEA_TEAL, AssetLoader.COLOR_GOLD, "ship"
	)
	pwrap.add_child(envoy_portrait)

	var cv := VBoxContainer.new()
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_theme_constant_override("separation", 6)
	card_row.add_child(cv)

	var ch := HBoxContainer.new()
	cv.add_child(ch)

	_progress_label = Label.new()
	_progress_label.add_theme_font_override("font", AssetLoader.get_font_display(false))
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.add_theme_color_override("font_color", AssetLoader.COLOR_GOLD_DARK)
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch.add_child(_progress_label)

	_tag_panel = PanelContainer.new()
	ch.add_child(_tag_panel)
	_tag_label = Label.new()
	_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_tag_label.add_theme_font_size_override("font_size", 11)
	_tag_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_tag_panel.add_child(_tag_label)

	_envoy_label = Label.new()
	_envoy_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_envoy_label.add_theme_font_size_override("font_size", 20)
	_envoy_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	cv.add_child(_envoy_label)

	_petition_label = Label.new()
	_petition_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_petition_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	_petition_label.add_theme_font_size_override("font_size", 15)
	_petition_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	cv.add_child(_petition_label)

	_options_box = VBoxContainer.new()
	_options_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_options_box.add_theme_constant_override("separation", 9)
	vbox.add_child(_options_box)

	_feedback_label = RichTextLabel.new()
	_feedback_label.bbcode_enabled = true
	_feedback_label.custom_minimum_size = Vector2(0, 62)
	_feedback_label.add_theme_font_size_override("normal_font_size", 14)
	_feedback_label.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	vbox.add_child(_feedback_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(footer)

	_next_btn = Button.new()
	_next_btn.text = "Sambut Utusan Berikutnya"
	_next_btn.icon = AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	_next_btn.custom_minimum_size = Vector2(240, 40)
	_next_btn.visible = false
	_next_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_next_btn.pressed.connect(_on_next_pressed)
	footer.add_child(_next_btn)
