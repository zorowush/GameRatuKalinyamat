# LAPORAN PROGRES MINGGU 2 — DESAIN ASET DAN PROTOTYPE
## Proyek Pengembangan Game Edukasi Berbasis Cerita Rakyat Indonesia

| Komponen | Keterangan |
| :--- | :--- |
| **Judul Game** | *Jejak Sang Ratu: Kejayaan Jepara* |
| **Mata Kuliah** | Game Programming (Metode PjBL — Durasi 5 Minggu) |
| **Program Studi** | Rekayasa Perangkat Lunak — Semester 5 |
| **Dosen Pengampu** | A. Faiq Abror |
| **Pelapor (Anggota 2)** | **Ahmad Zuhri Fahrudin** *(NIM: `[Isi NIM]`)* |
| **Peran Utama** | Game Programmer & Developer |
| **Anggota Tim Lainnya** | Chika Anggraini (Game Designer & PM) · Diva Anggi Wulan Maulida (UI/UX, Asset Creator & Tester) |
| **Periode Target** | Minggu 2 — Desain Aset & Prototype (30 November – 6 Desember 2026) |
| **Tanggal Penyusunan** | 28 November 2026 |
| **Repositori GitHub** | `https://github.com/zorowush/GameRatuKalinyamat.git` (branch `main`) |

---

## 1. Ringkasan Capaian Target Minggu 2

Mengacu pada **Rencana Kerja Minggu 2 (Desain Aset dan Prototype)** pada dokumen *Tugas Proyek Pengembangan Game Edukasi* serta pembagian peran **Anggota 2 (Game Programmer & Developer)**, seluruh target teknis Minggu 2 telah diselesaikan dan terverifikasi berjalan pada **Godot Engine 4.7.2**:

| No. | Target Minggu 2 (Sesuai Panduan Tugas & Peran Programmer) | Status | Ringkasan Hasil Nyata |
| :-: | :--- | :---: | :--- |
| 1 | Pemantapan project, struktur folder, dan konfigurasi engine | **Selesai** | Proyek Godot 4.7.2 (`GL Compatibility`, `1280×720`, stretch `canvas_items`), struktur modular `Assets/`, `Data/`, `Scenes/`, `Scripts/`, `Tests/`, `docs/`, serta 8 aksi InputMap (`WASD`/Panah/`E`/`ESC`/`Enter`). |
| 2 | Pembuatan prototype mekanisme inti (*Core Systems*) | **Selesai** | 6 Autoload global aktif: `AssetLoader`, `GameManager`, `AudioManager`, `MissionManager`, `DialogueManager`, `SceneManager` (termasuk aturan skor `+30/+10/+5/0` dan Save/Load JSON). |
| 3 | Implementasi menu utama, petunjuk, dan antarmuka prototype | **Selesai** | 6 layar UI utama berfungsi penuh: `SplashScreen`, `MainMenu`, `InstructionsScreen`, `AboutScreen`, `LevelSelectScreen`, dan `GameplayHUD` (skor, misi, arsip, tombol audio, pause menu). |
| 4 | Implementasi satu level awal (*playable prototype*) | **Selesai** | **Level 1 (*Putri dari Demak*)** dapat dimainkan penuh: eksplorasi 2D kamera scrolling, animasi jalan 4 arah, dialog bercabang berlabel sumber, 3 arsip sejarah, Tantangan 1A (*Puzzle Kronologi Demak*), Tantangan 1B (*Investigasi Danaraja/Tapa Wuda* simbolis), dan Gerbang Penobatan 1549. |
| 5 | Integrasi aset karakter, latar, dan objek tahap awal | **Selesai** | 22 aset visual bersih hasil karya Anggota 3 (Diva Anggi) telah diekstrak, diimpor ke `Assets/` (total `510,39 KB`), dan terhubung langsung ke karakter, dialog, peta arena, serta menu utama. |
| 6 | Verifikasi teknis & dokumentasi screenshot proses | **Siap Lengkapi Screenshot** | Lolos validasi data (`407 checks, 0 errors`) dan pengujian otomatis Godot headless (`164 assertions PASSED, 0 FAILED, 0 ObjectDB leaks`). Slot tangkapan layar GUI disiapkan pada Bagian 4. |

