# Formulir Bukti Kontribusi Individu & Pembagian Peran (Bagian 7.1 & 7.3)

- **Judul Proyek:** Jejak Sang Ratu: Kejayaan Jepara (Godot Engine 4.7.2)
- **Repositori GitHub:** `https://github.com/zorowush/GameRatuKalinyamat.git` (branch `main` & `gh-pages`)
- **Tautan Demo Online (Web HTML5):** `https://zorowush.github.io/GameRatuKalinyamat/`
- **Mata Kuliah / Dosen Pengampu:** Game Programming (Semester 5) / A. Faiq Abror

> **Catatan Fokus Dokumen:** Formulir pada berkas ini difokuskan untuk **Ahmad Zuhri Fahrudin (Game Programmer / Developer)**. Kolom formulir milik **Chika Anggraini** dan **Diva Anggi Wulan Maulida** disiapkan sebagai ruang pengisian mandiri oleh masing-masing anggota sebelum penggabungan laporan akhir kelompok.

---

## Bagian 7.1 - Tabel Identitas dan Pembagian Peran

| No. | NIM / Nama Mahasiswa | Peran | Tanggung Jawab Utama |
| :---: | :--- | :--- | :--- |
| 1 | `[Isi NIM]` / **Chika Anggraini** | Game Designer / Project Manager | Konsep game, riset sumber sejarah (`S1-S4`), GDD, storyboard, flowchart, naskah JSON (`Data/`), koordinasi tim, BAB I-II |
| 2 | `[Isi NIM]` / **Ahmad Zuhri Fahrudin** | Game Programmer / Developer | Setup engine Godot 4.7.2, arsitektur autoload & skrip, sistem map 2D modular & 7 mini-game, sistem audio dinamis, sistem skor/save, pengujian otomatis, build Windows/Web & GitHub Pages, BAB III (3.1, 3.2, 3.5-3.7), Lampiran 5 & 7 |
| 3 | `[Isi NIM]` / **Diva Anggi Wulan Maulida** | UI/UX Designer / Asset Creator / Tester | Desain UI/UX Figma, pembuatan & penyetoran aset grafis/karakter/menu/ikon (`Assets/`), pengujian manual 6 skenario & verifikasi tampilan, slide PPT, video demonstrasi, BAB III (3.3, 3.4, 3.8), BAB IV |

---

## Bagian 7.3 - Formulir Bukti Kontribusi Individu

### 1. Formulir Anggota 1 - Chika Anggraini (Game Designer / Project Manager)
> **Status Pengisian:** Diisi dan dilengkapi secara mandiri oleh **Chika Anggraini** sebelum kompilasi akhir laporan kelompok.

---

### 2. Formulir Anggota 2 - Ahmad Zuhri Fahrudin (Game Programmer / Developer)

