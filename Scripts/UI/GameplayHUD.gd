extends CanvasLayer
## HUD Reusable untuk seluruh level: bilah atas bergaya hijau keraton & emas pudar,
## minimap kolapsibel (Peta [M]) di pojok kanan atas, pop-up Arsip Manuskrip Lontar,
## Bundel Catatan Arsip, Pause Menu pada ModalLayer (layer 70), serta toast skor & lencana.

signal pause_toggled(is_paused: bool)

const UI_DIR := "res://Assets/UI/MainMenu/"

var _level_title_label: Label
var _objective_label: Label
var _score_label: Label
var _archive_button: Button
var _mute_button: Button
var _fullscreen_button: Button
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween

var _touch_overlay: Control
var _touch_pad: Control
var _touch_action_btn: Button
var _touch_toggle_btn: Button
var _touch_controls_enabled: bool = false
var _stick_touch_index: int = -1
var _stick_mouse_down: bool = false
var _stick_offset: Vector2 = Vector2.ZERO
var _action_touch_index: int = -1
var _touch_actions_held: Dictionary = {
	"move_left": false,
	"move_right": false,
	"move_up": false,
	"move_down": false,
	"interact": false,
}
var _hud_icon_cache: Dictionary = {}

var _minimap_panel: PanelContainer
var _minimap_header_btn: Button
var _minimap_canvas: Control
var _minimap_expanded: bool = true
var _minimap_provider: Callable = Callable()
var _minimap_snapshot: Dictionary = {}
var _minimap_tex_cache: Dictionary = {}
var _minimap_pulse: float = 0.0
var _minimap_refresh_accum: float = 0.0

var _pause_overlay: Control
var _archive_overlay: Control
var _archive_list_vbox: VBoxContainer
var _help_overlay: Control
var _archive_popup_overlay: Control
var _archive_popup_title: Label
var _archive_popup_tag_panel: PanelContainer
var _archive_popup_tag_label: Label
var _archive_popup_body: RichTextLabel
var _archive_popup_ref: Label

var _is_paused: bool = false


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	var touch_default: bool = DisplayServer.get_name() != "headless" and DisplayServer.is_touchscreen_available()
	_touch_controls_enabled = bool(GameManager.player_settings.get("touch_controls", touch_default))
	_build_hud()
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.archive_found.connect(_on_archive_found)
	GameManager.badge_awarded.connect(_on_badge_awarded)
	MissionManager.missions_updated.connect(_on_missions_updated)
	if not DialogueManager.dialogue_started.is_connected(_on_dialogue_started):
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
	_refresh_labels()
	_refresh_touch_controls_ui()


func _exit_tree() -> void:
	_release_all_touch_inputs()
	if _is_paused and is_inside_tree():
		get_tree().paused = false
		_is_paused = false
	if GameManager.score_changed.is_connected(_on_score_changed):
		GameManager.score_changed.disconnect(_on_score_changed)
	if GameManager.archive_found.is_connected(_on_archive_found):
		GameManager.archive_found.disconnect(_on_archive_found)
	if GameManager.badge_awarded.is_connected(_on_badge_awarded):
		GameManager.badge_awarded.disconnect(_on_badge_awarded)
	if MissionManager.missions_updated.is_connected(_on_missions_updated):
		MissionManager.missions_updated.disconnect(_on_missions_updated)
	if DialogueManager.dialogue_started.is_connected(_on_dialogue_started):
		DialogueManager.dialogue_started.disconnect(_on_dialogue_started)
	_minimap_tex_cache.clear()
	_minimap_snapshot.clear()
	_hud_icon_cache.clear()
	_minimap_provider = Callable()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_release_all_touch_inputs()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if not st.pressed:
			if st.index == _stick_touch_index:
				_reset_stick()
			if st.index == _action_touch_index:
				_action_touch_index = -1
				_set_interact_held(false)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			if _stick_mouse_down:
				_stick_mouse_down = false
				_reset_stick()
			if bool(_touch_actions_held.get("interact", false)) and _action_touch_index == -1:
				_set_interact_held(false)


func _process(delta: float) -> void:
	if _is_paused or is_any_overlay_open() or DialogueManager.is_dialogue_active() or not _touch_controls_enabled:
		_release_all_touch_inputs()
	_minimap_pulse += delta
	if _minimap_expanded and _minimap_canvas != null and _minimap_canvas.visible:
		# Peta mini cukup diperbarui sekitar 15 kali per detik (hemat baterai HP & Web)
		_minimap_refresh_accum += delta
		if _minimap_refresh_accum < (1.0 / 15.0):
			return
		_minimap_refresh_accum = 0.0
		if _minimap_provider.is_valid():
			var snap_var: Variant = _minimap_provider.call()
			if snap_var is Dictionary:
				_minimap_snapshot = snap_var
		if DisplayServer.get_name() != "headless":
			_minimap_canvas.queue_redraw()


func set_level_title(title_text: String) -> void:
	if _level_title_label != null:
		_level_title_label.text = title_text


func set_minimap_provider(provider: Callable) -> void:
	_minimap_provider = provider
	if _minimap_provider.is_valid():
		var snap_var: Variant = _minimap_provider.call()
		if snap_var is Dictionary:
			_minimap_snapshot = snap_var
	if _minimap_canvas != null:
		_minimap_canvas.queue_redraw()


func toggle_minimap() -> void:
	_minimap_expanded = not _minimap_expanded
	_apply_minimap_state()
	AudioManager.play_sfx("map_toggle")


func set_touch_controls_enabled(enabled: bool) -> void:
	_touch_controls_enabled = enabled
	if not _touch_controls_enabled:
		_release_all_touch_inputs()
	# Simpan pilihan agar tetap berlaku di level berikutnya & sesi berikutnya
	if bool(GameManager.player_settings.get("touch_controls", not enabled)) != enabled:
		GameManager.player_settings["touch_controls"] = enabled
		GameManager.save_game()
	_refresh_touch_controls_ui()


func is_touch_controls_enabled() -> bool:
	return _touch_controls_enabled


func is_minimap_expanded() -> bool:
	return _minimap_expanded