> **Catatan Progres Lebih Awal:** Selain seluruh target wajib Minggu 2 di atas, kerangka implementasi **Level 2 (*Kejayaan Maritim Jepara*)**, **Level 3 (*Armada ke Malaka*)**, **Layar Ending**, dan preset ekspor Windows/Web telah mulai disiapkan lebih awal agar fokus Minggu 3–4 dapat diarahkan pada poles gameplay, sinkronisasi naskah final dari Game Designer (Chika), serta integrasi audio & uji manual bersama Tester (Anggi).

---

## 2. Rincian Implementasi Teknis (Porsi Game Programmer)

### 2.1 Lingkungan Pengembangan & Struktur Proyek
- **Game Engine:** Godot Engine `v4.7.2-stable` (Renderer `GL Compatibility`, bahasa `GDScript`).
- **Resolusi & Rasio:** `1280×720` piksel (`16:9`), stretch mode `canvas_items`, aspek `keep`.
- **Target Platform:** PC/Desktop (Windows `.exe`) dan Web (HTML5 *single-thread*, target ukuran `< 40 MB`).
- **Arsitektur Pemisahan Data (*Scene-Data Separation*):** Seluruh teks dialog, arsip sejarah, kartu bukti, misi, dan soal disimpan dalam file UTF-8 JSON pada folder `Data/` sehingga Game Designer (Chika) dapat merevisi materi sejarah tanpa menyentuh kode GDScript.

```text
game-ratu-kalinyamat/
├── Assets/                 # 22 aset visual terintegrasi (Characters, Environments, Objects) + folder Audio & UI
├── Data/                   # 14 file JSON (Dialogues, Historical_Data, Missions) berlabel FAKTA/TRADISI/FIKSI GAME
├── Scenes/                 # 18 scene Godot (.tscn): Main, UI, Characters, Interactables, Levels, Challenges
├── Scripts/                # 25 skrip GDScript modular (Autoload, Player, Systems, Missions, Puzzle, Strategy, UI)
├── Tests/                  # Validasi skema data Python (validate_data.py) & suite uji Godot headless (TestRunner.tscn)
└── docs/                   # Dokumentasi proyek, kontrak handoff, log uji/bug, dan laporan mingguan
```

### 2.2 Implementasi 6 Sistem Inti (*Autoload Global*)
| Autoload | File Skrip | Tanggung Jawab Teknis |
| :--- | :--- | :--- |
| `AssetLoader` | `Scripts/Autoload/AssetLoader.gd` | Pemuat aset otomatis dari `Assets/` dengan tekstur placeholder prosedural (palet Relief Mantingan) jika aset belum tersedia, pemuat JSON aman, serta pembangun tema UI konsisten. |
| `GameManager` | `Scripts/Autoload/GameManager.gd` | Mengelola skor (`+30` Misi Utama, `+10` Tantangan/Kuis Benar, `+5` Arsip Baru, `0` Salah) dengan mekanisme anti-duplikasi poin, progres unlock Level 1–3, lencana kehormatan, serta Save/Load JSON ke `user://save_data.json` yang tahan terhadap file korup. |
| `AudioManager` | `Scripts/Autoload/AudioManager.gd` | Memutar BGM/SFX dari `Assets/Audio/` dengan dukungan aktivasi audio aman untuk browser Web, toggle mute global, serta cadangan SFX sintetis (`AudioStreamWAV`) dengan pembersihan memori bersih (*0 ObjectDB leaks*). |
| `MissionManager` | `Scripts/Autoload/MissionManager.gd` | Membaca daftar objektif tiap level dari `Data/Missions/missions.json`, melacak langkah misi yang selesai secara persisten, dan mereset progres otomatis saat pemain menekan *Reset Progres*. |
| `DialogueManager` | `Scripts/Autoload/DialogueManager.gd` | Menampilkan panel dialog berpotret karakter, pilihan respons bercabang, sitasi referensi, serta lencana transparansi sumber wajib: **`FAKTA`**, **`TRADISI`**, atau **`FIKSI GAME`**. |
| `SceneManager` | `Scripts/Autoload/SceneManager.gd` | Menangani perpindahan antar-scene dengan efek transisi *fade* halus serta pembatalan dialog aman sebelum ganti scene. |

