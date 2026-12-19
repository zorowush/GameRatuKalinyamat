extends Node
## Sutradara Trailer Demonstrasi Otomatis (1280x720, 30 FPS, 76.0 detik / 2280 frame).
## Dijalankan lewat Godot Movie Maker (--write-movie --fixed-fps 30) untuk merekam
## fitur nyata permainan secara mulus tanpa mengganggu save pengguna.

const TRAILER_SAVE_PATH := "user://trailer_temp_save.json"
const DURATION_SECONDS := 76.0

const BG_DEMAK_PATH := "res://Assets/UI/MainMenu/bg_demak_senja.png"
const LOGO_PATH := "res://Assets/UI/MainMenu/logo_jejak_sang_ratu.png"
const LOTUS_PATH := "res://Assets/UI/MainMenu/lambang_teratai.png"
const CORNER_PATH := "res://Assets/UI/MainMenu/ukiran_sudut_jawa.png"

const SCENE_MAIN_MENU := "res://Scenes/Main/MainMenu.tscn"
const SCENE_CUTSCENE := "res://Scenes/Main/OpeningCutscene.tscn"
const SCENE_LEVEL1 := "res://Scenes/Levels/Level1/Level1.tscn"
const SCENE_LEVEL2 := "res://Scenes/Levels/Level2/Level2.tscn"
const SCENE_LEVEL3 := "res://Scenes/Levels/Level3/Level3.tscn"
const SCENE_ENDING := "res://Scenes/UI/EndingScreen.tscn"

const CHALLENGE_CHRONO := "res://Scenes/Challenges/ChronologyPuzzle.tscn"
const CHALLENGE_TRADE := "res://Scenes/Challenges/CommendaTradeGame.tscn"
const CHALLENGE_SPICE := "res://Scenes/Challenges/SpiceCatchGame.tscn"
const CHALLENGE_EXPEDITION := "res://Scenes/Challenges/ExpeditionStrategyGame.tscn"
const CHALLENGE_QUIZ := "res://Scenes/Challenges/HeritageQuizGame.tscn"

var _stage_root: Node
var _current_stage: Node = null
var _overlay_layer: CanvasLayer

var _title_card_root: Control
var _title_logo: TextureRect
var _title_logo_base_y: float = 0.0
var _title_badge_icon: TextureRect
var _title_heading: Label
var _title_sub: Label
var _title_meta_panel: PanelContainer
var _title_meta_label: Label
var _title_credits_label: Label

var _caption_panel: PanelContainer
var _caption_title: Label
var _caption_body: Label
var _fade_curtain: ColorRect

var _elapsed: float = 0.0
var _cue_done: Dictionary = {}
var _spice_ai_active: bool = false


func _ready() -> void:
	GameManager.save_path_override = TRAILER_SAVE_PATH
	GameManager.reset_progress()
	# Nonaktifkan audio runtime agar Movie Maker fokus merender visual bersih (audio di-master via FFmpeg)
	AudioManager.stop_bgm()

	_stage_root = Node.new()
	_stage_root.name = "StageRoot"
	add_child(_stage_root)

	_build_overlay_ui()
	_show_intro_card()


func _exit_tree() -> void:
	if is_inside_tree():
		get_tree().paused = false
	DialogueManager.close_dialogue(false)
	_clear_stage()
	GameManager.save_path_override = ""
	var abs_temp := ProjectSettings.globalize_path(TRAILER_SAVE_PATH)
	if FileAccess.file_exists(abs_temp):
		DirAccess.remove_absolute(abs_temp)


