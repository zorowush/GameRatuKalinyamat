extends Control
## Panel samping kanan (Hamburger Side Drawer) bergaya Hijau Keraton & Emas Pudar.
## Dipakai bersama di Menu Utama ("main_menu") dan Gameplay HUD ("gameplay").

signal drawer_closed()
signal reset_requested()
signal resume_requested()
signal help_requested()
signal touch_toggled(enabled: bool)
signal main_menu_requested()

const DRAWER_WIDTH := 388.0

var _mode: String = "main_menu"
var _is_open: bool = false
var _syncing_ui: bool = false
var _volume_dirty: bool = false
var _slide_tween: Tween

var _backdrop: ColorRect
var _drawer_panel: PanelContainer
var _title_label: Label
var _bgm_value_label: Label
var _bgm_slider: HSlider
var _sfx_value_label: Label
var _sfx_slider: HSlider
var _mute_btn: Button
var _fullscreen_btn: Button
var _touch_btn: Button
var _stats_label: Label
var _reset_btn: Button
var _gameplay_actions_box: VBoxContainer
var _main_menu_actions_box: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()
	if not AudioManager.mute_changed.is_connected(_on_audio_mute_changed):
		AudioManager.mute_changed.connect(_on_audio_mute_changed)
	if not AudioManager.volumes_changed.is_connected(_on_audio_volumes_changed):
		AudioManager.volumes_changed.connect(_on_audio_volumes_changed)
	refresh_state()


func _exit_tree() -> void:
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = null
	if AudioManager.mute_changed.is_connected(_on_audio_mute_changed):
		AudioManager.mute_changed.disconnect(_on_audio_mute_changed)
	if AudioManager.volumes_changed.is_connected(_on_audio_volumes_changed):
		AudioManager.volumes_changed.disconnect(_on_audio_volumes_changed)


func setup(mode: String) -> void:
	_mode = "gameplay" if mode == "gameplay" else "main_menu"
	_apply_mode_visibility()
	refresh_state()


func is_open() -> bool:
	return _is_open


func open_drawer() -> void:
	refresh_state()
	if _is_open and visible:
		return
	_is_open = true
	visible = true
	if _drawer_panel == null:
		return
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	if DisplayServer.get_name() == "headless":
		_drawer_panel.offset_left = -DRAWER_WIDTH
		_drawer_panel.offset_right = 0.0
		if _backdrop != null:
			_backdrop.modulate.a = 1.0
		return
	_drawer_panel.offset_left = 0.0
	_drawer_panel.offset_right = DRAWER_WIDTH
	if _backdrop != null:
		_backdrop.modulate.a = 0.0
	_slide_tween = create_tween().set_parallel(true)
	_slide_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_slide_tween.tween_property(_drawer_panel, "offset_left", -DRAWER_WIDTH, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_drawer_panel, "offset_right", 0.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _backdrop != null:
		_slide_tween.tween_property(_backdrop, "modulate:a", 1.0, 0.16)


func close_drawer(emit_closed: bool = true) -> void:
	if _volume_dirty:
		GameManager.save_game()
		_volume_dirty = false
	if not _is_open:
		visible = false
		return
	_is_open = false
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	visible = false
	if emit_closed:
		drawer_closed.emit()


func refresh_state() -> void:
	if _bgm_slider == null:
		return
	_syncing_ui = true
	var bgm_pct: int = int(roundf(AudioManager.get_bgm_volume() * 100.0))
	var sfx_pct: int = int(roundf(AudioManager.get_sfx_volume() * 100.0))
	_bgm_slider.value = float(bgm_pct)
	_sfx_slider.value = float(sfx_pct)
	_bgm_value_label.text = "%d%%" % bgm_pct
	_sfx_value_label.text = "%d%%" % sfx_pct
	_syncing_ui = false

	var muted: bool = AudioManager.is_muted()
	if _mute_btn != null:
		_mute_btn.text = "Suara: Bisu" if muted else "Suara: Aktif"
		_mute_btn.icon = AssetLoader.get_ui_icon("speaker_off" if muted else "speaker_on")
		var mute_bg := Color("#4D231C") if muted else AssetLoader.COLOR_JADE_SURFACE
		var mute_bd := Color("#E89278") if muted else AssetLoader.COLOR_GOLD_MUTED
		_mute_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(mute_bg, mute_bd))
		_mute_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(mute_bg.lightened(0.14), AssetLoader.COLOR_GOLD))

	if _fullscreen_btn != null:
		var is_fs := _is_fullscreen_active()
		_fullscreen_btn.text = "Mode Layar: Jendela" if is_fs else "Mode Layar: Layar Penuh"
		_fullscreen_btn.icon = AssetLoader.get_ui_icon("windowed" if is_fs else "fullscreen")

	if _touch_btn != null:
		var touch_on := _get_touch_controls_enabled()
		_touch_btn.text = "Kontrol Sentuh HP: ON" if touch_on else "Kontrol Sentuh HP: OFF"
		var touch_bg := AssetLoader.COLOR_SUCCESS if touch_on else AssetLoader.COLOR_JADE_SURFACE
		var touch_bd := Color("#F9DF8C") if touch_on else AssetLoader.COLOR_GOLD_MUTED
		_touch_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(touch_bg, touch_bd))
		_touch_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(touch_bg.lightened(0.12), Color("#F9DF8C")))

	if _stats_label != null:
		var badge_names: String = ", ".join(GameManager.badges) if not GameManager.badges.is_empty() else "Belum ada"
		_stats_label.text = "Skor: %d  |  Level: %d/3  |  Arsip: %d/9\nLencana: %d/3 (%s)" % [
			GameManager.total_score,
			GameManager.unlocked_level,
			GameManager.get_archive_count(),
			GameManager.badges.size(),
			badge_names,
		]

	if _reset_btn != null:
		var has_any_progress: bool = GameManager.has_save_progress() or GameManager.opening_cutscene_seen
		_reset_btn.disabled = not has_any_progress