### 2.3 Implementasi Antarmuka Prototype (UI/UX)
Seluruh layar navigasi wajib telah diimplementasikan menggunakan palet warna **Relief Mantingan** (Bata Merah `#9E3B2B`, Krem Lontar `#F5EAD6`, Hijau-Biru Laut `#1E6B7B`, Emas Aksen `#D4A24C`, Cokelat Tua `#3B2418`):
1. **`SplashScreen` (`Scenes/Main/SplashScreen.tscn`):** Layar pembuka judul game sekaligus pemicu interaksi pertama untuk membuka audio browser Web.
2. **`MainMenu` (`Scenes/Main/MainMenu.tscn`):** Menampilkan latar panorama armada senja (`bg_menu.png`), potret Ratu Kalinyamat, tombol *Mulai/Lanjutkan*, *Pilih Level & Lencana*, *Petunjuk Bermain*, *Tentang & Sumber Sejarah*, *Reset Progres* (dengan dialog konfirmasi), toggle audio, dan ringkasan skor/arsip/lencana.
3. **`InstructionsScreen` (`Scenes/UI/InstructionsScreen.tscn`):** Menjelaskan kontrol (`WASD`/Panah, Klik-untuk-jalan, `E`/Klik interaksi, `ESC` Pause), aturan skor, serta arti label `FAKTA`, `TRADISI`, dan `FIKSI GAME`.
4. **`AboutScreen` (`Scenes/UI/AboutScreen.tscn`):** Menampilkan identitas tim pengembang dan daftar referensi sejarah S1–S4 dari `Data/Historical_Data/references.json`.
5. **`LevelSelectScreen` (`Scenes/UI/LevelSelectScreen.tscn`):** Memungkinkan pemilihan Level 1–3 sesuai status keterbukaan progres serta pratinjau 3 lencana.
6. **`GameplayHUD` (`Scenes/UI/GameplayHUD.tscn`):** Menampilkan judul level, skor langsung, daftar misi aktif, modal *Catatan Arsip*, *Petunjuk*, *Pause Menu* (`ModalLayer` di `layer 70` agar tidak tertutup mini-game), serta notifikasi *toast*.

### 2.4 Implementasi Mekanisme Inti & Prototype Level 1 (*Putri dari Demak*)
- **Kit Eksplorasi 2D Reusable:**
  - `PlayerController.gd`: Mendukung gerak 4 arah (`WASD`/Panah) dan *click-to-move* (klik kiri pada arena), animasi 8 state (`idle_*/walk_*` 4 arah) menggunakan `AnimatedSprite2D` (`TEXTURE_FILTER_NEAREST`), serta `Camera2D` horizontal *smooth scrolling* mengikuti batas peta `2160×720`.
  - `BaseLevelArena.gd` & `InteractableSpot.gd`: Menangani skala peta scrolling, deteksi kedekatan pemain (`INTERACT_RADIUS = 135 px`), penekanan tombol `E` atau klik langsung pada NPC/objek, ekstraksi otomatis frame idle depan NPC dari spritesheet, dan penguncian gerak saat dialog/mini-game/modal aktif.
