# Map 2D Modular Hybrid (Opsi 1 - Jalur 1A) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Migrate all 3 levels of Jejak Sang Ratu from manual `MapCollisions` + flat `ForegroundCanopy` to a single-source `TileMapLayer` (`MapGridLayer` `24x24 px`) and per-prop `Polygon2D` Y-Sort occlusion (`MapProps`) with zero navigation or depth bugs.

**Architecture:** Retain `ArenaBackground` (`z_index = -10`) for rich HD-2D ground/water visuals, paint all physical collision, A* navigability, and wood/stone surface metadata once into `MapGridLayer` (`24x24 px`), reduce player radius to `10.0 px`, and move per-building/per-tree `Polygon2D` cutouts from `MapProps` into `WorldEntities` (`y_sort_enabled = true`) with per-prop polygon occlusion fading (`0.62` alpha).

**Tech Stack:** Godot Engine **4.7.2** (`gl_compatibility`), GDScript (strict static typing), `TileMapLayer` / `TileSet`, `AStarGrid2D`, `Polygon2D`, Python 3 validator.

**Spec:** [2026-12-16-2d-modular-map-design.md](file:///D:/Game%20Godot/GameRatuKalinyamat/docs/superpowers/specs/2026-12-16-2d-modular-map-design.md)

## Global Constraints

- Godot Engine **4.7.2** `gl_compatibility`, strict GDScript typing (NEVER `:=` on untyped `Variant` returns such as `.get()`, `.call()`, `get_custom_data()`).
- Zero em-dashes (`U+2014`) and zero `U+25C6` diamond symbols in all `.gd`, `.tscn`, `.tres`, `.json`, and `.md` files.
- Map dimensions and scales: Level 1 `1024x819` x `2.0` (`2048x1638`), Level 2 `1024x819` x `2.0` (`2048x1638`), Level 3 `1200x896` x `1.75` (`2100x1568`).
- All runtime grid cells (`MapGridLayer` + `AStarGrid2D`) share exact `24x24 px` cell size with zero artificial `grow(12.0)` discrepancy.
- No `_tmp_*` temporary scripts/scenes/saves remain in the repository prior to final commit.

## Review Focus

- Sub-pixel seam or UV drift between `Polygon2D` props in `MapProps` and `ArenaBackground` underneath (pinned by OpenGL3 visual checks and exact pixel-space vertex/UV equality).
- Trapped `InteractableSpot` or `AmbientNPC` patrol waypoints inside painted `solid` or `water` tiles (pinned by exhaustive BFS/A* reachability tests on all 3 levels).
- Disabled `TileMapLayer` physics if hidden via `visible = false` instead of `modulate.a = 0.0` (pinned by `visible == true` and `modulate.a == 0.0` runtime assertions).
- Premature rectangular AABB fading or whole-map fading when walking near peaked roofs/palms (pinned by `Geometry2D.is_point_in_polygon` test showing occluded prop `< 0.90` alpha while adjacent props stay `>= 0.99`).
- Narrow stair or pier bottlenecks snagging player collision (pinned by `CircleShape2D.radius <= 10.5` assertion and `>= 2` tile wide walkable stairs/piers).

---

### Task 1: Core Player, LivingFX & Arena Engine Support

**Files:**
- Modify: `Scenes/Characters/Player.tscn`
- Modify: `Scripts/Player/PlayerController.gd`
- Modify: `Scripts/Systems/MapLivingFX.gd`
- Modify: `Scripts/Systems/BaseLevelArena.gd`

**Interfaces:**
- Produces on `PlayerController.gd`: `var surface_provider: Callable`, `CircleShape2D` radius `10.0`.
- Produces on `MapLivingFX.gd`: `WildlifeLowFXLayer` at `z_index = 5` (below `LabelOverlay` `6`).
- Produces on `BaseLevelArena.gd`: `is_wood_surface_at(world_pos: Vector2) -> bool`, `_setup_map_grid_layer() -> void`, `_setup_y_sort_props() -> void`, `_update_y_sort_prop_fades(delta: float) -> void`, `_map_grid_layer: TileMapLayer`, `_y_sort_props: Array[Dictionary]`.

- [ ] **Step 1: Update `Player.tscn` and `PlayerController.gd`**
  - Set `CircleShape2D_1` `radius = 10.0` in `Scenes/Characters/Player.tscn` and fallback `_build_visual()` in `PlayerController.gd`.
  - Add `var surface_provider: Callable = Callable()`, clear in `_exit_tree()`, and query `surface_provider.call(global_position)` inside `_is_on_wood()` before `wood_zones` fallback.
- [ ] **Step 2: Adjust `WildlifeLowFXLayer` z-index in `MapLivingFX.gd`**
  - Lower `WildlifeLowFXLayer` from `8` to `5` in `_ensure_layers()`.
- [ ] **Step 3: Implement `MapGridLayer` & `MapProps` Y-Sort fade in `BaseLevelArena.gd`**
  - Remove legacy `_foreground_canopy`, `_foreground_canopy_image`, and `_setup_foreground_canopy()`.
  - Implement `_setup_map_grid_layer()` (`modulate.a = 0.0`, `visible = true`), `is_wood_surface_at(world_pos)`, `MapGridLayer`-backed `_build_navigation_grid()` (no `grow(12.0)`), `_setup_y_sort_props()` (`reparent` into `_world_entities`, `pixel_crisp` material, `world_polygon` & `world_aabb`), and `_update_y_sort_prop_fades(delta)` (`4` torso sample points + `Geometry2D.is_point_in_polygon`, lerp `0.62` vs `1.0`).
- [ ] **Step 4: Run headless import & tests to confirm syntax and backward compatibility**
  - Run: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` and check no parse errors.

---

### Task 2: Build Shared `TileSet` & Migrate Level 1-3 Scenes

**Files:**
- Create: `Assets/UI/map_grid_tiles.png`
- Create: `Resources/Tilesets/map_collision_tileset.tres`
- Modify: `Scenes/Levels/Level1/Level1.tscn`, `Scenes/Levels/Level2/Level2.tscn`, `Scenes/Levels/Level3/Level3.tscn`
- Modify: `Scripts/Missions/Level2Controller.gd`, `Scripts/Missions/Level3Controller.gd`

**Interfaces:**
- Consumes: `BaseLevelArena.gd` `MapGridLayer` (`TileMapLayer`) + `MapProps` (`Polygon2D` children) expectations.
- Produces: `res://Assets/UI/map_grid_tiles.png` (`96x24`), `res://Resources/Tilesets/map_collision_tileset.tres` (`nav_solid: bool`, `surface: String`), migrated `.tscn` files without `MapCollisions`.

- [ ] **Step 1: Generate `map_grid_tiles.png` (`96x24`) & import**
  - Create 4 translucent `24x24` tiles: `(0,0)` red `solid`, `(1,0)` blue `water`, `(2,0)` amber `wood`, `(3,0)` green `stairs`, then run Godot `--import`.
- [ ] **Step 2: Build `map_collision_tileset.tres` & migrate `Level1-3.tscn` via temporary script**
  - Convert walls, buildings, ponds, oceans, and wooden piers into `24x24` `MapGridLayer` tiles (`modulate = Color(1, 1, 1, 0.35)` in editor).
  - Ensure `PlayerStart`, all `Spots`, and all `AmbientNPC` waypoints sit on walkable cells with `>= 2` tile corridors and pass inline BFS reachability.
  - Remove `MapCollisions` and create `MapProps` containing `10-12` aligned `Polygon2D` building/tree silhouettes per level.
- [ ] **Step 3: Clean redundant `add_wood_dock_zone` calls in `Level2Controller.gd` and `Level3Controller.gd`**

---

### Task 3: Clean Up Legacy Canopy Assets & Upgrade Validators/Tests

**Files:**
- Delete: `Assets/Environments/fg_level1_keraton.png` (+ `.import`), `fg_level2_pelabuhan.png` (+ `.import`), `fg_level3_malaka.png` (+ `.import`)
- Modify: `Tests/validate_data.py`
- Modify: `Tests/run_godot_tests.gd`

**Interfaces:**
- Consumes: migrated `Level1-3.tscn`, `map_grid_tiles.png`, `map_collision_tileset.tres`, `BaseLevelArena.gd` `_y_sort_props` & `is_wood_surface_at`.

- [ ] **Step 1: Remove unused `fg_level*.png` files and update `validate_data.py`**
  - Require `Assets/UI/map_grid_tiles.png` and `Resources/Tilesets/map_collision_tileset.tres` instead of `fg_level*.png`, and scan `*.tres` for forbidden glyphs.
- [ ] **Step 2: Upgrade `[12/14]` in `Tests/run_godot_tests.gd`**
  - Assert `MapGridLayer` (`visible == true`, `modulate.a == 0.0`, `get_used_cells().size() >= 100`), `MapCollisions == null`, `Player` radius `<= 10.5`, `>= 8` `Polygon2D` props in `_y_sort_props`, exhaustive A* reachability to ALL spots & NPC waypoints on all 3 levels, Level 1 per-prop polygon fade isolation (`< 0.90` vs `>= 0.99`), and Level 2/3 wood surface detection.
- [ ] **Step 3: Run full Python validation & Godot headless suite**
  - Run `python Tests/validate_data.py` (`0 errors`) and `TestRunner.tscn` (`0 FAILED`, `0` ObjectDB leaks).

---

### Task 4: OpenGL3 Visual Inspection, Temp Cleanup & Final Push

- [ ] **Step 1: Capture 6 OpenGL3 `1280x720` screenshots across Level 1-3**
  - Verify `MapGridLayer` alignment, Y-Sort in-front/behind `PendopoTengah`, per-prop fade isolation, and zero UV seams via `read_file`. Refine cells/polygons and re-capture if any visual issue appears.
- [ ] **Step 2: Delete temporary generator/capture files and verify final cleanliness**
  - Remove `Tests/_tmp_*` and re-run `validate_data.py`, `--import`, and `TestRunner.tscn` after any last edit.
- [ ] **Step 3: Commit & push to `origin/main` and update `walkthrough.md`**
