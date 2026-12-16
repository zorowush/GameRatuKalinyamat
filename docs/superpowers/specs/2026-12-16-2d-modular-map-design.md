# Spesifikasi Desain: Map 2D Modular Hybrid (Opsi 1 - Jalur 1A)

**Tanggal:** 16 Desember 2026  
**Proyek:** Jejak Sang Ratu: Kejayaan Jepara (Godot Engine 4.7.2, GL Compatibility)  
**Urutan Kerja Proyek Besar (3 Proyek Terpisah):**
1. **Tahap 1 (Dokumen ini):** Perbaikan Arsitektur Map ke **2D Modular Hybrid (Opsi 1 - Jalur 1A)** agar seluruh kolisi, pathfinding, dan kedalaman bangunan/pohon akurat tanpa bug.
2. **Tahap 2 (Rencana terpisah setelah Tahap 1 selesai):** Export ulang Build Final (`builds/windows/` dan `builds/web/`) serta pembaruan dokumen di `docs/`.
3. **Tahap 3 (Rencana terpisah setelah Tahap 2 selesai):** Produksi **Video Trailer Demonstrasi MP4 (`1280x720`, 30 FPS)** sesuai ketentuan PjBL.

---

## 1. Tujuan & Masalah yang Diselesaikan (Intent & Why)

Saat pengujian gameplay di **Level 1 (`2048x1638`)**, **Level 2 (`2048x1638`)**, dan **Level 3 (`2100x1568`)**, arsitektur map saat ini menyatukan seluruh lantai, bangunan, pohon, air, dan dermaga dalam satu gambar statis `ArenaBackground`, lalu menempelkan batas secara terpisah. Hal ini menimbulkan empat masalah utama:
1. **Ketidaksinkronan WASD vs Klik-untuk-Jalan:** Kotak kolisi `MapCollisions` (`RectangleShape2D`) dipasang manual terpisah dari grid pathfinding `AStarGrid2D` (`NAV_CELL_SIZE = 24.0`), dan tiap kotak diperluas `obs.grow(12.0)` di `BaseLevelArena._build_navigation_grid()`. Akibatnya lorong yang bisa dilewati dengan `WASD` bisa buntu bagi klik mouse, atau kolisi meleset beberapa piksel dari gambar bangunan/air.
2. **Radius Tubuh Pemain Terlalu Lebar untuk Sel 24 px:** `Player.tscn` memakai `CircleShape2D` radius `12.5` (diameter `25 px` > sel grid `24 px`), sehingga pemain mudah tersangkut di sudut tembok atau celah selebar 1 sel.
3. **Kedalaman Bangunan Tidak Alami (`ForegroundCanopy` Datar):** `fg_level1_keraton.png`, `fg_level2_pelabuhan.png`, dan `fg_level3_malaka.png` dirender sebagai 1 `Sprite2D` tunggal pada `z_index = 12`. Akibatnya:
   - Atap selalu berada di depan pemain walaupun pemain berdiri **di depan** bangunan/teras,
   - Saat pemain menyentuh 1 piksel kanopi di sisi mana pun, seluruh bangunan dan pohon di satu map ikut memudar bersamaan (`target_alpha = 0.75`).
4. **Deteksi Permukaan Kayu/Batu Terpisah:** Zona lantai kayu (`wood_zones`) untuk SFX langkah kaki dan warna debu masih didefinisikan manual dengan `Rect2` terpisah di kode controller level.

