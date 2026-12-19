extends Node2D
class_name MapLivingFX
## Pengelola efek atmosfer hidup arena HD-2D yang ringan (~24 FPS redraw throttle)
## untuk kilau air & ombak pantai, obor/lentera berkedip & bara api, umbul-umbul berkibar,
## satwa liar (kupu-kupu/kelopak bunga & camar pelabuhan), serta berkas sinar matahari & awan tipis.

const REDRAW_INTERVAL := 1.0 / 24.0

var world_size: Vector2 = Vector2(1280.0, 720.0)

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _redraw_interval: float = REDRAW_INTERVAL

var _water_zones: Array[Dictionary] = []
var _banners: Array[Dictionary] = []
var _torches: Array[Dictionary] = []
var _butterflies: Array[Dictionary] = []
var _petals: Array[Dictionary] = []
var _seagulls: Array[Dictionary] = []
var _clouds: Array[Dictionary] = []
var _sunbeams: Array[Dictionary] = []
var _atmosphere_enabled: bool = false
var _atmosphere_warmth: Color = Color(1.0, 0.90, 0.68)

var _water_layer: Node2D = null
var _banner_layer: Node2D = null
var _wildlife_low_layer: Node2D = null
var _torch_layer: Node2D = null
var _atmosphere_layer: Node2D = null


func _ready() -> void:
	if OS.has_feature("web"):
		_redraw_interval = 1.0 / 12.0
	_ensure_layers()


func _exit_tree() -> void:
	_water_zones.clear()
	_banners.clear()
	_torches.clear()
	_butterflies.clear()
	_petals.clear()
	_seagulls.clear()
	_clouds.clear()
	_sunbeams.clear()


func _ensure_layers() -> void:
	if _water_layer == null:
		_water_layer = _create_draw_layer("WaterFXLayer", -5, _draw_water_layer)
	if _banner_layer == null:
		_banner_layer = _create_draw_layer("BannerFXLayer", 4, _draw_banner_layer)
	if _wildlife_low_layer == null:
		_wildlife_low_layer = _create_draw_layer("WildlifeLowFXLayer", 5, _draw_wildlife_low_layer)
	if _torch_layer == null:
		_torch_layer = _create_draw_layer("TorchFXLayer", 9, _draw_torch_layer)
	if _atmosphere_layer == null:
		_atmosphere_layer = _create_draw_layer("AtmosphereFXLayer", 13, _draw_atmosphere_layer)


func _create_draw_layer(layer_name: String, z_ord: int, draw_cb: Callable) -> Node2D:
	var layer := Node2D.new()
	layer.name = layer_name
	layer.z_index = z_ord
	layer.z_as_relative = false
	layer.draw.connect(draw_cb)
	add_child(layer)
	return layer


func add_water_zone(rect: Rect2, is_ocean: bool = true) -> void:
	_ensure_layers()
	_water_zones.append({
		"rect": rect,
		"is_ocean": is_ocean,
	})
	if _water_layer != null and DisplayServer.get_name() != "headless":
		_water_layer.queue_redraw()


func add_torch_light(pos: Vector2, radius: float = 52.0, col: Color = Color(1.0, 0.72, 0.28)) -> void:
	_ensure_layers()
	var seed_val := float((absi(int(pos.x * 7.0 + pos.y * 13.0))) % 360)
	var embers: Array[Dictionary] = []
	for i in range(4):
		var phase := fmod(seed_val * 0.13 + float(i) * 0.25, 1.0)
		embers.append({
			"age": phase,
			"max_age": 0.9 + 0.35 * float(i % 3),
			"dx": (float(i % 3) - 1.0) * 3.5,
			"drift": 4.0 + float(i) * 1.8,
			"rise": 16.0 + float(i % 2) * 8.0,
		})
	_torches.append({
		"pos": pos,
		"radius": maxf(18.0, radius),
		"col": col,
		"phase": deg_to_rad(seed_val),
		"embers": embers,
	})
	if _torch_layer != null and DisplayServer.get_name() != "headless":
		_torch_layer.queue_redraw()


