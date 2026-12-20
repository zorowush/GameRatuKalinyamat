# LAPORAN AKHIR PROYEK PENGEMBANGAN GAME EDUKASI
## JEJAK SANG RATU: KEJAYAAN JEPARA
### Game Edukasi Sejarah Perjuangan Ratu Kalinyamat Abad ke-16 Berbasis Godot Engine 4

---

## BAGIAN AWAL

### Halaman Sampul

| Komponen | Keterangan |
| :--- | :--- |
| **Judul Proyek** | **Jejak Sang Ratu: Kejayaan Jepara** |
| **Subjudul** | Game Edukasi Sejarah Perjuangan Ratu Kalinyamat (Abad ke-16) |
| **Jenis Luaran** | Proyek Akhir Mata Kuliah (PjBL 5 Minggu) - Game 2D Lintas Platform (Windows Desktop & Web HTML5) |
| **Mata Kuliah** | Game Programming (Semester 5) |
| **Program Studi** | Rekayasa Perangkat Lunak |
| **Dosen Pengampu** | A. Faiq Abror |
| **Teknologi Utama** | Godot Engine 4.7.2 Stable (`GL Compatibility`), GDScript, Python 3.10 |
| **Repositori GitHub** | https://github.com/zorowush/GameRatuKalinyamat |
| **Tautan Demo Online** | https://zorowush.github.io/GameRatuKalinyamat/ |
| **Main Langsung (Web/HP)** | https://zorowush.github.io/GameRatuKalinyamat/play/ |
| **Versi Rilis** | v11 Final (20 Desember 2026) |

---

### Identitas Anggota Kelompok

| No. | NIM | Nama Mahasiswa | Peran Utama |
| :-: | :--- | :--- | :--- |
| 1 | `[Isi NIM]` | **Chika Anggraini** | Game Designer / Project Manager |
| 2 | `[Isi NIM]` | **Ahmad Zuhri Fahrudin** | Game Programmer / Developer |
| 3 | `[Isi NIM]` | **Diva Anggi Wulan Maulida** | UI/UX Designer / Asset Creator / Tester |

---

### Kata Pengantar

Puji syukur ke hadirat Tuhan Yang Maha Esa atas terselesaikannya pengembangan game edukasi sejarah **Jejak Sang Ratu: Kejayaan Jepara** beserta laporan akhir ini tepat waktu. Proyek ini disusun dalam rangka memenuhi tugas proyek berbasis pembelajaran (*Project-Based Learning* / PjBL) selama lima minggu pada mata kuliah **Game Programming** Program Studi Rekayasa Perangkat Lunak.

Permainan ini mengangkat kisah perjuangan, kepemimpinan maritim, diplomasi Nusantara, seni ukir Mantingan, serta keteladanan **Ratu Kalinyamat** (Retna Kencana), penguasa Jepara abad ke-16 yang telah resmi ditetapkan sebagai **Pahlawan Nasional Republik Indonesia** pada 10 November 2023. Pengembangan game memadukan eksplorasi 2D interaktif, dialog naratif bergaya manuskrip lontar, tujuh tantangan edukatif lintas genre, audio adaptif bernuansa gamelan Jawa, serta transparansi sumber sejarah (`FAKTA`, `TRADISI`, dan `FIKSI GAME`).

Ucapan terima kasih disampaikan kepada Bapak **A. Faiq Abror** selaku dosen pengampu mata kuliah Game Programming atas bimbingan dan arahan selama proses pengerjaan proyek, serta kepada seluruh anggota kelompok atas kerja sama yang konsisten dari tahap perancangan, pembuatan aset, pemrograman, pengujian, hingga publikasi akhir.

Laporan ini memuat keseluruhan dokumentasi proyek dari latar belakang, perancangan konsep dan GDD, implementasi teknis, hasil pengujian dan evaluasi aspek edukasi, hingga lampiran bukti pengerjaan. Kritik dan saran yang membangun sangat diharapkan untuk penyempurnaan karya ini di masa mendatang.

Jepara, 20 Desember 2026  
**Tim Pengembang Jejak Sang Ratu**

---

### Daftar Isi

- **BAGIAN AWAL**
  - Halaman Sampul
  - Identitas Anggota Kelompok
  - Kata Pengantar
  - Daftar Isi
  - Daftar Tabel & Daftar Gambar
- **BAB I - PENDAHULUAN**
  - 1.1 Latar Belakang
  - 1.2 Rumusan Masalah
  - 1.3 Tujuan Pengembangan Game
  - 1.4 Manfaat Game
  - 1.5 Target Pengguna
- **BAB II - ANALISIS DAN KONSEP GAME**
  - 2.1 Identifikasi Cerita Rakyat/Sejarah dan Sumber Referensi
  - 2.2 Sinopsis dan Adaptasi Cerita
  - 2.3 Konsep dan Genre Game
  - 2.4 Tujuan Pembelajaran
  - 2.5 Game Design Document (GDD)
  - 2.6 Mekanisme dan Aturan Permainan
  - 2.7 Flowchart dan Storyboard
  - 2.8 Perancangan Level dan Tantangan
- **BAB III - PERANCANGAN DAN IMPLEMENTASI**
  - 3.1 Software dan Tools yang Digunakan
  - 3.2 Spesifikasi Perangkat
  - 3.3 Perancangan UI/UX
  - 3.4 Perancangan Karakter, Aset Visual, dan Audio
  - 3.5 Struktur Program/Project
  - 3.6 Implementasi Fitur Game
  - 3.7 Implementasi Unsur Edukasi & Sensitivitas Sejarah
  - 3.8 Screenshot Hasil Pengembangan
- **BAB IV - PENGUJIAN DAN EVALUASI**
  - 4.1 Metode Pengujian
  - 4.2 Pengujian Fungsional (6 Skenario Wajib)
  - 4.3 Pengujian Gameplay & Performa Lintas Platform
  - 4.4 Evaluasi Aspek Edukasi
  - 4.5 Hasil dan Pembahasan
  - 4.6 Kendala dan Solusi (Log Bug `BUG-001` s.d. `BUG-017`)
- **BAB V - PENUTUP**
  - 5.1 Kesimpulan
  - 5.2 Saran Pengembangan
- **BAGIAN AKHIR / LAMPIRAN**
  - Daftar Pustaka
  - Lampiran 1: Pembagian Tugas Anggota
  - Lampiran 2: Timeline Pengerjaan 5 Minggu
  - Lampiran 3: Dokumentasi Progres Mingguan (Minggu 1 s.d. Minggu 5)
  - Lampiran 4: Hasil Pengujian Otomatis & Build Rilis Final
  - Lampiran 5: Link Repository, Ringkasan Struktur Kode & Panduan Q&A UAS
  - Lampiran 6: Link Video Demonstrasi & Demo Web Live
  - Lampiran 7: Bukti Kontribusi Masing-Masing Anggota

---

### Daftar Tabel & Daftar Gambar

#### Daftar Tabel
- Tabel 2.1 Sumber Referensi Sejarah Utama (S1-S4)
- Tabel 2.2 Aturan Transparansi Label Sumber Sejarah
- Tabel 2.3 Ringkasan Game Design Document (GDD)
- Tabel 2.4 Skema Penilaian, Skor, dan Lencana Kehormatan
- Tabel 2.5 Rancangan 3 Level, 9 Arsip, dan 7 Tantangan Edukatif
- Tabel 3.1 Palet Warna Resmi (Relief Mantingan & Hijau Keraton)
- Tabel 3.2 Ringkasan Inventaris Aset Visual, Font, dan Audio v11
- Tabel 3.3 Spesifikasi Build Rilis Final (Windows Desktop & Web HTML5)
- Tabel 4.1 Tabel 6 Skenario Pengujian Fungsional Wajib
- Tabel 4.2 Ringkasan Pemetaan Tujuan Pembelajaran ke Aktivitas Game
- Tabel 4.3 Daftar Pelacakan Bug (`BUG-001` s.d. `BUG-017`)
- Tabel L1.1 Identitas dan Pembagian Peran Anggota Kelompok
- Tabel L2.1 Rencana Kontribusi dan Timeline 5 Minggu
- Tabel L4.1 Audit Kualitas Audio Mastering v11 (8 BGM + 3 Ambient)
- Tabel L7.1 Riwayat Commit Teknis Repositori GitHub (`main` & `gh-pages`)

#### Daftar Gambar (Lampiran Slot Visual untuk Versi PDF/Word)
- Gambar 3.1 Layar Pembuka (`SplashScreen`) & Ikon/Boot Splash Resmi Game
- Gambar 3.2 Menu Utama (`MainMenu`) & Panel Hamburger (`SettingsDrawer`)
- Gambar 3.3 Opening Cutscene Sinematik 4 Babak (Ilustrasi Full-Art 16:9)
- Gambar 3.4 Arena Level 1 (Keraton Demak) & Tantangan 1A/1B
- Gambar 3.5 Arena Level 2 (Pelabuhan Jepara), Peta Portolan 2A & Arkade Rempah 2C
- Gambar 3.6 Arena Level 3 (Selat Malaka 3A), Galeri Foto Warisan 3B & Layar Ending

---

## BAB I - PENDAHULUAN

### 1.1 Latar Belakang

Kekayaan sejarah dan kisah kepahlawanan Nusantara merupakan sumber literasi budaya yang penting bagi generasi muda. Salah satu tokoh perempuan yang berperan besar dalam sejarah maritim Indonesia abad ke-16 adalah **Ratu Kalinyamat** (nama asli **Retna Kencana**), putri Sultan Trenggana dan cucu Raden Patah dari Kesultanan Demak yang memerintah Jepara pada kurun 1549 hingga 1579. Di bawah kepemimpinannya, Jepara berkembang menjadi bandar niaga dan galangan kapal jung yang disegani di Asia Tenggara, membangun persekutuan diplomatik dengan Johor, Hitu, dan Aceh, mewariskan arsitektur Masjid Mantingan (1559 M) serta seni ukir Jepara, hingga memperoleh pengakuan resmi sebagai **Pahlawan Nasional Republik Indonesia** pada 10 November 2023.

Meskipun memiliki nilai sejarah, kepemimpinan, dan budaya yang kuat, kisah Ratu Kalinyamat kerap disampaikan melalui teks buku yang panjang atau bercampur antara fakta sejarah dengan kiasan sastra babad (seperti kisah *tapa wuda asinjang rikma*). Akibatnya, pelajar dan masyarakat umum sering mengalami kesulitan membedakan fakta historis terverifikasi, tradisi lisan/sastra, serta narasi fiktif, sekaligus kurang tertarik mempelajari dinamika sejarah maritim Nusantara.

Melalui pendekatan **game edukasi 2D interaktif**, pemain tidak sekadar membaca teks secara pasif, melainkan berperan langsung menelusuri arsip sejarah, menyusun kronologi konflik Demak, menyelidiki bukti lintas sumber, mengelola pelayaran dagang *commenda*, mengambil keputusan diplomasi dan strategi ekspedisi Malaka, serta mengapresiasi warisan budaya Jepara secara menyenangkan dan objektif.

### 1.2 Rumusan Masalah

