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
var _selected_swap_index: int = -1


class DraggableChronoCard extends PanelContainer:
	var card_index: int = 0
	var owner_puzzle: Control = null
	var can_drag: bool = true
	var drag_title: String = ""
	var roman_label: String = ""
	var _drop_hover: bool = false

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT or what == NOTIFICATION_DRAG_END:
			if _drop_hover:
				_drop_hover = false
				queue_redraw()

	func _draw() -> void:
		if _drop_hover:
			draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), AssetLoader.COLOR_GOLD, false, 3.0)

	func _get_drag_data(_at_position: Vector2) -> Variant:
		if not can_drag:
			return null
		var preview := PanelContainer.new()
		preview.custom_minimum_size = Vector2(460, 48)
		preview.modulate = Color(1.0, 0.98, 0.92, 0.92)
		var sb := AssetLoader.create_parchment_card_style(8, AssetLoader.COLOR_GOLD)
		sb.bg_color = Color("#F5E7C8")
		preview.add_theme_stylebox_override("panel", sb)
		var lbl := Label.new()
		lbl.text = "%s  |  %s" % [roman_label, drag_title]
		lbl.add_theme_font_override("font", AssetLoader.get_font_display(true))
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		preview.add_child(lbl)
		set_drag_preview(preview)
		return {"type": "chrono_card", "from_index": card_index}

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		var ok: bool = (
			can_drag
			and data is Dictionary
			and str((data as Dictionary).get("type", "")) == "chrono_card"
			and int((data as Dictionary).get("from_index", -1)) != card_index
		)
		if _drop_hover != ok:
			_drop_hover = ok
			queue_redraw()
		return ok

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		_drop_hover = false
		queue_redraw()
		if owner_puzzle != null and data is Dictionary:
			owner_puzzle.call("reorder_item", int((data as Dictionary).get("from_index", -1)), card_index)

	func _gui_input(event: InputEvent) -> void:
		if not can_drag or owner_puzzle == null:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
				owner_puzzle.call("_on_card_tapped", card_index)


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


func reorder_item(from_idx: int, to_idx: int) -> void:
	if _solved:
		return
	if from_idx < 0 or from_idx >= _current_order.size() or to_idx < 0 or to_idx >= _current_order.size():
		return
	if from_idx == to_idx:
		return
	AudioManager.play_sfx("click")
	_last_checked = false
	_selected_swap_index = -1
	var item: Variant = _current_order[from_idx]
	_current_order.remove_at(from_idx)
	_current_order.insert(to_idx, item)
	_render_cards()


func _on_card_tapped(idx: int) -> void:
	if _solved or idx < 0 or idx >= _current_order.size():
		return
	if _selected_swap_index == -1:
		_selected_swap_index = idx
		AudioManager.play_sfx("click")
		_render_cards()
	elif _selected_swap_index == idx:
		_selected_swap_index = -1
		_render_cards()
	else:
		var from_idx := _selected_swap_index
		_selected_swap_index = -1
		reorder_item(from_idx, idx)


