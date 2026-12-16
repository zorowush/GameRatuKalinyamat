extends Node2D
class_name AmbientNPC
## NPC figuran hidup yang berjalan menyusuri patroli waypoint dengan animasi 3x4,
## berhenti & menoleh ke pemain pada jarak <= 92 px, serta menampilkan dialog singkat non-blocking.

var npc_title: String = "Warga"
var sheet_path: String = ""
var waypoints: Array[Vector2] = []
var barks: Array[String] = []
var player_ref: Node2D = null
var move_speed: float = 78.0

var _waypoint_idx: int = 0
var _pause_timer: float = 0.0
var _facing: String = "down"
var _anim_sprite: AnimatedSprite2D = null
var _fallback_sprite: Sprite2D = null
var _name_label: Label = null
var _bark_panel: PanelContainer = null
var _bark_label: Label = null
var _bark_timer: float = 0.0
var _bark_cooldown: float = 0.0
var _bark_idx: int = 0
var _was_near_player: bool = false


func setup_npc(
	p_title: String,
	p_sheet: String,
	p_waypoints: Array[Vector2],
	p_barks: Array[String],
	p_player: Node2D = null,
	p_speed: float = 78.0
) -> void:
	npc_title = p_title
	sheet_path = p_sheet
	waypoints = p_waypoints.duplicate()
	barks = p_barks.duplicate()
	player_ref = p_player
	move_speed = maxf(10.0, p_speed)
	if not waypoints.is_empty():
		position = waypoints[0]
		_waypoint_idx = 1 if waypoints.size() > 1 else 0
	if is_inside_tree():
		_apply_visual()


func _ready() -> void:
	_build_visual()
	_apply_visual()


func _exit_tree() -> void:
	waypoints.clear()
	barks.clear()
	player_ref = null
	if _anim_sprite != null:
		_anim_sprite.sprite_frames = null


func _process(delta: float) -> void:
	if _bark_timer > 0.0:
		_bark_timer -= delta
		if _bark_timer <= 0.0 and _bark_panel != null:
			_bark_panel.visible = false
	if _bark_cooldown > 0.0:
		_bark_cooldown -= delta

	var near_player := false
	if player_ref != null and is_instance_valid(player_ref):
		var to_player := player_ref.global_position - global_position
		if to_player.length() <= 92.0:
			near_player = true
			_face_vector(to_player)
			_play_anim(false)
			if not _was_near_player and _bark_cooldown <= 0.0 and not barks.is_empty():
				_show_next_bark()
	_was_near_player = near_player

	if near_player:
		return

	if _pause_timer > 0.0:
		_pause_timer -= delta
		_play_anim(false)
		return

	if waypoints.size() >= 2:
		var target := waypoints[_waypoint_idx]
		var diff := target - position
		var dist := diff.length()
		if dist <= 6.0:
			position = target
			_waypoint_idx = (_waypoint_idx + 1) % waypoints.size()
			_pause_timer = 1.15
			_play_anim(false)
		else:
			var step := minf(dist, move_speed * delta)
			var dir := diff / dist
			position += dir * step
			_face_vector(dir)
			_play_anim(true)
	else:
		_play_anim(false)


func _face_vector(v: Vector2) -> void:
	if v.length_squared() < 0.001:
		return
	if absf(v.x) >= absf(v.y):
		_facing = "right" if v.x > 0.0 else "left"
	else:
		_facing = "down" if v.y > 0.0 else "up"


func _play_anim(moving: bool) -> void:
	if _anim_sprite == null or not _anim_sprite.visible or _anim_sprite.sprite_frames == null:
		return
	var anim_name := ("walk_" if moving else "idle_") + _facing
	if _anim_sprite.sprite_frames.has_animation(anim_name):
		if _anim_sprite.animation != anim_name or not _anim_sprite.is_playing():
			_anim_sprite.play(anim_name)


func _show_next_bark() -> void:
	if _bark_panel == null or _bark_label == null or barks.is_empty():
		return
	var text_line: String = barks[_bark_idx % barks.size()]
	_bark_idx = (_bark_idx + 1) % barks.size()
	_bark_label.text = text_line
	_bark_panel.visible = true
	_bark_timer = 3.4
	_bark_cooldown = 9.0
	call_deferred("_reposition_bark_panel")