- **Alur Playable Level 1 (`Scripts/Missions/Level1Controller.gd`):**
  1. **Prolog Keraton Demak:** Dialog interaktif antara *Ki Wira (Penasihat Keraton)* dan *Retna Kencana muda* (`portrait_retna_muda.png`) dilengkapi pilihan pertanyaan seputar perbedaan label `FAKTA` vs `TRADISI`.
  2. **Eksplorasi 3 Arsip Sejarah (`+5 Poin` per arsip baru):** *Silsilah Retna Kencana*, *Keberagaman Versi Asal Pangeran Hadiri*, dan *Candrasengkala Penobatan 10 April 1549 (Trus Karya Tataning Bumi)*.
  3. **Tantangan 1A — Puzzle Kronologi Konflik Demak (`ChronologyPuzzle.gd`):** Pemain menyusun urutan 5 peristiwa sejarah pascawafatnya Sultan Trenggana hingga gugurnya Pangeran Hadiri; jawaban benar memberi `+10 Poin` + penjelasan historis, jawaban salah memberi `0 Poin` + umpan balik korektif & kesempatan mencoba lagi.
  4. **Tantangan 1B — Investigasi "Sejarah atau Mitos?" Bukit Danaraja (`TapaInvestigation.gd`):** Pemain menelaah 4 kartu bukti lintas sumber (Babad, Kritik Sejarawan Arkenas, Tafsir Zuhud/Tasawuf, Konteks Budaya Keraton Islam) secara simbolis tanpa visual sensitif, lalu memilih kesimpulan tafsir historis yang paling tepat.
  5. **Gerbang Penobatan 1549:** Terbuka setelah Tantangan 1A & 1B tuntas; memutar dialog penobatan (potret berganti ke `portrait_ratu.png`), memberikan bonus Misi Utama **`+30 Poin`**, menganugerahkan Lencana **Penyelidik Sejarah**, menyimpan progres otomatis, dan membuka akses ke Level 2.

### 2.5 Integrasi 22 Aset Visual Awal dari Anggota 3 (Diva Anggi)
Seluruh 32 berkas mentah hasil pembuatan UI/Asset Creator (berformat *RPG Maker MZ* + tilemap JSON) telah dianalisis, dibersihkan dari duplikasi/file tidak terpakai (seperti sprite *battle* dan gambar preview mentah), dirender ulang menjadi peta bersih tanpa NPC statis menempel, lalu diimpor resmi ke `Assets/` (total ukuran hanya **`510,39 KB`**):

| Kategori | Jumlah File | File Terintegrasi di `Assets/` | Spesifikasi & Penggunaan |
| :--- | :-: | :--- | :--- |
| **Potret Dialog** | 7 PNG | `portrait_retna_muda.png`, `portrait_ratu.png`, `portrait_sultan_trenggana.png`, `portrait_pangeran_hadiri.png`, `portrait_penasihat.png`, `portrait_utusan.png`, `portrait_laksamana.png` | `144×144` PNG transparan untuk panel `DialogueManager` & `MainMenu`. |
| **Spritesheet Karakter** | 8 PNG | `walk_retna_muda.png`, `walk_ratu.png`, `walk_sultan_trenggana.png`, `walk_pangeran_hadiri.png`, `walk_penasihat.png`, `walk_utusan.png`, `walk_prajurit.png`, `player_ratu.png` | `144×192` PNG (3×4 frame `48×48` untuk animasi 4 arah) + `48×48` fallback. |
| **Peta Latar Arena & Menu** | 4 PNG | `bg_level1.png`, `bg_level2.png`, `bg_level3.png`, `bg_menu.png` | `2304×768` PNG (skala `2160×720` scrolling) & `1280×720` PNG menu. |
| **Ikon Objek Arena** | 3 PNG | `icon_archive.png`, `icon_challenge.png`, `icon_gate.png` | `48×48` gulungan, `96×96` papan peta, `96×96` gapura Candi Bentar. |

---

## 3. Verifikasi & Pengujian Teknis Prototype Minggu 2

Untuk memastikan prototype stabil sebelum diuji secara manual oleh anggota tim lain, dua lapis pengujian otomatis telah dijalankan:

1. **Validasi Skema Data & Integritas Resource (`python Tests/validate_data.py`):**
   - **Hasil:** **407 checks PASSED, 0 errors**.
   - Memeriksa validitas UTF-8 seluruh 14 file JSON, keberadaan tag `FAKTA`/`TRADISI`/`FIKSI GAME` serta sitasi pada setiap konten, distribusi kunci jawaban kuis, dan validitas seluruh path `res://`.
2. **Pengujian Otomatis Godot 4.7.2 Headless (`Tests/TestRunner.tscn`):**
   - **Hasil:** **164 assertions PASSED, 0 FAILED, 0 ObjectDB leaks** (Exit code `0`).
   - Memverifikasi 12 binding InputMap (`device = -1`), aturan skor `+30/+10/+5/0`, save/load JSON, persistensi & reset misi, layering modal Pause (`layer 70`) di atas Challenge (`layer 45`), instansiasi seluruh 18 scene, serta alur logika mini-game.