**Tujuan utama:** Menjadikan **`TileMapLayer` (`MapGridLayer`) 24x24 px** sebagai **satu sumber kebenaran tunggal** bagi fisika tabrakan, grid pathfinding `AStarGrid2D`, dan metadata permukaan lantai, serta memecah atap bangunan, gerbang, gardu, kapal/tiang, dan kanopi pohon menjadi **node `Polygon2D` Y-Sort individual (`MapProps`)** sehingga map benar-benar terasa punya kedalaman ruang dan bebas bug navigasi.

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- Mengganti `MapCollisions` manual dan `ForegroundCanopy` datar di Level 1, 2, dan 3 dengan arsitektur **Hybrid 2D Modular (Jalur 1A)**:
  - Alas lantai tetap memakai peta pixel-art HD-2D yang sudah ada (`ArenaBackground` di `z_index = -10`) agar kekayaan visual dan tata letak spot histori tetap terjaga.
  - Kolisi, batas air/tembok, serta jalur A* dikendalikan 100% oleh node **`MapGridLayer` (`TileMapLayer`, ukuran sel `24x24 px`)** memakai **1 `TileSet` bersama (`res://Resources/Tilesets/map_collision_tileset.tres`)**.
  - Struktur tinggi (atap pendopo/dalem/gudang/benteng/rumah, kanopi pohon palem/rindang, tiang/gerbang/gapura) dipisah menjadi anak-anak di dalam container **`MapProps`** per level berbentuk **`Polygon2D` bertekstur `map_level*.png`** yang menelusuri siluet atap/kanopi langsung (agar atap runcing, tajuk palem, dan derek kapal tidak meninggalkan blok lantai/air buram yang menutupi pemain atau riak air), lalu dipindahkan oleh `BaseLevelArena` ke dalam **`WorldEntities` (`y_sort_enabled = true`)** saat runtime.
- Menurunkan radius `CollisionShape2D` pemain di `Scenes/Characters/Player.tscn` dari `12.5` menjadi **`10.0`** (diameter `20 px` < sel `24 px`), dan memastikan seluruh jalur jalan antar-spot memiliki lebar minimal **2 sel (`48 px`)**.
- Memberikan transparansi **per objek (`MapProps`)** ketika tubuh pemain bersembunyi tepat di belakang objek tersebut (`player.global_position.y < prop.global_position.y` dan titik tubuh pemain masuk ke poligon/area visual objek).
- Menghapus `fg_level*.png`, `_setup_foreground_canopy()`, dan `MapCollisions` lama setelah migrasi selesai, sekaligus memperbarui `Tests/validate_data.py` agar daftar aset wajib dan validasi glif `.tres` sinkron.
- Memverifikasi lewat suite uji otomatis Godot (`run_godot_tests.gd` bagian `[12/14]`) bahwa dari `PlayerStart` pemain dapat menjangkau **seluruh `InteractableSpot` dan seluruh titik patroli `AmbientNPC`** di Level 1, 2, dan 3 via `compute_walk_path()`, serta memverifikasi visual via tangkapan layar OpenGL3 (`1280x720`).

### Non-Goals
- **Tidak membuat tileset seni dari nol (Jalur 1B):** Seluruh aset visual bangunan dan lantai tetap bersumber dari `map_level1_keraton.png`, `map_level2_pelabuhan.png`, dan `map_level3_malaka.png` tanpa menggambar ulang seluruh ubin/bangunan.
- **Tidak bermigrasi ke 3D / `Node3D` / `GridMap` (Opsi 2).**
- **Tidak mengubah naskah dialog, soal kuis, data arsip JSON, maupun posisi koordinat dasar misi** (kecuali penyesuaian mikro maksimal 1 sel jika ada spot yang sebelumnya nyaris menempel kolisi agar berada aman di sel jalan kaki).
- **Tidak mengekspor build atau merekam video trailer pada tahap ini** (keduanya dikerjakan di Tahap 2 & 3).

### Anti-Goals (Hal yang Membuat Desain Dianggap Gagal)
- Grid kolisi (`MapGridLayer`) dan grid pathfinding (`AStarGrid2D`) masih memiliki perbedaan bentuk/margin sehingga WASD lolos tetapi klik-untuk-jalan macet (atau sebaliknya).
- Terlihat sambungan sub-piksel (*seam*), bergeser 1-2 px, atau perbedaan ketajaman shader antara `ArenaBackground` dan potongan `MapProps`.
- Ada `InteractableSpot`, NPC, atau titik patroli `AmbientNPC` yang terkurung di dalam sel solid atau tak terjangkau oleh `AStarGrid2D`.
- Label `InteractableSpot` (`LabelOverlay`) tertutup oleh atap bangunan `MapProps`.

---

