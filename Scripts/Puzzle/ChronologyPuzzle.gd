extends Control
## Tantangan 1A: Meja Kronik Konflik Kesultanan Demak.
## 5 kartu manuskrip lontar di atas meja kayu jati; umpan balik memberi petunjuk cerdas
## tanpa membocorkan urutan jawaban, disertai sorotan posisi yang sudah tepat.

signal challenge_completed(success: bool)
signal challenge_closed()

const DATA_PATH := "res://Data/Historical_Data/level1_chronology.json"
const ROMAN_NUMERALS := ["I", "II", "III", "IV", "V"]

var _data: Dictionary = {}
var _current_order: Array = []
var _list_box: VBoxContainer
var _feedback_label: RichTextLabel
var _check_btn: Button
var _finish_btn: Button
var _solved: bool = false
var _last_checked: bool = false


func _ready() -> void:
	theme = AssetLoader.build_theme()
	var loaded: Variant = AssetLoader.load_json_file(DATA_PATH)
	_data = loaded if loaded is Dictionary else {}
	_init_scrambled_order()
	_build_ui()
	_render_cards()


func _init_scrambled_order() -> void:
	var events: Variant = _data.get("events", [])
	_current_order.clear()
	if not (events is Array) or events.is_empty():
		return
	var scramble := [2, 4, 0, 3, 1]
	if events.size() == scramble.size():
		for idx in scramble:
			_current_order.append(events[idx])
	else:
		_current_order = events.duplicate()


func _move_item(index: int, direction: int) -> void:
	if _solved:
		return
	var target := index + direction
	if target < 0 or target >= _current_order.size():
		return
	AudioManager.play_sfx("click")
	_last_checked = false
	var tmp: Variant = _current_order[index]
	_current_order[index] = _current_order[target]
	_current_order[target] = tmp
	_render_cards()


func _on_check_pressed() -> void:
	var wrong_positions: Array[int] = []
	var right_count := 0
	for i in range(_current_order.size()):
		var item: Dictionary = _current_order[i]
		if int(item.get("order", -1)) != i + 1:
			wrong_positions.append(i + 1)
		else:
			right_count += 1

	_last_checked = true
	if wrong_positions.is_empty():
		_solved = true
		var gained := GameManager.add_challenge_score("l1_chronology_solved", true)
		AudioManager.play_sfx("correct")
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_feedback_label.text = "[color=#1B6A42][b]✓ KRONOLOGI TEPAT (%s)![/b][/color] " % pts_note + str(_data.get("success_summary", ""))
		_check_btn.visible = false
		_finish_btn.visible = true
		_render_cards(true)
	else:
		GameManager.add_challenge_score("l1_chronology_solved", false)
		AudioManager.play_sfx("wrong")
		var pos_str := ", ".join(wrong_positions.map(func(n): return ROMAN_NUMERALS[n - 1] if n >= 1 and n <= 5 else str(n)))
		_feedback_label.text = (
			"[color=#9E2F24][b]✕ Urutan belum tepat (0 Poin).[/b][/color] "
			+ "[b]%d dari 5 kartu[/b] sudah berada di posisi benar. Tinjau ulang kartu pada urutan [b]%s[/b]. " % [right_count, pos_str]
			+ "[i]Petunjuk: Mulai dari peristiwa pemicu dendam Arya Penangsang hingga penobatan penguasa Jepara.[/i]"
		)
		_render_cards(false)


