# Kredit Aset, Referensi Sejarah & Keterbukaan Penggunaan AI

Dokumen ini mencatat seluruh sumber referensi sejarah, asal aset visual/audio/kode, serta transparansi penggunaan alat bantu AI sesuai ketentuan Mata Kuliah Game Programming.

---

## 1. Sumber Referensi Sejarah
| Kode | Referensi | Pemanfaatan di Game |
| :--- | :--- | :--- |
| **S1** | Chusnul Hayati, *"Ratu Kalinyamat: Ratu Jepara yang Pemberani"* (UNDIP) & Hayati dkk. (2000), *"Peranan Ratu Kalinyamat di Jepara pada Abad XVI"*. | Tahun penobatan 10 April 1549 (*Trus Karya Tataning Bumi*), sistem dagang *commenda*, 4 pelabuhan (Jepara, Juana, Rembang, Lasem), julukan Portugis Diego de Couto, diplomasi Johor/Hitu/Aceh, data ekspedisi 1551 & 1574, Masjid Mantingan 1559. |
| **S2** | Bambang Sulistyanto (2019), *"Ratu Kalinyamat: Sejarah atau Mitos?"* (Puslit Arkenas). | Analisis kritis perbedaan Babad vs catatan Portugis, pembahasan simbolis *tapa wuda asinjang rikma*, keberagaman versi asal Pangeran Hadirin, dan temuan arkeologis Benteng Kalinyamat & Mantingan. |
| **S3** | Sri Wintala Achmad (2020), *"Melacak Gerakan Perlawanan dan Laku Spiritualitas Ratu Kalinyamat"* (Araska). | Konteks konflik Demak (Pangeran Sekar, Sunan Prawata, Arya Penangsang, Hadiwijaya), nilai spiritualitas/zuhud, variasi tahun 1550, dan peran Sungging Badar Duwung (Tjie Wie Gwan). |
| **S4** | Ngatawi El-Zastrow (2020) FIN UNUSIA & Beni Jo (2023) Tirto.id. | Status penetapan resmi Ratu Kalinyamat sebagai Pahlawan Nasional Republik Indonesia (10 November 2023) untuk narasi epilog. |

---

## 2. Log Aset Visual, Audio & Font
| Aset | Sumber / Pembuat | Lisensi | Status |
| :--- | :--- | :--- | :--- |
| `icon.svg` | Template bawaan Godot Engine 4 | MIT License | Aktif |
| Tipografi Resmi (`Cinzel.ttf` - Natanael Gama, `Lora.ttf` & `Lora-Italic.ttf` - Cyreal, `PlusJakartaSans.ttf` - Tokotype Indonesia) | Google Fonts (Open Source) | SIL Open Font License 1.1 | **Terintegrasi** (`Assets/Fonts/`, 4 file) |
| Potret Karakter (`portrait_retna_muda.png`, `portrait_ratu.png`, `portrait_sultan_trenggana.png`, `portrait_pangeran_hadiri.png`, `portrait_penasihat.png`, `portrait_utusan.png`, `portrait_laksamana.png`, `portrait_sungging.png`) | Tim Pengembang & UI/Asset Creator (Diva Anggi Wulan Maulida) | Karya Orisinal & Aset Tim | **Terintegrasi** (`Assets/Characters/`, 8 file) |
| Spritesheet Animasi Jalan 4 Arah (`walk_retna_muda.png`, `walk_ratu.png`, `walk_sultan_trenggana.png`, `walk_pangeran_hadiri.png`, `walk_penasihat.png`, `walk_utusan.png`, `walk_prajurit.png`, `walk_sungging.png`, `walk_warga.png`, `player_ratu.png`) | Tim Pengembang & UI/Asset Creator (Diva Anggi Wulan Maulida) | Karya Orisinal & Aset Tim | **Terintegrasi** (`Assets/Characters/`, 10 file) |
| Peta Arena Top-Down Level 1-3 (`map_level1_keraton.png` `1024x819` x `2.0`, `map_level2_pelabuhan.png` `1024x819` x `2.0`, `map_level3_malaka.png` `1200x896` x `1.75`) | Desain & Pembaruan Tim Pengembang (bersih tanpa simbol salib pada benteng/kapal) | Aset Non-Komersial Tugas Kuliah | **Terintegrasi** (`Assets/Environments/`) |
| Tilemap Navigasi & Kolisi (`Assets/UI/map_grid_tiles.png` `96x24` & `Resources/Tilesets/map_collision_tileset.tres`) | Ahmad Zuhri Fahrudin (Programmer) | Karya Tim (MIT) | **Terintegrasi** (`TileMapLayer` `MapGridLayer` `24x24`) |
| Paket UI & Ilustrasi Main Menu / Splash / Opening Cutscene (27 PNG di `Assets/UI/MainMenu/`: `bg_demak_senja.png`, `logo_jejak_sang_ratu.png`, `lambang_teratai.png`, `bangunan_keraton.png`, `bangunan_pendopo.png`, `bangunan_masjid_tajug.png`, `kapal_jong_layar_tanja.png`, `perahu_layar_tanja.png`, `dekorasi_dermaga_kayu.png`, `bendera_panji_teratai.png`, `keris_dekoratif.png`, `ukiran_sudut_jawa.png`, `border_batik_kawung.png`, `motif_gelombang_laut.png`, `panel_kayu.png`, `frame_emas_transparan.png`, `pohon_kelapa.png`, `vegetasi_daun_tropis.png`, `btn_hex_jade.png`, 4 tombol, 4 ikon) | Diva Anggi Wulan Maulida (UI/Asset Creator) | Karya Orisinal Tim | **Terintegrasi** (`Assets/UI/MainMenu/`, 27 file) |
| Lencana Penghargaan (`badge_penyelidik.png`, `badge_ratu_bandar.png`, `badge_kranige_dame.png`) | Tim Pengembang (`Assets/UI/`, gaya medali emas bergilir seragam v7) | Aset Non-Komersial Tugas Kuliah | **Terintegrasi** (`Assets/UI/`, 3 file) |
| Ilustrasi Full-Art Opening Cutscene (4 JPG `1280x720` di `Assets/Cutscenes/`: `cutscene_01_jepara.jpg`, `cutscene_02_demak.jpg`, `cutscene_03_danaraja.jpg`, `cutscene_04_armada.jpg`) | Tim Pengembang / Ilustrasi Buku Sejarah Nusantara Abad XVI | Aset Non-Komersial Tugas Kuliah | **Terintegrasi** (`OpeningCutscene.gd` 4 babak) |
| Peta Portolan Kartografi Nusantara (`Assets/UI/map_nusantara_vintage.png` `1280x720`) | Tim Pengembang / Kartografi Nusantara Abad XVI | Aset Non-Komersial Tugas Kuliah | **Terintegrasi** (`NusantaraMapWidget.gd` 2A & 3A) |
| Galeri Foto & Rekonstruksi Warisan Sejarah (6 JPG `800x450` di `Assets/Heritage/`: `heritage_masjid_mantingan_1559.jpg`, `heritage_masjid_mantingan_foto.jpg`, `heritage_masjid_mantingan_dinding.jpg`, `heritage_ukir_jepara.jpg`, `heritage_relief_mantingan.jpg`, `heritage_benteng_kalinyamat.jpg`) | Dokumentasi & Kurasi Tim Pengembang | Aset Dokumentasi Sejarah & Edukasi | **Terintegrasi** (`HeritageQuizGame.gd` 3B) |
| Ikon Objek Arena (`icon_archive.png`, `icon_challenge.png`, `icon_gate.png`) | Diva Anggi Wulan Maulida & Tim Pengembang | Karya Orisinal Tim | **Terintegrasi** (`Assets/Objects/`, 3 file) |
| Musik Latar (BGM: 6 trek OGG Vorbis 112 kbps di `Assets/Audio/BGM/`: `bgm_menu.ogg`, `bgm_level1.ogg`, `bgm_cutscene.ogg`, `bgm_penobatan.ogg`, `bgm_level2.ogg`, `bgm_ending.ogg`) | Tim Pengembang | Aset Non-Komersial Tugas Kuliah | **Terintegrasi** (`Assets/Audio/BGM/`, 6 file OGG) |
| Efek Suara (SFX) & Slider Volume BGM/SFX (`SettingsDrawer.gd` & `AudioManager.gd`) | SFX prosedural pentatonik Jawa (`AudioStreamWAV`) & audio bus `BGM`/`SFX` via `Scripts/Autoload/AudioManager.gd` | Karya Tim (MIT) | **Aktif** (folder `Assets/Audio/SFX/` siap diisi OGG kustom bila diperlukan) |

