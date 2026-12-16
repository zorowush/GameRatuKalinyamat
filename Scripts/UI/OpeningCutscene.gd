extends Control
## Cutscene Pembukaan (Scene 1 Storyboard): 4 slide sinematik berdata JSON
## yang memperkenalkan Jepara abad ke-16, Retna Kencana, kejayaan Ratu Kalinyamat,
## serta sistem label transparansi sumber (FAKTA / TRADISI / FIKSI GAME).

const CUTSCENE_DATA_PATH := "res://Data/Dialogues/opening_cutscene.json"
const UI_DIR := "res://Assets/UI/MainMenu/"

var _slides: Array = []
var _current_index: int = 0
var _full_text: String = ""
var _visible_chars: float = 0.0
var _is_revealing: bool = false
var _anim_time: float = 0.0
var _finished: bool = false

var _stage_holder: Control
var _animated_nodes: Array[Dictionary] = []
var _era_label: Label
var _heading_label: Label
var _narration_label: Label
var _source_tag_panel: PanelContainer
var _source_tag_label: Label
var _reference_label: Label
var _progress_label: Label
var _prev_btn: Button
var _next_btn: Button


func _ready() -> void:
	theme = AssetLoader.build_theme()
	AudioManager.play_bgm("bgm_cutscene")
	_load_slides()
	_build_ui()
	_show_slide(0)


func _process(delta: float) -> void:
	_anim_time += delta
	for item in _animated_nodes:
		var node: Control = item.get("node")
		if node == null or not is_instance_valid(node):
			continue
		var kind: String = str(item.get("kind", ""))
		var base_pos: Vector2 = item.get("base_pos", Vector2.ZERO)
		if kind == "bob":
			node.position.y = base_pos.y + sin(_anim_time * 1.9) * 5.0
			node.position.x = base_pos.x + cos(_anim_time * 0.7) * 4.0
		elif kind == "float":
			node.position.y = base_pos.y + sin(_anim_time * 1.5) * 4.0
		elif kind == "sway":
			node.rotation = sin(_anim_time * 1.4) * 0.025

	if _is_revealing and _narration_label != null:
		_visible_chars += delta * 68.0
		var target_len := _full_text.length()
		if int(_visible_chars) >= target_len:
			_narration_label.visible_characters = -1
			_is_revealing = false
		else:
			_narration_label.visible_characters = int(_visible_chars)


func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event.is_action_pressed("confirm") or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cancel"):
		_on_skip_pressed()
		get_viewport().set_input_as_handled()


