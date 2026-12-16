extends "res://Scripts/Systems/BaseLevelArena.gd"
## Controller Level 3: Armada ke Malaka, Galeri Warisan, Evaluasi 10 Soal & Epilog.

const DIALOGUES_PATH := "res://Data/Dialogues/level3_dialogues.json"
const ARCHIVES_PATH := "res://Data/Historical_Data/level3_archives.json"
const EXPEDITION_SCENE := "res://Scenes/Challenges/ExpeditionStrategyGame.tscn"
const QUIZ_SCENE := "res://Scenes/Challenges/HeritageQuizGame.tscn"

var _intro_played: bool = false


func _ready() -> void:
	init_arena(
		3,
		"Level 3: Pesisir & Benteng Malaka (Ekspedisi, Warisan & Evaluasi)",
		"res://Assets/Environments/map_level3_malaka.png",
		Color("#241F29"),
		AssetLoader.COLOR_TERRACOTTA_DARK,
		Vector2(955, 1180),
		Rect2(125, 165, 1780, 1215),
		"res://Assets/Characters/walk_ratu.png"
	)
	player.set_character_label("Ratu Kalinyamat")
	load_archives_from_json(ARCHIVES_PATH)
	_spawn_level3_spots()
	_setup_level3_ambiance()
	_sync_completed_visuals()
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)

	if not MissionManager.is_step_completed("l3_intro") and DisplayServer.get_name() != "headless":
		call_deferred("_play_intro_dialogue")


func _exit_tree() -> void:
	super._exit_tree()
	if DialogueManager.dialogue_finished.is_connected(_on_dialogue_finished):
		DialogueManager.dialogue_finished.disconnect(_on_dialogue_finished)


func _play_intro_dialogue() -> void:
	if _intro_played:
		return
	_intro_played = true
	DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "dewan_perang")


func _spawn_level3_spots() -> void:
	# NPC Kiai Demang Laksamana (Quilidamao) di dermaga operasi Malaka 2100x1568
	spawn_spot("npc_laksamana", "Kiai Demang Laksamana\n(Quilidamao)", "npc", Vector2(945, 1005), "res://Assets/Characters/walk_prajurit.png")

	# 3 Arsip Sejarah Level 3
	spawn_spot("l3_arc_1551", "Arsip: Ekspedisi\nMalaka 1551", "archive", Vector2(695, 1235), "res://Assets/Objects/icon_archive.png")
	spawn_spot("l3_arc_1574", "Arsip: Ekspedisi\nMalaka 1574", "archive", Vector2(1400, 1020), "res://Assets/Objects/icon_archive.png")
	spawn_spot("l3_arc_pahlawan", "Arsip: Pahlawan\nNasional 2023", "archive", Vector2(825, 485), "res://Assets/Objects/icon_archive.png")

	# 2 Tantangan Utama Level 3
	spawn_spot("challenge_expedition", "Tantangan 3A:\nPeta Strategi Malaka", "challenge", Vector2(1515, 705), "res://Assets/Objects/icon_challenge.png")
	spawn_spot("challenge_quiz", "Tantangan 3B:\nWarisan & Evaluasi", "challenge", Vector2(620, 405), "res://Assets/Objects/icon_challenge.png")

	# Monumen Epilog Mantingan (Tamat Game -> EndingScreen)
	spawn_spot("gate_epilog", "Monumen Epilog\nMantingan (Tamat)", "gate", Vector2(820, 235), "res://Assets/Objects/icon_gate.png")


