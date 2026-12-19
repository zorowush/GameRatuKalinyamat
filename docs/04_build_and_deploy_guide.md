# Panduan Build Final (Windows & Web HTML5), Integrasi Aset & Deploy

Dokumen ini memandu proses ekspor game **Jejak Sang Ratu: Kejayaan Jepara** ke platform **Windows Desktop (`.exe`)** dan **Web (HTML5 single-thread)** menggunakan `export_presets.cfg` yang sudah dikonfigurasi dan diuji pada codebase **v11 final**.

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
2. **Panduan Kompresi Ukuran Web (Terukur pada Build Final v11):**
   - Peta arena (`map_level1_keraton.png`, `map_level2_pelabuhan.png`, `map_level3_malaka.png`), peta portolan Nusantara (`map_nusantara_vintage.png`), 4 ilustrasi sinematik `Assets/Cutscenes/*.jpg`, 8 trek BGM seamless loop (`Assets/Audio/BGM/*.ogg`), dan 3 ambient loop (`Assets/Audio/Ambience/*.ogg`) merupakan pengisi utama `index.pck`. Keempat peta utama tetap memakai **Lossless (`compress/mode=0`)** agar pixel-art tetap Ultra-HD tajam (dibarengi `allow_hidpi=true` + Smart DPR cap `2.0x` di Web/HP), 4 cutscene, 6 foto warisan, dan latar menu memakai **Lossy WebP kualitas tinggi (`0.92`)**, 3 peta `.jpg` duplikat tetap dihapus, serta 8 BGM & 3 Ambient memakai **OGG Vorbis VBR (`74-83 kb/s`, total `12,44 MiB`)**. Ukuran total **Web HTML5 v11** adalah **64.604.257 byte (61,61 MiB / 9 berkas)** dengan `index.pck` **24.197.336 byte (23,08 MiB)** dan runtime `index.wasm` **39.514.754 byte (37,68 MiB)** (`0` berkas `.import`).
   - Seluruh jalur aset, cakupan glyph TTF (`cmap` `PlusJakartaSans`/`Cinzel`/`Lora`), ikon resmi (`Assets/UI/app_icon.png`), layar muat (`Assets/UI/boot_splash.png`), bus audio (`default_bus_layout.tres`), 8 BGM + 3 Ambient, pengaturan `allow_hidpi=true`, dan `16` berkas JSON diverifikasi oleh `python Tests/validate_data.py` (**753 checks, 0 errors**) sebelum ekspor.

---

## 3. Langkah Export & Spesifikasi Build Windows Desktop (`.exe`)
- Via Godot Editor: **Project -> Export... -> pilih "Windows Desktop" -> Export Project... -> simpan ke `builds/windows/JejakSangRatu.exe`**.
- Atau via PowerShell CLI:
  ```powershell
  New-Item -ItemType Directory -Force builds\windows | Out-Null
  & "D:\Game Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-release "Windows Desktop" builds/windows/JejakSangRatu.exe
  ```
- **Hasil Verifikasi Build Final (19 Desember 2026 - v11):**
  - Berkas: `builds/windows/JejakSangRatu.exe` (`embed_pck = true`, tunggal tanpa `.pck` terpisah, ikon aplikasi `app_icon.png` + boot splash `boot_splash.png`, + sistem audio bus v11).
  - Ukuran terukur: **133.508.328 byte (127,32 MiB)**.

---

## 4. Langkah Export Web (HTML5) & Deploy untuk Akses Dosen
- Via Godot Editor: **Project -> Export... -> pilih "Web" -> Export Project... -> simpan ke `builds/web/index.html`**.
- Atau via PowerShell CLI:
  ```powershell
  New-Item -ItemType Directory -Force builds\web | Out-Null
  & "D:\Game Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-release "Web" builds/web/index.html
  ```
- **Hasil Verifikasi Build Final Web (19 Desember 2026 - v11):**
  - Total berkas di `builds/web/`: **9 berkas** (`index.html`, `index.js`, `index.wasm`, `index.pck`, `index.png`, `index.icon.png`, `index.apple-touch-icon.png`, `index.audio.worklet.js`, `index.audio.position.worklet.js`) dengan **0 berkas `.import`**, dilengkapi ikon resmi game (`index.icon.png`, `index.apple-touch-icon.png`) dan layar muat `boot_splash.png` (`index.png`).
  - Total ukuran: **64.604.257 byte (61,61 MiB)** (`index.pck`: `24.197.336` B / `23,08 MiB`; `index.wasm`: `39.514.754` B / `37,68 MiB`).
- **Uji Lokal di Browser:** Jangan membuka `index.html` secara langsung lewat protokol `file://`. Jalankan server HTTP lokal:
  ```powershell
  python -m http.server 8080 --directory builds/web
  ```
  Lalu buka `http://localhost:8080` di Chrome/Edge. Klik di Splash Screen untuk membuka konteks audio browser, cek pengaturan volume pada Menu Hamburger, dan pastikan progres tersimpan di IndexedDB setelah muat ulang (`F5`).
- **Deploy ke itch.io (Rekomendasi Tercepat untuk Dosen):**
  1. Kompres isi folder `builds/web/` (9 berkas di atas, tanpa folder luar) menjadi `jejak_sang_ratu_web.zip` sehingga `index.html` tepat berada di root zip.
  2. Buat proyek baru di [itch.io](https://itch.io) -> *Kind of project: HTML* -> unggah zip -> centang *"This file will be played in the browser"* -> atur resolusi viewport `1280 x 720`.
- **Deploy Web & Landing Page SEO di GitHub Pages (Aktif pada Branch `gh-pages` - `1265fa9`):**
  - Landing Page SEO & Open Graph + JSON-LD (disertai footer Dual-License `MIT` + `CC BY-NC-SA 4.0` dan tautan `LICENSE`) + `sitemap.xml` / `robots.txt`: `https://zorowush.github.io/GameRatuKalinyamat/`
  - Game Web HTML5 langsung (`/play/`): `https://zorowush.github.io/GameRatuKalinyamat/play/`
  - Pengaturan repo: **Settings -> Pages -> Build and deployment -> Deploy from a branch -> `gh-pages` / `(root)`**.
- **Video Trailer Demonstrasi Ber-Watermark (v8):**
  - Berkas: `builds/video/JejakSangRatu_Trailer_Demo.mp4` (`1280x720`, `30 FPS`, durasi `00:01:16.00`, `4429 kb/s`, `42.080.676 byte / 40,13 MiB`, watermark halus pojok kanan bawah via `Tests/build_trailer_mp4.py`).
