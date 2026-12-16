extends CharacterBody2D
## Karakter pemain 2D reusable: gerak WASD/Panah + Klik-untuk-jalan (A* waypoints) + interaksi tombol E.
## Mendukung spritesheet 3x4 dinamis (>= 96x128) berporos kaki (0, 0) untuk Y-Sorting & Camera2D scrolling.

signal interact_requested(player_pos: Vector2)

@export var move_speed: float = 195.0
@export var sprint_speed: float = 275.0
@export var acceleration: float = 2200.0
@export var deceleration: float = 2400.0
@export var arena_bounds: Rect2 = Rect2(64, 115, 1152, 550)

var movement_locked: bool = false
var path_provider: Callable = Callable()
var surface_provider: Callable = Callable()
var wood_zones: Array[Rect2] = []

var _click_target: Vector2 = Vector2.ZERO
var _has_click_target: bool = false
var _nav_waypoints: PackedVector2Array = PackedVector2Array()
var _nav_index: int = 0
var _click_ripple_time: float = 0.0
var _stuck_timer: float = 0.0
var _dust_particles: Array[Dictionary] = []
var _dust_spawn_timer: float = 0.0
var _step_timer: float = 0.20
var _was_redraw_active: bool = false
var _sprite: Sprite2D
var _anim_sprite: AnimatedSprite2D
var _camera: Camera2D
var _facing: String = "down"
var _walk_sheet_path: String = "res://Assets/Characters/walk_ratu.png"


func _ready() -> void:
	# Game top-down: tidak ada lantai/langit-langit, gunakan mode gerak melayang
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_build_visual()


func _exit_tree() -> void:
	_dust_particles.clear()
	wood_zones.clear()
	_nav_waypoints = PackedVector2Array()
	path_provider = Callable()
	surface_provider = Callable()
	if _anim_sprite != null:
		_anim_sprite.sprite_frames = null


func set_walk_spritesheet(sheet_path: String) -> void:
	_walk_sheet_path = sheet_path
	if is_inside_tree():
		_apply_walk_visual()


func configure_camera(world_width: float, world_height: float) -> void:
	if _camera == null:
		_camera = Camera2D.new()
		_camera.name = "Camera2D"
		add_child(_camera)
	if world_width > 1280.5 or world_height > 720.5:
		_camera.enabled = true
		_camera.limit_left = 0
		_camera.limit_right = int(roundf(world_width))
		_camera.limit_top = 0
		_camera.limit_bottom = int(roundf(world_height))
		_camera.position_smoothing_enabled = true
		_camera.position_smoothing_speed = 8.0
		_camera.make_current()
	else:
		_camera.enabled = false


func set_move_target(world_pos: Vector2) -> void:
	if movement_locked:
		return
	var clamped := Vector2(
		clampf(world_pos.x, arena_bounds.position.x, arena_bounds.end.x),
		clampf(world_pos.y, arena_bounds.position.y, arena_bounds.end.y)
	)
	_click_target = clamped
	_has_click_target = true
	_click_ripple_time = 0.0
	_stuck_timer = 0.0
	_nav_waypoints = PackedVector2Array()
	_nav_index = 0

	if path_provider.is_valid():
		var computed: Variant = path_provider.call(global_position, clamped)
		if computed is PackedVector2Array:
			var pts: PackedVector2Array = computed
			if pts.size() > 0:
				_nav_waypoints = pts
				if _nav_waypoints.size() > 1 and global_position.distance_to(_nav_waypoints[0]) <= 14.0:
					_nav_index = 1
				_click_target = _nav_waypoints[_nav_waypoints.size() - 1]


func clear_move_target() -> void:
	_has_click_target = false
	_nav_waypoints = PackedVector2Array()
	_nav_index = 0
	velocity = Vector2.ZERO
	_step_timer = 0.20
	_update_animation()
	queue_redraw()


func set_character_label(text: String) -> void:
	var lbl := get_node_or_null("NameLabel") as Label
	if lbl != null:
		lbl.text = text


func _is_sprinting() -> bool:
	if InputMap.has_action("sprint") and Input.is_action_pressed("sprint"):
		return true
	return Input.is_physical_key_pressed(KEY_SHIFT)