func add_banner(
	pos: Vector2,
	primary_col: Color = Color("#9E2B22"),
	trim_col: Color = Color("#E8C46A"),
	height: float = 28.0
) -> void:
	_ensure_layers()
	var seed_val := float(absi(int(pos.x * 5.0 + pos.y * 11.0)) % 360)
	_banners.append({
		"pos": pos,
		"primary": primary_col,
		"trim": trim_col,
		"height": maxf(16.0, height),
		"phase": deg_to_rad(seed_val),
	})
	if _banner_layer != null and DisplayServer.get_name() != "headless":
		_banner_layer.queue_redraw()


func add_ambient_wildlife(kind: String, count: int, bounds: Rect2) -> void:
	_ensure_layers()
	if count <= 0 or bounds.size.x <= 8.0 or bounds.size.y <= 8.0:
		return
	var safe_kind := kind.to_lower()
	if safe_kind == "seagulls":
		for i in range(count):
			var sx := _hash01(i * 41 + int(bounds.position.x))
			var sy := _hash01(i * 73 + int(bounds.position.y))
			var dir_x := 1.0 if (i % 3 != 0) else -1.0
			_seagulls.append({
				"bounds": bounds,
				"pos": Vector2(bounds.position.x + sx * bounds.size.x, bounds.position.y + sy * bounds.size.y),
				"vel": Vector2(dir_x * (46.0 + sy * 28.0), (sx - 0.5) * 10.0),
				"phase": sx * TAU,
				"scale": 0.85 + sy * 0.35,
			})
		if _atmosphere_layer != null and DisplayServer.get_name() != "headless":
			_atmosphere_layer.queue_redraw()
	elif safe_kind == "butterflies":
		var butterfly_cnt := maxi(1, int(roundf(float(count) * 0.65)))
		var petal_cnt := maxi(0, count - butterfly_cnt)
		for i in range(butterfly_cnt):
			var sx := _hash01(i * 59 + int(bounds.position.x))
			var sy := _hash01(i * 97 + int(bounds.position.y))
			_butterflies.append({
				"bounds": bounds,
				"pos": Vector2(bounds.position.x + sx * bounds.size.x, bounds.position.y + sy * bounds.size.y),
				"angle": sx * TAU,
				"speed": 22.0 + sy * 16.0,
				"phase": sy * TAU,
				"tint": Color("#F9DE74") if (i % 2 == 0) else Color("#FFE9A8"),
			})
		for j in range(petal_cnt):
			var px := _hash01((j + 13) * 67 + int(bounds.position.x))
			var py := _hash01((j + 17) * 89 + int(bounds.position.y))
			_petals.append({
				"bounds": bounds,
				"pos": Vector2(bounds.position.x + px * bounds.size.x, bounds.position.y + py * bounds.size.y),
				"vel": Vector2(10.0 + py * 10.0, 9.0 + px * 8.0),
				"phase": px * TAU,
				"tint": Color("#FFF1D0") if (j % 2 == 0) else Color("#F7C797"),
			})
		if _wildlife_low_layer != null and DisplayServer.get_name() != "headless":
			_wildlife_low_layer.queue_redraw()


