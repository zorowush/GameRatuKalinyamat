# GAME DESIGN DOCUMENT (GDD) FINAL
## JEJAK SANG RATU: KEJAYAAN JEPARA
### Game Edukasi Sejarah Perjuangan Ratu Kalinyamat (Abad ke-16)

---

## 1. Identitas Dokumen & Ringkasan Eksekutif

### 1.1 Informasi Proyek

| Komponen | Spesifikasi Final (v11) |
| :--- | :--- |
| **Judul Game** | **Jejak Sang Ratu: Kejayaan Jepara** |
| **Versi Dokumen** | Final v11.0 (20 Desember 2026) |
| **Genre** | 2D Educational Adventure, Puzzle, Strategy & Arcade |
| **Mode Permainan** | Single-Player |
| **Target Platform** | Windows Desktop (`.exe` x86_64) & Web HTML5 (Browser Desktop & HP) |
| **Game Engine** | Godot Engine 4.7.2 Stable (`GL Compatibility`, GDScript) |
| **Resolusi Dasar** | `1280 x 720` piksel (`16:9`, stretch `canvas_items`, HiDPI aktif + Smart DPR `<= 2` di Web) |
| **Repositori GitHub** | https://github.com/zorowush/GameRatuKalinyamat |
| **Demo Web Live** | https://zorowush.github.io/GameRatuKalinyamat/ (Main langsung: `/play/`) |
| **Tim Pengembang** | Chika Anggraini (Game Designer & PM), Ahmad Zuhri Fahrudin (Game Programmer & Developer), Diva Anggi Wulan Maulida (UI/UX, Asset Creator & Tester) |
| **Mata Kuliah / Dosen** | Game Programming (Semester 5, Prodi RPL) / A. Faiq Abror |

### 1.2 High Concept Statement

*Jejak Sang Ratu: Kejayaan Jepara* adalah game edukasi sejarah 2D berbasis eksplorasi top-down, dialog manuskrip lontar, dan tujuh tantangan lintas genre yang mengajak pemain menelusuri perjalanan **Retna Kencana (Ratu Kalinyamat)** dari konflik suksesi Kesultanan Demak, masa kejayaan maritim dan seni ukir Jepara (1549-1579), hingga Ekspedisi Malaka (1551 & 1574) dan penetapannya sebagai Pahlawan Nasional RI (2023), dengan literasi sumber sejarah transparan (`FAKTA`, `TRADISI`, `FIKSI GAME`).

### 1.3 Nilai Jual Utama (*Unique Selling Points*)

1. **Integrasi Edukasi ke dalam Mekanik Inti:** Materi sejarah bukan sekadar kuis tempelan, melainkan dimainkan langsung melalui puzzle kronologi *Drag & Drop*, investigasi bukti lintas sumber, pemetaan rute *commenda* di atas Peta Portolan Nusantara, diplomasi 3 kerajaan sekutu, arkade bongkar muat rempah, strategi Dewan Perang Selat Malaka, dan galeri foto warisan nyata.
2. **Transparansi Historiografi (`FAKTA` / `TRADISI` / `FIKSI GAME`):** Setiap baris dialog, arsip, kartu bukti, dan soal mencantumkan label status sumber dan sitasi referensi `S1-S4`.
3. **Sensitivitas Budaya & Objektivitas Sejarah:** Kisah *tapa wuda* di Bukit Danaraja divisualisasikan secara simbolis dan dikaji kritis; hasil Ekspedisi Malaka 1551 & 1574 tidak dipalsukan menjadi kemenangan fiktif; peta benteng/kapal bersih dari ornamen simbol sensitif.
4. **Akses Lintas Perangkat Ultra-HD Ringan:** Satu basis kode berjalan di Windows Desktop maupun browser desktop/HP lengkap dengan Kontrol Sentuh HP, peta Lossless Ultra-HD, Smart DPR Cap `<= 2`, serta sistem audio dinamis 4-bus.

### 1.4 Target Pengguna

- **Demografi:** Pelajar SMP, SMA/SMK, mahasiswa, dan masyarakat umum berusia **13 hingga 25 tahun**.
- **Kebutuhan Pengguna:** Media pembelajaran sejarah Nusantara yang ringkas, interaktif, visualnya tajam, langsung bisa dibuka di browser HP/laptop tanpa instalasi rumit, serta mudah dimainkan pemula.

---