func _build_ui() -> void:
	theme = AssetLoader.build_theme()

	_backdrop = ColorRect.new()
	_backdrop.name = "DrawerBackdrop"
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.04, 0.06, 0.05, 0.56)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(_on_backdrop_gui_input)
	add_child(_backdrop)

	_drawer_panel = PanelContainer.new()
	_drawer_panel.name = "DrawerPanel"
	_drawer_panel.anchor_left = 1.0
	_drawer_panel.anchor_right = 1.0
	_drawer_panel.anchor_top = 0.0
	_drawer_panel.anchor_bottom = 1.0
	_drawer_panel.offset_left = -DRAWER_WIDTH
	_drawer_panel.offset_right = 0.0
	_drawer_panel.offset_top = 0.0
	_drawer_panel.offset_bottom = 0.0
	_drawer_panel.custom_minimum_size = Vector2(DRAWER_WIDTH, 0.0)
	_drawer_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_drawer_panel.add_theme_stylebox_override("panel", _build_drawer_panel_style())
	add_child(_drawer_panel)

	var main_col := VBoxContainer.new()
	main_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_col.add_theme_constant_override("separation", 12)
	_drawer_panel.add_child(main_col)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	main_col.add_child(header)

	_title_label = Label.new()
	_title_label.text = "MENU & PENGATURAN"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_override("font", AssetLoader.get_font_display(true))
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#F5DFAA"))
	header.add_child(_title_label)

	var close_btn := Button.new()
	close_btn.name = "CloseDrawerButton"
	close_btn.text = "Tutup"
	close_btn.custom_minimum_size = Vector2(82, 34)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	close_btn.add_theme_font_size_override("font_size", 13)
	close_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	close_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	close_btn.add_theme_stylebox_override("pressed", AssetLoader.create_wood_button_style(false, true))
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		close_drawer(true)
	)
	header.add_child(close_btn)

	main_col.add_child(_make_brass_divider())

	# Sub-card 1: Pengaturan Suara (2 slider + tombol bisu cepat)
	var sound_card := _make_sub_card("PENGATURAN SUARA")
	main_col.add_child(sound_card)
	var sound_v := sound_card.get_child(0) as VBoxContainer

	var bgm_row := HBoxContainer.new()
	sound_v.add_child(bgm_row)
	var bgm_lbl := _make_row_label("Musik Latar (BGM)")
	bgm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bgm_row.add_child(bgm_lbl)
	_bgm_value_label = _make_value_label("70%")
	_bgm_value_label.name = "BgmValueLabel"
	bgm_row.add_child(_bgm_value_label)

	_bgm_slider = _make_volume_slider("BgmVolumeSlider")
	_bgm_slider.value_changed.connect(_on_bgm_slider_changed)
	_bgm_slider.drag_ended.connect(_on_bgm_slider_drag_ended)
	sound_v.add_child(_bgm_slider)

	var sfx_row := HBoxContainer.new()
	sound_v.add_child(sfx_row)
	var sfx_lbl := _make_row_label("Efek Suara (SFX)")
	sfx_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sfx_row.add_child(sfx_lbl)
	_sfx_value_label = _make_value_label("85%")
	_sfx_value_label.name = "SfxValueLabel"
	sfx_row.add_child(_sfx_value_label)

	_sfx_slider = _make_volume_slider("SfxVolumeSlider")
	_sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	_sfx_slider.drag_ended.connect(_on_sfx_slider_drag_ended)
	sound_v.add_child(_sfx_slider)

	_mute_btn = Button.new()
	_mute_btn.name = "MuteToggleButton"
	_mute_btn.text = "Suara: Aktif"
	_mute_btn.custom_minimum_size = Vector2(0, 38)
	_mute_btn.focus_mode = Control.FOCUS_NONE
	_mute_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_mute_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_mute_btn.add_theme_font_size_override("font_size", 14)
	_mute_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	_mute_btn.pressed.connect(_on_mute_pressed)
	sound_v.add_child(_mute_btn)

	# Sub-card 2: Tampilan & Kontrol
	var display_card := _make_sub_card("TAMPILAN & KONTROL")
	main_col.add_child(display_card)
	var display_v := display_card.get_child(0) as VBoxContainer

	_fullscreen_btn = Button.new()
	_fullscreen_btn.name = "FullscreenButton"
	_fullscreen_btn.text = "Mode Layar: Layar Penuh"
	_fullscreen_btn.icon = AssetLoader.get_ui_icon("fullscreen")
	_fullscreen_btn.custom_minimum_size = Vector2(0, 38)
	_fullscreen_btn.focus_mode = Control.FOCUS_NONE
	_fullscreen_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_fullscreen_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_fullscreen_btn.add_theme_font_size_override("font_size", 14)
	_fullscreen_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	_fullscreen_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD_MUTED))
	_fullscreen_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE.lightened(0.14), AssetLoader.COLOR_GOLD))
	_fullscreen_btn.pressed.connect(_on_fullscreen_pressed)
	display_v.add_child(_fullscreen_btn)

	_touch_btn = Button.new()
	_touch_btn.name = "TouchToggleButton"
	_touch_btn.text = "Kontrol Sentuh HP: OFF"
	_touch_btn.custom_minimum_size = Vector2(0, 38)
	_touch_btn.focus_mode = Control.FOCUS_NONE
	_touch_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_touch_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_touch_btn.add_theme_font_size_override("font_size", 14)
	_touch_btn.add_theme_color_override("font_color", Color("#FFF7E6"))
	_touch_btn.pressed.connect(_on_touch_pressed)
	display_v.add_child(_touch_btn)

	# Aksi Menu Utama
	_main_menu_actions_box = VBoxContainer.new()
	_main_menu_actions_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_main_menu_actions_box.add_theme_constant_override("separation", 10)
	main_col.add_child(_main_menu_actions_box)

	var stats_card := _make_sub_card("PROGRES PERMAINAN")
	_main_menu_actions_box.add_child(stats_card)
	var stats_v := stats_card.get_child(0) as VBoxContainer
	_stats_label = Label.new()
	_stats_label.name = "DrawerStatsLabel"
	_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_label.add_theme_font_override("font", AssetLoader.get_font_ui(false))
	_stats_label.add_theme_font_size_override("font_size", 13)
	_stats_label.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM)
	_stats_label.text = "Skor: 0  |  Level: 1/3  |  Arsip: 0/9\nLencana: 0/3 (Belum ada)"
	stats_v.add_child(_stats_label)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_menu_actions_box.add_child(spacer)

	_reset_btn = Button.new()
	_reset_btn.name = "ResetProgressButton"
	_reset_btn.text = "Reset Progres"
	_reset_btn.icon = AssetLoader.get_ui_icon("reset", Color("#F5C396"))
	_reset_btn.custom_minimum_size = Vector2(0, 42)
	_reset_btn.focus_mode = Control.FOCUS_NONE
	_reset_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_reset_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	_reset_btn.add_theme_font_size_override("font_size", 14)
	_reset_btn.add_theme_color_override("font_color", Color("#FFF1E3"))
	_reset_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_TERRACOTTA_DARK, Color("#D48A5A")))
	_reset_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_TERRACOTTA, Color("#F9DF8C")))
	_reset_btn.add_theme_stylebox_override("disabled", AssetLoader.create_button_style(Color("#2D2521"), Color("#5C5047")))
	_reset_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		reset_requested.emit()
	)
	_main_menu_actions_box.add_child(_reset_btn)

	# Aksi Dalam Game
	_gameplay_actions_box = VBoxContainer.new()
	_gameplay_actions_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gameplay_actions_box.add_theme_constant_override("separation", 10)
	main_col.add_child(_gameplay_actions_box)

	_gameplay_actions_box.add_child(_make_brass_divider())

	var g_spacer := Control.new()
	g_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	g_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_actions_box.add_child(g_spacer)

	var resume_btn := Button.new()
	resume_btn.name = "ResumeButton"
	resume_btn.text = "Lanjutkan Bermain"
	resume_btn.custom_minimum_size = Vector2(0, 42)
	resume_btn.focus_mode = Control.FOCUS_NONE
	resume_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	resume_btn.add_theme_font_override("font", AssetLoader.get_font_display(true))
	resume_btn.add_theme_font_size_override("font_size", 15)
	resume_btn.add_theme_color_override("font_color", Color("#F8E7BF"))
	resume_btn.add_theme_stylebox_override("normal", AssetLoader.create_wood_button_style(false, false))
	resume_btn.add_theme_stylebox_override("hover", AssetLoader.create_wood_button_style(true, false))
	resume_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		resume_requested.emit()
	)
	_gameplay_actions_box.add_child(resume_btn)

	var help_btn := Button.new()
	help_btn.name = "HelpButton"
	help_btn.text = "Petunjuk Singkat"
	help_btn.custom_minimum_size = Vector2(0, 38)
	help_btn.focus_mode = Control.FOCUS_NONE
	help_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	help_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	help_btn.add_theme_font_size_override("font_size", 14)
	help_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL_DARK, AssetLoader.COLOR_GOLD_MUTED))
	help_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_SEA_TEAL, AssetLoader.COLOR_GOLD))
	help_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		help_requested.emit()
	)
	_gameplay_actions_box.add_child(help_btn)

	var menu_btn := Button.new()
	menu_btn.name = "MainMenuButton"
	menu_btn.text = "Kembali ke Menu Utama"
	menu_btn.custom_minimum_size = Vector2(0, 38)
	menu_btn.focus_mode = Control.FOCUS_NONE
	menu_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	menu_btn.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	menu_btn.add_theme_font_size_override("font_size", 14)
	menu_btn.add_theme_stylebox_override("normal", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE, AssetLoader.COLOR_GOLD_MUTED))
	menu_btn.add_theme_stylebox_override("hover", AssetLoader.create_button_style(AssetLoader.COLOR_JADE_SURFACE.lightened(0.12), AssetLoader.COLOR_GOLD))
	menu_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		main_menu_requested.emit()
	)
	_gameplay_actions_box.add_child(menu_btn)

	_apply_mode_visibility()


