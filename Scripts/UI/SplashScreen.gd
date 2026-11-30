extends Control
## Layar Splash pembuka berbalut aset Demak Senja & Logo Emas Anggi,
## sekaligus memicu aktivasi konteks audio Web (HTML5) pada interaksi pertama.

const UI_DIR := "res://Assets/UI/MainMenu/"

var _hint_label: Label
var _logo_rect: TextureRect
var _logo_base_y: float = 0.0
var _pulse_time: float = 0.0
var _proceeded: bool = false


func _ready() -> void:
	theme = AssetLoader.build_theme()
	_build_ui()


func _process(delta: float) -> void:
	_pulse_time += delta * 2.4
	if _hint_label != null:
		_hint_label.modulate.a = 0.55 + 0.45 * absf(sin(_pulse_time))
	if _logo_rect != null:
		_logo_rect.position.y = _logo_base_y + sin(_pulse_time * 0.7) * 4.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_proceed()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("confirm") or event.is_action_pressed("interact") or (event is InputEventKey and event.pressed):
		_proceed()


func _proceed() -> void:
	if _proceeded:
		return
	_proceeded = true
	AudioManager.unlock_web_audio()
	AudioManager.play_sfx("click")
	AudioManager.play_bgm("bgm_menu")
	SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _build_ui() -> void:
	# Latar Demak Senja
	var bg_tex := TextureRect.new()
	bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_tex.texture = AssetLoader.load_texture_or_placeholder(
		UI_DIR + "bg_demak_senja.png", Vector2i(320, 180), AssetLoader.COLOR_DARK_BROWN, AssetLoader.COLOR_GOLD, "crest"
	)
	add_child(bg_tex)

	# Overlay gelap tipis agar kartu pusat & teks sangat mudah dibaca
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.08, 0.11, 0.09, 0.48)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	# 4 Ukiran Sudut Jawa
	var corner_tex := _load_tex(UI_DIR + "ukiran_sudut_jawa.png")
	if corner_tex != null:
		var corners := [
			[Vector2(20, 18), false, false],
			[Vector2(1280 - 126, 18), true, false],
			[Vector2(20, 720 - 124), false, true],
			[Vector2(1280 - 126, 720 - 124), true, true],
		]
		for c in corners:
			var cr := TextureRect.new()
			cr.texture = corner_tex
			cr.position = c[0]
			cr.size = Vector2(106, 106)
			cr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			cr.flip_h = c[1]
			cr.flip_v = c[2]
			cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(cr)

	# Kartu Tengah berbingkai emas transparan
	var card_bg := PanelContainer.new()
	card_bg.position = Vector2(240, 118)
	card_bg.size = Vector2(800, 484)
	card_bg.add_theme_stylebox_override(
		"panel",
		AssetLoader.create_panel_style(Color(0.11, 0.15, 0.12, 0.84), AssetLoader.COLOR_GOLD, 16, 2, 28)
	)
	card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card_bg)

	var frame_tex := _load_tex(UI_DIR + "frame_emas_transparan.png")
	if frame_tex != null:
		var frame := TextureRect.new()
		frame.texture = frame_tex
		frame.position = Vector2(232, 110)
		frame.size = Vector2(816, 500)
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(frame)

	# Logo utama Jejak Sang Ratu
	var logo_tex := _load_tex(UI_DIR + "logo_jejak_sang_ratu.png")
	if logo_tex != null:
		_logo_rect = TextureRect.new()
		_logo_rect.texture = logo_tex
		_logo_rect.position = Vector2(360, 148)
		_logo_base_y = 148.0
		_logo_rect.size = Vector2(560, 190)
		_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_logo_rect)

	var subtitle := Label.new()
	subtitle.text = "Game Edukasi Sejarah Perjuangan Ratu Kalinyamat (Abad XVI)"
	subtitle.position = Vector2(260, 356)
	subtitle.size = Vector2(760, 34)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("#F5EAD6"))
	add_child(subtitle)

	var course := Label.new()
	course.text = "Prodi Rekayasa Perangkat Lunak  •  Adventure  •  Puzzle  •  Strategy"
	course.position = Vector2(260, 394)
	course.size = Vector2(760, 26)
	course.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	course.add_theme_font_size_override("font_size", 14)
	course.add_theme_color_override("font_color", Color("#D8C59B"))
	add_child(course)

	var start_btn := Button.new()
	start_btn.text = "MASUK KE MENU UTAMA  ▶"
	start_btn.position = Vector2(465, 448)
	start_btn.size = Vector2(350, 56)
	start_btn.add_theme_font_size_override("font_size", 17)
	start_btn.add_theme_color_override("font_color", Color("#F8E7BF"))
	var wood_tex := _load_tex(UI_DIR + "panel_kayu.png")
	if wood_tex != null:
		var wood_style := StyleBoxTexture.new()
		wood_style.texture = wood_tex
		wood_style.texture_margin_left = 20
		wood_style.texture_margin_right = 20
		wood_style.texture_margin_top = 12
		wood_style.texture_margin_bottom = 12
		start_btn.add_theme_stylebox_override("normal", wood_style)
		var hover_style := wood_style.duplicate() as StyleBoxTexture
		hover_style.modulate_color = Color(1.16, 1.12, 1.06, 1.0)
		start_btn.add_theme_stylebox_override("hover", hover_style)
	start_btn.pressed.connect(_proceed)
	add_child(start_btn)

	_hint_label = Label.new()
	_hint_label.text = "Klik di mana saja atau tekan Enter untuk memulai & mengaktifkan audio"
	_hint_label.position = Vector2(260, 534)
	_hint_label.size = Vector2(760, 28)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 14)
	_hint_label.add_theme_color_override("font_color", AssetLoader.COLOR_GOLD)
	add_child(_hint_label)
