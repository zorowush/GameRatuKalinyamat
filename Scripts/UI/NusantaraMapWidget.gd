extends Control
## Peta Laut Kartografi Nusantara Abad XVI (terinspirasi 80 Days & peta portolan kuno).
## Mendukung mode "trade" (Niaga Commenda: klik pelabuhan langsung di peta + kapal berlayar)
## dan mode "expedition" (Peta Strategi Ekspedisi Malaka 1551 & 1574).

signal port_clicked(port_name: String)

const SHIP_TEX_PATH := "res://Assets/UI/MainMenu/perahu_layar_tanja.png"

# Koordinat ternormalisasi (0.0..1.0) pelabuhan strategis Nusantara abad XVI
const PORTS := {
	"Jepara": Vector2(0.41, 0.72),
	"Banten": Vector2(0.27, 0.73),
	"Malaka": Vector2(0.19, 0.25),
	"Aceh": Vector2(0.08, 0.14),
	"Johor": Vector2(0.24, 0.34),
	"Makassar": Vector2(0.68, 0.63),
	"Maluku": Vector2(0.88, 0.48),
}

# Poligon siluet kepulauan Nusantara bergaya peta kartografi tua (koordinat ternormalisasi)
const ISLANDS := [
	# Sumatra
	[Vector2(0.03, 0.11), Vector2(0.11, 0.13), Vector2(0.21, 0.36), Vector2(0.26, 0.57), Vector2(0.22, 0.65), Vector2(0.15, 0.56), Vector2(0.06, 0.32)],
	# Semenanjung Malaya (Malaka & Johor)
	[Vector2(0.14, 0.08), Vector2(0.22, 0.10), Vector2(0.27, 0.30), Vector2(0.24, 0.37), Vector2(0.18, 0.28)],
	# Pulau Jawa (Banten -> Jepara -> Jawa Timur)
	[Vector2(0.25, 0.72), Vector2(0.36, 0.71), Vector2(0.46, 0.74), Vector2(0.57, 0.78), Vector2(0.55, 0.84), Vector2(0.41, 0.82), Vector2(0.26, 0.79)],
	# Kalimantan
	[Vector2(0.39, 0.24), Vector2(0.54, 0.21), Vector2(0.60, 0.36), Vector2(0.56, 0.52), Vector2(0.44, 0.54), Vector2(0.37, 0.42)],
	# Sulawesi (Makassar di selatan)
	[Vector2(0.65, 0.31), Vector2(0.75, 0.32), Vector2(0.71, 0.47), Vector2(0.74, 0.60), Vector2(0.67, 0.68), Vector2(0.63, 0.52)],
	# Kepulauan Maluku (Halmahera / Ternate / Ambon / Hitu)
	[Vector2(0.85, 0.32), Vector2(0.92, 0.35), Vector2(0.90, 0.54), Vector2(0.84, 0.52)],
	[Vector2(0.81, 0.57), Vector2(0.89, 0.58), Vector2(0.87, 0.64), Vector2(0.80, 0.62)],
]

var map_mode: String = "trade" # "trade" atau "expedition"
var clickable_ports: Array[String] = ["Malaka", "Maluku", "Banten", "Makassar"]
var interactive_enabled: bool = true

var _active_target: String = ""
var _last_result_ok: bool = true
var _hovered_port: String = ""
var _ship_progress: float = 0.0
var _ship_sailing: bool = false
var _expedition_stage: int = 0
var _anim_time: float = 0.0
var _ship_tex: Texture2D


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(SHIP_TEX_PATH):
		_ship_tex = load(SHIP_TEX_PATH) as Texture2D


func configure_trade_mode(ports: Array) -> void:
	map_mode = "trade"
	clickable_ports.clear()
	for p in ports:
		clickable_ports.append(str(p))
	_active_target = ""
	_ship_progress = 0.0
	_ship_sailing = false
	queue_redraw()


func configure_expedition_mode() -> void:
	map_mode = "expedition"
	clickable_ports.clear()
	interactive_enabled = false
	_expedition_stage = 0
	_active_target = "Malaka"
	_ship_progress = 0.12
	_ship_sailing = false
	queue_redraw()


func set_expedition_progress(stage_idx: int, total_stages: int) -> void:
	_expedition_stage = stage_idx
	var frac := clampf(float(stage_idx + 1) / float(maxi(1, total_stages + 1)), 0.15, 0.92)
	_ship_progress = frac
	queue_redraw()


func sail_to_port(port_name: String, is_success: bool) -> void:
	_active_target = port_name
	_last_result_ok = is_success
	_ship_progress = 0.0
	_ship_sailing = true
	queue_redraw()


func reset_route() -> void:
	_active_target = ""
	_ship_progress = 0.0
	_ship_sailing = false
	queue_redraw()


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_time += delta
	if _ship_sailing:
		_ship_progress = minf(1.0, _ship_progress + delta * 1.45)
		if _ship_progress >= 1.0:
			_ship_sailing = false
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if map_mode != "trade" or not interactive_enabled:
		return
	if event is InputEventMouseMotion:
		var found := _find_port_at(event.position)
		if found != _hovered_port:
			_hovered_port = found
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not _hovered_port.is_empty() else Control.CURSOR_ARROW
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var clicked := _find_port_at(event.position)
		if not clicked.is_empty():
			port_clicked.emit(clicked)