## 2. Fondasi Cerita, Riset Sejarah & Kebijakan Sensitivitas

### 2.1 Empat Referensi Sejarah Utama (`S1-S4`)

| Kode | Referensi Utama | Ruang Lingkup Pemanfaatan |
| :-: | :--- | :--- |
| **S1** | Chusnul Hayati, *"Ratu Kalinyamat: Ratu Jepara yang Pemberani"* (UNDIP) & Hayati dkk. (2000), *"Peranan Ratu Kalinyamat di Jepara pada Abad XVI"*. | Penobatan 10 April 1549 (*Trus Karya Tataning Bumi*), sistem *commenda*, 4 bandar (Jepara, Juana, Rembang, Lasem), julukan Portugis Diego de Couto, diplomasi Johor/Hitu/Aceh, Ekspedisi 1551 & 1574, Masjid Mantingan 1559. |
| **S2** | Bambang Sulistyanto (2019), *"Ratu Kalinyamat: Sejarah atau Mitos?"* (Pusat Penelitian Arkeologi Nasional / Puslit Arkenas). | Kritik lintas sumber Babad vs catatan Portugis, tafsir simbolis *tapa wuda asinjang rikma*, keberagaman versi asal-usul Pangeran Hadirin, temuan arkeologis Benteng Kalinyamat (5-6 km) & Masjid Mantingan. |
| **S3** | Sri Wintala Achmad (2020), *"Melacak Gerakan Perlawanan dan Laku Spiritualitas Ratu Kalinyamat"* (Yogyakarta: Araska). | Konflik suksesi Demak (Pangeran Sekar, Sunan Prawata, Arya Penangsang, Hadiwijaya), nilai spiritualitas/zuhud, variasi tahun 1550, dan tradisi seni ukir Sungging Badar Duwung (Tjie Wie Gwan). |
| **S4** | Ngatawi El-Zastrow (2020) FIN UNUSIA & Beni Jo (2023) Tirto.id. | Penetapan resmi Ratu Kalinyamat sebagai Pahlawan Nasional Republik Indonesia (10 November 2023). |

### 2.2 Kebijakan Label Sumber & Etika Konten

| Label | Warna Badge UI | Definisi |
| :--- | :---: | :--- |
| **`FAKTA`** | `#1B5D6B` (Biru-Hijau Laut) | Fakta sejarah atau temuan arkeologis yang terkonfirmasi sumber primer/sekunder (`S1-S4`). |
| **`TRADISI`** | `#9E6819` (Emas Tua) | Kisah dari sastra babad, tradisi tutur rakyat, atau perbedaan versi lokal yang tidak seragam. |
| **`FIKSI GAME`** | `#8E3426` (Bata Merah) | Tokoh pemandu permainan, dialog penghubung gameplay, atau rintangan simulasi arkade. |

**Aturan Sensitivitas:**
1. *Tapa Wuda* di Bukit Danaraja tidak menampilkan ketelanjangan; adegan disajikan sebagai siluet berkabut dan menjadi bahan analisis lintas sumber di Tantangan 1B.
2. Ejaan nama suami Ratu Kalinyamat diseragamkan menjadi **Pangeran Hadirin** di seluruh teks permainan.
3. Kegagalan militer Ekspedisi Malaka 1551 & 1574 disampaikan jujur disertai analisis 4 faktor historis penyebabnya.

### 2.3 Sinopsis Narasi 3 Babak

1. **Prolog (*Opening Cutscene* 4 Babak):** Memperkenalkan bandar niaga Jepara abad ke-16, badai suksesi Kesultanan Demak (1546-1549), keteguhan simbolis di Bukit Danaraja, serta awal kiprah Ratu Kalinyamat (1549-1579).
2. **Level 1 - Putri dari Demak:** Retna Kencana menelusuri arsip silsilah dan konflik Demak bersama Ki Wira, menyusun kronologi suksesi (1A), menyelidiki tafsir *tapa wuda* secara objektif (1B), hingga dinobatkan sebagai Ratu Kalinyamat (10 April 1549).
3. **Level 2 - Kejayaan Maritim Jepara:** Sebagai *Rainha de Japara*, Ratu Kalinyamat mengelola pelabuhan bersama Syahbandar Ki Raksa dan berbincang dengan Sungging Badar Duwung, memimpin niaga *commenda* 6 giliran (2A), menerima utusan Johor, Hitu, dan Aceh (2B), serta mengawal bongkar muat rempah di dermaga (2C).
4. **Level 3 - Armada ke Malaka:** Bersama Kiai Demang Laksamana (*Quilidamao*), pemain memetakan keputusan taktis Ekspedisi Malaka 1551 & 1574 serta merefleksikan sebab kegagalannya (3A), menjelajahi Galeri 6 Foto Warisan Nyata dan menuntaskan Evaluasi 10 Soal (3B), hingga ditutup epilog Pahlawan Nasional RI 2023.

