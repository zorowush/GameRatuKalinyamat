extends Node
## Menampilkan dialog naratif dari Data/Dialogues/*.json bergaya manuskrip Nusantara
## terinspirasi Uncharted Waters II & A Space for the Unbound (posisi bawah ramping,
## tag nama terpisah, tinta sepia di atas lontar krem, dan sitasi sumber ringkas).

signal dialogue_started(dialogue_id: String)
signal dialogue_finished(dialogue_id: String, chosen_flags: Array)

const TYPEWRITER_CPS := 64.0

var _layer: CanvasLayer
var _root: Control
var _backdrop: ColorRect
var _dock_holder: Control
var _panel: PanelContainer
var _nameplate_panel: PanelContainer
var _portrait_rect: TextureRect
var _speaker_label: Label
var _role_label: Label
var _tag_panel: PanelContainer
var _tag_label: Label
var _ref_label: Label
var _body_label: RichTextLabel
var _choices_box: VBoxContainer
var _next_button: Button
var _progress_label: Label
var _caret_label: Label

var _is_active: bool = false
var _current_dialogue_id: String = ""
var _lines: Array = []
var _current_index: int = 0
var _chosen_flags: Array = []
var _is_revealing: bool = false
var _visible_chars: float = 0.0
var _target_char_count: int = 0
var _caret_time: float = 0.0
var _slide_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlay_ui()


func _process(delta: float) -> void:
	if not _is_active or get_tree().paused:
		return

	if _is_revealing and _body_label != null:
		_visible_chars += delta * TYPEWRITER_CPS
		if int(_visible_chars) >= _target_char_count:
			_finish_typewriter()
		else:
			_body_label.visible_characters = int(_visible_chars)

	if _caret_label != null and _caret_label.visible:
		_caret_time += delta * 4.2
		_caret_label.modulate.a = 0.35 + 0.65 * absf(sin(_caret_time))


func is_dialogue_active() -> bool:
	return _is_active


func start_dialogue_from_file(json_path: String, dialogue_id: String) -> bool:
	var data: Variant = AssetLoader.load_json_file(json_path)
	if not (data is Dictionary):
		return false
	var dialogues: Variant = data.get("dialogues", {})
	if not (dialogues is Dictionary) or not dialogues.has(dialogue_id):
		push_warning("[DialogueManager] Dialogue ID '%s' tidak ditemukan di %s" % [dialogue_id, json_path])
		return false
	var entry: Variant = dialogues[dialogue_id]
	if not (entry is Dictionary):
		return false
	var lines: Variant = entry.get("lines", [])
	if not (lines is Array) or lines.is_empty():
		return false
	return start_dialogue_lines(dialogue_id, lines)


func start_dialogue_lines(dialogue_id: String, lines: Array) -> bool:
	if lines.is_empty():
		return false
	if _is_active:
		close_dialogue(false)
	_current_dialogue_id = dialogue_id
	_lines = lines
	_current_index = 0
	_chosen_flags.clear()
	_is_active = true
	_root.visible = true
	AudioManager.set_ducking("dialogue", true)
	_play_open_animation()
	dialogue_started.emit(dialogue_id)
	_show_current_line()
	return true


func close_dialogue(emit_finished: bool = true) -> void:
	if not _is_active:
		return
	var finished_id := _current_dialogue_id
	var flags_copy := _chosen_flags.duplicate()
	_is_active = false
	_is_revealing = false
	_root.visible = false
	AudioManager.set_ducking("dialogue", false)
	_lines = []
	_current_dialogue_id = ""
	if emit_finished:
		dialogue_finished.emit(finished_id, flags_copy)


