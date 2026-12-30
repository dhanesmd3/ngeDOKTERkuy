# Roadmap

Tahap tidak punya tanggal. Tahap berikutnya dimulai kalau **semua gerbang** tahap ini lolos. Pembagian orang ikut [Kontrak Inti §12](../00-Dasar/Kontrak-Inti.md#12-wilayah-kerja-supaya-tidak-bertabrakan).

```mermaid
flowchart LR
  M0[M0 Fondasi] --> M1[M1 Bisa dimainkan<br>Lobby + L01-L03]
  M1 --> M2[M2 Bab 1 tamat<br>L04, L05 + mesin operasi]
  M2 --> M3[M3 Uji terbatas<br>L01-L10]
  M3 --> M4[M4 Toko + rilis awal]
  M4 --> M5[M5 Bab 3 tamat<br>L15 + kejadian mingguan]
```

## M0 Fondasi

Hasil: dua place kosong yang jalan, tipe data disepakati, dokter bisa mengambil dan melempar kotak.

- [ ] `Types.luau`, `Net.luau`, `Tuning.luau` versi pertama disetujui berdua
- [ ] `rojo build` berhasil untuk Lobby dan Hospital di komputer Dhanes dan Alek
- [ ] Local Server 2 pemain: kotak dilempar dan ditangkap teman
- [ ] Di emulator HP: jalan, ambil, dan lempar enak dipakai satu tangan per sisi
- [ ] Data pemain tersimpan dan muncul lagi setelah keluar masuk

## M1 Bisa dimainkan

Hasil: **versi pertama yang bisa ditunjukkan ke orang lain.** Dari Lobby, pilih level, main L01 sampai L03, dapat bintang, balik ke Lobby.

- [ ] 4 orang masuk lewat pad pesta dan sampai di server yang sama
- [ ] L01 sampai L03 selesai, solo dan berempat
- [ ] Orang yang belum pernah main menyelesaikan L01 tanpa dijelaskan siapa pun
- [ ] Bintang tersimpan dan L02 terbuka setelah L01
- [ ] Minimal 5 orang luar mencoba. Catatannya masuk [Playtest](Playtest.md)

**Berhenti di sini dan jujur:** apakah melempar dan pasien kabur bikin ketawa? Kalau tidak, perbaiki inti dulu. Menambah level tidak akan menolong.

## M2 Bab 1 tamat

Hasil: 5 level pertama lengkap dengan Ujian, dan mesin operasi sudah jalan di L06 dan L07.

- [ ] L05 terasa seperti puncak, bukan level biasa yang lebih ramai
- [ ] Pasien bangun saat dioperasi dan bisa ditangkap lagi
- [ ] Analytics mencatat mulai, selesai, bintang, dan titik berhenti tiap level

## M3 Uji terbatas

Hasil: L01 sampai L10 lengkap, dimainkan orang yang bukan teman kalian.

- [ ] Lancar di HP kelas menengah (target di [Performa](../03-Teknis/Performa.md))
- [ ] Kuesioner konten Roblox sudah diisi dan labelnya sesuai rencana
- [ ] Ada data main dari pemain asli: berapa yang lanjut level 2, 5, dan 10, dan berapa yang balik besoknya
- [ ] Tiga keluhan terbanyak sudah diperbaiki

## M4 Monetisasi dan rilis awal

Hasil: game dibuka untuk umum dengan toko yang adil.

- [ ] Semua pembelian diuji, termasuk pembelian yang terputus di tengah jalan
- [ ] Main tanpa bayar tetap bisa 3 bintang di semua level
- [ ] Ikon, thumbnail, dan judul punya minimal 2 versi untuk dibandingkan
- [ ] Daftar periksa di [Peluncuran](../05-Bisnis/Peluncuran.md) selesai

## M5 Bab 3 tamat

Hasil: 15 level dan alasan untuk balik tiap minggu.

- [ ] L11 sampai L15 lengkap
- [ ] Satu kejadian mingguan berjalan tanpa perlu update kode

## Kalau waktu mepet, potong dengan urutan ini

1. Kejadian mingguan
2. Bab 3 (rilis dengan 10 level sudah cukup)
3. Langganan (skill dan kosmetik dulu)
4. L09 dan L10
5. **Jangan dipotong:** rasa lempar, tutorial L01, performa HP, penyimpanan data
