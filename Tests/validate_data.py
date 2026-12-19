#!/usr/bin/env python3
"""
Automated validation suite for Jejak Sang Ratu: Kejayaan Jepara.
Validates:
1. All JSON files under Data/ (UTF-8 syntax, schema integrity, historical source tags, quiz keys).
2. All .tscn scene references and project.godot paths.
3. All non-Assets res:// references inside Scripts/.
"""

import json
import re
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "Data"
SCENES_DIR = ROOT / "Scenes"
SCRIPTS_DIR = ROOT / "Scripts"
VALID_TAGS = {"FAKTA", "TRADISI", "FIKSI GAME"}

errors: list[str] = []
checks_passed = 0


def check(condition: bool, message: str) -> None:
    global checks_passed
    if condition:
        checks_passed += 1
    else:
        errors.append(message)


def load_json(rel_path: str):
    full = ROOT / rel_path
    if not full.exists():
        errors.append(f"Missing required JSON file: {rel_path}")
        return None
    try:
        with full.open("r", encoding="utf-8") as f:
            data = json.load(f)
        check(True, f"Parsed {rel_path}")
        return data
    except Exception as exc:
        errors.append(f"Invalid JSON in {rel_path}: {exc}")
        return None


def validate_tag_and_ref(obj: dict, context: str) -> None:
    tag = str(obj.get("source_tag", "")).upper()
    ref = str(obj.get("reference", "")).strip()
    check(tag in VALID_TAGS, f"{context}: invalid source_tag '{tag}' (must be one of {VALID_TAGS})")
    check(len(ref) > 0, f"{context}: empty reference citation")


def validate_missions() -> None:
    data = load_json("Data/Missions/missions.json")
    if not isinstance(data, dict):
        return
    levels = data.get("levels", {})
    for lv in ("1", "2", "3"):
        check(lv in levels, f"missions.json missing level '{lv}'")
        if lv in levels:
            lv_obj = levels[lv]
            scene_rel = str(lv_obj.get("scene", "")).replace("res://", "")
            check((ROOT / scene_rel).exists(), f"missions.json level {lv} scene missing: {scene_rel}")
            steps = lv_obj.get("steps", [])
            check(isinstance(steps, list) and len(steps) >= 4, f"missions.json level {lv} needs >= 4 steps")
            for st in steps:
                check(bool(st.get("id")) and bool(st.get("title")), f"missions.json level {lv} step missing id/title")
            if lv == "2":
                step_ids = [str(st.get("id", "")) for st in steps]
                check("l2_challenge_spice" in step_ids, "missions.json level 2 missing required step 'l2_challenge_spice'")


def validate_references() -> None:
    data = load_json("Data/Historical_Data/references.json")
    if not isinstance(data, dict):
        return
    refs = data.get("references", [])
    check(isinstance(refs, list) and len(refs) >= 4, "references.json must contain S1-S4")
    for idx, r in enumerate(refs):
        check(bool(r.get("code")) and bool(r.get("citation")), f"references.json item {idx} missing code/citation")
        validate_tag_and_ref(r, f"references.json[{idx}]")


def validate_opening_cutscene() -> None:
    rel = "Data/Dialogues/opening_cutscene.json"
    data = load_json(rel)
    if not isinstance(data, dict):
        return
    slides = data.get("slides", [])
    check(isinstance(slides, list) and len(slides) >= 4, f"{rel} must contain >= 4 opening slides")
    for idx, sl in enumerate(slides):
        ctx = f"{rel}:slides[{idx}]"
        check(bool(str(sl.get("heading", "")).strip()), f"{ctx} missing heading")
        check(bool(str(sl.get("narration", "")).strip()), f"{ctx} missing narration")
        validate_tag_and_ref(sl, ctx)