Berdasarkan latar belakang tersebut, rumusan masalah dalam proyek ini adalah:
1. Bagaimana merancang dan mengadaptasi kisah perjuangan Ratu Kalinyamat abad ke-16 beserta keberagaman sumber sejarahnya ke dalam alur game edukasi 2D yang menarik, akurat, dan tetap sensitif secara etika budaya?
2. Bagaimana mengimplementasikan mekanisme eksplorasi, dialog bercabang, tujuh tantangan lintas genre, sistem skor anti-duplikasi, penyimpanan progres otomatis, serta audio adaptif menggunakan **Godot Engine 4.7.2**?
3. Bagaimana memastikan game dapat diakses secara lancar, tajam secara visual, dan responsif baik pada perangkat **Windows Desktop** maupun **Web HTML5** (browser laptop dan HP), serta tervalidasi secara fungsional dan edukatif?

### 1.3 Tujuan Pengembangan Game

Tujuan dari pengembangan **Jejak Sang Ratu: Kejayaan Jepara** adalah:
1. Menghasilkan game edukasi sejarah 2D berbasis Godot Engine 4 yang memadukan eksplorasi ringan, dialog historis, 9 catatan arsip, dan 7 tantangan edukatif dalam 3 level permainan.
2. Menerapkan literasi sejarah kritis melalui pemisahan label sumber wajib **`FAKTA`**, **`TRADISI`**, dan **`FIKSI GAME`**, penyajian simbolis episode Bukit Danaraja, serta refleksi objektif Ekspedisi Malaka 1551 dan 1574.
3. Menyediakan produk rilis lintas platform (file tunggal Windows `.exe` dan aplikasi Web HTML5 yang dipublikasikan secara online melalui GitHub Pages) lengkap dengan dokumentasi pengujian dan transparansi sumber/AI.

### 1.4 Manfaat Game

- **Bagi Pelajar dan Pemain Umum:** Memberikan pengalaman belajar sejarah maritim Nusantara abad ke-16 secara interaktif, melatih berpikir kritis terhadap sumber sejarah, serta menumbuhkan apresiasi terhadap pahlawan nasional dan warisan budaya lokal Jepara.
- **Bagi Pendidik:** Menyediakan media bantu pembelajaran sejarah berbasis web gratis tanpa instalasi yang dapat langsung dibuka melalui tautan browser di kelas maupun perangkat siswa.
- **Bagi Tim Pengembang:** Mengasah kompetensi pengembangan game lintas peran (*Game Design*, *Programming*, *UI/UX & Asset Creation*, *Testing*, *Audio Mastering*, serta *Deployment* Web/Desktop) dalam siklus kerja PjBL 5 minggu.

### 1.5 Target Pengguna

Target pengguna utama game ini adalah:
- **Usia / Jenjang:** Pelajar SMP, SMA/SMK, mahasiswa, serta masyarakat umum berusia **13 hingga 25 tahun**.
- **Profil:** Pemain pemula hingga menengah yang tertarik pada game petualangan 2D ringan, kuis sejarah, strategi sederhana, dan kisah kepahlawanan Indonesia.
- **Akses Perangkat:** Pengguna laptop/PC (Windows 10/11 atau browser modern) maupun pengguna smartphone/tablet melalui browser HTML5 dengan dukungan **Kontrol Sentuh HP**.

---

## BAB II - ANALISIS DAN KONSEP GAME

### 2.1 Identifikasi Cerita Rakyat/Sejarah dan Sumber Referensi

Topik utama game adalah sejarah dan tradisi perjuangan **Ratu Kalinyamat** di Kesultanan Demak dan Jepara pada abad ke-16. Seluruh narasi, dialog, arsip, tantangan, dan evaluasi disusun dengan merujuk pada **4 sumber referensi utama (`S1-S4`)** yang dapat ditelusuri:

**Tabel 2.1 Sumber Referensi Sejarah Utama (`S1-S4`)**

| Kode | Referensi | Pemanfaatan dalam Konten Game |
| :-: | :--- | :--- |
| **S1** | Chusnul Hayati, *"Ratu Kalinyamat: Ratu Jepara yang Pemberani"* (UNDIP) & Hayati dkk. (2000), *"Peranan Ratu Kalinyamat di Jepara pada Abad XVI"*. | Penobatan 10 April 1549 (*Trus Karya Tataning Bumi*), sistem dagang *commenda*, 4 pelabuhan (Jepara, Juana, Rembang, Lasem), julukan Portugis Diego de Couto, diplomasi Johor/Hitu/Aceh, data ekspedisi 1551 & 1574, dan Masjid Mantingan 1559. |
| **S2** | Bambang Sulistyanto (2019), *"Ratu Kalinyamat: Sejarah atau Mitos?"* (Pusat Penelitian Arkeologi Nasional / Puslit Arkenas). | Analisis kritis perbedaan Babad vs catatan Portugis, pembahasan simbolis *tapa wuda asinjang rikma*, keberagaman versi asal-usul Pangeran Hadirin, dan temuan arkeologis Benteng Kalinyamat (5-6 km) serta Mantingan. |
| **S3** | Sri Wintala Achmad (2020), *"Melacak Gerakan Perlawanan dan Laku Spiritualitas Ratu Kalinyamat"* (Yogyakarta: Araska). | Konteks konflik suksesi Demak (Pangeran Sekar, Sunan Prawata, Arya Penangsang, Hadiwijaya), nilai spiritualitas/zuhud, variasi tahun 1550, dan peran Sungging Badar Duwung (Tjie Wie Gwan). |
| **S4** | Ngatawi El-Zastrow (2020) FIN UNUSIA & Beni Jo (2023) Tirto.id. | Status penetapan resmi Ratu Kalinyamat sebagai Pahlawan Nasional Republik Indonesia pada 10 November 2023 untuk narasi epilog dan evaluasi akhir. |

Untuk menjaga kejujuran historis, seluruh entri dalam `16` berkas JSON wajib memakai salah satu label sumber berikut:

**Tabel 2.2 Aturan Transparansi Label Sumber Sejarah**

| Label | Warna Badge UI | Definisi & Contoh Penerapan |
| :--- | :--- | :--- |
| **`FAKTA`** | Hijau-Biru Laut (`#1B5D6B`) | Fakta sejarah/arkeologis terverifikasi lintas sumber (penobatan 1549, sistem *commenda*, Masjid Mantingan 1559, penetapan Pahlawan Nasional 2023). |
| **`TRADISI`** | Emas Tua (`#9E6819`) | Informasi dari babad, sastra klasik, atau perbedaan versi tradisi tutur (ragam asal-usul Pangeran Hadirin, ungkapan *tapa wuda*, cikal bakal ukir Mantingan). |
| **`FIKSI GAME`** | Bata Merah (`#8E3426`) | Elemen dramatisasi, tokoh pemandu fiktif (seperti Ki Wira), atau mekanik simulasi permainan (seperti rintangan karung basah pada arkade bongkar muat rempah). |

### 2.2 Sinopsis dan Adaptasi Cerita

Game membuka kisah pada abad ke-16 ketika bandar niaga Jepara sedang tumbuh menjadi pusat pelayaran dan galangan kapal jung Nusantara. Retna Kencana, putri Sultan Trenggana dari Demak, mengalami tragedi perebutan takhta yang merenggut kakaknya (Sunan Prawata) dan suaminya (**Pangeran Hadirin**). Dari duka dan laku prihatin di Bukit Danaraja, lahir tekad keadilan yang mengantarnya dinobatkan sebagai **Ratu Kalinyamat** pada 10 April 1549 (candrasengkala *Trus Karya Tataning Bumi*; beberapa sumber mencatat 1550).

Sebagai penguasa Jepara selama tiga dekade (1549-1579), ia membangun kekuatan maritim berbasis sistem niaga *commenda*, menjalin aliansi strategis dengan Johor (1550), Hitu/Ambon (1565), dan Aceh (1573), serta meluncurkan dua ekspedisi laut besar ke Selat Malaka (1551 dan 1574) melawan monopoli Portugis. Meskipun ekspedisi militer menghadapi kegagalan akibat faktor koordinasi, logistik, keunggulan benteng/meriam Portugis, serta badai, kepemimpinan dan warisan budaya Ratu Kalinyamat (Masjid Mantingan, Seni Ukir Jepara, dan Benteng Kalinyamat) mengantarkannya menjadi Pahlawan Nasional Indonesia pada 10 November 2023.

**Prinsip Adaptasi Sensitif dan Objektif:**
1. Adegan *tapa wuda asinjang rikma* di Bukit Danaraja disajikan secara **simbolis** (siluet berkabut, tanpa unsur ketelanjangan) dan dikemas sebagai investigasi kritis lintas sumber.
2. Perbedaan versi sejarah (tahun penobatan 1549/1550, 3 versi asal-usul Pangeran Hadirin, perbedaan perkiraan jumlah pasukan 1551) ditampilkan terbuka.
3. Hasil Ekspedisi Malaka 1551 dan 1574 **tidak dipalsukan menjadi kemenangan fiktif**, melainkan ditutup dengan refleksi objektif penyebab kegagalan militer.
4. Peta benteng dan kapal Portugis di Malaka dibersihkan dari ornamen simbol sensitif (tanpa bendera salib).

### 2.3 Konsep dan Genre Game

**Jejak Sang Ratu: Kejayaan Jepara** mengusung genre **Game Edukasi Sejarah 2D Hybrid** yang memadukan:
- **Adventure / Eksplorasi Top-Down 2D:** Pemain bebas menjelajahi arena Keraton Demak, Pelabuhan Jepara, dan Pesisir Malaka untuk mencari arsip dan berinteraksi dengan tokoh.
- **Narrative / Dialog Bercabang:** Percakapan tokoh bergaya manuskrip lontar dengan pilihan pertanyaan dan badge sumber sejarah.
- **Puzzle & Investigasi:** Menyusun kronologi *Drag & Drop* (1A) serta menelaah bukti lintas sumber (1B).
- **Simulasi Strategi & Diplomasi:** Pemetaan rute dagang *commenda* di atas Peta Portolan Nusantara (2A), audiensi diplomatik Nusantara (2B), dan Dewan Perang Selat Malaka (3A).
- **Arcade Edukatif:** Mini-game menangkap muatan rempah dari derek kapal jung di Dermaga Jepara (2C) untuk memecah ritme permainan sekaligus memperkenalkan komoditas maritim abad ke-16.
- **Evaluasi & Galeri Warisan:** Galeri 6 foto/rekonstruksi nyata peninggalan sejarah dan kuis evaluasi akhir 10 soal (3B).

### 2.4 Tujuan Pembelajaran

Setelah menyelesaikan permainan, pemain diharapkan mampu:
1. Memahami silsilah Retna Kencana (Ratu Kalinyamat), rangkaian konflik suksesi Kesultanan Demak, serta makna candrasengkala penobatan 10 April 1549.
2. Membedakan fakta sejarah terverifikasi (`FAKTA`) dari kiasan sastra/tradisi (`TRADISI`) dan unsur pemandu permainan (`FIKSI GAME`), khususnya dalam menafsirkan kisah *tapa wuda*.
3. Menjelaskan mekanisme niaga *commenda*, peran 4 pelabuhan Jepara (Jepara, Juana, Rembang, Lasem), serta jaringan diplomasi maritim Jepara dengan Johor, Hitu, dan Aceh.
4. Menganalisis secara objektif faktor-faktor yang memengaruhi kegagalan Ekspedisi Malaka 1551 dan 1574 (teknologi benteng/meriam, koordinasi waktu sekutu, jalur logistik, dan cuaca ekstrem).
5. Mengenali warisan budaya dan arkeologis Jepara (Masjid Mantingan 1559 M, Seni Ukir Jepara/Sungging Badar Duwung, dan Situs Benteng Kalinyamat) serta pengakuan Pahlawan Nasional RI tahun 2023.

