extends Control
## Layar Splash pembuka berbalut aset Demak Senja & Logo Emas,
## sekaligus memicu aktivasi konteks audio Web (HTML5) pada interaksi pertama.
## Seluruh node visual berada di SplashScreen.tscn agar bisa diubah langsung di Editor 2D Godot.

var _hint_label: Label
var _logo_rect: Control
var _logo_base_y: float = 0.0
var _pulse_time: float = 0.0
var _proceeded: bool = false


func _ready() -> void:
	theme = AssetLoader.build_theme()
	_bind_scene_nodes()


func _process(delta: float) -> void:
	_pulse_time += delta * 2.4
	if _hint_label != null:
		_hint_label.modulate.a = 0.55 + 0.45 * absf(sin(_pulse_time))
	if _logo_rect != null and _logo_rect.visible:
		_logo_rect.position.y = _logo_base_y + sin(_pulse_time * 0.7) * 4.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_proceed()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("confirm") or event.is_action_pressed("interact") or (event is InputEventKey and event.pressed):
		_proceed()


func _bind_scene_nodes() -> void:
	var content_path := "CenterWrap/CardHolder/CardPanel/CardContent/"
	_logo_rect = get_node_or_null(content_path + "LogoHolder/Logo") as Control
	if _logo_rect != null:
		_logo_base_y = _logo_rect.position.y

	var subtitle := get_node_or_null(content_path + "Subtitle") as Label
	if subtitle != null:
		subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))

	var course := get_node_or_null(content_path + "CourseLabel") as Label
	if course != null:
		course.add_theme_font_override("font", AssetLoader.get_font_ui(false))

	var start_btn := get_node_or_null(content_path + "StartButton") as BaseButton
	if start_btn != null:
		if start_btn is Button:
			start_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
		start_btn.pressed.connect(_proceed)

	_hint_label = get_node_or_null(content_path + "HintLabel") as Label
	if _hint_label != null:
		_hint_label.add_theme_font_override("font", AssetLoader.get_font_ui(false))


func _proceed() -> void:
	if _proceeded:
		return
	_proceeded = true
	AudioManager.unlock_web_audio()
	AudioManager.play_sfx("click")
	AudioManager.play_bgm("bgm_menu")
	SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)
