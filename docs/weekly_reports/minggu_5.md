# Laporan Progres Mingguan - Minggu 5 (Pembaruan Final v5-v8 & Rilis)

- **Proyek:** Jejak Sang Ratu: Kejayaan Jepara
- **Pelapor:** Ahmad Zuhri Fahrudin (Game Programmer & Developer)
- **Fase:** Fase 6 (Finalisasi v5-v8) - Build Rilis Windows & Web HTML5, Pemolesan UX/Peta/Foto/OGG, Cutscene & Medali v7, Lisensi & Watermark v8, Sinkronisasi Dokumentasi, & Persiapan Presentasi UAS (`M5 Final`)

## 1. Pencapaian Minggu Ini (Tersinkronisasi hingga Commit `59d75b8`)
1. **Migrasi Peta Hybrid 2D Modular (`c69fe64` & `59d75b8`) & Penyeimbangan Kontrol (`c1c54da`):**
   - Meningkatkan seluruh arena Level 1-3 ke sistem `TileMapLayer` (`MapGridLayer` `24x24` px menggunakan `map_collision_tileset.tres` & `map_grid_tiles.png`), grid navigasi `AStarGrid2D`, serta bangunan/pohon `Polygon2D` `MapProps` dengan Y-Sorting dan fade transparan `0.48`.
   - Menyeimbangkan kecepatan berjalan pemain menjadi `195 px/s` (`275 px/s` saat menahan `Shift`) lengkap dengan akselerasi/deselerasi halus, kontrol sentuh HP, serta Menu Hamburger `SettingsDrawer` berisi slider volume BGM/SFX (`0-100%`).
2. **Pemolesan Final v6 & Redesain Cutscene/Medali v7 (`19 Desember 2026`):**
   - Pembersihan teks label akademik pada Splash Screen, About Screen, dan `references.json`, pemindahan status progres Menu Utama ke Hamburger `SettingsDrawer`, penonaktifan footer sumber pada box dialog, perbaikan fokus pilihan dialog `BUG-014`, dan penyeragaman ejaan *"Pangeran Hadirin"*.
   - Penambahan fitur *Drag & Drop* kartu di Tantangan 1A (`ChronologyPuzzle.gd`), layar briefing pembuka + hitung mundur `3-2-1` pada 2C (`SpiceCatchGame.gd`), peta portolan Nusantara `map_nusantara_vintage.png` di 2A & potongan Selat Malaka 3A (`NusantaraMapWidget.gd`), integrasi 6 foto warisan nyata di 3B (`HeritageQuizGame.gd`), sorotan target utama `is_primary_objective`, animasi modal HUD, serta konversi 6 BGM ke OGG Vorbis 112 kbps.
   - **Pembaruan v7:** Perombakan `OpeningCutscene.gd` & `opening_cutscene.json` memakai **4 ilustrasi penuh 16:9 (`Assets/Cutscenes/cutscene_0*.jpg`)** dengan efek *Ken Burns*, *crossfade*, partikel cahaya senja, serta penyeragaman **2 medali emas baru** (`badge_penyelidik.png` & `badge_ratu_bandar.png`) bergaya medali museum seragam dengan `badge_kranige_dame.png`.
3. **Ekspor Build Rilis Final Lintas Platform (`19 Desember 2026`):**
   - Menambahkan `builds/.gdignore` agar Godot tidak membuat berkas `.import` di folder ekspor.
   - **Windows Desktop (`builds/windows/JejakSangRatu.exe`):** Selesai (`exit 0`), file tunggal (`embed_pck=true`), ukuran terukur **120.613.712 byte (115,03 MiB)** (turun dari `134,29 MiB`).
   - **Web HTML5 Single-Thread (`builds/web/index.html`):** Selesai (`exit 0`), `variant/thread_support=false`, **9 berkas** dengan **0 file `.import`**, total ukuran **51.294.512 byte (48,92 MiB)** (`index.pck`: `11.445.060` B / `10,91 MiB` - turun `63,8%` dari `30,18 MiB`; `index.wasm`: `39.514.754` B / `37,68 MiB`).
4. **Verifikasi Pengujian Otomatis Terbaru:**
   - `python Tests/validate_data.py`: **728 checks passed, 0 errors** (memeriksa 16 JSON, label sumber `FAKTA`/`TRADISI`/`FIKSI GAME`, jalur `res://`, audit tabel `cmap` font Web/TTF, dan `allow_hidpi=false`).
   - `Tests/TestRunner.tscn` headless: **16 suite, 406 PASSED, 0 FAILED** (menguji 20 scene, 7 mini-game, Opening Cutscene 4 babak + 3 medali, `TileMapLayer` + `AStarGrid2D`, Y-Sort `Polygon2D`, `SettingsDrawer`, OGG Vorbis, `LICENSE` + `WatermarkLabel`, fallback font Web, ikon grafis custom `StatusBadge`, style fokus transparan `draw_center=false`, dan regresi UI/kontrol).
5. **Sinkronisasi Seluruh Dokumen UAS (`docs/`):**
   - Memperbarui `docs/02_asset_and_ai_credits.md`, `docs/03_testing_and_bug_log.md` (`BUG-001` s.d. `BUG-014` & 6 skenario wajib), `docs/04_build_and_deploy_guide.md`, `docs/05_draft_bab3_programmer.md`, dan `docs/06_formulir_kontribusi_individu.md` (format Bagian 7.1 & 7.3 untuk 3 anggota).