3. **Ringkasan Perbaikan Bug Kritis Selama Pembangunan Prototype:**
   - **Perbaikan InputMap (`BUG-004`):** Mengubah `device: 16` menjadi `device: -1` (`ALL_DEVICES`) pada `project.godot` agar tombol keyboard standar (`WASD`/Panah/`E`/`ESC`/`Enter`) merespons normal.
   - **Perbaikan Layering Modal Pause (`BUG-005`):** Memindahkan Pause/Arsip/Petunjuk ke `ModalLayer` (`layer 70`) sehingga menekan `ESC` saat mini-game terbuka tidak menyebabkan *soft-lock*.
   - **Perbaikan Kebocoran Memori Audio (`BUG-007`):** Menambahkan pembersihan stream audio pada `AudioManager._exit_tree()` sehingga keluar aplikasi bersih (*0 ObjectDB leaks*).

---

## 4. Dokumentasi Tangkapan Layar (Screenshot Proses & Prototype)

> **Petunjuk Sebelum Ekspor ke PDF/Word:** Jalankan proyek di Godot 4.7.2 (`F5`), ambil 6 tangkapan layar berikut, simpan ke folder `docs/weekly_reports/screenshots_m2/`, lalu ganti placeholder di bawah (atau tempel langsung di Microsoft Word).

| No. | Nama File Target | Tampilan yang Wajib Di-screenshot | Keterangan untuk Laporan |
| :-: | :--- | :--- | :--- |
| 1 | `m2_01_godot_editor.png` | Workspace Godot 4.7.2 menampilkan struktur folder (`Assets/`, `Data/`, `Scenes/`, `Scripts/`) dan `Level1.tscn` terbuka. | Bukti setup lingkungan pengembangan & arsitektur proyek. |
| 2 | `m2_02_main_menu.png` | Tampilan *Main Menu* saat dijalankan (`F5`) dengan latar `bg_menu.png`, potret Ratu, dan tombol navigasi lengkap. | Bukti antarmuka menu utama & integrasi aset visual awal. |
| 3 | `m2_03_level1_eksplorasi.png` | Karakter *Retna Kencana muda* berjalan di peta scrolling Keraton Demak (`bg_level1.png`) bersama HUD skor & daftar misi. | Bukti mekanisme gerak 4 arah, kamera scrolling, & integrasi peta Anggi. |
| 4 | `m2_04_dialog_sumber.png` | Kotak dialog aktif antara *Ki Wira* / *Retna Kencana* dengan potret karakter dan badge label `FAKTA` / `TRADISI`. | Bukti sistem dialog berbasis JSON & transparansi sumber sejarah. |
| 5 | `m2_05_tantangan_level1.png` | Layar Tantangan 1A (*Puzzle Kronologi Demak*) atau Tantangan 1B (*Investigasi Danaraja*) saat menampilkan umpan balik. | Bukti integrasi unsur edukasi & sistem skor/umpan balik. |
| 6 | `m2_06_git_and_tests.png` | Tangkapan layar terminal hasil `validate_data.py` (407 checks) & `TestRunner.tscn` (164 passed) serta riwayat commit GitHub. | Bukti pengujian teknis otomatis & rekam jejak kontribusi Git. |

---

## 5. Kendala, Solusi & Koordinasi Tim