## 3. Batasan Teknis (Constraints)
- **Engine & Renderer:** Godot Engine **4.7.2** dengan renderer `gl_compatibility` (kompatibel Windows Desktop, Web HTML5, dan kontrol sentuh HP).
- **Ukuran Peta & Skala Asli:**
  - **Level 1:** `map_level1_keraton.png` (`1024x819 px`), `ArenaBackground.scale = Vector2(2, 2)`, dunia **`2048x1638 px`** -> grid `86 x 69` sel (`24x24 px`).
  - **Level 2:** `map_level2_pelabuhan.png` (`1024x819 px`), `ArenaBackground.scale = Vector2(2, 2)`, dunia **`2048x1638 px`** -> grid `86 x 69` sel (`24x24 px`).
  - **Level 3:** `map_level3_malaka.png` (`1200x896 px`), `ArenaBackground.scale = Vector2(1.75, 1.75)`, dunia **`2100x1568 px`** -> grid `88 x 66` sel (`24x24 px`).
- **GDScript Strict Typing (Godot 4.7.2):** Dilarang menggunakan `:=` langsung pada nilai kembalian `Variant` (seperti `.get()`, `.call()`, `get_custom_data()`). Gunakan tipe eksplisit (`var val: bool = bool(...)`).
- **Dapat Disunting di Editor 2D Godot:** `MapGridLayer` dan `MapProps` tersimpan langsung di `Level1.tscn`, `Level2.tscn`, dan `Level3.tscn` agar desainer tim bisa mengecat ulang sel grid atau menggeser prop langsung di Editor Godot tanpa menyentuh kode.
- **Kebersihan Glif:** Nol em-dash (`U+2014`) dan nol simbol kotak wajik (`U+25C6`) pada seluruh kode, scene, dan dokumentasi.

---

## 4. Pendekatan yang Dipertimbangkan (Approaches)

| Pendekatan | Cara Kerja Singkat | Kelebihan | Kekurangan & Trade-off | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Opsi 1 - Jalur 1A (Hybrid 2D Modular)** | Peta pixel-art sekarang menjadi `ArenaBackground`; kolisi & A* memakai **1 `TileMapLayer` 24x24 px** terpadu; bangunan/pohon dipotong memakai `Polygon2D` bersiluet rapi ke dalam `MapProps` Y-Sort + transparan per objek. | Menghapus sumber utama bug kolisi & Y-Sort datar, hemat waktu produksi aset (reuses 100% map HD-2D tanpa blok lantai nyasar di sudut atap), sangat ringan untuk Web/HP, bisa diedit langsung lewat TileMap & Polygon2D Editor Godot. | Tata letak lantai dasar tetap mengikuti gambar `map_level*.png` (jika ingin menggeser tembok besar di luar grid kolisi, gambar alas ikut menyesuaikan). | **DIPILIH** |
| **Opsi 1 - Jalur 1B (Pure TileMap dari Nol)** | Membuat lembaran tileset visual baru (ubin, tembok, air, atap, pohon) lalu menyusun ulang 3 level tile-per-tile dari awal. | Fleksibilitas tata letak mutlak 100%. | Membutuhkan ratusan potongan ubin & pembuatan ulang estetika 3 map penuh; berisiko tinggi menunda jadwal PjBL 27 Desember 2026. | Ditolak |
| **Opsi 2 - 2.5D HD-2D (`Node3D`)** | Mengubah seluruh arena menjadi dunia 3D dengan model bangunan `.glb` / `GridMap`, `Camera3D`, dan `Sprite3D` karakter. | Kedalaman kamera & bayangan 3D paling nyata. | Membutuhkan aset 3D, migrasi penuh `BaseLevelArena` + input klik 3D raycast, dan build Web HTML5 lebih berat. | Ditolak (disepakati setelah diskusi brainstorming) |

---

## 5. Detail Desain & Arsitektur Teknis

### 5.1 Hirarki Node Tiap Scene Level (`Level1.tscn`, `Level2.tscn`, `Level3.tscn`) & Tumpukan Rendering
Di `.tscn`, struktur tiap scene level distandarkan menjadi:
```text
LevelX (Node2D, script: LevelXController.gd)
├── ArenaBackground (Sprite2D, z_index = -10, scale = (2,2) / (1.75,1.75), texture_filter = 2, shader pixel_crisp)
├── MapGridLayer (TileMapLayer, tile_set = res://Resources/Tilesets/map_collision_tileset.tres, modulate = Color(1, 1, 1, 0.35), z_index = -5)
├── MapProps (Node2D)                   <-- Di Editor terlihat langsung di sini; saat runtime dipindah ke WorldEntities
│   ├── PendopoTengah (Polygon2D, texture=map_level*.png, scale=(sx,sy), posisi di pangkal tengah, UV=koordinat piksel peta)
│   ├── DalemAgeng (Polygon2D, ...)
│   ├── PalmSouthWest (Polygon2D, ...)
│   └── ... (minimal 8 struktur/pohon Y-Sort per level)
├── PlayerStart (Node2D)
└── Spots (Node2D)
```