func _apply_mode_visibility() -> void:
	if _title_label != null:
		_title_label.text = "JEDA & PENGATURAN" if _mode == "gameplay" else "MENU & PENGATURAN"
	if _main_menu_actions_box != null:
		_main_menu_actions_box.visible = (_mode == "main_menu")
	if _gameplay_actions_box != null:
		_gameplay_actions_box.visible = (_mode == "gameplay")


func _build_drawer_panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.11, 0.09, 0.98)
	sb.border_color = AssetLoader.COLOR_GOLD
	sb.border_width_left = 2
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	sb.shadow_color = Color(0.02, 0.02, 0.01, 0.55)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(-4, 0)
	return sb


func _make_sub_card(heading_text: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", AssetLoader.create_panel_style(Color(0.10, 0.16, 0.13, 0.94), AssetLoader.COLOR_GOLD_MUTED, 6, 1, 12))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)

	var h := Label.new()
	h.text = heading_text
	h.add_theme_font_override("font", AssetLoader.get_font_display(true))
	h.add_theme_font_size_override("font_size", 13)
	h.add_theme_color_override("font_color", Color("#E8C472"))
	v.add_child(h)
	return card


func _make_brass_divider() -> VBoxContainer:
	var rule_box := VBoxContainer.new()
	rule_box.add_theme_constant_override("separation", 2)
	rule_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top_line := ColorRect.new()
	top_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_line.custom_minimum_size = Vector2(0, 2)
	top_line.color = Color(0.83, 0.64, 0.30, 0.65)
	top_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(top_line)

	var bottom_line := ColorRect.new()
	bottom_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_line.custom_minimum_size = Vector2(0, 1)
	bottom_line.color = Color(0.83, 0.64, 0.30, 0.32)
	bottom_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(bottom_line)
	return rule_box


func _make_row_label(txt: String) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", AssetLoader.COLOR_CREAM)
	return lbl


func _make_value_label(txt: String) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl.custom_minimum_size = Vector2(46, 0)
	lbl.add_theme_font_override("font", AssetLoader.get_font_ui(true))
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color("#F9DF8C"))
	return lbl