| Komponen | Isian Mahasiswa |
| :--- | :--- |
| **Nama dan NIM** | Ahmad Zuhri Fahrudin / `[Isi NIM]` |
| **Peran dalam kelompok** | Game Programmer / Developer |
| **Tugas utama** | Merancang arsitektur Godot 4.7.2 (`GL Compatibility`), mengimplementasikan seluruh mekanisme inti (`6` autoload, skrip GDScript, `20` scene `.tscn`, `7` mini-game, sistem audio bus + mastering), sistem save/skor, pengujian otomatis, ekspor build Windows & Web HTML5, serta publikasi GitHub Pages & SEO. |
| **Pekerjaan yang telah diselesaikan** | - Setup repositori GitHub, InputMap (`WASD`/Panah/`Shift`/`E`/`M`/`ESC`), skema Dual-License (`MIT` + `CC BY-NC-SA 4.0`), dan 6 Autoload inti (`AssetLoader`, `GameManager`, `AudioManager`, `MissionManager`, `DialogueManager`, `SceneManager`).<br>- Mengimplementasikan eksplorasi Level 1-3 dengan arsitektur **Hybrid 2D Modular** (`TileMapLayer` `MapGridLayer` `24x24`, `AStarGrid2D`, `Polygon2D` `MapProps` Y-Sort + fade `0.48`, `MapLivingFX`, `AmbientNPC`), `PlayerController` (`195 px/s` walk & `275 px/s` Shift sprint), Menu Hamburger `SettingsDrawer` (slider BGM/SFX `0-100%`, Progres Permainan, & kontrol sentuh HP), `OpeningCutscene` sinematik full-art 4 babak (efek Ken Burns + crossfade), serta `NusantaraMapWidget` dengan peta portolan Abad XVI (`map_nusantara_vintage.png`).<br>- Mengimplementasikan **7 mini-game**: `ChronologyPuzzle` (Drag & Drop + tukar sentuh), `TapaInvestigation`, `CommendaTradeGame` (2A peta Nusantara), `DiplomacyGame`, `SpiceCatchGame` (layar briefing + hitung mundur `+35`), `ExpeditionStrategyGame` (peta Selat Malaka + 5 tahap Dewan Perang), dan `HeritageQuizGame` (6 foto warisan nyata + Evaluasi 10 Soal), serta penyeragaman 3 medali emas.<br>- Memperbaiki kompatibilitas Web/HP secara menyeluruh: fallback font `PlusJakartaSans` + ikon grafis `StatusBadge` (0 kotak glyph hilang di Web), kontras style fokus transparan (`draw_center=false`), pengurangan ukuran Web & optimasi FPS/overdraw HP, pemulihan grafis **Ultra-HD Lossless** + `allow_hidpi=true` + Smart DPR cap `<= 2`, serta pembuatan **ikon & boot splash resmi** (`Assets/UI/app_icon.png` & `boot_splash.png`).<br>- Merombak **Sistem Audio Dinamis v11**: mastering & trimming **8 trek BGM OGG Vorbis seamless loop** (`-16 LUFS`, true peak `-1.2` s.d. `-3.3 dB`, 0 jeda sunyi) termasuk musik khusus `bgm_level3.ogg` (Armada Malaka) & `bgm_minigame.ogg` (Bongkar Muat Rempah 2C), sintesis **3 loop ambient lokasi** (`amb_level1_keraton.ogg`, `amb_level2_pelabuhan.ogg`, `amb_level3_malaka.ogg`), `default_bus_layout.tres` (`BGM` + `AudioEffectLowPassFilter`, `Ambience`, `SFX`), **Dual-Deck True A/B Crossfade**, **Dynamic Ducking** halus saat dialog/modal/pause, dan **SFX Polyphony Pool (6 channel)**. <br>- Menyusun suite validasi `Tests/validate_data.py` (**753 checks, 0 errors**) dan `Tests/TestRunner.tscn` (**424 PASSED, 0 FAILED** across `16` suites), memperbaiki **BUG-001 s.d. BUG-017**, merekam trailer demo MP4 v8, serta merilis build **Windows Desktop (`127,32 MiB`)** & **Web HTML5 (`61,61 MiB`, `/play/`)** + Landing Page SEO di GitHub Pages (`1265fa9`). |
| **Hasil pekerjaan/luaran** | Repositori lengkap di `https://github.com/zorowush/GameRatuKalinyamat.git`, situs live `https://zorowush.github.io/GameRatuKalinyamat/`, build `Windows Desktop (.exe, 127,32 MiB)` & `Web HTML5 (61,61 MiB)`, suite pengujian otomatis (`753` checks + `424` assertions), serta draf `BAB III` Programmer (`docs/05_draft_bab3_programmer.md`). |
| **Kendala yang dihadapi** | Konflik layering Pause Menu vs Mini-Game, event InputMap `device:16` di headless Godot 4.7.2, peta datar yang tertimpa pemain, kotak glyph Unicode & kontras fokus-hover di Web/HP, kanvas Web burik saat HiDPI nonaktif, ikon default Godot pada export Web, serta jeda hening 1-4,6 detik dan potongan kasar transisi audio BGM/SFX. |
| **Solusi yang dilakukan** | Memindahkan overlay HUD ke `ModalLayer` (`layer = 70`), menyetel `device = -1`, memigrasikan Level 1-3 ke `TileMapLayer` + `AStarGrid2D` + `Polygon2D` `MapProps` Y-Sort (`59d75b8`), menambahkan fallback `PlusJakartaSans` + ikon `StatusBadge` + fokus `draw_center=false` (`7d06b7e`), mengaktifkan `allow_hidpi=true` + peta Lossless + Smart DPR `2.0x` + `app_icon.png`/`boot_splash.png` (`3c2b7f0`), serta meremaster 8 BGM + 3 ambient seamless loop dan membangun Dual-Deck Crossfade + Low-Pass Ducking + 6-channel SFX pool di `AudioManager.gd`. |
| **Bukti kontribusi (file, screenshot, commit, tautan)** | Lihat tabel **Riwayat Commit Teknis (`git log main` & `gh-pages`)** di bawah, berkas `Scripts/*.gd`, `Scenes/*.tscn`, `Assets/Audio/`, `Tests/`, serta `docs/03` s.d. `docs/05`. `[Tambahkan NIM & link screenshot uji lokal/web milikmu]` |
| **Refleksi pembelajaran** | Memperoleh pengalaman menyeluruh membangun arsitektur data-driven Godot 4, memisahkan konten JSON dari logika skrip, menerapkan *automated regression testing* headless, mengoptimalkan grafis Ultra-HD & WebGL2 agar mulus di desktop maupun HP, serta melakukan audio mastering dan desain sistem suara adaptif. |