func enable_sunbeams_and_clouds(warmth: Color = Color(1.0, 0.90, 0.68)) -> void:
	_ensure_layers()
	if OS.has_feature("web"):
		_atmosphere_enabled = false
		_sunbeams.clear()
		_clouds.clear()
		return
	_atmosphere_enabled = true
	_atmosphere_warmth = warmth
	_sunbeams.clear()
	_clouds.clear()

	var w := maxf(1280.0, world_size.x)
	var h := maxf(720.0, world_size.y)
	for i in range(5):
		var frac := (float(i) + 0.35) / 5.0
		_sunbeams.append({
			"x": frac * w,
			"width": 110.0 + float((i * 37) % 70),
			"phase": float(i) * 1.25,
			"alpha": 0.036 + 0.014 * float(i % 2),
		})

	for c in range(6):
		var cx := _hash01(c * 131 + 17) * w
		var cy := 70.0 + _hash01(c * 193 + 29) * (h - 140.0)
		_clouds.append({
			"pos": Vector2(cx, cy),
			"rx": 135.0 + _hash01(c * 43 + 7) * 95.0,
			"ry": 46.0 + _hash01(c * 61 + 11) * 30.0,
			"speed": 9.0 + _hash01(c * 83 + 5) * 9.0,
			"alpha": 0.032 + _hash01(c * 29 + 3) * 0.022,
		})

	if _atmosphere_layer != null and DisplayServer.get_name() != "headless":
		_atmosphere_layer.queue_redraw()


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < _redraw_interval:
		return
	var step_dt := _redraw_accum
	_redraw_accum = 0.0

	if not _water_zones.is_empty() and _water_layer != null:
		_water_layer.queue_redraw()

	if not _banners.is_empty() and _banner_layer != null:
		_banner_layer.queue_redraw()

	if not _torches.is_empty() and _torch_layer != null:
		_step_embers(step_dt)
		_torch_layer.queue_redraw()

	if (not _butterflies.is_empty() or not _petals.is_empty()) and _wildlife_low_layer != null:
		_step_butterflies(step_dt)
		_wildlife_low_layer.queue_redraw()

	if (_atmosphere_enabled or not _seagulls.is_empty()) and _atmosphere_layer != null:
		_step_seagulls(step_dt)
		_step_clouds(step_dt)
		_atmosphere_layer.queue_redraw()


func _step_embers(dt: float) -> void:
	for torch in _torches:
		var embers_v: Variant = torch.get("embers", [])
		if not (embers_v is Array):
			continue
		var embers: Array = embers_v
		for emb in embers:
			if not (emb is Dictionary):
				continue
			var max_age := maxf(0.2, float(emb.get("max_age", 1.0)))
			var age := float(emb.get("age", 0.0)) + dt / max_age
			if age >= 1.0:
				age -= 1.0
			emb["age"] = age


func _step_butterflies(dt: float) -> void:
	for b in _butterflies:
		var bounds: Rect2 = b["bounds"] as Rect2
		var pos: Vector2 = b["pos"] as Vector2
		var phase := float(b["phase"])
		var ang := float(b["angle"]) + sin(_time * 1.7 + phase) * 1.6 * dt
		var speed := float(b["speed"])
		pos += Vector2(cos(ang), sin(ang)) * speed * dt
		if pos.x < bounds.position.x:
			pos.x = bounds.position.x
			ang = 0.0
		elif pos.x > bounds.end.x:
			pos.x = bounds.end.x
			ang = PI
		if pos.y < bounds.position.y:
			pos.y = bounds.position.y
			ang = PI * 0.5
		elif pos.y > bounds.end.y:
			pos.y = bounds.end.y
			ang = -PI * 0.5
		b["pos"] = pos
		b["angle"] = ang

	for p in _petals:
		var bounds: Rect2 = p["bounds"] as Rect2
		var pos: Vector2 = p["pos"] as Vector2
		var vel: Vector2 = p["vel"] as Vector2
		var phase := float(p["phase"])
		pos.x += (vel.x + sin(_time * 2.1 + phase) * 8.0) * dt
		pos.y += vel.y * dt
		if pos.x > bounds.end.x:
			pos.x = bounds.position.x
		elif pos.x < bounds.position.x:
			pos.x = bounds.end.x
		if pos.y > bounds.end.y:
			pos.y = bounds.position.y
		p["pos"] = pos