func _build_overlay_ui() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.name = "TrailerOverlayLayer"
	_overlay_layer.layer = 100
	add_child(_overlay_layer)

	# 1. Kartu Intro / Outro
	_title_card_root = Control.new()
	_title_card_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_card_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(_title_card_root)

	var bg_tex := _load_tex(BG_DEMAK_PATH)
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = bg_tex
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_card_root.add_child(bg)

	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.09, 0.08, 0.68)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_card_root.add_child(scrim)

	_add_corner_ornaments(_title_card_root)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_card_root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(900, 470)
	card.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.08, 0.14, 0.12, 0.88), AssetLoader.COLOR_GOLD, 14, 2, 30))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(vbox)

	_title_logo = TextureRect.new()
	_title_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_logo.custom_minimum_size = Vector2(460, 140)
	_title_logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_title_logo.texture = _load_tex(LOGO_PATH)
	_title_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_logo)

	_title_badge_icon = TextureRect.new()
	_title_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_badge_icon.custom_minimum_size = Vector2(78, 78)
	_title_badge_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_title_badge_icon.texture = _load_tex(LOTUS_PATH)
	_title_badge_icon.visible = false
	_title_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_badge_icon)

	_title_heading = Label.new()
	_title_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_heading.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_title_heading.add_theme_font_size_override("font_size", 28)
	_title_heading.add_theme_color_override("font_color", Color("#F5DFAA"))
	_title_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_heading)

	_title_sub = Label.new()
	_title_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_sub.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	_title_sub.add_theme_font_size_override("font_size", 18)
	_title_sub.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM)
	_title_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_sub)

	_title_meta_panel = PanelContainer.new()
	_title_meta_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_title_meta_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.24, 0.14, 0.09, 0.94), AssetLoader.COLOR_GOLD_MUTED, 8, 1, 10))
	_title_meta_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_meta_panel)

	_title_meta_label = Label.new()
	_title_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_meta_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_title_meta_label.add_theme_font_size_override("font_size", 14)
	_title_meta_label.add_theme_color_override("font_color", Color("#F7E6BF"))
	_title_meta_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_meta_panel.add_child(_title_meta_label)

	_title_credits_label = Label.new()
	_title_credits_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_credits_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_credits_label.custom_minimum_size = Vector2(780, 0)
	_title_credits_label.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	_title_credits_label.add_theme_font_size_override("font_size", 14)
	_title_credits_label.add_theme_color_override("font_color", Color("#DFD1B4"))
	_title_credits_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_credits_label)

	# 2. Banner Keterangan Fitur (kiri bawah, tampil hanya pada adegan menu/eksplorasi bebas)
	_caption_panel = PanelContainer.new()
	_caption_panel.anchor_left = 0.0
	_caption_panel.anchor_right = 0.0
	_caption_panel.anchor_top = 1.0
	_caption_panel.anchor_bottom = 1.0
	_caption_panel.offset_left = 24.0
	_caption_panel.offset_right = 630.0
	_caption_panel.offset_top = -94.0
	_caption_panel.offset_bottom = -22.0
	_caption_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.06, 0.14, 0.12, 0.90), AssetLoader.COLOR_GOLD, 8, 2, 12))
	_caption_panel.visible = false
	_caption_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(_caption_panel)

	var cap_box := VBoxContainer.new()
	cap_box.add_theme_constant_override("separation", 3)
	cap_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_panel.add_child(cap_box)

	_caption_title = Label.new()
	_caption_title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_caption_title.add_theme_font_size_override("font_size", 16)
	_caption_title.add_theme_color_override("font_color", Color("#F5DFAA"))
	_caption_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_box.add_child(_caption_title)

	_caption_body = Label.new()
	_caption_body.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	_caption_body.add_theme_font_size_override("font_size", 13)
	_caption_body.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM)
	_caption_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_box.add_child(_caption_body)

	# 3. Tirai Transisi Hitam
	_fade_curtain = ColorRect.new()
	_fade_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_curtain.color = Color(0.02, 0.02, 0.02, 1.0)
	_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(_fade_curtain)