func _apply_minimap_state() -> void:
	if _minimap_canvas != null:
		_minimap_canvas.visible = _minimap_expanded
	if _minimap_header_btn != null:
		_minimap_header_btn.text = "Peta [M] ▾" if _minimap_expanded else "Peta [M] ▸"
	if _minimap_panel != null:
		if _minimap_expanded:
			_minimap_panel.offset_left = -196
			_minimap_panel.offset_right = -12
			_minimap_panel.offset_top = 80
			_minimap_panel.offset_bottom = 234
		else:
			_minimap_panel.offset_left = -126
			_minimap_panel.offset_right = -12
			_minimap_panel.offset_top = 80
			_minimap_panel.offset_bottom = 112
	if _minimap_expanded and _minimap_canvas != null:
		_minimap_canvas.queue_redraw()


func is_any_overlay_open() -> bool:
	return (
		(_pause_overlay != null and _pause_overlay.visible)
		or (_archive_overlay != null and _archive_overlay.visible)
		or (_help_overlay != null and _help_overlay.visible)
		or (_archive_popup_overlay != null and _archive_popup_overlay.visible)
	)


func show_toast(message: String, accent_color: Color = AssetLoader.COLOR_GOLD) -> void:
	if _toast_panel == null or _toast_label == null:
		return
	_toast_label.text = message
	_toast_panel.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_JADE_DARK, accent_color, 6, 2, 10))
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	if DisplayServer.get_name() == "headless":
		return
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.4)
	_toast_tween.tween_callback(func(): _toast_panel.visible = false)


func show_archive_popup(archive_data: Dictionary, score_gained: int) -> void:
	_release_all_touch_inputs()
	_archive_popup_title.text = str(archive_data.get("title", "Arsip Sejarah"))
	var tag := str(archive_data.get("source_tag", "FAKTA")).to_upper()
	_archive_popup_tag_label.text = tag
	_archive_popup_tag_panel.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))
	var gained_note := (
		"\n\n[color=#1E6B47][b]+%d Poin, tersimpan di Bundel Arsip[/b][/color]" % score_gained
		if score_gained > 0
		else "\n\n[color=#6B513D][i](Sudah tersimpan di Bundel Arsip Anda)[/i][/color]"
	)
	_archive_popup_body.text = str(archive_data.get("content", "")) + gained_note
	_archive_popup_ref.text = "Sumber: " + str(archive_data.get("reference", "-"))
	_archive_popup_overlay.visible = true
	AudioManager.play_sfx("archive")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev := event as InputEventKey
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_M:
			if not DialogueManager.is_dialogue_active() and not is_any_overlay_open() and not _is_paused:
				toggle_minimap()
				get_viewport().set_input_as_handled()
				return

	if event.is_action_pressed("pause"):
		# Jika permainan sedang dijeda, ESC selalu bisa melanjutkan (termasuk saat dialog terbuka)
		if _is_paused and not _help_overlay.visible:
			_toggle_pause()
			get_viewport().set_input_as_handled()
			return
		if DialogueManager.is_dialogue_active():
			return
		if _archive_popup_overlay.visible:
			_archive_popup_overlay.visible = false
			get_viewport().set_input_as_handled()
			return
		if _archive_overlay.visible:
			_archive_overlay.visible = false
			get_viewport().set_input_as_handled()
			return
		if _help_overlay.visible:
			_help_overlay.visible = false
			get_viewport().set_input_as_handled()
			return
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	_is_paused = not _is_paused
	if _is_paused:
		_release_all_touch_inputs()
	_pause_overlay.visible = _is_paused
	get_tree().paused = _is_paused
	pause_toggled.emit(_is_paused)


func _refresh_labels() -> void:
	if _score_label != null:
		_score_label.text = "Skor: %d" % GameManager.total_score
	if _archive_button != null:
		_archive_button.text = "Arsip (%d/9)" % GameManager.get_archive_count()
	if _objective_label != null:
		_objective_label.text = "Misi: " + MissionManager.get_active_objective_text()
	if _mute_button != null:
		var muted := AudioManager.is_muted()
		_mute_button.text = "Mati" if muted else "Audio"
		_mute_button.icon = AssetLoader.get_ui_icon("speaker_off" if muted else "speaker_on")
	if _fullscreen_button != null:
		var is_fs := false
		if DisplayServer.get_name() != "headless":
			var mode := DisplayServer.window_get_mode()
			is_fs = (mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		_fullscreen_button.text = "Layar"
		_fullscreen_button.icon = _get_fullscreen_icon(is_fs)
		_fullscreen_button.tooltip_text = "Kembali ke Mode Jendela" if is_fs else "Aktifkan Layar Penuh"


func _on_score_changed(_new_score: int, delta: int, reason: String) -> void:
	_refresh_labels()
	if delta > 0:
		show_toast("+%d Poin | %s" % [delta, reason], AssetLoader.COLOR_GOLD)


func _on_archive_found(_archive_id: String, _archive_data: Dictionary) -> void:
	_refresh_labels()


func _on_badge_awarded(badge_name: String) -> void:
	AudioManager.play_sfx("badge")
	show_toast("Lencana Diraih: %s!" % badge_name, AssetLoader.COLOR_GOLD)


func _on_missions_updated(_level_num: int, _objective_text: String) -> void:
	_refresh_labels()


func _on_open_archives_pressed() -> void:
	_release_all_touch_inputs()
	AudioManager.play_sfx("click")
	_populate_archive_list()
	_archive_overlay.visible = true


func _on_dialogue_started(_dialogue_id: String) -> void:
	_release_all_touch_inputs()


func _populate_archive_list() -> void:
	for child in _archive_list_vbox.get_children():
		_archive_list_vbox.remove_child(child)
		child.queue_free()

	if GameManager.found_archives.is_empty():
		var empty_card := PanelContainer.new()
		empty_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(16, AssetLoader.COLOR_GOLD_DARK))
		_archive_list_vbox.add_child(empty_card)

		var empty_lbl := Label.new()
		empty_lbl.text = "Belum ada arsip tercatat. Jelajahi arena dan periksa gulungan sejarah untuk melengkapi bundel catatan Anda!"
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
		empty_lbl.add_theme_font_size_override("font_size", 15)
		empty_lbl.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
		empty_card.add_child(empty_lbl)
		return

	for aid in GameManager.found_archives.keys():
		var entry: Dictionary = GameManager.found_archives[aid]
		var tag := str(entry.get("source_tag", "FAKTA")).to_upper()
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_card_style(14, AssetLoader.get_tag_color(tag)))
		_archive_list_vbox.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 10)
		cv.add_child(top)

		var t := Label.new()
		t.text = str(entry.get("title", aid))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_theme_font_override("font", AssetLoader.get_font_display(true))
		t.add_theme_font_size_override("font_size", 16)
		t.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(t)

		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", AssetLoader.create_badge_style(tag))
		top.add_child(badge)

		var bl := Label.new()
		bl.text = tag
		bl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
		bl.add_theme_font_size_override("font_size", 11)
		bl.add_theme_color_override("font_color", Color("#F8F1E3"))
		badge.add_child(bl)

		var body := Label.new()
		body.text = str(entry.get("content", ""))
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_override("font", AssetLoader.get_font_serif(false, false))
		body.add_theme_font_size_override("font_size", 14)
		body.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
		cv.add_child(body)

		var ref := Label.new()
		ref.text = "Sumber: " + str(entry.get("reference", "-"))
		ref.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ref.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
		ref.add_theme_font_size_override("font_size", 12)
		ref.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
		cv.add_child(ref)


