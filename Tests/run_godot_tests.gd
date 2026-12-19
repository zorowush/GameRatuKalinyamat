extends Node
## Automated Godot 4 Headless Integration & Unit Test Runner.
## Run via:
## Godot_v4.7.2-stable_win64_console.exe --headless --path . res://Tests/TestRunner.tscn

const TEST_SAVE_PATH := "res://Tests/.tmp_test_save.json"

var _passed: int = 0
var _failed: int = 0
var _failures: Array[String] = []


func _ready() -> void:
	print("=== GODOT HEADLESS TEST SUITE: JEJAK SANG RATU ===")
	# Isolate all test writes away from player's real user://save_data.json
	GameManager.save_path_override = TEST_SAVE_PATH

	_test_input_map_actions()
	_test_game_manager_scoring_and_edge_cases()
	_test_game_manager_persistence_and_reset()
	_test_mission_manager_persistence_and_reset()
	_test_asset_loader_and_fallbacks()
	_test_audio_manager()
	_test_dialogue_manager_edge_cases()
	_test_instantiate_all_scenes()
	_test_pause_layering_and_interaction_lock()
	_test_all_six_minigames()
	_test_spice_catch_and_level2_requirements()
	_test_arena_world_rpg_and_hud()
	_test_ui_screens_with_badges()
	_test_v2_polish_screens_and_hud()
	_test_bugfix_regressions()
	_test_v6_final_polish_regressions()

	# Clean up temporary test save WITHOUT ever overwriting real user://save_data.json
	GameManager.reset_progress()
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	GameManager.save_path_override = ""

	print("=== SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _failed])
	await get_tree().process_frame
	if _failed > 0:
		for f in _failures:
			push_error("[TEST FAIL] " + f)
		get_tree().quit(1)
	else:
		print("ALL GODOT HEADLESS TESTS PASSED.")
		get_tree().quit(0)


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		_failures.append(msg)
		print("  [FAIL] " + msg)


func _test_input_map_actions() -> void:
	print("[1/14] Testing InputMap keyboard actions (WASD/Arrows/E/ESC/Enter)...")
	var checks := [
		["move_up", KEY_W],
		["move_up", KEY_UP],
		["move_down", KEY_S],
		["move_down", KEY_DOWN],
		["move_left", KEY_A],
		["move_left", KEY_LEFT],
		["move_right", KEY_D],
		["move_right", KEY_RIGHT],
		["interact", KEY_E],
		["pause", KEY_ESCAPE],
		["confirm", KEY_ENTER],
		["cancel", KEY_ESCAPE],
		["sprint", KEY_SHIFT],
	]
	for pair in checks:
		var action_name: String = pair[0]
		var key_code: Key = pair[1]
		_assert(InputMap.has_action(action_name), "InputMap must define action '%s'" % action_name)
		var ev := InputEventKey.new()
		ev.device = 0
		ev.physical_keycode = key_code
		ev.pressed = true
		_assert(InputMap.event_is_action(ev, action_name), "Device-0 key %d must match action '%s'" % [key_code, action_name])


func _test_game_manager_scoring_and_edge_cases() -> void:
	print("[2/14] Testing GameManager scoring, badges, unlock boundaries & quiz high-water mark...")
	GameManager.reset_progress()

	_assert(GameManager.total_score == 0, "Initial score must be 0")
	_assert(GameManager.is_level_unlocked(1) == true, "Level 1 must be unlocked initially")
	_assert(GameManager.is_level_unlocked(2) == false, "Level 2 must be locked initially")
	_assert(GameManager.is_level_unlocked(0) == false, "Level 0 out of range must be false")
	_assert(GameManager.is_level_unlocked(4) == false, "Level 4 out of range must be false")

	# Opening cutscene entry routing & persistence
	_assert(GameManager.opening_cutscene_seen == false, "Fresh progress has opening_cutscene_seen == false")
	_assert(GameManager.get_play_entry_scene() == SceneManager.SCENE_OPENING_CUTSCENE, "Fresh game routes Play to OpeningCutscene")
	GameManager.mark_opening_cutscene_seen()
	_assert(GameManager.opening_cutscene_seen == true, "mark_opening_cutscene_seen flips flag")
	_assert(GameManager.get_play_entry_scene() == SceneManager.SCENE_LEVEL_1, "Seen cutscene routes Play directly to Level 1")

	# Archive +5 and duplicate prevention
	var g1 := GameManager.record_archive("arc_test", {"title": "Arsip Uji", "source_tag": "FAKTA"})
	_assert(g1 == 5 and GameManager.total_score == 5, "First archive grants +5")
	var g1_dup := GameManager.record_archive("arc_test", {"title": "Arsip Uji"})
	_assert(g1_dup == 0 and GameManager.total_score == 5, "Duplicate archive grants 0")
	_assert(GameManager.record_archive("", {}) == 0, "Empty archive_id grants 0")

	# Challenge wrong = 0, then retry correct = +10, duplicate correct = 0
	var wrong_pts := GameManager.add_challenge_score("step_a", false)
	_assert(wrong_pts == 0 and GameManager.total_score == 5, "Wrong answer grants 0")
	var right_pts := GameManager.add_challenge_score("step_a", true)
	_assert(right_pts == 10 and GameManager.total_score == 15, "Correct retry grants +10")
	var dup_right := GameManager.add_challenge_score("step_a", true)
	_assert(dup_right == 0 and GameManager.total_score == 15, "Duplicate correct challenge grants 0")

	# Mission complete +30 & duplicate prevention
	var m_pts := GameManager.add_mission_score("m_l1")
	_assert(m_pts == 30 and GameManager.total_score == 45, "Mission complete grants +30")
	_assert(GameManager.add_mission_score("m_l1") == 0, "Duplicate mission grants 0")

	# Level completion unlocks next level & awards Level 1/2 badges
	GameManager.complete_level(1)
	_assert(GameManager.is_level_unlocked(2) == true, "Completing Level 1 unlocks Level 2")
	_assert(GameManager.has_badge(GameManager.BADGE_LEVEL_1), "Completing Level 1 awards Penyelidik Sejarah")
	GameManager.complete_level(2)
	_assert(GameManager.is_level_unlocked(3) == true, "Completing Level 2 unlocks Level 3")
	_assert(GameManager.has_badge(GameManager.BADGE_LEVEL_2), "Completing Level 2 awards Ratu Bandar")

	# Quiz boundary: 6/10 (60%) and 69/100 (69%) must NOT award De Kranige Dame; 7/10 (70%) MUST award it
	var res_fail := GameManager.record_quiz_result(6, 10)
	_assert(res_fail["passed"] == false, "6/10 must not pass 70% threshold")
	_assert(not GameManager.has_badge(GameManager.BADGE_LEVEL_3), "6/10 must not award De Kranige Dame")

	var res_edge := GameManager.record_quiz_result(69, 100)
	_assert(res_edge["passed"] == false and not GameManager.has_badge(GameManager.BADGE_LEVEL_3), "69% must not award De Kranige Dame")

	var res_pass := GameManager.record_quiz_result(7, 10)
	_assert(res_pass["passed"] == true and GameManager.has_badge(GameManager.BADGE_LEVEL_3), "7/10 (70%) must award De Kranige Dame")

	# Lower replay score must NOT overwrite best saved quiz score (high-water mark)
	var res_replay_low := GameManager.record_quiz_result(4, 10)
	_assert(res_replay_low["percentage"] == 40.0, "Replay dict returns current attempt percentage (40%)")
	_assert(GameManager.quiz_correct == 7 and GameManager.quiz_percentage == 70.0, "Saved quiz_percentage retains best score (70%)")


func _test_game_manager_persistence_and_reset() -> void:
	print("[3/14] Testing Save/Load JSON persistence and corrupt file resilience...")
	var save_err := GameManager.save_game()
	_assert(save_err == OK, "save_game() to test path must succeed")

	var expected_score := GameManager.total_score
	GameManager.total_score = 0
	GameManager.unlocked_level = 1
	GameManager.badges.clear()

	var load_err := GameManager.load_game()
	_assert(load_err == OK, "load_game() must succeed")
	_assert(GameManager.total_score == expected_score, "Loaded score must match saved score")
	_assert(GameManager.unlocked_level == 3, "Loaded unlocked_level must be 3")
	_assert(GameManager.badges.size() == 3, "Loaded badges count must be 3")

	# Corrupt JSON handling
	var f := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	f.store_string("{invalid json!!!")
	f.close()
	var corrupt_err := GameManager.load_game()
	_assert(corrupt_err == ERR_PARSE_ERROR, "Corrupt save file must return ERR_PARSE_ERROR cleanly")

	# Reset progress
	GameManager.reset_progress()
	_assert(GameManager.total_score == 0 and GameManager.unlocked_level == 1 and GameManager.badges.is_empty(), "reset_progress clears state")


func _test_mission_manager_persistence_and_reset() -> void:
	print("[4/14] Testing MissionManager across levels 1-3, mid-level persistence & auto-reset...")
	GameManager.reset_progress()
	for lv in [1, 2, 3]:
		MissionManager.start_level_missions(lv)
		var steps := MissionManager.get_level_steps(lv)
		var expected_steps := 5 if lv == 2 else 4
		_assert(steps.size() == expected_steps, "Level %d must have %d mission steps (got %d)" % [lv, expected_steps, steps.size()])
		_assert(not MissionManager.get_active_objective_text().is_empty(), "Level %d active objective must be non-empty" % lv)
	var l2_ids: Array[String] = []
	for st in MissionManager.get_level_steps(2):
		if st is Dictionary:
			l2_ids.append(str((st as Dictionary).get("id", "")))
	_assert(l2_ids.has("l2_challenge_spice"), "Level 2 missions must include l2_challenge_spice")

	MissionManager.complete_step("l1_intro", false)
	MissionManager.complete_step("l1_challenge_chronology", false)
	_assert(MissionManager.is_step_completed("l1_intro"), "Completed step must be tracked")
	_assert(not MissionManager.are_required_steps_completed(["l1_challenge_chronology", "l1_challenge_tapa"]), "Partial required steps must return false")

	# Verify mid-level step persists across save/load
	GameManager.completed_mission_steps.clear()
	_assert(not MissionManager.is_step_completed("l1_challenge_chronology"), "Cleared in-memory steps before reload")
	_assert(GameManager.load_game() == OK, "Reload save with mid-level mission steps")
	_assert(MissionManager.is_step_completed("l1_challenge_chronology"), "Mid-level mission step must persist across save/load")

	# Verify GameManager.reset_progress() automatically clears MissionManager state!
	GameManager.reset_progress()
	_assert(not MissionManager.is_step_completed("l1_challenge_chronology"), "GameManager.reset_progress must automatically clear MissionManager steps")


func _test_asset_loader_and_fallbacks() -> void:
	print("[5/14] Testing AssetLoader JSON loading, fallback textures & tag styles...")
	var tex := AssetLoader.load_texture_or_placeholder("res://Assets/NonExistent/test.png", Vector2i(64, 64), AssetLoader.COLOR_TERRACOTTA, AssetLoader.COLOR_GOLD, "ship")
	_assert(tex != null and tex.get_width() == 64 and tex.get_height() == 64, "Fallback procedural texture must be 64x64")
	var bad_json: Variant = AssetLoader.load_json_file("res://Data/does_not_exist.json")
	_assert(bad_json == null, "Missing JSON path must safely return null")
	_assert(AssetLoader.get_tag_color("FAKTA") == AssetLoader.COLOR_TAG_FAKTA, "FAKTA color mapping")
	_assert(AssetLoader.get_tag_color("TRADISI") == AssetLoader.COLOR_TAG_TRADISI, "TRADISI color mapping")
	_assert(AssetLoader.get_tag_color("FIKSI GAME") == AssetLoader.COLOR_TAG_FIKSI, "FIKSI GAME color mapping")


func _test_audio_manager() -> void:
	print("[6/14] Testing AudioManager mute toggle, step SFX, map_toggle & safe playback...")
	var initial_muted := AudioManager.is_muted()
	AudioManager.toggle_mute()
	_assert(AudioManager.is_muted() != initial_muted, "toggle_mute flips state")
	AudioManager.set_muted(false)
	_assert(AudioManager.get("_step_player") != null, "AudioManager creates dedicated _step_player")
	_assert(AudioManager.call("_resolve_sfx_stream", "step_stone") != null, "AudioManager has step_stone SFX")
	_assert(AudioManager.call("_resolve_sfx_stream", "step_wood") != null, "AudioManager has step_wood SFX")
	_assert(AudioManager.call("_resolve_sfx_stream", "map_toggle") != null, "AudioManager has map_toggle SFX")
	AudioManager.play_sfx("click")
	AudioManager.play_sfx("map_toggle")
	AudioManager.play_step_sfx(false)
	AudioManager.play_step_sfx(true)
	AudioManager.play_bgm("bgm_menu")
	AudioManager.stop_bgm()
	_assert(true, "AudioManager playback calls completed without crash")


func _test_dialogue_manager_edge_cases() -> void:
	print("[7/14] Testing DialogueManager valid/invalid IDs, choices & silent cancel...")
	var bad := DialogueManager.start_dialogue_from_file("res://Data/Dialogues/level1_dialogues.json", "unknown_id")
	_assert(bad == false and not DialogueManager.is_dialogue_active(), "Unknown dialogue_id must safely return false")

	# Silent cancel (used by SceneManager) must NOT emit dialogue_finished
	var finished_fired := [false]
	var cb := func(_id: String, _flags: Array): finished_fired[0] = true
	DialogueManager.dialogue_finished.connect(cb)

	var ok := DialogueManager.start_dialogue_from_file("res://Data/Dialogues/level1_dialogues.json", "penobatan_1549")
	_assert(ok == true and DialogueManager.is_dialogue_active(), "Valid dialogue starts cleanly")
	DialogueManager.close_dialogue(false)
	_assert(not DialogueManager.is_dialogue_active(), "close_dialogue(false) resets active flag")
	_assert(finished_fired[0] == false, "close_dialogue(false) must NOT emit dialogue_finished")

	# Normal completion with choice flag
	var captured_flags := []
	var cb_flags := func(_id: String, flags: Array): captured_flags.assign(flags)
	DialogueManager.dialogue_finished.connect(cb_flags)
	DialogueManager.start_dialogue_from_file("res://Data/Dialogues/level1_dialogues.json", "prolog_keraton")
	DialogueManager.call("_on_next_pressed") # line 1 -> 2
	DialogueManager.call("_on_next_pressed") # line 2 -> 3 (choices)
	DialogueManager.call("_on_choice_selected", "asked_labels", "Test reply")
	var dlg_next: Button = DialogueManager.get("_next_button")
	_assert(dlg_next.text == "Selesai" and dlg_next.icon != null, "Final line after choice reply must show 'Selesai' with check icon")
	DialogueManager.call("_on_next_pressed") # finish
	_assert(not DialogueManager.is_dialogue_active(), "Dialogue closes after final next")
	_assert(finished_fired[0] == true and captured_flags.has("asked_labels"), "Normal dialogue finish emits signal & chosen flags")

	DialogueManager.dialogue_finished.disconnect(cb)
	DialogueManager.dialogue_finished.disconnect(cb_flags)


func _test_instantiate_all_scenes() -> void:
	print("[8/14] Instantiating & entering SceneTree for ALL 20 playable/UI scenes...")
	var scene_paths := [
		"res://Scenes/Main/SplashScreen.tscn",
		"res://Scenes/Main/MainMenu.tscn",
		"res://Scenes/Main/OpeningCutscene.tscn",
		"res://Scenes/UI/InstructionsScreen.tscn",
		"res://Scenes/UI/AboutScreen.tscn",
		"res://Scenes/UI/LevelSelectScreen.tscn",
		"res://Scenes/UI/GameplayHUD.tscn",
		"res://Scenes/UI/EndingScreen.tscn",
		"res://Scenes/Characters/Player.tscn",
		"res://Scenes/Interactables/InteractableSpot.tscn",
		"res://Scenes/Challenges/ChronologyPuzzle.tscn",
		"res://Scenes/Challenges/TapaInvestigation.tscn",
		"res://Scenes/Challenges/CommendaTradeGame.tscn",
		"res://Scenes/Challenges/DiplomacyGame.tscn",
		"res://Scenes/Challenges/SpiceCatchGame.tscn",
		"res://Scenes/Challenges/ExpeditionStrategyGame.tscn",
		"res://Scenes/Challenges/HeritageQuizGame.tscn",
		"res://Scenes/Levels/Level1/Level1.tscn",
		"res://Scenes/Levels/Level2/Level2.tscn",
		"res://Scenes/Levels/Level3/Level3.tscn",
	]

	for sp in scene_paths:
		var packed := load(sp) as PackedScene
		_assert(packed != null, "Failed to load PackedScene: %s" % sp)
		if packed != null:
			var inst := packed.instantiate()
			_assert(inst != null, "Failed to instantiate scene: %s" % sp)
			if inst != null:
				add_child(inst)
				_assert(inst.is_inside_tree(), "Scene failed to enter SceneTree: %s" % sp)
				remove_child(inst)
				inst.free()


	# Verify OpeningCutscene live slide navigation (4 slides)
	var oc := (load("res://Scenes/Main/OpeningCutscene.tscn") as PackedScene).instantiate()
	add_child(oc)
	_assert(oc.get("_slides").size() == 4, "OpeningCutscene must load 4 JSON slides")
	oc.call("_on_next_pressed") # slide 1 -> 2
	oc.call("_on_next_pressed") # slide 2 -> 3
	oc.call("_on_next_pressed") # slide 3 -> 4
	_assert(int(oc.get("_current_index")) == 3 and oc.get("_next_btn").text == "Mulai Level 1 ▶", "OpeningCutscene slide 4 shows 'Mulai Level 1 ▶'")
	remove_child(oc)
	oc.free()


func _test_pause_layering_and_interaction_lock() -> void:
	print("[9/14] Testing HUD ModalLayer above ChallengeLayer & interaction lock guard...")
	GameManager.reset_progress()
	var lv1 := (load("res://Scenes/Levels/Level1/Level1.tscn") as PackedScene).instantiate()
	add_child(lv1)

	var hud_node: CanvasLayer = lv1.get("hud")
	var challenge_layer: CanvasLayer = lv1.get("_challenge_layer")
	var modal_layer := hud_node.get_node_or_null("ModalLayer") as CanvasLayer
	_assert(modal_layer != null, "GameplayHUD must have dedicated ModalLayer")
	_assert(modal_layer.layer > challenge_layer.layer, "HUD ModalLayer (%d) must render ABOVE ChallengeLayer (%d)" % [modal_layer.layer, challenge_layer.layer])
	_assert(modal_layer.layer > 60, "HUD ModalLayer must also render above DialogueLayer (60)")

	# Open a challenge and confirm interaction lock blocks triggering another spot
	lv1.call("_handle_spot_interacted", "challenge_chronology")
	_assert(lv1.call("is_interaction_locked") == true, "Opening challenge must lock arena interactions")
	lv1.call("_handle_spot_interacted", "l1_arc_silsilah")
	_assert(not GameManager.has_archive("l1_arc_silsilah"), "Archive spot must NOT trigger while challenge is open")

	# Toggle pause while challenge is open and unpause cleanly
	hud_node.call("_toggle_pause")
	_assert(get_tree().paused == true and hud_node.call("is_any_overlay_open") == true, "Pause activates cleanly over challenge")
	hud_node.call("_toggle_pause")
	_assert(get_tree().paused == false, "Unpause resumes cleanly")

	remove_child(lv1)
	lv1.free()


func _test_all_six_minigames() -> void:
	print("[10/14] Testing ALL 6 live mini-game state machines...")
	GameManager.reset_progress()

	# 1. ChronologyPuzzle (1A)
	var chrono := (load("res://Scenes/Challenges/ChronologyPuzzle.tscn") as PackedScene).instantiate()
	add_child(chrono)
	chrono.call("_on_check_pressed")
	_assert(GameManager.total_score == 0, "1A: Scrambled chronology check awards 0")
	var raw_events: Array = chrono.get("_data").get("events", [])
	chrono.set("_current_order", raw_events.duplicate())
	chrono.call("_on_check_pressed")
	_assert(GameManager.total_score == 10, "1A: Sorted chronology awards +10")
	remove_child(chrono)
	chrono.free()

	# 2. TapaInvestigation (1B)
	var tapa := (load("res://Scenes/Challenges/TapaInvestigation.tscn") as PackedScene).instantiate()
	add_child(tapa)
	tapa.call("_select_conclusion", 1) # correct conclusion, 0 cards checked
	tapa.call("_on_verify_pressed")
	_assert(GameManager.total_score == 10 and not bool(tapa.get("_solved")), "1B: <2 evidence cards must reject verification")
	var ev_checks: Dictionary = tapa.get("_evidence_checks")
	var keys := ev_checks.keys()
	(ev_checks[keys[0]] as CheckBox).button_pressed = true
	(ev_checks[keys[1]] as CheckBox).button_pressed = true
	tapa.call("_select_conclusion", 0) # wrong conclusion
	tapa.call("_on_verify_pressed")
	_assert(GameManager.total_score == 10 and not bool(tapa.get("_solved")), "1B: Wrong conclusion awards 0")
	tapa.call("_select_conclusion", 1) # right symbolic conclusion
	tapa.call("_on_verify_pressed")
	_assert(GameManager.total_score == 20 and bool(tapa.get("_solved")), "1B: >=2 cards + symbolic conclusion awards +10")
	remove_child(tapa)
	tapa.free()

	# 3. CommendaTradeGame (2A)
	var trade := (load("res://Scenes/Challenges/CommendaTradeGame.tscn") as PackedScene).instantiate()
	add_child(trade)
	trade.call("_on_port_chosen", "Makassar") # turn 0 correct is Malaka
	_assert(GameManager.total_score == 20, "2A: Wrong trade port awards 0")
	trade.call("_on_port_chosen", "Malaka")
	_assert(GameManager.total_score == 30, "2A: Correct trade port awards +10")
	remove_child(trade)
	trade.free()

	# 4. DiplomacyGame (2B): all 3 envoys (Johor, Hitu, Aceh)
	var dip := (load("res://Scenes/Challenges/DiplomacyGame.tscn") as PackedScene).instantiate()
	add_child(dip)
	var dip_done := [false]
	dip.connect("challenge_completed", func(s: bool): dip_done[0] = s)
	var dip_missions: Array = dip.get("_missions")
	for mi in range(dip_missions.size()):
		var opts: Array = dip_missions[mi].get("options", [])
		var wrong_i := -1
		var right_i := -1
		for oi in range(opts.size()):
			if bool(opts[oi].get("is_correct", false)):
				right_i = oi
			elif wrong_i == -1:
				wrong_i = oi
		var score_before := GameManager.total_score
		dip.call("_on_option_chosen", wrong_i)
		_assert(GameManager.total_score == score_before, "2B mission %d: wrong envoy reply awards 0" % mi)
		dip.call("_on_option_chosen", right_i)
		_assert(GameManager.total_score == score_before + 10, "2B mission %d: right envoy reply awards +10" % mi)
		dip.call("_on_next_pressed")
	_assert(dip_done[0] == true, "2B: Completing all 3 envoys emits challenge_completed(true)")
	remove_child(dip)
	dip.free()

	# 5. ExpeditionStrategyGame (3A): spirit depletion, retry recovery, 4 scenarios + reflection phase
	var exp := (load("res://Scenes/Challenges/ExpeditionStrategyGame.tscn") as PackedScene).instantiate()
	add_child(exp)
	var exp_done := [false]
	exp.connect("challenge_completed", func(s: bool): exp_done[0] = s)
	# Deplete 3 Armada Spirit on scenario 0 (option 0 is wrong)
	exp.call("_on_scenario_option", 0)
	exp.call("_on_scenario_option", 0)
	exp.call("_on_scenario_option", 0)
	_assert(int(exp.get("_spirit")) == 0 and bool(exp.get("_retry_btn").visible), "3A: 3 wrong choices deplete spirit & show retry")
	exp.call("_on_retry_pressed")
	_assert(int(exp.get("_spirit")) == 3 and not bool(exp.get("_retry_btn").visible), "3A: Retry restores spirit to 3")
	# Answer all 4 scenarios correctly
	var exp_scenarios: Array = exp.get("_scenarios")
	for si in range(exp_scenarios.size()):
		var opts: Array = exp_scenarios[si].get("options", [])
		var right_i := 0
		for oi in range(opts.size()):
			if bool(opts[oi].get("is_correct", false)):
				right_i = oi
				break
		exp.call("_on_scenario_option", right_i)
		exp.call("_on_action_pressed")
	_assert(bool(exp.get("_in_reflection")) == true, "3A: Finishing 4 scenarios enters reflection phase")
	# Check wrong combination (including false factor) -> 0 pts
	var ref_checks: Dictionary = exp.get("_reflection_checks")
	for fid in ref_checks.keys():
		(ref_checks[fid]["box"] as CheckBox).button_pressed = true
	var score_before_ref := GameManager.total_score
	exp.call("_on_action_pressed")
	_assert(GameManager.total_score == score_before_ref and not bool(exp.get("_answered")), "3A: Checking false reflection factor awards 0")
	# Check exact 4 true factors only -> +10 pts
	for fid in ref_checks.keys():
		(ref_checks[fid]["box"] as CheckBox).button_pressed = bool(ref_checks[fid]["is_true"])
	exp.call("_on_action_pressed")
	_assert(GameManager.total_score == score_before_ref + 10 and bool(exp.get("_answered")), "3A: Checking exact 4 true factors awards +10")
	exp.call("_on_action_pressed") # emit challenge_completed
	_assert(exp_done[0] == true, "3A: Reflection finish emits challenge_completed(true)")
	remove_child(exp)
	exp.free()

	# 6. HeritageQuizGame (3B): 7/10 awards De Kranige Dame, replay does not duplicate points or lower best %
	var quiz := (load("res://Scenes/Challenges/HeritageQuizGame.tscn") as PackedScene).instantiate()
	add_child(quiz)
	quiz.call("_start_quiz")
	var questions: Array = quiz.get("_questions")
	for i in range(questions.size()):
		var q: Dictionary = questions[i]
		var cidx := int(q.get("correct_index", 0))
		var pick := cidx if i < 7 else (cidx + 1) % 4
		quiz.call("_on_answer_pressed", pick)
		quiz.call("_on_next_question")
	_assert(GameManager.quiz_correct == 7 and GameManager.quiz_percentage == 70.0, "3B: Quiz records 7/10 (70%)")
	_assert(GameManager.has_badge(GameManager.BADGE_LEVEL_3), "3B: 70% live quiz completion awards De Kranige Dame")
	_assert(not bool(quiz.get("_q_tag_panel").visible), "3B: Results screen hides previous question source tag")
	remove_child(quiz)
	quiz.free()


func _test_spice_catch_and_level2_requirements() -> void:
	print("[11/14] Testing SpiceCatchGame (2C) & Level 2 3-challenge completion gate...")
	GameManager.reset_progress()

	var spice := (load("res://Scenes/Challenges/SpiceCatchGame.tscn") as PackedScene).instantiate()
	add_child(spice)
	_assert(int(spice.get("_score")) == 0 and int(spice.get("_durability")) == 3, "2C: Initial score 0 & durability 3")

	spice.call("simulate_catch_item_for_test", false)
	var score_after_catch := int(spice.get("_score"))
	_assert(score_after_catch > 0, "2C: simulate_catch_item_for_test(false) increases score (%d)" % score_after_catch)

	spice.call("simulate_catch_item_for_test", true)
	_assert(int(spice.get("_durability")) == 2, "2C: simulate_catch_item_for_test(true) reduces durability to 2")

	var spice_done := [false]
	spice.connect("challenge_completed", func(s: bool): spice_done[0] = s)
	var score_before_win := GameManager.total_score
	spice.call("force_win_for_test")
	_assert(bool(spice.get("_game_won")) == true, "2C: force_win_for_test marks game won")
	_assert(GameManager.total_score == score_before_win + 35, "2C: Winning awards +35 score bonus once")
	spice.call("_on_win_confirm_pressed")
	_assert(spice_done[0] == true, "2C: Win confirm emits challenge_completed(true)")
	remove_child(spice)
	spice.free()

	# Level2Controller must require trade + diplomacy + spice
	GameManager.reset_progress()
	var lv2 := (load("res://Scenes/Levels/Level2/Level2.tscn") as PackedScene).instantiate()
	add_child(lv2)
	MissionManager.complete_step("l2_challenge_trade", false)
	MissionManager.complete_step("l2_challenge_diplomacy", false)
	lv2.call("_try_complete_level2")
	_assert(not DialogueManager.is_dialogue_active(), "Level 2 gate blocks completion without l2_challenge_spice")
	_assert(not MissionManager.are_required_steps_completed(["l2_challenge_trade", "l2_challenge_diplomacy", "l2_challenge_spice"]), "Level 2 required steps incomplete before spice")

	MissionManager.complete_step("l2_challenge_spice", false)
	_assert(MissionManager.are_required_steps_completed(["l2_challenge_trade", "l2_challenge_diplomacy", "l2_challenge_spice"]), "Level 2 required steps complete with trade + diplomacy + spice")
	remove_child(lv2)
	lv2.free()


func _test_arena_world_rpg_and_hud() -> void:
	print("[12/14] Testing WorldEntities Y-Sort, MapGridLayer, Polygon2D MapProps, MapLivingFX, LabelOverlay, AStarGrid2D & Minimap HUD...")
	GameManager.reset_progress()

	for lv_path in [
		"res://Scenes/Levels/Level1/Level1.tscn",
		"res://Scenes/Levels/Level2/Level2.tscn",
		"res://Scenes/Levels/Level3/Level3.tscn",
	]:
		var arena := (load(lv_path) as PackedScene).instantiate()
		add_child(arena)
		var we := arena.get("_world_entities") as Node2D
		_assert(we != null and we.y_sort_enabled == true, "%s: WorldEntities exists with y_sort_enabled == true" % lv_path)
		var living_fx := arena.get_node_or_null("MapLivingFX") as Node2D
		_assert(living_fx != null, "%s: BaseLevelArena creates MapLivingFX node" % lv_path)
		var bg_spr := arena.get_node_or_null("ArenaBackground") as Sprite2D
		_assert(bg_spr != null and bg_spr.texture != null and bg_spr.material is ShaderMaterial, "%s: ArenaBackground uses pixel_crisp ShaderMaterial" % lv_path)
		_assert(arena.get_node_or_null("ForegroundCanopy") == null, "%s: Obsolete ForegroundCanopy is removed" % lv_path)
		_assert(arena.get_node_or_null("MapCollisions") == null, "%s: Legacy MapCollisions replaced by MapGridLayer" % lv_path)

		var grid_layer := arena.get_node_or_null("MapGridLayer") as TileMapLayer
		_assert(
			grid_layer != null and grid_layer.visible == true and is_zero_approx(grid_layer.modulate.a) and grid_layer.get_used_cells().size() >= 100,
			"%s: MapGridLayer active with collision cells and hidden modulate.a == 0.0" % lv_path
		)

		var player_node := arena.get("player") as CharacterBody2D
		var p_col := player_node.get_node_or_null("CollisionShape2D") as CollisionShape2D if player_node != null else null
		var p_circle := p_col.shape as CircleShape2D if p_col != null else null
		_assert(p_circle != null and p_circle.radius <= 10.5, "%s: Player CollisionShape2D radius <= 10.5 px" % lv_path)

		var props_var: Variant = arena.get("_y_sort_props")
		var y_props: Array = props_var if props_var is Array else []
		_assert(y_props.size() >= 8, "%s: Has >= 8 Polygon2D MapProps inside WorldEntities (got %d)" % [lv_path, y_props.size()])
		var props_ok := true
		for pentry in y_props:
			if not (pentry is Dictionary):
				props_ok = false
				break
			var pnode: Variant = (pentry as Dictionary).get("node")
			if not (pnode is Polygon2D):
				props_ok = false
				break
			var poly := pnode as Polygon2D
			if poly.get_parent() != we or poly.z_index != 0 or not (poly.material is ShaderMaterial):
				props_ok = false
				break
		_assert(props_ok, "%s: Every MapProp is Polygon2D under WorldEntities (z_index=0) with pixel_crisp ShaderMaterial" % lv_path)

		var spots_var: Variant = arena.get("spots")
		var spots_dict: Dictionary = spots_var if spots_var is Dictionary else {}
		_assert(not spots_dict.is_empty(), "%s: Arena spawns InteractableSpots" % lv_path)
		if not spots_dict.is_empty():
			var first_spot_var: Variant = spots_dict.values()[0]
			var first_spot := first_spot_var as Node2D
			var lbl_overlay := first_spot.get_node_or_null("LabelOverlay") as Node2D if first_spot != null else null
			_assert(lbl_overlay != null and lbl_overlay.z_index == 6 and lbl_overlay.z_as_relative == false, "%s: InteractableSpot has LabelOverlay (z_index=6, z_as_relative=false)" % lv_path)

		var amb_var: Variant = arena.get("_ambient_npcs")
		var amb_list: Array = amb_var if amb_var is Array else []
		_assert(amb_list.size() >= 3, "%s: Spawns >= 3 AmbientNPCs (got %d)" % [lv_path, amb_list.size()])

		# Full A* Reachability Audit from PlayerStart to ALL InteractableSpots & AmbientNPC waypoints
		if player_node != null and grid_layer != null:
			var targets_to_check: Array[Vector2] = []
			for spot_v in spots_dict.values():
				if spot_v is Node2D:
					targets_to_check.append((spot_v as Node2D).global_position)
			for npc_v in amb_list:
				if npc_v is Node:
					var wps_v: Variant = (npc_v as Node).get("waypoints")
					if wps_v is Array:
						for wp_v in (wps_v as Array):
							if wp_v is Vector2:
								targets_to_check.append(wp_v as Vector2)
			var reach_ok := true
			for tpos in targets_to_check:
				var rpath_v: Variant = arena.call("compute_walk_path", player_node.global_position, tpos)
				var rpath: PackedVector2Array = rpath_v if rpath_v is PackedVector2Array else PackedVector2Array()
				if rpath.is_empty() or rpath[rpath.size() - 1].distance_to(tpos) > 48.0:
					reach_ok = false
					break
				for pt in rpath:
					var cell := grid_layer.local_to_map(grid_layer.to_local(pt))
					var td := grid_layer.get_cell_tile_data(cell)
					if td != null and bool(td.get_custom_data("nav_solid")):
						reach_ok = false
						break
				if not reach_ok:
					break
			_assert(reach_ok and targets_to_check.size() >= 12, "%s: All %d spots and NPC waypoints reachable via A*" % [lv_path, targets_to_check.size()])

		if lv_path.ends_with("Level1.tscn"):
			# Route from south courtyard (1024, 1080) to north courtyard (1024, 540) around PendopoTengah (820..1225, 675..865)
			var path_var: Variant = arena.call("compute_walk_path", Vector2(1024, 1080), Vector2(1024, 540))
			var path: PackedVector2Array = path_var if path_var is PackedVector2Array else PackedVector2Array()
			_assert(path.size() >= 4, "Level 1 A* path around PendopoTengah has >= 4 waypoints (got %d)" % path.size())
			var pendopo_rect := Rect2(820.0, 675.0, 405.0, 190.0)
			var hits_obstacle := false
			var detours_side := false
			for pt in path:
				if pendopo_rect.has_point(pt):
					hits_obstacle = true
				if pt.x < 830.0 or pt.x > 1215.0:
					detours_side = true
			_assert(not hits_obstacle and detours_side, "Level 1 A* path routes cleanly around PendopoTengah without entering obstacle")

			# Per-prop Polygon2D occlusion fade isolation test
			var pendopo_prop := we.get_node_or_null("PendopoTengah") as Polygon2D
			var dalem_prop := we.get_node_or_null("DalemAgeng") as Polygon2D
			_assert(pendopo_prop != null and dalem_prop != null, "Level 1 WorldEntities owns PendopoTengah and DalemAgeng Polygon2Ds")
			if player_node != null and pendopo_prop != null and dalem_prop != null:
				player_node.global_position = Vector2(1024.0, 620.0)
				arena.call("_process", 0.45)
				_assert(pendopo_prop.modulate.a < 0.90 and dalem_prop.modulate.a >= 0.99, "Walking behind PendopoTengah fades only PendopoTengah")
				player_node.global_position = Vector2(1024.0, 920.0)
				arena.call("_process", 0.80)
				_assert(pendopo_prop.modulate.a > 0.95, "Walking in front of PendopoTengah restores modulate.a to ~1.0")

			# Spawn extra AmbientNPC & verify cleanup
			var wps: Array[Vector2] = [Vector2(950, 1100), Vector2(1080, 1100)]
			var barks: Array[String] = ["Uji patroli"]
			var spawned := arena.call("spawn_ambient_npc", "Uji NPC", "res://Assets/Characters/walk_warga.png", wps, barks) as Node2D
			_assert(spawned != null and spawned.get_parent() == we, "spawn_ambient_npc attaches NPC under WorldEntities")

			# Test GameplayHUD minimap toggle
			var hud_node := arena.get("hud") as CanvasLayer
			_assert(hud_node != null and bool(hud_node.call("is_minimap_expanded")) == true, "GameplayHUD minimap starts expanded")
			hud_node.call("toggle_minimap")
			_assert(bool(hud_node.call("is_minimap_expanded")) == false, "GameplayHUD toggle_minimap() collapses minimap")
			hud_node.call("toggle_minimap")
			_assert(bool(hud_node.call("is_minimap_expanded")) == true, "GameplayHUD toggle_minimap() expands minimap")
		elif lv_path.ends_with("Level2.tscn"):
			_assert(bool(arena.call("is_wood_surface_at", Vector2(575.0, 1200.0))) == true, "Level 2 detects wood surface on Pier 1")
			_assert(bool(arena.call("is_wood_surface_at", Vector2(1024.0, 650.0))) == false, "Level 2 detects stone surface on Plaza")
		elif lv_path.ends_with("Level3.tscn"):
			_assert(bool(arena.call("is_wood_surface_at", Vector2(660.0, 1200.0))) == true, "Level 3 detects wood surface on Pier 1")
			_assert(bool(arena.call("is_wood_surface_at", Vector2(950.0, 750.0))) == false, "Level 3 detects stone surface on Plaza")

		remove_child(arena)
		arena.free()


func _test_ui_screens_with_badges() -> void:
	print("[13/14] Testing redesigned LevelSelect, Instructions, About & Ending screens...")
	GameManager.reset_progress()
	GameManager.complete_level(1)
	GameManager.complete_level(2)
	GameManager.complete_level(3)
	GameManager.record_quiz_result(8, 10)

	for ui_path in [
		"res://Scenes/UI/LevelSelectScreen.tscn",
		"res://Scenes/UI/InstructionsScreen.tscn",
		"res://Scenes/UI/AboutScreen.tscn",
		"res://Scenes/UI/EndingScreen.tscn",
	]:
		var ui := (load(ui_path) as PackedScene).instantiate()
		_assert(ui != null, "Redesigned UI instantiated: %s" % ui_path)
		add_child(ui)
		_assert(ui.is_inside_tree(), "Redesigned UI entered SceneTree: %s" % ui_path)
		remove_child(ui)
		ui.free()


func _test_v2_polish_screens_and_hud() -> void:
	print("[14/14] Testing v2 MainMenu, SplashScreen & GameplayHUD touch/fullscreen controls...")
	GameManager.reset_progress()

	# MainMenu assertions (v4 hamburger drawer)
	var menu := (load("res://Scenes/Main/MainMenu.tscn") as PackedScene).instantiate()
	add_child(menu)
	_assert(menu.get_node_or_null("UtilBar/MenuButton") is Button, "MainMenu has UtilBar/MenuButton")
	var menu_drawer := menu.get_node_or_null("SettingsDrawer") as Control
	_assert(menu_drawer != null, "MainMenu builds SettingsDrawer")
	if menu_drawer != null:
		_assert(menu_drawer.find_child("FullscreenButton", true, false) is Button, "MainMenu drawer has FullscreenButton")
		_assert(menu_drawer.find_child("BgmVolumeSlider", true, false) is HSlider, "MainMenu drawer has BgmVolumeSlider")
		_assert(menu_drawer.find_child("SfxVolumeSlider", true, false) is HSlider, "MainMenu drawer has SfxVolumeSlider")
		_assert(menu_drawer.find_child("MuteToggleButton", true, false) is Button, "MainMenu drawer has MuteToggleButton")
		_assert(menu_drawer.find_child("TouchToggleButton", true, false) is Button, "MainMenu drawer has TouchToggleButton")
		_assert(menu_drawer.find_child("ResetProgressButton", true, false) is Button, "MainMenu drawer has ResetProgressButton")
		menu.call("_toggle_settings_drawer")
		_assert(bool(menu_drawer.call("is_open")) == true, "MainMenu hamburger opens SettingsDrawer")
		menu.call("_toggle_settings_drawer")
		_assert(bool(menu_drawer.call("is_open")) == false, "MainMenu hamburger closes SettingsDrawer")
		_assert(
			menu_drawer.anchor_left == 0.0 and menu_drawer.anchor_top == 0.0 and menu_drawer.anchor_right == 1.0 and menu_drawer.anchor_bottom == 1.0 and menu_drawer.offset_left == 0.0 and menu_drawer.offset_top == 0.0 and menu_drawer.offset_right == 0.0 and menu_drawer.offset_bottom == 0.0,
			"MainMenu SettingsDrawer preserves full-rect zero offsets"
		)
	_assert(menu.find_child("BangunanPendopo", true, false) == null, "MainMenu removed floating BangunanPendopo")
	_assert(menu.find_child("MasjidTajug", true, false) == null, "MainMenu removed floating MasjidTajug")
	_assert(menu.get_node_or_null("BangunanKeraton") != null, "MainMenu has grounded BangunanKeraton")
	_assert(menu.get_node_or_null("PerahuLayar") != null, "MainMenu has right-sea PerahuLayar")
	var lvl_btn := menu.get_node_or_null("CenterColumn/MenuButtons/LevelSelectButton") as Button
	_assert(lvl_btn != null, "MainMenu has LevelSelectButton")
	if lvl_btn != null:
		var lvl_sb := lvl_btn.get_theme_stylebox("normal")
		var lvl_tex_sb := lvl_sb as StyleBoxTexture
		_assert(
			lvl_tex_sb != null and lvl_tex_sb.texture != null and lvl_tex_sb.texture.resource_path.ends_with("btn_hex_jade.png"),
			"MainMenu LevelSelectButton styled with btn_hex_jade.png StyleBoxTexture"
		)
	remove_child(menu)
	menu.free()

	# SplashScreen v2 assertions
	var splash := (load("res://Scenes/Main/SplashScreen.tscn") as PackedScene).instantiate()
	add_child(splash)
	_assert(splash.find_child("FrameEmas", true, false) == null, "SplashScreen removed stretched FrameEmas")
	_assert(splash.find_child("CardPanel", true, false) != null, "SplashScreen has heritage CardPanel")
	_assert(splash.find_child("StartButton", true, false) is BaseButton, "SplashScreen has StartButton")
	remove_child(splash)
	splash.free()

	# GameplayHUD hamburger drawer, touch controls & volume tests
	var hud := (load("res://Scenes/UI/GameplayHUD.tscn") as PackedScene).instantiate()
	add_child(hud)
	_assert(hud.find_child("MenuButton", true, false) is Button, "GameplayHUD has hamburger MenuButton")
	var hud_drawer := hud.find_child("SettingsDrawer", true, false) as Control
	_assert(hud_drawer != null, "GameplayHUD builds SettingsDrawer")
	if hud_drawer != null:
		_assert(
			hud_drawer.anchor_left == 0.0 and hud_drawer.anchor_top == 0.0 and hud_drawer.anchor_right == 1.0 and hud_drawer.anchor_bottom == 1.0 and hud_drawer.offset_left == 0.0 and hud_drawer.offset_top == 0.0 and hud_drawer.offset_right == 0.0 and hud_drawer.offset_bottom == 0.0,
			"GameplayHUD SettingsDrawer preserves full-rect zero offsets"
		)
		_assert(hud_drawer.find_child("FullscreenButton", true, false) is Button, "GameplayHUD drawer has FullscreenButton")
		_assert(hud_drawer.find_child("TouchToggleButton", true, false) is Button, "GameplayHUD drawer has TouchToggleButton")
		_assert(hud_drawer.find_child("BgmVolumeSlider", true, false) is HSlider, "GameplayHUD drawer has BgmVolumeSlider")
		_assert(hud_drawer.find_child("SfxVolumeSlider", true, false) is HSlider, "GameplayHUD drawer has SfxVolumeSlider")
		_assert(hud_drawer.find_child("MuteToggleButton", true, false) is Button, "GameplayHUD drawer has MuteToggleButton")
		hud.call("_toggle_pause")
		_assert(bool(hud_drawer.call("is_open")) == true and bool(hud.call("is_any_overlay_open")) == true, "GameplayHUD pause opens SettingsDrawer")
		var touch_btn := hud_drawer.find_child("TouchToggleButton", true, false) as Button
		var before_touch: bool = bool(hud.call("is_touch_controls_enabled"))
		touch_btn.pressed.emit()
		_assert(bool(hud.call("is_touch_controls_enabled")) != before_touch, "Drawer TouchToggleButton toggles HUD touch controls")
		hud.call("_toggle_pause")
		_assert(bool(hud_drawer.call("is_open")) == false and not bool(hud.call("is_any_overlay_open")), "GameplayHUD unpause closes SettingsDrawer")
	_assert(hud.has_method("set_touch_controls_enabled"), "GameplayHUD exposes set_touch_controls_enabled()")
	_assert(hud.has_method("is_touch_controls_enabled"), "GameplayHUD exposes is_touch_controls_enabled()")
	var touch_overlay := hud.find_child("MobileTouchControls", true, false) as Control
	_assert(touch_overlay != null, "GameplayHUD builds MobileTouchControls overlay")
	hud.call("set_touch_controls_enabled", true)
	_assert(bool(hud.call("is_touch_controls_enabled")) == true, "GameplayHUD set_touch_controls_enabled(true) updates getter")
	_assert(touch_overlay != null and touch_overlay.visible == true, "GameplayHUD shows MobileTouchControls when enabled")
	hud.call("set_touch_controls_enabled", false)
	_assert(bool(hud.call("is_touch_controls_enabled")) == false, "GameplayHUD set_touch_controls_enabled(false) updates getter")
	_assert(touch_overlay != null and touch_overlay.visible == false, "GameplayHUD hides MobileTouchControls when disabled")
	remove_child(hud)
	hud.free()


func _find_button_with_text(root: Node, prefix: String) -> Button:
	if root is Button and (root as Button).text.begins_with(prefix):
		return root as Button
	for ch in root.get_children():
		var found := _find_button_with_text(ch, prefix)
		if found != null:
			return found
	return null


func _test_bugfix_regressions() -> void:
	print("[15/15] Testing bug-fix regressions (close-after-solve, double completion, far click, keyboard choices, HUD focus)...")
	GameManager.reset_progress()

	# 1. Chronology: closing with 'Tutup' AFTER solving must still count as completed
	var chrono := (load("res://Scenes/Challenges/ChronologyPuzzle.tscn") as PackedScene).instantiate()
	add_child(chrono)
	var chrono_result := ["none"]
	chrono.connect("challenge_completed", func(s: bool): chrono_result[0] = "completed" if s else "failed")
	chrono.connect("challenge_closed", func(): chrono_result[0] = "closed")
	var chrono_close := _find_button_with_text(chrono, "Tutup")
	_assert(chrono_close != null, "Chronology has a Tutup button")
	chrono_close.pressed.emit()
	_assert(chrono_result[0] == "closed", "Chronology: Tutup before solving emits challenge_closed")
	var raw_events: Array = chrono.get("_data").get("events", [])
	chrono.set("_current_order", raw_events.duplicate())
	chrono.call("_on_check_pressed")
	chrono_close.pressed.emit()
	_assert(chrono_result[0] == "completed", "Chronology: Tutup after solving emits challenge_completed(true)")
	remove_child(chrono)
	chrono.free()

	# 2. HeritageQuiz: closing on the results screen must still count as completed
	var quiz := (load("res://Scenes/Challenges/HeritageQuizGame.tscn") as PackedScene).instantiate()
	add_child(quiz)
	var quiz_result := ["none"]
	quiz.connect("challenge_completed", func(s: bool): quiz_result[0] = "completed" if s else "failed")
	quiz.connect("challenge_closed", func(): quiz_result[0] = "closed")
	quiz.call("_start_quiz")
	var qs: Array = quiz.get("_questions")
	for i in range(qs.size()):
		quiz.call("_on_answer_pressed", int((qs[i] as Dictionary).get("correct_index", 0)))
		quiz.call("_on_next_question")
	_find_button_with_text(quiz, "Tutup").pressed.emit()
	_assert(quiz_result[0] == "completed", "HeritageQuiz: Tutup on results screen emits challenge_completed(true)")
	remove_child(quiz)
	quiz.free()

	# 3. SpiceCatch: win -> retry -> lose must still allow completion
	var spice := (load("res://Scenes/Challenges/SpiceCatchGame.tscn") as PackedScene).instantiate()
	add_child(spice)
	var spice_result := ["none"]
	spice.connect("challenge_completed", func(s: bool): spice_result[0] = "completed" if s else "failed")
	spice.connect("challenge_closed", func(): spice_result[0] = "closed")
	spice.call("force_win_for_test")
	spice.call("_on_retry_pressed")
	spice.call("_finish_game", false)
	var confirm_btn: Button = spice.get("_summary_confirm_btn")
	_assert(confirm_btn != null and confirm_btn.visible, "SpiceCatch: after an earlier win, a later loss still shows the confirm button")
	_find_button_with_text(spice, "Tutup").pressed.emit()
	_assert(spice_result[0] == "completed", "SpiceCatch: Tutup after an earlier win emits challenge_completed(true)")
	remove_child(spice)
	spice.free()

	# 4. Arena: double completion signal must only run on_completed once; far click walks first
	GameManager.reset_progress()
	var lv1 := (load("res://Scenes/Levels/Level1/Level1.tscn") as PackedScene).instantiate()
	add_child(lv1)
	var calls := [0]
	lv1.call("open_challenge_scene", "res://Scenes/Challenges/ChronologyPuzzle.tscn", func(): calls[0] += 1)
	var active: Node = lv1.get("_active_challenge")
	active.emit_signal("challenge_completed", true)
	active.emit_signal("challenge_completed", true)
	_assert(calls[0] == 1, "Arena runs on_completed exactly once even if a challenge emits twice (got %d)" % calls[0])
	_assert(lv1.get("_active_challenge") == null, "Arena clears _active_challenge after completion")

	var player_node: CharacterBody2D = lv1.get("player")
	_assert(player_node.motion_mode == CharacterBody2D.MOTION_MODE_FLOATING, "Player uses top-down floating motion mode")
	player_node.set("movement_locked", false)
	_assert(
		absf(float(player_node.get("move_speed")) - 195.0) < 0.01 and absf(float(player_node.get("sprint_speed")) - 275.0) < 0.01,
		"Player uses balanced 195 px/s walk and 275 px/s sprint speeds"
	)
	_assert(
		float(player_node.get("acceleration")) > 0.0 and float(player_node.get("deceleration")) > 0.0,
		"Player defines smooth acceleration and deceleration"
	)
	player_node.call("clear_move_target")
	Input.action_press("move_right")
	player_node.call("_physics_process", 0.016)
	var vx_accel: float = player_node.velocity.x
	_assert(vx_accel > 0.0 and vx_accel < 195.0, "Player accelerates smoothly instead of instant snapping (got %.2f)" % vx_accel)
	Input.action_release("move_right")
	player_node.call("_physics_process", 0.016)
	_assert(player_node.velocity.x >= 0.0 and player_node.velocity.x < vx_accel, "Player decelerates smoothly when input stops (got %.2f)" % player_node.velocity.x)
	player_node.call("clear_move_target")
	lv1.call("_handle_spot_clicked", "gate_penobatan")
	_assert(str(lv1.get("_pending_spot_id")) == "gate_penobatan", "Far icon click queues the spot and walks there instead of triggering instantly")
	_assert(not DialogueManager.is_dialogue_active() and lv1.get("_active_challenge") == null, "Far icon click does not open anything immediately")

	var hud_node: CanvasLayer = lv1.get("hud")
	var mm_panel := hud_node.find_child("MinimapPanel", true, false) as Control
	_assert(mm_panel != null and mm_panel.mouse_filter == Control.MOUSE_FILTER_STOP, "Minimap panel blocks clicks from walking the player")
	var arch_btn: Button = hud_node.get("_archive_button")
	var menu_btn: Button = hud_node.get("_menu_button")
	_assert(arch_btn.focus_mode == Control.FOCUS_NONE and menu_btn.focus_mode == Control.FOCUS_NONE, "HUD top-bar buttons never steal Enter/Space focus")
	remove_child(lv1)
	lv1.free()

	# 4b. Audio volume sliders & true silence at 0%
	AudioManager.set_bgm_volume(0.0)
	_assert(float(AudioManager.call("_get_target_bgm_db")) <= -79.0, "BGM volume 0% sets <= -79 dB true silence")
	AudioManager.set_bgm_volume(0.45)
	AudioManager.set_sfx_volume(0.6)
	_assert(absf(AudioManager.get_bgm_volume() - 0.45) < 0.01 and absf(AudioManager.get_sfx_volume() - 0.6) < 0.01, "AudioManager persists BGM and SFX volumes")
	AudioManager.set_bgm_volume(0.7, false)
	AudioManager.set_sfx_volume(0.85, false)

	# 5. Dialogue choices can be picked with the keyboard (E key)
	var picked := []
	var cb_pick := func(_id: String, flags: Array): picked.assign(flags)
	DialogueManager.dialogue_finished.connect(cb_pick)
	DialogueManager.start_dialogue_from_file("res://Data/Dialogues/level1_dialogues.json", "prolog_keraton")
	DialogueManager.call("_on_next_pressed")
	DialogueManager.call("_on_next_pressed")
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	DialogueManager.call("_unhandled_input", ev)
	var next_btn: Button = DialogueManager.get("_next_button")
	_assert(next_btn.visible, "Pressing E on a choice line selects a choice and shows the reply")
	DialogueManager.call("_on_next_pressed")
	_assert(not DialogueManager.is_dialogue_active() and picked.size() == 1, "Keyboard-picked choice finishes the dialogue with its flag")
	DialogueManager.dialogue_finished.disconnect(cb_pick)
	GameManager.reset_progress()


func _collect_label_texts(root: Node, out: Array[String]) -> void:
	if root is Label:
		out.append((root as Label).text)
	elif root is RichTextLabel:
		out.append((root as RichTextLabel).text)
	for ch in root.get_children():
		_collect_label_texts(ch, out)


func _test_v6_final_polish_regressions() -> void:
	print("[16/16] Testing v6 final polish regressions (clean UI, drag-drop 1A, 2A/3A maps, 2C briefing, 3B heritage photos, OGG audio, objective highlight)...")
	GameManager.reset_progress()

	# 1 & 3: SplashScreen & AboutScreen academic label cleanup + references.json
	var splash := (load("res://Scenes/Main/SplashScreen.tscn") as PackedScene).instantiate()
	add_child(splash)
	var course_lbl := splash.find_child("CourseLabel", true, false) as Label
	_assert(course_lbl != null, "SplashScreen must retain CourseLabel")
	if course_lbl != null:
		_assert(not course_lbl.text.contains("Prodi") and not course_lbl.text.contains("Semester"), "SplashScreen CourseLabel must omit Prodi/Semester")
	remove_child(splash)
	splash.free()

	var about := (load("res://Scenes/UI/AboutScreen.tscn") as PackedScene).instantiate()
	add_child(about)
	var about_texts: Array[String] = []
	_collect_label_texts(about, about_texts)
	var about_joined := "\n".join(about_texts)
	_assert(not about_joined.contains("Mata Kuliah") and not about_joined.contains("Semester 5") and not about_joined.contains("Prodi") and not about_joined.contains("Faiq Abror"), "AboutScreen must omit Mata Kuliah, Prodi, Semester 5, and lecturer")
	remove_child(about)
	about.free()

	var refs_json: Variant = AssetLoader.load_json_file("res://Data/Historical_Data/references.json")
	_assert(refs_json is Dictionary, "references.json must parse as Dictionary")
	if refs_json is Dictionary:
		var rdict := refs_json as Dictionary
		_assert(str(rdict.get("lecturer", "")).is_empty(), "references.json lecturer must be empty")
		_assert(not str(rdict.get("course", "")).contains("Prodi"), "references.json course must omit Prodi")

	# 2: MainMenu removes StatusPanel and SettingsDrawer hosts DrawerStatsLabel
	var menu := (load("res://Scenes/Main/MainMenu.tscn") as PackedScene).instantiate()
	add_child(menu)
	_assert(menu.find_child("StatusPanel", true, false) == null and menu.find_child("StatsLabel", true, false) == null, "MainMenu must remove bottom StatusPanel")
	remove_child(menu)
	menu.free()

	var drawer_script := load("res://Scripts/UI/SettingsDrawer.gd") as GDScript
	var drawer: Control = drawer_script.new() as Control
	add_child(drawer)
	drawer.call("setup", "main_menu")
	_assert(drawer.find_child("DrawerStatsLabel", true, false) != null, "SettingsDrawer main_menu mode must show DrawerStatsLabel")
	remove_child(drawer)
	drawer.free()

	# 4: ChronologyPuzzle 1A supports drag-drop reorder_item
	var chrono := (load("res://Scenes/Challenges/ChronologyPuzzle.tscn") as PackedScene).instantiate()
	add_child(chrono)
	_assert(chrono.has_method("reorder_item"), "ChronologyPuzzle must expose reorder_item() for drag-drop")
	var order_arr: Array = chrono.get("_current_order")
	_assert(order_arr.size() >= 3, "ChronologyPuzzle must populate >= 3 event cards")
	if order_arr.size() >= 3:
		var moved_id := str(order_arr[0].get("id", ""))
		chrono.call("reorder_item", 0, 2)
		var new_arr: Array = chrono.get("_current_order")
		_assert(str(new_arr[2].get("id", "")) == moved_id, "ChronologyPuzzle reorder_item(0, 2) moves card cleanly")
	remove_child(chrono)
	chrono.free()

	# 5 & 6: Hadirin spelling + no inline "(sumber lain ...)" in live text + hidden Dialogue ref footer + Bug #11 choice focus
	var rx_hadiri := RegEx.new()
	rx_hadiri.compile("\\bHadiri\\b")
	var json_paths: Array[String] = [
		"res://Data/Dialogues/level1_dialogues.json",
		"res://Data/Dialogues/opening_cutscene.json",
		"res://Data/Historical_Data/level1_archives.json",
		"res://Data/Historical_Data/level1_chronology.json",
		"res://Data/Historical_Data/level2_archives.json",
		"res://Data/Historical_Data/level3_heritage_quiz.json",
	]
	for jpath in json_paths:
		var raw_txt := FileAccess.get_file_as_string(jpath)
		_assert(not raw_txt.is_empty(), "%s must be readable" % jpath)
		_assert(rx_hadiri.search(raw_txt) == null, "%s must use 'Pangeran Hadirin', never 'Hadiri'" % jpath)
		_assert(not raw_txt.contains("\u2014"), "%s must contain zero em-dashes" % jpath)
	var l1_dlg_var: Variant = AssetLoader.load_json_file("res://Data/Dialogues/level1_dialogues.json")
	if l1_dlg_var is Dictionary:
		var dlgs: Dictionary = (l1_dlg_var as Dictionary).get("dialogues", {})
		for did in dlgs.keys():
			for dline in dlgs[did].get("lines", []):
				_assert(not str(dline.get("text", "")).contains("sumber lain"), "level1_dialogues.json dialogue text (%s) must omit inline '(sumber lain ...)' note" % str(did))

	DialogueManager.start_dialogue_from_file("res://Data/Dialogues/level1_dialogues.json", "prolog_keraton")
	var guard := 0
	var choices_box := DialogueManager.get("_choices_box") as VBoxContainer
	while choices_box != null and choices_box.get_child_count() == 0 and guard < 6:
		DialogueManager.call("_on_next_pressed")
		guard += 1
	var dlg_ref := DialogueManager.get("_ref_label") as Label
	_assert(dlg_ref != null and dlg_ref.visible == false, "DialogueManager must hide bottom reference footer")
	_assert(choices_box != null and choices_box.get_child_count() >= 1, "DialogueManager prolog_keraton must display choices")
	if choices_box != null and choices_box.get_child_count() >= 1:
		var cbtn := choices_box.get_child(0) as Button
		_assert(cbtn.has_theme_stylebox_override("focus"), "Dialogue choice button must override focus stylebox (Bug #11)")
		var cfocus_sb := cbtn.get_theme_stylebox("focus") as StyleBoxFlat
		_assert(cfocus_sb != null and not cfocus_sb.draw_center, "Dialogue choice focus stylebox must use transparent draw_center=false (v9)")
		_assert(cbtn.icon != null, "Dialogue choice button must display crisp icon texture (v9)")
		_assert(cbtn.has_theme_color_override("font_focus_color") and cbtn.get_theme_color("font_focus_color").get_luminance() < 0.35, "Dialogue choice font_focus_color must stay dark ink (Bug #11)")
	DialogueManager.close_dialogue(false)

	# 7 & 9: Vintage map asset + NusantaraMapWidget active modes + 2A/3A scenes
	_assert(ResourceLoader.exists("res://Assets/UI/map_nusantara_vintage.png"), "map_nusantara_vintage.png must exist")
	var map_script := load("res://Scripts/UI/NusantaraMapWidget.gd") as GDScript
	var map_w: Control = map_script.new() as Control
	add_child(map_w)
	map_w.call("configure_expedition_mode")
	remove_child(map_w)
	map_w.free()

	# 8: 2C SpiceCatchGame starts in pre-game briefing mode until Start is pressed
	var spice := (load("res://Scenes/Challenges/SpiceCatchGame.tscn") as PackedScene).instantiate()
	add_child(spice)
	var start_overlay := spice.get("_start_overlay") as Control
	_assert(bool(spice.get("_waiting_to_start")) == true and start_overlay != null and start_overlay.visible == true, "SpiceCatchGame must wait on pre-start briefing overlay")
	spice.call("_on_start_pressed")
	_assert(bool(spice.get("_waiting_to_start")) == false, "SpiceCatchGame _on_start_pressed must exit waiting state")
	spice.call("force_win_for_test")
	remove_child(spice)
	spice.free()

	# 10: All 6 real heritage photos load and HeritageQuizGame instantiates cleanly
	var hfiles: Array[String] = [
		"heritage_masjid_mantingan_1559.jpg",
		"heritage_masjid_mantingan_foto.jpg",
		"heritage_masjid_mantingan_dinding.jpg",
		"heritage_ukir_jepara.jpg",
		"heritage_relief_mantingan.jpg",
		"heritage_benteng_kalinyamat.jpg",
	]
	for hfile in hfiles:
		var hpath: String = "res://Assets/Heritage/" + hfile
		_assert(ResourceLoader.exists(hpath), "Heritage photo must exist: %s" % hpath)
		var htex := load(hpath) as Texture2D
		_assert(htex != null and htex.get_width() > 0, "Heritage photo must load cleanly as Texture2D: %s" % hpath)

	var hquiz := (load("res://Scenes/Challenges/HeritageQuizGame.tscn") as PackedScene).instantiate()
	add_child(hquiz)
	remove_child(hquiz)
	hquiz.free()

	# 12: OGG BGM tracks & InteractableSpot primary objective highlight
	var bgm_tracks: Array[String] = ["bgm_menu", "bgm_level1", "bgm_cutscene", "bgm_penobatan", "bgm_level2", "bgm_level3", "bgm_minigame", "bgm_ending"]
	for bgm_name in bgm_tracks:
		var bgm_path: String = "res://Assets/Audio/BGM/%s.ogg" % bgm_name
		_assert(FileAccess.file_exists(bgm_path), "OGG BGM must exist: %s" % bgm_path)
		_assert(AudioManager.call("_resolve_bgm_stream", bgm_name) is AudioStreamOggVorbis, "AudioManager must resolve %s as AudioStreamOggVorbis" % bgm_name)
		AudioManager.play_bgm(bgm_name)
	_assert(AudioManager.call("_resolve_bgm_stream", "bgm_level3") != AudioManager.call("_resolve_bgm_stream", "bgm_cutscene"), "bgm_level3 must use dedicated track distinct from bgm_cutscene (v11)")
	AudioManager.stop_bgm()

	var spot := (load("res://Scenes/Interactables/InteractableSpot.tscn") as PackedScene).instantiate()
	add_child(spot)
	spot.call("set_primary_objective", true)
	_assert(bool(spot.get("is_primary_objective")) == true, "InteractableSpot.set_primary_objective(true) sets flag")
	spot.call("set_primary_objective", false)
	_assert(bool(spot.get("is_primary_objective")) == false, "InteractableSpot.set_primary_objective(false) clears flag")
	remove_child(spot)
	spot.free()

	# v7 Opening Cutscene full-art slides & regenerated gold-relief badges
	var cutscene_paths: Array[String] = [
		"res://Assets/Cutscenes/cutscene_01_jepara.jpg",
		"res://Assets/Cutscenes/cutscene_02_demak.jpg",
		"res://Assets/Cutscenes/cutscene_03_danaraja.jpg",
		"res://Assets/Cutscenes/cutscene_04_armada.jpg",
	]
	for cpath in cutscene_paths:
		_assert(ResourceLoader.exists(cpath), "Cutscene illustration must exist: %s" % cpath)
		var ctex := load(cpath) as Texture2D
		_assert(ctex != null and ctex.get_width() >= 1280, "Cutscene texture must load at HD 1280px+: %s" % cpath)

	var oc_v7 := (load("res://Scenes/Main/OpeningCutscene.tscn") as PackedScene).instantiate()
	add_child(oc_v7)
	var oc_texts: Array[String] = []
	_collect_label_texts(oc_v7, oc_texts)
	_assert(not "\n".join(oc_texts).contains("Sumber:"), "OpeningCutscene v7 must omit bottom Sumber footer")
	var skip_btn := oc_v7.find_child("SkipCutsceneButton", true, false) as Button
	_assert(skip_btn != null and not skip_btn.text.contains("⏭"), "OpeningCutscene SkipCutsceneButton must omit emoji glyph")
	remove_child(oc_v7)
	oc_v7.free()

	var badge_paths: Array[String] = [
		"res://Assets/UI/badge_penyelidik.png",
		"res://Assets/UI/badge_ratu_bandar.png",
		"res://Assets/UI/badge_kranige_dame.png",
	]
	for bpath in badge_paths:
		var btex := load(bpath) as Texture2D
		_assert(btex != null and btex.get_width() >= 128, "Badge medallion must load cleanly: %s" % bpath)

	# v8 License & subtle watermarks
	_assert(FileAccess.file_exists("res://LICENSE"), "Dual-License LICENSE file must exist at project root")
	var splash_wm := (load("res://Scenes/Main/SplashScreen.tscn") as PackedScene).instantiate()
	_assert(splash_wm.find_child("WatermarkLabel", true, false) != null, "SplashScreen must display subtle WatermarkLabel")
	splash_wm.free()
	var menu_wm := (load("res://Scenes/Main/MainMenu.tscn") as PackedScene).instantiate()
	_assert(menu_wm.find_child("WatermarkLabel", true, false) != null, "MainMenu must display subtle WatermarkLabel")
	menu_wm.free()

	# v9 In-bundle font fallbacks, transparent focus rings, & completed spot icon badge
	var fv_disp := AssetLoader.get_font_display(true) as FontVariation
	var fv_serif := AssetLoader.get_font_serif(false, false) as FontVariation
	_assert(fv_disp != null and fv_disp.fallbacks.size() >= 1, "Display font must fallback to PlusJakartaSans (v9)")
	_assert(fv_serif != null and fv_serif.fallbacks.size() >= 1, "Serif font must fallback to PlusJakartaSans (v9)")

	var spot_v9 := (load("res://Scenes/Interactables/InteractableSpot.tscn") as PackedScene).instantiate()
	add_child(spot_v9)
	spot_v9.call("setup", "v9_spot", "Uji Badge", "npc", "")
	spot_v9.call("set_completed", true)
	var badge_node := spot_v9.find_child("StatusBadge", true, false) as TextureRect
	_assert(badge_node != null and badge_node.visible and badge_node.texture != null, "Completed InteractableSpot must show TextureRect StatusBadge (v9)")
	remove_child(spot_v9)
	spot_v9.free()

	var q_v9 := (load("res://Scenes/Challenges/HeritageQuizGame.tscn") as PackedScene).instantiate()
	add_child(q_v9)
	q_v9.call("_start_quiz")
	var q_box := q_v9.get("_q_options_box") as VBoxContainer
	_assert(q_box != null and q_box.get_child_count() > 0, "HeritageQuizGame options populated")
	if q_box != null and q_box.get_child_count() > 0:
		var qb := q_box.get_child(0) as Button
		var qfs := qb.get_theme_stylebox("focus") as StyleBoxFlat
		_assert(qfs != null and not qfs.draw_center, "HeritageQuizGame focus stylebox must have draw_center=false (v9)")
	remove_child(q_v9)
	q_v9.free()

	var d_v9 := (load("res://Scenes/Challenges/DiplomacyGame.tscn") as PackedScene).instantiate()
	add_child(d_v9)
	var d_box := d_v9.get("_options_box") as VBoxContainer
	_assert(d_box != null and d_box.get_child_count() > 0, "DiplomacyGame options populated")
	if d_box != null and d_box.get_child_count() > 0:
		var db := d_box.get_child(0) as Button
		var dfs := db.get_theme_stylebox("focus") as StyleBoxFlat
		_assert(dfs != null and not dfs.draw_center, "DiplomacyGame focus stylebox must have draw_center=false (v9)")
	remove_child(d_v9)
	d_v9.free()

	var e_v9 := (load("res://Scenes/Challenges/ExpeditionStrategyGame.tscn") as PackedScene).instantiate()
	add_child(e_v9)
	var e_box := e_v9.get("_options_box") as VBoxContainer
	_assert(e_box != null and e_box.get_child_count() > 0, "ExpeditionStrategyGame options populated")
	if e_box != null and e_box.get_child_count() > 0:
		var eb := e_box.get_child(0) as Button
		var efs := eb.get_theme_stylebox("focus") as StyleBoxFlat
		_assert(efs != null and not efs.draw_center, "ExpeditionStrategyGame focus stylebox must have draw_center=false (v9)")
	remove_child(e_v9)
	e_v9.free()

	# v11 Dual-deck crossfade, AudioServer buses, Ambient loops, Dynamic Ducking & SFX Pool
	var amb_tracks: Array[String] = ["amb_level1_keraton", "amb_level2_pelabuhan", "amb_level3_malaka"]
	for amb_name in amb_tracks:
		_assert(AudioManager.call("_resolve_ambience_stream", amb_name) is AudioStreamOggVorbis, "AudioManager must resolve ambient %s as AudioStreamOggVorbis (v11)" % amb_name)
	_assert(AudioManager.get("_bgm_player_a") != null and AudioManager.get("_bgm_player_b") != null, "AudioManager must maintain dual BGM decks (v11)")
	_assert(AudioManager.get("_amb_player") != null, "AudioManager must create AmbiencePlayer (v11)")
	var sfx_pool_var: Variant = AudioManager.get("_sfx_pool")
	_assert(sfx_pool_var is Array and (sfx_pool_var as Array).size() >= 6, "AudioManager must create >= 6 SFX polyphony pool players (v11)")
	_assert(AudioServer.get_bus_index("BGM") >= 0, "AudioServer must define BGM bus (v11)")
	_assert(AudioServer.get_bus_index("Ambience") >= 0, "AudioServer must define Ambience bus (v11)")
	_assert(AudioServer.get_bus_index("SFX") >= 0, "AudioServer must define SFX bus (v11)")

	AudioManager.set_ducking("dialogue", true)
	_assert(AudioManager.is_ducked() == true, "Dialogue ducking activates is_ducked() (v11)")
	AudioManager.set_ducking("dialogue", false)
	_assert(AudioManager.is_ducked() == false, "Clearing dialogue ducking restores is_ducked() == false (v11)")
	AudioManager.set_ducking("pause", true)
	AudioManager.clear_ducking()
	_assert(AudioManager.is_ducked() == false, "clear_ducking() resets all ducking states (v11)")

	var spice_v11 := (load("res://Scenes/Challenges/SpiceCatchGame.tscn") as PackedScene).instantiate()
	add_child(spice_v11)
	spice_v11.call("_on_start_pressed")
	_assert(str(AudioManager.get("_current_bgm_name")) == "bgm_minigame", "SpiceCatchGame _on_start_pressed switches BGM to bgm_minigame (v11)")
	AudioManager.stop_bgm()
	AudioManager.stop_ambience()
	remove_child(spice_v11)
	spice_v11.free()

	GameManager.reset_progress()