---

## 3. Core Loop, Alur Permainan & Storyboard

### 3.1 Core Gameplay Loop

```mermaid
flowchart LR
    EXP["1. Eksplorasi Arena 2D (WASD / Klik Pathfinding / Sentuh HP)"] --> INT["2. Interaksi NPC & Kumpulkan 3 Arsip (+5/arsip)"]
    INT --> CHL["3. Selesaikan Tantangan Level (Puzzle / Strategi / Arkade / Kuis)"]
    CHL --> FB{"Hasil Tantangan"}
    FB -- "Salah / Gagal" --> COR["0 Poin + Umpan Balik Korektif + Coba Lagi"]
    COR --> CHL
    FB -- "Berhasil" --> RWD["+10 Poin (atau +35 untuk 2C) + Tanda Centang Hijau"]
    RWD --> GATE["4. Gerbang Akhir Level (+30 Poin + Medali Emas + Simpan Otomatis)"]
    GATE --> NEXT["5. Buka Level Berikutnya / Layar Ending"]
```

### 3.2 Flowchart Alur Layar & Navigasi

```mermaid
flowchart TD
    S["SplashScreen (Buka Audio Web & Ikon Resmi)"] --> M["MainMenu (Demak Senja + Menu Hamburger)"]
    M --> LS["LevelSelectScreen (Level 1-3 & 3 Medali)"]
    M --> INS["InstructionsScreen (Kontrol, Skor & Label)"]
    M --> ABT["AboutScreen (Tim & Referensi S1-S4)"]
    M --> DRW["SettingsDrawer (Volume BGM/SFX, Layar Penuh, Sentuh HP, Progres, Reset)"]
    M --> PLAY["Mulai / Lanjutkan"]
    PLAY --> C{"Cutscene Sudah Dilihat?"}
    C -- Belum --> OC["OpeningCutscene (4 Babak Full-Art Ken Burns)"]
    OC --> L1
    C -- Sudah --> L1["Level 1: Putri dari Demak"]
    L1 --> L2["Level 2: Kejayaan Maritim Jepara"]
    L2 --> L3["Level 3: Armada ke Malaka"]
    L3 --> END["EndingScreen (Skor Total, Nilai Kuis, 3 Medali, Epilog 2023)"]
    END --> M
```

### 3.3 Storyboard *Opening Cutscene* (`opening_cutscene.json`)

| Slide | Era & Judul | Aset Full-Art (`1280x720`) | Efek Kamera | Tag | Narasi Utama |
| :-: | :--- | :--- | :---: | :---: | :--- |
| **1** | Pesisir Utara Jawa, Abad XVI - *Bandar Niaga Jepara di Fajar Kejayaan* | `cutscene_01_jepara.jpg` | `zoom_in` | `FAKTA` | Jepara tumbuh menjadi bandar niaga ramai sekaligus galangan kapal jung tangguh di Nusantara. |
| **2** | Kesultanan Demak, 1546-1549 - *Badai Perebutan Takhta Demak* | `cutscene_02_demak.jpg` | `pan_right` | `FAKTA` | Bara suksesi Kesultanan Demak merenggut Sunan Prawata dan suami Retna Kencana, Pangeran Hadirin. |
| **3** | Bukit Danaraja, Laku Prihatin Simbolis - *Tekad Baja dari Bukit Danaraja* | `cutscene_03_danaraja.jpg` | `zoom_out` | `TRADISI` | Dari duka dan keteguhan hati di Bukit Danaraja, lahir tekad keadilan menuju penobatan Ratu Kalinyamat. |
| **4** | Kejayaan Jepara, 1549-1579 - *Jejak Sang Ratu Bandar* | `cutscene_04_armada.jpg` | `pan_left` | `FAKTA` | Kiprahnya membentang dari perdagangan rempah hingga ekspedisi ke Selat Malaka. |

