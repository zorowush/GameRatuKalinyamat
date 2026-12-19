![Jejak Sang Ratu: Kejayaan Jepara - Prolog Armada Ratu Kalinyamat](Assets/Cutscenes/cutscene_04_armada.jpg)

<div align="center">

# Jejak Sang Ratu: Kejayaan Jepara

Game edukasi sejarah 2D berbasis **Godot Engine 4.7.2 (GL Compatibility)** yang mengangkat kisah perjuangan, kepemimpinan maritim, seni ukir Mantingan, dan keteladanan **Ratu Kalinyamat** (Retna Kencana), penguasa Jepara abad ke-16 dan Pahlawan Nasional RI (ditetapkan 10 November 2023).

[![Play Online](https://img.shields.io/badge/Main_Online-GitHub_Pages-1B6A42?style=for-the-badge)](https://zorowush.github.io/GameRatuKalinyamat/)
[![Godot Engine](https://img.shields.io/badge/Godot-4.7.2_Stable-478CBF?style=for-the-badge)](https://godotengine.org/)
[![Code License: MIT](https://img.shields.io/badge/Kode-MIT_License-D9B25F?style=for-the-badge)](LICENSE)
[![Assets License: CC BY-NC-SA 4.0](https://img.shields.io/badge/Aset-CC_BY--NC--SA_4.0-8C4A27?style=for-the-badge)](LICENSE)

[**Buka Halaman Info & SEO**](https://zorowush.github.io/GameRatuKalinyamat/) | [**Langsung Main di Browser (`/play/`)**](https://zorowush.github.io/GameRatuKalinyamat/play/) | [**Panduan Menjalankan**](CARA_MENJALANKAN.md)

</div>

---

## Anggota Tim & Pembagian Tugas

| Nama | Peran | Tanggung Jawab Utama |
| :--- | :--- | :--- |
| **Chika Anggraini** | Game Designer & Project Manager | Konsep game, riset sejarah, GDD, storyboard, flowchart, naskah JSON (`Data/`), koordinasi tim, BAB I-II |
| **Ahmad Zuhri Fahrudin** | Game Programmer & Developer | Setup engine, arsitektur kode & autoload, gameplay 3 level, mini-game, sistem skor/save, pengujian otomatis, build Web & Windows, BAB III (3.1, 3.2, 3.5-3.7), Lampiran 5 & 7 |
| **Diva Anggi Wulan Maulida** | UI/UX Designer, Asset Creator & Tester | Desain UI/UX Figma, aset visual & audio (`Assets/`), pengujian manual 6 skenario & tabel bug, video demo, PPT, BAB III (3.3, 3.4, 3.8), BAB IV |

---

## Ringkasan Gameplay & Fitur Utama

- **Gaya Permainan:** Eksplorasi top-down 2D RPG (`WASD`/Panah, klik lantai dengan pathfinding `AStarGrid2D`, atau Kontrol Sentuh HP) + Dialog Historis bergaya Manuskrip Lontar + **7 Tantangan Edukatif** (termasuk arkade Bongkar Muat Rempah dan Evaluasi Akhir 10 Soal).
- **Transparansi Sumber Sejarah:** Setiap dialog, kartu bukti, dan catatan arsip diberi label jelas:
  - `FAKTA`: Fakta sejarah berbasis sumber multi-referensi.
  - `TRADISI`: Babad, cerita rakyat, atau tradisi lisan.
  - `FIKSI GAME`: Tokoh pembantu atau narasi pemandu permainan.
- **3 Level Utama (Map HD-2D, Y-Sorting, Efek Hidup & Peta Mini `[M]`):**
  1. **Level 1 (Putri dari Demak):** Keraton Demak & Bukit Danaraja (simbolis). Tantangan 1A: Puzzle Kronologi 5 peristiwa (*Drag & Drop* kartu); Tantangan 1B: Investigasi "Sejarah atau Mitos?" (*Tapa Wuda*). Lencana: **Penyelidik Sejarah**.
  2. **Level 2 (Kejayaan Maritim Jepara):** Pelabuhan & Galangan Kapal Jepara. Tantangan 2A: Simulasi Niaga *Commenda* 4 pelabuhan di atas Peta Portolan Nusantara (6 giliran); Tantangan 2B: Simulasi Diplomasi Nusantara (Johor 1550, Hitu 1565, Aceh 1573); Tantangan 2C: Bongkar Muat Rempah (arkade dengan layar briefing & hitung mundur menampung rempah jatuh di dermaga). Lencana: **Ratu Bandar**.
  3. **Level 3 (Armada ke Malaka):** Pesisir & Benteng Malaka. Tantangan 3A: Strategi & Refleksi Objektif Ekspedisi Malaka 1551 & 1574 (Peta Selat Malaka + 5 babak Dewan Perang); Tantangan 3B: Galeri Warisan dengan 6 foto/rekonstruksi nyata (Masjid Mantingan 1559, Seni Ukir Jepara, Benteng Kalinyamat) + Evaluasi 10 Soal & Epilog. Lencana: **De Kranige Dame** (skor kuis >= 70%).
- **Sistem Skor:** Misi Utama selesai `+30` | Tantangan/Puzzle/Kuis benar `+10` | Bongkar Muat Rempah (2C) `+35` | Temuan Arsip Sejarah `+5` (9 arsip total) | Jawaban salah `0` (disertai umpan balik korektif & opsi coba lagi).
- **Menu Hamburger Side Drawer & Pengaturan Audio:** Tombol tunggal `Menu` di Menu Utama dan HUD Gameplay membuka panel samping kanan dengan slider terpisah `Musik Latar (BGM)` (`0-100%`) dan `Efek Suara (SFX)` (`0-100%`), toggle cepat `Suara: Aktif/Bisu`, `Mode Layar: Layar Penuh/Jendela`, `Kontrol Sentuh HP: ON/OFF`, kartu ringkasan **Progres Permainan**, serta aksi kontekstual.
- **Visual, Audio & Penyimpanan:** Palet Hijau Keraton, Emas & Lontar; font SIL OFL (`Cinzel`, `Lora`, `Plus Jakarta Sans`) ber-fallback Web 0 glyph kotak; ikon & boot splash resmi (`app_icon.png`, `boot_splash.png`); **4 ilustrasi sinematik full-art 16:9 Opening Cutscene** (efek *Ken Burns* + crossfade); **3 medali penghargaan berukir emas seragam**; 4 peta **Lossless Ultra-HD** (`allow_hidpi=true` + Smart DPR cap `2.0x` di Web/HP) + 6 foto/rekonstruksi warisan + sprite karakter 4 arah; **Sistem Audio Dinamis v11** (`8` BGM OGG Vorbis seamless loop `-16 LUFS` termasuk musik khusus Level 3 Armada Malaka & Mini-Game 2C Bongkar Muat Rempah, `3` loop ambient lokasi, `default_bus_layout.tres`, Dual-Deck A/B Crossfade, Low-Pass Dynamic Ducking, & 6-channel SFX Pool); save/load otomatis pada `user://save_data.json` (Windows Desktop & Web HTML5).

---

## Kontrol Permainan

- **Desktop:**
  - `WASD` / tombol Panah atau klik lantai arena: menggerakkan karakter (tahan `Shift` untuk jalan cepat).
  - `E` atau klik ikon objek/NPC: berinteraksi dengan NPC, arsip, tantangan, dan gerbang.
  - `M` atau klik `Peta [M]`: membuka atau menutup peta mini.
  - `ESC` atau klik tombol `Menu`: membuka/menutup Menu Hamburger & menjeda permainan.
- **Layar Sentuh / HP:**
  - Aktifkan `Kontrol Sentuh HP: ON` di dalam Menu Hamburger untuk menampilkan Virtual Analog Pad di kiri bawah dan tombol `[E] Aksi` di kanan bawah.

---

## Struktur Proyek

```text
GameRatuKalinyamat/
├── Assets/              # Audio (8 BGM OGG seamless + 3 Ambient), Characters, Cutscenes (4 lukisan 16:9), Environments (3 map HD-2D), Fonts (SIL OFL), Heritage (6 foto nyata), Objects, UI (ikon/splash resmi, peta portolan & medali emas)
├── Data/                # Konten JSON terpisah dari kode (Dialogues, Historical_Data, Missions)
├── Resources/           # Shader pixel_crisp.gdshader & TileSet map_collision_tileset.tres
├── Scenes/              # 20 scene Godot (.tscn): Main, UI, Characters, Interactables, Challenges, Levels
├── Scripts/             # Skrip GDScript: Arcade, Autoload, Missions, Player, Puzzle, Strategy, Systems, Tools, UI
├── Tests/               # validate_data.py (validasi JSON/struktur), TestRunner.tscn / run_godot_tests.gd, & TrailerDirector
├── docs/                # Dokumentasi proyek, handoff, log bug, panduan build/deploy, laporan mingguan, draft BAB III
├── LICENSE              # Dual-License: MIT (kode) & CC BY-NC-SA 4.0 (aset visual, audio, naskah)
├── CARA_MENJALANKAN.md  # Panduan cepat menjalankan proyek untuk anggota tim
├── default_bus_layout.tres # Konfigurasi 4 audio bus (Master, BGM + LowPassFilter, Ambience, SFX)
├── project.godot        # Konfigurasi Godot 4.7.2 (1280x720, GL Compatibility, HiDPI, Input Map, Autoloads)
└── export_presets.cfg   # Preset export Windows Desktop (.exe) & Web (HTML5 single-thread)
```

---

## Cara Menjalankan, Menguji & Sinkronisasi Tim

1. **Sinkronisasi GitHub:**
   ```powershell
   git clone https://github.com/zorowush/GameRatuKalinyamat.git
   # atau untuk mengambil pembaruan terbaru:
   git pull origin main
   ```
2. **Membuka di Godot Engine 4.7.2 (GL Compatibility):**
   - Buka Godot Engine -> *Import* -> pilih `project.godot` -> tunggu proses impor aset selesai -> jalankan (`F5`).
   - Lihat juga panduan ringkas di [CARA_MENJALANKAN.md](CARA_MENJALANKAN.md) serta panduan ekspor di [docs/04_build_and_deploy_guide.md](docs/04_build_and_deploy_guide.md).
3. **Menjalankan Validasi Data Otomatis (Python 3):**
   ```powershell
   python Tests/validate_data.py
   ```
   (Memeriksa konsistensi JSON, jalur aset, struktur data, ikon/splash resmi, pengaturan Ultra-HD, bus audio + 8 BGM + 3 Ambient, dan cakupan glyph font TTF sebanyak **753 checks**).
4. **Menjalankan Pengujian Headless Godot (Unit Logic + Verifikasi Scene & Mini-Game):**
   ```powershell
   & "D:\Game Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . res://Tests/TestRunner.tscn --quit
   ```
   (Menjalankan **424 pengujian** otomatis pada **16 suite** untuk autoload, sistem misi, dialog, Opening Cutscene 4 babak, 3 medali emas, seluruh 20 scene, 7 tantangan, peta portolan/foto, 8 BGM + 3 Ambient + Dual-Deck Crossfade + Ducking + SFX Pool, watermark, ikon Web custom, kontras fokus transparan, dan regresi UI/HUD).

---

## Daftar Referensi Sejarah Utama

- **S1:** Chusnul Hayati, *"Ratu Kalinyamat: Ratu Jepara yang Pemberani"* (UNDIP) & Hayati dkk. (2000), *"Peranan Ratu Kalinyamat di Jepara pada Abad XVI"*.
- **S2:** Bambang Sulistyanto (2019), *"Ratu Kalinyamat: Sejarah atau Mitos?"* (Puslit Arkenas).
- **S3:** Sri Wintala Achmad (2020), *"Melacak Gerakan Perlawanan dan Laku Spiritualitas Ratu Kalinyamat"* (Araska).
- **S4:** Ngatawi El-Zastrow (2020) FIN UNUSIA & Beni Jo (2023) Tirto.id (Penetapan Pahlawan Nasional RI 10 November 2023).

---

## Lisensi, Hak Cipta & Atribusi

Proyek ini menggunakan skema **Dual-License** (rincian lengkap tersedia pada berkas [LICENSE](LICENSE)):

| Komponen | Direktori | Lisensi | Ketentuan Singkat |
| :--- | :--- | :--- | :--- |
| **Kode Sumber** | `Scripts/`, `Scenes/`, `Tests/`, `Resources/` | **MIT License** | Bebas dipelajari dan digunakan ulang dengan mencantumkan atribusi hak cipta tim pengembang. |
| **Aset Kreatif & Naskah** | `Assets/` (non-font), `Data/`, `builds/video/` | **CC BY-NC-SA 4.0** | Bebas dibagikan untuk keperluan non-komersial/edukasi dengan wajib kredit sumber & dilarang diperjualbelikan tanpa izin. |
| **Tipografi** | `Assets/Fonts/` | **SIL OFL 1.1** | Mengikuti lisensi terbuka SIL Open Font License (`Cinzel`, `Lora`, `Plus Jakarta Sans`). |

Copyright (c) 2026 **Tim Pengembang Jejak Sang Ratu** (Chika Anggraini, Ahmad Zuhri Fahrudin, Diva Anggi Wulan Maulida).