def validate_dialogues() -> None:
    for lv in (1, 2, 3):
        rel = f"Data/Dialogues/level{lv}_dialogues.json"
        data = load_json(rel)
        if not isinstance(data, dict):
            continue
        dialogues = data.get("dialogues", {})
        check(isinstance(dialogues, dict) and len(dialogues) >= 2, f"{rel} must contain >= 2 dialogue sequences")
        for did, dobj in dialogues.items():
            lines = dobj.get("lines", [])
            check(isinstance(lines, list) and len(lines) >= 1, f"{rel}:{did} has no lines")
            for li, line in enumerate(lines):
                ctx = f"{rel}:{did}[{li}]"
                check(bool(str(line.get("speaker", "")).strip()), f"{ctx} missing speaker")
                check(bool(str(line.get("text", "")).strip()), f"{ctx} missing text")
                validate_tag_and_ref(line, ctx)


def validate_archives() -> None:
    seen_ids: set[str] = set()
    for lv in (1, 2, 3):
        rel = f"Data/Historical_Data/level{lv}_archives.json"
        data = load_json(rel)
        if not isinstance(data, dict):
            continue
        archives = data.get("archives", [])
        check(isinstance(archives, list) and len(archives) == 3, f"{rel} must have exactly 3 archives")
        for idx, arc in enumerate(archives):
            ctx = f"{rel}[{idx}]"
            aid = str(arc.get("id", "")).strip()
            check(bool(aid) and aid not in seen_ids, f"{ctx} missing or duplicate archive id '{aid}'")
            seen_ids.add(aid)
            check(bool(str(arc.get("title", "")).strip()), f"{ctx} missing title")
            check(bool(str(arc.get("content", "")).strip()), f"{ctx} missing content")
            validate_tag_and_ref(arc, ctx)
    check(len(seen_ids) == 9, f"Expected 9 unique archives across 3 levels, got {len(seen_ids)}")


def validate_level1_challenges() -> None:
    chrono = load_json("Data/Historical_Data/level1_chronology.json")
    if isinstance(chrono, dict):
        validate_tag_and_ref(chrono, "level1_chronology.json")
        events = chrono.get("events", [])
        check(len(events) == 5, "level1_chronology.json must have 5 events")
        orders = sorted(int(ev.get("order", -1)) for ev in events)
        check(orders == [1, 2, 3, 4, 5], f"level1_chronology.json orders must be 1..5, got {orders}")
        for i, ev in enumerate(events):
            validate_tag_and_ref(ev, f"level1_chronology.json:events[{i}]")

    tapa = load_json("Data/Historical_Data/level1_tapa_investigation.json")
    if isinstance(tapa, dict):
        validate_tag_and_ref(tapa, "level1_tapa_investigation.json")
        cards = tapa.get("evidence_cards", [])
        check(len(cards) == 4, "level1_tapa_investigation.json must have 4 evidence cards")
        for i, c in enumerate(cards):
            validate_tag_and_ref(c, f"level1_tapa_investigation.json:cards[{i}]")
        concs = tapa.get("conclusions", [])
        check(len(concs) >= 3, "level1_tapa_investigation.json must have >= 3 conclusions")
        correct_count = sum(1 for c in concs if c.get("is_correct") is True)
        check(correct_count == 1, f"level1_tapa_investigation.json must have exactly 1 correct conclusion, got {correct_count}")


