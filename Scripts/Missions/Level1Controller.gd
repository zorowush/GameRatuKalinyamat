extends "res://Scripts/Systems/BaseLevelArena.gd"
## Controller Level 1: Putri dari Demak (Keraton Demak & Bukit Danaraja simbolis).

const DIALOGUES_PATH := "res://Data/Dialogues/level1_dialogues.json"
const ARCHIVES_PATH := "res://Data/Historical_Data/level1_archives.json"
const CHRONOLOGY_SCENE := "res://Scenes/Challenges/ChronologyPuzzle.tscn"
const TAPA_SCENE := "res://Scenes/Challenges/TapaInvestigation.tscn"

var _intro_played: bool = false


func _ready() -> void:
	init_arena(
		1,
		"Level 1: Putri dari Demak (Keraton Demak & Danaraja)",
		"res://Assets/Environments/map_level1_keraton.png",
		Color("#352017"),
		AssetLoader.COLOR_TERRACOTTA,
		Vector2(1024, 1120),
		Rect2(165, 225, 1715, 1120),
		"res://Assets/Characters/walk_retna_muda.png"
	)
	player.set_character_label("Retna Kencana")
	load_archives_from_json(ARCHIVES_PATH)
	_spawn_level1_spots()
	_setup_level1_ambiance()
	_sync_completed_visuals()
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)

	if not MissionManager.is_step_completed("l1_intro") and DisplayServer.get_name() != "headless":
		call_deferred("_play_intro_dialogue")


func _exit_tree() -> void:
	super._exit_tree()
	if DialogueManager.dialogue_finished.is_connected(_on_dialogue_finished):
		DialogueManager.dialogue_finished.disconnect(_on_dialogue_finished)


func _play_intro_dialogue() -> void:
	if _intro_played:
		return
	_intro_played = true
	DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "prolog_keraton")


func _spawn_level1_spots() -> void:
	# NPC Penasihat Keraton (halaman depan Pendopo Tengah)
	spawn_spot("npc_penasihat", "Ki Wira\n(Penasihat Keraton)", "npc", Vector2(1024, 965), "res://Assets/Characters/walk_penasihat.png")

	# 3 Arsip Sejarah Level 1 (tersebar di kompleks Keraton 2048x1638)
	spawn_spot("l1_arc_silsilah", "Arsip: Silsilah\nRetna Kencana", "archive", Vector2(500, 960), "res://Assets/Objects/icon_archive.png")
	spawn_spot("l1_arc_hadiri", "Arsip: Versi Asal\nPangeran Hadirin", "archive", Vector2(1545, 725), "res://Assets/Objects/icon_archive.png")
	spawn_spot("l1_arc_sengkalan", "Arsip: Sengkalan\n10 April 1549", "archive", Vector2(435, 340), "res://Assets/Objects/icon_archive.png")

	# 2 Tantangan Utama Level 1
	spawn_spot("challenge_chronology", "Tantangan 1A:\nKronologi Demak", "challenge", Vector2(725, 680), "res://Assets/Objects/icon_challenge.png")
	spawn_spot("challenge_tapa", "Tantangan 1B:\nInvestigasi Danaraja", "challenge", Vector2(1630, 340), "res://Assets/Objects/icon_challenge.png")

	# Gerbang Akhir Level 1 (Tangga Dalem Ageng)
	spawn_spot("gate_penobatan", "Gerbang Penobatan\n1549 (Tamat Lv.1)", "gate", Vector2(1024, 510), "res://Assets/Objects/icon_gate.png")


func _setup_level1_ambiance() -> void:
	# Zona kilau air kolam teratai tenang & parit luar kiri atas
	add_water_shimmer_zone(Rect2(245, 1030, 395, 190), false)
	add_water_shimmer_zone(Rect2(1410, 1030, 395, 190), false)
	add_water_shimmer_zone(Rect2(16, 16, 120, 210), false)

	# Lentera batu & obor hangat keraton
	var torch_amber := Color(1.0, 0.74, 0.30)
	add_torch_light(Vector2(880, 920), 48.0, torch_amber)
	add_torch_light(Vector2(1165, 920), 48.0, torch_amber)
	add_torch_light(Vector2(795, 555), 46.0, torch_amber)
	add_torch_light(Vector2(1250, 555), 46.0, torch_amber)
	add_torch_light(Vector2(910, 1295), 50.0, torch_amber)
	add_torch_light(Vector2(1138, 1295), 50.0, torch_amber)
	add_torch_light(Vector2(442, 1090), 42.0, torch_amber)
	add_torch_light(Vector2(1607, 1090), 42.0, torch_amber)

	# Umbul-umbul merah-emas keraton (tanpa simbol salib)
	var crimson := Color("#9E2B22")
	var gold := Color("#E8C46A")
	add_banner(Vector2(735, 455), crimson, gold, 30.0)
	add_banner(Vector2(1310, 455), crimson, gold, 30.0)
	add_banner(Vector2(745, 795), crimson, gold, 28.0)
	add_banner(Vector2(1300, 795), crimson, gold, 28.0)
	add_banner(Vector2(855, 1315), crimson, gold, 30.0)
	add_banner(Vector2(1190, 1315), crimson, gold, 30.0)

	# Kupu-kupu keemasan & kelopak bunga di taman sari dan kolam keraton
	add_ambient_wildlife("butterflies", 7, Rect2(260, 880, 580, 390))
	add_ambient_wildlife("butterflies", 7, Rect2(1210, 880, 580, 390))
	add_ambient_wildlife("butterflies", 5, Rect2(560, 430, 920, 260))

	# Berkas sinar matahari pagi keraton & awan tipis
	configure_atmosphere(Color(1.0, 0.92, 0.70), true)

	# 3 NPC figuran hidup menyusuri pelataran keraton Demak-Jepara
	var wp_abdi: Array[Vector2] = [
		Vector2(930, 1260),
		Vector2(1115, 1260),
		Vector2(1115, 1030),
		Vector2(930, 1030),
	]
	spawn_ambient_npc(
		"Abdi Dalem",
		"res://Assets/Characters/walk_warga.png",
		wp_abdi,
		[
			"Kabar duka dari Demak membuat para punggawa bersiap menjaga gerbang keraton.",
			"Taman sari dan kolam teratai tetap dirawat menanti titah Gusti Putri Retna."
		]
	)

	var wp_prajurit: Array[Vector2] = [
		Vector2(710, 505),
		Vector2(1335, 505),
		Vector2(1335, 615),
		Vector2(710, 615),
	]
	spawn_ambient_npc(
		"Prajurit Keraton",
		"res://Assets/Characters/walk_prajurit.png",
		wp_prajurit,
		[
			"Pelataran Dalem Ageng dijaga penuh siang dan malam.",
			"Para pengawal setia menanti kepemimpinan baru atas Jepara."
		]
	)

	var wp_utusan: Array[Vector2] = [
		Vector2(1280, 720),
		Vector2(1510, 720),
		Vector2(1510, 810),
		Vector2(1280, 810),
	]
	spawn_ambient_npc(
		"Utusan Kadipaten",
		"res://Assets/Characters/walk_utusan.png",
		wp_utusan,
		[
			"Surat lontar dari Jepara dan Mantingan baru saja tiba di bangsal timur.",
			"Penanggalan sengkalan tahun 1549 dicatat rapi oleh para carik keraton."
		]
	)