---

## 4. Mekanisme Inti, Kontrol, Skor & Persistensi

### 4.1 Skema Kontrol Lintas Perangkat

| Aksi | Keyboard & Mouse (Desktop) | Layar Sentuh (HP / Tablet) |
| :--- | :--- | :--- |
| **Gerak Karakter** | `WASD` / tombol Panah, atau klik kiri lantai arena (`AStarGrid2D`) | *Virtual Analog Pad* (kiri bawah, aktif via `Kontrol Sentuh HP: ON`) atau ketuk lantai |
| **Jalan Cepat (Sprint)** | Tahan `Shift` (`275 px/s` dari normal `195 px/s`) | Tarik analog penuh ke tepi |
| **Interaksi Objek/NPC** | Tekan `E` saat dekat, atau klik ikon (otomatis jalan mendekat dulu) | Ketuk tombol `[E] Aksi` (kanan bawah) atau ketuk ikon objek |
| **Peta Mini** | Tekan `M` atau klik tombol `Peta [M]` | Ketuk tombol `Peta [M]` di pojok kanan atas |
| **Jeda / Pengaturan** | Tekan `ESC` atau klik tombol `Menu` | Ketuk tombol `Menu` di kanan atas |
| **Tantangan 1A & 2C** | *Drag & Drop* kartu (1A); `A/D`, Panah, atau geser Mouse (2C) | Ketuk-tukar kartu (1A); geser jari langsung pada keranjang (2C) |

### 4.2 Aturan Skor, Lencana & Anti-Duplikasi

| Jenis Pencapaian | Poin | Jumlah Maksimal | Subtotal Maksimal | Aturan Teknis (`GameManager.gd`) |
| :--- | :---: | :---: | :---: | :--- |
| Misi Utama Level Selesai (L1, L2, L3) | `+30` | 3 level | `90` | Dicatat di `completed_missions` (1x per level) |
| Temuan Arsip Sejarah | `+5` | 9 arsip | `45` | Dicatat di `found_archives` (1x per ID arsip) |
| Tantangan 1A, 1B, 2A, 2B, 3A (benar) | `+10` | Per langkah tantangan | Variatif | Dicatat di `scored_challenges` (anti-duplikasi) |
| Arkade 2C Bongkar Muat Rempah | `+35` | 1 bonus kelulusan | `35` | Diberikan 1x saat skor arkade mencapai `>= 160` |
| Evaluasi Akhir 3B (10 Soal Kuis) | `+10` | 10 soal | `100` | Retensi nilai tertinggi (*high-water mark*) |
| Jawaban Salah / Percobaan Gagal | `0` | Tak terbatas | `0` | Pesan korektif + opsi ulang tanpa penalti permanen |

**Tiga Medali Emas Penghargaan:**
1. **Penyelidik Sejarah** (`badge_penyelidik.png`): Menuntaskan Level 1.
2. **Ratu Bandar** (`badge_ratu_bandar.png`): Menuntaskan Level 2.
3. **De Kranige Dame** (`badge_kranige_dame.png`): Nilai Evaluasi Akhir 10 Soal pada Level 3 **>= 70%** (minimal 7/10 benar).

### 4.3 Penyimpanan Progres (`user://save_data.json`)

Progres tersimpan otomatis setiap kali skor, arsip, lencana, langkah misi, status cutscene, atau pengaturan volume/kontrol berubah. Pada Windows disimpan di direktori AppData lokal, sedangkan pada Web HTML5 disimpan di IndexedDB browser. Jika file save rusak, sistem memulihkan data awal secara aman tanpa crash.

---

## 5. Desain Karakter & Dunia Permainan

### 5.1 Daftar Tokoh & Peran Naratif