def validate_level2_challenges() -> None:
    trade = load_json("Data/Historical_Data/level2_trade.json")
    if isinstance(trade, dict):
        validate_tag_and_ref(trade, "level2_trade.json")
        ports = set(trade.get("ports", []))
        check(ports == {"Malaka", "Maluku", "Banten", "Makassar"}, f"Unexpected ports in level2_trade.json: {ports}")
        turns = trade.get("turns", [])
        check(len(turns) == 6, f"level2_trade.json must have 6 turns, got {len(turns)}")
        for i, t in enumerate(turns):
            ctx = f"level2_trade.json:turns[{i}]"
            check(t.get("correct_port") in ports, f"{ctx} invalid correct_port '{t.get('correct_port')}'")
            check(bool(t.get("feedback_correct")) and bool(t.get("feedback_wrong")), f"{ctx} missing feedback")
            validate_tag_and_ref(t, ctx)

    dip = load_json("Data/Historical_Data/level2_diplomacy.json")
    if isinstance(dip, dict):
        validate_tag_and_ref(dip, "level2_diplomacy.json")
        missions = dip.get("missions", [])
        check(len(missions) == 3, f"level2_diplomacy.json must have 3 missions, got {len(missions)}")
        for i, m in enumerate(missions):
            ctx = f"level2_diplomacy.json:missions[{i}]"
            validate_tag_and_ref(m, ctx)
            opts = m.get("options", [])
            correct_cnt = sum(1 for o in opts if o.get("is_correct") is True)
            check(correct_cnt == 1, f"{ctx} must have exactly 1 correct option, got {correct_cnt}")

    spice = load_json("Data/Historical_Data/level2_spice_catch.json")
    if isinstance(spice, dict):
        validate_tag_and_ref(spice, "level2_spice_catch.json")
        check(
            bool(re.search(r"\bS[1-4]\b", str(spice.get("reference", "")))),
            "level2_spice_catch.json top-level reference must cite S1-S4"
        )
        check(str(spice.get("challenge_id", "")) == "l2_challenge_spice", "level2_spice_catch.json challenge_id must be 'l2_challenge_spice'")
        check(int(spice.get("duration_seconds", 0)) > 0, "level2_spice_catch.json duration_seconds must be > 0")
        check(int(spice.get("target_score", 0)) > 0, "level2_spice_catch.json target_score must be > 0")
        check(int(spice.get("max_durability", 0)) >= 1, "level2_spice_catch.json max_durability must be >= 1")
        check(int(spice.get("completion_bonus_score", 0)) > 0, "level2_spice_catch.json completion_bonus_score must be > 0")

        commodities = spice.get("commodities", [])
        check(isinstance(commodities, list) and len(commodities) >= 4, f"level2_spice_catch.json must have >= 4 commodities, got {len(commodities) if isinstance(commodities, list) else 'non-list'}")
        if isinstance(commodities, list):
            for i, c in enumerate(commodities):
                ctx = f"level2_spice_catch.json:commodities[{i}]"
                check(isinstance(c, dict), f"{ctx} must be an object")
                if isinstance(c, dict):
                    check(bool(str(c.get("id", "")).strip()) and bool(str(c.get("name", "")).strip()), f"{ctx} missing id/name")
                    check(bool(str(c.get("short_label", "")).strip()), f"{ctx} missing short_label")
                    check(int(c.get("points", 0)) > 0, f"{ctx} points must be > 0")
                    check(bool(str(c.get("historical_note", "")).strip()), f"{ctx} missing historical_note")
                    validate_tag_and_ref(c, ctx)
                    check(bool(re.search(r"\bS[1-4]\b", str(c.get("reference", "")))), f"{ctx} reference must cite S1-S4")

        hazards = spice.get("hazards", [])
        check(isinstance(hazards, list) and len(hazards) >= 2, f"level2_spice_catch.json must have >= 2 hazards, got {len(hazards) if isinstance(hazards, list) else 'non-list'}")
        if isinstance(hazards, list):
            for i, h in enumerate(hazards):
                ctx = f"level2_spice_catch.json:hazards[{i}]"
                check(isinstance(h, dict), f"{ctx} must be an object")
                if isinstance(h, dict):
                    check(bool(str(h.get("id", "")).strip()) and bool(str(h.get("name", "")).strip()), f"{ctx} missing id/name")
                    check(bool(str(h.get("short_label", "")).strip()), f"{ctx} missing short_label")
                    check(int(h.get("damage", 0)) >= 1, f"{ctx} damage must be >= 1")
                    check(bool(str(h.get("historical_note", "")).strip()), f"{ctx} missing historical_note")
                    validate_tag_and_ref(h, ctx)
                    check(bool(re.search(r"\bS[1-4]\b", str(h.get("reference", "")))), f"{ctx} reference must cite S1-S4")


