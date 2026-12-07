extends Node2D
class_name BaseLevelArena
## Kelas dasar arena 2D untuk Level 1, 2, dan 3.
## Mengelola latar scrolling horizontal (2160x720), HUD, pemain beranimasi 4 arah,
## daftar InteractableSpot, klik-untuk-jalan, dan modal tantangan/selesai level.

const HUD_SCENE := preload("res://Scenes/UI/GameplayHUD.tscn")
const PLAYER_SCENE := preload("res://Scenes/Characters/Player.tscn")
const SPOT_SCENE := preload("res://Scenes/Interactables/InteractableSpot.tscn")
const INTERACT_RADIUS := 135.0

var level_number: int = 1
var level_title: String = ""
var bg_asset_path: String = ""
var arena_floor_color: Color = Color("#342116")
var arena_accent_color: Color = AssetLoader.COLOR_TERRACOTTA
var world_width: float = 1280.0
var world_height: float = 720.0
var _has_bg_texture: bool = false

var hud: CanvasLayer
var player: CharacterBody2D
var spots: Dictionary = {}
var archives_data: Dictionary = {}

var _challenge_layer: CanvasLayer
var _active_challenge: Node = null
var _complete_overlay: Control = null
var _ambient_motes: Array[Dictionary] = []
var _ambient_overlay: Node2D = null
var _ambient_time: float = 0.0
var _compass_layer: CanvasLayer = null
var _compass_pill: PanelContainer = null
var _compass_label: Label = null


func _exit_tree() -> void:
	if GameManager.score_changed.is_connected(_on_arena_score_changed):
		GameManager.score_changed.disconnect(_on_arena_score_changed)


func init_arena(
	p_level_num: int,
	p_title: String,
	p_bg_path: String,
	p_floor: Color,
	p_accent: Color,
	player_start: Vector2,
	walk_bounds: Rect2 = Rect2(),
	player_walk_sheet: String = "res://Assets/Characters/walk_ratu.png"
) -> void:
	level_number = p_level_num
	level_title = p_title
	bg_asset_path = p_bg_path
	arena_floor_color = p_floor
	arena_accent_color = p_accent

	MissionManager.start_level_missions(level_number)
	AudioManager.play_bgm("bgm_level%d" % level_number)

	_setup_background()

	var start_pos := player_start
	var start_marker := get_node_or_null("PlayerStart") as Node2D
	if start_marker != null:
		start_pos = start_marker.position
		start_marker.visible = false
		start_marker.queue_free()

	player = PLAYER_SCENE.instantiate()
	player.position = start_pos
	if walk_bounds.size.x > 0.0 and walk_bounds.size.y > 0.0:
		player.arena_bounds = walk_bounds
	else:
		player.arena_bounds = Rect2(64, 115, maxf(1152.0, world_width - 128.0), 550)
	player.interact_requested.connect(_on_player_interact_requested)
	add_child(player)
	player.set_walk_spritesheet(player_walk_sheet)
	player.configure_camera(world_width, world_height)
	player.z_index = 5

	hud = HUD_SCENE.instantiate()
	add_child(hud)
	hud.set_level_title(level_title)

	_challenge_layer = CanvasLayer.new()
	_challenge_layer.name = "ChallengeLayer"
	_challenge_layer.layer = 45
	add_child(_challenge_layer)

	if not GameManager.score_changed.is_connected(_on_arena_score_changed):
		GameManager.score_changed.connect(_on_arena_score_changed)
	_init_ambient_motes()
	_init_objective_compass()

	queue_redraw()


func _init_ambient_motes() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_ambient_motes.clear()
	for i in range(28):
		var seed_v := float((i * 73 + level_number * 31) % 997) / 997.0
		var seed_y := float((i * 151 + level_number * 19) % 991) / 991.0
		_ambient_motes.append({
			"x": seed_v * world_width,
			"y": 90.0 + seed_y * maxf(560.0, world_height - 140.0),
			"vx": 12.0 + fmod(seed_v * 37.0, 18.0),
			"vy": -6.0 + fmod(seed_y * 23.0, 12.0),
			"r": 1.6 + fmod(seed_v * 11.0, 2.4),
			"phase": seed_v * TAU,
		})
	_ambient_overlay = Node2D.new()
	_ambient_overlay.name = "AmbientMotes"
	_ambient_overlay.z_index = 8
	_ambient_overlay.draw.connect(_draw_ambient_motes)
	add_child(_ambient_overlay)


