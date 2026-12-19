extends Control
## Tantangan 3B: Galeri Warisan Museum (Masjid Mantingan 1559, Seni Ukir, Benteng Kalinyamat)
## dilanjutkan Evaluasi Akhir 10 Soal di atas lembaran manuskrip lontar (Lencana >= 70%).

signal challenge_completed(success: bool)
signal challenge_closed()

const DATA_PATH := "res://Data/Historical_Data/level3_heritage_quiz.json"
const HERITAGE_GALLERY := [
	[
		{"path": "res://Assets/Heritage/heritage_masjid_mantingan_1559.jpg", "label": "Rekonstruksi Masjid (1559)"},
		{"path": "res://Assets/Heritage/heritage_masjid_mantingan_foto.jpg", "label": "Foto Masjid Mantingan Kini"},
		{"path": "res://Assets/Heritage/heritage_masjid_mantingan_dinding.jpg", "label": "Dinding Panel Relief Asli"},
	],
	[
		{"path": "res://Assets/Heritage/heritage_ukir_jepara.jpg", "label": "Foto Seni Ukir Kayu Jepara"},
		{"path": "res://Assets/Heritage/heritage_relief_mantingan.jpg", "label": "Relief Teratai Batu Putih"},
	],
	[
		{"path": "res://Assets/Heritage/heritage_benteng_kalinyamat.jpg", "label": "Rekonstruksi Benteng Kalinyamat"},
	],
]

var _data: Dictionary = {}
var _questions: Array = []
var _q_idx: int = 0
var _correct_count: int = 0
var _answered_current: bool = false
var _quiz_finished: bool = false

var _gallery_panel: VBoxContainer
var _quiz_panel: VBoxContainer
var _q_progress_label: Label
var _q_tag_panel: PanelContainer
var _q_tag_label: Label
var _q_text_label: Label
var _q_options_box: VBoxContainer
var _q_feedback_label: RichTextLabel
var _q_next_btn: Button


func _ready() -> void:
	theme = AssetLoader.build_theme()
	var loaded: Variant = AssetLoader.load_json_file(DATA_PATH)
	_data = loaded if loaded is Dictionary else {}
	var raw_q: Variant = _data.get("questions", [])
	_questions = raw_q if raw_q is Array else []
	_build_ui()


func _start_quiz() -> void:
	AudioManager.play_sfx("click")
	_q_idx = 0
	_correct_count = 0
	_quiz_finished = false
	_gallery_panel.visible = false
	_quiz_panel.visible = true
	_show_question()


func _show_question() -> void:
	if _q_idx >= _questions.size():
		_finish_quiz()
		return

	_answered_current = false
	var q: Dictionary = _questions[_q_idx]
	_q_progress_label.text = "SOAL EVALUASI %d / %d   •   BENAR: %d" % [_q_idx + 1, _questions.size(), _correct_count]
	_q_text_label.text = str(q.get("question", ""))

	var tag := str(q.get("source_tag", "FAKTA")).to_upper()
	_q_tag_label.text = tag
	_q_tag_panel.visible = true
	_q_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))

	for c in _q_options_box.get_children():
		_q_options_box.remove_child(c)
		c.queue_free()

	var opt_focus_sb := AssetLoader.create_parchment_card_style(11, AssetLoader.COLOR_GOLD)
	opt_focus_sb.bg_color = Color("#F5E7C8")
	opt_focus_sb.border_width_left = 5
	opt_focus_sb.border_width_right = 2
	opt_focus_sb.border_width_top = 2
	opt_focus_sb.border_width_bottom = 2

	var options: Array = q.get("options", [])
	for i in range(options.size()):
		var btn := Button.new()
		btn.text = "%s. %s" % [char(65 + i), str(options[i])]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		btn.add_theme_color_override("font_focus_color", AssetLoader.COLOR_INK)
		btn.add_theme_color_override("font_hover_color", Color("#F8F1E3"))
		btn.add_theme_color_override("font_pressed_color", Color("#F8F1E3"))
		btn.add_theme_stylebox_override("normal", AssetLoader.create_parchment_card_style(11, AssetLoader.COLOR_GOLD_DARK))
		btn.add_theme_stylebox_override("focus", opt_focus_sb)
		btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
		btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD))
		btn.pressed.connect(_on_answer_pressed.bind(i))
		_q_options_box.add_child(btn)

	_q_feedback_label.text = "[color=#614937][i]Pilih jawaban A, B, C, atau D yang paling tepat berdasarkan arsip & pengalaman bermain.[/i][/color]"
	_q_next_btn.visible = false


