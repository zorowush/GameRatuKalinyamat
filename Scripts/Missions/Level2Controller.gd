extends "res://Scripts/Systems/BaseLevelArena.gd"
## Controller Level 2: Kejayaan Maritim Jepara (Pelabuhan, Seni Ukir, Bongkar Muat & Diplomasi Nusantara).

const DIALOGUES_PATH := "res://Data/Dialogues/level2_dialogues.json"
const ARCHIVES_PATH := "res://Data/Historical_Data/level2_archives.json"
const TRADE_SCENE := "res://Scenes/Challenges/CommendaTradeGame.tscn"
const DIPLOMACY_SCENE := "res://Scenes/Challenges/DiplomacyGame.tscn"
const SPICE_SCENE := "res://Scenes/Challenges/SpiceCatchGame.tscn"

var _intro_played: bool = false


func _ready() -> void:
	var map_path: String = "res://Assets/Environments/map_level2_pelabuhan.png"
	if not ResourceLoader.exists(map_path):
		map_path = "res://Assets/Environments/map_level2_pelabuhan.jpg"
	init_arena(
		2,
		"Level 2: Kejayaan Maritim Jepara (Bandar Niaga & Diplomasi)",
		map_path,
		Color("#1C353C"),
		AssetLoader.COLOR_SEA_TEAL,
		Vector2(600, 960),
		Rect2(110, 225, 1830, 1185),
		"res://Assets/Characters/walk_ratu.png"
	)
	player.set_character_label("Ratu Kalinyamat")
	load_archives_from_json(ARCHIVES_PATH)
	_spawn_level2_spots()
	_setup_level2_ambience()
	_sync_completed_visuals()
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)

	if not MissionManager.is_step_completed("l2_intro") and DisplayServer.get_name() != "headless":
		call_deferred("_play_intro_dialogue")


func _exit_tree() -> void:
	super._exit_tree()
	if DialogueManager.dialogue_finished.is_connected(_on_dialogue_finished):
		DialogueManager.dialogue_finished.disconnect(_on_dialogue_finished)


func _play_intro_dialogue() -> void:
	if _intro_played:
		return
	_intro_played = true
	DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "syahbandar_pelabuhan")


func _spawn_level2_spots() -> void:
	# NPC Syahbandar & Empu Ukir Mantingan (Bandar Niaga Jepara 2048x1638)
	spawn_spot("npc_syahbandar", "Ki Raksa\n(Syahbandar Jepara)", "npc", Vector2(1015, 835), "res://Assets/Characters/walk_penasihat.png")
	spawn_spot("npc_sungging", "Sungging Badar Duwung\n(Seni Ukir Mantingan)", "npc", Vector2(390, 595), "res://Assets/Characters/walk_sungging.png")

	# 3 Arsip Maritim & Budaya Level 2
	spawn_spot("l2_arc_couto", "Arsip: Julukan\nDiego de Couto", "archive", Vector2(1570, 800), "res://Assets/Objects/icon_archive.png")
	spawn_spot("l2_arc_commenda", "Arsip: Commenda &\n4 Pelabuhan", "archive", Vector2(1100, 1210), "res://Assets/Objects/icon_archive.png")
	spawn_spot("l2_arc_ukir", "Arsip: Seni Ukir\nMantingan", "archive", Vector2(620, 445), "res://Assets/Objects/icon_archive.png")

	# 3 Tantangan Utama Level 2
	spawn_spot("challenge_trade", "Tantangan 2A:\nNiaga Commenda", "challenge", Vector2(1475, 525), "res://Assets/Objects/icon_challenge.png")
	spawn_spot("challenge_diplomacy", "Tantangan 2B:\nBalai Diplomasi", "challenge", Vector2(1025, 290), "res://Assets/Characters/walk_utusan.png")
	spawn_spot("challenge_spice", "Tantangan 2C:\nBongkar Muat Rempah", "challenge", Vector2(1745, 760), "res://Assets/Objects/icon_challenge.png")

	# Gerbang Akhir Level 2 (Dermaga Kejayaan sisi tenggara)
	spawn_spot("gate_kejayaan", "Dermaga Kejayaan\n(Tamat Lv.2)", "gate", Vector2(1450, 1290), "res://Assets/Objects/icon_gate.png")


