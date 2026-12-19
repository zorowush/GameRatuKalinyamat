extends Control
## Peta Laut Kartografi Nusantara Abad XVI (bergaya atlas maritim abad ke-16).
## Mendukung mode "trade" (Niaga Commenda: klik pelabuhan langsung di peta + kapal berlayar)
## dan mode "expedition" (Peta Strategi Ekspedisi Malaka 1551 & 1574 terpotong proporsional).

signal port_clicked(port_name: String)

const SHIP_TEX_PATH := "res://Assets/UI/MainMenu/perahu_layar_tanja.png"
const MAP_TEX_PATH := "res://Assets/UI/map_nusantara_vintage.png"

# Koordinat ternormalisasi (0.0..1.0) sesuai geografi map_nusantara_vintage.png (1280x720)
const PORTS := {
	"Jepara": Vector2(0.355, 0.735),
	"Banten": Vector2(0.265, 0.720),
	"Malaka": Vector2(0.180, 0.380),
	"Aceh": Vector2(0.042, 0.262),
	"Johor": Vector2(0.218, 0.440),
	"Makassar": Vector2(0.590, 0.652),
	"Maluku": Vector2(0.785, 0.542),
}

const PORT_HINTS := {
	"Jepara": "Pusat Armada & Commenda",
	"Malaka": "Bandar Internasional Selat",
	"Maluku": "Kepulauan Rempah Timur",
	"Banten": "Bandar Lada Barat Jawa",
	"Makassar": "Transit Sulawesi Selatan",
	"Aceh": "Sekutu Utara Sumatra",
	"Johor": "Sekutu Semenanjung",
}

# Poligon fallback jika gambar kartografi tidak ditemukan
const ISLANDS := [
	[Vector2(0.03, 0.23), Vector2(0.11, 0.30), Vector2(0.21, 0.52), Vector2(0.25, 0.66), Vector2(0.18, 0.61), Vector2(0.08, 0.40)],
	[Vector2(0.12, 0.20), Vector2(0.19, 0.24), Vector2(0.23, 0.42), Vector2(0.21, 0.46), Vector2(0.16, 0.37)],
	[Vector2(0.25, 0.71), Vector2(0.36, 0.72), Vector2(0.46, 0.76), Vector2(0.44, 0.80), Vector2(0.26, 0.77)],
	[Vector2(0.35, 0.28), Vector2(0.53, 0.26), Vector2(0.57, 0.44), Vector2(0.51, 0.58), Vector2(0.37, 0.56), Vector2(0.33, 0.44)],
	[Vector2(0.59, 0.40), Vector2(0.69, 0.42), Vector2(0.65, 0.54), Vector2(0.67, 0.65), Vector2(0.58, 0.67), Vector2(0.57, 0.52)],
	[Vector2(0.76, 0.42), Vector2(0.83, 0.45), Vector2(0.81, 0.61), Vector2(0.75, 0.59)],
]

var map_mode: String = "trade" # "trade" atau "expedition"
var clickable_ports: Array[String] = ["Malaka", "Maluku", "Banten", "Makassar"]
var interactive_enabled: bool = true

var _active_target: String = ""
var _last_result_ok: bool = true
var _hovered_port: String = ""
var _external_hover_port: String = ""
var _ship_progress: float = 0.0
var _ship_sailing: bool = false
var _expedition_stage: int = 0
var _anim_time: float = 0.0
var _ship_tex: Texture2D
var _map_tex: Texture2D


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(SHIP_TEX_PATH):
		_ship_tex = load(SHIP_TEX_PATH) as Texture2D
	if ResourceLoader.exists(MAP_TEX_PATH):
		_map_tex = load(MAP_TEX_PATH) as Texture2D


func configure_trade_mode(ports: Array) -> void:
	map_mode = "trade"
	clickable_ports.clear()
	for p in ports:
		clickable_ports.append(str(p))
	_active_target = ""
	_hovered_port = ""
	_external_hover_port = ""
	_ship_progress = 0.0
	_ship_sailing = false
	queue_redraw()