def validate_level3_challenges() -> None:
    exp = load_json("Data/Historical_Data/level3_expedition.json")
    if isinstance(exp, dict):
        validate_tag_and_ref(exp, "level3_expedition.json")
        check(int(exp.get("max_spirit", 0)) == 3, "level3_expedition.json max_spirit must be 3")
        scenarios = exp.get("scenarios", [])
        check(len(scenarios) == 4, f"level3_expedition.json must have 4 scenarios, got {len(scenarios)}")
        for i, sc in enumerate(scenarios):
            ctx = f"level3_expedition.json:scenarios[{i}]"
            validate_tag_and_ref(sc, ctx)
            opts = sc.get("options", [])
            correct_cnt = sum(1 for o in opts if o.get("is_correct") is True)
            check(correct_cnt == 1, f"{ctx} must have exactly 1 correct option, got {correct_cnt}")
        ref = exp.get("reflection", {})
        validate_tag_and_ref(ref, "level3_expedition.json:reflection")
        factors = ref.get("factors", [])
        true_cnt = sum(1 for f in factors if f.get("is_true") is True)
        false_cnt = sum(1 for f in factors if f.get("is_true") is False)
        check(true_cnt == 4 and false_cnt == 1, f"reflection must have 4 true + 1 false factors, got {true_cnt}/{false_cnt}")

    quiz = load_json("Data/Historical_Data/level3_heritage_quiz.json")
    if isinstance(quiz, dict):
        heritage = quiz.get("heritage_items", [])
        check(len(heritage) == 3, f"level3_heritage_quiz.json must have 3 heritage items, got {len(heritage)}")
        for i, h in enumerate(heritage):
            validate_tag_and_ref(h, f"level3_heritage_quiz.json:heritage[{i}]")
        questions = quiz.get("questions", [])
        check(len(questions) == 10, f"level3_heritage_quiz.json must have 10 quiz questions, got {len(questions)}")
        correct_indices: set[int] = set()
        for i, q in enumerate(questions):
            ctx = f"level3_heritage_quiz.json:questions[{i}]"
            opts = q.get("options", [])
            cidx = q.get("correct_index", -1)
            check(isinstance(opts, list) and len(opts) == 4, f"{ctx} must have 4 options")
            check(isinstance(cidx, int) and 0 <= cidx < len(opts), f"{ctx} invalid correct_index {cidx}")
            if isinstance(cidx, int):
                correct_indices.add(cidx)
            check(bool(str(q.get("explanation", "")).strip()), f"{ctx} missing explanation")
            validate_tag_and_ref(q, ctx)
        check(len(correct_indices) >= 3, f"Quiz answer indices should be diversified, got {correct_indices}")


def validate_res_paths() -> None:
    res_pattern = re.compile(r'res://[A-Za-z0-9_./\-]+')

    # Check project.godot
    pg = ROOT / "project.godot"
    pg_text = pg.read_text(encoding="utf-8")
    for match in res_pattern.findall(pg_text):
        rel = match.replace("res://", "")
        check((ROOT / rel).exists(), f"project.godot references missing resource: {match}")

    # Check all .tscn files
    tscn_files = sorted(SCENES_DIR.rglob("*.tscn"))
    check(len(tscn_files) >= 16, f"Expected >= 16 scene files, found {len(tscn_files)}")
    for tscn in tscn_files:
        text = tscn.read_text(encoding="utf-8")
        check("[gd_scene" in text, f"Invalid .tscn header in {tscn.relative_to(ROOT)}")
        for match in res_pattern.findall(text):
            rel = match.replace("res://", "")
            check((ROOT / rel).exists(), f"{tscn.relative_to(ROOT)} references missing resource: {match}")

    # Check all .gd files (skip optional Assets/ paths because AssetLoader has fallbacks)
    gd_files = sorted(SCRIPTS_DIR.rglob("*.gd"))
    check(len(gd_files) >= 20, f"Expected >= 20 script files, found {len(gd_files)}")
    for gd in gd_files:
        text = gd.read_text(encoding="utf-8")
        for match in res_pattern.findall(text):
            if match.startswith("res://Assets/"):
                continue
            rel = match.replace("res://", "")
            check((ROOT / rel).exists(), f"{gd.relative_to(ROOT)} references missing path: {match}")


def _read_png_dimensions(png_path: Path) -> tuple[int, int] | None:
    try:
        data = png_path.read_bytes()
        if len(data) < 24 or data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
            return None
        width, height = struct.unpack(">II", data[16:24])
        return width, height
    except Exception:
        return None


