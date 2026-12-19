extends Node2D
## Titik interaktif di arena (NPC, Arsip Sejarah, Tantangan, Gerbang Akhir Level).
## Berporos kaki di (0, 0) untuk Y-Sorting bersama Player, lengkap dengan bayangan elips,
## cincin sorotan bernafas, efek hover mouse, dan pemotongan dinamis spritesheet 3x4.

signal interacted(spot_id: String)
## Dipancarkan saat ikon diklik/disentuh; arena memutuskan apakah pemain perlu berjalan dulu
signal clicked(spot_id: String)

var spot_id: String = ""
var display_title: String = "Objek"
var spot_kind: String = "npc" # "npc", "archive", "challenge", "gate"
var asset_path: String = ""
var is_completed: bool = false
var is_player_near: bool = false
var is_primary_objective: bool = false

var _icon_rect: TextureRect
var _title_label: Label
var _prompt_label: Label
var _status_badge: TextureRect
var _click_btn: Button
var _hovering: bool = false
var _anim_time: float = 0.0
var _phase_offset: float = 0.0
var _redraw_accum: float = 0.0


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
		var base_y := -54.0 if spot_kind == "npc" else -46.0
		_icon_rect.position.y = base_y + bob
		var target_scale := Vector2(1.10, 1.10) if (_hovering or is_player_near) else Vector2.ONE
		_icon_rect.scale = _icon_rect.scale.lerp(target_scale, minf(1.0, delta * 12.0))
	if is_player_near or not is_completed or is_primary_objective:
		_redraw_accum += delta
		var redraw_interval := (1.0 / 10.0) if OS.has_feature("web") else (1.0 / 15.0)
		if _redraw_accum >= redraw_interval:
			_redraw_accum = 0.0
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


func set_primary_objective(primary: bool) -> void:
	if is_primary_objective == primary:
		return
	is_primary_objective = primary
	queue_redraw()


func trigger() -> void:
	AudioManager.play_sfx("click")
	interacted.emit(spot_id)


func _draw() -> void:
	# Bayangan kaki elips + cincin interaksi bernafas di sekitar poros tanah (0, 0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.50))
	draw_circle(Vector2.ZERO, 20.0, Color(0.04, 0.03, 0.02, 0.42))
	var pulse := 0.5 + 0.5 * sin(_anim_time * 3.0 + _phase_offset)
	var active := is_player_near or _hovering
	var arc_segs := 20 if OS.has_feature("web") else 28
	if active:
		var glow_r := 32.0 + pulse * 4.5
		draw_circle(Vector2.ZERO, glow_r, Color(0.92, 0.76, 0.38, 0.16))
		draw_arc(Vector2.ZERO, glow_r, 0.0, TAU, arc_segs, Color("#F6DF9F"), 2.8)
	elif is_primary_objective and not is_completed:
		var outer_r := 34.0 + pulse * 6.0
		draw_circle(Vector2.ZERO, outer_r, Color(0.96, 0.80, 0.30, 0.14 + pulse * 0.10))
		draw_arc(Vector2.ZERO, 29.0 + pulse * 2.5, 0.0, TAU, arc_segs, Color(0.98, 0.86, 0.44, 0.72), 2.2)
		draw_arc(Vector2.ZERO, outer_r, 0.0, TAU, arc_segs, Color(1.0, 0.88, 0.42, 0.42 + pulse * 0.42), 2.6)
	elif not is_completed:
		var idle_col := Color(0.90, 0.72, 0.36, 0.38 + pulse * 0.32) if spot_kind != "npc" else Color(0.83, 0.64, 0.30, 0.45)
		draw_arc(Vector2.ZERO, 28.0 + pulse * 2.2, 0.0, TAU, arc_segs, idle_col, 1.8)
	else:
		draw_arc(Vector2.ZERO, 26.0, 0.0, TAU, arc_segs, Color(0.35, 0.76, 0.52, 0.45), 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if is_primary_objective and not is_completed and not active:
		var beacon_y := (-92.0 if spot_kind == "npc" else -82.0) + sin(_anim_time * 3.8 + _phase_offset) * 4.0
		var tri := PackedVector2Array([
			Vector2(-7.0, beacon_y - 9.0),
			Vector2(7.0, beacon_y - 9.0),
			Vector2(0.0, beacon_y + 1.0),
		])
		draw_colored_polygon(tri, Color("#FAD976"))
		draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color("#3A240C"), 1.6)


func _build_visual() -> void:
	_icon_rect = TextureRect.new()
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_rect.position = Vector2(-29, -54)
	_icon_rect.size = Vector2(58, 58)
	_icon_rect.pivot_offset = Vector2(29, 54)
	_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon_rect)

	var label_overlay := Node2D.new()
	label_overlay.name = "LabelOverlay"
	label_overlay.z_index = 6
	label_overlay.z_as_relative = false
	add_child(label_overlay)

	var title_pill := PanelContainer.new()
	title_pill.position = Vector2(-100, 10)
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
	label_overlay.add_child(title_pill)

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
	_prompt_label.position = Vector2(-54, -82)
	_prompt_label.size = Vector2(108, 24)
	_prompt_label.add_theme_stylebox_override("normal", prompt_sb)
	_prompt_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_prompt_label.add_theme_font_size_override("font_size", 12)
	_prompt_label.add_theme_color_override("font_color", Color("#FFF3C4"))
	_prompt_label.visible = false
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_overlay.add_child(_prompt_label)

	_status_badge = TextureRect.new()
	_status_badge.name = "StatusBadge"
	_status_badge.texture = AssetLoader.get_ui_icon("check_badge", Color("#5BE391"))
	_status_badge.position = Vector2(18, -56)
	_status_badge.size = Vector2(24, 24)
	_status_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_status_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_status_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_status_badge.visible = false
	_status_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_overlay.add_child(_status_badge)

	_click_btn = Button.new()
	_click_btn.position = Vector2(-38, -60)
	_click_btn.size = Vector2(76, 76)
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
	_click_btn.pressed.connect(_on_click_pressed)
	add_child(_click_btn)


func _on_click_pressed() -> void:
	if clicked.get_connections().is_empty():
		trigger()
	else:
		clicked.emit(spot_id)


func _refresh_visual() -> void:
	if _icon_rect == null:
		return
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if spot_kind == "npc":
		_icon_rect.position = Vector2(-29, -54)
		_icon_rect.size = Vector2(58, 58)
		_icon_rect.pivot_offset = Vector2(29, 54)
	else:
		_icon_rect.position = Vector2(-24, -46)
		_icon_rect.size = Vector2(48, 48)
		_icon_rect.pivot_offset = Vector2(24, 46)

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
		asset_path, Vector2i(64, 64), bg_col, AssetLoader.COLOR_GOLD, motif
	)
	var is_walk_sheet := (
		tex != null
		and tex.get_width() >= 96
		and tex.get_height() >= 128
		and (asset_path.contains("walk_") or absf(float(tex.get_width()) * 4.0 - float(tex.get_height()) * 3.0) <= 4.0)
	)
	if is_walk_sheet:
		var fw := maxi(1, int(tex.get_width() / 3))
		var fh := maxi(1, int(tex.get_height() / 4))
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(fw, 0, fw, fh)
		_icon_rect.texture = atlas
	else:
		_icon_rect.texture = tex

	_title_label.text = display_title
	if _status_badge != null:
		_status_badge.visible = is_completed