func _add_corner_ornaments(parent_ctrl: Control) -> void:
	var tex := _load_tex(CORNER_PATH)
	if tex == null:
		return
	var configs: Array[Dictionary] = [
		{"al": 0.0, "at": 0.0, "ol": 16.0, "ot": 16.0, "fh": false, "fv": false},
		{"al": 1.0, "at": 0.0, "ol": -88.0, "ot": 16.0, "fh": true, "fv": false},
		{"al": 0.0, "at": 1.0, "ol": 16.0, "ot": -88.0, "fh": false, "fv": true},
		{"al": 1.0, "at": 1.0, "ol": -88.0, "ot": -88.0, "fh": true, "fv": true},
	]
	for cfg in configs:
		var corner := TextureRect.new()
		corner.texture = tex
		corner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		corner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		corner.anchor_left = float(cfg["al"])
		corner.anchor_right = float(cfg["al"])
		corner.anchor_top = float(cfg["at"])
		corner.anchor_bottom = float(cfg["at"])
		corner.offset_left = float(cfg["ol"])
		corner.offset_right = float(cfg["ol"]) + 72.0
		corner.offset_top = float(cfg["ot"])
		corner.offset_bottom = float(cfg["ot"]) + 72.0
		corner.flip_h = bool(cfg["fh"])
		corner.flip_v = bool(cfg["fv"])
		corner.modulate = Color(1, 1, 1, 0.85)
		corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent_ctrl.add_child(corner)


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _show_intro_card() -> void:
	_title_card_root.visible = true
	_title_logo.visible = true
	_title_badge_icon.visible = false
	_title_heading.text = "JEJAK SANG RATU: KEJAYAAN JEPARA"
	_title_sub.text = "Game Edukasi Sejarah Perjuangan Ratu Kalinyamat (Godot Engine 4)"
	_title_meta_label.text = "3 Level Sejarah  |  7 Tantangan Edukatif  |  Windows Desktop & Web HTML5"
	_title_credits_label.text = "Menelusuri Sejarah Demak, Kejayaan Bandar Jepara, dan Armada Selat Malaka Abad XVI"
	_caption_panel.visible = false


func _show_outro_card() -> void:
	_clear_stage()
	_title_card_root.visible = true
	_title_logo.visible = false
	_title_badge_icon.visible = true
	_title_heading.text = "TERIMA KASIH TELAH MENYUSURI JEJAK SANG RATU"
	_title_sub.text = "Tersedia untuk Windows Desktop (.exe) dan Web Browser (HTML5)"
	_title_meta_label.text = "Main Online: zorowush.github.io/GameRatuKalinyamat  |  github.com/zorowush/GameRatuKalinyamat"
	_title_credits_label.text = (
		"Tim Pengembang:\n"
		+ "Chika Anggraini (Game Designer & PM)  |  Ahmad Zuhri Fahrudin (Game Programmer)\n"
		+ "Diva Anggi Wulan Maulida (UI/UX Designer, Asset Creator & Tester)"
	)
	_caption_panel.visible = false


func _set_caption(title_text: String, body_text: String) -> void:
	_caption_title.text = title_text
	_caption_body.text = body_text
	_caption_panel.visible = true


func _hide_caption() -> void:
	_caption_panel.visible = false


func _clear_stage() -> void:
	_spice_ai_active = false
	DialogueManager.close_dialogue(false)
	if is_inside_tree():
		get_tree().paused = false
	if _current_stage != null and is_instance_valid(_current_stage):
		if _current_stage.get_parent() != null:
			_current_stage.get_parent().remove_child(_current_stage)
		_current_stage.queue_free()
	_current_stage = null


func _mount_scene(scene_path: String) -> Node:
	_clear_stage()
	_title_card_root.visible = false
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("[TrailerDirector] Gagal memuat scene: %s" % scene_path)
		return null
	var inst := packed.instantiate()
	_current_stage = inst
	_stage_root.add_child(inst)
	return inst


func _close_active_challenge() -> void:
	if _current_stage == null or not is_instance_valid(_current_stage):
		return
	var active: Variant = _current_stage.get("_active_challenge")
	if active is Node and is_instance_valid(active):
		var active_node := active as Node
		if active_node.get_parent() != null:
			active_node.get_parent().remove_child(active_node)
		active_node.queue_free()
		_current_stage.set("_active_challenge", null)