| No. | Kendala yang Dihadapi | Solusi Teknis yang Dilakukan | Tindak Lanjut / Koordinasi Tim |
| :-: | :--- | :--- | :--- |
| 1 | Aset mentah dari Anggi berformat *RPG Maker MZ* (sheet karakter memiliki area kosong besar & preview peta berisi NPC statis menempel). | Dibuat skrip ekstraksi presisi berbasis `Image` Godot untuk memotong potret `144×144`, walk sheet `144×192`, dan merender ulang tilemap JSON `2304×768` bersih tanpa NPC statis, lalu menambahkan `Camera2D` scrolling. | Koordinasi dengan Anggi untuk verifikasi visual di Godot Editor (Step 2). |
| 2 | Beberapa aset pelengkap (BGM/SFX `.ogg`, 3 ikon lencana `badge_*.png`, dan potret `portrait_sungging.png`) belum diserahkan di Minggu 2. | Sistem `AssetLoader` dan `AudioManager` menyediakan cadangan visual *Relief Mantingan* dan SFX sintetis sehingga game tetap 100% playable tanpa crash. | Daftar aset tersisa telah dicatat di `docs/01_handoff_spec_json_and_assets.md` untuk dipenuhi Anggi di Minggu 3. |
| 3 | Penyesuaian akurasi naskah dialog & kartu bukti sejarah dari 4 referensi. | Seluruh teks dipisah ke 14 file JSON (`Data/`) dengan validasi otomatis label sumber. | Koordinasi dengan Chika (Game Designer) untuk review dan finalisasi teks JSON di Minggu 3–4. |

---

## 6. Rencana Kerja Minggu 3 (Implementasi & Penyempurnaan Alpha)

1. **Uji Visual & Poles Menu Utama + Level 1 (Step 2):** Menyelaraskan posisi titik interaksi, batas jalan (`walk_bounds`), dan proporsi tampilan di Godot Editor bersama Anggi & Chika.
2. **Uji & Poles Level 2 (*Kejayaan Maritim Jepara* — Step 3):** Memverifikasi interaksi Pelabuhan Jepara (`bg_level2.png`), Simulasi Niaga *Commenda*, Diplomasi Johor/Hitu/Aceh, serta pemasangan `portrait_sungging.png` saat siap.
3. **Uji & Poles Level 3 (*Armada ke Malaka*) & Ending (Step 4):** Memverifikasi Pangkalan Armada (`bg_level3.png`), Strategi 1551 & 1574, Galeri Warisan, Evaluasi 10 Soal, serta Layar Ending.
4. **Integrasi Audio BGM/SFX & 3 Lencana Final:** Memasukkan file `.ogg` dan `badge_*.png` dari Anggi ke `Assets/` lalu menguji ulang seluruh sistem audio pada Desktop & Web.

---

## 7. Formulir Bukti Kontribusi Individu — Minggu 2 (Format Bagian 7.3 Panduan Tugas)