func _on_answer_pressed(opt_idx: int) -> void:
	if _answered_current or _q_idx >= _questions.size():
		return
	_answered_current = true

	var q: Dictionary = _questions[_q_idx]
	var correct_idx := int(q.get("correct_index", 0))
	var step_id := "l3_quiz_" + str(q.get("id", str(_q_idx)))
	var explanation := str(q.get("explanation", ""))
	var reference := str(q.get("reference", ""))

	var buttons := _q_options_box.get_children()
	for i in range(buttons.size()):
		if buttons[i] is Button:
			var b: Button = buttons[i]
			b.disabled = true
			if i == correct_idx:
				b.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
				b.add_theme_color_override("font_disabled_color", Color("#F8F1E3"))
			elif i == opt_idx:
				b.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(AssetLoader.COLOR_ERROR, AssetLoader.COLOR_CREAM))
				b.add_theme_color_override("font_disabled_color", Color("#F8F1E3"))
			else:
				b.add_theme_stylebox_override("disabled", AssetLoader.create_panel_style(Color("#EAE0CC"), Color("#B8A586"), 4, 1, 11))
				b.add_theme_color_override("font_disabled_color", Color("#4F3B2B"))

	if opt_idx == correct_idx:
		_correct_count += 1
		var gained := GameManager.add_challenge_score(step_id, true)
		AudioManager.play_sfx("correct")
		var pts_note := "+%d Poin" % gained if gained > 0 else "Skor sudah tercatat"
		_q_feedback_label.text = "[color=#1B6A42][b]✓ BENAR (%s)![/b][/color] %s [color=#614937][i](Sumber: %s)[/i][/color]" % [pts_note, explanation, reference]
	else:
		GameManager.add_challenge_score(step_id, false)
		AudioManager.play_sfx("wrong")
		_q_feedback_label.text = "[color=#9E2F24][b]✕ Belum Tepat (0 Poin).[/b][/color] %s [color=#614937][i](Sumber: %s)[/i][/color]" % [explanation, reference]

	_q_next_btn.visible = true
	_q_next_btn.text = "Lihat Hasil Evaluasi ▶" if _q_idx == _questions.size() - 1 else "Soal Berikutnya ▶"


func _on_next_question() -> void:
	AudioManager.play_sfx("click")
	_q_idx += 1
	_show_question()