func _snap_arena_camera(player_pos: Vector2) -> void:
	if _current_stage == null or not is_instance_valid(_current_stage):
		return
	var p: Variant = _current_stage.get("player")
	if p is Node2D:
		var p_node := p as Node2D
		p_node.position = player_pos
		var cam := p_node.get_node_or_null("Camera2D") as Camera2D
		if cam != null:
			cam.make_current()
			cam.reset_smoothing()


func _process(delta: float) -> void:
	_elapsed += delta
	_update_fade_curtain()
	_process_cues()
	if _spice_ai_active:
		_drive_spice_catch_basket()
	if _elapsed >= DURATION_SECONDS + 0.05:
		get_tree().quit(0)


func _update_fade_curtain() -> void:
	var a := 0.0
	if _elapsed < 0.6:
		a = 1.0 - clampf(_elapsed / 0.6, 0.0, 1.0)
	elif _elapsed > 74.8:
		a = clampf((_elapsed - 74.8) / 1.15, 0.0, 1.0)
	else:
		# Kedipan transisi halus 0.28s tepat di titik pergantian babak utama
		var cuts: Array[float] = [4.0, 12.0, 17.5, 34.5, 54.5, 66.5, 71.5]
		for cut_t in cuts:
			var dist := absf(_elapsed - cut_t)
			if dist < 0.18:
				a = maxf(a, 1.0 - (dist / 0.18))
	_fade_curtain.color.a = a


func _once(cue_id: String, target_sec: float) -> bool:
	if _cue_done.has(cue_id):
		return false
	if _elapsed >= target_sec:
		_cue_done[cue_id] = true
		return true
	return false