func _on_mute_pressed() -> void:
	AudioManager.toggle_mute()
	AudioManager.play_sfx("click")
	_refresh_labels()


func _on_fullscreen_pressed() -> void:
	AudioManager.play_sfx("click")
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_refresh_labels()


func _draw_minimap() -> void:
	if _minimap_canvas == null:
		return
	var canvas_size := _minimap_canvas.size
	if canvas_size.x <= 4.0 or canvas_size.y <= 4.0:
		return

	var bg_path := str(_minimap_snapshot.get("bg_path", ""))
	var raw_ws: Variant = _minimap_snapshot.get("world_size", Vector2(1280, 720))
	var world_size: Vector2 = raw_ws if raw_ws is Vector2 else Vector2(1280, 720)
	if world_size.x <= 1.0 or world_size.y <= 1.0:
		world_size = Vector2(1280, 720)

	var scale_fit := minf(canvas_size.x / world_size.x, canvas_size.y / world_size.y)
	var draw_size := world_size * scale_fit
	var origin := (canvas_size - draw_size) * 0.5
	var map_rect := Rect2(origin, draw_size)

	var bg_tex: Texture2D = null
	if not bg_path.is_empty():
		if _minimap_tex_cache.has(bg_path):
			var cached_v: Variant = _minimap_tex_cache[bg_path]
			if cached_v is Texture2D:
				bg_tex = cached_v
		elif ResourceLoader.exists(bg_path):
			var loaded_tex := load(bg_path) as Texture2D
			if loaded_tex != null:
				_minimap_tex_cache[bg_path] = loaded_tex
				bg_tex = loaded_tex

	if bg_tex != null:
		_minimap_canvas.draw_texture_rect(bg_tex, map_rect, false, Color(0.95, 0.92, 0.86, 0.92))
	else:
		_minimap_canvas.draw_rect(map_rect, Color(0.11, 0.16, 0.13, 0.95))

	_minimap_canvas.draw_rect(map_rect, Color(0.84, 0.67, 0.34, 0.85), false, 1.2)

	var primary_id := str(_minimap_snapshot.get("primary_spot_id", ""))
	var raw_spots: Variant = _minimap_snapshot.get("spots", [])
	if raw_spots is Array:
		var spot_list: Array = raw_spots
		for item in spot_list:
			if not (item is Dictionary):
				continue
			var sd: Dictionary = item
			var sid := str(sd.get("id", ""))
			var completed := bool(sd.get("completed", false))
			var kind := str(sd.get("kind", "npc"))
			var raw_spos: Variant = sd.get("pos", Vector2.ZERO)
			var spos: Vector2 = raw_spos if raw_spos is Vector2 else Vector2.ZERO
			var mp := origin + Vector2(
				clampf(spos.x / world_size.x, 0.0, 1.0) * draw_size.x,
				clampf(spos.y / world_size.y, 0.0, 1.0) * draw_size.y
			)

			if not primary_id.is_empty() and sid == primary_id:
				var pulse := 0.5 + 0.5 * sin(_minimap_pulse * 4.2)
				_minimap_canvas.draw_arc(mp, 5.2 + pulse * 2.4, 0.0, TAU, 20, Color("#FFE27A"), 1.8)
				_minimap_canvas.draw_circle(mp, 2.8, Color("#F9D877"))
			elif not completed:
				var col := Color("#E6C265")
				match kind:
					"archive":
						col = Color("#6FD4E8")
					"challenge":
						col = Color("#F08A5D")
					"gate":
						col = Color("#6BE39A")
				_minimap_canvas.draw_circle(mp, 2.5, col)
				_minimap_canvas.draw_arc(mp, 2.7, 0.0, TAU, 12, Color(0.05, 0.04, 0.03, 0.88), 1.0)

	var raw_ppos: Variant = _minimap_snapshot.get("player_pos", Vector2.ZERO)
	var ppos: Vector2 = raw_ppos if raw_ppos is Vector2 else Vector2.ZERO
	var pp := origin + Vector2(
		clampf(ppos.x / world_size.x, 0.0, 1.0) * draw_size.x,
		clampf(ppos.y / world_size.y, 0.0, 1.0) * draw_size.y
	)
	_minimap_canvas.draw_circle(pp, 4.2, Color(0.05, 0.04, 0.03, 0.9))
	_minimap_canvas.draw_circle(pp, 3.0, Color("#5CF29D"))
	_minimap_canvas.draw_arc(pp, 4.6, 0.0, TAU, 16, Color.WHITE, 1.1)