func _find_port_at(local_pos: Vector2) -> String:
	for pname in clickable_ports:
		if PORTS.has(pname):
			var pt := _to_px(PORTS[pname])
			if local_pos.distance_to(pt) <= 30.0:
				return pname
	return ""


func _to_px(norm: Vector2) -> Vector2:
	return Vector2(norm.x * size.x, norm.y * size.y)


func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return u * u * p0 + 2.0 * u * t * p1 + t * t * p2


func _route_control_point(a: Vector2, b: Vector2, target_name: String) -> Vector2:
	var mid := (a + b) * 0.5
	if target_name == "Malaka" or target_name == "Aceh":
		return mid + Vector2(28.0, -24.0)
	if target_name == "Maluku":
		return mid + Vector2(0.0, 22.0)
	if target_name == "Banten":
		return mid + Vector2(0.0, -28.0)
	return mid + Vector2(0.0, -18.0)


func _draw_dashed_curve(a: Vector2, ctrl: Vector2, b: Vector2, col: Color, width: float) -> void:
	var steps := 24
	for i in range(0, steps, 2):
		var t0 := float(i) / float(steps)
		var t1 := float(mini(i + 1, steps)) / float(steps)
		draw_line(_quad_bezier(a, ctrl, b, t0), _quad_bezier(a, ctrl, b, t1), col, width, true)


