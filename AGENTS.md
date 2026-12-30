# ngeDOKTERkuy: aturan untuk Claude dan agen lain

Game co-op Roblox berbasis level, 1 sampai 4 pemain, kamera dari atas. Dikerjakan Dhanes dan Alek, masing-masing dengan Claude Code.

## Sebelum mengubah apa pun

1. Baca [Kontrak Inti](docs/00-Dasar/Kontrak-Inti.md). Itu sumber kebenaran untuk nama, ID, angka, dan wilayah.
2. Cari tahu **siapa yang memintamu**: `git config user.name`. Mengandung "Dhanes" = Dhanes. Mengandung "Alek" atau `angseleong` = Alek. Selain itu, tanya sekali.
3. Kerjakan hanya tugas yang disebut, dari [Tugas Dhanes](docs/06-Kerja/Tugas-Dhanes.md) atau [Tugas Alek](docs/06-Kerja/Tugas-Alek.md). Selesai satu tugas, berhenti dan lapor.
4. Baca dokumen di baris **Baca dulu** pada tugas itu. Jangan membaca seluruh `docs/`.

## Batas keras

- **Jangan mengubah file di luar wilayah tugas.** Kalau butuh perubahan di wilayah teman, tulis di bagian Permintaan pada dokumen tugas orang yang memintamu.
- `src/shared/` hanya berubah lewat PR kecil tersendiri.
- **Tanya dulu** sebelum menambah alat, paket, plugin, atau aset dari luar.
- Jangan mempublikasikan place, mengunggah aset, atau membelanjakan Robux.
- Jangan menyalin nama, karakter, denah, teks, atau suara dari General Practice atau game lain.
- Tidak ada pil, kapsul, jarum suntik, atau nama obat sungguhan. Obat = ramuan fiktif dalam botol.

## Aturan kode

- Luau, `--!strict` untuk modul baru. Nama kode, komentar, dan commit dalam bahasa Inggris. Dokumen dalam bahasa Indonesia.
- **Server memutuskan, client menampilkan.** Client tidak pernah mengirim koin, bintang, atau hasil akhir. Periksa semua argumen remote.
- Angka tuning di `src/shared/Tuning.luau`. Level = data. Dilarang menulis `if levelId == ...` di logika inti.
- Mesin, task, dan kekacauan = satu modul per file di `Machines/`, `Tasks/`, `Events/`. Menambah satu tidak boleh mengubah file inti.
- Aturan game ditulis sebagai fungsi murni yang bisa dites tanpa Studio.
- Semua aksi harus bisa dilakukan dengan sentuhan.
- Teks untuk pemain memakai kunci lokalisasi, sumbernya bahasa Inggris.
- Kode sesederhana mungkin untuk tugas ini. Jangan membangun untuk kebutuhan yang belum ada.
- Script yang dikelola Rojo diubah di disk, bukan lewat MCP Studio, karena akan tertimpa saat sinkron.

## Membuktikan pekerjaan

- `rojo build lobby.project.json -o build/lobby.rbxl` dan `rojo build hospital.project.json -o build/hospital.rbxl`
- `node tools/check-docs.mjs` kalau dokumen berubah
- Coba di Studio sesuai baris **Coba**. Kalau Studio tidak tersambung, katakan jelas bagian mana yang **belum dicoba**. Jangan menulis "selesai" untuk sesuatu yang belum pernah dijalankan.

## Git

- Cabang `dhanes/D-xx-nama` atau `alek/A-xx-nama`. Commit kecil dalam bahasa Inggris.
- Tanpa atribusi AI, `Co-Authored-By`, atau tautan sesi di commit dan PR.
- Push dan PR hanya kalau diminta. Tidak pernah `--force`.

## Kapan memperbarui dokumen

| Yang berubah | Perbarui |
|---|---|
| Perilaku mesin, pasien, kekacauan | dokumen di `docs/01-Desain/` |
| Isi level | `docs/02-Level/Lxx` |
| Tipe data atau remote | `docs/03-Teknis/Kontrak-Data.md`, `Jaringan.md` |
| Keputusan yang sulit dibalik | ADR baru di `docs/07-Keputusan/` |
