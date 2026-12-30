---
name: cek-wilayah
description: Memeriksa apakah perubahan di cabang ini hanya menyentuh wilayah tugasnya. Pakai sebelum commit, push, atau PR.
---

1. Kumpulkan file yang berubah: `git diff --name-only main...HEAD` ditambah `git status --porcelain`.
2. Ambil kode tugas dari nama cabang, lalu baca baris **Wilayah** tugas itu dan tabel wilayah di `docs/00-Dasar/Kontrak-Inti.md` bagian 12.
3. Kelompokkan: di dalam wilayah, `src/shared/` (harus PR sendiri), di luar wilayah.
4. Boleh selalu ikut: dokumen tugas milik orang itu sendiri dan dokumen desain untuk hal yang ia ubah.
5. Laporkan daftarnya. Jangan membatalkan perubahan sendiri. Untuk file di luar wilayah, sarankan kalimat permintaan ke pemiliknya.