### 2.5 Game Design Document (GDD)

**Tabel 2.3 Ringkasan Game Design Document (GDD)**

| Elemen GDD | Spesifikasi Final |
| :--- | :--- |
| **Judul** | Jejak Sang Ratu: Kejayaan Jepara |
| **Tagline** | Telusuri Jejak Sejarah Kepemimpinan Maritim Ratu Kalinyamat Abad ke-16 |
| **Genre** | 2D Educational Adventure, Puzzle, Strategy & Arcade |
| **Mode Permainan** | Single-Player |
| **Platform** | Windows Desktop (`.exe` x86_64) & Web HTML5 (Desktop & Mobile Browser) |
| **Resolusi Dasar** | `1280 x 720` piksel (`16:9`), stretch mode `canvas_items`, HiDPI aktif |
| **Gaya Visual** | Pixel-art HD-2D top-down + Ilustrasi Buku Sejarah + UI Manuskrip Lontar & Hijau Keraton |
| **Gaya Audio** | Gamelan Jawa (Pelog/Slendro) berpadu orkestra sinematik + ambient lokasi + SFX pentatonik |
| **Core Loop** | Eksplorasi Arena -> Temui NPC & Kumpulkan Arsip (`+5`) -> Selesaikan Tantangan (`+10`/`+35`) -> Gerbang Akhir Level (`+30` + Lencana) -> Buka Level Berikutnya |
| **Kondisi Menang** | Menyelesaikan Level 1, 2, dan 3 hingga Layar Ending; meraih Lencana *De Kranige Dame* jika nilai Evaluasi 10 Soal >= 70% |
| **Kondisi Gagal/Ulang** | Jawaban salah atau gagal arkade/strategi tidak mengakhiri permainan secara permanen; pemain memperoleh umpan balik korektif dan dapat langsung mencoba ulang |

### 2.6 Mekanisme dan Aturan Permainan

**Kontrol Permainan:**
- **Desktop:** `WASD` atau tombol `Panah` untuk berjalan (`Shift` untuk jalan cepat/sprint), klik kiri pada lantai arena untuk berjalan otomatis (*pathfinding*), `E` atau klik ikon untuk berinteraksi dengan NPC/Arsip/Tantangan/Gerbang, `M` untuk membuka/menutup Peta Mini, dan `ESC` untuk membuka Menu Hamburger/Pause.
- **Layar Sentuh / HP:** Tersedia sakelar **`Kontrol Sentuh HP: ON`** di dalam Menu Hamburger untuk menampilkan *Virtual Analog Pad* di kiri bawah dan tombol `[E] Aksi` di kanan bawah, serta dukungan drag/tap langsung pada mini-game.

**Tabel 2.4 Skema Penilaian, Skor, dan Lencana Kehormatan**

| Aktivitas / Pencapaian | Nilai Poin | Aturan Khusus |
| :--- | :---: | :--- |
| Menyelesaikan Misi Utama Level (1, 2, atau 3) | **`+30`** | Diberikan satu kali per level (anti-duplikasi ID) |
| Menuntaskan Arkade Bongkar Muat Rempah (2C) | **`+35`** | Bonus kelulusan saat mencapai target `160` poin dalam `45` detik |
| Menyelesaikan Tantangan / Kuis Benar (1A, 1B, 2A, 2B, 3A, tiap soal 3B) | **`+10`** | Diberikan satu kali per `step_id` |
| Menemukan Arsip Sejarah Baru (9 arsip total) | **`+5`** | Tersimpan permanen pada Bundel Catatan Arsip (`0/9` s.d. `9/9`) |
| Jawaban Salah / Percobaan Gagal | **`0`** | Menampilkan umpan balik korektif historis dan opsi coba lagi |

**Sistem Lencana Kehormatan (3 Medali Emas):**
1. **Penyelidik Sejarah:** Diraih setelah menyelesaikan seluruh misi Level 1 (*Putri dari Demak*).
2. **Ratu Bandar:** Diraih setelah menyelesaikan seluruh misi Level 2 (*Kejayaan Maritim Jepara*).
3. **De Kranige Dame:** Diraih pada Level 3 apabila pemain memperoleh nilai Evaluasi Akhir 10 Soal **>= 70%** (minimal 7 dari 10 soal benar; retensi skor tertinggi / *high-water mark*).

**Sistem Simpan Otomatis:** Seluruh skor, level terbuka, langkah misi tengah-level, 9 arsip, lencana, skor kuis terbaik, serta preferensi audio/kontrol tersimpan otomatis di `user://save_data.json` (AppData di Windows dan IndexedDB di browser Web).

### 2.7 Flowchart dan Storyboard

#### Flowchart Alur Utama Permainan

```mermaid
flowchart TD
    A["Splash Screen (Ikon Resmi & Buka Audio Web)"] --> B["Main Menu (Demak Senja + Menu Hamburger)"]
    B --> C["Pilih Level & Lencana"]
    B --> D["Petunjuk Bermain"]
    B --> E["Tentang & Sumber (S1-S4)"]
    B --> F["Mulai / Lanjutkan"]
    F --> G{"Cutscene Pembukaan Sudah Dilihat?"}
    G -- Belum --> H["Opening Cutscene Sinematik 4 Babak"]
    H --> L1
    G -- Sudah --> L1["Level 1: Putri dari Demak"]
    L1 --> L1C["3 Arsip + 1A Kronologi + 1B Tapa Wuda"]
    L1C --> L1G["Gerbang Penobatan 1549 (+30 & Lencana Penyelidik Sejarah)"]
    L1G --> L2["Level 2: Kejayaan Maritim Jepara"]
    L2 --> L2C["3 Arsip + 2A Niaga Commenda + 2B Diplomasi + 2C Rempah"]
    L2C --> L2G["Dermaga Kejayaan (+30 & Lencana Ratu Bandar)"]
    L2G --> L3["Level 3: Armada ke Malaka"]
    L3 --> L3C["3 Arsip + 3A Strategi Malaka + 3B Galeri & Kuis 10 Soal"]
    L3C --> L3G{"Nilai Kuis >= 70%?"}
    L3G -- Ya --> END1["Ending Screen + Lencana De Kranige Dame"]
    L3G -- Belum --> END2["Ending Screen (Opsi Ulang Evaluasi)"]
    END1 --> B
    END2 --> B
```

#### Ringkasan Storyboard *Opening Cutscene* (4 Babak Full-Art 16:9)

| Babak | Era & Latar | Gerak Kamera | Label Sumber | Inti Narasi |
| :-: | :--- | :---: | :---: | :--- |
| **1** | Pesisir Utara Jawa, Abad XVI (`cutscene_01_jepara.jpg`) | *Zoom In* | `FAKTA` | Jepara tumbuh menjadi bandar niaga ramai sekaligus galangan kapal jung tangguh di Nusantara. |
| **2** | Kesultanan Demak, 1546-1549 (`cutscene_02_demak.jpg`) | *Pan Right* | `FAKTA` | Perebutan takhta Demak merenggut Sunan Prawata dan suami Retna Kencana, Pangeran Hadirin. |
| **3** | Bukit Danaraja, Simbolis (`cutscene_03_danaraja.jpg`) | *Zoom Out* | `TRADISI` | Dari duka dan laku prihatin simbolis di Bukit Danaraja, lahir tekad keadilan menuju penobatan Ratu Kalinyamat. |
| **4** | Kejayaan Jepara, 1549-1579 (`cutscene_04_armada.jpg`) | *Pan Left* | `FAKTA` | Kiprah sang Ratu Bandar membentang dari perdagangan rempah hingga ekspedisi ke Selat Malaka. |

### 2.8 Perancangan Level dan Tantangan

**Tabel 2.5 Rancangan 3 Level, 9 Arsip, dan 7 Tantangan Edukatif**

| Level | Arena & NPC | 3 Arsip Sejarah (`+5` / arsip) | Tantangan Edukatif | Lencana |
| :--- | :--- | :--- | :--- | :--- |
| **Level 1:** Putri dari Demak | Keraton Demak & Bukit Danaraja (simbolis); *Ki Wira (Penasihat Keraton)* | 1. Silsilah Retna Kencana (`FAKTA`)<br>2. Ragam Asal Pangeran Hadirin (`TRADISI`)<br>3. Candrasengkala 10 April 1549 (`FAKTA`) | **1A (`ChronologyPuzzle`):** Urutkan 5 peristiwa konflik Demak (*Drag & Drop* kartu / tukar sentuh).<br>**1B (`TapaInvestigation`):** Investigasi 4 kartu bukti *Tapa Wuda* + pilih kesimpulan objektif. | **Penyelidik Sejarah** |
| **Level 2:** Kejayaan Maritim Jepara | Pelabuhan & Galangan Kapal Jepara; *Syahbandar*, *Sungging Badar Duwung* | 4. Julukan Diego de Couto (`FAKTA`)<br>5. *Commenda* & 4 Pelabuhan (`FAKTA`)<br>6. Seni Ukir Mantingan (`TRADISI`) | **2A (`CommendaTradeGame`):** 6 giliran klasifikasi rute dagang ke Malaka, Maluku, Banten, Makassar di atas Peta Portolan Nusantara.<br>**2B (`DiplomacyGame`):** Audiensi utusan Johor (1550), Hitu (1565), dan Aceh (1573).<br>**2C (`SpiceCatchGame`):** Arkade tangkap komoditas (`45 dtk`, target `160`, kombo Slendro x1-x3, `3` ketahanan, bonus `+35`). | **Ratu Bandar** |
| **Level 3:** Armada ke Malaka | Pangkalan Armada Laut & Pesisir Malaka; *Kiai Demang Laksamana*, *Utusan Nusantara* | 7. Ekspedisi Malaka 1551 (`FAKTA`)<br>8. Ekspedisi Malaka 1574 (`FAKTA`)<br>9. Pahlawan Nasional 2023 (`FAKTA`) | **3A (`ExpeditionStrategyGame`):** Skenario Dewan Perang 1551 & 1574 di peta Selat Malaka (`3` Semangat Armada) + layar refleksi sebab kegagalan.<br>**3B (`HeritageQuizGame`):** Galeri 6 foto/rekonstruksi nyata (Masjid Mantingan 1559, Ukir Jepara, Benteng Kalinyamat) + Evaluasi 10 Soal. | **De Kranige Dame** (`>= 70%`) |

---

## BAB III - PERANCANGAN DAN IMPLEMENTASI

### 3.1 Software dan Tools yang Digunakan

1. **Godot Engine 4.7.2 Stable (`GL Compatibility Renderer`):** Game engine open-source 2D/3D yang ringan, mendukung `allow_hidpi=true` untuk grafis Ultra-HD, shader `pixel_crisp.gdshader`, audio bus efek (`AudioBusLayout`), serta ekspor Windows `.exe` (`embed_pck=true`) dan Web HTML5 *single-thread* (`variant/thread_support=false`).
2. **GDScript:** Bahasa skrip dengan *static typing* yang digunakan membangun `32` skrip modular dan menghubungkan `20` scene `.tscn`.
3. **Git & GitHub (`https://github.com/zorowush/GameRatuKalinyamat.git`):** Kontrol versi dengan branch `main` (kode sumber, dokumentasi, dan aset) serta branch orphan `gh-pages` (`1265fa9`, Landing Page SEO + Google Search Console + build Web HTML5 `/play/`).
4. **Python 3.10 & FFmpeg (`imageio_ffmpeg`):** Mendukung validasi otomatis `Tests/validate_data.py` (`753 checks`), mastering audio *two-pass loudnorm* `-16 LUFS` & *equal-power crossfade* seamless loop, serta encoding trailer demonstrasi MP4 (`Tests/build_trailer_mp4.py`).
5. **Visual Studio Code, Godot Editor 2D & Figma:** Alat penyuntingan kode, penataan visual scene (`MainMenu`, `SplashScreen`, `Level1-3`), perancangan UI/UX, serta penyusunan dokumentasi.

