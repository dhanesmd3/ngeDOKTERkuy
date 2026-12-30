---
name: tutup-tugas
description: Memeriksa dan menutup tugas yang sedang dikerjakan sebelum PR. Pakai saat pengguna bilang tugas selesai atau minta dibuatkan PR.
argument-hint: "[kode tugas]"
---

Tugas: $ARGUMENTS

1. Jalankan `/cek-wilayah`. Kalau ada file di luar wilayah, berhenti dan laporkan.
2. Build dua project, lalu `node tools/check-docs.mjs`.
3. Jalankan langkah **Coba** lewat Studio kalau MCP Studio tersambung. Kalau tidak, tuliskan langkahnya untuk pengguna dan tunggu hasilnya.
4. Cari sisa `print` untuk debug, angka tuning yang tertulis langsung, dan teks pemain tanpa kunci lokalisasi pada perubahan ini.
5. Perbarui dokumen sesuai tabel di `AGENTS.md`.
6. Di dokumen tugas, isi baris **Hasil** (2 sampai 4 kalimat, termasuk yang belum dicek). Status tetap `[~]` sampai PR digabung.
7. Commit kecil dalam bahasa Inggris. Tanya sebelum push dan membuka PR. Isi PR mengikuti `.github/pull_request_template.md`.