func _load_slides() -> void:
	var data: Variant = AssetLoader.load_json_file(CUTSCENE_DATA_PATH)
	if data is Dictionary and data.get("slides") is Array:
		_slides = data["slides"]
	if _slides.is_empty():
		_slides = [
			{
				"id": "fallback_1",
				"era_label": "JEPARA  |  ABAD KE-16",
				"heading": "Jejak Sang Ratu: Kejayaan Jepara",
				"visual_preset": "maritime_coast",
				"source_tag": "FAKTA",
				"reference": "Chusnul Hayati dkk. (2000), UNDIP (S1)",
				"narration": "Mari menelusuri perjalanan bersejarah Retna Kencana hingga menjadi Ratu Kalinyamat, penguasa maritim Jepara abad ke-16.",
			}
		]


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _make_image(path: String, pos: Vector2, sz: Vector2, flip_h: bool = false, flip_v: bool = false) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture = _load_tex(path)
	tr.position = pos
	tr.size = sz
	tr.flip_h = flip_h
	tr.flip_v = flip_v
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_ui() -> void:
	# Latar Demak Senja penuh
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = _load_tex(UI_DIR + "bg_demak_senja.png")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Vignette lembut agar ilustrasi & teks kontras
	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.08, 0.11, 0.09, 0.42)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	# Panggung ilustrasi dinamis per slide (bagian atas layar)
	_stage_holder = Control.new()
	_stage_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage_holder)

	# 4 Ornamen Ukiran Sudut Jawa
	var corner_tex := _load_tex(UI_DIR + "ukiran_sudut_jawa.png")
	if corner_tex != null:
		var corners := [
			[Vector2(18, 16), false, false],
			[Vector2(1280 - 118, 16), true, false],
			[Vector2(18, 720 - 116), false, true],
			[Vector2(1280 - 118, 720 - 116), true, true],
		]
		for c in corners:
			var tr := TextureRect.new()
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.texture = corner_tex
			tr.position = c[0]
			tr.size = Vector2(100, 100)
			tr.flip_h = c[1]
			tr.flip_v = c[2]
			tr.modulate = Color(1, 1, 1, 0.85)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(tr)

	# Header atas: indikator slide + tombol Lewati Cutscene
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(126, 24)
	top_bar.size = Vector2(1028, 42)
	add_child(top_bar)

	_progress_label = Label.new()
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_label.add_theme_font_size_override("font_size", 15)
	_progress_label.add_theme_color_override("font_color", Color("#E8D39E"))
	top_bar.add_child(_progress_label)

	var skip_btn := Button.new()
	skip_btn.name = "SkipCutsceneButton"
	skip_btn.text = "Lewati Cutscene ⏭"
	skip_btn.custom_minimum_size = Vector2(175, 36)
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(Color(0.14, 0.19, 0.16, 0.88), AssetLoader.COLOR_GOLD))
	skip_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(Color(0.22, 0.28, 0.23, 0.96), Color("#F0CB73")))
	skip_btn.pressed.connect(_on_skip_pressed)
	top_bar.add_child(skip_btn)

	# Panel Narasi Bawah berbingkai emas
	var story_panel := PanelContainer.new()
	story_panel.position = Vector2(120, 412)
	story_panel.size = Vector2(1040, 266)
	story_panel.add_theme_stylebox_override(
		"panel",
		AssetLoader.create_panel_style(Color(0.10, 0.13, 0.11, 0.90), AssetLoader.COLOR_GOLD, 12, 2, 22)
	)
	add_child(story_panel)

	var frame_overlay := TextureRect.new()
	frame_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	frame_overlay.texture = _load_tex(UI_DIR + "frame_emas_transparan.png")
	frame_overlay.position = Vector2(114, 406)
	frame_overlay.size = Vector2(1052, 278)
	frame_overlay.modulate = Color(1, 1, 1, 0.55)
	frame_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame_overlay)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	story_panel.add_child(vbox)

	# Baris Era + Badge Sumber
	var meta_row := HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 12)
	vbox.add_child(meta_row)

	_era_label = Label.new()
	_era_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_era_label.add_theme_font_override("font", AssetLoader.get_font_display(false))
	_era_label.add_theme_font_size_override("font_size", 12)
	_era_label.add_theme_color_override("font_color", Color("#D8B86A"))
	meta_row.add_child(_era_label)

	_source_tag_panel = PanelContainer.new()
	meta_row.add_child(_source_tag_panel)

	_source_tag_label = Label.new()
	_source_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_source_tag_label.add_theme_font_size_override("font_size", 12)
	_source_tag_label.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM)
	_source_tag_panel.add_child(_source_tag_label)

	_heading_label = Label.new()
	_heading_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_heading_label.add_theme_font_size_override("font_size", 23)
	_heading_label.add_theme_color_override("font_color", Color("#F5DFAA"))
	vbox.add_child(_heading_label)

	_narration_label = Label.new()
	_narration_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narration_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_narration_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	_narration_label.add_theme_font_size_override("font_size", 17)
	_narration_label.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM)
	vbox.add_child(_narration_label)

	# Baris bawah: Sitasi + Tombol Navigasi
	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 12)
	vbox.add_child(bottom_row)

	_reference_label = Label.new()
	_reference_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reference_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reference_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	_reference_label.add_theme_font_size_override("font_size", 12)
	_reference_label.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM_DARK)
	bottom_row.add_child(_reference_label)

	_prev_btn = Button.new()
	_prev_btn.text = "◀ Sebelumnya"
	_prev_btn.custom_minimum_size = Vector2(145, 40)
	_prev_btn.focus_mode = Control.FOCUS_NONE
	_prev_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(Color(0.16, 0.21, 0.18, 0.92), AssetLoader.COLOR_GOLD))
	_prev_btn.pressed.connect(_on_prev_pressed)
	bottom_row.add_child(_prev_btn)

	_next_btn = Button.new()
	_next_btn.name = "NextSlideButton"
	_next_btn.text = "Lanjut ▶"
	_next_btn.custom_minimum_size = Vector2(185, 40)
	_next_btn.focus_mode = Control.FOCUS_NONE
	var wood_tex := _load_tex(UI_DIR + "panel_kayu.png")
	if wood_tex != null:
		var wood_style := StyleBoxTexture.new()
		wood_style.texture = wood_tex
		wood_style.texture_margin_left = 18
		wood_style.texture_margin_right = 18
		wood_style.texture_margin_top = 12
		wood_style.texture_margin_bottom = 12
		_next_btn.add_theme_stylebox_override("normal", wood_style)
	_next_btn.pressed.connect(_on_next_pressed)
	bottom_row.add_child(_next_btn)


