extends Control
## Cutscene Pembukaan Sinematik (Prolog 4 Babak Full-Art 16:9).
## Menampilkan ilustrasi penuh bergaya buku sejarah Nusantara dengan efek Ken Burns,
## crossfade antar slide, partikel cahaya senja, serta tata letak bioskop bersih.

const CUTSCENE_DATA_PATH := "res://Data/Dialogues/opening_cutscene.json"

var _slides: Array = []
var _current_index: int = 0
var _full_text: String = ""
var _visible_chars: float = 0.0
var _is_revealing: bool = false
var _anim_time: float = 0.0
var _ken_elapsed: float = 0.0
var _active_motion: String = "zoom_in"
var _finished: bool = false

var _bg_prev: TextureRect
var _bg_current: TextureRect
var _fx_canvas: Control
var _fade_tween: Tween
var _dust_motes: Array[Dictionary] = []
var _dot_panels: Array[PanelContainer] = []

var _era_label: Label
var _heading_label: Label
var _narration_label: Label
var _source_tag_panel: PanelContainer
var _source_tag_label: Label
var _progress_label: Label
var _skip_btn: Button
var _prev_btn: Button
var _next_btn: Button


func _ready() -> void:
	theme = AssetLoader.build_theme()
	AudioManager.stop_ambience()
	AudioManager.play_bgm("bgm_cutscene")
	_init_dust_motes()
	_load_slides()
	_build_ui()
	_show_slide(0)


func _init_dust_motes() -> void:
	_dust_motes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1549
	for i in range(26):
		_dust_motes.append({
			"x": rng.randf_range(0.04, 0.96),
			"y": rng.randf_range(0.08, 0.72),
			"speed": rng.randf_range(0.012, 0.032),
			"drift": rng.randf_range(-0.008, 0.008),
			"size": rng.randf_range(1.6, 3.4),
			"phase": rng.randf_range(0.0, TAU),
		})


func _process(delta: float) -> void:
	_anim_time += delta
	_ken_elapsed += delta

	if DisplayServer.get_name() != "headless" and _bg_current != null:
		_apply_ken_burns(_bg_current, clampf(_ken_elapsed / 9.5, 0.0, 1.0))
		if _fx_canvas != null:
			_fx_canvas.queue_redraw()

	if _is_revealing and _narration_label != null:
		_visible_chars += delta * 68.0
		var target_len := _full_text.length()
		if int(_visible_chars) >= target_len:
			_narration_label.visible_characters = -1
			_is_revealing = false
		else:
			_narration_label.visible_characters = int(_visible_chars)


func _apply_ken_burns(rect: TextureRect, t: float) -> void:
	var ease_t := smoothstep(0.0, 1.0, t)
	var sc := 1.04
	var offset := Vector2.ZERO
	match _active_motion:
		"zoom_in":
			sc = lerpf(1.03, 1.09, ease_t)
			offset = Vector2(lerpf(-6.0, 6.0, ease_t), lerpf(4.0, -4.0, ease_t))
		"pan_right":
			sc = 1.06
			offset = Vector2(lerpf(-16.0, 16.0, ease_t), lerpf(-4.0, 4.0, ease_t))
		"zoom_out":
			sc = lerpf(1.09, 1.03, ease_t)
			offset = Vector2(lerpf(6.0, -4.0, ease_t), lerpf(-4.0, 4.0, ease_t))
		_:
			sc = 1.06
			offset = Vector2(lerpf(16.0, -16.0, ease_t), lerpf(3.0, -5.0, ease_t))
	rect.pivot_offset = Vector2(640.0, 360.0)
	rect.scale = Vector2(sc, sc)
	rect.position = offset


func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event.is_action_pressed("confirm") or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cancel"):
		_on_skip_pressed()
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_on_next_pressed()
			accept_event()


func _load_slides() -> void:
	var data: Variant = AssetLoader.load_json_file(CUTSCENE_DATA_PATH)
	if data is Dictionary and data.get("slides") is Array:
		_slides = data["slides"]
	if _slides.is_empty():
		_slides = [
			{
				"id": "fallback_1",
				"era_label": "PESISIR UTARA JAWA  |  ABAD KE-16",
				"heading": "Bandar Niaga Jepara di Fajar Kejayaan",
				"image": "res://Assets/Cutscenes/cutscene_01_jepara.jpg",
				"ken_burns": "zoom_in",
				"source_tag": "FAKTA",
				"reference": "Chusnul Hayati dkk. (2000), UNDIP (S1)",
				"narration": "Abad ke-16. Di pesisir utara Jawa, Jepara tumbuh menjadi bandar niaga ramai sekaligus galangan kapal tangguh di Nusantara.",
			}
		]