func _make_volume_slider(node_name: String) -> HSlider:
	var s := HSlider.new()
	s.name = node_name
	s.min_value = 0.0
	s.max_value = 100.0
	s.step = 1.0
	s.custom_minimum_size = Vector2(0, 24)
	s.focus_mode = Control.FOCUS_NONE
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var track_sb := StyleBoxFlat.new()
	track_sb.bg_color = Color("#261B15")
	track_sb.border_color = AssetLoader.COLOR_GOLD_DARK
	track_sb.set_border_width_all(1)
	track_sb.set_corner_radius_all(4)
	track_sb.content_margin_top = 4
	track_sb.content_margin_bottom = 4

	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = AssetLoader.COLOR_GOLD
	fill_sb.set_corner_radius_all(4)

	var fill_hi := StyleBoxFlat.new()
	fill_hi.bg_color = Color("#F9DF8C")
	fill_hi.set_corner_radius_all(4)

	s.add_theme_stylebox_override("slider", track_sb)
	s.add_theme_stylebox_override("grabber_area", fill_sb)
	s.add_theme_stylebox_override("grabber_area_highlight", fill_hi)

	var grabber_norm := _build_grabber_icon(Color("#F0C86E"), Color("#634218"))
	var grabber_hi := _build_grabber_icon(Color("#FFF0B8"), Color("#8C6220"))
	s.add_theme_icon_override("grabber", grabber_norm)
	s.add_theme_icon_override("grabber_highlight", grabber_hi)
	s.add_theme_icon_override("grabber_disabled", grabber_norm)
	return s