func _step_seagulls(dt: float) -> void:
	for g in _seagulls:
		var bounds: Rect2 = g["bounds"] as Rect2
		var pos: Vector2 = g["pos"] as Vector2
		var vel: Vector2 = g["vel"] as Vector2
		var phase := float(g["phase"])
		pos.x += vel.x * dt
		pos.y += (vel.y + sin(_time * 1.1 + phase) * 6.0) * dt
		if pos.x > bounds.end.x + 28.0:
			pos.x = bounds.position.x - 28.0
		elif pos.x < bounds.position.x - 28.0:
			pos.x = bounds.end.x + 28.0
		if pos.y > bounds.end.y:
			pos.y = bounds.position.y + 12.0
		elif pos.y < bounds.position.y:
			pos.y = bounds.end.y - 12.0
		g["pos"] = pos


func _step_clouds(dt: float) -> void:
	if not _atmosphere_enabled:
		return
	var w := maxf(1280.0, world_size.x)
	for c in _clouds:
		var pos: Vector2 = c["pos"] as Vector2
		var rx := float(c["rx"])
		pos.x += float(c["speed"]) * dt
		if pos.x - rx > w + 40.0:
			pos.x = -rx - 40.0
		c["pos"] = pos


func _draw_water_layer() -> void:
	if _water_layer == null or _water_zones.is_empty():
		return
	var step_mult := 1.5 if OS.has_feature("web") else 1.0
	for zone in _water_zones:
		var zr: Rect2 = zone["rect"] as Rect2
		var is_ocean := bool(zone.get("is_ocean", true))
		var band_step := (24.0 if is_ocean else 28.0) * step_mult
		var x_step := (54.0 if is_ocean else 62.0) * step_mult
		var y_cur := zr.position.y + (20.0 if is_ocean else 12.0)
		var row_idx := 0
		while y_cur < zr.end.y - 8.0:
			var x_cur := zr.position.x + 12.0 + float((row_idx * 29) % 42)
			while x_cur < zr.end.x - 20.0:
				var wave := sin(_time * (2.2 if is_ocean else 1.4) + x_cur * 0.024 + y_cur * 0.032)
				var alpha := clampf(0.10 + 0.16 * (0.5 + 0.5 * wave), 0.04, 0.26)
				var seg_len := (20.0 if is_ocean else 13.0) + 9.0 * (0.5 + 0.5 * cos(_time * 1.5 + x_cur * 0.02))
				var dx_shift := wave * (6.5 if is_ocean else 2.8)
				var p1 := Vector2(clampf(x_cur + dx_shift, zr.position.x + 4.0, zr.end.x - 4.0), y_cur)
				var p2 := Vector2(clampf(x_cur + dx_shift + seg_len, zr.position.x + 4.0, zr.end.x - 4.0), y_cur)
				if p2.x > p1.x + 2.0:
					_water_layer.draw_line(p1, p2, Color(0.80, 0.95, 1.0, alpha), 2.0)
					# Kilau pantulan matahari tipis di puncak gelombang
					if wave > 0.38:
						var glint_mid := (p1.x + p2.x) * 0.5
						var g1 := Vector2(maxf(p1.x, glint_mid - 4.0), y_cur - 0.5)
						var g2 := Vector2(minf(p2.x, glint_mid + 4.0), y_cur - 0.5)
						if g2.x > g1.x + 1.0:
							_water_layer.draw_line(g1, g2, Color(1.0, 0.96, 0.78, alpha * 0.85), 1.5)
				x_cur += x_step
			y_cur += band_step
			row_idx += 1

		if is_ocean:
			# Riak buih putih lembut menyentuh garis pantai/dermaga di sisi atas zona laut
			var lap := 0.5 + 0.5 * sin(_time * 1.6 + zr.position.x * 0.01)
			var shore_y := zr.position.y + 4.0 + lap * 7.0
			if shore_y < zr.end.y - 6.0:
				var x_f := zr.position.x + 8.0
				while x_f < zr.end.x - 24.0:
					var f_wave := sin(_time * 2.0 + x_f * 0.04)
					var fx2 := minf(zr.end.x - 6.0, x_f + 22.0 + f_wave * 6.0)
					var fy := clampf(shore_y + f_wave * 2.2, zr.position.y + 2.0, zr.end.y - 4.0)
					var f_alpha := clampf(0.14 + 0.16 * lap, 0.08, 0.30)
					if fx2 > x_f + 4.0:
						_water_layer.draw_line(Vector2(x_f, fy), Vector2(fx2, fy + 0.6), Color(0.95, 0.99, 1.0, f_alpha), 2.2)
					x_f += 34.0 * step_mult
		else:
			# Riak cincin lembut di kolam teratai keraton
			var ring_x := zr.position.x + zr.size.x * 0.35
			var ring_y := zr.position.y + zr.size.y * 0.55
			var r_phase := fmod(_time * 0.45 + zr.position.x * 0.01, 1.0)
			var ring_r := 6.0 + r_phase * 18.0
			_water_layer.draw_arc(Vector2(ring_x, ring_y), ring_r, 0.0, TAU, 24, Color(0.85, 0.97, 0.92, (1.0 - r_phase) * 0.22), 1.4)