func _build_hud() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = AssetLoader.build_theme()
	add_child(root)

	# Top Bar bergaya bilah hijau keraton & lis emas bawah tipis
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.offset_bottom = 74
	var bar_sb := StyleBoxFlat.new()
	bar_sb.bg_color = Color(0.06, 0.10, 0.08, 0.96)
	bar_sb.border_color = AssetLoader.COLOR_GOLD
	bar_sb.border_width_bottom = 2
	bar_sb.content_margin_left = 18
	bar_sb.content_margin_right = 18
	bar_sb.content_margin_top = 8
	bar_sb.content_margin_bottom = 8
	bar_sb.shadow_color = Color(0.02, 0.02, 0.01, 0.45)
	bar_sb.shadow_size = 8
	bar_sb.shadow_offset = Vector2(0, 3)
	top_bar.add_theme_stylebox_override("panel", bar_sb)
	root.add_child(top_bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	top_bar.add_child(hbox)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	hbox.add_child(title_col)

	_level_title_label = Label.new()
	_level_title_label.text = "Jejak Sang Ratu"
	_level_title_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_level_title_label.add_theme_font_size_override("font_size", 18)
	_level_title_label.add_theme_color_override("font_color", Color("#F9DF8C"))
	title_col.add_child(_level_title_label)

	_objective_label = Label.new()
	_objective_label.text = "Misi: Jelajahi arena sejarah."
	_objective_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_objective_label.add_theme_font_size_override("font_size", 14)
	_objective_label.add_theme_color_override("font_color", Color("#FFF7E6"))
	_objective_label.clip_text = true
	title_col.add_child(_objective_label)

	var score_pill := PanelContainer.new()
	score_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	score_pill.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color("#54301C"), AssetLoader.COLOR_GOLD, 6, 2, 10))
	hbox.add_child(score_pill)

	_score_label = Label.new()
	_score_label.text = "Skor: 0"
	_score_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_score_label.add_theme_font_size_override("font_size", 16)
	_score_label.add_theme_color_override("font_color", Color("#FFF7E6"))
	score_pill.add_child(_score_label)

	_archive_button = Button.new()
	_archive_button.text = "Arsip (0/9)"
	_archive_button.icon = AssetLoader.get_ui_icon("archive")
	_archive_button.custom_minimum_size = Vector2(138, 40)
	_archive_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_archive_button.focus_mode = Control.FOCUS_NONE
	_archive_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_archive_button.add_theme_font_size_override("font_size", 15)
	_archive_button.add_theme_color_override("font_color", Color("#FFF7E6"))
	_archive_button.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD))
	_archive_button.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, Color("#F9DF8C")))
	_archive_button.pressed.connect(_on_open_archives_pressed)
	hbox.add_child(_archive_button)

	_mute_button = Button.new()
	_mute_button.text = "Audio"
	_mute_button.icon = AssetLoader.get_ui_icon("speaker_on")
	_mute_button.custom_minimum_size = Vector2(106, 40)
	_mute_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mute_button.focus_mode = Control.FOCUS_NONE
	_mute_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_mute_button.add_theme_font_size_override("font_size", 15)
	_mute_button.add_theme_color_override("font_color", Color("#FFF7E6"))
	_mute_button.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
	_mute_button.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE.lightened(0.14), Color("#F9DF8C")))
	_mute_button.pressed.connect(_on_mute_pressed)
	hbox.add_child(_mute_button)

	_fullscreen_button = Button.new()
	_fullscreen_button.name = "FullscreenButton"
	_fullscreen_button.text = "Layar"
	_fullscreen_button.icon = _get_fullscreen_icon(false)
	_fullscreen_button.custom_minimum_size = Vector2(96, 40)
	_fullscreen_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fullscreen_button.focus_mode = Control.FOCUS_NONE
	_fullscreen_button.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_fullscreen_button.add_theme_font_size_override("font_size", 15)
	_fullscreen_button.add_theme_color_override("font_color", Color("#FFF7E6"))
	_fullscreen_button.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
	_fullscreen_button.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE.lightened(0.14), Color("#F9DF8C")))
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	hbox.add_child(_fullscreen_button)

	var pause_btn := Button.new()
	pause_btn.text = "Pause"
	pause_btn.icon = AssetLoader.get_ui_icon("pause")
	pause_btn.custom_minimum_size = Vector2(102, 40)
	pause_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	pause_btn.add_theme_font_size_override("font_size", 15)
	pause_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	pause_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD))
	pause_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE.lightened(0.14), Color("#F9DF8C")))
	pause_btn.pressed.connect(_toggle_pause)
	hbox.add_child(pause_btn)

	# MinimapPanel kolapsibel di pojok kanan atas di bawah top bar (74 px)
	_minimap_panel = PanelContainer.new()
	_minimap_panel.name = "MinimapPanel"
	_minimap_panel.anchor_left = 1.0
	_minimap_panel.anchor_right = 1.0
	_minimap_panel.anchor_top = 0.0
	_minimap_panel.anchor_bottom = 0.0
	var mm_sb := StyleBoxFlat.new()
	mm_sb.bg_color = Color(0.06, 0.10, 0.08, 0.90)
	mm_sb.border_color = AssetLoader.COLOR_GOLD_MUTED
	mm_sb.set_border_width_all(2)
	mm_sb.set_corner_radius_all(8)
	mm_sb.content_margin_left = 6
	mm_sb.content_margin_right = 6
	mm_sb.content_margin_top = 4
	mm_sb.content_margin_bottom = 6
	mm_sb.shadow_color = Color(0.02, 0.02, 0.01, 0.45)
	mm_sb.shadow_size = 6
	mm_sb.shadow_offset = Vector2(0, 2)
	_minimap_panel.add_theme_stylebox_override("panel", mm_sb)
	# Klik di atas peta mini tidak boleh tembus ke dunia (memicu pemain berjalan)
	_minimap_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_minimap_panel)

	var mm_vbox := VBoxContainer.new()
	mm_vbox.add_theme_constant_override("separation", 4)
	_minimap_panel.add_child(mm_vbox)

	_minimap_header_btn = Button.new()
	_minimap_header_btn.name = "MinimapToggleButton"
	_minimap_header_btn.text = "Peta [M] ▾"
	_minimap_header_btn.custom_minimum_size = Vector2(0, 24)
	_minimap_header_btn.focus_mode = Control.FOCUS_NONE
	_minimap_header_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_minimap_header_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_minimap_header_btn.add_theme_font_size_override("font_size", 12)
	_minimap_header_btn.add_theme_color_override("font_color", Color("#F9DF8C"))
	var hdr_norm := StyleBoxFlat.new()
	hdr_norm.bg_color = Color(0.11, 0.17, 0.14, 0.85)
	hdr_norm.set_corner_radius_all(4)
	hdr_norm.content_margin_left = 6
	hdr_norm.content_margin_right = 6
	hdr_norm.content_margin_top = 2
	hdr_norm.content_margin_bottom = 2
	var hdr_hover := hdr_norm.duplicate() as StyleBoxFlat
	hdr_hover.bg_color = Color(0.18, 0.26, 0.21, 0.95)
	_minimap_header_btn.add_theme_stylebox_override("normal", hdr_norm)
	_minimap_header_btn.add_theme_stylebox_override("hover", hdr_hover)
	_minimap_header_btn.add_theme_stylebox_override("pressed", hdr_hover)
	_minimap_header_btn.pressed.connect(func():
		toggle_minimap()
	)
	mm_vbox.add_child(_minimap_header_btn)

	_minimap_canvas = Control.new()
	_minimap_canvas.name = "MinimapCanvas"
	_minimap_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_minimap_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_minimap_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap_canvas.draw.connect(_draw_minimap)
	mm_vbox.add_child(_minimap_canvas)

	_apply_minimap_state()

	# Toast Banner
	_toast_panel = PanelContainer.new()
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.offset_left = -250
	_toast_panel.offset_right = 250
	_toast_panel.offset_top = 78
	_toast_panel.offset_bottom = 122
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	root.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_toast_label.add_theme_font_size_override("font_size", 14)
	_toast_label.add_theme_color_override("font_color", Color("#F5DFAA"))
	_toast_panel.add_child(_toast_label)

	_build_touch_controls(root)

	# Modal Layer di atas ChallengeLayer (45) & DialogueLayer (60)
	var modal_layer := CanvasLayer.new()
	modal_layer.name = "ModalLayer"
	modal_layer.layer = 70
	modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(modal_layer)

	var modal_root := Control.new()
	modal_root.name = "ModalRoot"
	modal_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_root.theme = AssetLoader.build_theme()
	modal_layer.add_child(modal_root)

	# === Pause Overlay ===
	_pause_overlay = _make_modal_backdrop(modal_root)
	var pause_card := PanelContainer.new()
	pause_card.custom_minimum_size = Vector2(420, 380)
	pause_card.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(26, 8))
	_pause_overlay.get_node("Center").add_child(pause_card)

	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 12)
	pause_card.add_child(pv)

	var pt := Label.new()
	pt.text = "PERMAINAN DIJEDA"
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pt.add_theme_font_override("font", AssetLoader.get_font_display(true))
	pt.add_theme_font_size_override("font_size", 22)
	pt.add_theme_color_override("font_color", Color("#F5DFAA"))
	pv.add_child(pt)

	var pdiv := ColorRect.new()
	pdiv.custom_minimum_size = Vector2(240, 1)
	pdiv.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pdiv.color = Color(0.72, 0.59, 0.29, 0.55)
	pv.add_child(pdiv)

	var resume_btn := Button.new()
	resume_btn.text = "Lanjutkan Bermain"
	resume_btn.custom_minimum_size = Vector2(0, 44)
	resume_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	resume_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	resume_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		_toggle_pause()
	)
	pv.add_child(resume_btn)

	var help_btn := Button.new()
	help_btn.text = "Petunjuk Singkat"
	help_btn.custom_minimum_size = Vector2(0, 42)
	help_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD_MUTED))
	help_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, AssetLoader.COLOR_GOLD))
	help_btn.pressed.connect(func():
		_release_all_touch_inputs()
		AudioManager.play_sfx("click")
		_help_overlay.visible = true
	)
	pv.add_child(help_btn)

	_touch_toggle_btn = Button.new()
	_touch_toggle_btn.name = "TouchToggleButton"
	_touch_toggle_btn.text = "Kontrol Sentuh HP: OFF"
	_touch_toggle_btn.custom_minimum_size = Vector2(0, 42)
	_touch_toggle_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_touch_toggle_btn.add_theme_font_size_override("font_size", 14)
	_touch_toggle_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		set_touch_controls_enabled(not is_touch_controls_enabled())
	)
	pv.add_child(_touch_toggle_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Kembali ke Menu Utama"
	menu_btn.custom_minimum_size = Vector2(0, 42)
	menu_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD_MUTED))
	menu_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE.lightened(0.1), AssetLoader.COLOR_GOLD))
	menu_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		_is_paused = false
		get_tree().paused = false
		SceneManager.change_scene(SceneManager.SCENE_MAIN_MENU)
	)
	pv.add_child(menu_btn)

	# === Archive Ledger Overlay (Sampul Kayu Jati + Lembaran Perkamen) ===
	_archive_overlay = _make_modal_backdrop(modal_root)
	var arch_cover := PanelContainer.new()
	arch_cover.custom_minimum_size = Vector2(820, 540)
	arch_cover.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 10))
	_archive_overlay.get_node("Center").add_child(arch_cover)

	var arch_page := PanelContainer.new()
	arch_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arch_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arch_page.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(20, 3))
	arch_cover.add_child(arch_page)

	var av := VBoxContainer.new()
	av.add_theme_constant_override("separation", 12)
	arch_page.add_child(av)

	var ah := HBoxContainer.new()
	av.add_child(ah)
	var at := Label.new()
	at.text = "BUNDEL CATATAN ARSIP SEJARAH"
	at.add_theme_font_override("font", AssetLoader.get_font_display(true))
	at.add_theme_font_size_override("font_size", 21)
	at.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	at.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ah.add_child(at)
	var aclose := Button.new()
	aclose.text = "Tutup ✕"
	aclose.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	aclose.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	aclose.pressed.connect(func():
		AudioManager.play_sfx("click")
		_archive_overlay.visible = false
	)
	ah.add_child(aclose)

	var arule := ColorRect.new()
	arule.custom_minimum_size = Vector2(0, 2)
	arule.color = AssetLoader.COLOR_PARCHMENT_RULE
	av.add_child(arule)

	var ascroll := ScrollContainer.new()
	ascroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	av.add_child(ascroll)

	_archive_list_vbox = VBoxContainer.new()
	_archive_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_archive_list_vbox.add_theme_constant_override("separation", 10)
	ascroll.add_child(_archive_list_vbox)

	# === Single Archive Discovery Popup (Folio Manuskrip Lontar ala Valiant Hearts / Pentiment) ===
	_archive_popup_overlay = _make_modal_backdrop(modal_root)
	var ap_cover := PanelContainer.new()
	ap_cover.custom_minimum_size = Vector2(720, 420)
	ap_cover.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(AssetLoader.COLOR_WOOD_DARK, AssetLoader.COLOR_GOLD_MUTED, 6, 2, 10))
	_archive_popup_overlay.get_node("Center").add_child(ap_cover)

	var ap_card := PanelContainer.new()
	ap_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ap_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ap_card.add_theme_stylebox_override("panel", AssetLoader.create_parchment_style(24, 3))
	ap_cover.add_child(ap_card)

	var apv := VBoxContainer.new()
	apv.add_theme_constant_override("separation", 10)
	ap_card.add_child(apv)

	var ap_kicker := Label.new()
	ap_kicker.text = "CATATAN ARSIP SEJARAH | JEPARA ABAD XVI"
	ap_kicker.add_theme_font_override("font", AssetLoader.get_font_display(false))
	ap_kicker.add_theme_font_size_override("font_size", 11)
	ap_kicker.add_theme_color_override("font_color", AssetLoader.COLOR_GOLD_DARK)
	apv.add_child(ap_kicker)

	var aph := HBoxContainer.new()
	aph.add_theme_constant_override("separation", 12)
	apv.add_child(aph)

	_archive_popup_title = Label.new()
	_archive_popup_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_archive_popup_title.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_archive_popup_title.add_theme_font_size_override("font_size", 22)
	_archive_popup_title.add_theme_color_override("font_color", AssetLoader.COLOR_INK)
	_archive_popup_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	aph.add_child(_archive_popup_title)

	_archive_popup_tag_panel = PanelContainer.new()
	_archive_popup_tag_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	aph.add_child(_archive_popup_tag_panel)

	_archive_popup_tag_label = Label.new()
	_archive_popup_tag_label.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_archive_popup_tag_label.add_theme_font_size_override("font_size", 12)
	_archive_popup_tag_label.add_theme_color_override("font_color", Color("#F8F1E3"))
	_archive_popup_tag_panel.add_child(_archive_popup_tag_label)

	var ap_rule := ColorRect.new()
	ap_rule.custom_minimum_size = Vector2(0, 2)
	ap_rule.color = AssetLoader.COLOR_PARCHMENT_RULE
	apv.add_child(ap_rule)

	_archive_popup_body = RichTextLabel.new()
	_archive_popup_body.bbcode_enabled = true
	_archive_popup_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_archive_popup_body.add_theme_font_override("normal_font", AssetLoader.get_font_serif(false, false))
	_archive_popup_body.add_theme_font_override("bold_font", AssetLoader.get_font_serif(true, false))
	_archive_popup_body.add_theme_font_override("italics_font", AssetLoader.get_font_serif(false, true))
	_archive_popup_body.add_theme_font_size_override("normal_font_size", 16)
	_archive_popup_body.add_theme_color_override("default_color", AssetLoader.COLOR_INK)
	apv.add_child(_archive_popup_body)

	var ap_rule2 := ColorRect.new()
	ap_rule2.custom_minimum_size = Vector2(0, 1)
	ap_rule2.color = AssetLoader.COLOR_PARCHMENT_RULE
	apv.add_child(ap_rule2)

	var apf := HBoxContainer.new()
	apf.add_theme_constant_override("separation", 12)
	apv.add_child(apf)

	_archive_popup_ref = Label.new()
	_archive_popup_ref.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_archive_popup_ref.add_theme_font_override("font", AssetLoader.get_font_serif(false, true))
	_archive_popup_ref.add_theme_font_size_override("font_size", 12)
	_archive_popup_ref.add_theme_color_override("font_color", AssetLoader.COLOR_INK_MUTED)
	_archive_popup_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	apf.add_child(_archive_popup_ref)

	var ap_ok := Button.new()
	ap_ok.text = "Simpan ke Catatan ✓"
	ap_ok.custom_minimum_size = Vector2(180, 38)
	ap_ok.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	ap_ok.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	ap_ok.pressed.connect(func():
		AudioManager.play_sfx("click")
		_archive_popup_overlay.visible = false
	)
	apf.add_child(ap_ok)

	# === Quick Help Overlay inside Pause ===
	_help_overlay = _make_modal_backdrop(modal_root)
	var hc := PanelContainer.new()
	hc.custom_minimum_size = Vector2(580, 340)
	hc.add_theme_stylebox_override("panel", AssetLoader.create_heritage_panel_style(24, 8))
	_help_overlay.get_node("Center").add_child(hc)

	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 12)
	hc.add_child(hv)

	var htitle := Label.new()
	htitle.text = "PETUNJUK SINGKAT"
	htitle.add_theme_font_override("font", AssetLoader.get_font_display(true))
	htitle.add_theme_font_size_override("font_size", 20)
	htitle.add_theme_color_override("font_color", Color("#F5DFAA"))
	hv.add_child(htitle)

	var hbody := Label.new()
	hbody.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hbody.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbody.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	hbody.add_theme_font_size_override("font_size", 15)
	hbody.text = (
		"- Gerak: WASD, Panah, atau klik lantai arena.\n"
		+ "- Interaksi: Dekati tokoh/arsip lalu tekan E atau klik ikonnya.\n"
		+ "- Peta Mini: Tekan M atau klik tombol Peta [M].\n"
		+ "- Skor: Misi +30 | Tantangan +10 | Bongkar Muat +35 | Arsip +5.\n"
		+ "- Label: FAKTA (sejarah), TRADISI (babad/tutur), FIKSI GAME (pemandu)."
	)
	hv.add_child(hbody)

	var hclose := Button.new()
	hclose.text = "Tutup"
	hclose.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	hclose.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	hclose.pressed.connect(func():
		AudioManager.play_sfx("click")
		_help_overlay.visible = false
	)
	hv.add_child(hclose)