func _draw_ambient_motes() -> void:
	if _ambient_overlay == null:
		return
	var base_col := Color(0.98, 0.90, 0.65)
	if level_number == 2:
		base_col = Color(0.85, 0.96, 0.98)
	elif level_number == 3:
		base_col = Color(0.98, 0.78, 0.45)
	for m in _ambient_motes:
		var a := 0.18 + 0.28 * (0.5 + 0.5 * sin(_ambient_time * 1.9 + float(m["phase"])))
		_ambient_overlay.draw_circle(Vector2(float(m["x"]), float(m["y"])), float(m["r"]), Color(base_col.r, base_col.g, base_col.b, a))


func _on_arena_score_changed(_new_score: int, delta: int, _reason: String) -> void:
	if delta <= 0 or player == null or DisplayServer.get_name() == "headless":
		return
	spawn_floating_text("+%d Poin!" % delta, player.global_position + Vector2(0, -68), Color("#F9DF8C"))


func spawn_floating_text(text_str: String, world_pos: Vector2, col: Color = AssetLoader.COLOR_GOLD) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var lbl := Label.new()
	lbl.text = text_str
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.position = world_pos - Vector2(70, 14)
	lbl.size = Vector2(140, 28)
	lbl.z_index = 20
	lbl.add_theme_font_override("font", AssetLoader.get_font_display(true))
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.95))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 46.0, 1.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 1.05).set_delay(0.30)
	tw.chain().tween_callback(func():
		if is_instance_valid(lbl):
			lbl.queue_free()
	)


func is_interaction_locked() -> bool:
	return (
		DialogueManager.is_dialogue_active()
		or (hud != null and bool(hud.call("is_any_overlay_open")))
		or _active_challenge != null
		or (_complete_overlay != null and _complete_overlay.visible)
	)


func _process(delta: float) -> void:
	if _ambient_overlay != null and not _ambient_motes.is_empty():
		_ambient_time += delta
		var mote_h := maxf(560.0, world_height - 140.0)
		for m in _ambient_motes:
			m["x"] = fposmod(float(m["x"]) + float(m["vx"]) * delta, world_width)
			m["y"] = 90.0 + fposmod(float(m["y"]) - 90.0 + float(m["vy"]) * delta, mote_h)
		_ambient_overlay.queue_redraw()

	if player == null:
		return
	var locked: bool = is_interaction_locked()
	player.movement_locked = locked

	for spot_id in spots.keys():
		var spot: Node2D = spots[spot_id]
		if is_instance_valid(spot):
			var dist := player.global_position.distance_to(spot.global_position)
			spot.set_player_near(dist <= INTERACT_RADIUS and not locked)

	_update_objective_compass(locked)


func _unhandled_input(event: InputEvent) -> void:
	if player == null or is_interaction_locked():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if event.position.y > 76.0:
			var click_pos: Vector2 = get_global_mouse_position()
			player.set_move_target(click_pos)


func spawn_spot(spot_id: String, title: String, kind: String, pos: Vector2, asset_path: String = "") -> Node2D:
	var final_pos := pos
	var editor_marker := get_node_or_null("Spots/" + spot_id) as Node2D
	if editor_marker != null:
		final_pos = editor_marker.position
		editor_marker.visible = false
		editor_marker.queue_free()

	var spot := SPOT_SCENE.instantiate()
	spot.position = final_pos
	spot.z_index = 3
	spot.setup(spot_id, title, kind, asset_path)
	spot.interacted.connect(_handle_spot_interacted)
	add_child(spot)
	spots[spot_id] = spot
	return spot


func _handle_spot_interacted(spot_id: String) -> void:
	if is_interaction_locked():
		return
	_on_spot_interacted(spot_id)


func mark_spot_completed(spot_id: String) -> void:
	if spots.has(spot_id) and is_instance_valid(spots[spot_id]):
		spots[spot_id].set_completed(true)


func load_archives_from_json(json_path: String) -> void:
	var data: Variant = AssetLoader.load_json_file(json_path)
	archives_data.clear()
	if data is Dictionary and data.get("archives") is Array:
		for item in data["archives"]:
			if item is Dictionary and item.has("id"):
				archives_data[str(item["id"])] = item


func trigger_archive(archive_id: String) -> void:
	if not archives_data.has(archive_id):
		return
	var entry: Dictionary = archives_data[archive_id]
	var gained := GameManager.record_archive(archive_id, entry)
	mark_spot_completed(archive_id)
	hud.show_archive_popup(entry, gained)