func configure_expedition_mode() -> void:
	map_mode = "expedition"
	clickable_ports.clear()
	interactive_enabled = false
	_hovered_port = ""
	_external_hover_port = ""
	_expedition_stage = 0
	_active_target = "Malaka"
	_ship_progress = 0.14
	_ship_sailing = false
	queue_redraw()


func set_expedition_progress(stage_idx: int, total_stages: int) -> void:
	_expedition_stage = stage_idx
	var frac := clampf(float(stage_idx + 1) / float(maxi(1, total_stages + 1)), 0.15, 0.92)
	_ship_progress = frac
	queue_redraw()


func set_external_hover(port_name: String) -> void:
	if _external_hover_port == port_name:
		return
	_external_hover_port = port_name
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
			if local_pos.distance_to(pt) <= 32.0:
				return pname
	return ""


func _get_active_uv_rect() -> Rect2:
	var w := maxf(1.0, size.x)
	var h := maxf(1.0, size.y)
	var tex_w := 1280.0
	var tex_h := 720.0
	if _map_tex != null:
		var ts := _map_tex.get_size()
		if ts.x > 0.0 and ts.y > 0.0:
			tex_w = ts.x
			tex_h = ts.y

	var widget_aspect := w / h
	var tex_aspect := tex_w / tex_h
	# Base area per mode agar seluruh kepulauan penting masuk & 100% bebas distorsi aspek
	var base := Rect2(0.0, 0.06, 0.90, 0.88) if map_mode == "trade" else Rect2(0.0, 0.14, 0.44, 0.72)
	var uv_w := base.size.x
	var uv_h := base.size.y
	var cur_pixel_aspect := (uv_w * tex_aspect) / uv_h
	if cur_pixel_aspect < widget_aspect:
		uv_w = minf(1.0, (uv_h * widget_aspect) / tex_aspect)
	else:
		uv_h = minf(1.0, (uv_w * tex_aspect) / widget_aspect)

	var cx := base.position.x + base.size.x * 0.5
	var cy := base.position.y + base.size.y * 0.5
	var ux := clampf(cx - uv_w * 0.5, 0.0, maxf(0.0, 1.0 - uv_w))
	var uy := clampf(cy - uv_h * 0.5, 0.0, maxf(0.0, 1.0 - uv_h))
	return Rect2(ux, uy, uv_w, uv_h)


func _to_px(norm: Vector2) -> Vector2:
	var uv := _get_active_uv_rect()
	var rx := (norm.x - uv.position.x) / maxf(0.001, uv.size.x)
	var ry := (norm.y - uv.position.y) / maxf(0.001, uv.size.y)
	return Vector2(rx * size.x, ry * size.y)


func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return u * u * p0 + 2.0 * u * t * p1 + t * t * p2


func _route_control_point(a: Vector2, b: Vector2, target_name: String) -> Vector2:
	var mid := (a + b) * 0.5
	if target_name == "Malaka" or target_name == "Aceh":
		return mid + Vector2(26.0, -24.0)
	if target_name == "Maluku":
		return mid + Vector2(0.0, 34.0)
	if target_name == "Banten":
		return mid + Vector2(0.0, -26.0)
	return mid + Vector2(0.0, -20.0)


func _draw_dashed_curve(a: Vector2, ctrl: Vector2, b: Vector2, col: Color, width: float) -> void:
	var steps := 24
	for i in range(0, steps, 2):
		var t0 := float(i) / float(steps)
		var t1 := float(mini(i + 1, steps)) / float(steps)
		draw_line(_quad_bezier(a, ctrl, b, t0), _quad_bezier(a, ctrl, b, t1), col, width, true)