func _build_grabber_icon(fill_col: Color, rim_col: Color) -> Texture2D:
	var sz := 18
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var center := Vector2(8.5, 8.5)
	for y in range(sz):
		for x in range(sz):
			var d := center.distance_to(Vector2(float(x), float(y)))
			if d <= 5.8:
				img.set_pixel(x, y, fill_col)
			elif d <= 7.8:
				img.set_pixel(x, y, rim_col)
	return ImageTexture.create_from_image(img)


func _is_fullscreen_active() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _get_touch_controls_enabled() -> bool:
	var touch_default: bool = DisplayServer.get_name() != "headless" and DisplayServer.is_touchscreen_available()
	return bool(GameManager.player_settings.get("touch_controls", touch_default))


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			AudioManager.play_sfx("click")
			close_drawer(true)
			get_viewport().set_input_as_handled()


func _on_bgm_slider_changed(val: float) -> void:
	if _syncing_ui:
		return
	_volume_dirty = true
	if _bgm_value_label != null:
		_bgm_value_label.text = "%d%%" % int(roundf(val))
	_syncing_ui = true
	AudioManager.set_bgm_volume(val / 100.0, false)
	_syncing_ui = false


func _on_bgm_slider_drag_ended(_changed: bool) -> void:
	_volume_dirty = false
	if _bgm_slider != null:
		AudioManager.set_bgm_volume(_bgm_slider.value / 100.0, true)


func _on_sfx_slider_changed(val: float) -> void:
	if _syncing_ui:
		return
	_volume_dirty = true
	if _sfx_value_label != null:
		_sfx_value_label.text = "%d%%" % int(roundf(val))
	_syncing_ui = true
	AudioManager.set_sfx_volume(val / 100.0, false)
	_syncing_ui = false


func _on_sfx_slider_drag_ended(_changed: bool) -> void:
	_volume_dirty = false
	if _sfx_slider != null:
		AudioManager.set_sfx_volume(_sfx_slider.value / 100.0, true)
		AudioManager.play_sfx("click")


func _on_mute_pressed() -> void:
	var now_muted: bool = AudioManager.toggle_mute()
	if not now_muted:
		AudioManager.play_sfx("click")
	refresh_state()


func _on_fullscreen_pressed() -> void:
	AudioManager.play_sfx("click")
	if DisplayServer.get_name() == "headless":
		return
	if _is_fullscreen_active():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	refresh_state()


func _on_touch_pressed() -> void:
	AudioManager.play_sfx("click")
	var next_enabled: bool = not _get_touch_controls_enabled()
	GameManager.player_settings["touch_controls"] = next_enabled
	GameManager.save_game()
	refresh_state()
	touch_toggled.emit(next_enabled)


func _on_audio_mute_changed(_is_muted: bool) -> void:
	refresh_state()


func _on_audio_volumes_changed(_bgm: float, _sfx: float) -> void:
	if not _syncing_ui:
		refresh_state()