func open_challenge_scene(scene_path: String, on_completed: Callable) -> void:
	if _active_challenge != null:
		return
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("[BaseLevelArena] Gagal memuat scene tantangan: %s" % scene_path)
		return
	var instance := packed.instantiate()
	_active_challenge = instance
	_challenge_layer.add_child(instance)
	if instance.has_signal("challenge_completed"):
		instance.challenge_completed.connect(func(success: bool):
			if is_instance_valid(_active_challenge):
				_active_challenge.queue_free()
			_active_challenge = null
			if success and on_completed.is_valid():
				on_completed.call()
		)
	if instance.has_signal("challenge_closed"):
		instance.challenge_closed.connect(func():
			if is_instance_valid(_active_challenge):
				_active_challenge.queue_free()
			_active_challenge = null
		)


func show_level_complete_modal(heading: String, summary_text: String, badge_name: String, next_scene: String, next_btn_text: String) -> void:
	if _complete_overlay != null:
		_complete_overlay.queue_free()

	_complete_overlay = Control.new()
	_complete_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_complete_overlay.theme = AssetLoader.build_theme()
	_challenge_layer.add_child(_complete_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.03, 0.02, 0.78)
	_complete_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_complete_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(660, 390)
	card.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(28, 8))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	var h := Label.new()
	h.text = heading
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_override("font", AssetLoader.get_font_display(true))
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", Color("#F5DFAA"))
	vbox.add_child(h)

	if not badge_name.is_empty():
		var b := Label.new()
		b.text = "★ Lencana Kehormatan: %s ★" % badge_name
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_override("font", AssetLoader.get_font_display(false))
		b.add_theme_font_size_override("font_size", 17)
		b.add_theme_color_override("font_color", Color("#F9D877"))
		vbox.add_child(b)

	var body := Label.new()
	body.text = summary_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
	body.add_theme_font_size_override("font_size", 16)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(body)

	var score_info := Label.new()
	score_info.text = "Total Skor Saat Ini: %d Poin  •  Arsip Terkumpul: %d / 9" % [GameManager.total_score, GameManager.get_archive_count()]
	score_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_info.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM_DARK)
	vbox.add_child(score_info)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	var menu_btn := Button.new()
	menu_btn.text = "Menu Utama"
	menu_btn.custom_minimum_size = Vector2(150, 44)
	menu_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD_MUTED))
	menu_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)
	)
	btn_row.add_child(menu_btn)

	var next_btn := Button.new()
	next_btn.text = next_btn_text
	next_btn.custom_minimum_size = Vector2(230, 44)
	next_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	next_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	next_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		SceneManager.change_scene(next_scene)
	)
	btn_row.add_child(next_btn)


func _on_player_interact_requested(player_pos: Vector2) -> void:
	var best_spot: Node2D = null
	var best_dist := INTERACT_RADIUS
	for spot_id in spots.keys():
		var spot: Node2D = spots[spot_id]
		if is_instance_valid(spot):
			var d := player_pos.distance_to(spot.global_position)
			if d <= best_dist:
				best_dist = d
				best_spot = spot
	if best_spot != null:
		best_spot.trigger()


func _on_spot_interacted(_spot_id: String) -> void:
	# Di-override oleh setiap Level Controller
	pass


func get_primary_objective_spot_id() -> String:
	# Di-override oleh setiap Level Controller untuk kompas penunjuk misi off-screen
	return ""


func _init_objective_compass() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_compass_layer = CanvasLayer.new()
	_compass_layer.name = "ObjectiveCompassLayer"
	_compass_layer.layer = 25
	add_child(_compass_layer)

	_compass_pill = PanelContainer.new()
	_compass_pill.visible = false
	_compass_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.09, 0.90)
	sb.border_color = Color("#E8C46A")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 5
	_compass_pill.add_theme_stylebox_override("panel", sb)
	_compass_layer.add_child(_compass_pill)

	_compass_label = Label.new()
	_compass_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_compass_label.add_theme_font_size_override("font_size", 13)
	_compass_label.add_theme_color_override("font_color", Color("#FFF3CC"))
	_compass_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_compass_pill.add_child(_compass_label)


