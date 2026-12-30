# Kurva Level

Lima belas level, urutannya tetap menurut [Kontrak Inti §8](../00-Dasar/Kontrak-Inti.md#8-lima-belas-level). Halaman ini menjelaskan apa yang diajarkan kapan, seberapa berat tiap level, dan cara menghitung angkanya. Semua angka nilai awal.

## Cara mengajar

| Langkah | Artinya | Di dalam satu level | Di dalam satu bab |
|---|---|---|---|
| **Kenalkan aman** | Hal baru muncul tanpa hukuman | Pasien pertama: jam level dan Sabarnya diam selama tutorial | Level pertama bab hanya punya satu gangguan baru yang bisa ditebak |
| **Latih** | Mengulang tanpa panah | Pasien ke-2 biasanya penyakit lama, pasien ke-3 sampai ke-6 memakai hal baru lagi | Mesin baru dipakai lagi di level berikutnya |
| **Gabungkan** | Hal baru bertemu gangguan | Tengah ronde: kekacauan baru aktif penuh | Level ke-3 dan ke-4 mencampur kekacauan |
| **Uji** | Semua sekaligus, tanpa petunjuk | 60 detik terakhir | Ujian: L05, L10, L15 |

Aturan yang tidak boleh dilanggar:

1. Satu level mengenalkan satu hal utama. L01 punya tiga mesin dasar, sedangkan L07 dan L08 punya dua karena keduanya satu alur (bius lalu meja, rak lalu cuci).
2. Pasien pertama selalu memakai hal baru, kecuali di Ujian.
3. Kekacauan dari level yang lebih tinggi tidak pernah muncul lebih awal.
4. Mesin lama boleh hilang di level berikutnya kalau tidak ada penyakit yang membutuhkannya. Mesin yang tidak dipakai hanya jadi penghalang.
5. `MopStation` ada kalau dan hanya kalau `Flu` aktif. `Defib` ada kalau dan hanya kalau `CardiacArrest` aktif.
6. Di level yang punya `PotionCabinet` dan `PotionMachine`, lemari memakai `cabinetStock = 1`: mulai kosong, terisi 1 botol per warna tiap 30 detik. Lemari jadi bantuan, bukan pengganti mesin.
7. Di mana pun ramuan diminta atau disimpan, tampilkan warna, bentuk botol, dan ikonnya bersamaan.

## Matriks mesin

**B** = pertama kali muncul, x = aktif.

| | L01 | L02 | L03 | L04 | L05 | L06 | L07 | L08 | L09 | L10 | L11 | L12 | L13 | L14 | L15 |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| `Bed` | **B** | x | x | x | x | x | x | x | x | x | x | x | x | x | x |
| `PotionCabinet` | **B** | x | x | x | x | x |  |  |  |  |  |  | x | x | x |
| `ExitDoor` | **B** | x | x | x | x | x | x | x | x | x | x | x | x | x | x |
| `PotionMachine` |  | **B** | x | x | x | x | x | x | x | x | x | x | x | x | x |
| `MopStation` |  |  | **B** | x | x | x |  | x | x |  | x |  | x |  | x |
| `CastStation` |  |  |  | **B** | x | x | x |  |  | x | x | x |  | x |  |
| `XRay` |  |  |  |  |  | **B** | x | x | x | x |  | x | x | x |  |
| `Anesthesia` |  |  |  |  |  |  | **B** | x | x | x | x | x | x | x | x |
| `OpTable` |  |  |  |  |  |  | **B** | x | x | x | x | x | x | x | x |
| `KitRack` |  |  |  |  |  |  |  | **B** | x | x | x | x | x | x | x |
| `Sink` |  |  |  |  |  |  |  | **B** | x | x | x | x | x | x | x |
| `Defib` |  |  |  |  |  |  |  |  | **B** | x | x | x | x | x | x |
| `FuseBox` |  |  |  |  |  |  |  |  |  | **B** |  |  |  |  | x |
| `OrganFridge` |  |  |  |  |  |  |  |  |  |  | **B** | x |  |  | x |
| `BoosterBlaster` |  |  |  |  |  |  |  |  |  |  |  | **B** | x |  | x |
| `Mixer` |  |  |  |  |  |  |  |  |  |  |  |  | **B** | x | x |
| `MRI` |  |  |  |  |  |  |  |  |  |  |  |  |  | **B** | x |
| **Jumlah jenis** | **3** | **4** | **5** | **6** | **6** | **7** | **7** | **9** | **10** | **11** | **11** | **12** | **13** | **13** | **15** |

Jumlahnya tidak pernah turun. L05, L07, L11, dan L14 sama dengan level sebelumnya, supaya tambahan bebannya datang dari hal baru dan bukan dari ruangan yang makin penuh. L15 tidak memakai `XRay` dan `CastStation`; alasannya ada di dokumen level itu.

## Matriks penyakit

| | L01 | L02 | L03 | L04 | L05 | L06 | L07 | L08 | L09 | L10 | L11 | L12 | L13 | L14 | L15 |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| `Tummy` | **B** | x | x | x | x | x | x | x | x |  |  |  |  |  |  |
| `Flu` |  |  | **B** | x | x | x |  | x | x |  | x |  | x |  | x |
| `BrokenBone` |  |  |  | **B** | x | x | x |  |  | x | x |  |  | x |  |
| `Mystery` |  |  |  |  |  | **B** | x |  |  | x |  | x |  |  |  |
| `Swallowed` |  |  |  |  |  |  | **B** | x | x | x |  |  | x | x |  |
| `Appendix` |  |  |  |  |  |  |  | **B** | x | x | x | x |  |  | x |
| `HeartSwap` |  |  |  |  |  |  |  |  |  |  | **B** | x |  |  | x |
| `Sleepwalk` |  |  |  |  |  |  |  |  |  |  |  | **B** | x |  | x |
| `Combo` |  |  |  |  |  |  |  |  |  |  |  |  | **B** | x | x |
| `Magnetitis` |  |  |  |  |  |  |  |  |  |  |  |  |  | **B** | x |

## Matriks kekacauan

ID kekacauan sama dengan nama berkas di `src/hospital/server/Events/`. Rincian aturannya di [Chaos](../01-Desain/Chaos.md). `Sleepwalk` adalah ID penyakit sekaligus ID kejadian, jadi jangan disimpan di satu tabel yang sama di kode.

| | L01 | L02 | L03 | L04 | L05 | L06 | L07 | L08 | L09 | L10 | L11 | L12 | L13 | L14 | L15 |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| `RunawayPatient` |  | **B** | x | x | x | x | x | x | x | x | x | x | x | x | x |
| `Sneeze` |  |  | **B** | x | x | x |  | x | x |  | x |  | x |  | x |
| `RunawayTrolley` |  |  |  | **B** | x |  |  |  |  |  |  |  |  |  |  |
| `Ambulance` |  |  |  |  | **B** |  |  |  |  |  |  |  |  |  | x |
| `Conveyor` |  |  |  |  |  | **B** |  |  |  | x |  |  |  |  |  |
| `WakeUp` |  |  |  |  |  |  | **B** | x | x | x | x | x | x | x | x |
| `DirtyKits` |  |  |  |  |  |  |  | **B** | x | x | x | x | x | x | x |
| `CardiacArrest` |  |  |  |  |  |  |  |  | **B** | x | x | x | x | x | x |
| `Blackout` |  |  |  |  |  |  |  |  |  | **B** |  |  |  |  | x |
| `ShipTilt` |  |  |  |  |  |  |  |  |  |  | **B** | x | x | x | x |
| `Sleepwalk` |  |  |  |  |  |  |  |  |  |  |  | **B** | x |  | x |
| `Storm` |  |  |  |  |  |  |  |  |  |  |  |  | **B** |  | x |
| `MagnetPull` |  |  |  |  |  |  |  |  |  |  |  |  |  | **B** | x |
| `BigOutbreak` |  |  |  |  |  |  |  |  |  |  |  |  |  |  | **B** |

L01 tidak punya kekacauan. `RunawayTrolley` dan `Conveyor` milik gedung di darat, jadi tidak ikut ke kapal, termasuk di L15.

## Tekanan

| Level | Mesin | Penyakit | Kekacauan | Langkah per pasien | Jarak datang (detik) | Pasien datang | Beban | Biaya kejadian |
|---|---|---|---|---|---|---|---|---|
| [L01](L01-First-Day.md) First Day | 3 | 1 | 0 | 2 | 20 → 14 | 9 | 0,56 | 0 |
| [L02](L02-Doctors-Orders.md) Doctor's Orders | 4 | 1 | 1 | 2 | 20 → 14 | 9 | 0,67 | 0 |
| [L03](L03-Achoo.md) Achoo! | 5 | 2 | 2 | 2 | 20 → 14 | 9 | 0,72 | 0 |
| [L04](L04-Noodle-Arms.md) Noodle Arms | 6 | 3 | 3 | 2 | 19 → 13 | 10 | 0,78 | 4 |
| [L05](L05-Market-Day.md) Market Day | 6 | 3 | 4 | 2 | 27 → 24 | 15 | 1,18 | 8 |
| [L06](L06-See-Through.md) See-Through | 7 | 4 | 3 | 2,4 | 22 → 17 | 10 | 0,78 | 0 |
| [L07](L07-Say-Goodnight.md) Say Goodnight | 7 | 4 | 2 | 2,8 | 24 → 21 | 9 | 0,87 | 0 |
| [L08](L08-Wash-Your-Hands.md) Wash Your Hands | 9 | 4 | 4 | 2,6 | 27 → 23 | 8 | 0,85 | 0 |
| [L09](L09-Clear.md) Clear! | 10 | 4 | 5 | 2,6 | 26 → 23 | 8 | 0,85 | 9 |
| [L10](L10-Night-Shift.md) Night Shift | 11 | 4 | 6 | 2,8 | 23 → 17 | 9 | 1,03 | 12 |
| [L11](L11-Heart-to-Heart.md) Heart to Heart | 11 | 4 | 6 | 2,4 | 26 → 21 | 9 | 0,82 | 6 |
| [L12](L12-Sleepwalkers.md) Sleepwalkers | 12 | 4 | 6 | 2,5 | 25 → 19 | 10 | 0,87 | 6 |
| [L13](L13-Shake-It-Up.md) Shake It Up | 13 | 4 | 8 | 2,7 | 24 → 18 | 10 | 0,84 | 10 |
| [L14](L14-Attraction.md) Attraction | 13 | 4 | 6 | 2,9 | 24 → 18 | 10 | 0,84 | 6 |
| [L15](L15-Outbreak-at-Sea.md) Outbreak at Sea | 15 | 6 | 12 | 2,6 | 27 → 24 | 16 | 1,3 | 18 |

- Patokan 2 pemain. **Langkah per pasien** termasuk `Checkup`, tidak termasuk antar pulang. Mencampur di `Mixer` dihitung satu langkah.
- **Beban** = detik kerja semua pasien ÷ detik kerja yang sanggup diberikan tim model. Di atas 1 berarti sebagian pasien pasti tidak tertolong. Itu hanya disengaja di Ujian.
- Jarak datang makin panjang di Bab 2 dan 3 karena langkah per pasien bertambah. Yang naik adalah beban, bukan jumlah orang.
- **Biaya kejadian** mengikuti jatah di [Chaos](../01-Desain/Chaos.md).

Kalau hasil uji berbeda dari rencana, ubah satu hal per putaran:

| Gejala | Ubah dulu | Jangan |
|---|---|---|
| Pemain menganggur lebih dari 8 detik | Rapatkan jarak datang 10% | Menambah kekacauan |
| Semua orang panik sejak detik 60 | Longgarkan jarak datang 10% | Menaikkan Sabar |
| Pemain tidak paham mesin baru | Perbaiki peragaan dan pasien ke-2 | Memperpanjang teks |
| 3 bintang tidak pernah tercapai | Turunkan ambang | Mengubah bayaran per penyakit |
| Satu orang mengerjakan semuanya | Jauhkan dua mesin yang dipakai berurutan | Mengunci mesin per pemain |

## Cara menghitung bintang

Titik awalnya mengikuti [Skor dan Progresi §3](../01-Desain/Skor-dan-Progresi.md#3-bintang) dengan dua perubahan: pasien yang mustahil sempat dikerjakan tidak ikut dihitung, dan Bab 1 memakai persen yang lebih longgar.

1. Susun pasien dari `waves` memakai pengali jumlah pemain, tambah pasien dari kejadian (`Ambulance`, `BigOutbreak`).
2. Jalankan **tim model**: pasien dikerjakan berurutan sesuai waktu datang. Satu pasien memakan `detik kerja ÷ kekuatan tim`.
3. Ambil pasien yang sembuh sebelum bel dan datang paling lambat 40 detik sebelum bel.
4. Potensi = jumlah `(bayaran dasar + 12) × beruntun`. Angka 12 = Sabar tersisa 60%. Beruntun naik 10% per pasien sampai +50%.
5. Kalikan potensi dengan persen di bawah, bulatkan ke 10 terdekat.
6. Untuk 1 pemain, hitung dua kali (Intern nyala dan mati), pakai yang lebih kecil.

| | 1 bintang | 2 bintang | 3 bintang |
|---|---|---|---|
| Bab 1 | 25% | 40% | 75% |
| Bab 2 dan 3 | 35% | 60% | 80% |

| Kekuatan tim | 1 pemain | 2 | 3 | 4 |
|---|---|---|---|---|
| Nilai awal | 1 | 1,8 | 2,5 | 3,2 |

Bantuan Intern sengaja tidak dihitung, jadi solo dengan Intern sedikit lebih longgar daripada angkanya. Kekuatan 4 orang tidak 4 karena mereka saling menunggu mesin.

| Penyakit | Detik kerja satu orang |
|---|---|
| `Tummy` | 20 di L01, 24 setelah ada `PotionMachine` |
| `Flu` | 28 |
| `BrokenBone` | 26 |
| `Mystery` | 36 |
| `Swallowed` | 53 di L07, 63 setelah aturan kit |
| `Appendix` | 52 |
| `HeartSwap` | 58 |
| `Sleepwalk` | 28 |
| `Combo` | 40 |
| `Magnetitis` | 36 |

Angka ini dicocokkan dengan simulasi prototipe: solo ±4 pasien dan berempat ±12 pasien per 180 detik di alur operasi panjang. Sifat pasien, koin pel, dan skill tidak dihitung.

### Tim yang baru pertama main

Target Bab 1: kelompok baru dapat 2 bintang. Diperiksa dengan tim model yang kekuatannya 60%, Sabar tersisa 30%, dan kehilangan satu pasien di tengah ronde (denda 20, beruntun mulai lagi).

| Level | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| L01 | 175 (perlu 100) | 362 (perlu 180) | 520 (perlu 250) | 736 (perlu 330) |
| L02 | 132 (perlu 100) | 312 (perlu 180) | 466 (perlu 250) | 574 (perlu 330) |
| L03 | 142 (perlu 110) | 281 (perlu 180) | 434 (perlu 260) | 604 (perlu 340) |
| L04 | 162 (perlu 150) | 321 (perlu 210) | 506 (perlu 300) | 702 (perlu 380) |
| L05 | 148 (perlu 140) | 309 (perlu 280) | 473 (perlu 370) | 617 (perlu 490) |

Ini perkiraan model, bukan hasil uji. Kalau di uji M1 kelompok baru lebih sering dapat 1 bintang, turunkan ambang 2 bintang dulu.

## Ringkasan ambang bintang

Tiap sel = 1 / 2 / 3 bintang.

| Level | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| L01 | 60 / 100 / 190 | 110 / 180 / 330 | 160 / 250 / 470 | 200 / 330 / 610 |
| L02 | 60 / 100 / 190 | 110 / 180 / 330 | 160 / 250 / 470 | 200 / 330 / 610 |
| L03 | 70 / 110 / 200 | 120 / 180 / 350 | 160 / 260 / 490 | 220 / 340 / 650 |
| L04 | 90 / 150 / 280 | 130 / 210 / 400 | 190 / 300 / 560 | 240 / 380 / 720 |
| L05 | 90 / 140 / 270 | 180 / 280 / 530 | 230 / 370 / 700 | 310 / 490 / 920 |
| L06 | 140 / 250 / 330 | 230 / 400 / 530 | 320 / 540 / 720 | 390 / 680 / 900 |
| L07 | 130 / 220 / 290 | 210 / 350 / 470 | 270 / 470 / 620 | 370 / 630 / 840 |
| L08 | 90 / 150 / 200 | 180 / 300 / 400 | 220 / 380 / 510 | 320 / 540 / 720 |
| L09 | 90 / 150 / 200 | 170 / 290 / 380 | 220 / 380 / 510 | 310 / 520 / 700 |
| L10 | 100 / 180 / 230 | 230 / 390 / 520 | 300 / 510 / 680 | 420 / 730 / 970 |
| L11 | 130 / 230 / 300 | 270 / 460 / 620 | 350 / 590 / 790 | 460 / 790 / 1050 |
| L12 | 120 / 210 / 280 | 270 / 460 / 620 | 360 / 620 / 830 | 480 / 820 / 1090 |
| L13 | 160 / 270 / 370 | 250 / 430 / 580 | 400 / 680 / 910 | 490 / 840 / 1120 |
| L14 | 180 / 310 / 410 | 290 / 490 / 660 | 440 / 760 / 1020 | 550 / 950 / 1260 |
| L15 | 160 / 270 / 360 | 290 / 490 / 660 | 420 / 720 / 960 | 520 / 890 / 1180 |

Kalau angka di sini berbeda dengan dokumen level, dokumen level yang benar. Gerbang bab butuh rata-rata 1,6 bintang per level di Bab 1 dan 1,8 di Bab 1 + 2.

## Aturan tutorial

Berlaku untuk semua level, ditulis di sini supaya tidak berbeda-beda:

1. Tiap mesin baru dibuka **peragaan tanpa kata** yang berulang ±5 detik: gambar tangan, mesin, dan hasilnya. Teks hanya pendamping, jadi anak yang belum bisa membaca tetap bisa maju.
2. Selama tutorial, jam level berhenti dan Sabar pasien pertama tidak berkurang. Pasien lain dan kejadian terjadwal belum datang.
3. Setelah 60 detik jam level tetap mulai jalan, supaya orang yang diam tidak menahan ronde. Sabar pasien pertama tetap diam sampai langkah terakhir selesai.
4. Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di level itu.
5. Teks paling banyak 6 kata, sumbernya Inggris, terjemahannya lewat LocalizationTable. `{Act}` diganti ikon tombol sesuai perangkat.
6. Langkah maju karena kejadian di server, bukan karena waktu. Mengerjakan langkah lebih awal otomatis melompati langkah sebelumnya.
7. Panah hanya menunjuk satu hal pada satu waktu.

## Aturan denah

1. Ruangan 32 × 20 petak, 1 petak = 2 stud.
2. Jalan minimal 2 petak di mana pun. Lorong utama minimal 5 petak kalau dipakai 4 pemain. Beberapa lorong lama di bawah 5 petak dicek ulang saat uji berempat.
3. Mesin yang dipakai berurutan berjarak minimal 3 petak (6 stud). Contoh pasangan: `Bed` dan `XRay`, `Anesthesia` dan `OpTable`, `KitRack` dan `OpTable`.
4. Tiap denah punya minimal satu **lemparan andalan**: lemparan lewat atas penghalang rendah yang menghemat jalan memutar. Kalau berjalan ternyata lebih cepat, panjangkan penghalangnya.
5. Jarak lempar 28 stud = 14 petak. Minimal satu pasangan mesin penting lebih jauh dari itu, supaya butuh operan.
6. Bed satu kelompok berjarak 4 petak dari tengah ke tengah (8 stud), jadi bisa menular. Kelompok lain lebih dari 9 stud.
7. Kalau denah diubah, periksa lagi di Studio: gendong pasien keliling ruangan, lalu ukur lemparan andalan dengan jam.

## Pembuat dan yang ditunggu

Pembagian ikut [Kontrak Inti §12](../00-Dasar/Kontrak-Inti.md#12-wilayah-kerja-supaya-tidak-bertabrakan). Kolom terakhir = mesin dan kejadian buatan teman yang dipakai level itu.

| Level | Pembuat | Tahap | Butuh dari teman |
|---|---|---|---|
| L01 | Alek | M1 | tidak ada |
| L02 | Alek | M1 | tidak ada |
| L03 | Alek | M1 | tidak ada |
| L04 | Dhanes | M2 | `Bed` (L01, M1), `PotionCabinet` (L01, M1), `ExitDoor` (L01, M1), `PotionMachine` (L02, M1), `MopStation` (L03, M1), `Events/RunawayPatient` (L02, M1), `Events/Sneeze` (L03, M1) |
| L05 | Dhanes | M2 | `Bed` (L01, M1), `PotionCabinet` (L01, M1), `ExitDoor` (L01, M1), `PotionMachine` (L02, M1), `MopStation` (L03, M1), `Events/RunawayPatient` (L02, M1), `Events/Sneeze` (L03, M1) |
| L06 | Alek | M2 | `CastStation` (L04, M2) |
| L07 | Alek | M2 | `CastStation` (L04, M2) |
| L08 | Dhanes | M3 | `Bed` (L01, M1), `ExitDoor` (L01, M1), `PotionMachine` (L02, M1), `MopStation` (L03, M1), `XRay` (L06, M2), `Anesthesia` (L07, M2), `OpTable` (L07, M2), `Events/RunawayPatient` (L02, M1), `Events/Sneeze` (L03, M1), `Events/WakeUp` (L07, M2) |
| L09 | Dhanes | M3 | `Bed` (L01, M1), `ExitDoor` (L01, M1), `PotionMachine` (L02, M1), `MopStation` (L03, M1), `XRay` (L06, M2), `Anesthesia` (L07, M2), `OpTable` (L07, M2), `Events/RunawayPatient` (L02, M1), `Events/Sneeze` (L03, M1), `Events/WakeUp` (L07, M2) |
| L10 | Alek | M3 | `CastStation` (L04, M2), `KitRack` (L08, M3), `Sink` (L08, M3), `Defib` (L09, M3), `Events/DirtyKits` (L08, M3), `Events/CardiacArrest` (L09, M3) |
| L11 | Alek | M4 | `CastStation` (L04, M2), `KitRack` (L08, M3), `Sink` (L08, M3), `Defib` (L09, M3), `Events/DirtyKits` (L08, M3), `Events/CardiacArrest` (L09, M3) |
| L12 | Alek | M4 | `CastStation` (L04, M2), `KitRack` (L08, M3), `Sink` (L08, M3), `Defib` (L09, M3), `Events/DirtyKits` (L08, M3), `Events/CardiacArrest` (L09, M3) |
| L13 | Dhanes | M5 | `Bed` (L01, M1), `PotionCabinet` (L01, M1), `ExitDoor` (L01, M1), `PotionMachine` (L02, M1), `MopStation` (L03, M1), `XRay` (L06, M2), `Anesthesia` (L07, M2), `OpTable` (L07, M2), `BoosterBlaster` (L12, M4), `Events/RunawayPatient` (L02, M1), `Events/WakeUp` (L07, M2), `Events/Sneeze` (L03, M1), `Events/ShipTilt` (L11, M4), `Events/Sleepwalk` (L12, M4) |
| L14 | Alek | M5 | `CastStation` (L04, M2), `KitRack` (L08, M3), `Sink` (L08, M3), `Defib` (L09, M3), `Mixer` (L13, M5), `Events/DirtyKits` (L08, M3), `Events/CardiacArrest` (L09, M3) |
| L15 | Dhanes | M5 | `Bed` (L01, M1), `PotionCabinet` (L01, M1), `ExitDoor` (L01, M1), `PotionMachine` (L02, M1), `MopStation` (L03, M1), `Anesthesia` (L07, M2), `OpTable` (L07, M2), `FuseBox` (L10, M3), `OrganFridge` (L11, M4), `BoosterBlaster` (L12, M4), `MRI` (L14, M5), `Events/RunawayPatient` (L02, M1), `Events/WakeUp` (L07, M2), `Events/Sneeze` (L03, M1), `Events/Blackout` (L10, M3), `Events/ShipTilt` (L11, M4), `Events/Sleepwalk` (L12, M4), `Events/MagnetPull` (L14, M5) |

Di dalam satu tahap, kerjakan dulu mesin yang ditunggu teman: `CastStation` sebelum L06 dan L07 diuji penuh, `KitRack`, `Sink`, dan `Defib` sebelum L10, `Mixer` sebelum L14. L15 dibuat paling akhir di M5, setelah `MRI` dari L14 selesai.

## Mengubah urutan

1. Urutan, nama, mesin baru, dan kekacauan baru ada di Kontrak Inti §8. Mengubahnya butuh persetujuan Dhanes dan Alek serta satu ADR.
2. ID level (`L07`) tidak pernah dipakai ulang atau digeser, karena bintang pemain tersimpan memakai ID itu. Yang boleh berubah hanya `order`.
3. Sebelum menukar, cek tiga hal di matriks: penyakit yang butuh mesin itu, kekacauan yang butuh mesin itu, dan level berikutnya yang menganggap mesin itu sudah dikenal.
4. Ujian tetap di posisi 5, 10, 15.
5. Setelah menukar: hitung ulang ambang bintang, periksa gerbang 8 dan 18 bintang, dan main dari L01 sampai level yang ditukar dengan akun kosong.
6. Mengubah isi satu level (jadwal, denah, ambang) tanpa mengubah urutan cukup lewat PR biasa oleh pembuatnya.

## Membuat level

1. Salin [Template Level](../Templates/Template-Level.md). Judul bagian jangan diubah.
2. Isi data, buat map kotak polos, mainkan dengan `DevLevelId`.
3. Baru setelah terasa seru, ganti kotak dengan model.