### 3.2 Spesifikasi Perangkat

- **Perangkat Pengembangan:** Windows 10/11 (64-bit), CPU multi-core, RAM minimal 8 GB, Godot Engine 4.7.2 Stable.
- **Spesifikasi Minimal Pengguna (Windows Desktop):** Windows 10 64-bit, RAM 4 GB, GPU mendukung OpenGL 3.3 / Compatibility, ruang penyimpanan ~150 MB.
- **Spesifikasi Minimal Pengguna (Web HTML5 Desktop & HP):** Browser modern (Chrome, Edge, Safari, Firefox) dengan dukungan WebAssembly & WebGL2, koneksi internet standar untuk memuat paket Web (`61,61 MiB`, tersimpan otomatis di cache browser setelah kunjungan pertama).

### 3.3 Perancangan UI/UX

Antarmuka permainan mengusung tema **Hijau Keraton, Emas Pudar & Manuskrip Lontar** yang terinspirasi dari relief Masjid Mantingan dan nuansa Jawa pesisir abad ke-16.

**Tabel 3.1 Palet Warna Resmi (Relief Mantingan & Hijau Keraton)**

| Nama Warna | Kode Hex | Penggunaan Utama |
| :--- | :---: | :--- |
| **Emerald / Hijau Keraton Gelap** | `#0B1A14` / `#16201A` | Latar Splash Screen, top bar HUD, panel Menu Hamburger, boot splash |
| **Kayu Jati Gelap** | `#3D2518` / `#3B2418` | Tombol utama, sampul buku arsip, bingkai panel |
| **Krem Lontar / Perkamen** | `#F6ECDA` / `#F5EAD6` | Latar dialog, kartu arsip, kertas kuis & puzzle |
| **Tinta Sepia Gelap** | `#1E120A` | Teks utama di atas kertas lontar agar kontras sangat tinggi |
| **Emas Aksen / Emas Pudar** | `#D4A24C` / `#B8964B` | Bingkai tombol/panel, progress bar web, lencana, sorotan objektif |
| **Hijau-Biru Laut** | `#1E6B7B` | Aksen maritim, badge `FAKTA`, tombol sekunder |
| **Bata Merah (Terracotta)** | `#9E3B2B` | Aksen peringatan, badge `FIKSI GAME` |

**Prinsip UX & Aksesibilitas yang Diterapkan:**
- **Halaman Awal Bersih:** Status skor/level/arsip/lencana dipindahkan ke dalam **Menu Hamburger (`SettingsDrawer`)** sehingga Menu Utama dan Splash Screen tetap lapang dan nyaman dipandang.
- **Navigasi Satu Pintu (`SettingsDrawer`):** Seluruh kontrol utilitas (slider **Volume BGM `0-100%`**, slider **Volume SFX `0-100%`**, toggle `Suara`, `Mode Layar`, `Kontrol Sentuh HP`, kartu **Progres Permainan**, `Petunjuk`, `Reset Progres`, dan `Menu Utama`) disatukan dalam panel samping kanan.
- **Tipografi SIL OFL Anti-Glyph-Kotak:** Menggunakan 4 font resmi (`Cinzel.ttf`, `Lora.ttf`, `Lora-Italic.ttf`, `PlusJakartaSans.ttf`) dengan fallback terbundel `fv.fallbacks` dan ikon PNG prosedural custom (`StatusBadge`, `arrow_right`, `arrow_down`, `check`, `close`, `anchor`, `retry`) sehingga tidak ada simbol kotak hilang di browser Web.
- **Kontras Fokus & Sentuh Tinggi:** Style `focus` tombol menggunakan bingkai transparan (`draw_center=false`) dengan warna teks gelap agar tidak muncul bug putih-di-atas-krem saat tombol disentuh atau di-hover.

### 3.4 Perancangan Karakter, Aset Visual, dan Audio

Seluruh aset disimpan terstruktur di dalam `Assets/` dan dimuat otomatis oleh `AssetLoader.gd`:

**Tabel 3.2 Ringkasan Inventaris Aset Visual, Font, dan Audio (v11)**

| Direktori | Jumlah Berkas | Keterangan Aset |
| :--- | :---: | :--- |
| `Assets/UI/MainMenu/` | 27 PNG | Paket antarmuka *Demak Senja* (`bg_demak_senja.png`, logo judul, bangunan keraton/pendopo/masjid, kapal jung & perahu layar tanja, dermaga, border batik kawung, ukiran sudut Jawa, panel kayu, tombol & ikon). |
| `Assets/UI/` | 7 PNG | Ikon aplikasi resmi (`app_icon.png` `512x512`), boot splash resmi (`boot_splash.png` `1280x720`), 3 medali emas seragam (`badge_penyelidik.png`, `badge_ratu_bandar.png`, `badge_kranige_dame.png`), peta portolan Nusantara (`map_nusantara_vintage.png` Lossless), & tile navigasi (`map_grid_tiles.png`). |
| `Assets/Characters/` | 18 PNG | 8 potret dialog (`portrait_*`) + 10 spritesheet jalan 4 arah (`192x256` PNG untuk animasi `AnimatedSprite2D` Retna Muda, Ratu, Sultan Trenggana, Pangeran Hadirin, Ki Wira, Sungging, Utusan, Prajurit, Warga). |
| `Assets/Environments/` | 3 PNG | Peta arena top-down pixel-art **Lossless Ultra-HD** (`map_level1_keraton.png`, `map_level2_pelabuhan.png`, `map_level3_malaka.png`, bersih tanpa simbol salib pada benteng/kapal). |
| `Assets/Cutscenes/` | 4 JPG | 4 ilustrasi full-art `1280x720` bergaya buku sejarah untuk *Opening Cutscene* (`cutscene_01_jepara.jpg` s.d. `cutscene_04_armada.jpg`, WebP `0.92`). |
| `Assets/Heritage/` | 6 JPG | Foto/rekonstruksi nyata untuk Galeri Warisan 3B (Masjid Mantingan 1559, dinding & relief Mantingan, Seni Ukir Jepara, Benteng Kalinyamat). |
| `Assets/Objects/` | 3 PNG | Ikon objek arena (`icon_archive.png`, `icon_challenge.png`, `icon_gate.png`). |
| `Assets/Fonts/` | 4 TTF | `Cinzel.ttf`, `Lora.ttf`, `Lora-Italic.ttf`, `PlusJakartaSans.ttf` (SIL Open Font License 1.1). |
| `Assets/Audio/BGM/` | 8 OGG | 8 trek BGM remastered seamless loop (`-16 LUFS`, `74-83 kb/s` VBR, `0` jeda sunyi): `bgm_menu`, `bgm_cutscene`, `bgm_level1`, `bgm_level2`, `bgm_level3` (khusus Armada Malaka), `bgm_minigame` (khusus Rempah 2C), `bgm_penobatan`, `bgm_ending`. |
| `Assets/Audio/Ambience/` | 3 OGG | 3 loop ambient lokasi `16,00` detik (`-26 LUFS`): `amb_level1_keraton`, `amb_level2_pelabuhan`, `amb_level3_malaka`. |

### 3.5 Struktur Program/Project

Proyek menerapkan pola **Data-Driven & Modular Autoload Architecture** (`32` berkas `.gd`, `20` scene `.tscn`, `16` berkas `.json`):

```text
GameRatuKalinyamat/
├── Assets/                  # Aset visual, font SIL OFL, 8 BGM OGG & 3 Ambient OGG
├── Data/                    # Konten sejarah UTF-8 JSON terpisah dari kode (Dialogues, Historical_Data, Missions)
├── Resources/               # pixel_crisp.gdshader & TileSet map_collision_tileset.tres
├── Scenes/                  # 20 scene Godot (.tscn): Main, UI, Characters, Interactables, Challenges, Levels
├── Scripts/
│   ├── Autoload/            # AssetLoader, GameManager, AudioManager, MissionManager, DialogueManager, SceneManager
│   ├── Player/              # PlayerController.gd (WASD/Panah/Shift/Click-to-Move/Touch)
│   ├── Systems/             # BaseLevelArena.gd, InteractableSpot.gd, MapLivingFX.gd, AmbientNPC.gd
│   ├── Missions/            # Level1Controller, Level2Controller, Level3Controller
│   ├── Puzzle/              # ChronologyPuzzle (1A), TapaInvestigation (1B), HeritageQuizGame (3B)
│   ├── Strategy/            # CommendaTradeGame (2A), DiplomacyGame (2B), ExpeditionStrategyGame (3A)
│   ├── Arcade/              # SpiceCatchGame (2C)
│   ├── UI/                  # Splash, MainMenu, Cutscene, HUD, SettingsDrawer, NusantaraMapWidget, Ending, dll.
│   └── Tools/               # setup_input_map.gd
├── Tests/                   # validate_data.py, TestRunner.tscn / run_godot_tests.gd, TrailerDirector & encoder MP4
├── docs/                    # Dokumentasi proyek, laporan mingguan, log pengujian, draf laporan & laporan akhir
├── default_bus_layout.tres  # Konfigurasi 4 Audio Bus (Master, BGM + LowPassFilter, Ambience, SFX)
├── LICENSE                  # Dual-License: MIT (kode) & CC BY-NC-SA 4.0 (aset & naskah)
├── project.godot            # Konfigurasi Godot 4.7.2 (1280x720, GL Compatibility, HiDPI, InputMap, Autoload)
└── export_presets.cfg       # Preset ekspor Windows Desktop (.exe) & Web HTML5 (single-thread)
```

### 3.6 Implementasi Fitur Game

1. **6 Autoload Global:**
   - `AssetLoader.gd`: Pemuat JSON/aset aman dengan fallback prosedural, pembangun tema, fallback font Web `PlusJakartaSans`, ikon grafis custom, dan style fokus transparan.
   - `GameManager.gd`: Manajemen skor (`+30/+35/+10/+5/0`), anti-duplikasi ID, unlock level 1-3, 9 arsip, 3 lencana, *high-water mark* skor kuis, serta Save/Load `user://save_data.json` yang tahan terhadap file korup.
   - `AudioManager.gd` & `default_bus_layout.tres`: **4 Audio Bus** (`Master`, `BGM` + `AudioEffectLowPassFilter`, `Ambience`, `SFX`), **Dual-Deck True A/B Crossfade (`0,85 dtk`)**, **Dynamic Ducking** saat dialog/modal (`-4,5 dB`, `4200 Hz`) dan Pause (`-6,5 dB`, `1600 Hz`), lapisan ambient per level, pembukaan konteks audio Web, serta **SFX Polyphony Pool 6-channel** dengan variasi pitch pentatonik Jawa.
   - `MissionManager.gd`: Pelacakan langkah misi aktif per level secara persisten dan sinkron dengan sinyal reset progres.
   - `DialogueManager.gd`: Dialog manuskrip lontar bercabang, animasi *typewriter*, badge sumber kompak, *silent cancel*, dan aktivasi ducking audio.
   - `SceneManager.gd`: Transisi *fade* halus antar-scene, pembersihan state dialog, reset ducking, dan stop ambient.
