extends Node
## Memuat aset dari Assets/ jika tersedia, atau membangkitkan placeholder rapi
## bertema Relief Mantingan & Jepara Abad XVI (kayu jati, kertas lontar, hijau keraton, emas pudar).
## Menyediakan sistem tipografi resmi (Cinzel, Lora, Plus Jakarta Sans - SIL OFL)
## serta pembangun StyleBox material taktil (perkamen, kayu, bingkai warisan).

const COLOR_TERRACOTTA := Color("#9E3B2B")
const COLOR_TERRACOTTA_DARK := Color("#74281C")
const COLOR_CREAM := Color("#F5EAD6")
const COLOR_CREAM_DARK := Color("#D8C5A3")
const COLOR_SEA_TEAL := Color("#1E6B7B")
const COLOR_SEA_TEAL_DARK := Color("#144954")
const COLOR_GOLD := Color("#D4A24C")
const COLOR_GOLD_MUTED := Color("#B8964B")
const COLOR_GOLD_DARK := Color("#8C692B")
const COLOR_DARK_BROWN := Color("#3B2418")
const COLOR_PANEL_DARK := Color("#231914")
const COLOR_BG_DEEP := Color("#141B17")
const COLOR_SUCCESS := Color("#2E7D4F")
const COLOR_ERROR := Color("#B83227")

# Palet material historis autentik (Manuskrip Lontar & Kayu Jati Keraton)
const COLOR_PARCHMENT := Color("#F6ECDA")
const COLOR_PARCHMENT_CARD := Color("#EFE1C6")
const COLOR_PARCHMENT_BORDER := Color("#9C7F52")
const COLOR_PARCHMENT_RULE := Color("#C2A880")
const COLOR_INK := Color("#1E120A")
const COLOR_INK_MUTED := Color("#543D2C")
const COLOR_JADE_DARK := Color("#16201A")
const COLOR_JADE_SURFACE := Color("#1E2B23")
const COLOR_WOOD_DARK := Color("#3D2518")
const COLOR_WOOD_HOVER := Color("#543321")

const COLOR_TAG_FAKTA := Color("#1B5D6B")
const COLOR_TAG_TRADISI := Color("#9E6819")
const COLOR_TAG_FIKSI := Color("#8E3426")

const FONT_DISPLAY_PATH := "res://Assets/Fonts/Cinzel.ttf"
const FONT_SERIF_PATH := "res://Assets/Fonts/Lora.ttf"
const FONT_SERIF_ITALIC_PATH := "res://Assets/Fonts/Lora-Italic.ttf"
const FONT_UI_PATH := "res://Assets/Fonts/PlusJakartaSans.ttf"
const WOOD_PANEL_TEX_PATH := "res://Assets/UI/MainMenu/panel_kayu.png"

var _texture_cache: Dictionary = {}
var _font_cache: Dictionary = {}
var _cached_theme: Theme = null