func _process_cues() -> void:
	# 4.0s: Menu Utama (tampil penuh tanpa banner penutup bilah statistik bawah)
	if _once("main_menu", 4.0):
		_mount_scene(SCENE_MAIN_MENU)
		_hide_caption()

	# 7.4s: Buka Hamburger SettingsDrawer
	if _once("open_drawer", 7.4):
		if _current_stage != null:
			var drawer: Variant = _current_stage.get("_settings_drawer")
			if drawer is Node:
				drawer.call("open_drawer")

	# 10.8s: Tutup drawer menjelang cutscene
	if _once("close_drawer", 10.8):
		if _current_stage != null:
			var drawer: Variant = _current_stage.get("_settings_drawer")
			if drawer is Node:
				drawer.call("close_drawer", true)

	# 12.0s: Opening Cutscene Slide 1
	if _once("cutscene_1", 12.0):
		_hide_caption()
		_mount_scene(SCENE_CUTSCENE)

	# 14.7s: Opening Cutscene Slide 2
	if _once("cutscene_2", 14.7):
		if _current_stage != null and _current_stage.has_method("_show_slide"):
			_current_stage.call("_show_slide", 1)

	# 17.5s: Level 1 - Keraton Demak (Hybrid 2D Modular & Y-Sort)
	if _once("level1_enter", 17.5):
		GameManager.completed_mission_steps["l1_intro"] = true
		_mount_scene(SCENE_LEVEL1)
		_snap_arena_camera(Vector2(1024, 910))
		_set_caption(
			"Level 1: Putri dari Demak (Keraton & Danaraja)",
			"Peta Hybrid 2D Modular: kolisi TileMapLayer 24x24, jalur A* & Y-Sort bangunan."
		)
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(820, 745))

	# 19.6s: Berjalan tepat di belakang atap PendopoTengah -> demonstrasi fade 0.48
	if _once("level1_behind", 19.6):
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(1024, 585))

	# 23.5s: Keluar ke halaman kanan Pendopo
	if _once("level1_right", 23.5):
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(1240, 740))

	# 25.5s: Dialog Manuskrip Lontar + Label Sumber FAKTA
	if _once("level1_dialogue", 25.5):
		_hide_caption()
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("clear_move_target")
		DialogueManager.start_dialogue_from_file("res://Data/Dialogues/level1_dialogues.json", "prolog_keraton")

	# 29.5s: Tantangan 1A ChronologyPuzzle
	if _once("challenge_1a_open", 29.5):
		DialogueManager.close_dialogue(false)
		if _current_stage != null and _current_stage.has_method("open_challenge_scene"):
			_current_stage.call("open_challenge_scene", CHALLENGE_CHRONO, Callable())

	# 30.8s: Uji jawaban acak -> umpan balik korektif 0 Poin
	if _once("challenge_1a_wrong", 30.8):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_on_check_pressed"):
			ch.call("_on_check_pressed")

	# 32.2s: Susun kronologi benar -> sorotan hijau +10 Poin
	if _once("challenge_1a_solve", 32.2):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_on_check_pressed"):
			var raw_data: Variant = ch.get("_data")
			if raw_data is Dictionary:
				ch.set("_current_order", (raw_data as Dictionary).get("events", []).duplicate())
			ch.call("_on_check_pressed")

	# 34.5s: Level 2 - Pelabuhan Jepara
	if _once("level2_enter", 34.5):
		GameManager.completed_mission_steps["l2_intro"] = true
		GameManager.unlocked_level = 2
		GameManager.total_score = 95
		_mount_scene(SCENE_LEVEL2)
		_snap_arena_camera(Vector2(720, 980))
		_set_caption(
			"Level 2: Kejayaan Maritim Bandar Jepara",
			"Dermaga kapal jung, efek ombak, NPC pelabuhan, & Peta Mini interaktif [M]."
		)
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(1100, 1100))

	# 38.0s: Berjalan menuju dermaga timur Level 2
	if _once("level2_dock", 38.0):
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(1460, 1180))

	# 41.5s: Tantangan 2A Niaga Commenda (Peta Laut Nusantara)
	if _once("challenge_2a_open", 41.5):
		_hide_caption()
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("clear_move_target")
		if _current_stage != null and _current_stage.has_method("open_challenge_scene"):
			_current_stage.call("open_challenge_scene", CHALLENGE_TRADE, Callable())

	# 43.2s: Kapal berlayar menuju pelabuhan tepat di NusantaraMapWidget
	if _once("challenge_2a_sail", 43.2):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_on_port_chosen"):
			var turns: Variant = ch.get("_turns")
			if turns is Array and not (turns as Array).is_empty():
				var first_turn: Dictionary = (turns as Array)[0]
				ch.call("_on_port_chosen", str(first_turn.get("correct_port", "")))

	# 46.5s: Tantangan 2C Bongkar Muat Rempah (Live Arcade)
	if _once("challenge_2c_open", 46.5):
		_close_active_challenge()
		if _current_stage != null and _current_stage.has_method("open_challenge_scene"):
			_current_stage.call("open_challenge_scene", CHALLENGE_SPICE, Callable())

	# 47.2s: Tekan tombol Mulai Bongkar Muat
	if _once("challenge_2c_start", 47.2):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_on_start_pressed"):
			ch.call("_on_start_pressed")
			ch.set("_countdown_timer", 0.0)
			var cd_lbl: Variant = ch.get("_countdown_label")
			if cd_lbl is CanvasItem:
				(cd_lbl as CanvasItem).visible = false
			_spice_ai_active = true

	# 54.5s: Level 3 - Armada ke Malaka
	if _once("level3_enter", 54.5):
		_spice_ai_active = false
		GameManager.completed_mission_steps["l3_intro"] = true
		GameManager.unlocked_level = 3
		GameManager.total_score = 195
		_mount_scene(SCENE_LEVEL3)
		_snap_arena_camera(Vector2(955, 1060))
		_set_caption(
			"Level 3: Armada ke Malaka (1551 & 1574)",
			"Benteng pesisir, burung camar, prajurit armada & catatan ekspedisi historis."
		)
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(1400, 960))

	# 57.0s: Bergerak menuju Benteng Malaka
	if _once("level3_fort", 57.0):
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("set_move_target", Vector2(1515, 740))

	# 59.0s: Tantangan 3A Strategi Ekspedisi Malaka
	if _once("challenge_3a_open", 59.0):
		_hide_caption()
		var p: Variant = _current_stage.get("player") if _current_stage != null else null
		if p != null:
			p.call("clear_move_target")
		if _current_stage != null and _current_stage.has_method("open_challenge_scene"):
			_current_stage.call("open_challenge_scene", CHALLENGE_EXPEDITION, Callable())

	# 60.6s: Pilih taktik tepat pada Skenario 0 Ekspedisi Malaka
	if _once("challenge_3a_choose", 60.6):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_on_scenario_option"):
			var scs: Variant = ch.get("_scenarios")
			if scs is Array and not (scs as Array).is_empty():
				var opts: Variant = ((scs as Array)[0] as Dictionary).get("options", [])
				if opts is Array:
					for i in range((opts as Array).size()):
						if bool(((opts as Array)[i] as Dictionary).get("is_correct", false)):
							ch.call("_on_scenario_option", i)
							break

	# 62.5s: Tantangan 3B Galeri Warisan
	if _once("challenge_3b_gallery", 62.5):
		_close_active_challenge()
		if _current_stage != null and _current_stage.has_method("open_challenge_scene"):
			_current_stage.call("open_challenge_scene", CHALLENGE_QUIZ, Callable())

	# 64.2s: Mulai Evaluasi 10 Soal
	if _once("challenge_3b_quiz", 64.2):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_start_quiz"):
			ch.call("_start_quiz")

	# 65.2s: Jawab benar soal pertama Kuis Evaluasi
	if _once("challenge_3b_answer", 65.2):
		var ch: Variant = _current_stage.get("_active_challenge") if _current_stage != null else null
		if ch is Node and ch.has_method("_on_answer_pressed"):
			var qs: Variant = ch.get("_questions")
			if qs is Array and not (qs as Array).is_empty():
				var corr_idx: int = int(((qs as Array)[0] as Dictionary).get("correct_index", 0))
				ch.call("_on_answer_pressed", corr_idx)

	# 66.5s: Layar Ending dengan 315 Poin & 3 Lencana Lengkap
	if _once("ending_screen", 66.5):
		_hide_caption()
		GameManager.total_score = 315
		GameManager.quiz_correct = 9
		GameManager.quiz_total = 10
		GameManager.quiz_percentage = 90.0
		GameManager.quiz_completed = true
		GameManager.found_archives.clear()
		for idx in range(1, 10):
			GameManager.found_archives["a%d" % idx] = {"id": "a%d" % idx}
		GameManager.badges = [
			GameManager.BADGE_LEVEL_1,
			GameManager.BADGE_LEVEL_2,
			GameManager.BADGE_LEVEL_3,
		]
		_mount_scene(SCENE_ENDING)

	# 71.5s: Outro Kredit Tim & Pengampu
	if _once("outro_card", 71.5):
		_show_outro_card()


