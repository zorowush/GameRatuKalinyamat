# Formulir Bukti Kontribusi Individu & Pembagian Peran (Bagian 7.1 & 7.3)

- **Judul Proyek:** Jejak Sang Ratu: Kejayaan Jepara (Godot Engine 4.7.2)
- **Repositori GitHub:** `https://github.com/zorowush/GameRatuKalinyamat.git` (branch `main`)
- **Mata Kuliah / Dosen Pengampu:** Game Programming (Semester 5) / A. Faiq Abror

> **Catatan Pengisian NIM:** Kolom `[Isi NIM]` pada tabel dan formulir di bawah siap dilengkapi oleh masing-masing anggota kelompok sebelum kompilasi akhir laporan PDF.

---

## Bagian 7.1 - Tabel Identitas dan Pembagian Peran

| No. | NIM / Nama Mahasiswa | Peran | Tanggung Jawab Utama |
| :---: | :--- | :--- | :--- |
| 1 | `[Isi NIM]` / **Chika Anggraini** | Game Designer / Project Manager | Konsep game, riset sumber sejarah (`S1-S4`), GDD, storyboard, flowchart, naskah JSON (`Data/`), koordinasi tim, BAB I-II |
| 2 | `[Isi NIM]` / **Ahmad Zuhri Fahrudin** | Game Programmer / Developer | Setup engine Godot 4.7.2, arsitektur autoload & skrip, sistem map 2D modular & 7 mini-game, sistem skor/save, pengujian otomatis, build Windows/Web, BAB III (3.1, 3.2, 3.5-3.7), Lampiran 5 & 7 |
| 3 | `[Isi NIM]` / **Diva Anggi Wulan Maulida** | UI/UX Designer / Asset Creator / Tester | Desain UI/UX Figma, pembuatan & penyetoran aset grafis/karakter/menu/audio (`Assets/`), pengujian manual 6 skenario & verifikasi tampilan, slide PPT, video demonstrasi, BAB III (3.3, 3.4, 3.8), BAB IV |

---

## Bagian 7.3 - Formulir Bukti Kontribusi Individu

### 1. Formulir Anggota 1 - Chika Anggraini (Game Designer / Project Manager)

| Komponen | Isian Mahasiswa |
| :--- | :--- |
| **Nama dan NIM** | Chika Anggraini / `[Isi NIM]` |
| **Peran dalam kelompok** | Game Designer / Project Manager |
| **Tugas utama** | Perancangan konsep edukasi sejarah, GDD, storyboard, flowchart, verifikasi keakuratan sumber sejarah (`S1-S4`), penulisan & penyuntingan data konten (`Data/*.json`), serta penyusunan BAB I dan BAB II laporan akhir. |
| **Pekerjaan yang telah diselesaikan** | - Menyusun ruang lingkup konsep 3 level perjuangan Ratu Kalinyamat dan aturan label sumber (`FAKTA`, `TRADISI`, `FIKSI GAME`).<br>- Menyiapkan GDD, struktur alur misi, dialog, arsip sejarah (9 catatan), materi tantangan 1A-3B (termasuk Bongkar Muat Rempah 2C), dan Evaluasi 10 Soal bersama Programmer.<br>- Memastikan kepatuhan sensitivitas sejarah (penyajian simbolis *tapa wuda* dan objektivitas Ekspedisi Malaka 1551 & 1574). |
| **Hasil pekerjaan/luaran** | Dokumen kontrak konsep (`docs/00_project_charter_and_scope.md`), rincian konten `16` berkas JSON di `Data/`, bahan GDD, serta draf laporan BAB I & BAB II. |
| **Kendala yang dihadapi** | Menyelaraskan perbedaan penanggalan dan versi sumber sejarah (Babad Tanah Jawi vs catatan Portugis/arkeologi) serta meringkas naskah dialog agar mudah dibaca di layar game. |
| **Solusi yang dilakukan** | Mengklasifikasikan setiap materi dengan label sumber (`FAKTA`, `TRADISI`, `FIKSI GAME`), menampilkan perdebatan sejarawan secara objektif di Tantangan 1B, serta memadatkan dialog sesuai struktur JSON. |
| **Bukti kontribusi (file, screenshot, commit, tautan)** | Direktori `Data/Dialogues/*.json`, `Data/Historical_Data/*.json`, `Data/Missions/missions.json`, `docs/00_project_charter_and_scope.md`, serta `docs/02_asset_and_ai_credits.md` (Daftar `S1-S4`). `[Tambahkan tautan GDD/laporan BAB I-II]` |
| **Refleksi pembelajaran** | Memahami proses menerjemahkan riset sejarah multi-referensi ke dalam struktur mekanik game edukasi dan skema data JSON yang terpisah dari kode program. |

