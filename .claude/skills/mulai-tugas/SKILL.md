---
name: mulai-tugas
description: Memulai satu tugas dari dokumen tugas Dhanes atau Alek. Pakai saat pengguna menyebut kode seperti D-05 atau A-03 dan ingin mengerjakannya.
argument-hint: "[kode tugas, misalnya A-05]"
---

Tugas: $ARGUMENTS

1. Buka `docs/06-Kerja/Tugas-Dhanes.md` (kode D) atau `docs/06-Kerja/Tugas-Alek.md` (kode A) dan cari tugasnya. Kalau kode kosong, sebutkan tugas teratas yang bisa dimulai dan berhenti.
2. Cocokkan `git config user.name` dengan pemiliknya (mengandung "Dhanes" = Dhanes, mengandung "Alek" atau `angseleong` = Alek). Kalau berbeda, katakan dan minta kepastian.
3. Periksa baris **Tunggu**. Kalau ada yang belum `[x]`, sebutkan dan tanya apakah mau memakai pengganti sementara.
4. Periksa `git status`. Kalau ada perubahan yang belum disimpan, tanya dulu. Lalu dari `main` terbaru, buat cabang `dhanes/<kode>-<nama-singkat>` atau `alek/<kode>-<nama-singkat>`.
5. Baca semua dokumen di **Baca dulu** dan file di **Wilayah**.
6. Ubah status tugas jadi `[~]`.
7. Tulis rencana singkat: file yang dibuat/diubah, urutan, cara mencobanya. Kalau ada keputusan yang tidak dijawab dokumen, tanyakan sekaligus sebelum menulis kode.
8. Kerjakan bertahap. Setiap tahap harus bisa di-build.