func _drive_spice_catch_basket() -> void:
	if _current_stage == null or not is_instance_valid(_current_stage):
		return
	var spice_v: Variant = _current_stage.get("_active_challenge")
	if not (spice_v is Node) or not is_instance_valid(spice_v):
		return
	var spice := spice_v as Node
	if bool(spice.get("_game_ended")):
		return

	var items_v: Variant = spice.get("_falling_items")
	var target_x: float = float(spice.get("_crane_x"))
	var best_y: float = -1000.0
	var hazards: Array[Dictionary] = []

	if items_v is Array:
		for raw_item in (items_v as Array):
			if not (raw_item is Dictionary):
				continue
			var item := raw_item as Dictionary
			var iy: float = float(item.get("y", 0.0))
			if bool(item.get("is_hazard", false)):
				hazards.append(item)
			elif iy < 395.0 and iy > best_y:
				best_y = iy
				target_x = float(item.get("x", target_x))

	if best_y < 0.0:
		for haz in hazards:
			var hy: float = float(haz.get("y", 0.0))
			var hx: float = float(haz.get("x", 0.0))
			if hy > 260.0 and absf(hx - target_x) < 55.0:
				target_x = hx + (95.0 if hx < 460.0 else -95.0)

	spice.set("_mouse_control_active", true)
	spice.set("_mouse_target_x", clampf(target_x, 75.0, 845.0))