func _setup_level2_ambience() -> void:
	if has_method("add_water_shimmer_zone"):
		var water_zones: Array[Rect2] = [
			Rect2(100, 1180, 390, 380),
			Rect2(655, 1170, 365, 380),
			Rect2(1170, 1190, 200, 370),
			Rect2(1540, 1200, 440, 360),
			Rect2(205, 755, 250, 120),
		]
		for wz in water_zones:
			call("add_water_shimmer_zone", wz)

	if has_method("add_wood_dock_zone"):
		var dock_zones: Array[Rect2] = [
			Rect2(505, 1090, 145, 310),
			Rect2(1025, 1090, 130, 300),
			Rect2(1375, 1130, 155, 290),
		]
		for dz in dock_zones:
			call("add_wood_dock_zone", dz)

	if has_method("spawn_ambient_npc"):
		var wp_spice: Array[Vector2] = [Vector2(655, 360), Vector2(655, 580), Vector2(655, 420)]
		var barks_spice: Array[String] = [
			"Cengkih dan pala dari Maluku baru tiba di bandar Jepara!",
			"Kios pasar pesisir ramai dikunjungi saudagar Nusantara.",
		]
		call("spawn_ambient_npc", "Pedagang Rempah Pasar", "res://Assets/Characters/walk_warga.png", wp_spice, barks_spice)

		var wp_rice: Array[Vector2] = [Vector2(1130, 760), Vector2(1380, 760), Vector2(1380, 560), Vector2(1380, 760)]
		var barks_rice: Array[String] = [
			"Beras pesisir Demak dan Juana siap dikirim menuju Malaka.",
			"Pelabuhan commenda Jepara menyuplai pangan ke timur dan barat.",
		]
		call("spawn_ambient_npc", "Saudagar Beras Pesisir", "res://Assets/Characters/walk_utusan.png", wp_rice, barks_rice)

		var wp_shipwright: Array[Vector2] = [Vector2(1380, 860), Vector2(1380, 1040), Vector2(1200, 1040), Vector2(1380, 1040)]
		var barks_shipwright: Array[String] = [
			"Kayu jati dari Lasem kokoh untuk membangun kapal jung besar.",
			"Galangan Jepara sibuk menyiapkan kapal layar niaga dan perang.",
		]
		call("spawn_ambient_npc", "Tukang Kayu Galangan Lasem", "res://Assets/Characters/walk_warga.png", wp_shipwright, barks_shipwright)

		var wp_porter: Array[Vector2] = [Vector2(575, 1040), Vector2(820, 1040), Vector2(1080, 1040), Vector2(820, 1040)]
		var barks_porter: Array[String] = [
			"Awas jalan! Peti kontrak commenda sedang diangkut menuju dermaga.",
			"Derek gudang timur memindahkan karung rempah sepanjang hari.",
		]
		call("spawn_ambient_npc", "Kuli Angkut Dermaga", "res://Assets/Characters/walk_prajurit.png", wp_porter, barks_porter)

	if has_method("add_torch_light"):
		var lantern_spots: Array[Vector2] = [
			Vector2(506, 1108), Vector2(644, 1108), Vector2(508, 1365), Vector2(642, 1365),
			Vector2(1028, 1108), Vector2(1152, 1108), Vector2(1028, 1360), Vector2(1152, 1360),
			Vector2(1380, 1142), Vector2(1524, 1142), Vector2(1382, 1385), Vector2(1522, 1385),
			Vector2(952, 982), Vector2(1092, 982),
			Vector2(305, 558), Vector2(502, 558),
			Vector2(1785, 732), Vector2(1532, 468),
			Vector2(932, 265), Vector2(1118, 265),
		]
		for lp in lantern_spots:
			call("add_torch_light", lp, 54.0, Color(1.0, 0.74, 0.30))

	if has_method("add_banner"):
		var banner_spots: Array[Vector2] = [
			Vector2(936, 552), Vector2(1108, 552),
			Vector2(934, 1004), Vector2(1112, 1004),
			Vector2(1388, 1172), Vector2(1516, 1172),
			Vector2(912, 232), Vector2(1136, 232),
			Vector2(1424, 442), Vector2(1816, 442),
		]
		for bp in banner_spots:
			call("add_banner", bp, Color("#A8241C"), Color("#F0C860"), 30.0)

	if has_method("add_ambient_wildlife"):
		call("add_ambient_wildlife", "seagulls", 7, Rect2(140, 1140, 1780, 420))

	if has_method("configure_atmosphere"):
		call("configure_atmosphere", Color(1.0, 0.88, 0.62), true)