func _finish_quiz() -> void:
	_quiz_finished = true
	var result := GameManager.record_quiz_result(_correct_count, _questions.size())
	var pct: float = float(result["percentage"])
	var passed: bool = bool(result["passed"])

	for c in _q_options_box.get_children():
		_q_options_box.remove_child(c)
		c.queue_free()

	_q_tag_panel.visible = false
	_q_progress_label.text = "HASIL EVALUASI AKHIR SEJARAH"
	_q_text_label.text = "Skor Evaluasi Anda: %d / %d (%.0f%%)" % [_correct_count, _questions.size(), pct]

	if passed:
		AudioManager.play_sfx("badge")
		_q_feedback_label.text = (
			"[color=#1B6A42][b]★ SELAMAT! Anda Lulus Evaluasi (≥ 70%) dan meraih Lencana 'De Kranige Dame'![/b][/color]\n"
			+ "Anda telah memahami kisah, strategi, dan warisan Ratu Kalinyamat secara kritis dan objektif."
		)
	else:
		_q_feedback_label.text = (
			"[color=#8C5B12][b]Evaluasi selesai dengan skor %.0f%%.[/b][/color] " % pct
			+ "Untuk meraih Lencana [b]De Kranige Dame[/b] diperlukan skor minimal 70%. Anda dapat langsung melanjutkan ke Epilog atau mengulang evaluasi!"
		)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	_q_options_box.add_child(btn_row)

	var retry_btn := Button.new()
	retry_btn.text = "Ulangi Evaluasi 10 Soal ↻"
	retry_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD_MUTED))
	retry_btn.pressed.connect(_start_quiz)
	btn_row.add_child(retry_btn)

	var done_btn := Button.new()
	done_btn.text = "Selesai & Menuju Monumen Epilog ▶"
	done_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	done_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		challenge_completed.emit(true)
	)
	btn_row.add_child(done_btn)

	_q_next_btn.visible = false


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.07, 0.06, 0.82)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var desk := PanelContainer.new()
	desk.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 10))
	margin.add_child(desk)

	var sheet := PanelContainer.new()
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(20, 3))
	desk.add_child(sheet)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	sheet.add_child(root_v)

	var header := HBoxContainer.new()
	root_v.add_child(header)

	var title := Label.new()
	title.text = "Tantangan 3B: Galeri Warisan & Evaluasi Akhir (10 Soal)"
	title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Tutup ✕"
	close_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	close_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		# Evaluasi sudah selesai dikerjakan: menutup panel tetap dihitung selesai
		if _quiz_finished:
			challenge_completed.emit(true)
		else:
			challenge_closed.emit()
	)
	header.add_child(close_btn)

	# === FASE 1: GALERI WARISAN (PLAKAT MUSEUM) ===
	_gallery_panel = VBoxContainer.new()
	_gallery_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gallery_panel.add_theme_constant_override("separation", 12)
	root_v.add_child(_gallery_panel)

	var g_sub := Label.new()
	g_sub.text = "Tinjau 3 peninggalan bersejarah Ratu Kalinyamat di Jepara sebelum mengerjakan Evaluasi Akhir 10 Soal:"
	g_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g_sub.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	g_sub.add_theme_font_size_override("font_size", 14)
	g_sub.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
	_gallery_panel.add_child(g_sub)

	var g_row := HBoxContainer.new()
	g_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	g_row.add_theme_constant_override("separation", 14)
	_gallery_panel.add_child(g_row)

	var items: Array = _data.get("heritage_items", [])
	for idx in range(items.size()):
		var item: Variant = items[idx]
		if item is Dictionary:
			var tag := str(item.get("source_tag", "FAKTA")).to_upper()
			var card := PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.size_flags_vertical = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(14, AssetLoader.get_tag_color(tag)))
			g_row.add_child(card)

			var cv := VBoxContainer.new()
			cv.add_theme_constant_override("separation", 8)
			card.add_child(cv)

			# Foto nyata & rekonstruksi peninggalan sejarah di dalam bingkai museum
			var photos: Array = HERITAGE_GALLERY[idx] if idx < HERITAGE_GALLERY.size() else HERITAGE_GALLERY[0]
			var photo_idx := [0]
			var first_photo: Dictionary = photos[0]

			var art_box := PanelContainer.new()
			art_box.custom_minimum_size = Vector2(0, 162)
			art_box.clip_contents = true
			art_box.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 2))
			cv.add_child(art_box)

			var art_holder := Control.new()
			art_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
			art_holder.clip_contents = true
			art_box.add_child(art_holder)

			var art_tr := TextureRect.new()
			art_tr.name = "HeritagePhoto"
			art_tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			art_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			art_tr.texture = AssetLoader.load_texture_or_placeholder(str(first_photo["path"]), Vector2i(320, 180), AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD, "gate")
			art_holder.add_child(art_tr)

			var cap_pill := PanelContainer.new()
			cap_pill.anchor_left = 0.0
			cap_pill.anchor_right = 1.0
			cap_pill.anchor_top = 1.0
			cap_pill.anchor_bottom = 1.0
			cap_pill.offset_top = -26.0
			cap_pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.06, 0.09, 0.08, 0.84), AssetLoader.COLOR_GOLD_DARK, 0, 0, 4))
			art_holder.add_child(cap_pill)

			var cap_row := HBoxContainer.new()
			cap_row.add_theme_constant_override("separation", 6)
			cap_pill.add_child(cap_row)

			var cap_lbl := Label.new()
			cap_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cap_lbl.text = str(first_photo["label"]) if photos.size() == 1 else "%s (%d/%d)" % [str(first_photo["label"]), 1, photos.size()]
			cap_lbl.clip_text = true
			cap_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			cap_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
			cap_lbl.add_theme_font_size_override("font_size", 11)
			cap_lbl.add_theme_color_override("font_color", Color("#FFF3D4"))
			cap_row.add_child(cap_lbl)

			if photos.size() > 1:
				var cycle_btn := Button.new()
				cycle_btn.text = "Foto Lain ▶"
				cycle_btn.custom_minimum_size = Vector2(82, 20)
				cycle_btn.focus_mode = Control.FOCUS_NONE
				cycle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				cycle_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
				cycle_btn.add_theme_font_size_override("font_size", 10)
				cycle_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED))
				cycle_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_WOOD_HOVER, AssetLoader.COLOR_GOLD))
				cycle_btn.pressed.connect(func():
					AudioManager.play_sfx("click")
					photo_idx[0] = (photo_idx[0] + 1) % photos.size()
					var cur: Dictionary = photos[photo_idx[0]]
					art_tr.texture = AssetLoader.load_texture_or_placeholder(str(cur["path"]), Vector2i(320, 180), AssetLoader.COLOR_JADE_DARK, AssetLoader.COLOR_GOLD, "gate")
					cap_lbl.text = "%s (%d/%d)" % [str(cur["label"]), photo_idx[0] + 1, photos.size()]
				)
				cap_row.add_child(cycle_btn)

			var tb := PanelContainer.new()
			tb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			tb.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))
			cv.add_child(tb)
			var tl := Label.new()
			tl.text = tag
			tl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
			tl.add_theme_font_size_override("font_size", 10)
			tl.add_theme_color_override("font_color", Color("#F8F1E3"))
			tb.add_child(tl)

			var it := Label.new()
			it.text = str(item.get("title", ""))
			it.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			it.add_theme_font_override("font", AssetLoader.get_font_display(true))
			it.add_theme_font_size_override("font_size", 15)
			it.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
			cv.add_child(it)

			var idesc := Label.new()
			idesc.text = str(item.get("description", ""))
			idesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			idesc.size_flags_vertical = Control.SIZE_EXPAND_FILL
			idesc.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
			idesc.add_theme_font_size_override("font_size", 13)
			idesc.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
			cv.add_child(idesc)

			var iref := Label.new()
			iref.text = "Sumber: " + str(item.get("reference", ""))
			iref.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			iref.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
			iref.add_theme_font_size_override("font_size", 11)
			iref.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
			cv.add_child(iref)

	var start_quiz_btn := Button.new()
	start_quiz_btn.text = "Mulai Evaluasi Akhir (10 Soal) ▶"
	start_quiz_btn.custom_minimum_size = Vector2(300, 44)
	start_quiz_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	start_quiz_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	start_quiz_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	start_quiz_btn.pressed.connect(_start_quiz)
	_gallery_panel.add_child(start_quiz_btn)

	# === FASE 2: EVALUASI 10 SOAL ===
	_quiz_panel = VBoxContainer.new()
	_quiz_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quiz_panel.add_theme_constant_override("separation", 10)
	_quiz_panel.visible = false
	root_v.add_child(_quiz_panel)

	var qcard := PanelContainer.new()
	qcard.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(16, AssetLoader.COLOR_SEA_TEAL))
	_quiz_panel.add_child(qcard)

	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 8)
	qcard.add_child(qv)

	var qh := HBoxContainer.new()
	qv.add_child(qh)

	_q_progress_label = Label.new()
	_q_progress_label.add_theme_font_override("font", AssetLoader.get_font_display(false))
	_q_progress_label.add_theme_font_size_override("font_size", 12)
	_q_progress_label.add_theme_color_override("font_color", AssetLoader.COLOR_GOLD_DARK)
	_q_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	qh.add_child(_q_progress_label)

	_q_tag_panel = PanelContainer.new()
	qh.add_child(_q_tag_panel)
	_q_tag_label = Label.new()
	_q_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_q_tag_label.add_theme_font_size_override("font_size", 11)
	_q_tag_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_q_tag_panel.add_child(_q_tag_label)

	_q_text_label = Label.new()
	_q_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_q_text_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_q_text_label.add_theme_font_size_override("font_size", 18)
	_q_text_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	qv.add_child(_q_text_label)

	_q_options_box = VBoxContainer.new()
	_q_options_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_q_options_box.add_theme_constant_override("separation", 8)
	_quiz_panel.add_child(_q_options_box)

	_q_feedback_label = RichTextLabel.new()
	_q_feedback_label.bbcode_enabled = true
	_q_feedback_label.custom_minimum_size = Vector2(0, 68)
	_q_feedback_label.add_theme_font_size_override("normal_font_size", 14)
	_q_feedback_label.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	_quiz_panel.add_child(_q_feedback_label)

	var qf := HBoxContainer.new()
	qf.alignment = BoxContainer.ALIGNMENT_END
	_quiz_panel.add_child(qf)

	_q_next_btn = Button.new()
	_q_next_btn.text = "Soal Berikutnya ▶"
	_q_next_btn.custom_minimum_size = Vector2(230, 40)
	_q_next_btn.visible = false
	_q_next_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, AssetLoader.COLOR_GOLD))
	_q_next_btn.pressed.connect(_on_next_question)
	qf.add_child(_q_next_btn)