func _draw_banner_layer() -> void:
	if _banner_layer == null or _banners.is_empty():
		return
	var outline_col := Color("#261810")
	var wood_col := Color("#7E5128")
	for b in _banners:
		var pos: Vector2 = b["pos"] as Vector2
		var primary: Color = b["primary"] as Color
		var trim: Color = b["trim"] as Color
		var h := float(b["height"])
		var phase := float(b["phase"])

		# Bayangan tiang di tanah
		_banner_layer.draw_set_transform(pos + Vector2(3, 1), 0.0, Vector2(1.0, 0.45))
		_banner_layer.draw_circle(Vector2.ZERO, 6.0, Color(0.05, 0.03, 0.02, 0.34))
		_banner_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		var top_pt := pos + Vector2(0.0, -h)
		_banner_layer.draw_line(pos + Vector2(0, 1), top_pt, outline_col, 4.0)
		_banner_layer.draw_line(pos, top_pt + Vector2(0, 1), wood_col, 2.0)
		# Ujung mustaka bulat emas (tanpa simbol salib)
		_banner_layer.draw_circle(top_pt + Vector2(0, -2.5), 3.4, outline_col)
		_banner_layer.draw_circle(top_pt + Vector2(0, -2.5), 2.2, trim)

		# Kain umbul-umbul meruncing berkibar tertiup angin (poligon bersegmen)
		var flag_len := h * 0.92
		var flag_half_h := h * 0.21
		var attach_y := top_pt.y + flag_half_h + 2.0
		var segs := 5
		var top_edge: PackedVector2Array = PackedVector2Array()
		var bot_edge: PackedVector2Array = PackedVector2Array()
		var mid_strip: PackedVector2Array = PackedVector2Array()
		for i in range(segs + 1):
			var t := float(i) / float(segs)
			var flutter := sin(_time * 4.5 + phase - t * 3.4) * (1.2 + t * 4.2)
			var taper := 1.0 - t * 0.55
			var px := pos.x + 1.5 + t * flag_len
			var cy := attach_y + flutter + t * 2.2
			top_edge.append(Vector2(px, cy - flag_half_h * taper))
			bot_edge.append(Vector2(px, cy + flag_half_h * taper))
			mid_strip.append(Vector2(px, cy))

		var poly := PackedVector2Array()
		for pt in top_edge:
			poly.append(pt)
		# Ujung ekor walet (swallowtail notch)
		var tip_mid := mid_strip[segs] - Vector2(flag_len * 0.14, 0.0)
		poly.append(tip_mid)
		for i in range(segs, -1, -1):
			poly.append(bot_edge[i])

		_banner_layer.draw_colored_polygon(poly, primary)
		var border := poly.duplicate()
		border.append(poly[0])
		_banner_layer.draw_polyline(border, outline_col, 1.4)
		_banner_layer.draw_polyline(mid_strip, Color(trim.r, trim.g, trim.b, 0.92), 1.6)


