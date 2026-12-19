# Draf BAB III (Perancangan & Implementasi - Porsi Programmer) + Lampiran 5 & 7

Dokumen ini disiapkan untuk bagian laporan **Ahmad Zuhri Fahrudin (Game Programmer & Developer)**: **BAB III (3.1, 3.2, 3.5, 3.6, 3.7)**, **Lampiran 5 (Link Repository & Ringkasan Struktur Kode)**, **Lampiran 7 (Bukti Kontribusi)**, serta panduan tanya-jawab teknis pada presentasi UAS.

---

## 3.1 Software dan Tools yang Digunakan
1. **Godot Engine 4.7.2 Stable (GL Compatibility Renderer):** Game engine open-source 2D/3D yang ringan dan mendukung ekspor lintas platform (Windows `.exe` dengan `embed_pck=true` & Web HTML5 single-thread).
2. **GDScript:** Bahasa skrip bawaan Godot dengan static typing untuk arsitektur modular (`32` berkas `.gd` dan `20` scene `.tscn`).
3. **Git & GitHub (`https://github.com/zorowush/GameRatuKalinyamat.git`):** Sistem kontrol versi pada branch `main` untuk pencatatan riwayat commit dari inisiasi Fase 1 hingga pembaruan final v7.
4. **Python 3.10:** Digunakan untuk skrip validasi otomatis `Tests/validate_data.py` yang memeriksa integritas `16` file JSON, label sumber sejarah, distribusi kunci kuis, serta validitas jalur resource `res://`.
5. **Visual Studio Code / Godot Editor 2D:** Editor penulisan kode, penyuntingan visual `.tscn` (`MainMenu`, `SplashScreen`, `Level1-3`), dan penyusunan dokumentasi Markdown.

## 3.2 Spesifikasi Perangkat Pengembangan & Target Pengguna
- **Perangkat Pengembangan:** OS Windows 10/11 (64-bit), CPU multi-core, RAM minimal 8 GB, Godot Engine 4.7.2 Stable (OpenGL Compatibility).
- **Spesifikasi Minimal Pengguna (Windows Desktop):** Windows 10 64-bit, RAM 4 GB, GPU mendukung OpenGL 3.3 / Compatibility, ruang penyimpanan ~150 MB (build rilis final `JejakSangRatu.exe` berukuran `134,29 MiB` / `140.812.016` byte, tunggal dengan `.pck` tertanam).
- **Spesifikasi Minimal Pengguna (Web HTML5):** Browser modern (Chrome, Edge, Firefox) dengan dukungan WebAssembly & WebGL2, koneksi internet standar untuk memuat paket rilis Web (`9` berkas, total `68,18 MiB` / `71.492.816` byte).

## 3.5 Struktur Program & Arsitektur Proyek
Proyek menerapkan pola **Data-Driven & Modular Autoload Architecture** sehingga kode permainan terpisah bersih dari konten sejarah (`Data/*.json`, 16 file) dan aset visual/audio (`Assets/`):

1. **6 Autoload Global (`Scripts/Autoload/`):**
   - `AssetLoader.gd`: Memuat JSON secara aman, menerapkan tema **Hijau Keraton, Emas & Manuskrip Lontar** beserta 4 font SIL OFL (`Cinzel`, `Lora`, `Lora-Italic`, `PlusJakartaSans`), dan memuat aset PNG/JPG/OGG dari `Assets/` dengan fallback terjamin.
   - `GameManager.gd`: Pusat manajemen skor (`+30` misi utama selesai, `+35` Bongkar Muat Rempah 2C, `+10` tantangan/kuis benar, `+5` arsip sejarah, `0` salah), pencegahan penggandaan skor, status unlock Level 1-3, pencatatan 9 arsip, 3 lencana (*Penyelidik Sejarah*, *Ratu Bandar*, *De Kranige Dame*), retensi skor kuis terbaik, serta Save/Load JSON ke `user://save_data.json`.
   - `AudioManager.gd`: Mengelola 6 trek BGM OGG Vorbis 112 kbps (`bgm_menu`, `bgm_level1`, `bgm_cutscene`, `bgm_penobatan`, `bgm_level2`, `bgm_ending`) dengan loop/crossfade, audio bus **BGM** dan **SFX** terpisah, toggle aktif/bisu, pembukaan kunci konteks audio Web, serta SFX pentatonik Jawa (`AudioStreamWAV`).
   - `MissionManager.gd`: Membaca progres misi per level dari `Data/Missions/missions.json`, menyinkronkan langkah tengah-level yang sudah selesai, dan menyiarkan pembaruan objektif ke HUD melalui signal.
   - `DialogueManager.gd`: Overlay dialog bergaya Manuskrip Lontar dengan potret tokoh, pilihan cabang keyboard/klik berkontras fokus tinggi bertinta gelap, tampilan bersih tanpa footer sitasi bawah, serta badge sumber kompak (`FAKTA`, `TRADISI`, `FIKSI GAME`).
   - `SceneManager.gd`: Pengelola transisi antar-scene dengan efek fade halus serta pembatalan dialog senyap saat pindah level.