func _make_modal_backdrop(parent: Control) -> Control:
	var wrap := Control.new()
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.visible = false
	parent.add_child(wrap)

	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.07, 0.06, 0.72)
	wrap.add_child(dim)

	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(center)
	return wrap


func _get_fullscreen_icon(is_fs: bool) -> Texture2D:
	var key := "fs_exit" if is_fs else "fs_enter"
	if _hud_icon_cache.has(key):
		var cached_tex: Variant = _hud_icon_cache[key]
		if cached_tex is Texture2D:
			return cached_tex

	var sz := 24
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var col := Color("#F9DF8C")

	if is_fs:
		# Empat sudut mengarah ke dalam (mode jendela)
		for i in range(5):
			img.set_pixel(4 + i, 8, col)
			img.set_pixel(8, 4 + i, col)
			img.set_pixel(15 + i, 8, col)
			img.set_pixel(15, 4 + i, col)
			img.set_pixel(4 + i, 15, col)
			img.set_pixel(8, 15 + i, col)
			img.set_pixel(15 + i, 15, col)
			img.set_pixel(15, 15 + i, col)
	else:
		# Empat sudut mengarah ke luar (mode layar penuh)
		for i in range(6):
			img.set_pixel(4 + i, 4, col)
			img.set_pixel(4, 4 + i, col)
			img.set_pixel(14 + i, 4, col)
			img.set_pixel(19, 4 + i, col)
			img.set_pixel(4 + i, 19, col)
			img.set_pixel(4, 14 + i, col)
			img.set_pixel(14 + i, 19, col)
			img.set_pixel(19, 14 + i, col)
		for d in range(2):
			img.set_pixel(5 + d, 5 + d, col)
			img.set_pixel(18 - d, 5 + d, col)
			img.set_pixel(5 + d, 18 - d, col)
			img.set_pixel(18 - d, 18 - d, col)

	var tex := ImageTexture.create_from_image(img)
	_hud_icon_cache[key] = tex
	return tex


