# Cara Kerja Berdua

Tujuannya satu: Dhanes dan Alek bisa bekerja di hari yang sama, masing-masing dengan Claude, tanpa menimpa pekerjaan satu sama lain.

## 1. Aturan yang mencegah tabrakan

1. **Satu tugas = satu cabang = satu PR.** Nama cabang: `dhanes/D-03-party-pads` atau `alek/A-05-pill-machine`.
2. **Sentuh hanya folder di wilayahmu.** Peta wilayah ada di [Kontrak Inti §12](../00-Dasar/Kontrak-Inti.md#12-wilayah-kerja-supaya-tidak-bertabrakan).
3. **Butuh perubahan di wilayah teman? Jangan ubah sendiri.** Tulis di bagian Permintaan pada dokumen tugas**mu sendiri** ([Dhanes](Tugas-Dhanes.md), [Alek](Tugas-Alek.md)). Temanmu membacanya setiap mulai kerja.
4. **`src/shared/` diubah lewat PR kecil tersendiri**, bukan dicampur dengan fitur. Yang satunya menyetujui, lalu dua-duanya `git pull` sebelum lanjut.
5. **File biner (`.blend`, `.rbxm`, `.fbx`) hanya dibuka satu orang.** Sebelum membukanya, tulis namanya di bagian "Berkas yang sedang saya buka" di dokumen tugasmu dan dorong ke `main`.
6. **`main` selalu bisa dimainkan.** Jangan menggabungkan PR yang membuat `rojo build` gagal.

## 2. Siklus satu tugas

1. Ambil tugas paling atas di dokumen tugasmu yang semua **Tunggu**-nya sudah selesai. Ubah statusnya jadi `[~]`. Maksimal 1 tugas kode + 1 tugas aset per orang.
2. `git switch main`, `git pull`, lalu buat cabang.
3. Minta Claude mengerjakan lewat `/mulai-tugas A-05`. Dia membaca dokumen terkait dulu.
4. Uji di Studio sesuai bagian **Coba** di tugas itu. Jangan percaya kata "selesai" dari Claude sebelum kamu mencobanya sendiri.
5. `/tutup-tugas A-05`, lalu buka PR.
6. Teman mencoba 5 menit dan menggabungkan. Ubah status tugas jadi `[x]`.

## 3. Apa yang harus diperiksa teman saat meninjau

- Dimainkan, bukan cuma dibaca.
- Tidak ada file di luar wilayah yang ikut berubah (lihat tab Files di PR).
- Server tetap memutuskan hasil, client tidak mengirim koin, bintang, atau "berhasil" begitu saja.
- Bisa dimainkan di emulator HP.

## 4. Ritme

| Kapan | Apa | Lama |
|---|---|---|
| Mulai kerja | `git pull`, baca dokumen tugasmu dan bagian Permintaan milik teman | sebentar |
| Selesai kerja | Dorong cabang walau belum jadi, tulis satu baris **Sampai mana** di tugasnya | sebentar |
| Seminggu sekali | Main bareng build terbaru, isi [Playtest](Playtest.md), pilih tugas berikutnya | satu sesi |
| Akhir tahap M | Jalankan daftar gerbang di [Roadmap](Roadmap.md) sebelum mulai tahap baru | satu sesi |

## 5. Kalau berbeda pendapat

- Soal **rasa main**: buat dua versi kecil, mainkan, pilih. Yang memegang wilayah itu memutuskan kalau tetap seri.
- Soal **Kontrak Inti**: butuh dua-duanya setuju, lalu tulis [ADR](../07-Keputusan/README.md).
- Soal **ide baru di tengah jalan**: masuk bagian Ide di dokumen tugasmu, tidak langsung dikerjakan.

## 6. Kalau tetap bentrok di git

1. Jangan panik dan jangan `--force`.
2. Cek siapa pemilik file itu di peta wilayah. Versi pemilik yang dipakai.
3. **Dokumen tugas tidak pernah bentrok**, karena tiap orang hanya mengubah dokumennya sendiri.
4. File biner bentrok: pemilik memilih satu versi utuh, yang lain mengulang perubahannya.
5. Minta Claude menjelaskan bentroknya dulu sebelum menyuruhnya menyelesaikan.

## 7. Akun dan kepemilikan Roblox

- Buat **Group** Roblox berdua dan terbitkan experience atas nama Group, bukan akun pribadi. Pendapatan dan aset jadi milik bersama.
- Tulis kesepakatan bagi hasil **sebelum** ada uang masuk: persentase, siapa membayar iklan dan aset, dan apa yang terjadi kalau salah satu berhenti.
- Aset (mesh, gambar, suara) diunggah ke Group. Aset di akun pribadi bisa gagal dimuat di game milik Group.
- Pengaturan bagi hasil persentase ada di Group. Pemilik Group harus memenuhi syarat verifikasi supaya game bisa dimainkan di bawah 16 tahun ([Peluncuran](../05-Bisnis/Peluncuran.md)).
- Masing-masing punya **experience uji sendiri** untuk mencoba teleport dan data. Experience utama hanya diisi dari `main`.