2. **Sistem Eksplorasi 2D Modular & Dunia Hidup (`Scripts/Player/`, `Scripts/Systems/`):**
   - `PlayerController.gd` (`CharacterBody2D`, mode `MOTION_MODE_FLOATING`, radius kolisi `10.0`): Input ganda desktop (`WASD`/Panah + `Shift` sprint, atau klik lantai arena via pathfinding) dan sentuh (Virtual Analog Pad HP). Kecepatan disetel seimbang (`195 px/s` jalan normal, `275 px/s` sprint) dengan akselerasi & deselerasi halus, penyortiran arah jalan 4 arah (`AnimatedSprite2D`), serta `surface_provider` untuk penyesuaian suara langkah per permukaan.
   - `BaseLevelArena.gd`: Kelas induk Level 1, 2, dan 3 yang mengintegrasikan **Hybrid 2D Modular Map**: peta arena top-down berskala + `TileMapLayer` `MapGridLayer` (`24x24` px menggunakan `Resources/Tilesets/map_collision_tileset.tres`) untuk kolisi tile dan grid navigasi `AStarGrid2D`, kontainer `WorldEntities` ber-Y-Sort berisi `Polygon2D` `MapProps` dengan fade transparan otomatis (`0.48`) saat pemain melintas di belakang bangunan/pohon, antrean *walk-then-interact*, kompas objektif, serta pop-up penyelesaian level.
   - `InteractableSpot.gd`: Titik interaktif serbaguna untuk NPC, Arsip, Meja Tantangan, dan Gerbang Akhir Level (dipicu via `E`, klik ikon, atau tombol `[E] Aksi` HP).
   - `MapLivingFX.gd` & `AmbientNPC.gd`: Efek kehidupan lingkungan (`WildlifeLowFXLayer` `z = 5` seperti kupu-kupu, burung, ombak pelabuhan) serta NPC warga/prajurit patroli agar arena Keraton, Pelabuhan, dan Pesisir Malaka terasa hidup.
3. **UI Navigasi, Peta Laut & Menu Pengaturan (`Scripts/UI/`):**
   - `SplashScreen.gd`, `MainMenu.gd`, `OpeningCutscene.gd` (4 babak ilustrasi penuh `1280x720` dengan efek Ken Burns, crossfade, dan partikel senja), `LevelSelectScreen.gd`, `InstructionsScreen.gd`, `AboutScreen.gd`, `EndingScreen.gd`.
   - `GameplayHUD.gd` & `SettingsDrawer.gd`: HUD gameplay dengan `ModalLayer` (`layer = 70`) di atas layer dialog dan mini-game, animasi pop-in halus untuk toast & modal arsip, panel Minimap + kompas (`Peta [M]`) plus sorotan emas (`is_primary_objective`) pada target utama arena, serta tombol tunggal **Menu Hamburger** yang membuka panel samping kanan (*Side Drawer*) berisi slider terpisah **Volume BGM (`0-100%`)** dan **Volume SFX (`0-100%`)**, toggle `Suara`, `Mode Layar`, `Kontrol Sentuh HP`, kartu **Progres Permainan**, `Petunjuk Singkat`, `Reset Progres` (Menu Utama), dan `Kembali ke Menu Utama`.
   - `NusantaraMapWidget.gd`: Widget interaktif Peta Laut Portolan Nusantara Abad XVI (`map_nusantara_vintage.png`) dengan mode jalur perdagangan keseluruhan (2A *Commenda*) serta potongan peta Selat Malaka & Nusantara Barat (3A Ekspedisi Malaka).