func _draw_wildlife_low_layer() -> void:
	if _wildlife_low_layer == null:
		return
	for b in _butterflies:
		var pos: Vector2 = b["pos"] as Vector2
		var phase := float(b["phase"])
		var tint: Color = b["tint"] as Color
		var flap := 0.28 + 0.72 * absf(cos(_time * 11.0 + phase))
		var hover_y := sin(_time * 4.2 + phase) * 3.0
		var draw_pos := pos + Vector2(0.0, hover_y)
		# Bayangan tipis di tanah
		_wildlife_low_layer.draw_circle(pos + Vector2(2.0, 10.0), 2.2, Color(0.05, 0.04, 0.02, 0.16))
		# Sepasang sayap kupu-kupu keemasan
		var span := 4.4 * flap
		_wildlife_low_layer.draw_circle(draw_pos + Vector2(-span, -1.0), 2.4, tint)
		_wildlife_low_layer.draw_circle(draw_pos + Vector2(span, -1.0), 2.4, tint)
		_wildlife_low_layer.draw_circle(draw_pos + Vector2(-span * 0.75, 1.8), 1.7, Color(1.0, 0.84, 0.45, 0.9))
		_wildlife_low_layer.draw_circle(draw_pos + Vector2(span * 0.75, 1.8), 1.7, Color(1.0, 0.84, 0.45, 0.9))
		_wildlife_low_layer.draw_line(draw_pos + Vector2(0, -2.5), draw_pos + Vector2(0, 2.5), Color("#261810"), 1.3)

	for p in _petals:
		var pos: Vector2 = p["pos"] as Vector2
		var phase := float(p["phase"])
		var tint: Color = p["tint"] as Color
		var rot := _time * 2.0 + phase
		var offset := Vector2(cos(rot), sin(rot)) * 2.4
		_wildlife_low_layer.draw_line(pos - offset, pos + offset, Color(tint.r, tint.g, tint.b, 0.78), 2.2)


func _draw_torch_layer() -> void:
	if _torch_layer == null or _torches.is_empty():
		return
	for torch in _torches:
		var pos: Vector2 = torch["pos"] as Vector2
		var radius := float(torch["radius"])
		var col: Color = torch["col"] as Color
		var phase := float(torch["phase"])

		var flicker := 1.0 + 0.08 * sin(_time * 7.8 + phase) + 0.05 * cos(_time * 13.4 + phase * 1.7)
		var r_eff := radius * flicker
		_torch_layer.draw_circle(pos, r_eff, Color(col.r, col.g, col.b, 0.075))
		_torch_layer.draw_circle(pos, r_eff * 0.66, Color(col.r, col.g, col.b, 0.14))
		_torch_layer.draw_circle(pos, r_eff * 0.36, Color(col.r, minf(1.0, col.g + 0.12), minf(1.0, col.b + 0.18), 0.22))
		_torch_layer.draw_circle(pos + Vector2(0.0, -2.0 * flicker), 5.5, Color(1.0, 0.88, 0.48, 0.54))
		_torch_layer.draw_circle(pos + Vector2(0.0, -2.5 * flicker), 2.8, Color(1.0, 0.97, 0.82, 0.85))

		var embers_v: Variant = torch.get("embers", [])
		if embers_v is Array:
			var embers: Array = embers_v
			for emb in embers:
				if not (emb is Dictionary):
					continue
				var age := float(emb.get("age", 0.0))
				var dx := float(emb.get("dx", 0.0))
				var drift := float(emb.get("drift", 5.0))
				var rise := float(emb.get("rise", 20.0))
				var ex := pos.x + dx + sin(age * TAU + phase) * drift
				var ey := pos.y - 4.0 - age * rise
				var ea := (1.0 - age) * 0.85
				var er := 1.2 + (1.0 - age) * 1.1
				_torch_layer.draw_circle(Vector2(ex, ey), er, Color(1.0, 0.78, 0.32, ea))