func _load_tex(path: String) -> Texture2D:
	if not path.is_empty() and ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _make_vertical_scrim(top_col: Color, mid_col: Color, bot_col: Color, mid_pos: float) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([top_col, mid_col, bot_col])
	grad.offsets = PackedFloat32Array([0.0, mid_pos, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.0, 0.0)
	gtex.fill_to = Vector2(0.0, 1.0)
	gtex.width = 16
	gtex.height = 256
	return gtex


func _build_ui() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

	var root_bg := ColorRect.new()
	root_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_bg.color = Color(0.03, 0.05, 0.04, 1.0)
	root_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_bg)

	# Panggung ilustrasi penuh 1280x720 terklip agar skala Ken Burns tetap rapi
	var stage_clip := Control.new()
	stage_clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage_clip.clip_contents = true
	stage_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_clip)

	_bg_prev = TextureRect.new()
	_bg_prev.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_prev.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_prev.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_prev.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_prev.visible = false
	stage_clip.add_child(_bg_prev)

	_bg_current = TextureRect.new()
	_bg_current.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_current.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_current.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_current.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_clip.add_child(_bg_current)

	# Partikel cahaya senja ringan di atas lukisan
	_fx_canvas = Control.new()
	_fx_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_canvas.draw.connect(_draw_atmosphere)
	add_child(_fx_canvas)

	# Gradasi gelap sinematik atas & bawah untuk keterbacaan teks
	var top_scrim := TextureRect.new()
	top_scrim.position = Vector2(0, 0)
	top_scrim.size = Vector2(1280, 96)
	top_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	top_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	top_scrim.texture = _make_vertical_scrim(
		Color(0.03, 0.05, 0.04, 0.78),
		Color(0.03, 0.05, 0.04, 0.34),
		Color(0.03, 0.05, 0.04, 0.0),
		0.55
	)
	top_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_scrim)

	var bot_scrim := TextureRect.new()
	bot_scrim.position = Vector2(0, 396)
	bot_scrim.size = Vector2(1280, 324)
	bot_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bot_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	bot_scrim.texture = _make_vertical_scrim(
		Color(0.03, 0.05, 0.04, 0.0),
		Color(0.03, 0.05, 0.04, 0.74),
		Color(0.03, 0.05, 0.04, 0.94),
		0.52
	)
	bot_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_scrim)

	# Header atas: indikator babak & tombol Lewati bersih
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(44, 18)
	top_bar.size = Vector2(1192, 40)
	add_child(top_bar)

	_progress_label = Label.new()
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_progress_label.add_theme_font_size_override("font_size", 14)
	_progress_label.add_theme_color_override("font_color", Color("#F3DDA4"))
	_progress_label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.03, 0.92))
	_progress_label.add_theme_constant_override("outline_size", 4)
	top_bar.add_child(_progress_label)

	_skip_btn = Button.new()
	_skip_btn.name = "SkipCutsceneButton"
	_skip_btn.text = "Lewati ▶▶"
	_skip_btn.custom_minimum_size = Vector2(142, 36)
	_skip_btn.focus_mode = Control.FOCUS_NONE
	_skip_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_skip_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_skip_btn.add_theme_font_size_override("font_size", 13)
	_skip_btn.add_theme_color_override("font_color", Color("#FFF6E3"))
	_skip_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(Color(0.11, 0.16, 0.13, 0.88), AssetLoader.COLOR_GOLD_MUTED))
	_skip_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(Color(0.18, 0.25, 0.20, 0.96), AssetLoader.COLOR_GOLD))
	_skip_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(Color(0.09, 0.13, 0.11, 0.96), AssetLoader.COLOR_GOLD))
	_skip_btn.pressed.connect(_on_skip_pressed)
	top_bar.add_child(_skip_btn)

	# Panel Narasi Sinematik Ramping di Bawah (>68% layar terbuka untuk ilustrasi)
	var story_panel := PanelContainer.new()
	story_panel.position = Vector2(68, 492)
	story_panel.size = Vector2(1144, 204)
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color(0.06, 0.10, 0.08, 0.84)
	card_sb.border_color = Color(0.83, 0.64, 0.30, 0.78)
	card_sb.border_width_top = 2
	card_sb.border_width_bottom = 1
	card_sb.border_width_left = 1
	card_sb.border_width_right = 1
	card_sb.set_corner_radius_all(10)
	card_sb.content_margin_left = 24
	card_sb.content_margin_right = 24
	card_sb.content_margin_top = 14
	card_sb.content_margin_bottom = 14
	card_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	card_sb.shadow_size = 10
	story_panel.add_theme_stylebox_override("panel", card_sb)
	add_child(story_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	story_panel.add_child(vbox)

	# Baris 1: Label Era & Badge Sumber Kompak
	var meta_row := HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 12)
	vbox.add_child(meta_row)

	_era_label = Label.new()
	_era_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_era_label.add_theme_font_override("font", AssetLoader.get_font_display(false))
	_era_label.add_theme_font_size_override("font_size", 12)
	_era_label.add_theme_color_override("font_color", Color("#DFC075"))
	meta_row.add_child(_era_label)

	_source_tag_panel = PanelContainer.new()
	_source_tag_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meta_row.add_child(_source_tag_panel)

	_source_tag_label = Label.new()
	_source_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_source_tag_label.add_theme_font_size_override("font_size", 11)
	_source_tag_label.add_theme_color_override("font_color", Color("#FFF8EB"))
	_source_tag_panel.add_child(_source_tag_label)

	# Baris 2: Judul Babak
	_heading_label = Label.new()
	_heading_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_heading_label.add_theme_font_size_override("font_size", 23)
	_heading_label.add_theme_color_override("font_color", Color("#F8E4AE"))
	vbox.add_child(_heading_label)

	# Baris 3: Narasi ringkas
	_narration_label = Label.new()
	_narration_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narration_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_narration_label.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	_narration_label.add_theme_font_size_override("font_size", 17)
	_narration_label.add_theme_color_override("font_color", Color("#F5EFE2"))
	vbox.add_child(_narration_label)

	# Baris 4: Indikator titik slide + Tombol navigasi
	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 10)
	vbox.add_child(bottom_row)

	var dots_row := HBoxContainer.new()
	dots_row.add_theme_constant_override("separation", 6)
	dots_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom_row.add_child(dots_row)

	_dot_panels.clear()
	for i in range(maxi(1, _slides.size())):
		var dot_btn := Button.new()
		dot_btn.flat = true
		dot_btn.focus_mode = Control.FOCUS_NONE
		dot_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		dot_btn.custom_minimum_size = Vector2(22, 10)
		var dot_sb := StyleBoxFlat.new()
		dot_sb.bg_color = Color(0.83, 0.64, 0.30, 0.30)
		dot_sb.set_corner_radius_all(5)
		dot_btn.add_theme_stylebox_override("normal", dot_sb)
		dot_btn.add_theme_stylebox_override("hover", dot_sb)
		dot_btn.add_theme_stylebox_override("pressed", dot_sb)
		var dot_wrap := PanelContainer.new()
		dot_wrap.add_theme_stylebox_override("panel", dot_sb)
		dot_wrap.custom_minimum_size = Vector2(22, 10)
		var target_i := i
		dot_btn.pressed.connect(func():
			AudioManager.play_sfx("click")
			_show_slide(target_i)
		)
		dot_wrap.add_child(dot_btn)
		dots_row.add_child(dot_wrap)
		_dot_panels.append(dot_wrap)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_row.add_child(spacer)

	var hint_lbl := Label.new()
	hint_lbl.text = "Klik layar / Enter untuk lanjut"
	hint_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.84, 0.78, 0.64, 0.78))
	bottom_row.add_child(hint_lbl)

	_prev_btn = Button.new()
	_prev_btn.name = "PrevSlideButton"
	_prev_btn.text = "◀ Sebelumnya"
	_prev_btn.custom_minimum_size = Vector2(140, 38)
	_prev_btn.focus_mode = Control.FOCUS_NONE
	_prev_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_prev_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_prev_btn.add_theme_font_size_override("font_size", 13)
	_prev_btn.add_theme_color_override("font_color", Color("#F5EFE2"))
	_prev_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(Color(0.14, 0.20, 0.16, 0.92), AssetLoader.COLOR_GOLD_MUTED))
	_prev_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(Color(0.20, 0.28, 0.23, 0.98), AssetLoader.COLOR_GOLD))
	_prev_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(Color(0.11, 0.16, 0.13, 0.98), AssetLoader.COLOR_GOLD))
	_prev_btn.pressed.connect(_on_prev_pressed)
	bottom_row.add_child(_prev_btn)

	_next_btn = Button.new()
	_next_btn.name = "NextSlideButton"
	_next_btn.text = "Lanjut ▶"
	_next_btn.custom_minimum_size = Vector2(178, 38)
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_next_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_next_btn.add_theme_font_size_override("font_size", 14)
	_next_btn.add_theme_color_override("font_color", Color("#FFF8EB"))
	_next_btn.pressed.connect(_on_next_pressed)
	bottom_row.add_child(_next_btn)