def validate_required_png_assets() -> None:
    walk_sheets = [
        "Assets/Characters/walk_retna_muda.png",
        "Assets/Characters/walk_ratu.png",
        "Assets/Characters/walk_penasihat.png",
        "Assets/Characters/walk_utusan.png",
        "Assets/Characters/walk_prajurit.png",
        "Assets/Characters/walk_sungging.png",
        "Assets/Characters/walk_warga.png",
    ]
    for rel in walk_sheets:
        p = ROOT / rel
        exists_non_zero = p.exists() and p.is_file() and p.stat().st_size > 0
        check(exists_non_zero, f"Missing or empty walk spritesheet: {rel}")
        if exists_non_zero:
            dims = _read_png_dimensions(p)
            check(dims == (192, 256), f"Walk spritesheet {rel} must be 192x256 PNG, got {dims}")

    other_assets = [
        "Assets/Characters/portrait_sungging.png",
        "Assets/Objects/icon_archive.png",
        "Assets/Objects/icon_challenge.png",
        "Assets/Objects/icon_gate.png",
        "Assets/UI/badge_penyelidik.png",
        "Assets/UI/badge_ratu_bandar.png",
        "Assets/UI/badge_kranige_dame.png",
        "Assets/UI/MainMenu/btn_hex_jade.png",
        "Assets/Environments/map_level1_keraton.png",
        "Assets/Environments/map_level2_pelabuhan.png",
        "Assets/Environments/map_level3_malaka.png",
        "Assets/UI/map_grid_tiles.png",
        "Assets/UI/map_nusantara_vintage.png",
    ]
    for rel in other_assets:
        p = ROOT / rel
        exists_non_zero = p.exists() and p.is_file() and p.stat().st_size > 0
        check(exists_non_zero, f"Missing or empty PNG asset: {rel}")
        if exists_non_zero:
            dims = _read_png_dimensions(p)
            check(dims is not None and dims[0] > 0 and dims[1] > 0, f"Invalid PNG header in {rel}")


def validate_v2_polish_resources() -> None:
    shader_path = ROOT / "Resources/Shaders/pixel_crisp.gdshader"
    shader_ok = shader_path.exists() and shader_path.is_file() and shader_path.stat().st_size > 0
    check(shader_ok, "Missing or empty shader: Resources/Shaders/pixel_crisp.gdshader")
    if shader_ok:
        shader_text = shader_path.read_text(encoding="utf-8")
        check("shader_type canvas_item" in shader_text, "pixel_crisp.gdshader must declare shader_type canvas_item")

    tileset_path = ROOT / "Resources/Tilesets/map_collision_tileset.tres"
    check(
        tileset_path.exists() and tileset_path.is_file() and tileset_path.stat().st_size > 0,
        "Missing or empty TileSet: Resources/Tilesets/map_collision_tileset.tres",
    )

    fx_path = ROOT / "Scripts/Systems/MapLivingFX.gd"
    check(
        fx_path.exists() and fx_path.is_file() and fx_path.stat().st_size > 0,
        "Missing or empty script: Scripts/Systems/MapLivingFX.gd",
    )

    export_cfg = ROOT / "export_presets.cfg"
    cfg_exists = export_cfg.exists() and export_cfg.is_file()
    check(cfg_exists, "Missing export_presets.cfg")
    if cfg_exists:
        cfg_text = export_cfg.read_text(encoding="utf-8")
        check(
            "vram_texture_compression/for_mobile=true" in cfg_text,
            "export_presets.cfg must set vram_texture_compression/for_mobile=true",
        )


def validate_no_ai_punctuation() -> None:
    em_dash = "\u2014"
    diamond = "\u25c6"
    targets = (
        sorted(DATA_DIR.rglob("*.json"))
        + sorted(SCRIPTS_DIR.rglob("*.gd"))
        + sorted(SCENES_DIR.rglob("*.tscn"))
        + sorted((ROOT / "Resources").rglob("*.tres"))
        + sorted((ROOT / "Tests").rglob("*.gd"))
    )
    for path in targets:
        rel = path.relative_to(ROOT)
        text = path.read_text(encoding="utf-8")
        check(em_dash not in text, f"{rel} still contains forbidden em-dash (U+2014)")
        if path.suffix in (".gd", ".tscn", ".tres"):
            check(diamond not in text, f"{rel} still contains template diamond symbol (U+25C6)")