func _setup_level3_ambiance() -> void:
	# Kilau air laut Selat Malaka di sisi selatan & timur pelabuhan
	add_water_shimmer_zone(Rect2(120, 1155, 515, 360))
	add_water_shimmer_zone(Rect2(750, 1155, 150, 360))
	add_water_shimmer_zone(Rect2(1015, 1175, 960, 340))
	add_water_shimmer_zone(Rect2(1910, 720, 180, 480))

	# Zona papan kayu dermaga untuk partikel & audio langkah kaki
	add_wood_dock_zone(Rect2(635, 1045, 115, 335))
	add_wood_dock_zone(Rect2(900, 1045, 115, 335))
	add_wood_dock_zone(Rect2(1650, 1090, 240, 130))

	# Obor penjaga benteng, menara pengawas & lentera dermaga Malaka
	var torch_warm := Color(1.0, 0.68, 0.24)
	add_torch_light(Vector2(1435, 585), 54.0, torch_warm)
	add_torch_light(Vector2(1595, 585), 54.0, torch_warm)
	add_torch_light(Vector2(1940, 665), 50.0, torch_warm)
	add_torch_light(Vector2(115, 1020), 48.0, torch_warm)
	add_torch_light(Vector2(645, 1045), 46.0, torch_warm)
	add_torch_light(Vector2(1022, 1045), 46.0, torch_warm)
	add_torch_light(Vector2(1660, 1085), 48.0, torch_warm)
	add_torch_light(Vector2(565, 520), 44.0, torch_warm)
	add_torch_light(Vector2(695, 520), 44.0, torch_warm)
	add_torch_light(Vector2(520, 345), 44.0, torch_warm)
	add_torch_light(Vector2(695, 345), 44.0, torch_warm)

	# Umbul-umbul merah-emas armada Nusantara (tanpa simbol salib)
	var crimson := Color("#9E2B22")
	var gold := Color("#E8C46A")
	add_banner(Vector2(630, 1055), crimson, gold, 30.0)
	add_banner(Vector2(1035, 1060), crimson, gold, 30.0)
	add_banner(Vector2(1790, 1110), crimson, gold, 28.0)
	add_banner(Vector2(540, 505), crimson, gold, 28.0)
	add_banner(Vector2(720, 505), crimson, gold, 28.0)
	add_banner(Vector2(1415, 650), crimson, gold, 32.0)
	add_banner(Vector2(1615, 650), crimson, gold, 32.0)

	# Burung camar pelabuhan meluncur di atas Selat Malaka & tebing timur
	add_ambient_wildlife("seagulls", 7, Rect2(140, 960, 1860, 520))
	add_ambient_wildlife("seagulls", 3, Rect2(1620, 180, 440, 760))

	# Sinar mentari senja pesisir & awan tipis
	configure_atmosphere(Color(1.0, 0.86, 0.62), true)

	# 3 NPC figuran hidup menyusuri pesisir & dermaga Malaka
	var wp_prajurit: Array[Vector2] = [
		Vector2(1060, 740),
		Vector2(1460, 740),
		Vector2(1460, 825),
		Vector2(1060, 825),
	]
	spawn_ambient_npc(
		"Prajurit Armada",
		"res://Assets/Characters/walk_prajurit.png",
		wp_prajurit,
		[
			"Kapal jong raksasa Jepara membawa meriam besar menuju Selat Malaka.",
			"Formasi pasukan siap menanti perintah Kiai Demang Laksamana."
		]
	)

	var wp_warga: Array[Vector2] = [
		Vector2(620, 620),
		Vector2(890, 620),
		Vector2(890, 770),
		Vector2(620, 770),
	]
	spawn_ambient_npc(
		"Warga Pesisir",
		"res://Assets/Characters/walk_warga.png",
		wp_warga,
		[
			"Para perajin dan pelaut membantu perbekalan armada sejak fajar.",
			"Kisah keteguhan Ratu Kalinyamat bergema di seluruh pesisir Nusantara."
		]
	)

	var wp_utusan: Array[Vector2] = [
		Vector2(955, 1290),
		Vector2(955, 1015),
		Vector2(1025, 1015),
		Vector2(1025, 790),
	]
	spawn_ambient_npc(
		"Utusan Nusantara",
		"res://Assets/Characters/walk_utusan.png",
		wp_utusan,
		[
			"Kabar koalisi maritim dari Johor dan Aceh telah berlabuh di dermaga.",
			"Pengepungan laut Malaka menjadi bukti keberanian sang Ratu Jepara."
		]
	)


func get_primary_objective_spot_id() -> String:
	if not MissionManager.is_step_completed("l3_intro"):
		return "npc_laksamana"
	if not MissionManager.is_step_completed("l3_challenge_expedition"):
		return "challenge_expedition"
	if not MissionManager.is_step_completed("l3_challenge_quiz"):
		return "challenge_quiz"
	if not MissionManager.is_step_completed("l3_complete"):
		return "gate_epilog"
	return ""


func _sync_completed_visuals() -> void:
	for aid in archives_data.keys():
		if GameManager.has_archive(aid):
			mark_spot_completed(aid)
	if MissionManager.is_step_completed("l3_intro"):
		mark_spot_completed("npc_laksamana")
	if MissionManager.is_step_completed("l3_challenge_expedition"):
		mark_spot_completed("challenge_expedition")
	if MissionManager.is_step_completed("l3_challenge_quiz"):
		mark_spot_completed("challenge_quiz")
	if MissionManager.is_step_completed("l3_complete"):
		mark_spot_completed("gate_epilog")


func _on_spot_interacted(spot_id: String) -> void:
	match spot_id:
		"npc_laksamana":
			DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "dewan_perang")
		"l3_arc_1551", "l3_arc_1574", "l3_arc_pahlawan":
			trigger_archive(spot_id)
		"challenge_expedition":
			open_challenge_scene(EXPEDITION_SCENE, func():
				MissionManager.complete_step("l3_challenge_expedition", false)
				mark_spot_completed("challenge_expedition")
			)
		"challenge_quiz":
			open_challenge_scene(QUIZ_SCENE, func():
				MissionManager.complete_step("l3_challenge_quiz", false)
				mark_spot_completed("challenge_quiz")
			)
		"gate_epilog":
			_try_complete_level3()


func _on_dialogue_finished(dialogue_id: String, _flags: Array) -> void:
	match dialogue_id:
		"dewan_perang":
			MissionManager.complete_step("l3_intro", false)
			mark_spot_completed("npc_laksamana")
		"epilog_mantingan":
			MissionManager.complete_step("l3_complete", true)
			GameManager.complete_level(3)
			mark_spot_completed("gate_epilog")
			SceneManager.change_scene(SceneManager.SCENE_ENDING)


func _try_complete_level3() -> void:
	var ready := MissionManager.are_required_steps_completed(["l3_challenge_expedition", "l3_challenge_quiz"])
	if not ready:
		AudioManager.play_sfx("wrong")
		hud.show_toast("Selesaikan Tantangan 3A (Ekspedisi) & 3B (Warisan & Evaluasi) dahulu!", AssetLoader.COLOR_TERRACOTTA)
		return
	AudioManager.play_bgm("bgm_ending")
	DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "epilog_mantingan")


func _draw() -> void:
	super._draw()
	if _has_bg_texture:
		return
	# Zona Peta Selat Malaka dekoratif
	draw_rect(Rect2(580, 125, 420, 190), Color(0.11, 0.25, 0.34, 0.42))
	draw_rect(Rect2(580, 125, 420, 190), AssetLoader.COLOR_GOLD, false, 2.0)
