---
name: buat-level
description: Membangun satu level dari dokumennya. Pakai saat pengguna minta membuat atau melanjutkan level L01 sampai L15.
argument-hint: "[id level, misalnya L04]"
---

Level: $ARGUMENTS

1. Pastikan pengguna memegang level itu (Kontrak Inti bagian 12).
2. Baca `docs/02-Level/<id>-*.md`, `docs/02-Level/Kurva-Level.md`, dan bagian mesin barunya di `docs/01-Desain/Mesin.md`.
3. Urutan kerja, satu commit per langkah:
   1. Mesin dan task baru (`/buat-mesin`).
   2. `src/hospital/shared/Levels/<id>.luau` dari bagian **Data level**.
   3. Map greybox sesuai denah: kotak polos, titik pasang mesin, tempat muncul, pintu.
   4. Kekacauan baru di `Events/`.
   5. Tutorial.
   6. Baru setelah itu aset cantik.
4. Setel `DevLevelId` di Studio, lalu mainkan sendirian dan dengan Local Server 2 pemain.
5. Jalankan daftar **Selesai kalau** satu per satu dan laporkan yang lolos, gagal, dan belum dicoba.
6. Bandingkan koin yang didapat dengan ambang bintang. Kalau meleset jauh, usulkan angka baru, jangan diam-diam mengubah.