2. **Eksplorasi Hybrid 2D Modular (`BaseLevelArena.gd` & `PlayerController.gd`):**
   - Peta top-down Ultra-HD Lossless dipadukan dengan shader `pixel_crisp.gdshader` (aktif di desktop maupun Web).
   - `TileMapLayer` (`MapGridLayer` `24x24` px) mengatur kolisi bangunan/perairan dan membentuk grid navigasi **`AStarGrid2D`** untuk klik jalan otomatis.
   - `Polygon2D` `MapProps` di dalam `WorldEntities` ber-Y-Sort otomatis berubah transparan (`0.48`) saat pemain melintas tepat di belakang bangunan atau kanopi pohon.
   - Kecepatan pemain disetel seimbang (`195 px/s` normal, `275 px/s` saat menahan `Shift`) lengkap dengan akselerasi/deselerasi halus, deteksi permukaan kayu vs batu untuk suara langkah kaki, NPC patroli (`AmbientNPC.gd`), serta efek lingkungan (`MapLivingFX.gd`).
3. **7 Mini-Game Edukatif Terintegrasi:** `ChronologyPuzzle` (1A *Drag & Drop*), `TapaInvestigation` (1B), `CommendaTradeGame` (2A Peta Portolan), `DiplomacyGame` (2B), `SpiceCatchGame` (2C Arkade briefing + hitung mundur + musik `bgm_minigame` + pitch kombo), `ExpeditionStrategyGame` (3A Selat Malaka + musik `bgm_level3`), dan `HeritageQuizGame` (3B Galeri Foto + Evaluasi 10 Soal).
4. **Optimasi Web HTML5 Ultra-HD & Branding Resmi:**
   - Mengaktifkan `allow_hidpi=true` dipadukan skrip **Smart DPR Cap `<= 2`** pada `play/index.html` sehingga layar laptop Retina tampil tajam penuh sedangkan HP 3x-4x DPR tetap ringan.
   - Throttling redraw CPU/WebGL2 (`MapLivingFX` 12 FPS tanpa overdraw sunbeam/awan di Web, `InteractableSpot` 10 FPS di Web, minimap 8 FPS, dan Y-Sort skip saat diam).
   - Pemasangan ikon & splash resmi (`app_icon.png`, `boot_splash.png`, ikon Web PWA `144/180/512`) serta publikasi Landing Page SEO lengkap (Open Graph, JSON-LD `VideoGame` + `FAQPage`, `robots.txt`, `sitemap.xml`, dan verifikasi Google Search Console) di GitHub Pages.

**Tabel 3.3 Spesifikasi Build Rilis Final (v11 - Terverifikasi 19 Desember 2026)**

| Target Luaran | Lokasi Berkas | Jumlah Berkas | Ukuran Terukur | Keterangan |
| :--- | :--- | :-: | :--- | :--- |
| **Windows Desktop** | `builds/windows/JejakSangRatu.exe` | 1 file tunggal | **133.508.328 B (`127,32 MiB`)** | `embed_pck=true`, siap demo offline |
| **Web HTML5** | `builds/web/` (live di `/play/`) | 9 berkas (`0` `.import`) | **64.604.257 B (`61,61 MiB`)** | `index.pck` `23,08 MiB` + `index.wasm` `37,68 MiB` |
| **Video Trailer Demo** | `builds/video/JejakSangRatu_Trailer_Demo.mp4` | 1 MP4 | **42.080.676 B (`40,13 MiB`)** | `1280x720`, `30 FPS`, `00:01:16.00`, ber-watermark |

### 3.7 Implementasi Unsur Edukasi & Sensitivitas Sejarah

1. **Pemisahan Data & Validasi Wajib:** Field `source_tag` (`FAKTA`, `TRADISI`, `FIKSI GAME`) dan `reference` diwajibkan pada seluruh `16` file JSON serta diperiksa otomatis oleh `Tests/validate_data.py`.
2. **Penyajian Etis *Tapa Wuda*:** Episode Bukit Danaraja ditampilkan sebagai siluet berkabut dan diolah menjadi investigasi 4 bukti lintas sumber (Tantangan 1B) agar siswa memahami kiasan sastra babad vs nilai spiritualitas zuhud dan etika keraton Islam.
3. **Objektivitas Ekspedisi Malaka:** Tidak ada klaim kemenangan militer fiktif; Tantangan 3A diakhiri layar **Refleksi Sebab Kegagalan** yang menelaah keunggulan benteng/meriam Portugis, sinkronisasi waktu Aceh, jalur logistik 6 kapal, dan badai 1551.
4. **Kepatuhan Lisensi & Keterbukaan AI:** Repositori dilengkapi berkas `LICENSE` (**Dual-License**: `MIT` untuk kode sumber, `CC BY-NC-SA 4.0` untuk aset visual/audio & naskah, `SIL OFL 1.1` untuk font), watermark halus di Splash/Menu/Trailer, serta keterbukaan alat bantu AI di `docs/02_asset_and_ai_credits.md`.

### 3.8 Screenshot Hasil Pengembangan

> *Catatan untuk ekspor ke PDF/Word: tempelkan tangkapan layar final resolusi `1280x720` dari build v11/Web pada slot berikut:*

| Kode | Tangkapan Layar | Lokasi File Referensi / Deskripsi |
| :-: | :--- | :--- |
| **Gambar 3.1** | `SplashScreen` & Ikon/Boot Splash Resmi | Latar hijau keraton `#0B1A14`, logo emas, watermark halus, `app_icon.png` & `boot_splash.png`. |
| **Gambar 3.2** | `MainMenu` & Menu Hamburger `SettingsDrawer` | Panorama Demak Senja tanpa panel bawah, slider BGM/SFX `0-100%`, Progres Permainan & Kontrol Sentuh HP. |
| **Gambar 3.3** | `OpeningCutscene` Sinematik 4 Babak | 4 ilustrasi full-art `1280x720` dengan efek *Ken Burns* dan crossfade. |
| **Gambar 3.4** | Level 1 (Keraton Demak) & Tantangan 1A/1B | Peta Lossless pixel-art, Y-Sort bangunan, dialog Lontar Ki Wira, puzzle *Drag & Drop* 1A. |
| **Gambar 3.5** | Level 2 (Pelabuhan) & Tantangan 2A/2C | Peta Portolan Nusantara 2A & arkade Bongkar Muat Rempah 2C dengan briefing & hitung mundur. |
| **Gambar 3.6** | Level 3 (Malaka 3A), Galeri 3B & `EndingScreen` | Peta Selat Malaka, 6 foto warisan nyata, 3 medali emas seragam & epilog Pahlawan Nasional 2023. |

---

## BAB IV - PENGUJIAN DAN EVALUASI

### 4.1 Metode Pengujian

Pengujian dilakukan melalui **tiga lapis metode**:
1. **Validasi Skema Data & Aset Otomatis (`python Tests/validate_data.py`):** Memeriksa integritas JSON, kelengkapan tag sumber dan sitasi referensi, distribusi kunci jawaban kuis, jalur `res://`, cakupan glyph TTF Web, konfigurasi HiDPI/branding resmi, serta kelengkapan 8 BGM + 3 Ambient + `default_bus_layout.tres`.
2. **Pengujian Unit, Integrasi & Regresi Headless (`Tests/TestRunner.tscn`):** Menjalankan **16 suite otomatis** langsung di Godot Engine 4.7.2 headless untuk menguji InputMap, logika skor, persistensi save/load, seluruh 20 scene, seluruh 7 mini-game, sistem map modular, sistem audio dinamis v11, dan regresi UI/Web.
3. **Pengujian Fungsional & Visual Lintas Platform:** Pengecekan render OpenGL3 `1280x720`, audit endpoint lokal GitHub Pages (`probe_gh_pages.py`), uji coba browser desktop & HP (tampilan Ultra-HD, ikon PWA, respons sentuh), serta audit kualitas audio via `ffmpeg` (`volumedetect` & `silencedetect`).

### 4.2 Pengujian Fungsional (6 Skenario Wajib)

**Tabel 4.1 Tabel 6 Skenario Pengujian Fungsional Wajib**

| No. | Fitur Diuji | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :--- | :--- | :--- | :---: |
| 1 | **Menu utama** | Buka game (Splash -> klik/Enter), uji tombol *Mulai/Lanjutkan*, *Pilih Level*, *Petunjuk*, *Tentang*, *Keluar*, serta Menu Hamburger (*Reset Progres*, slider BGM/SFX, Layar Penuh, Kontrol Sentuh HP). | Berpindah ke sub-layar terkait dengan tata letak bersih, ikon resmi, progres akurat, dan pengaturan tersimpan. | Seluruh scene menu, *Opening Cutscene* 4 babak, `SettingsDrawer`, & `reset_progress` lulus suite otomatis (`424 PASSED`); tampilan Web/ikon terverifikasi (`1265fa9`). | **Lulus** |
| 2 | **Petunjuk** | Membuka menu *Petunjuk* dari Menu Utama maupun dari Menu Hamburger saat bermain. | Instruksi kontrol (`WASD`/Panah/`Shift`/`E`/`M`/`ESC`/HP), aturan skor (`+30/+35/+10/+5/0`), dan label `FAKTA`/`TRADISI`/`FIKSI GAME` tampil jelas. | `InstructionsScreen.tscn` dan overlay bantuan di `ModalLayer` (`layer 70`) termuat bersih tanpa error maupun glyph kotak. | **Lulus** |
| 3 | **Gameplay** | Memainkan Level 1, 2, dan 3: gerakkan karakter (`WASD`/`Shift`/klik lantai/HP), berinteraksi dengan NPC/Arsip (`E`/klik), selesaikan 7 tantangan (1A-3B), dan buka `Peta [M]`. | Karakter bergerak mengikuti kolisi grid `24x24` px, bangunan menyortir depan/belakang (`Y-Sort` + fade `0.48`), dan level terbuka bertahap (`1 -> 2 -> 3`). | Teruji pada suite `[8/14]`, `[10/14]`, `[11/14]`, `[12/14]`, `[15/15]`, dan `[16/16]`: `AStarGrid2D`, kecepatan `195/275 px/s`, 7 mini-game, serta audio per level & `bgm_minigame` lolos `0` gagal. | **Lulus** |
| 4 | **Sistem skor** | Cek skor awal (`0`), arsip (`+5`), tantangan/kuis benar (`+10`), `SpiceCatchGame` (`+35`), salah (`0`), misi utama (`+30`), serta simpan/muat ulang (`user://save_data.json`). | Skor bertambah sesuai aturan, tidak tergandakan pada item yang sama, dan tetap tersimpan saat game dimuat ulang. | Suite `[2/14]` dan `[3/14]` mengonfirmasi aturan skor, anti-duplikasi, *high-water mark* kuis, persistensi JSON, dan pemulihan file korup. | **Lulus** |
| 5 | **Umpan balik** | Memberi jawaban benar maupun salah pada seluruh 7 tantangan (1A, 1B, 2A, 2B, 2C, 3A, dan kuis 10 soal 3B). | Jawaban salah memberi `0` poin disertai pesan korektif historis dan opsi coba lagi; jawaban benar memberi poin + penjelasan sumber. | Terverifikasi penuh di suite `[10/14]`, `[11/14]`, dan `[15/15]`, termasuk regresi tombol *Tutup* setelah selesai dan *retry* pada `SpiceCatchGame`. | **Lulus** |
| 6 | **Akhir permainan** | Menyelesaikan Level 3 hingga layar *Ending*, membandingkan nilai kuis `< 70%` vs `>= 70%`, dan menekan *Main Lagi* / *Menu*. | Status akhir, total skor, persentase kuis, epilog Pahlawan Nasional 2023, serta Lencana *De Kranige Dame* (khusus `>= 70%`) tampil benar. | Batas `69%` vs `70%` dan `EndingScreen.tscn` lolos suite `[2/14]`, `[8/14]`, dan `[13/14]` dengan `0` kegagalan. | **Lulus** |