6. **Deploy Web HTML5 & Landing Page SEO ke GitHub Pages (Branch `gh-pages` - `1e5e67e`):**
   - Menyiapkan branch orphan `gh-pages` berisi Landing Page SEO (`index.html`, JSON-LD `VideoGame` + `FAQPage`, footer Dual-License `MIT` + `CC BY-NC-SA 4.0`, `robots.txt`, `sitemap.xml`, `.nojekyll`, `og-cover.jpg`) dan paket build Web HTML5 v9 (dioptimalkan untuk desktop & HP) di subdirektori `/play/` (9 berkas, `0` `.import`).
   - Alamat akses online (setelah aktif di *Settings -> Pages*): `https://zorowush.github.io/GameRatuKalinyamat/` dan `https://zorowush.github.io/GameRatuKalinyamat/play/`.
7. **Pembuatan Video Trailer Demonstrasi MP4 v8 (`Tests/TrailerDirector.tscn` & `Tests/build_trailer_mp4.py`):**
   - Direkam ulang via Godot 4.7.2 OpenGL3 Movie Maker (`1280x720`, `30 FPS`, `00:01:16.00`) menampilkan Menu Utama v6, *Opening Cutscene* full-art 16:9 v7, Level 1-3 (peta modular + Y-Sort), dialog Lontar bersih, tantangan 1A/2A/2C/3A/3B v6, hingga layar Ending berhiaskan 3 medali emas v7 & Outro URL GitHub Pages.
   - Di-encode ke **builds/video/JejakSangRatu_Trailer_Demo.mp4** disertai watermark halus pojok kanan bawah (`drawtext`), codec `H.264 High + AAC 48 kHz stereo` dari 4 trek `.ogg`, ukuran **42.080.676 byte (40,13 MiB)** (`4429 kb/s`, `mean_volume: -19.4 dB`, `max_volume: -1.7 dB`).
8. **Dual-License (`LICENSE`), Showcase `README.md`, Watermark v8 & Optimasi Web/HP + Perbaikan Glyph v9 (`19 Desember 2026`):**
   - Menambahkan berkas `LICENSE` **Dual-License** (`MIT` kode sumber, `CC BY-NC-SA 4.0` aset visual/audio/naskah JSON/video, `SIL OFL 1.1` font), showcase `README.md`, `WatermarkLabel` (`SplashScreen.tscn`, `MainMenu.tscn`), serta footer Dual-License pada `gh-pages`.
   - **Perbaikan Total Bug Ikon Web, Kontras Fokus & Performa Web/HP (v9):** Menambahkan fallback `PlusJakartaSans.ttf` pada variasi font `Cinzel`/`Lora`, mengganti seluruh simbol Unicode yang tidak didukung font Web (`▸`, `▾`, `✓`, `✕`, `↻`, `⋮`, `⚓`, serta simbol `Cinzel`/`Lora`) dengan ikon grafis `ImageTexture` tajam (`StatusBadge`, `arrow_right`, `check`, `close`, `anchor`, `retry`), memperbaiki StyleBox `focus` transparan (`draw_center=false`) agar teks pilihan fokus+hover tidak memudar, menghapus 3 peta `.jpg` duplikat, mengonversi 15 tekstur besar ke Lossy WebP, menurunkan 6 BGM OGG ke 64 kbps, menonaktifkan `allow_hidpi`, dan menerapkan mode hemat CPU/WebGL2 pada shader/FX/minimap saat berjalan di Web/HP.

## 2. Checklist Pengumpulan Akhir (Sesuai Bagian 10 Panduan Tugas)
- [x] Integrasi aset visual utama, 4 font SIL OFL ber-fallback, 6 BGM OGG Vorbis 64 kbps, 4 ilustrasi Opening Cutscene full-art WebP, 3 medali emas seragam, peta portolan Nusantara, 6 foto warisan nyata, `LICENSE` Dual-License, watermark halus, ikon Web 0 kotak, dan validasi otomatis `Tests/validate_data.py` (**728 checks, 0 errors**) serta `TestRunner.tscn` (**406 PASSED, 0 FAILED**).
- [x] Ekspor build final **Windows Desktop (`.exe`, 115,03 MiB)** dan **Web (HTML5, 9 berkas, 48,92 MiB / `index.pck` 10,91 MiB)** dari codebase v9 terbaru.
- [x] Deploy Landing Page SEO (berfooter Dual-License) + build Web HTML5 `/play/` v9 ringan ke branch `gh-pages` (`1e5e67e`) dan sinkronisasi repositori `main` + `README.md` showcase + dokumentasi (`docs/02` s.d. `docs/06`).
- [x] Video trailer demonstrasi final `.mp4` v8 ber-watermark (`1280x720`, `30 FPS`, `00:01:16.00`, `40,13 MiB`) tersedia di `builds/video/JejakSangRatu_Trailer_Demo.mp4`.
- [ ] Aktifkan *GitHub Pages (`gh-pages / root`)* di tab *Settings* & kirim `sitemap.xml` ke Google Search Console, lengkapi `[Isi NIM]` pada `docs/06_formulir_kontribusi_individu.md`, serta kompilasi Laporan Akhir + Slide Presentasi (PDF/PPT).