4. **Kontroler Level & 7 Mini-Game Edukatif (`Scripts/Missions/`, `Scripts/Puzzle/`, `Scripts/Strategy/`, `Scripts/Arcade/`):**
   - **Level 1 (`Level1Controller.gd`):** `ChronologyPuzzle.gd` (1A: Kronologi 5 peristiwa interaktif Drag & Drop kartu beserta klik-tukar layar sentuh) & `TapaInvestigation.gd` (1B: Investigasi lintas sumber *Tapa Wuda*).
   - **Level 2 (`Level2Controller.gd`):** `CommendaTradeGame.gd` (2A: Simulasi niaga *Commenda* 4 pelabuhan, 6 giliran di atas peta portolan + petunjuk pelayaran), `DiplomacyGame.gd` (2B: Diplomasi Johor/Hitu/Aceh), & `SpiceCatchGame.gd` (2C: Arkade Bongkar Muat Rempah dengan layar briefing pembuka & hitung mundur `3-2-1` berhadiah `+35` poin).
   - **Level 3 (`Level3Controller.gd`):** `ExpeditionStrategyGame.gd` (3A: Strategi 5 babak Dewan Perang di Selat Malaka 1551/1574), `HeritageQuizGame.gd` (3B: Galeri Warisan 6 foto/rekonstruksi nyata + Evaluasi 10 Soal berkontras `disabled` tinggi), dan `EndingScreen.gd`.

## 3.6 Implementasi Fitur Utama
1. **Navigasi Lengkap & Pengaturan Terpadu:** Splash Screen (pembuka konteks audio Web) -> Main Menu (*Mulai/Lanjutkan*, *Pilih Level*, *Petunjuk*, *Tentang*, *Keluar* + Menu Hamburger) -> Opening Cutscene -> Gameplay 3 Level (dengan `SettingsDrawer`, `Peta [M]`, dan `Kontrol Sentuh HP`) -> Layar Ending.
2. **Navigasi Peta Hybrid 2D Modular (`TileMapLayer` + `AStarGrid2D` + `Y-Sort`):** Berbeda dari peta gambar statis, pemain bergerak bebas menelusuri lorong/dermaga dalam batasan kolisi grid `24x24` px, dapat klik lokasi tujuan untuk berjalan otomatis mengikuti jalur `AStarGrid2D`, serta berjalan di depan maupun di belakang atap bangunan/kanopi pohon (`Polygon2D` `MapProps` dengan fade `0.48`) tanpa tumpang-tindih visual.
3. **Sistem Skor & Pencegahan Kecurangan:** Setiap ID misi, tantangan, dan arsip dicatat di dictionary (`completed_missions`, `scored_challenges`, `found_archives`). Jawaban salah memberi `0` poin dan umpan balik korektif agar pemain bisa mencoba ulang, namun poin `+10` (atau `+35` untuk 2C) hanya diberikan satu kali per ID dan emit sinyal ganda pada arena telah diblokir.
4. **Penyimpanan Progres Lintas Platform:** Menggunakan `FileAccess.open("user://save_data.json", ...)` dengan serialisasi JSON dan pemulihan aman bila data korup, otomatis bekerja pada AppData Windows maupun IndexedDB browser Web.