func _build_stage_visuals(preset: String) -> void:
	for child in _stage_holder.get_children():
		_stage_holder.remove_child(child)
		child.queue_free()
	_animated_nodes.clear()

	match preset:
		"maritime_coast":
			var masjid := _make_image(UI_DIR + "bangunan_masjid_tajug.png", Vector2(885, 130), Vector2(285, 240))
			_stage_holder.add_child(masjid)
			var jong := _make_image(UI_DIR + "kapal_jong_layar_tanja.png", Vector2(95, 118), Vector2(330, 240))
			_stage_holder.add_child(jong)
			_animated_nodes.append({"node": jong, "kind": "bob", "base_pos": jong.position})
			# Logo sudah memuat lambang teratai, jadi tidak perlu lambang terpisah (hindari dobel)
			var logo := _make_image(UI_DIR + "logo_jejak_sang_ratu.png", Vector2(445, 110), Vector2(390, 200))
			_stage_holder.add_child(logo)
			_animated_nodes.append({"node": logo, "kind": "float", "base_pos": logo.position})

		"demak_palace":
			var keraton := _make_image(UI_DIR + "bangunan_keraton.png", Vector2(170, 96), Vector2(400, 300))
			_stage_holder.add_child(keraton)
			var pendopo := _make_image(UI_DIR + "bangunan_pendopo.png", Vector2(730, 154), Vector2(280, 214))
			_stage_holder.add_child(pendopo)
			var retna := _make_image("res://Assets/Characters/portrait_retna_muda.png", Vector2(475, 148), Vector2(150, 150))
			_stage_holder.add_child(retna)
			_animated_nodes.append({"node": retna, "kind": "float", "base_pos": retna.position})
			var sultan := _make_image("res://Assets/Characters/portrait_sultan_trenggana.png", Vector2(655, 148), Vector2(150, 150))
			_stage_holder.add_child(sultan)
			var panji := _make_image(UI_DIR + "bendera_panji_teratai.png", Vector2(1015, 110), Vector2(130, 230))
			panji.pivot_offset = Vector2(65, 220)
			_stage_holder.add_child(panji)
			_animated_nodes.append({"node": panji, "kind": "sway", "base_pos": panji.position})

		"armada_glory":
			var dermaga := _make_image(UI_DIR + "dekorasi_dermaga_kayu.png", Vector2(150, 170), Vector2(360, 228))
			_stage_holder.add_child(dermaga)
			var jong := _make_image(UI_DIR + "kapal_jong_layar_tanja.png", Vector2(730, 96), Vector2(410, 288))
			_stage_holder.add_child(jong)
			_animated_nodes.append({"node": jong, "kind": "bob", "base_pos": jong.position})
			var ratu := _make_image("res://Assets/Characters/portrait_ratu.png", Vector2(545, 128), Vector2(180, 180))
			_stage_holder.add_child(ratu)
			_animated_nodes.append({"node": ratu, "kind": "float", "base_pos": ratu.position})
			var panji := _make_image(UI_DIR + "bendera_panji_teratai.png", Vector2(438, 120), Vector2(115, 204))
			panji.pivot_offset = Vector2(57, 196)
			_stage_holder.add_child(panji)
			_animated_nodes.append({"node": panji, "kind": "sway", "base_pos": panji.position})

		_:
			var keris := _make_image(UI_DIR + "keris_dekoratif.png", Vector2(240, 88), Vector2(115, 310))
			_stage_holder.add_child(keris)
			_animated_nodes.append({"node": keris, "kind": "float", "base_pos": keris.position})
			var keris_r := _make_image(UI_DIR + "keris_dekoratif.png", Vector2(925, 88), Vector2(115, 310), true)
			_stage_holder.add_child(keris_r)
			_animated_nodes.append({"node": keris_r, "kind": "float", "base_pos": keris_r.position})
			var teratai := _make_image(UI_DIR + "lambang_teratai.png", Vector2(510, 84), Vector2(260, 155))
			_stage_holder.add_child(teratai)
			var batik := _make_image(UI_DIR + "border_batik_kawung.png", Vector2(390, 245), Vector2(500, 64))
			_stage_holder.add_child(batik)
			var badges_hint := Label.new()
			badges_hint.text = "FAKTA  |  TRADISI  |  FIKSI GAME"
			badges_hint.position = Vector2(340, 326)
			badges_hint.size = Vector2(600, 36)
			badges_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badges_hint.add_theme_font_size_override("font_size", 22)
			badges_hint.add_theme_color_override("font_color", Color("#F5DFAA"))
			_stage_holder.add_child(badges_hint)