func get_primary_objective_spot_id() -> String:
	if not MissionManager.is_step_completed("l2_intro"):
		return "npc_syahbandar"
	if not MissionManager.is_step_completed("l2_challenge_trade"):
		return "challenge_trade"
	if not MissionManager.is_step_completed("l2_challenge_diplomacy"):
		return "challenge_diplomacy"
	if not MissionManager.is_step_completed("l2_challenge_spice"):
		return "challenge_spice"
	if not MissionManager.is_step_completed("l2_complete"):
		return "gate_kejayaan"
	return ""


func _sync_completed_visuals() -> void:
	for aid in archives_data.keys():
		if GameManager.has_archive(aid):
			mark_spot_completed(aid)
	if MissionManager.is_step_completed("l2_intro"):
		mark_spot_completed("npc_syahbandar")
	if MissionManager.is_step_completed("l2_challenge_trade"):
		mark_spot_completed("challenge_trade")
	if MissionManager.is_step_completed("l2_challenge_diplomacy"):
		mark_spot_completed("challenge_diplomacy")
	if MissionManager.is_step_completed("l2_challenge_spice"):
		mark_spot_completed("challenge_spice")
	if MissionManager.is_step_completed("l2_complete"):
		mark_spot_completed("gate_kejayaan")


func _on_spot_interacted(spot_id: String) -> void:
	match spot_id:
		"npc_syahbandar":
			DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "syahbandar_pelabuhan")
		"npc_sungging":
			DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "sungging_ukir")
			mark_spot_completed("npc_sungging")
		"l2_arc_couto", "l2_arc_commenda", "l2_arc_ukir":
			trigger_archive(spot_id)
		"challenge_trade":
			open_challenge_scene(TRADE_SCENE, func():
				MissionManager.complete_step("l2_challenge_trade", false)
				mark_spot_completed("challenge_trade")
			)
		"challenge_diplomacy":
			open_challenge_scene(DIPLOMACY_SCENE, func():
				MissionManager.complete_step("l2_challenge_diplomacy", false)
				mark_spot_completed("challenge_diplomacy")
			)
		"challenge_spice":
			open_challenge_scene(SPICE_SCENE, func():
				MissionManager.complete_step("l2_challenge_spice", false)
				mark_spot_completed("challenge_spice")
			)
		"gate_kejayaan":
			_try_complete_level2()


func _on_dialogue_finished(dialogue_id: String, _flags: Array) -> void:
	match dialogue_id:
		"syahbandar_pelabuhan":
			MissionManager.complete_step("l2_intro", false)
			mark_spot_completed("npc_syahbandar")
		"kejayaan_selesai":
			MissionManager.complete_step("l2_complete", true)
			GameManager.complete_level(2)
			mark_spot_completed("gate_kejayaan")
			show_level_complete_modal(
				"LEVEL 2 SELESAI: KEJAYAAN MARITIM JEPARA",
				"Niaga commenda di 4 pelabuhan, bongkar muat rempah, seni ukir Mantingan, serta aliansi Johor, Hitu, dan Aceh tuntas dijalankan.\n\nLevel 3 (Armada ke Malaka) kini terbuka.",
				GameManager.BADGE_LEVEL_2,
				SceneManager.SCENE_LEVEL_3,
				"Lanjut ke Level 3 ▶"
			)


func _try_complete_level2() -> void:
	var ready: bool = MissionManager.are_required_steps_completed(["l2_challenge_trade", "l2_challenge_diplomacy", "l2_challenge_spice"])
	if not ready:
		AudioManager.play_sfx("wrong")
		hud.show_toast("Selesaikan Tantangan 2A (Niaga), 2B (Diplomasi) & 2C (Bongkar Muat) terlebih dahulu!", AssetLoader.COLOR_TERRACOTTA)
		return
	AudioManager.play_bgm("bgm_penobatan")
	DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "kejayaan_selesai")


func _draw() -> void:
	super._draw()
	if _has_bg_texture:
		return
	# Zona perairan pelabuhan Jepara di sisi bawah-kanan
	draw_rect(Rect2(970, 470, 250, 190), Color(0.08, 0.30, 0.38, 0.55))
	draw_rect(Rect2(970, 470, 250, 190), AssetLoader.COLOR_GOLD, false, 2.0)