| Tokoh | Kategori Sumber | Muncul di | Aset Visual | Peran dalam Permainan |
| :--- | :---: | :---: | :--- | :--- |
| **Retna Kencana / Ratu Kalinyamat** | `FAKTA` | Semua Level | `walk_retna_muda.png`, `walk_ratu.png`, `portrait_retna_muda.png`, `portrait_ratu.png` | Karakter utama yang dikendalikan pemain (beralih dari Retna muda di Lv.1 ke Ratu di Lv.2-3). |
| **Ki Wira (Penasihat Keraton)** | `FIKSI GAME` | Level 1 | `walk_penasihat.png`, `portrait_penasihat.png` | Pemandu awal di Keraton Demak, menjelaskan sistem label sumber dan mengarahkan misi Lv.1. |
| **Ki Raksa (Syahbandar Jepara)** | `FIKSI GAME` | Level 2 | `walk_penasihat.png`, `portrait_penasihat.png` | Pemandu pelabuhan yang memperkenalkan sistem dagang *commenda* dan kesiapan dermaga. |
| **Sungging Badar Duwung (Tjie Wie Gwan)** | `TRADISI` | Level 2 | `walk_sungging.png`, `portrait_sungging.png` | Tokoh pengukir tradisi Mantingan yang menceritakan akulturasi seni ukir Jepara. |
| **Kiai Demang Laksamana (*Quilidamao*)** | `FAKTA` | Level 3 | `walk_prajurit.png`, `portrait_laksamana.png` | Panglima armada 300 kapal Jepara (1574) pemandu Dewan Perang Selat Malaka. |
| **Utusan Kerajaan & Warga/Prajurit** | `FAKTA` / `FIKSI GAME` | Level 1-3 | `walk_utusan.png`, `portrait_utusan.png`, `walk_prajurit.png`, `walk_warga.png` | Utusan Johor/Hitu/Aceh di 2B serta `AmbientNPC` patroli yang menghidupkan suasana arena. |
| **Sultan Trenggana & Pangeran Hadirin** | `FAKTA` | Referensi / Narasi | `portrait_sultan_trenggana.png`, `portrait_pangeran_hadiri.png` | Figur sejarah keluarga inti dalam narasi konflik Demak dan silsilah Retna Kencana. |

### 5.2 Arsitektur Arena Dunia 2D (Hybrid 2D Modular)

Ketiga arena menggunakan kelas induk `BaseLevelArena.gd` dengan spesifikasi:
- **Peta Top-Down Lossless Ultra-HD:** `map_level1_keraton.png` (`1024x819` skala `2.0`), `map_level2_pelabuhan.png` (`1024x819` skala `2.0`), dan `map_level3_malaka.png` (`1200x896` skala `1.75`, bebas bendera salib) dipadukan shader `pixel_crisp.gdshader`.
- **Kolisi & Pathfinding:** `TileMapLayer` (`MapGridLayer` `24x24` px) memetakan area bangunan/air padat dan membangun grid `AStarGrid2D` untuk gerak klik-otomatis.
- **Kedalaman Visual (Y-Sort + Fade):** `Polygon2D` `MapProps` di dalam `WorldEntities` ber-Y-Sort otomatis meluruh ke transparansi `0.48` saat pemain berjalan di balik atap bangunan atau kanopi pohon.
- **Dunia Hidup & Navigasi:** `MapLivingFX` (kupu-kupu, burung, riak air/ombak), `AmbientNPC` berpatroli, langkah kaki dinamis (suara batu keraton vs papan kayu dermaga), sorotan emas target utama (`is_primary_objective`), dan kompas + Peta Mini (`Peta [M]`).

---

## 6. Desain Level, 9 Arsip & 7 Tantangan Edukatif

### 6.1 Level 1: Putri dari Demak (Keraton Demak & Bukit Danaraja)

- **Dialog (`level1_dialogues.json`):** `prolog_keraton`, `danaraja_briefing`, `penobatan_1549`.
- **3 Arsip (`level1_archives.json`):**
  1. *Silsilah Retna Kencana (Ratu Kalinyamat)* (`FAKTA`)
  2. *Ragam Versi Asal-Usul Pangeran Hadirin* (`TRADISI`)
  3. *Candrasengkala Penobatan 10 April 1549* (`FAKTA`)
- **Tantangan 1A - Puzzle Kronologi Konflik Demak (`ChronologyPuzzle.gd`):** Pemain mengurutkan 5 peristiwa (gugurnya Pangeran Sekar -> wafatnya Sunan Prawata 1549 -> gugurnya Pangeran Hadirin -> pertapaan Danaraja & sayembara -> gugurnya Arya Penangsang & penobatan 1549/1550) menggunakan **Drag & Drop** kartu atau tukar ketuk sentuh.
- **Tantangan 1B - Investigasi "Sejarah atau Mitos?" (`TapaInvestigation.gd`):** Pemain menelaah 4 kartu bukti (*Babad Tanah Jawi*, *Kritik Sejarawan & Arkeolog*, *Makna Simbolis Tasawuf/Zuhud*, *Etika Budaya Keraton Islam*), mencentang minimal 2 kartu pendukung, lalu memilih kesimpulan objektif.
- **Syarat Selesai:** Menuntaskan 1A & 1B lalu menuju Gerbang Penobatan 1549 (`+30`, Lencana **Penyelidik Sejarah**).