func get_primary_objective_spot_id() -> String:
	if not MissionManager.is_step_completed("l1_intro"):
		return "npc_penasihat"
	if not MissionManager.is_step_completed("l1_challenge_chronology"):
		return "challenge_chronology"
	if not MissionManager.is_step_completed("l1_challenge_tapa"):
		return "challenge_tapa"
	if not MissionManager.is_step_completed("l1_complete"):
		return "gate_penobatan"
	return ""


func _sync_completed_visuals() -> void:
	for aid in archives_data.keys():
		if GameManager.has_archive(aid):
			mark_spot_completed(aid)
	if MissionManager.is_step_completed("l1_intro"):
		mark_spot_completed("npc_penasihat")
	if MissionManager.is_step_completed("l1_challenge_chronology"):
		mark_spot_completed("challenge_chronology")
	if MissionManager.is_step_completed("l1_challenge_tapa"):
		mark_spot_completed("challenge_tapa")
	if MissionManager.is_step_completed("l1_complete"):
		mark_spot_completed("gate_penobatan")


func _on_spot_interacted(spot_id: String) -> void:
	match spot_id:
		"npc_penasihat":
			DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "prolog_keraton")
		"l1_arc_silsilah", "l1_arc_hadiri", "l1_arc_sengkalan":
			trigger_archive(spot_id)
		"challenge_chronology":
			open_challenge_scene(CHRONOLOGY_SCENE, func():
				MissionManager.complete_step("l1_challenge_chronology", false)
				mark_spot_completed("challenge_chronology")
			)
		"challenge_tapa":
			AudioManager.play_bgm("bgm_cutscene")
			DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "danaraja_briefing")
		"gate_penobatan":
			_try_complete_level1()


func _on_dialogue_finished(dialogue_id: String, _flags: Array) -> void:
	match dialogue_id:
		"prolog_keraton":
			MissionManager.complete_step("l1_intro", false)
			mark_spot_completed("npc_penasihat")
		"danaraja_briefing":
			open_challenge_scene(TAPA_SCENE, func():
				MissionManager.complete_step("l1_challenge_tapa", false)
				mark_spot_completed("challenge_tapa")
				AudioManager.play_bgm("bgm_level1")
			)
		"penobatan_1549":
			MissionManager.complete_step("l1_complete", true)
			GameManager.complete_level(1)
			mark_spot_completed("gate_penobatan")
			show_level_complete_modal(
				"LEVEL 1 SELESAI: PENOBATAN 1549",
				"Kronologi konflik Demak dan tafsir Bukit Danaraja berhasil Anda selesaikan.\n\nRetna Kencana kini bergelar Ratu Kalinyamat. Level 2 telah terbuka.",
				GameManager.BADGE_LEVEL_1,
				SceneManager.SCENE_LEVEL_2,
				"Lanjut ke Level 2 ▶"
			)


func _try_complete_level1() -> void:
	var ready := MissionManager.are_required_steps_completed(["l1_challenge_chronology", "l1_challenge_tapa"])
	if not ready:
		AudioManager.play_sfx("wrong")
		hud.show_toast("Selesaikan Tantangan 1A & 1B terlebih dahulu sebelum penobatan!", AssetLoader.COLOR_TERRACOTTA)
		return
	AudioManager.play_bgm("bgm_penobatan")
	DialogueManager.start_dialogue_from_file(DIALOGUES_PATH, "penobatan_1549")


func _draw() -> void:
	super._draw()
	if _has_bg_texture:
		return
	# Zona simbolis kabut Bukit Danaraja di sisi kanan atas (siluet & kabut edukatif)
	draw_rect(Rect2(785, 130, 225, 180), Color(0.18, 0.25, 0.30, 0.42))
	draw_rect(Rect2(785, 130, 225, 180), AssetLoader.COLOR_SEA_TEAL, false, 2.0)