*(Catatan: penguji manual dari anggota 3 dapat melampirkan bukti tambahan berupa tangkapan layar dan masukan responden uji pengguna akhir bila dilakukan uji coba ke teman/siswa di luar tim.)*

### 4.3 Pengujian Gameplay & Performa Lintas Platform

- **Validasi Data Otomatis (`Tests/validate_data.py`):** **753 checks passed, 0 errors**.
- **Suite Otomatis Godot Headless (`Tests/TestRunner.tscn`):** **424 PASSED, 0 FAILED** pada **16 suite pengujian**, exit code `0`, dan **0 ObjectDB leak**.
- **Higienitas Teks (`check_hygiene.py`):** Bebas karakter tanda hubung panjang (`EM_DASH_HITS: 0`), bebas ikon diamond template (`DIAMOND_HITS: 0`), dan penulisan nama *"Pangeran Hadirin"* konsisten di seluruh teks live JSON.
- **Performa & Ketajaman Visual Web/HP:**
  - Layar laptop/Retina merender pada resolusi native berkat `allow_hidpi=true` + shader `pixel_crisp.gdshader` + 4 peta **Lossless**.
  - Layar HP ber-DPR tinggi dibatasi **Smart DPR Cap `<= 2`** di `/play/index.html` serta optimasi redraw `MapLivingFX`/minimap/Y-Sort sehingga beban WebGL2 tetap ringan.
- **Probe Server Lokal GitHub Pages (`probe_gh_pages.py`):** Seluruh endpoint (`/`, `/play/`, `/robots.txt`, `/sitemap.xml`, `/assets/og-cover.jpg`, `/play/index.js`) mengembalikan **HTTP 200** (`GH_PAGES_PROBE_OK`).

### 4.4 Evaluasi Aspek Edukasi

Game ini mengintegrasikan unsur edukasi langsung ke dalam mekanik permainan (bukan sekadar kuis tempelan):

**Tabel 4.2 Pemetaan Tujuan Pembelajaran ke Aktivitas Permainan**

| Tujuan Pembelajaran / Nilai | Aktivitas Game yang Mengajarkan | Bentuk Evaluasi & Umpan Balik |
| :--- | :--- | :--- |
| Memahami urutan konflik suksesi Demak & penobatan 1549 | Level 1: 3 Arsip + **1A Puzzle Kronologi** (*Drag & Drop*) | Validasi urutan kronologis 5 peristiwa + penjelasan ringkasan sejarah |
| Berpikir kritis membedakan fakta sejarah vs sastra babad | Seluruh dialog/arsip berbadge `FAKTA`/`TRADISI`/`FIKSI GAME` + **1B Investigasi *Tapa Wuda*** | Pemilihan minimal 2 kartu bukti pendukung + kesimpulan tafsir objektif |
| Memahami ekonomi maritim *commenda* & komoditas Nusantara | Level 2: **2A Niaga *Commenda*** (Peta Portolan) + **2C Bongkar Muat Rempah** | Ketepatan rute 4 bandar & pengenalan komoditas ekspor/impor + catatan singkat tiap item |
| Memahami diplomasi maritim & solidaritas Nusantara | Level 2: **2B Diplomasi** (Johor 1550, Hitu 1565, Aceh 1573) | Pengambilan keputusan aliansi beserta umpan balik dampaknya |
| Menelaah strategi militer secara objektif tanpa bias kemenangan | Level 3: **3A Ekspedisi Malaka 1551 & 1574** | Skenario taktis (`3` Semangat Armada) + layar refleksi sebab kegagalan |
| Mengenal warisan budaya Jepara & keteladanan Pahlawan Nasional | Level 3: **3B Galeri 6 Foto Nyata** + **Evaluasi 10 Soal** + `EndingScreen` | Skor kuis (`>= 70%` meraih *De Kranige Dame*) + epilog 10 November 2023 |

### 4.5 Hasil dan Pembahasan

Hasil pengujian menunjukkan seluruh fitur inti dari layar pembuka hingga ending, 3 level eksplorasi modular, 9 arsip sejarah, 7 tantangan edukatif, penyimpanan progres otomatis, sistem audio dinamis 4-bus, serta ekspor lintas platform (Windows `.exe` dan Web HTML5) berjalan stabil dengan **`0` error validasi** dan **`0` kegagalan uji otomatis**.

Pemisahan konten (`Data/*.json`) dari kode (`Scripts/*.gd`) terbukti mempercepat proses revisi ejaan sejarah, penyesuaian dialog, serta penambahan fitur baru (seperti penambahan arkade 2C *Bongkar Muat Rempah* dan pembaruan cutscene full-art 4 babak) tanpa merusak sistem inti. Dari sisi audio, remastering 8 BGM dan 3 ambient loop dengan total hanya **`12,44 MiB`** berhasil menghilangkan jeda sunyi loop lama, menghadirkan musik khusus untuk Level 3 (`bgm_level3.ogg`) dan arkade 2C (`bgm_minigame.ogg`), sekaligus menjaga kualitas speaker HP lewat headroom true peak `-1,2` s.d. `-3,3 dB`.

### 4.6 Kendala dan Solusi (`BUG-001` s.d. `BUG-017`)

**Tabel 4.3 Daftar Pelacakan Bug dan Penyelesaian**

| ID | Modul | Deskripsi Kendala / Bug | Tingkat | Solusi & Status (`Fixed`) |
| :--- | :--- | :--- | :---: | :--- |
| **BUG-001** | `BaseLevelArena.gd` | Parse error headless Godot 4.7 akibat `class_name` belum terindeks & type inference `Variant`. | Kritis | Gunakan `extends` path langsung & explicit type (`ccdf0e6`). |
| **BUG-002** | `GameplayHUD.gd` | `get_child(0)` sempat menargetkan dim backdrop bukan `CenterContainer`. | Kritis | Penamaan node `"Center"` dan akses via `get_node("Center")` (`455c6be`). |
| **BUG-003** | `level3_heritage_quiz.json` | Mayoritas kunci jawaban kuis awal berada di indeks `0`. | Sedang | Distribusi merata indeks 0-3 + cek otomatis di `validate_data.py` (`8a2591b`). |
| **BUG-004** | `project.godot` | Event InputMap tersimpan dengan `device:16` sehingga keyboard standar tidak cocok. | Kritis | Ubah menjadi `device:-1` (`ALL_DEVICES`) + 24 assertion uji (`09b1d99`). |
| **BUG-005** | `GameplayHUD.gd` | Menekan `ESC` saat mini-game membuka Pause di belakang mini-game (*soft-lock*). | Kritis | Pindahkan modal HUD ke `ModalLayer` (`layer = 70`) + guard `is_interaction_locked()` (`09b1d99`). |
| **BUG-006** | `GameManager` / `MissionManager` | Langkah misi tengah-level belum tersimpan & batal dialog memicu sinyal selesai. | Tinggi | Simpan `completed_mission_steps`, hubungkan `progress_reset`, tambah `close_dialogue(false)` (`09b1d99`). |
| **BUG-007** | `AudioManager.gd` | Kebocoran memori 21 instance `AudioStreamWAV` saat keluar (*ObjectDB leak*). | Sedang | Bersihkan seluruh stream & tween di `_exit_tree()` + isolasi save test (`09b1d99`). |
| **BUG-008** | Mini-Game & UI | Pesan replay masih menulis `(+10 Poin)` saat skor `0`, kurang autowrap, & mismatch kunci dokumen. | Sedang | Pesan poin dinamis, autowrap, auto-scaling sprite/BG, sinkron `docs/01` (`09b1d99`). |
| **BUG-009** | `MainMenu` / `Cutscene` | Urutan `expand_mode` membuat ilustrasi bergeser saat skala jendela berubah. | Tinggi | Perbaiki hierarki container & konversi scene ke `.tscn` tereditabel (`f25c594`, `3fb39c2`). |
| **BUG-010** | `MainMenu.tscn` / `CheckBox` | Duplikasi pohon/bangunan, kapal di luar air, dan kontras `CheckBox` menyatu dengan lontar. | Tinggi | Rapikan posisi kapal/pohon, naikkan kontras teks, konsolidasi ke Hamburger `SettingsDrawer` (`42f7a34`, `63915db`). |
| **BUG-011** | Mini-Game / `HUD` | *Close* pasca-selesai tidak memicu kelulusan, sinyal ganda, klik jauh langsung interaksi, & jalan terlalu cepat. | Tinggi | Perbaiki status selesai, blokir emit ganda, *walk-then-interact*, `FOCUS_NONE`, kecepatan `195/275 px/s` (`11034e2`, `c1c54da`). |
| **BUG-012** | Level 1-3 & Map | Peta datar statis membuat karakter dapat menimpa bangunan. | Kritis | Migrasi ke **Hybrid 2D Modular**: `TileMapLayer` `24x24` + `AStarGrid2D` + `Polygon2D` `MapProps` Y-Sort (`59d75b8`). |
| **BUG-013** | `builds/web/` | Godot membuat berkas `.import` di folder hasil ekspor Web. | Rendah | Tambahkan `builds/.gdignore` dan ekspor ulang (`0` `.import`). |
| **BUG-014** | `DialogueManager` / Quiz | Fokus awal tombol dialog Ki Wira putih-di-atas-krem & ejaan *"Hadiri"* belum seragam. | Tinggi | Override `focus`/`font_focus_color`/`font_disabled_color` gelap & seragamkan *"Pangeran Hadirin"* (`bfb3321`). |
| **BUG-015** | Font Web / `StyleBox` / HP | Muncul kotak glyph Unicode di Web, bug fokus+hover krem, & beban WebGL2 HP berat. | Tinggi | Fallback `PlusJakartaSans` + ikon `StatusBadge`, fokus `draw_center=false`, throttle VFX/HUD (`7d06b7e`). |
| **BUG-016** | `project.godot` / `.import` | Grafik Web/HP burik (`allow_hidpi=false`, skip shader Web, peta Lossy) & ikon robot Godot. | Tinggi | Aktifkan `allow_hidpi=true` + Smart DPR `2.0x` + Lossless 4 peta + `app_icon.png` & `boot_splash.png` (`3c2b7f0`). |
| **BUG-017** | `AudioManager` / BGM | Jeda sunyi `0,62-4,61 dtk`, `bgm_level3` meminjam `bgm_cutscene`, audio putus 1 player, & SFX terpotong. | Tinggi | Remaster 8 BGM seamless + 3 ambient + Dual-Deck Crossfade + Low-Pass Ducking + 6-channel SFX Pool (`574393e`). |

---

## BAB V - PENUTUP

### 5.1 Kesimpulan