func load_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("[AssetLoader] File JSON tidak ditemukan: %s" % path)
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[AssetLoader] Gagal membuka file JSON: %s" % path)
		return null
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		push_error("[AssetLoader] JSON tidak valid di %s (baris %d): %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	return json.data


func _make_font_variation(font_path: String, weight: int, glyph_spacing: int = 0) -> Font:
	var key := "%s_%d_%d" % [font_path, weight, glyph_spacing]
	if _font_cache.has(key):
		return _font_cache[key]
	if not ResourceLoader.exists(font_path):
		return ThemeDB.fallback_font
	var base := load(font_path) as FontFile
	if base == null:
		return ThemeDB.fallback_font
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {"wght": weight}
	if glyph_spacing != 0:
		fv.spacing_glyph = glyph_spacing
	if font_path != FONT_UI_PATH and ResourceLoader.exists(FONT_UI_PATH):
		var ui_base := load(FONT_UI_PATH) as FontFile
		if ui_base != null:
			var fb: Array[Font] = [ui_base]
			fv.fallbacks = fb
	_font_cache[key] = fv
	return fv


func get_font_display(bold: bool = true) -> Font:
	return _make_font_variation(FONT_DISPLAY_PATH, 700 if bold else 600, 1)


func get_font_serif(bold: bool = false, italic: bool = false) -> Font:
	if italic:
		return _make_font_variation(FONT_SERIF_ITALIC_PATH, 600 if bold else 400, 0)
	return _make_font_variation(FONT_SERIF_PATH, 700 if bold else 400, 0)


func get_font_ui(bold: bool = false) -> Font:
	return _make_font_variation(FONT_UI_PATH, 600 if bold else 400, 0)


func load_texture_or_placeholder(
	path: String,
	size: Vector2i = Vector2i(96, 96),
	bg_color: Color = COLOR_TERRACOTTA,
	accent_color: Color = COLOR_GOLD,
	motif: String = "crest"
) -> Texture2D:
	if not path.is_empty() and ResourceLoader.exists(path):
		var loaded := load(path)
		if loaded is Texture2D:
			return loaded

	var cache_key := "%s_%dx%d_%s_%s_%s" % [path, size.x, size.y, bg_color.to_html(), accent_color.to_html(), motif]
	if _texture_cache.has(cache_key):
		return _texture_cache[cache_key]

	var w := maxi(16, size.x)
	var h := maxi(16, size.y)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(bg_color)

	var border := maxi(3, mini(w, h) / 16)
	for x in range(w):
		for y in range(h):
			if x < border or x >= w - border or y < border or y >= h - border:
				img.set_pixel(x, y, accent_color)
			elif x < border + 2 or x >= w - border - 2 or y < border + 2 or y >= h - border - 2:
				img.set_pixel(x, y, COLOR_DARK_BROWN)

	_draw_motif(img, w, h, motif, accent_color)
	var tex := ImageTexture.create_from_image(img)
	_texture_cache[cache_key] = tex
	return tex


func _draw_motif(img: Image, w: int, h: int, motif: String, accent: Color) -> void:
	var cx := w / 2
	var cy := h / 2
	var r := mini(w, h) / 4

	match motif:
		"crown", "player":
			for x in range(cx - r, cx + r):
				for y in range(cy + r / 3, cy + r):
					img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_CREAM)
			for x in range(cx - r / 2, cx + r / 2):
				for y in range(cy - r / 2, cy + r / 4):
					if (x - cx) * (x - cx) + (y - (cy - r / 8)) * (y - (cy - r / 8)) <= (r / 2) * (r / 2):
						img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_CREAM)
			for x in range(cx - r / 2, cx + r / 2):
				for y in range(cy - r, cy - r / 2):
					if absi(x - cx) <= (y - (cy - r)) + 3:
						img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), accent)
		"scroll", "archive":
			for x in range(cx - r, cx + r):
				for y in range(cy - r + 4, cy + r - 4):
					img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_CREAM)
			for line_idx in range(3):
				var ly := cy - r / 2 + line_idx * maxi(4, r / 2)
				for x in range(cx - r + 8, cx + r - 8):
					if ly >= 0 and ly < h:
						img.set_pixel(clampi(x, 0, w - 1), ly, COLOR_DARK_BROWN)
		"ship", "fleet":
			for x in range(cx - r, cx + r):
				for y in range(cy + 2, cy + r / 2 + 4):
					if absi(x - cx) < r - (y - cy) / 2:
						img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_DARK_BROWN)
			for y in range(cy - r, cy + 2):
				var span := maxi(2, int(float(y - (cy - r)) * 0.7))
				for x in range(cx - span / 2, cx + span):
					img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_CREAM)
		"challenge":
			for x in range(cx - r, cx + r):
				for y in range(cy - r, cy + r):
					if absi(x - cx) + absi(y - cy) <= r:
						img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), accent)
					elif absi(x - cx) + absi(y - cy) <= r + 3:
						img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_CREAM)
		"gate":
			for x in range(cx - r, cx - r / 3):
				for y in range(cy - r, cy + r):
					img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), accent)
			for x in range(cx + r / 3, cx + r):
				for y in range(cy - r, cy + r):
					img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), accent)
			for x in range(cx - r - 3, cx + r + 3):
				for y in range(cy - r - 2, cy - r / 2):
					img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), COLOR_CREAM)
		_:
			for x in range(cx - r, cx + r):
				for y in range(cy - r, cy + r):
					var dist := absi(x - cx) + absi(y - cy)
					if dist <= r and dist >= r - 4:
						img.set_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1), accent)