Saat `BaseLevelArena.init_arena()` berjalan, tumpukan rendering runtime tersusun sebagai berikut (mencerminkan lapisan independen `MapLivingFX` yang memakai `z_as_relative = false`):
```text
[Tinggi Z]  AtmosphereFXLayer (z_index = 13, rel=F)    : Sinar matahari hangat & awan tipis
            TorchFXLayer (z_index = 9, rel=F)          : Pendar cahaya lembut obor/lentera
            AmbientMotes (z_index = 8)                 : Partikel debu udara ambient
            LabelOverlay per spot (z_index = 6, rel=F) : Papan nama NPC/Arsip/Tantangan (selalu di atas atap & satwa)
            WildlifeLowFXLayer (z_index = 5, rel=F)    : Kupu-kupu/kelopak bunga/camar (di bawah LabelOverlay)
            BannerFXLayer (z_index = 4, rel=F)         : Umbul-umbul bendera benteng/pelabuhan
            WorldEntities (y_sort_enabled = true, z=0) :
              ├── Player (CircleShape2D radius 10.0)   : Tersortir otomatis berdasar Y kaki
              ├── InteractableSpots                   : Tersortir otomatis berdasar Y alas ikon
              ├── AmbientNPCs                         : Tersortir otomatis berdasar Y kaki
              └── MapProps (dipindah ke WorldEntities): Tersortir berdasar Y pangkal bangunan/pohon
            WaterFXLayer (z_index = -5, rel=F)         : Kilau riak air kolam & laut (tidak tertutup sudut prop)
            MapGridLayer (modulate.a = 0.0, visible=T) : Fisika 24x24 aktif, tidak terlihat saat bermain
[Dasar Z]   ArenaBackground (z_index = -10)            : Alas lantai, jalan batu, kolam, air laut
```
*(Keputusan teknis peninjauan: lapisan `WildlifeLowFXLayer` di `MapLivingFX.gd` diturunkan dari `z = 8` menjadi `z = 5` agar kupu-kupu/camar tidak menutupi papan nama `LabelOverlay` pada `z = 6`, sedangkan `WaterFXLayer` tetap di `z = -5` dan `TorchFXLayer` di `z = 9` sebagai efek pendar cahaya atas.)*

### 5.2 Spesifikasi `TileSet` & `MapGridLayer` (`24x24 px`)
- **Tekstur Sumber Grid (`res://Assets/UI/map_grid_tiles.png`):** Berukuran `96x24 px` (4 sel berdampingan `24x24 px`) dengan warna semi-transparan dan tepi tipis agar desainer mudah membedakan tipe sel di Godot 2D Editor:
  - Sel `(0, 0)` **Merah** (`solid`): Memblokir fisik pemain (**`physics_layer_0` kotak penuh `24x24 px`**) dan memblokir A* (`nav_solid = true`, `surface = "solid"`). Dipakai untuk tembok keliling, bangunan tinggi, pagar taman, pilar, kapal sandar, dan tebing.
  - Sel `(1, 0)` **Biru** (`water`): Memblokir fisik pemain (**`physics_layer_0` kotak penuh `24x24 px`**) dan memblokir A* (`nav_solid = true`, `surface = "water"`). Dipakai untuk kolam teratai dan area laut di tepi pelabuhan/dermaga.
  - Sel `(2, 0)` **Kuning Kayu / Amber** (`wood`): **Tanpa polygon fisika (dapat dilalui)**, `nav_solid = false`, `surface = "wood"`. Dipakai untuk papan dermaga kayu di Level 2 & Level 3 sehingga SFX langkah kayu dan warna debu kayu aktif otomatis per ubin.
  - Sel `(3, 0)` **Hijau Pucat** (`stairs` / jalur khusus): **Tanpa polygon fisika (dapat dilalui)**, `nav_solid = false`, `surface = "stone"`. Opsional sebagai penanda visual tangga/ambang pintu yang aman dilalui.
  - Sel kosong (tidak dicat) di dalam `walk_bounds` = jalur lantai batu/tanah biasa yang dapat dilalui (`nav_solid = false`, `surface = "stone"`).