Pengembangan game edukasi sejarah **Jejak Sang Ratu: Kejayaan Jepara** telah berhasil diselesaikan sesuai tujuan proyek dan ketentuan tugas PjBL 5 minggu dengan hasil akhir sebagai berikut:
1. Game mengangkat kisah kepemimpinan maritim **Ratu Kalinyamat** (1549-1579, Pahlawan Nasional RI 2023) secara objektif, sensitif budaya, dan berbasis 4 referensi sejarah (`S1-S4`) dengan label transparansi wajib **`FAKTA`**, **`TRADISI`**, dan **`FIKSI GAME`**.
2. Arsitektur **Godot Engine 4.7.2 Data-Driven** berhasil memisahkan `16` berkas JSON konten dari `32` skrip GDScript dan `20` scene `.tscn`, menghadirkan eksplorasi 2D modular (`TileMapLayer` + `AStarGrid2D` + `Y-Sort`), **9 arsip**, **7 tantangan lintas genre**, sistem skor anti-duplikasi, simpan otomatis lintas platform, serta **Sistem Audio Dinamis v11** (8 BGM seamless loop + 3 ambient + 4 audio bus + Dual-Deck Crossfade + Low-Pass Ducking + 6-channel SFX pool).
3. Seluruh pengujian otomatis lolos sempurna (**`753` checks validasi Python, `0` errors** dan **`424 PASSED, 0 FAILED` pada 16 suite Godot headless**). Produk final telah diekspor sebagai **`JejakSangRatu.exe` (`127,32 MiB`)**, **Web HTML5 (`61,61 MiB`, 9 berkas, `0` `.import`)** yang aktif di GitHub Pages (`1265fa9`), serta **video trailer demonstrasi MP4 (`40,13 MiB`)**.

### 5.2 Saran Pengembangan

Untuk pengembangan lanjutan setelah tugas kuliah ini, beberapa peningkatan yang dapat dilakukan meliputi:
1. **Pengisian Suara (Voice Over) Dialog Tokoh Utama:** Menambahkan sulih suara singkat berbahasa Indonesia untuk prolog, Ki Wira, Ratu Kalinyamat, dan Kiai Demang Laksamana guna meningkatkan imersi narasi.
2. **Ekspor Paket Android Native (`.apk`):** Mengembangkan kontrol sentuh lebih jauh menjadi build APK/AAB native untuk instalasi langsung di Google Play Store atau perangkat sekolah tanpa bergantung pada kuota muat awal browser.
3. **Evaluasi Uji Coba Lapangan (*Pre-Test & Post-Test*):** Melaksanakan pengujian pengguna kepada siswa SMP/SMA dengan instrumen kuesioner untuk mengukur peningkatan pemahaman sejarah dan efektivitas UX secara kuantitatif.
4. **Dukungan Multibahasa (Inggris):** Menyediakan opsi alih bahasa Indonesia-Inggris menggunakan arsitektur JSON `Data/` yang sudah terpisah agar kisah maritim Ratu Kalinyamat dapat menjangkau audiens internasional.

---

## BAGIAN AKHIR / LAMPIRAN

### Daftar Pustaka

1. Hayati, Chusnul, dkk. (2000). *Peranan Ratu Kalinyamat di Jepara pada Abad XVI*. Semarang: Universitas Diponegoro (UNDIP) & *"Ratu Kalinyamat: Ratu Jepara yang Pemberani"*.
2. Sulistyanto, Bambang. (2019). *Ratu Kalinyamat: Sejarah atau Mitos?* Jakarta: Pusat Penelitian Arkeologi Nasional (Puslit Arkenas).
3. Achmad, Sri Wintala. (2020). *Melacak Gerakan Perlawanan dan Laku Spiritualitas Ratu Kalinyamat*. Yogyakarta: Araska.
4. El-Zastrow, Ngatawi (2020), FIN UNUSIA & Jo, Beni (2023), *Tirto.id*. Informasi penetapan resmi Ratu Kalinyamat sebagai Pahlawan Nasional Republik Indonesia (10 November 2023).
5. Godot Engine Documentation (4.7). *Audio Buses, Compatibility Renderer, TileMapLayer, AStarGrid2D, and Web Export*. https://docs.godotengine.org/

---

### Lampiran 1: Pembagian Tugas Anggota

**Tabel L1.1 Identitas dan Pembagian Peran Anggota Kelompok**

| No. | NIM / Nama Mahasiswa | Peran | Tanggung Jawab Utama |
| :-: | :--- | :--- | :--- |
| 1 | `[Isi NIM]` / **Chika Anggraini** | Game Designer / Project Manager | Konsep game, riset sumber sejarah (`S1-S4`), GDD, storyboard, flowchart, naskah JSON (`Data/`), koordinasi tim, BAB I-II. |
| 2 | `[Isi NIM]` / **Ahmad Zuhri Fahrudin** | Game Programmer / Developer | Setup engine Godot 4.7.2, arsitektur autoload & skrip, map 2D modular & 7 mini-game, sistem audio dinamis & mastering, skor/save, pengujian otomatis, build Windows/Web & GitHub Pages, BAB III (3.1, 3.2, 3.5-3.7), Lampiran 5 & 7. |
| 3 | `[Isi NIM]` / **Diva Anggi Wulan Maulida** | UI/UX Designer / Asset Creator / Tester | Desain UI/UX Figma, pembuatan & penyetoran aset grafis/karakter/menu/ikon (`Assets/`), pengujian manual 6 skenario & verifikasi tampilan, slide PPT, video demo, BAB III (3.3, 3.4, 3.8), BAB IV. |

---

### Lampiran 2: Timeline Pengerjaan 5 Minggu

**Tabel L2.1 Rencana Kontribusi dan Timeline 5 Minggu (23 November - 27 Desember 2026)**

| Minggu | Periode | Fase / Milestone | Anggota 1 (Chika) | Anggota 2 (Zuhri) | Anggota 3 (Anggi) |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **1** | 23-29 Nov 2026 | Fase 1 (`M1`) | GDD, riset `S1-S4`, dan rancangan gameplay | Setup repo GitHub, Godot 4.7.2, struktur folder, kontrak `docs/00-03` | Storyboard visual dan referensi aset palet Relief Mantingan |
| **2** | 30 Nov-6 Des 2026 | Fase 2 & 3 (`M2`) | Review desain, naskah & mekanisme | 6 Autoload inti, 6 layar UI, *playable prototype* Level 1 | Desain UI/UX & 22 aset karakter/map tahap awal |
| **3** | 7-13 Des 2026 | Fase 4 & 5 (`M3 Alpha`) | Evaluasi alur & konten sejarah Level 2-3 | Implementasi Level 2, Level 3, Galeri Warisan, Kuis 10 Soal & Ending | Paket UI Main Menu *Demak Senja* & integrasi aset/audio |
| **4** | 14-20 Des 2026 | Fase 6 Bag. 1 (`M4 Beta`) | Evaluasi kesesuaian edukasi & label sumber | Validasi otomatis, `TestRunner`, bug fixing (`BUG-001` s.d. `BUG-017`), map modular, audio v11 | Testing manual, masukan tampilan & pencatatan temuan |
| **5** | 21-27 Des 2026 | Fase 6 Bag. 2 (`M5 Final`) | Finalisasi konsep & bagian laporan | Build final `.exe`/Web, deploy GitHub Pages (`1265fa9`), trailer MP4, source code `574393e` | Dokumentasi screenshot akhir, slide PPT & finalisasi laporan |

---

### Lampiran 3: Dokumentasi Progres Mingguan (Minggu 1 s.d. Minggu 5)

Seluruh laporan mingguan lengkap tersimpan di dalam folder `docs/weekly_reports/`:
- **Minggu 1** (`docs/weekly_reports/minggu_1.md`): Setup Godot 4.7.2, InputMap, `.gitignore`, repositori GitHub, serta kontrak tim `docs/00`-`03` (commit `4652113`).
- **Minggu 2** (`docs/weekly_reports/minggu_2.md`): 6 Autoload inti, 6 layar UI navigasi, *playable prototype* Level 1, integrasi 22 aset visual awal Diva Anggi, validasi `407` checks & `164` assertions (commit `455c6be`, `ccdf0e6`, `f66d332`, `d56521c`).
- **Minggu 3** (`docs/weekly_reports/minggu_3.md`): Implementasi penuh Level 2 (`2A Commenda`, `2B Diplomasi`), Level 3 (`3A Ekspedisi`, `3B Galeri & Evaluasi 10 Soal`), dan `EndingScreen` (commit `f4ab25d`, `55b1749`).
- **Minggu 4** (`docs/weekly_reports/minggu_4.md`): Penyusunan suite validasi `Tests/validate_data.py` & `Tests/TestRunner.tscn`, dokumentasi perbaikan `BUG-001` s.d. `BUG-008`, dan kesiapan ekspor (commit `8a2591b`, `09b1d99`).
- **Minggu 5** (`docs/weekly_reports/minggu_5.md`): Revisi final v5-v11 mencakup peta Hybrid 2D Modular (`59d75b8`), trailer video MP4 (`eba1485`, `a425d3d`), UX/Drag & Drop/Peta Portolan/6 foto nyata (`bfb3321`), cutscene full-art 4 babak & medali emas (`1ff3f3c`), Dual-License & watermark (`1d6c9b3`), perbaikan glyph Web & optimasi HP (`7d06b7e`), Ultra-HD Lossless + Smart DPR `2.0x` + ikon/splash resmi (`3c2b7f0`), hingga Sistem Audio Dinamis v11 & deploy GitHub Pages (`1265fa9`, `574393e`).

---

### Lampiran 4: Hasil Pengujian Otomatis & Audit Audio v11

1. **`python Tests/validate_data.py`:** `Total checks passed: 753`, `0 errors`.
2. **`Tests/TestRunner.tscn --quit` (Godot 4.7.2 Headless):** `=== SUMMARY: 424 PASSED, 0 FAILED ===` across `16` suites (`exit 0`, bebas *ObjectDB leak*).
3. **Higienitas Teks (`check_hygiene.py`):** `EM_DASH_HITS: 0`, `DIAMOND_HITS: 0`.
4. **Probe Deployment Web (`probe_gh_pages.py`):** `HTTP 200` pada `/`, `/play/`, `/robots.txt`, `/sitemap.xml`, `/assets/og-cover.jpg`, dan `/play/index.js` (`GH_PAGES_PROBE_OK`).

**Tabel L4.1 Audit Kualitas Audio Mastering v11 (8 BGM + 3 Ambient)**

