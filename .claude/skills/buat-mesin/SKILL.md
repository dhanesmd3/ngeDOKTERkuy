---
name: buat-mesin
description: Membuat satu mesin rumah sakit beserta task-nya. Pakai saat pengguna minta mesin baru seperti XRay, CastStation, atau Defib.
argument-hint: "[ID mesin]"
---

Mesin: $ARGUMENTS

1. ID harus ada di Kontrak Inti bagian 6. Kalau tidak ada, berhenti: mesin baru butuh persetujuan berdua.
2. Baca bagian mesin itu di `docs/01-Desain/Mesin.md` dan pola di `docs/Templates/Template-Mesin.md`.
3. Buat `src/hospital/server/Machines/<Id>.luau` dan `src/hospital/client/Tasks/<TaskId>.luau`. Jangan mengubah file inti.
4. Server memeriksa: jarak, siapa operatornya, barang yang dipegang, langkah pasien, waktu minimum, dan jawaban task.
5. Tes logika murninya di `tests/`.
6. Uji kasus tepi: operator berjalan menjauh, keluar dari game, pasien bangun, dua pemain menekan bersamaan, dan layar sentuh.