func _build_touch_controls(root: Control) -> void:
	_touch_overlay = Control.new()
	_touch_overlay.name = "MobileTouchControls"
	_touch_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_overlay.visible = _touch_controls_enabled
	root.add_child(_touch_overlay)

	# Bottom-left: Circular dark-jade/gold Virtual Analog Pad (132x132 px)
	_touch_pad = Control.new()
	_touch_pad.name = "VirtualAnalogPad"
	_touch_pad.anchor_left = 0.0
	_touch_pad.anchor_right = 0.0
	_touch_pad.anchor_top = 1.0
	_touch_pad.anchor_bottom = 1.0
	_touch_pad.offset_left = 28.0
	_touch_pad.offset_top = -160.0
	_touch_pad.offset_right = 160.0
	_touch_pad.offset_bottom = -28.0
	_touch_pad.custom_minimum_size = Vector2(132, 132)
	_touch_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	_touch_pad.draw.connect(_draw_virtual_pad)
	_touch_pad.gui_input.connect(_on_pad_gui_input)
	_touch_overlay.add_child(_touch_pad)

	# Bottom-right: Circular thumb-friendly "[E] Aksi" Button (76x76 px)
	_touch_action_btn = Button.new()
	_touch_action_btn.name = "TouchActionButton"
	_touch_action_btn.text = "[E] Aksi"
	_touch_action_btn.anchor_left = 1.0
	_touch_action_btn.anchor_right = 1.0
	_touch_action_btn.anchor_top = 1.0
	_touch_action_btn.anchor_bottom = 1.0
	_touch_action_btn.offset_left = -104.0
	_touch_action_btn.offset_top = -104.0
	_touch_action_btn.offset_right = -28.0
	_touch_action_btn.offset_bottom = -28.0
	_touch_action_btn.custom_minimum_size = Vector2(76, 76)
	_touch_action_btn.focus_mode = Control.FOCUS_NONE
	_touch_action_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_touch_action_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_touch_action_btn.add_theme_font_size_override("font_size", 12)
	_touch_action_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	_touch_action_btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	_touch_action_btn.add_theme_color_override("font_pressed_color", Color("#F9DF8C"))

	var act_norm := StyleBoxFlat.new()
	act_norm.bg_color = Color(0.62, 0.23, 0.17, 0.78)
	act_norm.border_color = AssetLoader.COLOR_GOLD
	act_norm.set_border_width_all(2)
	act_norm.set_corner_radius_all(38)
	act_norm.content_margin_left = 4
	act_norm.content_margin_right = 4
	act_norm.content_margin_top = 4
	act_norm.content_margin_bottom = 4
	act_norm.shadow_color = Color(0.03, 0.02, 0.01, 0.45)
	act_norm.shadow_size = 6
	act_norm.shadow_offset = Vector2(0, 2)

	var act_hover := act_norm.duplicate() as StyleBoxFlat
	act_hover.bg_color = Color(0.74, 0.28, 0.20, 0.88)
	act_hover.border_color = Color("#F9DF8C")

	var act_pressed := act_norm.duplicate() as StyleBoxFlat
	act_pressed.bg_color = Color(0.84, 0.34, 0.24, 0.96)
	act_pressed.border_color = Color("#FFE694")
	act_pressed.set_border_width_all(3)

	_touch_action_btn.add_theme_stylebox_override("normal", act_norm)
	_touch_action_btn.add_theme_stylebox_override("hover", act_hover)
	_touch_action_btn.add_theme_stylebox_override("pressed", act_pressed)
	_touch_action_btn.gui_input.connect(_on_action_btn_gui_input)
	_touch_action_btn.button_down.connect(func(): _set_interact_held(true))
	_touch_action_btn.button_up.connect(func(): _set_interact_held(false))
	_touch_overlay.add_child(_touch_action_btn)