---

### 2. Formulir Anggota 2 - Ahmad Zuhri Fahrudin (Game Programmer / Developer)

| Komponen | Isian Mahasiswa |
| :--- | :--- |
| **Nama dan NIM** | Ahmad Zuhri Fahrudin / `[Isi NIM]` |
| **Peran dalam kelompok** | Game Programmer / Developer |
| **Tugas utama** | Merancang arsitektur Godot 4.7.2, mengimplementasikan seluruh mekanisme inti (`6` autoload, `32` skrip GDScript, `20` scene `.tscn`, `7` mini-game), sistem save/skor, pengujian otomatis, dan ekspor build rilis Windows & Web HTML5. |
| **Pekerjaan yang telah diselesaikan** | - Setup repositori GitHub, InputMap (`WASD`/Panah/`Shift`/`E`/`M`/`ESC`), dan 6 Autoload inti (`AssetLoader`, `GameManager`, `AudioManager`, `MissionManager`, `DialogueManager`, `SceneManager`).<br>- Mengimplementasikan eksplorasi Level 1-3 dengan arsitektur **Hybrid 2D Modular** (`TileMapLayer` `MapGridLayer` `24x24`, `AStarGrid2D`, `Polygon2D` `MapProps` Y-Sort + fade `0.48`, `MapLivingFX`, `AmbientNPC`), `PlayerController` (`195 px/s` walk & `275 px/s` Shift sprint), Menu Hamburger `SettingsDrawer` (slider BGM/SFX `0-100%`, Progres Permainan, + kontrol sentuh HP), `OpeningCutscene` sinematik full-art 4 babak (efek Ken Burns + crossfade), serta `NusantaraMapWidget` dengan peta portolan Abad XVI (`map_nusantara_vintage.png`).<br>- Mengimplementasikan **7 mini-game**: `ChronologyPuzzle` (Drag & Drop + tukar sentuh), `TapaInvestigation`, `CommendaTradeGame` (2A peta Nusantara), `DiplomacyGame`, `SpiceCatchGame` (layar briefing awal + hitung mundur `+35`), `ExpeditionStrategyGame` (peta Selat Malaka + 5 tahap Dewan Perang), dan `HeritageQuizGame` (6 foto/rekonstruksi nyata + Evaluasi 10 Soal), konversi BGM ke OGG Vorbis, serta penyeragaman 3 medali emas penghargaan.<br>- Menyusun suite validasi `Tests/validate_data.py` (`721` checks) dan `Tests/TestRunner.tscn` (`392` assertions across `16` suites), memperbaiki `BUG-001` s.d. `BUG-014`, serta mengekspor build rilis `JejakSangRatu.exe` (`134,29 MiB`) dan Web HTML5 (`68,18 MiB`). |
| **Hasil pekerjaan/luaran** | Repositori lengkap di `https://github.com/zorowush/GameRatuKalinyamat.git`, build `Windows Desktop (.exe)` & `Web (HTML5)`, suite pengujian otomatis (`721` checks + `392` assertions), serta draf `BAB III` Programmer & `Lampiran 5`. |
| **Kendala yang dihadapi** | Konflik layering Pause Menu vs Mini-Game, event InputMap `device:16` di headless Godot 4.7.2, peta gambar datar awal yang tertimpa pemain, dan munculnya `.import` di folder `builds/web/` sebelum `.gdignore` ditambahkan. |
| **Solusi yang dilakukan** | Memindahkan overlay HUD ke `ModalLayer` (`layer = 70`), menyetel `device = -1` di `project.godot`, memigrasikan Level 1-3 ke `TileMapLayer` + `AStarGrid2D` + `Polygon2D` `MapProps` Y-Sort (`59d75b8`), serta menambahkan `builds/.gdignore` sebelum ekspor final. |
| **Bukti kontribusi (file, screenshot, commit, tautan)** | Lihat tabel **Riwayat Commit Teknis per Fase** di bawah pada repositori `https://github.com/zorowush/GameRatuKalinyamat.git`, berkas `Scripts/*.gd`, `Scenes/*.tscn`, `Tests/`, serta `docs/03` s.d. `docs/05`. |
| **Refleksi pembelajaran** | Memperoleh pengalaman langsung membangun arsitektur data-driven Godot 4, memisahkan konten JSON dari logika skrip, menerapkan *automated regression testing* di engine game, serta menangani optimasi build lintas Windows Desktop dan Web HTML5 single-thread. |