- **Resource `TileSet` (`res://Resources/Tilesets/map_collision_tileset.tres`):**
  - `tile_size = Vector2i(24, 24)`.
  - `physics_layer_0`: `collision_layer = 1`, `collision_mask = 0`.
  - Custom data layers:
    - Layer 0: `nav_solid` (`TYPE_BOOL`)
    - Layer 1: `surface` (`TYPE_STRING`)
- **Visibilitas Editor vs Runtime:**
  - Di file `.tscn`, `MapGridLayer.modulate = Color(1, 1, 1, 0.35)` dan `visible = true` sehingga saat scene dibuka di Godot Editor langsung terlihat hamparan petak merah/biru/kuning.
  - Di `BaseLevelArena._ready()` / `init_arena()`, kode mengatur `grid_layer.modulate.a = 0.0` (tetap menjaga `visible = true` agar `PhysicsServer2D` tetap mengaktifkan kolisi `TileMapLayer` pada Godot 4.7.2).

### 5.3 Sinkronisasi Kolisi, `AStarGrid2D`, & Kontrol Pemain
- **Penghapusan `grow(12.0)`:** Dalam `BaseLevelArena._build_navigation_grid()`:
  - Jika node `MapGridLayer` (`TileMapLayer`) ditemukan: iterasi setiap sel `(gx, gy)` pada rentang grid dunia (`0..cols-1`, `0..rows-1`). Sel dianggap `blocked` **hanya jika**:
    1. Pusat sel berada di luar `arena_bounds`, ATAU
    2. Sel di `MapGridLayer` ada (`get_cell_source_id(cell) != -1`) dan custom data `nav_solid == true`.
  - Tidak ada pemekaran margin tambahan (`grow(12.0)` dihapus total untuk jalur `MapGridLayer`).
  - **Fallback kompatibilitas:** jika suatu scene uji masih menggunakan node lama `MapCollisions` tanpa `MapGridLayer`, jalur pembacaan `MapCollisions` lama tetap tersedia sebagai fallback.
- **Ukuran Fisik Pemain:** `Player.tscn` `CircleShape2D.radius` diperkecil dari `12.5` ke `10.0` (berlaku juga di fallback `_build_visual()` pada `PlayerController.gd`).
- **Sinkronisasi Suara Permukaan:** `BaseLevelArena` menyediakan method `is_wood_surface_at(world_pos: Vector2) -> bool` yang memeriksa custom data `surface == "wood"` pada sel `MapGridLayer` (serta fallback `wood_zones` jika `MapGridLayer` belum ada). `PlayerController` memakai `surface_provider: Callable` (selain `wood_zones` bawaan) agar papan dermaga berbunyi langkah kayu dan memicu debu kayu tanpa duplikasi `Rect2`.

