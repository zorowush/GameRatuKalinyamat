# Panduan Build Final (Windows & Web HTML5), Integrasi Aset & Deploy

Dokumen ini memandu proses ekspor game **Jejak Sang Ratu: Kejayaan Jepara** ke platform **Windows Desktop (`.exe`)** dan **Web (HTML5 single-thread)** menggunakan `export_presets.cfg` yang sudah dikonfigurasi dan diuji pada codebase v5 final (`59d75b8`).

---

## 1. Prasyarat Export Templates di Godot 4.7.2
1. Buka Godot Engine `4.7.2-stable` -> buka `project.godot`.
2. Klik menu **Editor -> Manage Export Templates...** -> klik **Download and Install** untuk versi `4.7.2.stable`.
3. Pastikan di `Project -> Export...` sudah tampil 2 preset dari `export_presets.cfg`:
   - **Windows Desktop** -> output: `builds/windows/JejakSangRatu.exe` (`embed_pck = true`, sehingga hanya 1 file `.exe` siap demo offline).
   - **Web** -> output: `builds/web/index.html` (`variant/thread_support = false` / single-thread agar bebas error COOP/COEP di GitHub Pages & itch.io, dengan `vram_texture_compression/for_mobile = true`).

> **Catatan Penting (`builds/.gdignore` & Filter):**
> - Berkas kosong `builds/.gdignore` wajib dipertahankan di folder `builds/` agar Godot Editor/CLI tidak memindai `builds/web/*.png` dan tidak membuat file sampah `.import` di dalam paket build Web.
> - Kedua preset menyertakan `include_filter="Data/*.json,Data/**/*.json"` agar seluruh 16 file JSON naskah, arsip, misi, dan soal otomatis masuk ke dalam `.pck`, sementara `Tests/*` dan `docs/*` dikecualikan.

---

## 2. Checklist Pemeliharaan Aset (`Assets/` & Kompresi Web)
1. Penempatan file visual/audio mengikuti kontrak path pada `docs/01_handoff_spec_json_and_assets.md` dan daftar aktif pada `docs/02_asset_and_ai_credits.md`.
2. **Panduan Kompresi Ukuran Web (Terukur pada Build Final):**
   - Peta arena (`map_level1_keraton.png`, `map_level2_pelabuhan.png`, `map_level3_malaka.png`) dan latar menu (`bg_demak_senja.png`) merupakan penyumbang terbesar isi `index.pck`. Dengan aset final lengkap saat ini (3 peta HD-2D, 27 UI PNG MainMenu, 18 sprite/potret karakter, 4 font SIL OFL, 3 lencana, dan 6 trek BGM MP3), ukuran total **Web HTML5** terukur **74.760.168 byte (71,30 MiB / 9 berkas)** dengan `index.pck` sebesar **34.910.716 byte (33,29 MiB)** dan runtime `index.wasm` sebesar **39.514.754 byte (37,68 MiB)**.
   - Bila tim ingin memperkecil ukuran Web di bawah 40-50 MB pada optimasi lanjutan, kompres ulang 6 berkas MP3 di `Assets/Audio/BGM/` (saat ini ~3-4 MB per trek) ke OGG Vorbis bitrate `96-112 kbps` dan konversi tekstur besar bila perlu.
3. Setiap kali mengganti aset atau JSON, jalankan `python Tests/validate_data.py` (`0 errors`) lalu ekspor ulang.

---

## 3. Langkah Export & Spesifikasi Build Windows Desktop (`.exe`)
- Via Godot Editor: **Project -> Export... -> pilih "Windows Desktop" -> Export Project... -> simpan ke `builds/windows/JejakSangRatu.exe`**.
- Atau via PowerShell CLI:
  ```powershell
  New-Item -ItemType Directory -Force builds\windows | Out-Null
  & "D:\Game Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-release "Windows Desktop" builds/windows/JejakSangRatu.exe
  ```
- **Hasil Verifikasi Build Final (17 Desember 2026):**
  - Berkas: `builds/windows/JejakSangRatu.exe` (`embed_pck = true`, tunggal tanpa `.pck` terpisah).
  - Ukuran terukur: **144.079.368 byte (137,40 MiB)**.

---

## 4. Langkah Export Web (HTML5) & Deploy untuk Akses Dosen
- Via Godot Editor: **Project -> Export... -> pilih "Web" -> Export Project... -> simpan ke `builds/web/index.html`**.
- Atau via PowerShell CLI:
  ```powershell
  New-Item -ItemType Directory -Force builds\web | Out-Null
  & "D:\Game Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-release "Web" builds/web/index.html
  ```
- **Hasil Verifikasi Build Final Web (17 Desember 2026):**
  - Total berkas di `builds/web/`: **9 berkas** (`index.html`, `index.js`, `index.wasm`, `index.pck`, `index.png`, `index.icon.png`, `index.apple-touch-icon.png`, `index.audio.worklet.js`, `index.audio.position.worklet.js`) dengan **0 berkas `.import`**.
  - Total ukuran: **74.760.168 byte (71,30 MiB)** (`index.pck`: `34.910.716` B / `33,29 MiB`; `index.wasm`: `39.514.754` B / `37,68 MiB`).
- **Uji Lokal di Browser:** Jangan membuka `index.html` secara langsung lewat protokol `file://`. Jalankan server HTTP lokal:
  ```powershell
  python -m http.server 8080 --directory builds/web
  ```
  Lalu buka `http://localhost:8080` di Chrome/Edge. Klik di Splash Screen untuk membuka konteks audio browser, cek pengaturan volume pada Menu Hamburger, dan pastikan progres tersimpan di IndexedDB setelah muat ulang (`F5`).
- **Deploy ke itch.io (Rekomendasi Tercepat untuk Dosen):**
  1. Kompres isi folder `builds/web/` (9 berkas di atas, tanpa folder luar) menjadi `jejak_sang_ratu_web.zip` sehingga `index.html` tepat berada di root zip.
  2. Buat proyek baru di [itch.io](https://itch.io) -> *Kind of project: HTML* -> unggah zip -> centang *"This file will be played in the browser"* -> atur resolusi viewport `1280 x 720`.
- **Alternatif Deploy ke GitHub Pages:**
  - Salin isi `builds/web/` ke branch `gh-pages`, lalu aktifkan **Settings -> Pages -> Deploy from branch `gh-pages`**.