func _render_cards(show_verified: bool = false) -> void:
	for c in _list_box.get_children():
		_list_box.remove_child(c)
		c.queue_free()

	for i in range(_current_order.size()):
		var ev: Dictionary = _current_order[i]
		var is_right_slot := int(ev.get("order", -1)) == i + 1
		var accent := AssetLoader.COLOR_GOLD_DARK
		if show_verified:
			accent = AssetLoader.COLOR_SUCCESS
		elif _last_checked:
			accent = AssetLoader.COLOR_SUCCESS if is_right_slot else AssetLoader.COLOR_TERRACOTTA

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(10, accent))
		_list_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		# Segel angka Romawi (I..V)
		var seal := PanelContainer.new()
		seal.custom_minimum_size = Vector2(42, 42)
		seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var seal_bg := AssetLoader.COLOR_SUCCESS if (show_verified or (_last_checked and is_right_slot)) else AssetLoader.COLOR_JADE_DARK
		seal.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(seal_bg, AssetLoader.COLOR_GOLD_MUTED, 4, 1, 4))
		row.add_child(seal)

		var num_lbl := Label.new()
		num_lbl.text = ROMAN_NUMERALS[i] if i < ROMAN_NUMERALS.size() else str(i + 1)
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.add_theme_font_override("font", AssetLoader.get_font_display(true))
		num_lbl.add_theme_font_size_override("font_size", 16)
		num_lbl.add_theme_color_override("font_color", Color("#F5DFAA"))
		seal.add_child(num_lbl)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 8)
		info.add_child(head)

		var t := Label.new()
		t.text = str(ev.get("title", ""))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_theme_font_override("font", AssetLoader.get_font_display(true))
		t.add_theme_font_size_override("font_size", 15)
		t.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(t)

		var tag := str(ev.get("source_tag", "FAKTA")).to_upper()
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))
		head.add_child(badge)
		var bl := Label.new()
		bl.text = tag
		bl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		bl.add_theme_font_size_override("font_size", 10)
		bl.add_theme_color_override("font_color", Color("#F8F1E3"))
		badge.add_child(bl)

		var desc := Label.new()
		desc.text = str(ev.get("description", ""))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
		info.add_child(desc)

		if not _solved:
			var btns := VBoxContainer.new()
			btns.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			btns.add_theme_constant_override("separation", 4)
			row.add_child(btns)

			var up_btn := Button.new()
			up_btn.text = "▲"
			up_btn.custom_minimum_size = Vector2(38, 26)
			up_btn.disabled = (i == 0)
			up_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
			up_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
			up_btn.pressed.connect(_move_item.bind(i, -1))
			btns.add_child(up_btn)

			var down_btn := Button.new()
			down_btn.text = "▼"
			down_btn.custom_minimum_size = Vector2(38, 26)
			down_btn.disabled = (i == _current_order.size() - 1)
			down_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
			down_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
			down_btn.pressed.connect(_move_item.bind(i, 1))
			btns.add_child(down_btn)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.07, 0.06, 0.78)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 68)
	margin.add_theme_constant_override("margin_right", 68)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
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
	vbox.add_theme_constant_override("separation", 10)
	sheet.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = str(_data.get("title", "Tantangan 1A: Kronologi Konflik Demak"))
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Tutup ✕"
	close_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	close_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		# Jika urutan sudah benar, menutup panel tetap dihitung sebagai tantangan selesai
		if _solved:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	header.add_child(close_btn)

	var inst := Label.new()
	inst.text = str(_data.get("instruction", ""))
	inst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inst.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	inst.add_theme_font_size_override("font_size", 14)
	inst.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
	vbox.add_child(inst)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0, 1)
	rule.color = AssetLoader.COLOR_PARCHMENT_RULE
	vbox.add_child(rule)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 7)
	scroll.add_child(_list_box)

	_feedback_label = RichTextLabel.new()
	_feedback_label.bbcode_enabled = true
	_feedback_label.custom_minimum_size = Vector2(0, 58)
	_feedback_label.add_theme_font_size_override("normal_font_size", 14)
	_feedback_label.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	_feedback_label.text = "[color=#614937][i]Susun kelima lembaran kronik dari awal (I) hingga akhir (V) menggunakan tombol ▲ / ▼, lalu tekan Periksa Urutan.[/i][/color]"
	vbox.add_child(_feedback_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	_check_btn = Button.new()
	_check_btn.text = "Periksa Urutan ✓"
	_check_btn.custom_minimum_size = Vector2(200, 42)
	_check_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	_check_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	_check_btn.pressed.connect(_on_check_pressed)
	footer.add_child(_check_btn)

	_finish_btn = Button.new()
	_finish_btn.text = "Lanjutkan Petualangan ▶"
	_finish_btn.custom_minimum_size = Vector2(240, 42)
	_finish_btn.visible = false
	_finish_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_finish_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		challenge_completed.emit(true)
	)
	footer.add_child(_finish_btn)
