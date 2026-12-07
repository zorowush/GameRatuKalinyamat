extends Node2D
## Titik interaktif di arena (NPC, Arsip Sejarah, Tantangan, Gerbang Akhir Level).
## Dilengkapi animasi mengapung lembut, cincin sorotan bernafas, efek hover mouse,
## dan dukungan spritesheet 4 arah (144x192 -> idle depan 48x48) atau ikon PNG.

signal interacted(spot_id: String)

var spot_id: String = ""
var display_title: String = "Objek"
var spot_kind: String = "npc" # "npc", "archive", "challenge", "gate"
var asset_path: String = ""
var is_completed: bool = false
var is_player_near: bool = false

var _icon_rect: TextureRect
var _title_label: Label
var _prompt_label: Label
var _status_label: Label
var _click_btn: Button
var _hovering: bool = false
var _anim_time: float = 0.0
var _phase_offset: float = 0.0


func setup(p_id: String, p_title: String, p_kind: String, p_asset_path: String = "") -> void:
	spot_id = p_id
	display_title = p_title
	spot_kind = p_kind
	asset_path = p_asset_path
	_phase_offset = float(absi(p_id.hash()) % 100) * 0.06
	if is_inside_tree():
		_refresh_visual()


func _ready() -> void:
	_build_visual()
	_refresh_visual()


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_time += delta
	var bob := 0.0
	if spot_kind == "archive" or spot_kind == "challenge":
		var amp := 2.0 if is_completed else 4.5
		bob = sin(_anim_time * 2.6 + _phase_offset) * amp
	elif spot_kind == "gate":
		bob = sin(_anim_time * 1.8 + _phase_offset) * 2.0

	if _icon_rect != null:
		_icon_rect.position.y = -36.0 + bob
		var target_scale := Vector2(1.10, 1.10) if (_hovering or is_player_near) else Vector2.ONE
		_icon_rect.scale = _icon_rect.scale.lerp(target_scale, minf(1.0, delta * 12.0))
	if is_player_near or not is_completed:
		queue_redraw()


func set_completed(completed: bool) -> void:
	is_completed = completed
	_refresh_visual()


func set_player_near(near: bool) -> void:
	if is_player_near == near:
		return
	is_player_near = near
	if _prompt_label != null:
		_prompt_label.visible = is_player_near
	queue_redraw()


func trigger() -> void:
	AudioManager.play_sfx("click")
	interacted.emit(spot_id)


func _draw() -> void:
	# Bayangan tanah + cincin interaksi bernafas halus
	draw_circle(Vector2(0, 28), 22.0, Color(0.05, 0.03, 0.02, 0.38))
	var pulse := 0.5 + 0.5 * sin(_anim_time * 3.0 + _phase_offset)
	var active := is_player_near or _hovering
	if active:
		var glow_r := 38.0 + pulse * 5.0
		draw_circle(Vector2.ZERO, glow_r, Color(0.92, 0.76, 0.38, 0.14))
		draw_arc(Vector2.ZERO, glow_r, 0.0, TAU, 36, Color("#F6DF9F"), 2.8)
	elif not is_completed:
		var idle_col := Color(0.90, 0.72, 0.36, 0.35 + pulse * 0.32) if spot_kind != "npc" else Color(0.83, 0.64, 0.30, 0.42)
		draw_arc(Vector2.ZERO, 33.0 + pulse * 2.5, 0.0, TAU, 32, idle_col, 1.8)
	else:
		draw_arc(Vector2.ZERO, 31.0, 0.0, TAU, 28, Color(0.35, 0.76, 0.52, 0.42), 1.4)