func _update_objective_compass(locked: bool) -> void:
	if _compass_pill == null or _compass_label == null:
		return
	if locked:
		_compass_pill.visible = false
		return
	var target_id := get_primary_objective_spot_id()
	if target_id.is_empty() or not spots.has(target_id) or not is_instance_valid(spots[target_id]):
		_compass_pill.visible = false
		return
	var target_spot: Node2D = spots[target_id]
	var canvas_xform := get_viewport().get_canvas_transform()
	var screen_pos := canvas_xform * target_spot.global_position
	var vp_size := get_viewport_rect().size
	# Jika target sudah tampak di dalam layar (di bawah HUD 82px), sembunyikan panah tepi
	if screen_pos.x >= 56.0 and screen_pos.x <= vp_size.x - 56.0 and screen_pos.y >= 92.0 and screen_pos.y <= vp_size.y - 44.0:
		_compass_pill.visible = false
		return

	var center := Vector2(vp_size.x * 0.5, vp_size.y * 0.5 + 32.0)
	var dir := (screen_pos - center).normalized()
	var arrow := "▶"
	if absf(dir.x) > absf(dir.y) * 1.4:
		arrow = "▶" if dir.x > 0.0 else "◀"
	elif absf(dir.y) > absf(dir.x) * 1.4:
		arrow = "▼" if dir.y > 0.0 else "▲"
	else:
		if dir.x > 0.0 and dir.y < 0.0:
			arrow = "↗"
		elif dir.x < 0.0 and dir.y < 0.0:
			arrow = "↖"
		elif dir.x > 0.0 and dir.y > 0.0:
			arrow = "↘"
		else:
			arrow = "↙"

	var short_title := str(target_spot.get("display_title")).replace("\n", " ")
	if short_title.length() > 26:
		short_title = short_title.substr(0, 25) + "…"
	_compass_label.text = "%s %s" % [arrow, short_title]
	_compass_pill.visible = true
	var pill_size := _compass_pill.get_combined_minimum_size()
	var clamped_x := clampf(screen_pos.x - pill_size.x * 0.5, 16.0, vp_size.x - pill_size.x - 16.0)
	var clamped_y := clampf(screen_pos.y - pill_size.y * 0.5, 86.0, vp_size.y - pill_size.y - 16.0)
	_compass_pill.position = Vector2(clamped_x, clamped_y)


func _setup_background() -> void:
	_has_bg_texture = false
	world_width = 1280.0
	world_height = 720.0
	var existing_bg := get_node_or_null("ArenaBackground") as Sprite2D
	if existing_bg != null and existing_bg.texture != null:
		var ex_size := existing_bg.texture.get_size()
		if ex_size.x > 0.0 and ex_size.y > 0.0:
			world_width = maxf(1280.0, ex_size.x * absf(existing_bg.scale.x))
			world_height = maxf(720.0, ex_size.y * absf(existing_bg.scale.y))
		_has_bg_texture = true
		return
	if not bg_asset_path.is_empty() and ResourceLoader.exists(bg_asset_path):
		var tex := load(bg_asset_path) as Texture2D
		if tex != null:
			var sprite := Sprite2D.new()
			sprite.name = "ArenaBackground"
			sprite.texture = tex
			sprite.centered = false
			sprite.position = Vector2.ZERO
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var tex_size := tex.get_size()
			if tex_size.x > 0.0 and tex_size.y > 0.0:
				var scale_y := 720.0 / tex_size.y
				var scaled_w := tex_size.x * scale_y
				if scaled_w >= 1280.0:
					sprite.scale = Vector2(scale_y, scale_y)
					world_width = scaled_w
				else:
					sprite.scale = Vector2(1280.0 / tex_size.x, scale_y)
					world_width = 1280.0
			sprite.z_index = -10
			add_child(sprite)
			_has_bg_texture = true


func _draw() -> void:
	if _has_bg_texture:
		return
	# Latar Relief Mantingan prosedural hanya jika bg_levelX.png belum tersedia
	draw_rect(Rect2(0, 0, 1280, 720), arena_floor_color)
	draw_rect(Rect2(36, 90, 1208, 594), arena_floor_color.lightened(0.08))
	draw_rect(Rect2(36, 90, 1208, 594), AssetLoader.COLOR_GOLD, false, 3.0)
	draw_rect(Rect2(80, 355, 1120, 56), arena_accent_color.darkened(0.45))
	draw_rect(Rect2(610, 130, 60, 500), arena_accent_color.darkened(0.45))
	for corner in [Vector2(66, 120), Vector2(1214, 120), Vector2(66, 654), Vector2(1214, 654)]:
		draw_circle(corner, 12.0, AssetLoader.COLOR_GOLD)
		draw_circle(corner, 6.0, arena_accent_color)
