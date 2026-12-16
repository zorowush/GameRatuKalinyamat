extends Control
## Layar Splash pembuka berbalut latar Demak Senja, kartu warisan bergaris ganda,
## partikel debu emas senja, dan pemicu aktivasi konteks audio Web (HTML5).
## Seluruh node visual berada di SplashScreen.tscn agar bisa diubah langsung di Editor 2D Godot.

var _hint_label: Label
var _logo_rect: Control
var _logo_base_y: float = 0.0
var _pulse_time: float = 0.0
var _float_time: float = 0.0
var _proceeded: bool = false
var _motes: Array[Dictionary] = []


func _ready() -> void:
	theme = AssetLoader.build_theme()
	_init_gold_motes()
	_bind_scene_nodes()


func _process(delta: float) -> void:
	_pulse_time += delta * 2.4
	_float_time += delta
	if _hint_label != null:
		_hint_label.modulate.a = 0.55 + 0.45 * absf(sin(_pulse_time))
	if _logo_rect != null and _logo_rect.visible:
		_logo_rect.position.y = _logo_base_y + sin(_pulse_time * 0.65) * 3.0
	queue_redraw()


func _draw() -> void:
	var view_size: Vector2 = size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		view_size = Vector2(1280.0, 720.0)
	for mote in _motes:
		var nx: float = float(mote["nx"])
		var ny: float = float(mote["ny"])
		var speed: float = float(mote["speed"])
		var phase: float = float(mote["phase"])
		var radius: float = float(mote["r"])
		var drift_y: float = fmod(_float_time * float(mote["rise"]) + phase * 18.0, view_size.y)
		var px: float = nx * view_size.x + sin(_float_time * speed + phase) * 14.0
		var py: float = fposmod(ny * view_size.y - drift_y, view_size.y)
		var alpha: float = 0.14 + 0.24 * (0.5 + 0.5 * sin(_float_time * (speed * 1.6) + phase))
		var pos := Vector2(px, py)
		draw_circle(pos, radius * 2.3, Color(0.95, 0.80, 0.46, alpha * 0.22))
		draw_circle(pos, radius, Color(1.0, 0.92, 0.70, alpha))


func _gui_input(event: InputEvent) -> void:
	# Hanya klik kiri/kanan (bukan scroll roda mouse) yang dihitung sebagai gestur mulai
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			_proceed()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("confirm") or event.is_action_pressed("interact"):
		_proceed()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_ev := event as InputEventKey
		# Abaikan tombol pengubah (Shift/Ctrl/Alt/Win) agar Alt-Tab tidak melewati splash
		if key_ev.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK, KEY_TAB]:
			return
		_proceed()


func _init_gold_motes() -> void:
	_motes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 157409
	for i in range(26):
		_motes.append({
			"nx": rng.randf_range(0.04, 0.96),
			"ny": rng.randf_range(0.05, 0.95),
			"r": rng.randf_range(1.4, 2.9),
			"speed": rng.randf_range(0.55, 1.3),
			"rise": rng.randf_range(6.0, 14.0),
			"phase": rng.randf_range(0.0, TAU),
		})


func _bind_scene_nodes() -> void:
	var content_node: Node = get_node_or_null("CenterWrap/CardHolder/CardPanel/InnerCard/CardContent")
	if content_node == null:
		content_node = get_node_or_null("CenterWrap/CardHolder/CardPanel/CardContent")
	if content_node == null:
		return

	_logo_rect = content_node.get_node_or_null("LogoHolder/Logo") as Control
	if _logo_rect != null:
		_logo_base_y = _logo_rect.position.y

	var subtitle: Label = content_node.get_node_or_null("Subtitle") as Label
	if subtitle != null:
		subtitle.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))

	var course: Label = content_node.get_node_or_null("CourseLabel") as Label
	if course != null:
		course.add_theme_font_override("font", AssetLoader.get_font_ui(false))

	var start_btn: BaseButton = content_node.get_node_or_null("StartButton") as BaseButton
	if start_btn != null:
		if start_btn is Button:
			start_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
		start_btn.pressed.connect(_proceed)

	_hint_label = content_node.get_node_or_null("HintLabel") as Label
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