| Berkas Audio (`.ogg`) | Ukuran | Durasi | Bitrate VBR | Mean Volume | Max Peak | Jeda Sunyi |
| :--- | :---: | :---: | :---: | :---: | :---: | :-: |
| `bgm_cutscene.ogg` | `1.288.417 B` | `00:02:03.15` | `83 kb/s` | `-17.9 dB` | `-2.8 dB` | `0` |
| `bgm_ending.ogg` | `1.622.779 B` | `00:02:46.16` | `78 kb/s` | `-18.2 dB` | `-3.3 dB` | `0` |
| `bgm_level1.ogg` | `1.513.941 B` | `00:02:35.10` | `78 kb/s` | `-18.0 dB` | `-1.2 dB` | `0` |
| `bgm_level2.ogg` | `1.567.234 B` | `00:02:48.60` | `74 kb/s` | `-18.4 dB` | `-2.8 dB` | `0` |
| `bgm_level3.ogg` (Gemini Web) | `1.732.835 B` | `00:02:50.46` | `81 kb/s` | `-18.3 dB` | `-2.6 dB` | `0` |
| `bgm_menu.ogg` | `1.711.054 B` | `00:02:47.02` | `81 kb/s` | `-18.2 dB` | `-2.8 dB` | `0` |
| `bgm_minigame.ogg` (Gemini Web) | `1.706.114 B` | `00:02:49.14` | `80 kb/s` | `-18.7 dB` | `-3.3 dB` | `0` |
| `bgm_penobatan.ogg` | `1.425.235 B` | `00:02:25.89` | `78 kb/s` | `-18.5 dB` | `-3.3 dB` | `0` |
| `amb_level1_keraton.ogg` | `157.153 B` | `00:00:16.00` | `78 kb/s` | `-28.3 dB` | `-13.8 dB` | `0` |
| `amb_level2_pelabuhan.ogg` | `156.782 B` | `00:00:16.00` | `78 kb/s` | `-24.4 dB` | `-8.2 dB` | `0` |
| `amb_level3_malaka.ogg` | `157.664 B` | `00:00:16.00` | `78 kb/s` | `-23.6 dB` | `-8.4 dB` | `0` |
| **TOTAL (11 Berkas)** | **`13.039.208 B` (`12,44 MiB`)** | - | - | - | - | **`0`** |

---

### Lampiran 5: Link Repository, Source Code & Panduan Q&A UAS

- **Tautan Repository GitHub:** https://github.com/zorowush/GameRatuKalinyamat (`main`: `574393e` | `gh-pages`: `1265fa9`)
- **Berkas Lisensi:** `LICENSE` (Kode: **MIT**, Aset & Naskah: **CC BY-NC-SA 4.0**, Font: **SIL OFL 1.1**)
- **Ringkasan Q&A Teknis Presentasi UAS:**
  1. *Pemisahan data sejarah vs kode:* Seluruh konten disimpan pada `16` berkas UTF-8 JSON di `Data/` dan dimuat melalui `AssetLoader.load_json_file()`, sehingga Game Designer dapat menyunting teks tanpa menyentuh skrip.
  2. *Kolisi & kedalaman peta 2D:* Kombinasi `TileMapLayer` (`MapGridLayer` `24x24` px), `AStarGrid2D`, dan `Polygon2D` `MapProps` ber-Y-Sort dengan fade transparan `0.48`.
  3. *Anti-duplikasi skor & pencegahan soft-lock UI:* Dictionary `scored_challenges` + *high-water mark* skor kuis di `GameManager.gd`, serta `ModalLayer` (`layer = 70`) + guard `is_interaction_locked()` di `GameplayHUD.gd`.
  4. *Pengujian otomatis & build lintas platform:* `validate_data.py` (`753` checks) + `TestRunner.tscn` (`424 PASSED`), ekspor CLI ke `builds/windows/JejakSangRatu.exe` (`127,32 MiB`) dan `builds/web/` (`61,61 MiB`, `0` `.import`).
  5. *Grafik Ultra-HD ringan di Web/HP & Audio Dinamis:* `allow_hidpi=true` + shader `pixel_crisp` + 4 peta Lossless + **Smart DPR Cap `<= 2`** di `/play/index.html`, fallback font Web `PlusJakartaSans`, serta 8 BGM + 3 Ambient seamless loop melalui Dual-Deck Crossfade, Low-Pass Ducking, dan 6-channel SFX Pool.

---

### Lampiran 6: Link Video Demonstrasi & Demo Web Live

- **Landing Page SEO & Panduan Pemain:** https://zorowush.github.io/GameRatuKalinyamat/
- **Main Langsung di Browser (Desktop & HP):** https://zorowush.github.io/GameRatuKalinyamat/play/
- **Berkas Video Trailer Demonstrasi Lokal:** `builds/video/JejakSangRatu_Trailer_Demo.mp4` (`1280x720`, `30 FPS`, durasi `00:01:16.00`, ukuran `40,13 MiB`, codec `H.264 High + AAC 48 kHz`, watermark halus pojok kanan bawah).
- **Tautan Unggahan Video (YouTube/Google Drive):** `[Tambahkan tautan unggahan video sebelum pengumpulan PDF final]`

---

### Lampiran 7: Bukti Kontribusi Masing-Masing Anggota

*(Disinkronkan dengan `docs/06_formulir_kontribusi_individu.md`)*

#### 1. Formulir Anggota 1 - Chika Anggraini (Game Designer / Project Manager)
> **Status Pengisian:** Diisi dan dilengkapi secara mandiri oleh **Chika Anggraini** sebelum kompilasi akhir laporan kelompok.

#### 2. Formulir Anggota 2 - Ahmad Zuhri Fahrudin (Game Programmer / Developer)

| Komponen | Isian Mahasiswa |
| :--- | :--- |
| **Nama dan NIM** | Ahmad Zuhri Fahrudin / `[Isi NIM]` |
| **Peran dalam kelompok** | Game Programmer / Developer |
| **Tugas utama** | Arsitektur Godot 4.7.2, `6` autoload, `32` skrip GDScript, `20` scene `.tscn`, `7` mini-game, sistem audio dinamis v11 + mastering, sistem skor/save, pengujian otomatis, build Windows/Web, serta publikasi GitHub Pages & SEO. |
| **Pekerjaan yang telah diselesaikan** | Setup proyek & InputMap, 6 Autoload inti, eksplorasi Hybrid 2D Modular (`TileMapLayer` + `AStarGrid2D` + `Y-Sort`), 7 mini-game (1A-3B termasuk *Drag & Drop* 1A, peta portolan 2A/3A, arkade 2C, galeri 6 foto nyata 3B), `OpeningCutscene` sinematik 4 babak & 3 medali emas, perbaikan glyph Web & kontras fokus (`7d06b7e`), pemulihan grafik Ultra-HD Lossless + Smart DPR `2.0x` + `app_icon.png`/`boot_splash.png` (`3c2b7f0`), remaster 8 BGM seamless + 3 ambient + Dual-Deck Crossfade + Low-Pass Ducking + 6-channel SFX pool (`574393e`), trailer MP4, `753` checks & `424` tests, serta rilis Windows (`127,32 MiB`) & Web (`61,61 MiB`, `gh-pages` `1265fa9`). |
| **Hasil pekerjaan/luaran** | Repositori `https://github.com/zorowush/GameRatuKalinyamat.git`, demo live `https://zorowush.github.io/GameRatuKalinyamat/`, build Windows & Web v11, suite pengujian otomatis, trailer demo MP4, dan draf teknis `BAB III` Programmer (`docs/05_draft_bab3_programmer.md`). |
| **Kendala yang dihadapi** | Konflik layering Pause Menu vs mini-game, `InputMap device:16`, peta datar tertimpa pemain, kotak glyph Unicode & kontras fokus di Web, kanvas burik saat HiDPI nonaktif, ikon bawaan Godot, serta jeda sunyi 1-4,6 detik & potongan transisi audio. |
| **Solusi yang dilakukan** | `ModalLayer` (`layer = 70`), `device = -1`, migrasi `TileMapLayer` + `AStarGrid2D` + `MapProps` Y-Sort, fallback `PlusJakartaSans` + `StatusBadge` + fokus `draw_center=false`, `allow_hidpi=true` + Smart DPR `2.0x` + branding resmi, serta remaster audio `-16 LUFS` & arsitektur 4-bus di `AudioManager.gd`. |
| **Bukti kontribusi** | Lihat Tabel L7.1 (`git log main` & `gh-pages`) di bawah, direktori `Scripts/`, `Scenes/`, `Assets/Audio/`, `Tests/`, dan `docs/03`-`06`. |
| **Refleksi pembelajaran** | Memperoleh pengalaman langsung membangun arsitektur data-driven Godot 4, *automated regression testing*, optimasi grafis Ultra-HD di Web/HP, serta audio mastering dan sistem suara adaptif. |

**Tabel L7.1 Riwayat Commit Teknis Ahmad Zuhri Fahrudin (`git log main` & `gh-pages`)**

| Fase / Pembaruan | Lingkup Pekerjaan | Commit |
| :--- | :--- | :--- |
| **Fase 1 (M1)** | Setup proyek Godot 4.7.2, InputMap, struktur folder, kontrak tim & laporan M1 | `4652113` |
| **Fase 2 (M2 Awal)** | 6 Autoload inti, tema visual & 6 layar UI navigasi | `455c6be` |
| **Fase 3 (M2 Akhir)** | Kit eksplorasi 2D reusable & implementasi Level 1 (1A & 1B) | `ccdf0e6` |
| **Fase 4 (M3 Bag. 1)** | Implementasi Level 2 (4 JSON, 2A *Commenda* & 2B Diplomasi) | `f4ab25d` |
| **Fase 5 (M3 Bag. 2)** | Implementasi Level 3 (3A Ekspedisi, 3B Galeri & Kuis 10 Soal, Ending) | `55b1749` |
| **Fase 6 (M4)** | Validasi otomatis, `TestRunner`, perbaikan `BUG-001` s.d. `BUG-008`, `export_presets.cfg` | `8a2591b`, `09b1d99` |
| **Integrasi Aset & UI Lontar (v1-v2)** | Integrasi 22 aset Anggi, 26+1 aset Main Menu, Cutscene, 4 font, BGM, `NusantaraMapWidget` | `f66d332`, `d56521c`, `f25c594`, `78070b6`, `b20430d` |
| **Revisi Desain & Bug Sprint (v3-v4)** | Kontras `CheckBox`, editor `.tscn`, peta top-down, `SpiceCatchGame` 2C, `SettingsDrawer`, `195/275 px/s` | `42f7a34` s.d. `c1c54da` |
| **Map Hybrid 2D Modular & Trailer v5** | Migrasi `TileMapLayer` + `AStarGrid2D` + `Polygon2D` Y-Sort & trailer MP4 | `c69fe64`, `59d75b8`, `eba1485`, `a9e165f` |
| **Revisi UX, Peta Portolan & OGG (v6)** | UI bersih, *Drag & Drop* 1A, *"Pangeran Hadirin"*, peta 2A/3A, 6 foto 3B, OGG, `BUG-014` | `bfb3321` |
| **Cutscene, Lisensi & Pages (v7-v8)** | 4 lukisan `1280x720` & medali emas, GitHub Pages SEO & trailer v8, Dual-License & watermark | `1ff3f3c`, `a425d3d`, `1d6c9b3` |
| **Web Glyph, Kontras & Optimasi HP (v9)** | Fallback `PlusJakartaSans`, `StatusBadge`, fokus `draw_center=false`, throttling WebGL2 | `7d06b7e` |
| **Ultra-HD, Smart DPR & Ikon Resmi (v10)** | `allow_hidpi=true`, shader `pixel_crisp` Web, 4 peta Lossless, Smart DPR `2.0x`, ikon & splash resmi | `3c2b7f0` |
| **Sistem Audio Dinamis & Laporan (v11)** | Remaster 8 BGM seamless + 3 ambient, 4 bus, Dual-Deck Crossfade, Ducking, SFX pool, docs fokus Programmer | `1265fa9` (`gh-pages`), `574393e` (`main`) |

#### 3. Formulir Anggota 3 - Diva Anggi Wulan Maulida (UI/UX Designer / Asset Creator / Tester)
> **Status Pengisian:** Diisi dan dilengkapi secara mandiri oleh **Diva Anggi Wulan Maulida** sebelum kompilasi akhir laporan kelompok.