func _refresh_touch_controls_ui() -> void:
	if _touch_overlay != null:
		_touch_overlay.visible = _touch_controls_enabled
	if _touch_toggle_btn != null:
		_touch_toggle_btn.text = "Kontrol Sentuh HP: ON" if _touch_controls_enabled else "Kontrol Sentuh HP: OFF"
		var bg_col := AssetLoader.COLOR_SUCCESS if _touch_controls_enabled else AssetLoader.COLOR_JADE_SURFACE
		var bd_col := Color("#F9DF8C") if _touch_controls_enabled else AssetLoader.COLOR_GOLD_MUTED
		_touch_toggle_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(bg_col, bd_col))
		_touch_toggle_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(bg_col.lightened(0.12), Color("#F9DF8C")))
	if _touch_pad != null and DisplayServer.get_name() != "headless":
		_touch_pad.queue_redraw()


func _draw_virtual_pad() -> void:
	if _touch_pad == null:
		return
	var pad_size: Vector2 = _touch_pad.size if _touch_pad.size.x > 10.0 else Vector2(132.0, 132.0)
	var center: Vector2 = pad_size * 0.5
	var outer_r: float = minf(pad_size.x, pad_size.y) * 0.5 - 3.0

	# Latar lingkaran semi-transparan hijau keraton
	_touch_pad.draw_circle(center, outer_r, Color(0.07, 0.13, 0.10, 0.62))
	_touch_pad.draw_arc(center, outer_r - 2.0, 0.0, TAU, 48, Color(0.03, 0.05, 0.04, 0.72), 2.5)
	_touch_pad.draw_arc(center, outer_r, 0.0, TAU, 48, Color(0.83, 0.64, 0.30, 0.85), 2.2)
	_touch_pad.draw_arc(center, outer_r * 0.64, 0.0, TAU, 36, Color(0.83, 0.64, 0.30, 0.25), 1.3)

	# Penanda arah mata angin (segitiga kecil, tanpa garis silang)
	var arrow_dist: float = outer_r - 12.0
	var arrow_col := Color(0.96, 0.86, 0.58, 0.58)
	for dir_vec in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var dv: Vector2 = dir_vec
		var perp := Vector2(-dv.y, dv.x)
		var tip := center + dv * (arrow_dist + 4.5)
		var base_l := center + dv * (arrow_dist - 2.5) + perp * 4.5
		var base_r := center + dv * (arrow_dist - 2.5) - perp * 4.5
		_touch_pad.draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), arrow_col)

	# Tombol jempol analog yang dapat digeser
	var is_active := (_stick_touch_index != -1 or _stick_mouse_down)
	var knob_pos: Vector2 = center + _stick_offset
	var knob_r: float = 24.0
	_touch_pad.draw_circle(knob_pos + Vector2(0.0, 2.0), knob_r, Color(0.02, 0.03, 0.02, 0.42))
	var knob_col := Color(0.22, 0.38, 0.30, 0.90) if is_active else Color(0.13, 0.24, 0.19, 0.82)
	var knob_rim := Color("#FFE694") if is_active else AssetLoader.COLOR_GOLD
	_touch_pad.draw_circle(knob_pos, knob_r, knob_col)
	_touch_pad.draw_arc(knob_pos, knob_r, 0.0, TAU, 32, knob_rim, 2.2)
	_touch_pad.draw_arc(knob_pos, knob_r - 5.0, 0.0, TAU, 24, Color(0.98, 0.88, 0.56, 0.38), 1.2)
	_touch_pad.draw_circle(knob_pos, 4.5, Color(0.98, 0.88, 0.56, 0.72 if is_active else 0.45))