---

## 3. Keterbukaan Penggunaan Alat Bantu AI (AI Disclosure)
Sesuai etika akademik proyek PjBL, tim mencatat penggunaan alat bantu AI (**Antigravity AI Coding Assistant** & alat generasi visual berbasis AI untuk pembaruan peta/ikon/karakter) secara transparan:
- **Ruang Lingkup Bantuan AI:**
  - Membantu perancangan arsitektur modular Godot 4 (Autoloads, pola Scene-Data separation, sistem `TileMapLayer` + `AStarGrid2D` + `Polygon2D` Y-Sort).
  - Membantu penulisan dan refaktorisasi skrip GDScript (`32` skrip), struktur `.tscn` (`20` scene), format `Data/*.json` (`16` file berbasis ringkasan 4 referensi mahasiswa), suite validasi otomatis (`Tests/validate_data.py` & `Tests/run_godot_tests.gd`), serta penyusunan draf dokumentasi teknis.
  - Membantu pembaruan/ekstraksi sejumlah aset grafis pendukung (peta top-down pixel-art bebas simbol salib, peta portolan Nusantara Abad XVI `map_nusantara_vintage.png`, 4 ilustrasi sinematik `Assets/Cutscenes/`, 2 medali lencana bergilir emas `badge_penyelidik.png` & `badge_ratu_bandar.png`, serta potret `portrait_sungging.png`) agar konsisten dengan gaya visual proyek.
- **Peran & Verifikasi Mahasiswa (Ahmad Zuhri Fahrudin - Programmer):**
  - Menentukan arsitektur final, aturan skor (`+30/+35/+10/+5/0`), skenario edukasi, dan kontrak integrasi bersama anggota tim (Chika & Diva Anggi).
  - Menjalankan, memeriksa, serta memverifikasi langsung kode dan aset di Godot Engine 4.7.2, mengaudit hasil pengujian otomatis (`721` checks Python + `392` assertions Godot headless), melakukan ekspor build Windows/Web, serta mengelola repositori GitHub agar alur kode dapat dipertanggungjawabkan pada presentasi UAS.
- **Catatan Keaslian Konten Sejarah:** Seluruh materi sejarah disusun berdasarkan 4 sumber referensi ilmiah/jurnalistik yang telah disiapkan tim (S1-S4) dan diberi penanda `FAKTA`, `TRADISI`, atau `FIKSI GAME` agar tidak terjadi klaim historis keliru.