func _show_slide(idx: int) -> void:
	_current_index = clampi(idx, 0, maxi(0, _slides.size() - 1))
	var slide: Dictionary = _slides[_current_index]
	_build_stage_visuals(str(slide.get("visual_preset", "maritime_coast")))

	_progress_label.text = "PROLOG  |  SLIDE %d / %d" % [_current_index + 1, _slides.size()]
	_era_label.text = str(slide.get("era_label", ""))
	_heading_label.text = str(slide.get("heading", ""))

	var tag := str(slide.get("source_tag", "FAKTA")).to_upper()
	_source_tag_label.text = " %s " % tag
	_source_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.get_tag_color(tag), AssetLoader.COLOR_GOLD, 6, 1, 6))
	_reference_label.text = "Sumber: %s" % str(slide.get("reference", "-"))

	_full_text = str(slide.get("narration", ""))
	_narration_label.text = _full_text
	if DisplayServer.get_name() == "headless":
		_narration_label.visible_characters = -1
		_is_revealing = false
	else:
		_visible_chars = 0.0
		_narration_label.visible_characters = 0
		_is_revealing = true

	_prev_btn.visible = _current_index > 0
	var is_last := _current_index >= _slides.size() - 1
	_next_btn.text = "Mulai Level 1 ▶" if is_last else "Lanjut ▶"


func _on_prev_pressed() -> void:
	AudioManager.play_sfx("click")
	if _current_index > 0:
		_show_slide(_current_index - 1)


func _on_next_pressed() -> void:
	AudioManager.play_sfx("click")
	if _is_revealing:
		_narration_label.visible_characters = -1
		_is_revealing = false
		return
	if _current_index < _slides.size() - 1:
		_show_slide(_current_index + 1)
	else:
		_finish_cutscene()


func _on_skip_pressed() -> void:
	AudioManager.play_sfx("click")
	_finish_cutscene()


func _finish_cutscene() -> void:
	if _finished:
		return
	_finished = true
	GameManager.mark_opening_cutscene_seen()
	SceneManager.change_scene(SceneManager.SCENE_LEVEL_1)