func load_audio_or_null(path: String) -> AudioStream:
	if not path.is_empty() and ResourceLoader.exists(path):
		var loaded := load(path)
		if loaded is AudioStream:
			return loaded
	return null


func get_tag_color(source_tag: String) -> Color:
	match source_tag.to_upper():
		"FAKTA":
			return COLOR_TAG_FAKTA
		"TRADISI":
			return COLOR_TAG_TRADISI
		"FIKSI GAME":
			return COLOR_TAG_FIKSI
		_:
			return COLOR_DARK_BROWN


func create_panel_style(
	bg_color: Color = COLOR_PANEL_DARK,
	border_color: Color = COLOR_GOLD_MUTED,
	corner_radius: int = 6,
	border_width: int = 2,
	padding: int = 14
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(corner_radius)
	sb.content_margin_left = padding
	sb.content_margin_right = padding
	sb.content_margin_top = padding
	sb.content_margin_bottom = padding
	sb.shadow_color = Color(0.03, 0.02, 0.01, 0.34)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb


func create_parchment_style(padding: int = 20, corner_radius: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_PARCHMENT
	sb.border_color = COLOR_PARCHMENT_BORDER
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 4
	sb.set_corner_radius_all(corner_radius)
	sb.content_margin_left = padding
	sb.content_margin_right = padding
	sb.content_margin_top = padding
	sb.content_margin_bottom = padding
	sb.shadow_color = Color(0.05, 0.03, 0.01, 0.44)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	return sb


func create_parchment_card_style(padding: int = 14, accent_left: Color = COLOR_GOLD_DARK) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_PARCHMENT_CARD
	sb.border_width_left = 4
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.border_color = accent_left
	sb.set_corner_radius_all(3)
	sb.content_margin_left = padding + 4
	sb.content_margin_right = padding
	sb.content_margin_top = padding - 2
	sb.content_margin_bottom = padding - 2
	return sb


func create_heritage_panel_style(padding: int = 16, corner_radius: int = 6) -> StyleBoxFlat:
	return create_panel_style(COLOR_JADE_DARK, COLOR_GOLD_MUTED, corner_radius, 2, padding)


func create_wood_button_style(hover: bool = false, pressed: bool = false) -> StyleBox:
	# Gaya tombol kayu jati kompak berbingkai emas (tidak terdistorsi pada tinggi 36-44 px)
	var sb := StyleBoxFlat.new()
	if pressed:
		sb.bg_color = Color("#2E1B11")
		sb.border_color = COLOR_GOLD
	elif hover:
		sb.bg_color = Color("#5C3723")
		sb.border_color = Color("#E8C472")
	else:
		sb.bg_color = Color("#462919")
		sb.border_color = COLOR_GOLD_MUTED
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0.05, 0.03, 0.01, 0.30)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	return sb


func create_button_style(bg_color: Color, border_color: Color = COLOR_GOLD_MUTED) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	return sb


func create_focus_ring_style(border_color: Color = COLOR_GOLD, corner_radius: int = 6, border_width: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.border_width_left = maxi(border_width, 4)
	sb.set_corner_radius_all(corner_radius)
	sb.expand_margin_left = 1
	sb.expand_margin_right = 1
	sb.expand_margin_top = 1
	sb.expand_margin_bottom = 1
	return sb


func create_badge_style(source_tag: String) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = get_tag_color(source_tag)
	sb.border_color = Color(0.96, 0.91, 0.80, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func build_theme() -> Theme:
	if _cached_theme != null:
		return _cached_theme

	var theme := Theme.new()
	var ui_regular := get_font_ui(false)
	var ui_bold := get_font_ui(true)
	var serif_regular := get_font_serif(false, false)
	var serif_bold := get_font_serif(true, false)
	var serif_italic := get_font_serif(false, true)

	theme.default_font = ui_regular
	theme.default_font_size = 15

	theme.set_font("font", "Label", ui_regular)
	theme.set_color("font_color", "Label", COLOR_CREAM)

	theme.set_font("normal_font", "RichTextLabel", serif_regular)
	theme.set_font("bold_font", "RichTextLabel", serif_bold)
	theme.set_font("italics_font", "RichTextLabel", serif_italic)
	theme.set_font("bold_italics_font", "RichTextLabel", get_font_serif(true, true))
	theme.set_color("default_color", "RichTextLabel", COLOR_CREAM)

	theme.set_stylebox("panel", "PanelContainer", create_panel_style(COLOR_JADE_DARK, COLOR_GOLD_MUTED, 6, 2, 14))
	theme.set_stylebox("panel", "Panel", create_panel_style(COLOR_JADE_DARK, COLOR_GOLD_MUTED, 6, 2, 12))

	theme.set_font("font", "Button", ui_bold)
	theme.set_stylebox("normal", "Button", create_button_style(COLOR_TERRACOTTA, COLOR_GOLD_MUTED))
	theme.set_stylebox("hover", "Button", create_button_style(COLOR_TERRACOTTA.lightened(0.14), COLOR_CREAM))
	theme.set_stylebox("pressed", "Button", create_button_style(COLOR_TERRACOTTA_DARK, COLOR_GOLD))
	theme.set_stylebox("disabled", "Button", create_button_style(Color("#3C352E"), Color("#6E6357")))
	theme.set_stylebox("focus", "Button", create_focus_ring_style(COLOR_GOLD, 6, 2))
	theme.set_color("font_color", "Button", COLOR_CREAM)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", COLOR_GOLD)
	theme.set_color("font_disabled_color", "Button", Color("#9C9082"))

	# CheckBox tidak boleh mewarisi latar merah Button; gunakan gaya transparan agar kontras di perkamen
	var cb_empty := StyleBoxEmpty.new()
	cb_empty.content_margin_left = 4
	cb_empty.content_margin_right = 6
	cb_empty.content_margin_top = 4
	cb_empty.content_margin_bottom = 4
	var cb_hover := StyleBoxFlat.new()
	cb_hover.bg_color = Color(0.55, 0.42, 0.22, 0.12)
	cb_hover.set_corner_radius_all(4)
	cb_hover.content_margin_left = 4
	cb_hover.content_margin_right = 6
	cb_hover.content_margin_top = 4
	cb_hover.content_margin_bottom = 4
	for st in ["normal", "pressed", "disabled", "focus"]:
		theme.set_stylebox(st, "CheckBox", cb_empty)
	theme.set_stylebox("hover", "CheckBox", cb_hover)
	theme.set_stylebox("hover_pressed", "CheckBox", cb_hover)
	theme.set_font("font", "CheckBox", ui_bold)
	theme.set_color("font_color", "CheckBox", COLOR_INK)
	theme.set_color("font_hover_color", "CheckBox", COLOR_TERRACOTTA_DARK)
	theme.set_color("font_pressed_color", "CheckBox", COLOR_INK)
	theme.set_color("font_hover_pressed_color", "CheckBox", COLOR_TERRACOTTA_DARK)
	theme.set_color("font_focus_color", "CheckBox", COLOR_INK)
	theme.set_color("font_disabled_color", "CheckBox", COLOR_INK_MUTED)

	_cached_theme = theme
	return theme


func get_ui_icon(icon_name: String, col: Color = Color("#F9DF8C")) -> Texture2D:
	var cache_key := "ui_icon_%s_%s" % [icon_name, col.to_html()]
	if _texture_cache.has(cache_key):
		return _texture_cache[cache_key]

	var sz := 24
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	match icon_name:
		"speaker_on":
			# Badan speaker kiri + gelombang suara kanan
			for y in range(9, 15):
				for x in range(3, 8):
					img.set_pixel(x, y, col)
			for x in range(8, 13):
				var half := 3 + (x - 8)
				for y in range(12 - half, 12 + half):
					img.set_pixel(x, clampi(y, 0, sz - 1), col)
			for r in [4, 8]:
				for deg in range(-52, 53, 6):
					var rad := deg_to_rad(float(deg))
					var px := int(roundf(13.0 + cos(rad) * float(r)))
					var py := int(roundf(11.5 + sin(rad) * float(r)))
					if px >= 0 and px < sz and py >= 0 and py < sz:
						img.set_pixel(px, py, col)
						if px + 1 < sz:
							img.set_pixel(px + 1, py, col)
		"speaker_off":
			for y in range(9, 15):
				for x in range(3, 8):
					img.set_pixel(x, y, col)
			for x in range(8, 13):
				var half := 3 + (x - 8)
				for y in range(12 - half, 12 + half):
					img.set_pixel(x, clampi(y, 0, sz - 1), col)
			var err_col := Color("#FF8A7A")
			for i in range(7):
				var x1 := 15 + i
				var y1 := 8 + i
				var y2 := 15 - i
				if x1 < sz:
					img.set_pixel(x1, y1, err_col)
					img.set_pixel(x1, y2, err_col)
					if x1 + 1 < sz:
						img.set_pixel(x1 + 1, y1, err_col)
						img.set_pixel(x1 + 1, y2, err_col)
		"reset", "retry":
			for deg in range(35, 315, 5):
				var rad := deg_to_rad(float(deg))
				var px := int(roundf(12.0 + cos(rad) * 7.0))
				var py := int(roundf(12.0 + sin(rad) * 7.0))
				img.set_pixel(clampi(px, 0, sz - 1), clampi(py, 0, sz - 1), col)
				img.set_pixel(clampi(px + 1, 0, sz - 1), clampi(py, 0, sz - 1), col)
			# Kepala panah kanan atas
			for k in range(5):
				img.set_pixel(16 - k, 5 + k, col)
				img.set_pixel(16, 5 + k, col)
				img.set_pixel(16 - k, 9, col)
		"arrow_right":
			var rim_col := Color("#1E120A")
			for x in range(7, 19):
				var span := clampi(int(ceilf(float(17 - x) * 0.56)), 0, 5)
				if x == 7:
					for y in range(6, 19):
						img.set_pixel(x, y, rim_col)
				elif x == 18:
					img.set_pixel(x, 12, rim_col)
				else:
					img.set_pixel(x, 12 - span - 1, rim_col)
					img.set_pixel(x, 12 + span + 1, rim_col)
			for x in range(8, 18):
				var span := clampi(int(ceilf(float(17 - x) * 0.56)), 0, 5)
				for y in range(12 - span, 12 + span + 1):
					img.set_pixel(x, y, col)
		"arrow_down":
			for y in range(8, 16):
				var span := clampi(7 - (y - 8), 0, 6)
				for x in range(12 - span, 12 + span + 1):
					img.set_pixel(clampi(x, 0, sz - 1), y, col)
		"play":
			for x in range(7, 18):
				var span := clampi(int(ceilf(float(17 - x) * 0.62)), 0, 6)
				for y in range(12 - span, 12 + span + 1):
					img.set_pixel(x, clampi(y, 0, sz - 1), col)
		"back":
			for x in range(6, 17):
				var span := clampi(int(ceilf(float(x - 6) * 0.62)), 0, 6)
				for y in range(12 - span, 12 + span + 1):
					img.set_pixel(x, clampi(y, 0, sz - 1), col)
		"check":
			var p0 := Vector2(5.0, 12.5)
			var p1 := Vector2(9.5, 17.0)
			var p2 := Vector2(18.5, 7.0)
			for y in range(sz):
				for x in range(sz):
					var pt := Vector2(float(x), float(y))
					var d1 := pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, p0, p1))
					var d2 := pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, p1, p2))
					if minf(d1, d2) <= 1.35:
						img.set_pixel(x, y, col)
		"check_badge":
			var c := Vector2(11.5, 11.5)
			var p0 := Vector2(7.0, 12.0)
			var p1 := Vector2(10.2, 15.2)
			var p2 := Vector2(16.5, 8.2)
			for y in range(sz):
				for x in range(sz):
					var pt := Vector2(float(x), float(y))
					var dist := pt.distance_to(c)
					if dist <= 11.2:
						if dist > 9.9:
							img.set_pixel(x, y, Color("#0D2618"))
						elif dist > 8.3:
							img.set_pixel(x, y, col)
						else:
							var d1 := pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, p0, p1))
							var d2 := pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, p1, p2))
							if minf(d1, d2) <= 1.25:
								img.set_pixel(x, y, Color("#F8FFF9"))
							else:
								img.set_pixel(x, y, Color("#1B6A42"))
		"close":
			var a1 := Vector2(6.5, 6.5)
			var b1 := Vector2(17.5, 17.5)
			var a2 := Vector2(6.5, 17.5)
			var b2 := Vector2(17.5, 6.5)
			for y in range(sz):
				for x in range(sz):
					var pt := Vector2(float(x), float(y))
					var d1 := pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, a1, b1))
					var d2 := pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, a2, b2))
					if minf(d1, d2) <= 1.35:
						img.set_pixel(x, y, col)
		"anchor":
			# Cincin atas jangkar
			for y in range(3, 9):
				for x in range(9, 16):
					var d := Vector2(float(x), float(y)).distance_to(Vector2(12.0, 5.5))
					if d >= 1.3 and d <= 2.9:
						img.set_pixel(x, y, col)
			# Batang vertikal & palang horizontal
			for y in range(8, 19):
				img.set_pixel(11, y, col)
				img.set_pixel(12, y, col)
			for x in range(8, 16):
				img.set_pixel(x, 10, col)
				img.set_pixel(x, 11, col)
			# Lengan bawah jangkar melengkung & ujung kait
			for y in range(13, 21):
				for x in range(4, 20):
					var d := Vector2(float(x), float(y)).distance_to(Vector2(11.5, 13.5))
					if d >= 5.2 and d <= 7.1 and y >= 14:
						img.set_pixel(x, y, col)
			for k in range(3):
				img.set_pixel(5 + k, 13 + k, col)
				img.set_pixel(18 - k, 13 + k, col)
		"pause":
			for y in range(5, 19):
				for x in [6, 7, 8, 9, 14, 15, 16, 17]:
					img.set_pixel(x, y, col)
		"archive":
			for x in range(5, 19):
				for y in range(4, 20):
					if x == 5 or x == 18 or y == 4 or y == 19:
						img.set_pixel(x, y, col)
			for ly in [8, 12, 16]:
				for x in range(8, 16):
					img.set_pixel(x, ly, col)
		"hamburger":
			for y in [6, 7, 11, 12, 16, 17]:
				for x in range(4, 20):
					img.set_pixel(x, y, col)
		"fullscreen":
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
		"windowed":
			for i in range(5):
				img.set_pixel(4 + i, 8, col)
				img.set_pixel(8, 4 + i, col)
				img.set_pixel(15 + i, 8, col)
				img.set_pixel(15, 4 + i, col)
				img.set_pixel(4 + i, 15, col)
				img.set_pixel(8, 15 + i, col)
				img.set_pixel(15 + i, 15, col)
				img.set_pixel(15, 15 + i, col)

	var tex := ImageTexture.create_from_image(img)
	_texture_cache[cache_key] = tex
	return tex