func _physics_process(delta: float) -> void:
	_update_dust_particles(delta)
	if _has_click_target:
		_click_ripple_time += delta * 2.6
	if movement_locked:
		velocity = Vector2.ZERO
		_has_click_target = false
		_nav_waypoints = PackedVector2Array()
		_nav_index = 0
		_step_timer = 0.20
		_update_animation()
		var locked_redraw := not _dust_particles.is_empty()
		if locked_redraw:
			queue_redraw()
			_was_redraw_active = true
		elif _was_redraw_active:
			queue_redraw()
			_was_redraw_active = false
		return

	var sprinting: bool = _is_sprinting()
	var target_speed: float = sprint_speed if sprinting else move_speed
	var desired_velocity := Vector2.ZERO

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir.length_squared() > 0.01:
		_has_click_target = false
		_nav_waypoints = PackedVector2Array()
		_nav_index = 0
		desired_velocity = input_dir.normalized() * target_speed
	elif _has_click_target:
		if _nav_waypoints.size() > 0:
			while _nav_index < _nav_waypoints.size() and global_position.distance_to(_nav_waypoints[_nav_index]) <= 12.0:
				_nav_index += 1
			if _nav_index >= _nav_waypoints.size():
				_has_click_target = false
				_nav_waypoints = PackedVector2Array()
				_nav_index = 0
			else:
				var waypoint_diff := _nav_waypoints[_nav_index] - global_position
				desired_velocity = waypoint_diff.normalized() * target_speed
		else:
			var diff := _click_target - global_position
			if diff.length() <= 10.0:
				_has_click_target = false
			else:
				desired_velocity = diff.normalized() * target_speed

	var accel_rate: float = acceleration if desired_velocity.length_squared() > 0.01 else deceleration
	velocity = velocity.move_toward(desired_velocity, accel_rate * delta)

	var prev_pos := global_position
	move_and_slide()
	global_position.x = clampf(global_position.x, arena_bounds.position.x, arena_bounds.end.x)
	global_position.y = clampf(global_position.y, arena_bounds.position.y, arena_bounds.end.y)
	if _has_click_target:
		if global_position.distance_to(prev_pos) < 0.8 and get_slide_collision_count() > 0:
			_stuck_timer += delta
			if _stuck_timer >= 0.35:
				_has_click_target = false
				_nav_waypoints = PackedVector2Array()
				_nav_index = 0
				velocity = Vector2.ZERO
		else:
			_stuck_timer = 0.0

	var is_moving := velocity.length_squared() > 25.0
	if is_moving:
		var step_interval: float = 0.24 if sprinting else 0.33
		_step_timer += delta
		if _step_timer >= step_interval:
			_step_timer -= step_interval
			if DisplayServer.get_name() != "headless":
				AudioManager.play_step_sfx(_is_on_wood())
		if DisplayServer.get_name() != "headless":
			_dust_spawn_timer += delta
			if _dust_spawn_timer >= 0.09:
				_dust_spawn_timer = 0.0
				_spawn_dust_puff()
	else:
		_step_timer = 0.20

	_update_animation()
	var should_redraw := is_moving or _has_click_target or not _dust_particles.is_empty()
	if should_redraw:
		queue_redraw()
		_was_redraw_active = true
	elif _was_redraw_active:
		queue_redraw()
		_was_redraw_active = false


func _is_on_wood() -> bool:
	if surface_provider.is_valid():
		var res: Variant = surface_provider.call(global_position)
		if res is bool:
			return bool(res)
	for wz in wood_zones:
		if wz.has_point(global_position):
			return true
	return false


func _update_dust_particles(delta: float) -> void:
	if _dust_particles.is_empty():
		return
	var kept: Array[Dictionary] = []
	for p in _dust_particles:
		var life := float(p.get("life", 0.0)) - delta
		if life <= 0.0:
			continue
		var pos_v: Variant = p.get("pos", Vector2.ZERO)
		var vel_v: Variant = p.get("vel", Vector2.ZERO)
		var pos: Vector2 = pos_v if pos_v is Vector2 else Vector2.ZERO
		var vel: Vector2 = vel_v if vel_v is Vector2 else Vector2.ZERO
		p["life"] = life
		p["pos"] = pos + vel * delta
		kept.append(p)
	_dust_particles = kept


func _spawn_dust_puff() -> void:
	var on_wood := _is_on_wood()
	if _dust_particles.size() >= 18:
		_dust_particles.remove_at(0)
	var dust_col := Color(0.88, 0.77, 0.56, 0.44) if on_wood else Color(0.75, 0.65, 0.48, 0.42)
	var drift_x := randf_range(-14.0, 14.0)
	var drift_y := randf_range(-16.0, -5.0)
	_dust_particles.append({
		"pos": global_position + Vector2(randf_range(-6.0, 6.0), 1.0),
		"vel": Vector2(drift_x, drift_y),
		"radius": randf_range(2.2, 4.0),
		"life": 0.36,
		"max_life": 0.36,
		"color": dust_col,
	})


func _unhandled_input(event: InputEvent) -> void:
	if movement_locked:
		return
	if event.is_action_pressed("interact"):
		interact_requested.emit(global_position)
		get_viewport().set_input_as_handled()


func _update_animation() -> void:
	if _anim_sprite == null or not _anim_sprite.visible:
		return
	var moving := velocity.length_squared() > 4.0
	if moving:
		if absf(velocity.x) >= absf(velocity.y):
			_facing = "right" if velocity.x > 0.0 else "left"
		else:
			_facing = "down" if velocity.y > 0.0 else "up"
	var anim_name := ("walk_" if moving else "idle_") + _facing
	_anim_sprite.speed_scale = 1.35 if (moving and _is_sprinting()) else 1.0
	if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(anim_name):
		if _anim_sprite.animation != anim_name or not _anim_sprite.is_playing():
			_anim_sprite.play(anim_name)