def _read_ttf_codepoints(ttf_path: Path) -> set[int]:
    data = ttf_path.read_bytes()
    num_tables = struct.unpack(">H", data[4:6])[0]
    cmap_off = None
    for i in range(num_tables):
        tag, _, off, _ = struct.unpack(">4sIII", data[12 + i * 16 : 28 + i * 16])
        if tag == b"cmap":
            cmap_off = off
            break
    if cmap_off is None:
        return set()
    num_sub = struct.unpack(">H", data[cmap_off + 2 : cmap_off + 4])[0]
    cps: set[int] = set()
    for i in range(num_sub):
        _, _, sub_off = struct.unpack(">HHI", data[cmap_off + 4 + i * 8 : cmap_off + 12 + i * 8])
        st = cmap_off + sub_off
        fmt = struct.unpack(">H", data[st : st + 2])[0]
        if fmt == 4:
            seg_cnt = struct.unpack(">H", data[st + 6 : st + 8])[0] // 2
            end_codes = struct.unpack(f">{seg_cnt}H", data[st + 14 : st + 14 + 2 * seg_cnt])
            start_codes = struct.unpack(f">{seg_cnt}H", data[st + 16 + 2 * seg_cnt : st + 16 + 4 * seg_cnt])
            for s, e in zip(start_codes, end_codes):
                if s != 0xFFFF:
                    cps.update(range(s, e + 1))
        elif fmt == 12:
            n_groups = struct.unpack(">I", data[st + 12 : st + 16])[0]
            for g in range(n_groups):
                s, e, _ = struct.unpack(">III", data[st + 16 + g * 12 : st + 28 + g * 12])
                cps.update(range(s, e + 1))
    return cps


def validate_font_glyph_coverage() -> None:
    font_files = {
        "PlusJakartaSans.ttf": ROOT / "Assets/Fonts/PlusJakartaSans.ttf",
        "Cinzel.ttf": ROOT / "Assets/Fonts/Cinzel.ttf",
        "Lora.ttf": ROOT / "Assets/Fonts/Lora.ttf",
        "Lora-Italic.ttf": ROOT / "Assets/Fonts/Lora-Italic.ttf",
    }
    font_cmaps: dict[str, set[int]] = {}
    for fname, fpath in font_files.items():
        exists = fpath.exists() and fpath.is_file()
        check(exists, f"Missing font file: {fpath.relative_to(ROOT)}")
        if exists:
            font_cmaps[fname] = _read_ttf_codepoints(fpath)

    ui_cps = font_cmaps.get("PlusJakartaSans.ttf", set())
    if not ui_cps:
        return

    scan_files = sorted(DATA_DIR.rglob("*.json")) + sorted(SCRIPTS_DIR.rglob("*.gd")) + sorted(SCENES_DIR.rglob("*.tscn"))
    bad_hits: list[str] = []
    for path in scan_files:
        rel = path.relative_to(ROOT)
        lines = path.read_text(encoding="utf-8").splitlines()
        for ln_no, line in enumerate(lines, 1):
            if path.suffix == ".gd" and line.lstrip().startswith("#"):
                continue
            for ch in line:
                cp = ord(ch)
                if cp > 127 and cp not in ui_cps:
                    bad_hits.append(f"{rel}:{ln_no} U+{cp:04X} ({repr(ch)})")
    check(len(bad_hits) == 0, f"Glyphs missing in Web UI font PlusJakartaSans.ttf: {bad_hits[:8]}")

    # Direct .tscn FontFile overrides must also cover every non-ASCII char in that node's text
    ext_font_rx = re.compile(r'\[ext_resource\s+type="FontFile".*?path="res://Assets/Fonts/([^"]+)".*?id="([^"]+)"')
    tscn_bad: list[str] = []
    for tscn in sorted(SCENES_DIR.rglob("*.tscn")):
        txt = tscn.read_text(encoding="utf-8")
        id_to_font = {eid: fname for fname, eid in ext_font_rx.findall(txt)}
        cur_font: str | None = None
        for ln_no, line in enumerate(txt.splitlines(), 1):
            if line.startswith("[node "):
                cur_font = None
            elif line.startswith("theme_override_fonts/") and 'ExtResource("' in line:
                eid = line.split('ExtResource("', 1)[1].split('")', 1)[0]
                cur_font = id_to_font.get(eid)
            elif line.startswith("text = ") and cur_font and cur_font in font_cmaps:
                cps = font_cmaps[cur_font]
                for ch in line:
                    cp = ord(ch)
                    if cp > 127 and cp not in cps:
                        tscn_bad.append(f"{tscn.relative_to(ROOT)}:{ln_no} {cur_font} lacks U+{cp:04X}")
    check(len(tscn_bad) == 0, f"Scene direct FontFile lacks glyphs: {tscn_bad[:8]}")

    pg_txt = (ROOT / "project.godot").read_text(encoding="utf-8")
    check("window/dpi/allow_hidpi=true" in pg_txt, "project.godot must enable allow_hidpi=true for Ultra-HD crispness")
    check('config/icon="res://Assets/UI/app_icon.png"' in pg_txt, "project.godot must use custom game icon res://Assets/UI/app_icon.png")
    check('boot_splash/image="res://Assets/UI/boot_splash.png"' in pg_txt, "project.godot must configure custom boot_splash/image")
    for brand_rel in ("Assets/UI/app_icon.png", "Assets/UI/boot_splash.png"):
        bp = ROOT / brand_rel
        ok_b = bp.exists() and bp.is_file() and bp.stat().st_size > 0
        check(ok_b, f"Missing custom branding image: {brand_rel}")
        if ok_b:
            bdims = _read_png_dimensions(bp)
            check(bdims is not None and bdims[0] >= 256 and bdims[1] >= 256, f"Invalid PNG dims for {brand_rel}: {bdims}")