### 6.2 Level 2: Kejayaan Maritim Jepara (Pelabuhan & Galangan Kapal)

- **Dialog (`level2_dialogues.json`):** `syahbandar_pelabuhan`, `sungging_ukir`, `kejayaan_selesai`.
- **3 Arsip (`level2_archives.json`):**
  4. *Julukan Portugis: Rainha de Japara & De Kranige Dame* (`FAKTA`)
  5. *Sistem Dagang Commenda & 4 Pelabuhan Jepara* (`FAKTA`)
  6. *Seni Ukir Mantingan & Sungging Badar Duwung (Tjie Wie Gwan)* (`TRADISI`)
- **Tantangan 2A - Simulasi Niaga *Commenda* (`CommendaTradeGame.gd`):** 6 giliran pengiriman komoditas dari 4 pelabuhan (Jepara, Juana, Rembang, Lasem) menuju tujuan yang tepat (**Malaka, Maluku, Banten, Makassar**) di atas **Peta Portolan Nusantara (`map_nusantara_vintage.png`)**.
- **Tantangan 2B - Diplomasi Aliansi Maritim Nusantara (`DiplomacyGame.gd`):** 3 audiensi utusan kerajaan: **Johor (1550)**, **Hitu/Ambon (1565)**, dan **Aceh Darussalam (1573)**.
- **Tantangan 2C - Arkade Bongkar Muat Rempah Dermaga (`SpiceCatchGame.gd`):** Diawali layar briefing + hitung mundur `3-2-1` disertai musik arkade `bgm_minigame.ogg`. Selama **45 detik**, pemain menggerakkan keranjang rotan untuk menangkap komoditas bernilai (*Peti Kontrak Commenda* `+25`, *Cengkih & Pala* `+15`, *Kayu Jati* `+12`, *Beras Pesisir* `+10`) dengan sistem kombo Slendro (`x1..x3` + pitch SFX meningkat), sambil menghindari rintangan (*Karung Basah* & *Kayu Lapuk*, ketahanan maks `3`). Mencapai target **`160` poin** memberi bonus **`+35` poin sejarah**.
- **Syarat Selesai:** Menuntaskan 2A, 2B, & 2C lalu menuju Dermaga Kejayaan (`+30`, Lencana **Ratu Bandar**).

### 6.3 Level 3: Armada ke Malaka (Pesisir Malaka, Warisan & Evaluasi)

- **Dialog (`level3_dialogues.json`):** `dewan_perang`, `epilog_mantingan`.
- **3 Arsip (`level3_archives.json`):**
  7. *Ekspedisi Malaka 1551 (Persekutuan Johor)* (`FAKTA`)
  8. *Ekspedisi Malaka 1574 (Kiai Demang Laksamana)* (`FAKTA`)
  9. *Wafat 1579 & Pahlawan Nasional RI (10 November 2023)* (`FAKTA`)
- **Tantangan 3A - Strategi & Refleksi Objektif Ekspedisi Malaka (`ExpeditionStrategyGame.gd`):** Menggunakan peta potongan Selat Malaka & Nusantara Barat dengan indikator **3 Semangat Armada** melalui 4 skenario krusial (`1551 Aliansi Johor`, `1551 Badai Selat Malaka`, `1574 Armada 300 Kapal`, `1574 Krisis Logistik Blokade 3 Bulan`), ditutup layar **Refleksi Objektif** memilih 4 faktor penyebab kegagalan militer (keunggulan galeon/meriam/benteng Portugis, sinkronisasi waktu sekutu Aceh, kerentanan 6 kapal logistik, dan badai 1551).
- **Tantangan 3B - Galeri Warisan & Evaluasi 10 Soal (`HeritageQuizGame.gd`):**
  - **Tahap 1 (Galeri Foto Nyata):** 6 dokumentasi foto/rekonstruksi nyata untuk 3 warisan utama: *Masjid Mantingan (1559 M / Rupa Brahmana Warna Sari)*, *Seni Ukir Jepara*, dan *Situs Benteng Kalinyamat (5-6 km)*.
  - **Tahap 2 (Evaluasi 10 Soal):** 10 soal pilihan ganda (`q1-q10`) mencakup seluruh materi Level 1-3 dengan distribusi kunci merata di indeks 0-3 dan penjelasan korektif langsung. Skor `>= 70%` membuka Lencana **De Kranige Dame**.
