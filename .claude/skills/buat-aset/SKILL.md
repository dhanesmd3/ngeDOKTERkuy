---
name: buat-aset
description: Membuat atau memperbaiki model Blender untuk game ini lewat skrip. Pakai saat pengguna minta model mesin, properti, pasien, atau map.
argument-hint: "[nama aset]"
---

Aset: $ARGUMENTS

1. Cek pemilik dan status aset di `docs/04-Seni/Daftar-Aset.md`. File `.blend` hanya boleh dibuka satu orang: pastikan namanya tertulis di bagian "Berkas yang sedang saya buka" pada dokumen tugas pengguna.
2. Baca `docs/04-Seni/Art-Bible.md` dan `docs/04-Seni/Pipeline-Blender.md`.
3. Kerja lewat skrip Python di `tools/blender/` dengan Blender `--background --factory-startup`, supaya hasilnya bisa diulang dan ditinjau.
4. Render pratinjau dari sudut kamera game lalu **lihat gambarnya**. Bentuk harus dikenali saat dikecilkan seukuran layar HP.
5. Ekspor dengan `tools/blender/export_asset.py`. Perbaiki semua yang ditolaknya.
6. Mengimpor ke Studio dan mengunggah ke Group dilakukan pengguna. Tuliskan langkahnya, lalu isi `Assets.luau` setelah pengguna memberi ID-nya.