#### Riwayat Commit Teknis Ahmad Zuhri Fahrudin (Verified `git log main`)
| Fase / Pembaruan | Lingkup Pekerjaan | Bukti Commit |
| :--- | :--- | :--- |
| **Fase 1 (M1)** | Setup proyek Godot 4.7.2, Input Map, `.gitignore`, struktur folder, `README.md`, kontrak tim (`docs/00`-`03`) & laporan Minggu 1 | `4652113` |
| **Fase 2 (M2 Awal)** | Implementasi 6 Autoload Inti, tema visual, & 6 layar UI navigasi | `455c6be` |
| **Fase 3 (M2 Akhir)** | Kit eksplorasi 2D reusable & implementasi Level 1 (*Putri dari Demak*: 1A Kronologi & 1B Investigasi *Tapa Wuda*) | `ccdf0e6` |
| **Fase 4 (M3 Bag. 1)** | Implementasi Level 2 (*Kejayaan Maritim Jepara*: 4 JSON, 2A Niaga *Commenda* & 2B Diplomasi) | `f4ab25d` |
| **Fase 5 (M3 Bag. 2)** | Implementasi Level 3 (*Armada ke Malaka*: 3A Ekspedisi, 3B Galeri Warisan & Evaluasi 10 Soal, serta Layar Ending 2023) | `55b1749` |
| **Fase 6 (M4)** | Suite validasi otomatis (`Tests/validate_data.py` & `Tests/TestRunner.tscn`), perbaikan `BUG-001` s.d. `BUG-008`, `export_presets.cfg`, panduan build/deploy & bahan UAS | `8a2591b`, `09b1d99` |
| **Integrasi Aset & UI Lontar (v1-v2)** | Integrasi 22 aset karakter/map Anggi, 26+1 aset Main Menu Demak Senja, `OpeningCutscene`, 4 font SIL OFL, Manuskrip Lontar, 6 BGM MP3, dan `NusantaraMapWidget` | `f66d332`, `d56521c`, `f25c594`, `78070b6`, `b20430d` |
| **Revisi Desain, Editor & Bug Sprint (v3-v4)** | Perbaikan kontras `CheckBox` & posisi kapal/pohon (`42f7a34`), konversi `MainMenu`/`SplashScreen`/`Level1-3` ke `.tscn` visual (`3fb39c2`), peta top-down & kompas (`4b3865e`), pembaruan peta HD-2D & `SpiceCatchGame` 2C (`544edd3`), perbaikan regresi challenge/HUD (`11034e2`), Hamburger `SettingsDrawer` + slider BGM/SFX (`63915db`), pembaruan `README.md` (`02a8486`), & penyeimbangan kecepatan `195/275 px/s` (`c1c54da`) | `42f7a34` s.d. `c1c54da` |
| **Map Hybrid 2D Modular & Rilis Final (v5)** | Dokumen desain & rencana map (`c69fe64`), migrasi Level 1-3 ke `TileMapLayer` `MapGridLayer` (`24x24`) + `AStarGrid2D` + `Polygon2D` `MapProps` Y-Sort (`59d75b8`), serta Trailer Video MP4 & build rilis v5 (`eba1485`) | `c69fe64`, `59d75b8`, `eba1485` |
| **Revisi Final UX, Peta Portolan & Aset Nyata (v6)** | Pembersihan UI Splash/Menu/About/Dialog, *Drag & Drop* 1A, penyeragaman *"Pangeran Hadirin"*, peta portolan Nusantara 2A & Selat Malaka 3A, layar briefing 2C, 6 foto warisan nyata 3B, konversi BGM ke OGG Vorbis, sorotan objektif `is_primary_objective`, perbaikan `BUG-014`, serta build & uji `[16/16]` (`379 PASSED`) | `bfb3321` |
| **Redesain Cutscene Sinematik & Medali Emas (v7)** | Pembuatan 4 lukisan storybook penuh `1280x720` (`Assets/Cutscenes/cutscene_0*.jpg`), perombakan `OpeningCutscene.gd` & `opening_cutscene.json` (Ken Burns + crossfade + UI bersih), pembaruan medali emas `badge_penyelidik.png` & `badge_ratu_bandar.png`, serta uji `721` checks / `392 PASSED` & re-export rilis v7 | Branch `main` (v7) |