func _reposition_bark_panel() -> void:
	if _bark_panel == null or not is_instance_valid(_bark_panel):
		return
	var sz := _bark_panel.get_combined_minimum_size()
	var w := maxf(160.0, sz.x)
	var h := maxf(32.0, sz.y)
	_bark_panel.position = Vector2(-w * 0.5, -62.0 - h)


func _draw() -> void:
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.46))
	draw_circle(Vector2.ZERO, 15.0, Color(0.04, 0.03, 0.02, 0.42))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _build_visual() -> void:
	_anim_sprite = AnimatedSprite2D.new()
	_anim_sprite.name = "AnimatedSprite2D"
	_anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_anim_sprite.position = Vector2(0, -27)
	_anim_sprite.visible = false
	add_child(_anim_sprite)

	_fallback_sprite = Sprite2D.new()
	_fallback_sprite.name = "FallbackSprite"
	_fallback_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fallback_sprite.position = Vector2(0, -27)
	_fallback_sprite.visible = false
	add_child(_fallback_sprite)

	_name_label = Label.new()
	_name_label.name = "NameLabel"
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.position = Vector2(-85, 8)
	_name_label.size = Vector2(170, 22)
	_name_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_name_label.add_theme_font_size_override("font_size", 11)
	_name_label.add_theme_color_override("font_color", Color("#EFE2C4"))
	_name_label.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.92))
	_name_label.add_theme_constant_override("outline_size", 3)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name_label)

	_bark_panel = PanelContainer.new()
	_bark_panel.name = "BarkPill"
	_bark_panel.visible = false
	_bark_panel.z_index = 2
	_bark_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.09, 0.93)
	sb.border_color = AssetLoader.COLOR_GOLD
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 6
	_bark_panel.add_theme_stylebox_override("panel", sb)
	add_child(_bark_panel)

	_bark_label = Label.new()
	_bark_label.custom_minimum_size = Vector2(180, 0)
	_bark_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bark_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bark_label.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	_bark_label.add_theme_font_size_override("font_size", 12)
	_bark_label.add_theme_color_override("font_color", Color("#FFF6DF"))
	_bark_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bark_panel.add_child(_bark_label)


func _apply_visual() -> void:
	if _name_label != null:
		_name_label.text = npc_title
	if _anim_sprite == null or _fallback_sprite == null:
		return

	var tex: Texture2D = null
	if not sheet_path.is_empty() and ResourceLoader.exists(sheet_path):
		tex = load(sheet_path) as Texture2D

	if tex != null and tex.get_width() >= 96 and tex.get_height() >= 128:
		var fw := maxi(1, int(tex.get_width() / 3))
		var fh := maxi(1, int(tex.get_height() / 4))
		var s := 56.0 / float(fh)
		_anim_sprite.position = Vector2(0, -27)
		_anim_sprite.scale = Vector2(s, s)

		var frames := SpriteFrames.new()
		var dirs: Array[String] = ["down", "left", "right", "up"]
		for row in range(4):
			var dir_name: String = dirs[row]
			var idle_anim := "idle_" + dir_name
			frames.add_animation(idle_anim)
			frames.set_animation_speed(idle_anim, 1.0)
			frames.set_animation_loop(idle_anim, true)
			frames.add_frame(idle_anim, _make_atlas(tex, 1, row, fw, fh))

			var walk_anim := "walk_" + dir_name
			frames.add_animation(walk_anim)
			frames.set_animation_speed(walk_anim, 6.5)
			frames.set_animation_loop(walk_anim, true)
			for col in [0, 1, 2, 1]:
				frames.add_frame(walk_anim, _make_atlas(tex, col, row, fw, fh))

		_anim_sprite.sprite_frames = frames
		_anim_sprite.visible = true
		_anim_sprite.play("idle_" + _facing)
		_fallback_sprite.visible = false
		return

	_anim_sprite.visible = false
	_fallback_sprite.visible = true
	_fallback_sprite.position = Vector2(0, -27)
	var fb := AssetLoader.load_texture_or_placeholder(
		sheet_path, Vector2i(48, 48), AssetLoader.COLOR_SEA_TEAL, AssetLoader.COLOR_GOLD, "crown"
	)
	_fallback_sprite.texture = fb


func _make_atlas(sheet: Texture2D, col: int, row: int, fw: int, fh: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(col * fw, row * fh, fw, fh)
	return atlas