## 3.7 Implementasi Unsur Edukasi & Sensitivitas Sejarah
1. **Pemisahan Label Sumber (`FAKTA`, `TRADISI`, `FIKSI GAME`):** Diterapkan sebagai field wajib pada seluruh `16` file JSON dan diverifikasi otomatis oleh `Tests/validate_data.py`.
2. **Penyajian Simbolis *Tapa Wuda*:** Episode Bukit Danaraja divisualisasikan secara simbolis dan dikemas dalam Tantangan 1B (Investigasi 4 kartu bukti lintas sumber) agar pemain memahami perbedaan tafsir sastra babad vs tafsir spiritualitas zuhud dan etika keraton Islam.
3. **Objektivitas Ekspedisi Malaka 1551 & 1574:** Hasil militer tidak diubah menjadi kemenangan fiktif; Tantangan 3A ditutup dengan layar **Refleksi Sebab Kegagalan** (keunggulan benteng/meriam Portugis, sinkronisasi waktu Aceh, jalur logistik 6 kapal, serta badai 1551). Peta Benteng & Kapal Portugis Malaka juga dipastikan bersih dari ornamen sensitif (tanpa bendera salib).
4. **Pengakuan Pahlawan Nasional 2023:** Epilog dan Evaluasi 10 Soal memuat penetapan Ratu Kalinyamat sebagai Pahlawan Nasional RI (10 November 2023) serta peninggalan Masjid Mantingan (1559 M), Seni Ukir Jepara, dan Benteng Kalinyamat.

---

## Lampiran 5 - Ringkasan Modul Kode Kunci & Panduan Q&A Presentasi Individu (UAS 30%)

- **Tautan Repository GitHub:** `https://github.com/zorowush/GameRatuKalinyamat.git` (branch `main`)

Pertanyaan teknis yang sering diajukan dosen kepada Programmer saat demonstrasi:
1. **"Bagaimana game memisahkan konten sejarah dari kode program?"**
   - Jawab: Seluruh dialog, catatan arsip, data perdagangan/ekspedisi, dan soal kuis disimpan dalam `16` berkas JSON di folder `Data/`. Kode membacanya melalui `AssetLoader.load_json_file()`, sehingga Game Designer (Chika) dapat memperbarui teks atau menambahkan soal tanpa menyentuh skrip GDScript.
2. **"Bagaimana peta 2D memastikan karakter benar-benar berjalan di jalur peta dan tidak menembus bangunan?"**
   - Jawab: Setiap level memakai arsitektur Hybrid 2D Modular pada `BaseLevelArena.gd` dan `PlayerController.gd`: lapisan `TileMapLayer` (`MapGridLayer` berukuran tile `24x24` px) menandai tile padat dan membangun grid navigasi `AStarGrid2D` untuk klik jalan otomatis. Sementara itu, bangunan/pohon didaftarkan sebagai `Polygon2D` di dalam `MapProps` (di dalam `WorldEntities` ber-Y-Sort) yang otomatis menjadi transparan (`0.48`) saat pemain berjalan tepat di belakangnya.
3. **"Bagaimana sistem mencegah pemain menggandakan skor atau memicu soft-lock UI?"**
   - Jawab: `GameManager.add_challenge_score(step_id, is_correct)` mencatat ID item di `scored_challenges` dan skor kuis tertinggi (*high-water mark*), sehingga mengulang mini-game tidak pernah menggandakan poin. Untuk UI, `GameplayHUD.gd` meletakkan menu/drawer pada `ModalLayer` (`layer = 70`) di atas layer dialog/mini-game serta memeriksa `is_interaction_locked()` agar tombol tidak memicu interaksi ganda saat modal terbuka.
4. **"Bagaimana alur pengujian otomatis dan build rilis lintas platform?"**
   - Jawab: Validasi berlapis dijalankan dengan `python Tests/validate_data.py` (**721 checks, 0 errors**) dan `TestRunner.tscn` di Godot 4.7.2 headless (**16 suite, 392 assertions PASSED, 0 FAILED**, menguji InputMap, save/load, 20 scene, seluruh 7 mini-game, pathfinding `AStarGrid2D`, serta regresi kontrol dan UI v6-v7). Rilis final diekspor via `export_presets.cfg` ke `builds/windows/JejakSangRatu.exe` (`134,29 MiB`) dan `builds/web/` single-thread (`68,18 MiB`, 9 berkas, 0 file `.import`).