func _on_pad_gui_input(event: InputEvent) -> void:
	if not _touch_controls_enabled or _is_paused or is_any_overlay_open() or DialogueManager.is_dialogue_active():
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			if _stick_touch_index == -1:
				_stick_touch_index = st.index
				_update_stick_from_local_pos(st.position)
				_touch_pad.accept_event()
		elif st.index == _stick_touch_index:
			_reset_stick()
			_touch_pad.accept_event()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if sd.index == _stick_touch_index:
			_update_stick_from_local_pos(sd.position)
			_touch_pad.accept_event()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _stick_touch_index == -1:
				_stick_mouse_down = true
				_update_stick_from_local_pos(mb.position)
				_touch_pad.accept_event()
			elif not mb.pressed and _stick_mouse_down:
				_stick_mouse_down = false
				_reset_stick()
				_touch_pad.accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if _stick_mouse_down and _stick_touch_index == -1:
			_update_stick_from_local_pos(mm.position)
			_touch_pad.accept_event()


func _on_action_btn_gui_input(event: InputEvent) -> void:
	if not _touch_controls_enabled or _is_paused or is_any_overlay_open() or DialogueManager.is_dialogue_active():
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			if _action_touch_index == -1:
				_action_touch_index = st.index
				_set_interact_held(true)
				if _touch_action_btn != null:
					_touch_action_btn.modulate = Color(1.12, 1.08, 0.96, 1.0)
					_touch_action_btn.accept_event()
		elif st.index == _action_touch_index:
			_action_touch_index = -1
			_set_interact_held(false)
			if _touch_action_btn != null:
				_touch_action_btn.modulate = Color.WHITE
				_touch_action_btn.accept_event()


func _update_stick_from_local_pos(local_pos: Vector2) -> void:
	var pad_size: Vector2 = _touch_pad.size if (_touch_pad != null and _touch_pad.size.x > 10.0) else Vector2(132.0, 132.0)
	var center: Vector2 = pad_size * 0.5
	var max_radius: float = 40.0
	var deadzone: float = 10.0
	var delta: Vector2 = local_pos - center
	var dist: float = delta.length()
	_stick_offset = delta.normalized() * max_radius if dist > max_radius else delta

	var norm: Vector2 = (_stick_offset / max_radius) if dist >= deadzone else Vector2.ZERO
	var threshold: float = 0.28
	_apply_move_action("move_left", norm.x < -threshold, clampf(-norm.x, 0.35, 1.0))
	_apply_move_action("move_right", norm.x > threshold, clampf(norm.x, 0.35, 1.0))
	_apply_move_action("move_up", norm.y < -threshold, clampf(-norm.y, 0.35, 1.0))
	_apply_move_action("move_down", norm.y > threshold, clampf(norm.y, 0.35, 1.0))

	if _touch_pad != null and DisplayServer.get_name() != "headless":
		_touch_pad.queue_redraw()


func _apply_move_action(action_name: String, want_pressed: bool, _strength: float) -> void:
	if want_pressed:
		# Kekuatan penuh agar tidak terpotong deadzone 0.5 milik Input.get_vector()
		Input.action_press(action_name, 1.0)
		_touch_actions_held[action_name] = true
	elif bool(_touch_actions_held.get(action_name, false)):
		Input.action_release(action_name)
		_touch_actions_held[action_name] = false


func _reset_stick() -> void:
	_stick_touch_index = -1
	_stick_mouse_down = false
	_stick_offset = Vector2.ZERO
	for act in ["move_left", "move_right", "move_up", "move_down"]:
		if bool(_touch_actions_held.get(act, false)):
			Input.action_release(act)
			_touch_actions_held[act] = false
	if _touch_pad != null and DisplayServer.get_name() != "headless":
		_touch_pad.queue_redraw()


func _set_interact_held(pressed: bool) -> void:
	var was_held: bool = bool(_touch_actions_held.get("interact", false))
	if pressed == was_held:
		return
	_touch_actions_held["interact"] = pressed
	if pressed:
		Input.action_press("interact")
	else:
		Input.action_release("interact")
	if is_inside_tree():
		var vp := get_viewport()
		if vp != null:
			var ev := InputEventAction.new()
			ev.action = "interact"
			ev.pressed = pressed
			ev.strength = 1.0 if pressed else 0.0
			vp.push_input(ev)


func _release_all_touch_inputs() -> void:
	_reset_stick()
	_action_touch_index = -1
	if bool(_touch_actions_held.get("interact", false)):
		_set_interact_held(false)
	if _touch_action_btn != null and is_instance_valid(_touch_action_btn):
		_touch_action_btn.modulate = Color.WHITE