func _draw_atmosphere_layer() -> void:
	if _atmosphere_layer == null:
		return
	if _atmosphere_enabled:
		var h := maxf(720.0, world_size.y)
		# Berkas sinar matahari diagonal lembut (alpha <= 0.08)
		for sb in _sunbeams:
			var bx := float(sb["x"]) + sin(_time * 0.18 + float(sb["phase"])) * 24.0
			var bw := float(sb["width"])
			var a := minf(0.075, float(sb["alpha"]) * (0.85 + 0.15 * sin(_time * 0.45 + float(sb["phase"]))))
			var slant := h * 0.34
			var beam_poly := PackedVector2Array([
				Vector2(bx, 0.0),
				Vector2(bx + bw, 0.0),
				Vector2(bx + bw + slant, h),
				Vector2(bx + slant, h),
			])
			_atmosphere_layer.draw_colored_polygon(beam_poly, Color(_atmosphere_warmth.r, _atmosphere_warmth.g, _atmosphere_warmth.b, a))

		# Awan tipis melayang pelan (alpha <= 0.08)
		for cl in _clouds:
			var cpos: Vector2 = cl["pos"] as Vector2
			var rx := float(cl["rx"])
			var ry := float(cl["ry"])
			var ca := minf(0.075, float(cl["alpha"]))
			var col_wisp := Color(1.0, 0.98, 0.93, ca)
			_atmosphere_layer.draw_set_transform(cpos, 0.0, Vector2(1.0, ry / maxf(1.0, rx)))
			_atmosphere_layer.draw_circle(Vector2.ZERO, rx, col_wisp)
			_atmosphere_layer.draw_circle(Vector2(-rx * 0.48, 4.0), rx * 0.68, Color(1.0, 0.98, 0.93, ca * 0.8))
			_atmosphere_layer.draw_circle(Vector2(rx * 0.46, 3.0), rx * 0.64, Color(1.0, 0.98, 0.93, ca * 0.8))
			_atmosphere_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Burung camar pelabuhan meluncur (sayap V berkepak + bayangan samar di bawah)
	for g in _seagulls:
		var pos: Vector2 = g["pos"] as Vector2
		var vel: Vector2 = g["vel"] as Vector2
		var phase := float(g["phase"])
		var sc := float(g["scale"])
		var facing := 1.0 if vel.x >= 0.0 else -1.0
		var flap_cycle := sin(_time * 5.0 + phase)
		var wing_y := flap_cycle * 4.5 * sc
		var wing_x := 8.5 * sc

		# Bayangan samar di bawah camar
		_atmosphere_layer.draw_set_transform(pos + Vector2(6.0, 26.0), 0.0, Vector2(1.0, 0.42))
		_atmosphere_layer.draw_circle(Vector2.ZERO, 6.5 * sc, Color(0.04, 0.07, 0.10, 0.16))
		_atmosphere_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		var left_tip := pos + Vector2(-wing_x, -2.5 * sc + wing_y)
		var right_tip := pos + Vector2(wing_x, -2.5 * sc + wing_y)
		var mid_l := pos + Vector2(-wing_x * 0.48, -3.2 * sc + wing_y * 0.35)
		var mid_r := pos + Vector2(wing_x * 0.48, -3.2 * sc + wing_y * 0.35)
		var pts := PackedVector2Array([left_tip, mid_l, pos, mid_r, right_tip])
		_atmosphere_layer.draw_polyline(pts, Color(0.18, 0.22, 0.27, 0.82), 3.0 * sc)
		_atmosphere_layer.draw_polyline(pts, Color(0.95, 0.97, 0.99, 0.96), 1.8 * sc)
		# Badan camar kecil
		_atmosphere_layer.draw_line(pos - Vector2(facing * 3.0 * sc, 0.0), pos + Vector2(facing * 3.6 * sc, 0.0), Color("#E8EEF2"), 2.2 * sc)


func _hash01(seed_int: int) -> float:
	var n := absi((seed_int * 1103515245 + 12345) % 9973)
	return float(n) / 9973.0