def validate_v11_audio_resources() -> None:
    bgm_tracks = [
        "bgm_menu",
        "bgm_cutscene",
        "bgm_level1",
        "bgm_level2",
        "bgm_level3",
        "bgm_minigame",
        "bgm_penobatan",
        "bgm_ending",
    ]
    for name in bgm_tracks:
        p = ROOT / f"Assets/Audio/BGM/{name}.ogg"
        check(p.exists() and p.is_file() and p.stat().st_size > 10000, f"Missing or too small mastered BGM: {p.relative_to(ROOT)}")

    amb_tracks = [
        "amb_level1_keraton",
        "amb_level2_pelabuhan",
        "amb_level3_malaka",
    ]
    for name in amb_tracks:
        p = ROOT / f"Assets/Audio/Ambience/{name}.ogg"
        check(p.exists() and p.is_file() and p.stat().st_size > 10000, f"Missing or too small ambient loop: {p.relative_to(ROOT)}")

    bus_path = ROOT / "default_bus_layout.tres"
    bus_ok = bus_path.exists() and bus_path.is_file() and bus_path.stat().st_size > 0
    check(bus_ok, "Missing default_bus_layout.tres")
    if bus_ok:
        btxt = bus_path.read_text(encoding="utf-8")
        for needle in ['"BGM"', '"Ambience"', '"SFX"', "AudioEffectLowPassFilter"]:
            check(needle in btxt, f"default_bus_layout.tres must contain {needle}")

    pg_txt = (ROOT / "project.godot").read_text(encoding="utf-8")
    check('buses/default_bus_layout="res://default_bus_layout.tres"' in pg_txt, "project.godot must reference default_bus_layout.tres")


def main() -> int:
    print("=== Validasi Data & Struktur Proyek: Jejak Sang Ratu ===")
    validate_missions()
    validate_references()
    validate_opening_cutscene()
    validate_dialogues()
    validate_archives()
    validate_level1_challenges()
    validate_level2_challenges()
    validate_level3_challenges()
    validate_res_paths()
    validate_required_png_assets()
    validate_v2_polish_resources()
    validate_no_ai_punctuation()
    validate_font_glyph_coverage()
    validate_v11_audio_resources()

    print(f"Total checks passed: {checks_passed}")
    if errors:
        print(f"FAILED with {len(errors)} error(s):")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("ALL DATA, SCHEMA, HISTORICAL TAGS & RESOURCE PATHS VALID (0 errors).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