func _draw() -> void:
	# Bayangan kaki elips lembut di poros (0, 2)
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.46))
	draw_circle(Vector2.ZERO, 16.0, Color(0.04, 0.03, 0.02, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Jejak partikel debu langkah kaki
	for p in _dust_particles:
		var pos_v: Variant = p.get("pos", Vector2.ZERO)
		var pos: Vector2 = pos_v if pos_v is Vector2 else Vector2.ZERO
		var col_v: Variant = p.get("color", Color.WHITE)
		var col: Color = col_v if col_v is Color else Color.WHITE
		var life := float(p.get("life", 0.0))
		var max_life := maxf(0.01, float(p.get("max_life", 0.36)))
		var ratio := clampf(life / max_life, 0.0, 1.0)
		var radius := float(p.get("radius", 3.0)) * (0.6 + 0.4 * ratio)
		draw_circle(pos - global_position, radius, Color(col.r, col.g, col.b, col.a * ratio))

	# Penanda ripple tujuan klik yang berdenyut lembut di tanah
	if _has_click_target and not movement_locked:
		var local_target := _click_target - global_position
		var phase := fmod(_click_ripple_time, 1.0)
		var outer_r := 8.0 + phase * 18.0
		var outer_a := (1.0 - phase) * 0.85
		draw_arc(local_target, outer_r, 0.0, TAU, 28, Color(0.95, 0.80, 0.45, outer_a), 2.2)
		draw_arc(local_target, 7.0, 0.0, TAU, 20, AssetLoader.COLOR_GOLD, 2.0)
		draw_circle(local_target, 3.0, Color(0.96, 0.88, 0.65, 0.9))


func _build_visual() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		col.position = Vector2(0, -2)
		var shape := CircleShape2D.new()
		shape.radius = 10.0
		col.shape = shape
		add_child(col)

	_anim_sprite = AnimatedSprite2D.new()
	_anim_sprite.name = "AnimatedSprite2D"
	_anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_anim_sprite.position = Vector2(0, -27)
	_anim_sprite.visible = false
	add_child(_anim_sprite)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.position = Vector2(0, -27)
	add_child(_sprite)

	_apply_walk_visual()

	var name_lbl := Label.new()
	name_lbl.name = "NameLabel"
	name_lbl.text = "Ratu Kalinyamat"
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.position = Vector2(-90, -74)
	name_lbl.size = Vector2(180, 24)
	name_lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color("#F5DFAA"))
	name_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03, 0.95))
	name_lbl.add_theme_constant_override("outline_size", 4)
	add_child(name_lbl)


func _apply_walk_visual() -> void:
	if _anim_sprite == null or _sprite == null:
		return
	var sheet_tex: Texture2D = null
	if not _walk_sheet_path.is_empty() and ResourceLoader.exists(_walk_sheet_path):
		sheet_tex = load(_walk_sheet_path) as Texture2D

	if sheet_tex != null and sheet_tex.get_width() >= 96 and sheet_tex.get_height() >= 128:
		var fw := maxi(1, int(sheet_tex.get_width() / 3))
		var fh := maxi(1, int(sheet_tex.get_height() / 4))
		var s := 58.0 / float(fh)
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
			frames.add_frame(idle_anim, _make_atlas_frame(sheet_tex, 1, row, fw, fh))

			var walk_anim := "walk_" + dir_name
			frames.add_animation(walk_anim)
			frames.set_animation_speed(walk_anim, 7.5)
			frames.set_animation_loop(walk_anim, true)
			for col in [0, 1, 2, 1]:
				frames.add_frame(walk_anim, _make_atlas_frame(sheet_tex, col, row, fw, fh))

		_anim_sprite.sprite_frames = frames
		_anim_sprite.visible = true
		_anim_sprite.play("idle_" + _facing)
		_sprite.visible = false
		return

	# Fallback ke gambar statis / placeholder jika walk sheet tidak tersedia
	_anim_sprite.visible = false
	_sprite.visible = true
	_sprite.position = Vector2(0, -27)
	var player_tex := AssetLoader.load_texture_or_placeholder(
		"res://Assets/Characters/player_ratu.png",
		Vector2i(64, 64),
		AssetLoader.COLOR_TERRACOTTA,
		AssetLoader.COLOR_GOLD,
		"player"
	)
	_sprite.texture = player_tex
	var tex_size := player_tex.get_size()
	if tex_size.x > 0.0 and tex_size.y > 0.0:
		var factor := 58.0 / maxf(tex_size.x, tex_size.y)
		_sprite.scale = Vector2(factor, factor)


func _make_atlas_frame(sheet: Texture2D, col: int, row: int, fw: int, fh: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(col * fw, row * fh, fw, fh)
	return atlas