func _draw_atmosphere() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for m in _dust_motes:
		var spd := float(m["speed"])
		var mx := fposmod(float(m["x"]) + float(m["drift"]) * _anim_time + 0.015 * sin(_anim_time * 0.6 + float(m["phase"])), 1.0) * 1280.0
		var my := fposmod(float(m["y"]) - spd * _anim_time, 0.72) * 720.0
		var alpha := 0.20 + 0.24 * (0.5 + 0.5 * sin(_anim_time * 2.1 + float(m["phase"])))
		_fx_canvas.draw_circle(Vector2(mx, my), float(m["size"]), Color(0.98, 0.86, 0.48, alpha))


func _show_slide(idx: int) -> void:
	_current_index = clampi(idx, 0, maxi(0, _slides.size() - 1))
	var slide: Dictionary = _slides[_current_index]

	# Crossfade ilustrasi latar belakang penuh
	var next_tex := _load_tex(str(slide.get("image", "")))
	if _bg_current != null:
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		if _bg_current.texture != null and _bg_prev != null and DisplayServer.get_name() != "headless":
			_bg_prev.texture = _bg_current.texture
			_bg_prev.scale = _bg_current.scale
			_bg_prev.position = _bg_current.position
			_bg_prev.pivot_offset = _bg_current.pivot_offset
			_bg_prev.modulate.a = 1.0
			_bg_prev.visible = true
			_bg_current.texture = next_tex
			_bg_current.modulate.a = 0.0
			_fade_tween = create_tween()
			_fade_tween.tween_property(_bg_current, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_fade_tween.tween_callback(func():
				if is_instance_valid(_bg_prev):
					_bg_prev.visible = false
			)
		else:
			_bg_current.texture = next_tex
			_bg_current.modulate.a = 1.0

	_active_motion = str(slide.get("ken_burns", "zoom_in"))
	_ken_elapsed = 0.0
	if _bg_current != null:
		_apply_ken_burns(_bg_current, 0.0)

	_progress_label.text = "PROLOG  |  BABAK %d / %d" % [_current_index + 1, _slides.size()]
	_era_label.text = str(slide.get("era_label", ""))
	_heading_label.text = str(slide.get("heading", ""))

	var tag := str(slide.get("source_tag", "FAKTA")).to_upper()
	_source_tag_label.text = tag
	_source_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))

	# Update titik indikator babak
	for di in range(_dot_panels.size()):
		var is_cur := di == _current_index
		var d_sb := StyleBoxFlat.new()
		d_sb.bg_color = AssetLoader.COLOR_GOLD if is_cur else Color(0.83, 0.64, 0.30, 0.28)
		d_sb.set_corner_radius_all(5)
		_dot_panels[di].add_theme_stylebox_override("panel", d_sb)
		_dot_panels[di].custom_minimum_size = Vector2(36 if is_cur else 18, 10)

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
	if is_last:
		_next_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS, Color("#F6DF9F")))
		_next_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS.lightened(0.14), Color("#FFF3C4")))
		_next_btn.add_theme_stylebox_override("pressed", AssetLoader.create_button_style(AssetLoader.COLOR_SUCCESS.darkened(0.12), AssetLoader.COLOR_GOLD))
	else:
		_next_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
		_next_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
		_next_btn.add_theme_stylebox_override("pressed", AssetLoader.create_wood_button_style(false, true))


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