#### Riwayat Commit Teknis Ahmad Zuhri Fahrudin (`git log main` & `gh-pages`)
| Fase / Pembaruan | Lingkup Pekerjaan | Bukti Commit |
| :--- | :--- | :--- |
| **Fase 1 (M1)** | Setup proyek Godot 4.7.2, Input Map, `.gitignore`, struktur folder, `README.md`, kontrak tim (`docs/00`-`03`) & laporan Minggu 1 | `4652113` |
| **Fase 2 (M2 Awal)** | Implementasi 6 Autoload Inti, tema visual, & 6 layar UI navigasi | `455c6be` |
| **Fase 3 (M2 Akhir)** | Kit eksplorasi 2D reusable & implementasi Level 1 (*Putri dari Demak*: 1A Kronologi & 1B Investigasi *Tapa Wuda*) | `ccdf0e6` |
| **Fase 4 (M3 Bag. 1)** | Implementasi Level 2 (*Kejayaan Maritim Jepara*: 4 JSON, 2A Niaga *Commenda* & 2B Diplomasi) | `f4ab25d` |
| **Fase 5 (M3 Bag. 2)** | Implementasi Level 3 (*Armada ke Malaka*: 3A Ekspedisi, 3B Galeri Warisan & Evaluasi 10 Soal, serta Layar Ending 2023) | `55b1749` |
| **Fase 6 (M4)** | Suite validasi otomatis (`Tests/validate_data.py` & `Tests/TestRunner.tscn`), perbaikan `BUG-001` s.d. `BUG-008`, `export_presets.cfg`, panduan build/deploy & bahan UAS | `8a2591b`, `09b1d99` |
| **Integrasi Aset & UI Lontar (v1-v2)** | Integrasi 22 aset karakter/map Anggi, 26+1 aset Main Menu Demak Senja, `OpeningCutscene`, 4 font SIL OFL, Manuskrip Lontar, 6 BGM, dan `NusantaraMapWidget` | `f66d332`, `d56521c`, `f25c594`, `78070b6`, `b20430d` |
| **Revisi Desain, Editor & Bug Sprint (v3-v4)** | Perbaikan kontras `CheckBox` & posisi kapal/pohon (`42f7a34`), konversi `MainMenu`/`SplashScreen`/`Level1-3` ke `.tscn` visual (`3fb39c2`), peta top-down & kompas (`4b3865e`), pembaruan peta HD-2D & `SpiceCatchGame` 2C (`544edd3`), perbaikan regresi challenge/HUD (`11034e2`), Hamburger `SettingsDrawer` + slider BGM/SFX (`63915db`), pembaruan `README.md` (`02a8486`), & penyeimbangan kecepatan `195/275 px/s` (`c1c54da`) | `42f7a34` s.d. `c1c54da` |
| **Map Hybrid 2D Modular & Trailer v5** | Dokumen desain & rencana map (`c69fe64`), migrasi Level 1-3 ke `TileMapLayer` `MapGridLayer` (`24x24`) + `AStarGrid2D` + `Polygon2D` `MapProps` Y-Sort (`59d75b8`), serta Trailer Video MP4 & build v5 (`eba1485`, `a9e165f`) | `c69fe64`, `59d75b8`, `eba1485`, `a9e165f` |
| **Revisi UX, Peta Portolan & OGG (v6)** | Pembersihan UI Splash/Menu/About/Dialog, *Drag & Drop* 1A, penyeragaman *"Pangeran Hadirin"*, peta portolan Nusantara 2A & Selat Malaka 3A, layar briefing 2C, 6 foto warisan nyata 3B, konversi BGM ke OGG Vorbis, sorotan `is_primary_objective`, & perbaikan `BUG-014` | `bfb3321` |
| **Cutscene Sinematik, Lisensi & Pages (v7-v8)** | 4 lukisan storybook `1280x720` (`OpeningCutscene.gd`) & penyeragaman medali emas (`1ff3f3c`), URL GitHub Pages SEO & trailer v8 (`a425d3d`), serta Dual-License `MIT`/`CC BY-NC-SA 4.0`, `README.md`, & watermark (`1d6c9b3`) | `1ff3f3c`, `a425d3d`, `1d6c9b3` |
| **Web Glyph, Kontras & Optimasi HP (v9)** | Fallback font `PlusJakartaSans`, ikon grafis custom `StatusBadge` (0 glyph kotak), fokus transparan `draw_center=false`, & throttling render/audio WebGL2 | `7d06b7e` |
| **Grafik Ultra-HD, Smart DPR & Ikon Resmi (v10)** | Pemulihan `allow_hidpi=true` + shader `pixel_crisp` Web + 4 peta Lossless + Smart DPR `2.0x` + ikon resmi `app_icon.png` & `boot_splash.png` | `3c2b7f0` |
| **Sistem Audio Dinamis & Mastering (v11)** | Remaster 8 BGM seamless loop (`bgm_level3.ogg` & `bgm_minigame.ogg` + 6 master `bfb3321`), 3 ambient loop lokasi, `default_bus_layout.tres`, Dual-Deck Crossfade, Low-Pass Ducking, 6-channel SFX pool, `753` checks / `424` tests, & deploy `gh-pages` | `1265fa9` (`gh-pages`) & Branch `main` (v11) |

---

### 3. Formulir Anggota 3 - Diva Anggi Wulan Maulida (UI/UX Designer / Asset Creator / Tester)
> **Status Pengisian:** Diisi dan dilengkapi secara mandiri oleh **Diva Anggi Wulan Maulida** sebelum kompilasi akhir laporan kelompok.

---

## Pernyataan Pemahaman Tim
Ahmad Zuhri Fahrudin memahami seluruh rancangan arsitektur kode, sistem audio dinamis, alur pengujian otomatis, proses build lintas platform, serta publikasi Web pada porsi tanggung jawab Game Programmer dan siap mendemonstrasikan serta mempertanggungjawabkannya pada evaluasi UAS.