- **Syarat Selesai:** Menuntaskan 3A & 3B lalu menuju Monumen Epilog Mantingan -> **EndingScreen** (`+30`, rangkuman total skor, nilai kuis, 3 medali emas, epilog 2023, dan referensi `S1-S4`).

---

## 7. Desain Antarmuka (UI/UX) & Identitas Visual

### 7.1 Palet Warna & Tipografi

| Elemen | Nilai Spesifikasi |
| :--- | :--- |
| **Palet Utama** | Hijau Keraton `#0B1A14` / `#16201A`, Kayu Jati `#3D2518`, Krem Lontar `#F6ECDA`, Tinta Sepia `#1E120A`, Emas Aksen `#D4A24C`, Hijau-Biru Laut `#1E6B7B`, Bata Merah `#9E3B2B` |
| **Font Display / Judul** | `Cinzel.ttf` (SIL OFL 1.1) |
| **Font Narasi / Lontar** | `Lora.ttf` & `Lora-Italic.ttf` (SIL OFL 1.1) |
| **Font UI & Fallback Web** | `PlusJakartaSans.ttf` (SIL OFL 1.1, dipasangkan sebagai `fv.fallbacks` agar 0 glyph kotak di Web) |
| **Branding Resmi (v10)** | `Assets/UI/app_icon.png` (`512x512` RGBA), `Assets/UI/boot_splash.png` (`1280x720`), ikon Web PWA (`144/180/512`) |

### 7.2 Daftar Layar UI (`20` Scene `.tscn`)

- **Navigasi Utama:** `SplashScreen`, `MainMenu` (bersih tanpa panel skor bawah), `OpeningCutscene`, `LevelSelectScreen`, `InstructionsScreen`, `AboutScreen`, `EndingScreen`.
- **HUD & Overlay Gameplay:** `GameplayHUD` (`ModalLayer` di `layer = 70` di atas Dialogue `layer = 60` dan Challenge `layer = 45`), `SettingsDrawer` (panel samping kanan Menu Hamburger berisi slider BGM/SFX `0-100%`, toggle suara, layar penuh, Kontrol Sentuh HP, kartu Progres Permainan, petunjuk, reset), serta modal Bundel Arsip & pop-up penemuan arsip.

---

## 8. Desain Audio Dinamis (v11)

Sistem audio dirancang melalui `default_bus_layout.tres` dan `Scripts/Autoload/AudioManager.gd` agar imersif, halus saat transisi, dan aman di speaker HP:

### 8.1 Arsitektur 4 Audio Bus & Efek Adaptif

| Bus Audio | Routing | Efek & Perilaku Dinamis |
| :--- | :---: | :--- |
| **`Master`** | Output | Keluaran utama lintas platform (Desktop & Web Audio Worklet) |
| **`BGM`** | `-> Master` | Dilengkapi `AudioEffectLowPassFilter`; **Dual-Deck True A/B Crossfade (`0,85 dtk`)**; **Dynamic Ducking**: `-4,5 dB / 4200 Hz` saat Dialog/Modal Arsip, `-6,5 dB / 1600 Hz` saat Pause |
| **`Ambience`** | `-> Master` | Lapisan suara lingkungan lokasi (volume mengikuti `0,58x` slider BGM, fade in `0,70 dtk` / fade out `0,45 dtk`) |
| **`SFX`** | `-> Master` | **6-Channel Polyphony Pool** + channel khusus langkah kaki (`_step_player`) dengan variasi pitch agar bunyi cepat tidak saling memotong |

### 8.2 Daftar Trek BGM & Ambient (`11` Berkas OGG Vorbis, Total `12,44 MiB`)

