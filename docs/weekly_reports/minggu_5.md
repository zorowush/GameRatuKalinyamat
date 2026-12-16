# Laporan Progres Mingguan - Minggu 5 (Pembaruan Final v5 & Rilis)

- **Proyek:** Jejak Sang Ratu: Kejayaan Jepara
- **Pelapor:** Ahmad Zuhri Fahrudin (Game Programmer & Developer)
- **Fase:** Fase 6 (Finalisasi v5) - Build Rilis Windows & Web HTML5, Sinkronisasi Dokumentasi, & Persiapan Presentasi UAS (`M5 Final`)

## 1. Pencapaian Minggu Ini (Tersinkronisasi hingga Commit `59d75b8`)
1. **Migrasi Peta Hybrid 2D Modular (`c69fe64` & `59d75b8`) & Penyeimbangan Kontrol (`c1c54da`):**
   - Meningkatkan seluruh arena Level 1-3 ke sistem `TileMapLayer` (`MapGridLayer` `24x24` px menggunakan `map_collision_tileset.tres` & `map_grid_tiles.png`), grid navigasi `AStarGrid2D`, serta bangunan/pohon `Polygon2D` `MapProps` dengan Y-Sorting dan fade transparan `0.48`.
   - Menyeimbangkan kecepatan berjalan pemain menjadi `195 px/s` (`275 px/s` saat menahan `Shift`) lengkap dengan akselerasi/deselerasi halus, kontrol sentuh HP, serta Menu Hamburger `SettingsDrawer` berisi slider volume BGM/SFX (`0-100%`).
2. **Ekspor Build Rilis Final Lintas Platform (`17 Desember 2026`):**
   - Menambahkan `builds/.gdignore` agar Godot tidak membuat berkas `.import` di folder ekspor.
   - **Windows Desktop (`builds/windows/JejakSangRatu.exe`):** Selesai (`exit 0`), file tunggal (`embed_pck=true`), ukuran terukur **144.079.368 byte (137,40 MiB)**.
   - **Web HTML5 Single-Thread (`builds/web/index.html`):** Selesai (`exit 0`), `variant/thread_support=false`, **9 berkas** dengan **0 file `.import`**, total ukuran **74.760.168 byte (71,30 MiB)** (`index.pck`: `34.910.716` B; `index.wasm`: `39.514.754` B).
3. **Verifikasi Pengujian Otomatis Terbaru:**
   - `python Tests/validate_data.py`: **717 checks passed, 0 errors** (memeriksa 16 JSON, label sumber `FAKTA`/`TRADISI`/`FIKSI GAME`, & jalur `res://`).
   - `Tests/TestRunner.tscn` headless: **15 suite, 311 PASSED, 0 FAILED** (menguji 20 scene, 7 mini-game, `TileMapLayer` + `AStarGrid2D`, Y-Sort `Polygon2D`, `SettingsDrawer`, dan regresi input/HUD).
4. **Sinkronisasi Seluruh Dokumen UAS (`docs/`):**
   - Memperbarui `docs/02_asset_and_ai_credits.md`, `docs/03_testing_and_bug_log.md` (`BUG-001` s.d. `BUG-013` & 6 skenario wajib), `docs/04_build_and_deploy_guide.md`, `docs/05_draft_bab3_programmer.md`, dan `docs/06_formulir_kontribusi_individu.md` (format Bagian 7.1 & 7.3 untuk 3 anggota).
5. **Pembuatan Video Trailer Demonstrasi MP4 (`Tests/TrailerDirector.tscn` & `Tests/build_trailer_mp4.py`):**
   - Direkam langsung via Godot 4.7.2 OpenGL3 Movie Maker (`1280x720`, `30 FPS`, `2280` frame / `01:16`) menampilkan Menu Utama, `SettingsDrawer`, Opening Cutscene, Level 1-3 (peta modular + Y-Sort), dialog Lontar, tantangan 1A/2A/2C/3A/3B, hingga layar Ending.
   - Di-encode ke **builds/video/JejakSangRatu_Trailer_Demo.mp4** (`H.264 + AAC 48 kHz stereo` dari `4` trek BGM `Assets/Audio/BGM/`), ukuran **42.759.260 byte (40,78 MiB)**.

## 2. Checklist Pengumpulan Akhir (Sesuai Bagian 10 Panduan Tugas)
- [x] Integrasi aset visual utama, 4 font SIL OFL, 6 BGM MP3, dan validasi otomatis `Tests/validate_data.py` (**717 checks, 0 errors**) serta `TestRunner.tscn` (**311 PASSED, 0 FAILED**).
- [x] Ekspor build final **Windows Desktop (`.exe`, 137,40 MiB)** dan **Web (HTML5, 9 berkas, 71,30 MiB)** dari codebase v5 terbaru.
- [x] Sinkronisasi repositori GitHub (`origin/main`) dan dokumentasi teknis (`docs/02` s.d. `docs/06`).
- [x] Video trailer demonstrasi final `.mp4` (`1280x720`, `30 FPS`, `01:16`, `40,78 MiB`) tersedia di `builds/video/JejakSangRatu_Trailer_Demo.mp4`.
- [ ] Uji klik manual final & deploy build Web ke itch.io / GitHub Pages oleh tim, lengkapi `[Isi NIM]` pada `docs/06_formulir_kontribusi_individu.md`, serta kompilasi Laporan Akhir + Slide Presentasi (PDF/PPT).