---

### 3. Formulir Anggota 3 - Diva Anggi Wulan Maulida (UI/UX Designer / Asset Creator / Tester)

| Komponen | Isian Mahasiswa |
| :--- | :--- |
| **Nama dan NIM** | Diva Anggi Wulan Maulida / `[Isi NIM]` |
| **Peran dalam kelompok** | UI/UX Designer / Asset Creator / Tester |
| **Tugas utama** | Perancangan UI/UX Figma & referensi desain, pembuatan aset karakter/UI/menu/ikon (`Assets/`), pengujian manual 6 skenario & pencatatan tampilan, penyusunan materi BAB III (3.3, 3.4, 3.8) & BAB IV, serta video demonstrasi & slide presentasi. |
| **Pekerjaan yang telah diselesaikan** | - Menyusun desain antarmuka (*Main Menu Demak Senja*, tombol, border batik kawung, ukiran sudut Jawa, ikon panel) di `Assets/UI/MainMenu/` (`27` berkas PNG).<br>- Membuat aset karakter spritesheet jalan 4 arah dan potret tokoh (`Assets/Characters/`), serta ikon objek arena (`icon_archive.png`, `icon_challenge.png`, `icon_gate.png`).<br>- Menguji keterbacaan visual, kontras warna teks perkamen, penataan Menu Utama, posisi elemen visual, serta menyiapkan bahan evaluasi visual bersama tim. |
| **Hasil pekerjaan/luaran** | Paket aset visual di `Assets/UI/MainMenu/`, `Assets/Characters/`, `Assets/Objects/`, `docs/design_refs/`, catatan uji tampilan, serta draf bagian laporan UI/UX, aset, dan pengujian (`BAB III 3.3/3.4/3.8` & `BAB IV`). |
| **Kendala yang dihadapi** | Ukuran resolusi awal sejumlah berkas mentah dan perbedaan rasio skala antara ilustrasi Menu Utama dengan kanvas `1280x720`, serta penyelarasan tata letak kontras warna teks pada latar lontar. |
| **Solusi yang dilakukan** | Mengekstrak ulang berkas bersih sesuai standar ukuran yang mudah diskalakan Godot, memisahkan elemen dekoratif ke `.tscn` tereditabel, serta menguji ulang komposisi UI berkolaborasi dengan Programmer. |
| **Bukti kontribusi (file, screenshot, commit, tautan)** | Direktori `Assets/UI/MainMenu/`, `Assets/Characters/`, `Assets/Objects/`, `docs/design_refs/`, commit integrasi aset `f66d332` & `d56521c`, serta `docs/02_asset_and_ai_credits.md`. `[Tambahkan tautan Figma, video demo, & slide PPT]` |
| **Refleksi pembelajaran** | Memahami alur integrasi aset desain UI/2D ke dalam pipeline Godot Engine 4, pentingnya standar dimensi sprite/tile, serta kolaborasi iteratif antara desainer, pembuat aset, dan programmer melalui umpan balik uji visual. |

---

## Pernyataan Pemahaman Tim
Seluruh anggota kelompok memahami rancangan konten sejarah, mekanisme permainan, dan kode/aset pada porsi tanggung jawab masing-masing serta siap mempresentasikan dan mendemonstrasikan hasil karya **Jejak Sang Ratu: Kejayaan Jepara** pada evaluasi UAS.