func _build_visual() -> void:
	_icon_rect = TextureRect.new()
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_rect.position = Vector2(-36, -36)
	_icon_rect.size = Vector2(72, 72)
	_icon_rect.pivot_offset = Vector2(36, 36)
	_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon_rect)

	var title_pill := PanelContainer.new()
	title_pill.position = Vector2(-100, 34)
	title_pill.size = Vector2(200, 38)
	title_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.06, 0.09, 0.07, 0.86)
	pill_sb.border_color = Color(0.84, 0.68, 0.34, 0.72)
	pill_sb.set_border_width_all(1)
	pill_sb.set_corner_radius_all(7)
	pill_sb.content_margin_left = 7
	pill_sb.content_margin_right = 7
	pill_sb.content_margin_top = 3
	pill_sb.content_margin_bottom = 4
	title_pill.add_theme_stylebox_override("panel", pill_sb)
	add_child(title_pill)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_title_label.add_theme_font_size_override("font_size", 12)
	_title_label.add_theme_color_override("font_color", Color("#FFF6E3"))
	_title_label.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.02, 0.9))
	_title_label.add_theme_constant_override("outline_size", 2)
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_pill.add_child(_title_label)

	var prompt_sb := StyleBoxFlat.new()
	prompt_sb.bg_color = Color(0.18, 0.12, 0.05, 0.92)
	prompt_sb.border_color = Color("#F9DF8C")
	prompt_sb.set_border_width_all(1)
	prompt_sb.set_corner_radius_all(6)
	prompt_sb.content_margin_left = 6
	prompt_sb.content_margin_right = 6
	prompt_sb.content_margin_top = 2
	prompt_sb.content_margin_bottom = 2

	_prompt_label = Label.new()
	_prompt_label.text = "[E / Klik]"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_label.position = Vector2(-54, -64)
	_prompt_label.size = Vector2(108, 24)
	_prompt_label.add_theme_stylebox_override("normal", prompt_sb)
	_prompt_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_prompt_label.add_theme_font_size_override("font_size", 12)
	_prompt_label.add_theme_color_override("font_color", Color("#FFF3C4"))
	_prompt_label.visible = false
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_prompt_label)

	_status_label = Label.new()
	_status_label.text = "✓"
	_status_label.position = Vector2(22, -40)
	_status_label.size = Vector2(26, 26)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_status_label.add_theme_font_size_override("font_size", 18)
	_status_label.add_theme_color_override("font_color", Color("#5BE391"))
	_status_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_status_label.add_theme_constant_override("outline_size", 3)
	_status_label.visible = false
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_status_label)

	_click_btn = Button.new()
	_click_btn.position = Vector2(-42, -42)
	_click_btn.size = Vector2(84, 84)
	_click_btn.flat = true
	_click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_click_btn.focus_mode = Control.FOCUS_NONE
	_click_btn.mouse_entered.connect(func():
		_hovering = true
		queue_redraw()
	)
	_click_btn.mouse_exited.connect(func():
		_hovering = false
		queue_redraw()
	)
	_click_btn.pressed.connect(trigger)
	add_child(_click_btn)


func _refresh_visual() -> void:
	if _icon_rect == null:
		return
	var bg_col := AssetLoader.COLOR_SEA_TEAL
	var motif := "crest"
	match spot_kind:
		"archive":
			bg_col = AssetLoader.COLOR_GOLD_DARK
			motif = "scroll"
		"challenge":
			bg_col = AssetLoader.COLOR_TERRACOTTA
			motif = "challenge"
		"gate":
			bg_col = AssetLoader.COLOR_SUCCESS
			motif = "gate"
		"npc":
			bg_col = AssetLoader.COLOR_SEA_TEAL
			motif = "crown"

	var tex := AssetLoader.load_texture_or_placeholder(
		asset_path, Vector2i(72, 72), bg_col, AssetLoader.COLOR_GOLD, motif
	)
	if tex != null and tex.get_width() == 144 and tex.get_height() == 192:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(48, 0, 48, 48)
		_icon_rect.texture = atlas
	else:
		_icon_rect.texture = tex

	_title_label.text = display_title
	_status_label.visible = is_completed