func _draw_compass_rose(center: Vector2, radius: float) -> void:
	var ink_soft := Color(0.45, 0.36, 0.24, 0.45)
	draw_arc(center, radius, 0.0, TAU, 32, ink_soft, 1.2)
	draw_arc(center, radius * 0.68, 0.0, TAU, 24, ink_soft, 1.0)
	for k in range(8):
		var ang := float(k) * (PI / 4.0)
		var r := radius * (1.15 if k % 2 == 0 else 0.78)
		draw_line(center, center + Vector2(cos(ang), sin(ang)) * r, ink_soft, 1.5 if k % 2 == 0 else 1.0, true)
	var font := AssetLoader.get_font_display(true)
	draw_string(font, center + Vector2(-5, -radius - 4), "U", HORIZONTAL_ALIGNMENT_CENTER, -1, 11, Color("#5F4736"))


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	# 1. Lautan peta kuno (teal-perkamen pudar ala atlas abad XVI)
	draw_rect(rect, Color("#D8DFD4"))
	draw_rect(rect.grow(-5.0), Color(0.55, 0.45, 0.30, 0.55), false, 1.5)
	draw_rect(rect.grow(-9.0), Color(0.55, 0.45, 0.30, 0.30), false, 1.0)

	# 2. Garis navigasi portolan (rhumb lines tipis)
	var compass_pos := Vector2(size.x * 0.11, size.y * 0.82)
	var rhumb_col := Color(0.42, 0.50, 0.48, 0.20)
	for k in range(12):
		var ang := float(k) * (TAU / 12.0)
		draw_line(compass_pos, compass_pos + Vector2(cos(ang), sin(ang)) * size.x * 1.1, rhumb_col, 1.0, true)
	for gx in range(1, 6):
		var x := size.x * float(gx) / 6.0
		draw_line(Vector2(x, 10), Vector2(x, size.y - 10), Color(0.45, 0.40, 0.30, 0.12), 1.0)
	for gy in range(1, 4):
		var y := size.y * float(gy) / 4.0
		draw_line(Vector2(10, y), Vector2(size.x - 10, y), Color(0.45, 0.40, 0.30, 0.12), 1.0)

	# 3. Siluet Kepulauan Nusantara (kertas zaitun hangat + garis pantai sepia)
	for poly_norm in ISLANDS:
		var pts := PackedVector2Array()
		for p in poly_norm:
			pts.append(_to_px(p))
		draw_colored_polygon(pts, Color("#CDBB93"))
		var outline := pts.duplicate()
		outline.append(pts[0])
		draw_polyline(outline, Color("#735E42"), 1.6, true)

	_draw_compass_rose(compass_pos, minf(size.x, size.y) * 0.085)

	# Judul kartografi sudut kanan bawah
	var font_disp := AssetLoader.get_font_display(true)
	var font_ui := AssetLoader.get_font_ui(true)
	var title_txt := "PETA NIAGA NUSANTARA  •  ABAD XVI" if map_mode == "trade" else "PETA ARMADA SELAT MALAKA  •  1551 & 1574"
	draw_string(font_disp, Vector2(size.x - 290, size.y - 16), title_txt, HORIZONTAL_ALIGNMENT_RIGHT, 276, 11, Color("#5C4630"))

	# 4. Garis Rute Pelayaran dari Jepara
	var jepara_px := _to_px(PORTS["Jepara"])
	if map_mode == "trade":
		for pname in clickable_ports:
			if not PORTS.has(pname):
				continue
			var dst := _to_px(PORTS[pname])
			var ctrl := _route_control_point(jepara_px, dst, pname)
			var is_active := (pname == _active_target)
			var is_hover := (pname == _hovered_port)
			var r_col := Color(0.12, 0.42, 0.48, 0.35)
			var r_w := 1.6
			if is_active:
				r_col = Color("#1F7A4D") if _last_result_ok else Color("#B5382B")
				r_w = 3.0
			elif is_hover:
				r_col = Color("#9E6819")
				r_w = 2.4
			_draw_dashed_curve(jepara_px, ctrl, dst, r_col, r_w)
	else:
		# Mode Ekspedisi: jalur Jepara -> Johor -> Malaka & Aceh -> Malaka
		var malaka_px := _to_px(PORTS["Malaka"])
		var aceh_px := _to_px(PORTS["Aceh"])
		var johor_px := _to_px(PORTS["Johor"])
		var ctrl_exp := _route_control_point(jepara_px, malaka_px, "Malaka")
		_draw_dashed_curve(jepara_px, ctrl_exp, malaka_px, Color("#8E3426"), 2.8)
		_draw_dashed_curve(aceh_px, (aceh_px + malaka_px) * 0.5 + Vector2(10, 12), malaka_px, Color(0.12, 0.42, 0.48, 0.65), 1.8)
		_draw_dashed_curve(johor_px, (johor_px + malaka_px) * 0.5 + Vector2(10, 0), malaka_px, Color(0.12, 0.42, 0.48, 0.65), 1.8)

		# Zona blokade / badai di sekitar Malaka
		var pulse_m := 0.5 + 0.5 * sin(_anim_time * 3.0)
		draw_arc(malaka_px, 16.0 + pulse_m * 5.0, 0.0, TAU, 24, Color(0.75, 0.22, 0.16, 0.55), 2.0)

	# 5. Titik Pelabuhan & Label
	var visible_ports: Array[String] = ["Jepara"]
	if map_mode == "trade":
		visible_ports.append_array(clickable_ports)
	else:
		visible_ports.append_array(["Aceh", "Malaka", "Johor"])

	for pname in visible_ports:
		if not PORTS.has(pname):
			continue
		var pt := _to_px(PORTS[pname])
		var is_hub := (pname == "Jepara")
		var is_hover := (pname == _hovered_port)
		var is_active := (pname == _active_target)
		var pulse := 0.5 + 0.5 * sin(_anim_time * 3.2)

		if is_hub:
			draw_circle(pt, 9.0, Color("#8E3426"))
			draw_arc(pt, 12.0 + pulse * 2.5, 0.0, TAU, 24, Color("#9E6819"), 2.0)
			draw_circle(pt, 4.0, Color("#F6E6BF"))
		else:
			var node_col := Color("#1B5D6B")
			if is_active:
				node_col = Color("#1F7A4D") if _last_result_ok else Color("#B5382B")
			elif is_hover:
				node_col = Color("#9E6819")
			elif map_mode == "expedition" and pname == "Malaka":
				node_col = Color("#8E3426")
			var r := 9.0 if (is_hover or is_active) else 7.0
			draw_circle(pt, r, node_col)
			draw_arc(pt, r + 3.0 + (pulse * 2.5 if is_hover else 0.0), 0.0, TAU, 20, Color("#3B2418"), 1.5)
			draw_circle(pt, 2.8, Color("#F6E6BF"))

		# Label pelabuhan dengan pill tipis agar sangat terbaca
		var lbl_offset := Vector2(-32, -15)
		if pname == "Jepara":
			lbl_offset = Vector2(-28, 22)
		elif pname == "Banten":
			lbl_offset = Vector2(-24, 22)
		elif pname == "Aceh":
			lbl_offset = Vector2(12, 4)
		elif pname == "Johor":
			lbl_offset = Vector2(12, 6)
		elif pname == "Maluku":
			lbl_offset = Vector2(-42, -14)
		var lbl_text := "★ JEPARA" if is_hub else pname.to_upper()
		draw_string(font_ui, pt + lbl_offset, lbl_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#2A1B12"))

	# 6. Kapal Jung Jepara yang berlayar di sepanjang rute aktif
	var ship_pos := jepara_px
	if not _active_target.is_empty() and PORTS.has(_active_target) and _ship_progress > 0.01:
		var dst_px := _to_px(PORTS[_active_target])
		var ctrl_px := _route_control_point(jepara_px, dst_px, _active_target)
		ship_pos = _quad_bezier(jepara_px, ctrl_px, dst_px, _ship_progress)
	var bob_y := sin(_anim_time * 3.0) * 2.5
	if _ship_tex != null:
		var ship_sz := Vector2(34, 38)
		draw_texture_rect(_ship_tex, Rect2(ship_pos - ship_sz * 0.5 + Vector2(0, -10 + bob_y), ship_sz), false)
	else:
		draw_circle(ship_pos + Vector2(0, bob_y), 6.0, Color("#8E3426"))