| Komponen | Isian Mahasiswa |
| :--- | :--- |
| **Nama dan NIM** | Ahmad Zuhri Fahrudin — `[Isi NIM]` |
| **Peran dalam kelompok** | Anggota 2 — Game Programmer & Developer |
| **Tugas utama** | Menyiapkan project & arsitektur Godot 4, mengimplementasikan mekanisme inti (gerak, kamera, interaksi, dialog JSON, misi, skor, save/load), antarmuka menu/HUD, prototype playable Level 1, serta integrasi aset visual awal dari Anggota 3. |
| **Pekerjaan yang telah diselesaikan** | 1. Implementasi 6 Autoload inti (`AssetLoader`, `GameManager`, `AudioManager`, `MissionManager`, `DialogueManager`, `SceneManager`).<br>2. Implementasi 6 layar UI wajib (`SplashScreen`, `MainMenu`, `InstructionsScreen`, `AboutScreen`, `LevelSelectScreen`, `GameplayHUD`).<br>3. Implementasi kit eksplorasi 2D (`PlayerController` animasi 4 arah + `Camera2D` scrolling, `BaseLevelArena`, `InteractableSpot`) & seluruh alur **Level 1 (*Putri dari Demak*)** termasuk 2 mini-game (`ChronologyPuzzle`, `TapaInvestigation`) dan 3 arsip.<br>4. Ekstraksi, pembersihan, dan integrasi 22 aset pixel-art & potret dari Anggi (`510,39 KB`) ke `Assets/`.<br>5. Pembangunan suite pengujian otomatis (`validate_data.py` & `TestRunner.tscn`) dan perbaikan 8 temuan bug teknis (`BUG-001` s.d. `BUG-008`). |
| **Hasil pekerjaan / luaran** | • Prototype game playable berbasis Godot 4.7.2 (Menu lengkap + Level 1 penuh beserta kerangka Level 2–3).<br>• 25 file GDScript, 18 file scene `.tscn`, 14 file data `.json`, dan 22 aset visual terintegrasi.<br>• Hasil uji otomatis: **407 checks valid (Python)** dan **164 assertions PASSED, 0 FAILED, 0 leaks (Godot Headless)**.<br>• Dokumentasi kontrak aset/JSON (`docs/01`), kredit aset & AI (`docs/02`), dan log pengujian/bug (`docs/03`). |
| **Kendala yang dihadapi** | Format aset awal masih dalam paket *RPG Maker MZ* (peta berisi NPC statis & sheet karakter menyisakan area transparan besar), temuan bug `InputMap device=16`, potensi *soft-lock* Pause di belakang mini-game, serta audio/lencana final belum tersedia di Minggu 2. |
| **Solusi yang dilakukan** | Membuat skrip ekstraksi aset bersih & merender ulang peta tilemap `2304×768` tanpa NPC statis, menerapkan kamera scrolling `2160×720`, memperbaiki `device=-1` & memindahkan modal HUD ke `layer 70`, serta mengaktifkan fallback visual/audio otomatis di `AssetLoader` & `AudioManager`. |
| **Bukti kontribusi (file, screenshot, commit, tautan)** | Repositori: `https://github.com/zorowush/GameRatuKalinyamat.git` (branch `main`)<br>Riwayat commit terkait hingga Minggu 2:<br>• `4652113` — `feat(fase-1): setup repo, struktur proyek, dokumentasi & kontrak tim (M1)`<br>• `455c6be` — `feat(fase-2): implementasi 6 autoload inti, tema Relief Mantingan, data dasar & UI navigasi`<br>• `ccdf0e6` — `feat(fase-3): kit eksplorasi 2D & implementasi penuh Level 1 Putri dari Demak (M2)`<br>• `f4ab25d` — `feat(fase-4): implementasi penuh Level 2 Kejayaan Maritim Jepara`<br>• `55b1749` — `feat(fase-5): implementasi penuh Level 3 Armada Malaka, Galeri Warisan, Kuis 10 Soal & Ending`<br>• `8a2591b` — `feat(fase-6): suite uji otomatis Python & Godot headless, export presets Web/Windows & bahan UAS`<br>• `09b1d99` — `fix(qa): perbaiki InputMap device=-1, soft-lock Pause, persistensi misi, 0 ObjectDB leak`<br>• `f66d332` — `feat(assets): integrasi 22 aset pixel art & potret Anggi, map scrolling 2160x720 & animasi jalan 4 arah` |
| **Refleksi pembelajaran** | Memisahkan konten sejarah ke file JSON dan menerapkan sistem fallback aset sejak awal membuat tim dapat bekerja paralel tanpa saling menunggu. Selain itu, pengujian otomatis sejak tahap prototype berhasil menemukan bug kritis (seperti `InputMap device` dan layering Pause) jauh sebelum pengujian manual oleh pengguna. |

---

## 8. Catatan Keterbukaan Penggunaan Aset & Alat Bantu AI

Sesuai ketentuan **Bagian 3.1 dan Bagian 11** pada dokumen *Tugas Proyek Pengembangan Game Edukasi*:
- **Aset Visual:** 22 file PNG karakter, peta latar, dan ikon objek di folder `Assets/` merupakan karya Anggota 3 (**Diva Anggi Wulan Maulida**) yang diintegrasikan pada tahap Minggu 2; ikon bawaan `icon.svg` berlisensi MIT (Godot Engine).
- **Alat Bantu AI:** Asisten AI pengkodean (*Antigravity AI Coding Assistant*) dimanfaatkan secara transparan untuk membantu penyusunan struktur modular GDScript, ekstraksi/pengolahan aset tilemap, skrip validasi/pengujian otomatis, serta perapian draf dokumentasi. Seluruh arsitektur, pengujian pada Godot 4.7.2, pengelolaan repositori GitHub, dan pemahaman cara kerja setiap skrip diverifikasi dan dipertanggungjawabkan langsung oleh mahasiswa (**Ahmad Zuhri Fahrudin**).
