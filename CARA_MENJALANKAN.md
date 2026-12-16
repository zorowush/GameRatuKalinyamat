# Cara Menjalankan: Jejak Sang Ratu (Kejayaan Jepara)

1. Clone atau update proyek dari GitHub (`git clone https://github.com/zorowush/GameRatuKalinyamat.git` atau `git pull origin main`). Pastikan file `project.godot` berada di folder teratas.
2. Buka Godot **4.7.2** (GL Compatibility) -> Import -> pilih `project.godot`.
3. Pertama kali dibuka, Godot akan mengimpor aset (1-2 menit). Setelah selesai, tekan F5 untuk menjalankan game.
4. Tes otomatis (opsional):
   - `python Tests/validate_data.py`
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path . res://Tests/TestRunner.tscn`
5. Kontrol: WASD/Panah atau klik lantai untuk berjalan, `E` atau klik ikon untuk interaksi, `M` untuk peta mini, `ESC` untuk jeda.