Seluruh 8 BGM di-mastering two-pass `-16 LUFS` (true peak `-1,2` s.d. `-3,3 dB`, `74-83 kb/s` VBR) dengan *equal-power crossfade* 2 detik (`0` jeda sunyi):
1. `bgm_menu.ogg`: Splash Screen & Menu Utama.
2. `bgm_cutscene.ogg`: Prolog *Opening Cutscene* & transisi dramatis.
3. `bgm_level1.ogg`: Eksplorasi Keraton Demak (Level 1).
4. `bgm_penobatan.ogg`: Momen Penobatan 1549 & Kejayaan Level 2.
5. `bgm_level2.ogg`: Eksplorasi Pelabuhan Jepara & Niaga/Diplomasi (Level 2).
6. `bgm_minigame.ogg` *(baru v11 via Gemini Web)*: Arkade Bongkar Muat Rempah 2C (tempo ceria gamelan pesisir & suling).
7. `bgm_level3.ogg` *(baru v11 via Gemini Web)*: Level 3 Armada Malaka (epik orkestra & kendang perang).
8. `bgm_ending.ogg`: Epilog Mantingan & Layar Akhir.
9. `amb_level1_keraton.ogg`, `amb_level2_pelabuhan.ogg`, `amb_level3_malaka.ogg`: Loop ambient lokasi `16,00` detik (`-26 LUFS`).

---

## 9. Arsitektur Teknis, Skema Data & Standar Kualitas (QA)

- **Pemisahan Konten & Kode:** `16` berkas UTF-8 JSON di `Data/` (`Dialogues/`, `Historical_Data/`, `Missions/`) dipisahkan dari `32` skrip GDScript (`Scripts/`) dan `20` scene (`Scenes/`).
- **Optimasi Web/HP:** `allow_hidpi=true` + 4 peta Lossless + shader `pixel_crisp.gdshader` + **Smart DPR Cap `<= 2`** di `/play/index.html` + throttling redraw VFX/HUD agar grafis tajam sekaligus tetap ringan di HP.
- **Standar Verifikasi Otomatis Sebelum Rilis:**
  1. `python Tests/validate_data.py`: **753 checks passed, 0 errors** (validasi 16 JSON, tag sumber, jalur `res://`, tabel glyph TTF Web, ikon/splash resmi, 8 BGM + 3 Ambient + `default_bus_layout.tres`).
  2. `Tests/TestRunner.tscn` (Godot 4.7.2 Headless): **424 PASSED, 0 FAILED** across **16 suite** (`0` *ObjectDB leak*).
  3. Higienitas teks (`check_hygiene.py`): `0` em-dash, `0` simbol diamond template.
  4. Probe deploy GitHub Pages (`probe_gh_pages.py`): HTTP 200 di seluruh 6 endpoint (`GH_PAGES_PROBE_OK`).

---

## 10. Rilis, Distribusi, Lisensi & Keterbukaan AI

| Paket Rilis Final (v11) | Ukuran & Spesifikasi | Lokasi / Akses |
| :--- | :--- | :--- |
| **Windows Desktop** | `127,32 MiB` (`JejakSangRatu.exe`, zip: `58,76 MiB`) | `builds/windows/` & Google Drive `Game/windows.zip` |
| **Web HTML5 (Single-Thread)** | `61,61 MiB` (`9` berkas, `0` `.import`, zip: `32,61 MiB`) | https://zorowush.github.io/GameRatuKalinyamat/play/ & `Game/web.zip` |
| **Video Trailer Demonstrasi** | **Full HD `1920x1080` `30 FPS`**, `71,02 MiB`, `01:16` | `builds/video/JejakSangRatu_Trailer_Demo.mp4` & Drive `Video demonstrasi/` |
| **Source Code** | Branch `main` (`453cf73`), zip: `27,11 MiB` | https://github.com/zorowush/GameRatuKalinyamat & Drive `Source code/project/` |

- **Skema Dual-License (`LICENSE`):** Kode sumber berlisensi **MIT License**; aset visual/audio non-font, naskah JSON, dan video berlisensi **CC BY-NC-SA 4.0**; tipografi berlisensi **SIL OFL 1.1**.
- **Keterbukaan Penggunaan AI:** Alat bantu AI (**Antigravity AI Coding Assistant**, alat generasi visual pendukung untuk peta/cutscene/ikon/medali, serta **Gemini Web** untuk generasi 2 trek instrumental `bgm_level3` & `bgm_minigame`) dicatat secara transparan pada `docs/02_asset_and_ai_credits.md`, dengan seluruh verifikasi teknis, desain akhir, validasi sejarah `S1-S4`, dan pengujian dilakukan oleh tim pengembang.