func _get_effective_hover() -> String:
	return _hovered_port if not _hovered_port.is_empty() else _external_hover_port


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var uv := _get_active_uv_rect()

	# 1. Peta Kartografi Nusantara Vintage (proporsional bebas distorsi)
	if _map_tex != null:
		var ts := _map_tex.get_size()
		var src_rect := Rect2(uv.position * ts, uv.size * ts)
		draw_texture_rect_region(_map_tex, rect, src_rect)
		# Sentuhan warna hangat lembut agar pin & label kontras terbaca
		draw_rect(rect, Color(0.10, 0.14, 0.12, 0.06))
	else:
		draw_rect(rect, Color("#CBD9D2"))
		for poly_norm in ISLANDS:
			var pts := PackedVector2Array()
			for p in poly_norm:
				pts.append(_to_px(p))
			draw_colored_polygon(pts, Color("#CDBB93"))
			draw_polyline(pts + PackedVector2Array([pts[0]]), Color("#735E42"), 1.6, true)

	# Bingkai ganda kartografi
	draw_rect(rect.grow(-4.0), Color(0.45, 0.34, 0.20, 0.65), false, 1.5)
	draw_rect(rect.grow(-8.0), Color(0.45, 0.34, 0.20, 0.30), false, 1.0)

	var font_disp := AssetLoader.get_font_display(true)
	var font_ui := AssetLoader.get_font_ui(true)
	var font_hint := AssetLoader.get_font_ui(false)
	var title_txt := "PETA NIAGA NUSANTARA  |  ABAD XVI" if map_mode == "trade" else "PETA ARMADA SELAT MALAKA  |  1551 & 1574"
	var t_pill := Rect2(maxf(12.0, size.x - 310.0), size.y - 34.0, 296.0, 22.0)
	draw_rect(t_pill, Color(0.96, 0.92, 0.84, 0.86))
	draw_rect(t_pill, Color(0.55, 0.43, 0.26, 0.70), false, 1.0)
	draw_string(font_disp, Vector2(t_pill.position.x + 8.0, t_pill.position.y + 15.0), title_txt, HORIZONTAL_ALIGNMENT_CENTER, t_pill.size.x - 16.0, 10, Color("#3B2418"))

	# 2. Garis Rute Pelayaran dari Jepara
	var eff_hover := _get_effective_hover()
	var jepara_px := _to_px(PORTS["Jepara"])
	if map_mode == "trade":
		for pname in clickable_ports:
			if not PORTS.has(pname):
				continue
			var dst := _to_px(PORTS[pname])
			var ctrl := _route_control_point(jepara_px, dst, pname)
			var is_active := (pname == _active_target)
			var is_hover := (pname == eff_hover)
			var r_col := Color(0.11, 0.36, 0.42, 0.42)
			var r_w := 1.8
			if is_active:
				r_col = Color("#1F7A4D") if _last_result_ok else Color("#B5382B")
				r_w = 3.4
			elif is_hover:
				r_col = Color("#A86614")
				r_w = 2.8
			_draw_dashed_curve(jepara_px, ctrl, dst, r_col, r_w)
	else:
		var malaka_px := _to_px(PORTS["Malaka"])
		var aceh_px := _to_px(PORTS["Aceh"])
		var johor_px := _to_px(PORTS["Johor"])
		var ctrl_exp := _route_control_point(jepara_px, malaka_px, "Malaka")
		_draw_dashed_curve(jepara_px, ctrl_exp, malaka_px, Color("#8E3426"), 3.2)
		_draw_dashed_curve(aceh_px, (aceh_px + malaka_px) * 0.5 + Vector2(12, 12), malaka_px, Color(0.11, 0.36, 0.42, 0.72), 2.0)
		_draw_dashed_curve(johor_px, (johor_px + malaka_px) * 0.5 + Vector2(10, 0), malaka_px, Color(0.11, 0.36, 0.42, 0.72), 2.0)

		var pulse_m := 0.5 + 0.5 * sin(_anim_time * 3.0)
		draw_arc(malaka_px, 16.0 + pulse_m * 5.0, 0.0, TAU, 24, Color(0.75, 0.22, 0.16, 0.65), 2.2)

	# 3. Pin Pelabuhan & Pill Nama Kontras Tinggi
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
		var is_hover := (pname == eff_hover)
		var is_active := (pname == _active_target)
		var pulse := 0.5 + 0.5 * sin(_anim_time * 3.2)

		if is_hub:
			draw_circle(pt, 9.0, Color("#8E3426"))
			draw_arc(pt, 12.5 + pulse * 2.0, 0.0, TAU, 24, Color("#D4A24C"), 2.0)
			draw_circle(pt, 3.8, Color("#F6E6BF"))
		else:
			var node_col := Color("#164E5B")
			if is_active:
				node_col = Color("#1F7A4D") if _last_result_ok else Color("#B5382B")
			elif is_hover:
				node_col = Color("#B57419")
			elif map_mode == "expedition" and pname == "Malaka":
				node_col = Color("#8E3426")
			var r := 9.5 if (is_hover or is_active) else 7.5
			draw_circle(pt, r + 2.0, Color("#FFF4DB"))
			draw_circle(pt, r, node_col)
			if is_hover or is_active:
				draw_arc(pt, r + 5.0 + pulse * 2.5, 0.0, TAU, 24, node_col, 2.0)
			draw_circle(pt, 2.8, Color("#F6E6BF"))

		# Label pill kecil yang sangat terbaca di atas pulau/laut
		var lbl_text := "★ JEPARA" if is_hub else pname.to_upper()
		var pw_box := float(lbl_text.length()) * 7.2 + 12.0
		var lbl_pos := pt + Vector2(-pw_box * 0.5, -28.0)
		if pname == "Jepara" or pname == "Banten":
			lbl_pos = pt + Vector2(-pw_box * 0.5, 13.0)
		elif pname == "Aceh" or pname == "Johor":
			lbl_pos = pt + Vector2(13.0, -9.0)
		elif pname == "Maluku":
			lbl_pos = pt + Vector2(-pw_box - 12.0, -9.0)

		lbl_pos.x = clampf(lbl_pos.x, 12.0, maxf(12.0, size.x - pw_box - 12.0))
		lbl_pos.y = clampf(lbl_pos.y, 12.0, maxf(12.0, size.y - 30.0))

		var pill_rect := Rect2(lbl_pos, Vector2(pw_box, 18.0))
		var pill_bg := Color(0.11, 0.19, 0.16, 0.90) if (is_hub or is_hover or is_active) else Color(0.97, 0.93, 0.85, 0.90)
		var pill_bd := Color("#D4A24C") if (is_hub or is_hover) else Color("#5C4630")
		var txt_col := Color("#FFF3D6") if (is_hub or is_hover or is_active) else Color("#24150C")
		draw_rect(pill_rect, pill_bg)
		draw_rect(pill_rect, pill_bd, false, 1.2)
		draw_string(font_ui, pill_rect.position + Vector2(4.0, 13.0), lbl_text, HORIZONTAL_ALIGNMENT_CENTER, pw_box - 8.0, 10, txt_col)

	# 4. Tooltip informasi bandar saat hover di mode Niaga Commenda
	if map_mode == "trade" and not eff_hover.is_empty() and PORTS.has(eff_hover) and eff_hover != "Jepara":
		var hpt := _to_px(PORTS[eff_hover])
		var hint_str: String = "%s: %s" % [eff_hover, str(PORT_HINTS.get(eff_hover, "Pelabuhan Nusantara"))]
		var tip_w := clampf(float(hint_str.length()) * 6.8 + 18.0, 160.0, 260.0)
		var tip_pos := Vector2(
			clampf(hpt.x - tip_w * 0.5, 14.0, maxf(14.0, size.x - tip_w - 14.0)),
			clampf(hpt.y + 18.0, 14.0, maxf(14.0, size.y - 60.0))
		)
		var tip_rect := Rect2(tip_pos, Vector2(tip_w, 24.0))
		draw_rect(tip_rect, Color(0.08, 0.14, 0.12, 0.95))
		draw_rect(tip_rect, Color("#D4A24C"), false, 1.5)
		draw_string(font_hint, tip_rect.position + Vector2(8.0, 16.0), hint_str, HORIZONTAL_ALIGNMENT_CENTER, tip_w - 16.0, 11, Color("#FFF4D4"))

	# 5. Kapal Jung Jepara berlayar di sepanjang rute aktif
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