func _move_item(index: int, direction: int) -> void:
	if _solved:
		return
	var target := index + direction
	if target < 0 or target >= _current_order.size():
		return
	reorder_item(index, target)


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
		_selected_swap_index = -1
		var gained := GameManager.add_challenge_score("l1_chronology_solved", true)
		AudioManager.play_sfx("correct")
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_feedback_label.text = "[color=#1B6A42][b]KRONOLOGI TEPAT (%s)![/b][/color] " % pts_note + str(_data.get("success_summary", ""))
		_check_btn.visible = false
		_finish_btn.visible = true
		_render_cards(true)
	else:
		GameManager.add_challenge_score("l1_chronology_solved", false)
		AudioManager.play_sfx("wrong")
		var pos_str := ", ".join(wrong_positions.map(func(n): return ROMAN_NUMERALS[n - 1] if n >= 1 and n <= 5 else str(n)))
		_feedback_label.text = (
			"[color=#9E2F24][b]Urutan belum tepat (0 Poin).[/b][/color] "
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

		var roman: String = str(ROMAN_NUMERALS[i]) if i < ROMAN_NUMERALS.size() else str(i + 1)
		var is_selected_swap := (not _solved and _selected_swap_index == i)
		if is_selected_swap:
			accent = AssetLoader.COLOR_GOLD

		var card := DraggableChronoCard.new()
		card.card_index = i
		card.owner_puzzle = self
		card.can_drag = not _solved
		card.drag_title = str(ev.get("title", ""))
		card.roman_label = roman
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_DRAG if not _solved else Control.CURSOR_ARROW
		var card_style := AssetLoader.create_parchment_card_style(10, accent)
		if is_selected_swap:
			card_style.bg_color = Color("#F9ECC9")
			card_style.border_width_left = 6
			card_style.border_width_right = 2
			card_style.border_width_top = 2
			card_style.border_width_bottom = 2
		card.add_theme_stylebox_override("panel", card_style)
		_list_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)

		# Segel angka Romawi (I..V)
		var seal := PanelContainer.new()
		seal.custom_minimum_size = Vector2(42, 42)
		seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var seal_bg := AssetLoader.COLOR_SUCCESS if (show_verified or (_last_checked and is_right_slot)) else AssetLoader.COLOR_JADE_DARK
		seal.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(seal_bg, AssetLoader.COLOR_GOLD_MUTED, 4, 1, 4))
		row.add_child(seal)

		var num_lbl := Label.new()
		num_lbl.text = roman
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.add_theme_font_override("font", AssetLoader.get_font_display(true))
		num_lbl.add_theme_font_size_override("font_size", 16)
		num_lbl.add_theme_color_override("font_color", Color("#F5DFAA"))
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.add_child(num_lbl)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(info)

		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 8)
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(head)

		var t := Label.new()
		t.text = str(ev.get("title", ""))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_theme_font_override("font", AssetLoader.get_font_display(true))
		t.add_theme_font_size_override("font_size", 15)
		t.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(t)

		var tag := str(ev.get("source_tag", "FAKTA")).to_upper()
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(badge)
		var bl := Label.new()
		bl.text = tag
		bl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		bl.add_theme_font_size_override("font_size", 10)
		bl.add_theme_color_override("font_color", Color("#F8F1E3"))
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(bl)

		var desc := Label.new()
		desc.text = str(ev.get("description", ""))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(desc)

		if not _solved:
			var grip := PanelContainer.new()
			grip.custom_minimum_size = Vector2(78, 36)
			grip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			grip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var grip_bg := Color("#E5D1A4") if is_selected_swap else Color("#EADFCA")
			var grip_bd := AssetLoader.COLOR_GOLD if is_selected_swap else AssetLoader.COLOR_PARCHMENT_BORDER
			grip.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(grip_bg, grip_bd, 6, 1, 6))
			row.add_child(grip)

			var grip_lbl := Label.new()
			grip_lbl.text = "Tukar..." if is_selected_swap else ":: Seret"
			grip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			grip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			grip_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
			grip_lbl.add_theme_font_size_override("font_size", 12)
			grip_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_WOOD_DARK)
			grip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grip.add_child(grip_lbl)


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
	close_btn.text = "Tutup"
	close_btn.icon = AssetLoader.get_ui_icon("close", Color("#FFF7E6"))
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
	_feedback_label.text = "[color=#614937][i]Seret dan lepaskan kartu untuk menyusun urutan dari awal (I) hingga akhir (V) (atau klik 2 kartu untuk menukar), lalu tekan Periksa Urutan.[/i][/color]"
	vbox.add_child(_feedback_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	_check_btn = Button.new()
	_check_btn.text = "Periksa Urutan"
	_check_btn.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9"))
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