func _play_open_animation() -> void:
	if DisplayServer.get_name() == "headless" or _dock_holder == null:
		return
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	_dock_holder.modulate.a = 0.0
	_dock_holder.offset_top = 18.0
	_dock_holder.offset_bottom = 18.0
	_slide_tween = create_tween().set_parallel(true)
	_slide_tween.tween_property(_dock_holder, "modulate:a", 1.0, 0.18)
	_slide_tween.tween_property(_dock_holder, "offset_top", 0.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_dock_holder, "offset_bottom", 0.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _begin_typewriter(raw_text: String) -> void:
	_body_label.text = raw_text
	_target_char_count = _body_label.get_parsed_text().length()
	if DisplayServer.get_name() == "headless" or _target_char_count <= 0:
		_finish_typewriter()
	else:
		_visible_chars = 0.0
		_body_label.visible_characters = 0
		_is_revealing = true
		if _caret_label != null:
			_caret_label.visible = false


func _finish_typewriter() -> void:
	_is_revealing = false
	if _body_label != null:
		_body_label.visible_characters = -1
	if _caret_label != null:
		_caret_label.visible = _next_button != null and _next_button.visible
	# Setelah teks tampil penuh, fokus ke pilihan pertama agar bisa dipilih dengan keyboard
	if _choices_box != null and _choices_box.visible and DisplayServer.get_name() != "headless":
		for child in _choices_box.get_children():
			if child is Button and not child.is_queued_for_deletion():
				(child as Button).call_deferred("grab_focus")
				break


func _show_current_line() -> void:
	if _current_index >= _lines.size():
		close_dialogue()
		return

	var line: Dictionary = _lines[_current_index]
	var speaker := str(line.get("speaker", "Narator"))
	var role := str(line.get("role", ""))
	var text := str(line.get("text", ""))
	var source_tag := str(line.get("source_tag", "FIKSI GAME")).to_upper()
	var reference := str(line.get("reference", ""))
	var portrait_path := str(line.get("portrait", ""))

	_speaker_label.text = speaker
	_role_label.text = ("(%s)" % role) if not role.is_empty() else ""
	_role_label.visible = not role.is_empty()

	_tag_label.text = source_tag
	_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(source_tag))

	_ref_label.text = ""
	_ref_label.visible = false

	_progress_label.text = "Hlm. %d / %d" % [_current_index + 1, _lines.size()]

	var motif := "crown" if speaker.to_lower().contains("ratu") or speaker.to_lower().contains("retna") else "crest"
	var portrait_bg := AssetLoader.COLOR_TERRACOTTA if motif == "crown" else AssetLoader.COLOR_SEA_TEAL
	_portrait_rect.texture = AssetLoader.load_texture_or_placeholder(
		portrait_path, Vector2i(120, 120), portrait_bg, AssetLoader.COLOR_GOLD, motif
	)

	for child in _choices_box.get_children():
		_choices_box.remove_child(child)
		child.queue_free()

	var choices: Variant = line.get("choices", [])
	if choices is Array and not choices.is_empty():
		_choices_box.visible = true
		_next_button.visible = false
		var choice_focus_sb := AssetLoader.create_focus_ring_style(AssetLoader.COLOR_GOLD, 6, 2)
		for c in choices:
			if c is Dictionary:
				var btn := Button.new()
				btn.text = str(c.get("text", "Lanjut"))
				btn.icon = AssetLoader.get_ui_icon("arrow_right", AssetLoader.COLOR_GOLD)
				btn.expand_icon = false
				btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
				btn.add_theme_font_size_override("font_size", 14)
				btn.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
				btn.add_theme_color_override("font_focus_color", AssetLoader.COLOR_INK)
				btn.add_theme_color_override("font_hover_color", AssetLoader.COLOR_CREAM)
				btn.add_theme_color_override("font_pressed_color", AssetLoader.COLOR_CREAM)
				btn.add_theme_color_override("font_hover_pressed_color", AssetLoader.COLOR_CREAM)
				btn.add_theme_stylebox_override("normal", AssetLoader.create_parchment_card_style(6, AssetLoader.COLOR_TERRACOTTA))
				btn.add_theme_stylebox_override("focus", choice_focus_sb)
				btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
				btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD))
				btn.add_theme_stylebox_override("hover_pressed", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
				var flag := str(c.get("flag", ""))
				var reply := str(c.get("reply", ""))
				btn.pressed.connect(_on_choice_selected.bind(flag, reply))
				_choices_box.add_child(btn)
	else:
		_choices_box.visible = false
		_next_button.visible = true
		_set_next_button_state(_current_index == _lines.size() - 1)

	_begin_typewriter(text)


func _set_next_button_state(is_final: bool) -> void:
	if _next_button == null:
		return
	_next_button.text = "Selesai" if is_final else "Lanjut"
	_next_button.icon = AssetLoader.get_ui_icon("check", Color("#7CF2A9")) if is_final else AssetLoader.get_ui_icon("play", Color("#F9DF8C"))
	_next_button.expand_icon = false


func _on_choice_selected(flag: String, reply: String) -> void:
	AudioManager.play_sfx("click")
	if not flag.is_empty():
		_chosen_flags.append(flag)
	if not reply.is_empty():
		for child in _choices_box.get_children():
			_choices_box.remove_child(child)
			child.queue_free()
		_choices_box.visible = false
		_next_button.visible = true
		_set_next_button_state(_current_index == _lines.size() - 1)
		_begin_typewriter(reply)
	else:
		_advance_line()


func _on_next_pressed() -> void:
	AudioManager.play_sfx("click")
	if _is_revealing:
		_finish_typewriter()
		return
	_advance_line()


func _advance_line() -> void:
	_current_index += 1
	_show_current_line()


func _on_panel_gui_input(event: InputEvent) -> void:
	if not _is_active or get_tree().paused:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _is_revealing:
			_finish_typewriter()
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_active or get_tree().paused:
		return
	if event.is_action_pressed("confirm") or event.is_action_pressed("interact"):
		if _is_revealing:
			_finish_typewriter()
			get_viewport().set_input_as_handled()
		elif _next_button.visible:
			_on_next_pressed()
			get_viewport().set_input_as_handled()
		elif _choices_box.visible:
			# Pilih opsi yang sedang difokuskan (atau opsi pertama) dengan Enter / E
			var focused: Control = _root.get_viewport().gui_get_focus_owner()
			var target_btn: Button = null
			if focused is Button and _choices_box.is_ancestor_of(focused):
				target_btn = focused as Button
			else:
				for child in _choices_box.get_children():
					if child is Button and not child.is_queued_for_deletion():
						target_btn = child as Button
						break
			if target_btn != null:
				target_btn.pressed.emit()
				get_viewport().set_input_as_handled()


func _build_overlay_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "DialogueLayer"
	_layer.layer = 60
	add_child(_layer)

	_root = Control.new()
	_root.name = "DialogueRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = AssetLoader.build_theme()
	_root.visible = false
	_layer.add_child(_root)

	# Latar redup ringan saja agar adegan & tokoh di tengah layar tetap terlihat
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.06, 0.08, 0.07, 0.28)
	_root.add_child(_backdrop)

	# Wadah berjangkar bawah agar bisa animasi slide-up mulus
	_dock_holder = Control.new()
	_dock_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dock_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dock_holder)

	# Baris Tab Atas: Nameplate terpisah di kiri + Stempel Sumber & Halaman di kanan
	var top_tabs := HBoxContainer.new()
	top_tabs.anchor_left = 0.08
	top_tabs.anchor_right = 0.92
	top_tabs.anchor_top = 0.635
	top_tabs.anchor_bottom = 0.698
	top_tabs.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_tabs.add_theme_constant_override("separation", 10)
	top_tabs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_holder.add_child(top_tabs)

	_nameplate_panel = PanelContainer.new()
	var tab_style := StyleBoxFlat.new()
	tab_style.bg_color = AssetLoader.COLOR_JADE_DARK
	tab_style.border_color = AssetLoader.COLOR_GOLD_MUTED
	tab_style.border_width_left = 2
	tab_style.border_width_top = 2
	tab_style.border_width_right = 2
	tab_style.border_width_bottom = 0
	tab_style.corner_radius_top_left = 6
	tab_style.corner_radius_top_right = 6
	tab_style.content_margin_left = 18
	tab_style.content_margin_right = 18
	tab_style.content_margin_top = 6
	tab_style.content_margin_bottom = 6
	_nameplate_panel.add_theme_stylebox_override("panel", tab_style)
	top_tabs.add_child(_nameplate_panel)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	_nameplate_panel.add_child(name_row)

	_speaker_label = Label.new()
	_speaker_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_speaker_label.add_theme_font_size_override("font_size", 18)
	_speaker_label.add_theme_color_override("font_color", Color("#F5DFAA"))
	name_row.add_child(_speaker_label)

	_role_label = Label.new()
	_role_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	_role_label.add_theme_font_size_override("font_size", 13)
	_role_label.add_theme_color_override("font_color", Color("#D2C19E"))
	name_row.add_child(_role_label)

	var tab_spacer := Control.new()
	tab_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_tabs.add_child(tab_spacer)

	var meta_pill := PanelContainer.new()
	var meta_style := tab_style.duplicate() as StyleBoxFlat
	meta_style.content_margin_left = 12
	meta_style.content_margin_right = 12
	meta_pill.add_theme_stylebox_override("panel", meta_style)
	top_tabs.add_child(meta_pill)

	var meta_row := HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 10)
	meta_pill.add_child(meta_row)

	_progress_label = Label.new()
	_progress_label.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.add_theme_color_override("font_color", Color("#D2C19E"))
	meta_row.add_child(_progress_label)

	_tag_panel = PanelContainer.new()
	meta_row.add_child(_tag_panel)

	_tag_label = Label.new()
	_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_tag_label.add_theme_font_size_override("font_size", 11)
	_tag_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_tag_panel.add_child(_tag_label)

	# Bingkai luar kayu jati gelap membalut lembar perkamen dialog
	var bezel := PanelContainer.new()
	bezel.anchor_left = 0.08
	bezel.anchor_right = 0.92
	bezel.anchor_top = 0.692
	bezel.anchor_bottom = 0.96
	bezel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 5, 2, 5))
	_dock_holder.add_child(bezel)

	# Lembaran Kertas Lontar / Perkamen (isi utama dialog)
	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(12, 3))
	_panel.gui_input.connect(_on_panel_gui_input)
	bezel.add_child(_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	_panel.add_child(hbox)

	# Bingkai Potret Tokoh ala lukisan miniatur berlis perunggu
	var portrait_wrap := PanelContainer.new()
	portrait_wrap.custom_minimum_size = Vector2(114, 114)
	portrait_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var p_style := StyleBoxFlat.new()
	p_style.bg_color = AssetLoader.COLOR_JADE_DARK
	p_style.border_color = AssetLoader.COLOR_GOLD_DARK
	p_style.set_border_width_all(3)
	p_style.set_corner_radius_all(4)
	p_style.content_margin_left = 4
	p_style.content_margin_right = 4
	p_style.content_margin_top = 4
	p_style.content_margin_bottom = 4
	portrait_wrap.add_theme_stylebox_override("panel", p_style)
	hbox.add_child(portrait_wrap)

	_portrait_rect = TextureRect.new()
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.custom_minimum_size = Vector2(102, 102)
	portrait_wrap.add_child(_portrait_rect)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	hbox.add_child(vbox)

	# Teks narasi utama: Serif literer Lora warna tinta sepia gelap di atas lontar
	_body_label = RichTextLabel.new()
	_body_label.bbcode_enabled = true
	_body_label.fit_content = false
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.add_theme_font_override("normal_font", AssetLoader.get_font_serif(false, false))
	_body_label.add_theme_font_override("bold_font", AssetLoader.get_font_serif(true, false))
	_body_label.add_theme_font_override("italics_font", AssetLoader.get_font_serif(false, true))
	_body_label.add_theme_font_size_override("normal_font_size", 18)
	_body_label.add_theme_font_size_override("bold_font_size", 18)
	_body_label.add_theme_font_size_override("italics_font_size", 18)
	_body_label.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	_body_label.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(_body_label)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 4)
	_choices_box.visible = false
	vbox.add_child(_choices_box)

	# Garis tipis sepia pemisah catatan sumber (marginalia)
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0, 1)
	rule.color = AssetLoader.COLOR_PARCHMENT_RULE
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(rule)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	_ref_label = Label.new()
	_ref_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	_ref_label.add_theme_font_size_override("font_size", 12)
	_ref_label.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
	_ref_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ref_label.clip_text = true
	_ref_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	footer.add_child(_ref_label)

	_caret_label = Label.new()
	_caret_label.text = "▼"
	_caret_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_caret_label.add_theme_font_size_override("font_size", 14)
	_caret_label.add_theme_color_override("font_color", AssetLoader.COLOR_TERRACOTTA)
	_caret_label.visible = false
	footer.add_child(_caret_label)

	_next_button = Button.new()
	_set_next_button_state(false)
	_next_button.custom_minimum_size = Vector2(142, 36)
	_next_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_next_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_next_button.add_theme_font_size_override("font_size", 14)
	_next_button.add_theme_color_override("font_color", Color("#F8E7BF"))
	_next_button.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	_next_button.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	_next_button.add_theme_stylebox_override("pressed", AssetLoader.create_wood_button_style(false, true))
	_next_button.pressed.connect(_on_next_pressed)
	footer.add_child(_next_button)