### 5.4 Sistem `MapProps` Siluet `Polygon2D` Y-Sort & Transparansi Per Objek
*(Keputusan teknis peninjauan: karena `map_level1..3.png` bersifat 100% buram/opaque tanpa alpha transparan, seluruh struktur tidak beraturan seperti atap joglo/tajug, mahkota pohon palem, dan derek galangan dipotong memakai `Polygon2D` alih-alih kotak `Sprite2D` agar sudut kosongnya tidak menumpuk lantai buram di atas pemain, `AmbientNPC`, maupun kilau air `WaterFXLayer`.)*
- **Konstruksi Prop `Polygon2D` Bebas Pergeseran Piksel:**
  - Setiap prop di `MapProps` bertipe `Polygon2D`, memakai `texture` peta level yang sama dengan `ArenaBackground`, `texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR`, `material = pixel_crisp.gdshader`, dan `scale = Vector2(sx, sy)`.
  - Jika sebuah bangunan/pohon memiliki titik dasar Y-Sort di koordinat piksel asli `(pivot_src_x, sort_src_y)` dan poligon siluet piksel asli `[(px_i, py_i), ...]`:
    - `prop.position = Vector2(float(pivot_src_x) * sx, float(sort_src_y) * sy)` (membuat Y-Sort node dan titik gizmo editor berada tepat di alas bangunan/batang pohon).
    - `prop.polygon = PackedVector2Array` berisi `(float(px_i - pivot_src_x), float(py_i - sort_src_y))`.
    - `prop.uv = PackedVector2Array` berisi koordinat piksel sumber utuh `(float(px_i), float(py_i))` (Godot otomatis menormalkan UV poligon terhadap ukuran tekstur sehingga selaras 1:1 dengan `ArenaBackground`).
  - **Alasan matematis:** Untuk setiap titik poligon lokal `(px_i - pivot_src_x, py_i - sort_src_y)`, posisi dunianya adalah `(pivot_src_x * sx + (px_i - pivot_src_x) * sx, sort_src_y * sy + (py_i - sort_src_y) * sy) = (px_i * sx, py_i * sy)`, menempel sempurna piksel-demi-piksel di atas `ArenaBackground`.
- **Pemindahan Runtime ke `WorldEntities`:**
  - Saat `BaseLevelArena.init_arena()` membuat `_world_entities` (`y_sort_enabled = true`, `z_index = 0`), seluruh anak `MapProps` dipindahkan (`reparent(_world_entities, true)`) ke dalam `_world_entities`, `z_index` diset `0`, dan disimpan metadata per prop di `_y_sort_props`:
    - `"node": CanvasItem` (`Polygon2D` atau `Sprite2D`)
    - `"sort_y": float` (`prop.global_position.y`)
    - `"world_polygon": PackedVector2Array` (konversi vertex poligon ke koordinat dunia untuk uji siluet akurat; atau fallback `world_rect` jika node berupa `Sprite2D`)
- **Transparansi Per Objek (`_process`):**
  - Pada setiap frame `_process(delta)`: ambil 4 titik sampling torso pemain (`p_feet + Vector2(0, -14)`, `p_feet + Vector2(0, -34)`, `p_feet + Vector2(-10, -24)`, dan `p_feet + Vector2(10, -24)`).
  - Untuk setiap entri prop di `_y_sort_props`:
    - Kondisi tertutup = `player.global_position.y < float(entry["sort_y"])` **dan** minimal satu titik torso berada di dalam `world_polygon` via `Geometry2D.is_point_in_polygon(pt, world_poly)`.
    - `var target_alpha: float = 0.62 if behind_this_prop else 1.0`
    - `prop.modulate.a = lerpf(prop.modulate.a, target_alpha, minf(1.0, delta * 12.0))`
  - Hasilnya: **hanya bangunan atau pohon yang siluet aslinya benar-benar menutupi pemain yang memudar**, sedangkan seluruh bangunan lain, `AmbientNPC`, dan riak air di sekitarnya tetap normal.

### 5.5 Pembersihan Aset, Scene & Validator Lama
- Menghapus `_setup_foreground_canopy()`, `_foreground_canopy`, `_foreground_canopy_image`, serta pemuatan `fg_level1_keraton.png`, `fg_level2_pelabuhan.png`, dan `fg_level3_malaka.png` dari `BaseLevelArena.gd`.
- Menghapus node `MapCollisions` dari `Level1.tscn`, `Level2.tscn`, dan `Level3.tscn` setelah seluruh kolisinya dipetakan ke `MapGridLayer`.
- Menghapus `fg_level1_keraton.png`, `fg_level2_pelabuhan.png`, `fg_level3_malaka.png` (serta file `.import`-nya) dari `Assets/Environments/` agar ukuran build Web & Desktop tidak terbebani file tak terpakai.
- Memperbarui `Tests/validate_data.py` agar mengganti daftar wajib `fg_level*.png` dengan `Assets/UI/map_grid_tiles.png`, memverifikasi keberadaan `Resources/Tilesets/map_collision_tileset.tres`, dan menambahkan file `*.tres` ke pengecekan larangan em-dash & simbol template.
- Menghapus array `add_wood_dock_zone` manual di controller Level 2 dan Level 3 jika seluruh papan dermaga kayu telah ditandai langsung lewat sel `wood` di `MapGridLayer`.

### 5.6 Keputusan Arsitektur vs Bagian yang Diserahkan ke Implementor (Builder)

| Sudah Diputuskan oleh Spesifikasi Ini | Diserahkan ke Implementor (Builder) saat Tahap Rencana & Eksekusi |
| :--- | :--- |
| Arsitektur Hybrid 2D Modular (`MapGridLayer` 24x24 + `MapProps` siluet `Polygon2D` Y-Sort) | Pemetaan sel per sel `MapGridLayer` di Level 1, 2, dan 3 agar pas dengan tembok, air, bangunan, dan dermaga pada gambar `map_level*.png` |
| Struktur `TileSet` 4 tipe sel (`solid`, `water`, `wood`, `stairs`) + custom data (`nav_solid`, `surface`) | Poligon siluet akurat (`polygon` & `uv`) serta titik `sort_src_y` untuk setiap bangunan, gerbang, derek, dan pohon di Level 1, 2, dan 3 |
| Radius pemain `10.0` di `Player.tscn` & fallback `PlayerController.gd` | Skrip generator/konversi headless sementara untuk membangun `map_grid_tiles.png`, `map_collision_tileset.tres`, dan mengisi `tile_map_data` pada `.tscn` secara presisi |
| Uji siluet `Polygon2D` + fade per prop `0.62` + `WildlifeLowFXLayer` di `z = 5` (di bawah `LabelOverlay = 6`) | Penyelarasan mikro koordinat `Spots` / waypoint `AmbientNPC` (maksimal +-1 sel) bila ada yang terlalu mepet ke sel `solid`/`water` |
| Menghapus `fg_level*.png` dan memperbarui `validate_data.py` + `[12/14]` `run_godot_tests.gd` + verifikasi OpenGL3 | Penyesuaian warna/kontras pratinjau grid editor pada `map_grid_tiles.png` agar nyaman dilihat di Godot 2D Editor |

---

## 6. Kriteria Pengujian & Verifikasi Penerimaan
Implementasi Tahap 1 dinyatakan selesai apabila seluruh kriteria berikut lulus **setelah suntingan terakhir**:
1. **Validasi Data (`Tests/validate_data.py`):** **0 errors** dan **0** path `res://` yang hilang.
2. **Kebersihan Glif:** **0** em-dash (`U+2014`) dan **0** simbol kotak wajik (`U+25C6`) pada seluruh `.gd`, `.tscn`, `.tres`, `.json`, dan dokumen.
3. **Suite Uji Headless Godot (`Tests/TestRunner.tscn`):**
   - `0 FAILED`, `0` kebocoran `ObjectDB`.
   - Test `[12/14]` di `Tests/run_godot_tests.gd` diperbarui untuk memverifikasi pada **ketiga level** (`Level1.tscn`, `Level2.tscn`, `Level3.tscn`):
     - Node `MapGridLayer` (`TileMapLayer`) aktif, `visible == true`, `modulate.a == 0.0` saat runtime.
     - `Player` memakai `CircleShape2D` radius `<= 10.5`.
     - Terdapat `>= 8` prop Y-Sort (`MapProps`, bertipe `Polygon2D`) di dalam `WorldEntities` (`y_sort_enabled == true`), dan uji posisi Y-Sort + per-prop `modulate.a` bekerja saat pemain masuk ke balik siluet prop (hanya prop yang menutupi pemain memudar, prop lain tetap `1.0`).
     - **A* Reachability Audit:** `compute_walk_path(player.global_position, target)` menghasilkan jalur bebas blokir menuju **setiap `InteractableSpot`** dan **setiap waypoint `AmbientNPC`** di Level 1, Level 2, dan Level 3.
4. **Verifikasi Visual OpenGL3 (`1280x720`):**
   - Menangkap dan memeriksa visual lewat `read_file` untuk memastikan: pemain bisa berjalan di depan teras/pintu (terlihat di depan prop), berjalan di belakang atap/pohon (tertutup natural & hanya prop tersebut yang memudar `~0.62`), `LabelOverlay` tetap terbaca di atas atap, dan tidak ada *seam* atau kolisi meleset di Level 1, 2, dan 3.
