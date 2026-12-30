# Chaos

Kekacauan harus terasa sebagai "salah kita sendiri" atau "siap-siap!", bukan hukuman acak. Semua angka nilai awal. ID kejadian sama dengan nama modul di `Events/`.

## 1. Tiga jenis

| Jenis | Siapa yang memulai | Memakai anggaran | Contoh |
|---|---|---|---|
| **Terjadwal** | Pengatur kejadian di server | ya | Mati lampu, ambulans, henti jantung, troli, badai, wabah |
| **Akibat** | Ulah pemain atau pasien | tidak, tapi menambah panas | Bersin, kabur, bangun, kit habis, magnet |
| **Lingkungan** | Bagian dari map | tidak | Lantai berjalan, lantai miring |

## 2. Lima belas kekacauan

| Level | ID | Jenis | Singkatnya |
|---|---|---|---|
| L01 | tidak ada | tidak ada | Belajar lempar. Tidak ada ancaman selain Sabar |
| L02 | `RunawayPatient` | Akibat | Sabar habis, pasien lari ke pintu |
| L03 | `Sneeze` | Akibat | Awan menular dan lantai licin |
| L04 | `RunawayTrolley` | Terjadwal | Troli meluncur di jalurnya |
| L05 | `Ambulance` | Terjadwal | 4 pasien datang sekaligus |
| L06 | `Conveyor` | Lingkungan | Lantai berjalan membawa semua |
| L07 | `WakeUp` | Akibat | Pasien bius bangun dan kabur |
| L08 | `DirtyKits` | Akibat | Kit steril habis |
| L09 | `CardiacArrest` | Terjadwal | Jantung berhenti, 24 detik |
| L10 | `Blackout` | Terjadwal | Lampu dan mesin listrik mati |
| L11 | `ShipTilt` | Lingkungan | Lantai kapal miring bergantian |
| L12 | `Sleepwalk` | Akibat | Pasien jalan sendiri (nama sama dengan penyakitnya) |
| L13 | `Storm` | Terjadwal | Ombak besar melempar barang |
| L14 | `MagnetPull` | Akibat | Logam terbang ke `MRI` |
| L15 | `BigOutbreak` | Terjadwal | Wabah besar, bersin berantai |

Kekacauan yang sudah diperkenalkan boleh muncul lagi di level setelahnya. Yang belum diperkenalkan **tidak boleh** muncul lebih awal.

## 3. Rincian

### `RunawayPatient`

| | |
|---|---|
| Pemicu | Sabar habis dan `RunawayPatient` ada di `chaos` data level |
| Tanda | Sabar di bawah 20%: bilah merah, pasien berdiri di ranjang, gerutu. Sekitar 25 detik sebelum lari |
| Berlangsung | Sampai ditangkap atau melewati pintu |
| Mengatasi | Tangkap dengan tangan kosong. Sabar menjadi 25, sekali saja |
| Panas | 2 |

### `Sneeze`

| | |
|---|---|
| Pemicu | Pasien `Flu` belum minum ramuan, tiap 7 sampai 10 detik |
| Tanda | "Ah... ah..." dan kepala mendongak 1 detik |
| Berlangsung | Awan 5 detik, genangan 34 detik |
| Mengatasi | Obati `Flu`, gendong menjauh, pel genangan |
| Panas | 0 untuk satu pasien `Flu`, 1 kalau ada dua atau lebih |

Genangan di lantai hanya dua jenis: **ingus hijau** dari bersin, dan **air sabun** dari `Sink` atau `Mixer` yang meluap. Dua-duanya sama licin. Operasi tidak pernah membuat genangan.

### `RunawayTrolley`

| | |
|---|---|
| Pemicu | Jadwal. Satu jalur tetap per map, ditandai garis di lantai |
| Tanda | Lonceng dan panah kuning di jalur 2 detik sebelumnya |
| Berlangsung | Melintas 22 stud/detik |
| Pengaruh | Dokter di jalur tumbang 1 detik. Barang dan pasien di lantai ikut terbawa ke ujung jalur, Sabar tidak berkurang |
| Mengatasi | Menyingkir. Pemain cerdik menaruh pasien di jalur sebagai kendaraan gratis |
| Panas | 1 selama melintas |

### `Ambulance`

| | |
|---|---|
| Pemicu | Jadwal. Tidak mulai kalau pasien di ruangan lebih dari 3 + jumlah pemain dibagi 2 |
| Tanda | Sirene dari jauh 5 detik, lampu biru di pintu datang |
| Berlangsung | 4 pasien turun dalam 4 detik |
| Pengaruh | Pasien mengisi ranjang kosong. Sisanya duduk di lantai dekat pintu. Boleh melewati batas pasien selama kejadian |
| Mengatasi | Periksa yang ringan dulu, kosongkan ranjang |
| Panas | 3 selama 20 detik |

Pasien lantai dari ambulans mulai dengan Sabar 125 yang berkurang setengah kecepatan selama 20 detik pertama.

### `Conveyor`

| | |
|---|---|
| Pemicu | Selalu aktif di map yang memilikinya |
| Tanda | Panah bergerak di lantai |
| Pengaruh | Mendorong dokter, barang, dan pasien kabur 7,5 stud/detik. Tidak memengaruhi orang yang sedang task |
| Mengatasi | Pakai sebagai pengantar barang. Melawan arah masih bisa karena jalan 18 stud/detik |
| Panas | 0 |

Arah boleh dibalik satu kali per ronde oleh data level, dengan tanda 3 detik.

### `WakeUp`

| | |
|---|---|
| Pemicu | Tidur habis |
| Tanda | 15 detik kuning, 10 detik kelopak bergetar, 7 detik merah + dengkuran tersendat |
| Berlangsung | 4 titik acak, lalu ke pintu. Sekitar 12 sampai 20 detik |
| Mengatasi | Pompa sebelum habis. Kalau terlanjur, tangkap dan bius lagi |
| Panas | 2 |

### `DirtyKits`

| | |
|---|---|
| Pemicu | Tidak ada kit di rak dan ada pasien menunggu operasi |
| Tanda | Rak kosong, siluet garis putus-putus, `Sink` berkedip |
| Berlangsung | Sampai satu kit bersih |
| Mengatasi | Angkat kit kotor dari meja, cuci |
| Panas | 1 |

### `CardiacArrest`

| | |
|---|---|
| Pemicu | Jadwal, jarak 38 sampai 60 detik di L09. Memilih pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan. Butuh alat kejut di tempatnya |
| Tanda | Pasien memegang dada dan monitor berbunyi pelan 2 detik. Setelah itu alarm |
| Berlangsung | 24 detik. Melambat jadi 30% selama `Shock` |
| Pengaruh | Pasien tidak bisa diangkat atau menerima barang |
| Mengatasi | `Defib`. Teman menjauh 5,6 stud |
| Kalau gagal | Ambulans mainan menjemput. "Transferred to another hospital" |
| Panas | 3 |

Waktunya sama untuk semua jumlah pemain. Kalau solo tanpa Intern terbukti tidak sempat, dekatkan `Defib` ke ranjang di map, jangan ubah 24 detik.

### `Blackout`

| | |
|---|---|
| Pemicu | Jadwal |
| Tanda | Lampu berkedip dua kali dalam 3 detik, dengung turun |
| Berlangsung | Sampai `WireMatch` selesai. Tidak padam sendiri |
| Pengaruh | `PotionMachine`, `XRay`, `Anesthesia`, `Mixer`, dan `MRI` mati. Task di sana tertutup. Tidur berkurang ×1,6 |
| Terlihat | Tiap dokter punya lingkaran cahaya 12 stud. `FuseBox` dan bilah Sabar tetap menyala |
| Mengatasi | Satu orang ke `FuseBox` |
| Panas | 3 |

Kecerahan ruangan tidak pernah nol. Di HP terang minimal harus lolos uji baca di luar ruangan.

### `ShipTilt`

| | |
|---|---|
| Pemicu | Selalu aktif di map kapal |
| Tanda | Air di jendela dan lampu gantung bergerak lebih dulu 1 detik |
| Pengaruh | Dorongan kiri kanan sampai 7 stud/detik, satu putaran 12,6 detik. Menggeser dokter, barang di lantai, dan pasien di lantai |
| Mengatasi | Lempar ikut arah miring, jangan menaruh barang di lantai |
| Panas | 0 |

Map **tidak** benar-benar diputar. Kamera miring paling banyak 2° dan benda gantung bergerak. Kemiringan kamera ikut mati saat pengaturan goyangan dimatikan. Dorongan mulai dari nol dan penuh di detik ke-12.

### `Sleepwalk`

| | |
|---|---|
| Pemicu | Pasien `Sleepwalk` 20 detik setelah datang atau setelah diperiksa |
| Tanda | Tangan terulur, "Zzz" berubah menjadi langkah kaki |
| Berlangsung | Sampai kena balon ramuan |
| Pengaruh | Berjalan 8 stud/detik, menghalangi lemparan, menepuk barang di lantai sampai bergeser 2 stud |
| Mengatasi | `BoosterBlaster`, dibantu teman yang memegang |
| Panas | 1 per pasien, paling banyak 2 |

### `Storm`

| | |
|---|---|
| Pemicu | Jadwal, satu badai berisi 3 ombak dengan jarak 6 detik |
| Tanda | Guntur dan bayangan ombak di lantai 2 detik sebelum tiap ombak |
| Pengaruh | Barang dan pasien di lantai meluncur 12 stud. Dokter yang sedang dash saat ombak datang terpeleset. Yang berdiri atau berjalan hanya terdorong |
| Mengatasi | Pegang barang penting. Task tetap aman |
| Panas | 2 selama badai |

### `MagnetPull`

| | |
|---|---|
| Pemicu | Pemain menahan `MagnetHold`, atau magnet menyala liar |
| Tanda | Ikon magnet di atas semua logam yang akan tertarik, dengung naik 0,5 detik |
| Berlangsung | Selama tombol ditahan, atau 3 detik liar |
| Mengatasi | Amankan kit dan alat kejut. Operator boleh melepas kapan saja |
| Panas | 1 |

### `BigOutbreak`

| | |
|---|---|
| Pemicu | Jadwal, satu kali di sekitar 60% ronde |
| Tanda | Pengumuman suara 4 detik, bingkai hijau dengan ikon awan |
| Berlangsung | 35 detik |
| Pengaruh | 3 pasien `Flu` datang beruntun. `chainInfection` menyala: pasien tertular ikut bersin. Jarak bersin 5 sampai 7 detik |
| Mengatasi | Satu orang di mesin ramuan, satu mengepel |
| Panas | 3 |

Selama `BigOutbreak` tidak boleh ada `Ambulance`.

## 4. Pengatur kejadian

### Panas

Panas = jumlah nilai dari semua yang sedang terjadi:

| Sumber | Nilai |
|---|---|
| Kekacauan aktif | Lihat rincian di atas |
| Pasien dengan Sabar di bawah 25% | 1 per pasien, paling banyak 2 |
| Semua ranjang terisi | 1 |

Kejadian terjadwal baru boleh mulai kalau **panas sekarang + panas kejadian ≤ batas panas**.

| Jumlah pemain | Batas panas | Kejadian besar bersamaan | Jeda antar kejadian terjadwal |
|---|---|---|---|
| 1 | 4 | 1 | 25 detik |
| 1 + Intern | 4 | 1 | 22 detik |
| 2 | 5 | 1 | 18 detik |
| 3 | 6 | 2 | 15 detik |
| 4 | 7 | 2 | 12 detik |

Kejadian besar: `Ambulance`, `CardiacArrest`, `Blackout`, `Storm`, `BigOutbreak`. Kekacauan akibat pemain tetap terjadi walau panas penuh, karena itu lahir dari pilihan mereka. Yang ditahan hanya kejadian terjadwal.

### Anggaran

Tiap ronde punya jatah poin. Setiap kejadian terjadwal memotong jatah.

| Kejadian | Biaya |
|---|---|
| `RunawayTrolley` | 1 |
| `Storm` | 2 |
| `Ambulance` | 3 |
| `CardiacArrest` | 3 |
| `Blackout` | 3 |
| `BigOutbreak` | 4 |

Batas atas anggaran per level:

| Level | Anggaran | Level | Anggaran | Level | Anggaran |
|---|---|---|---|---|---|
| L01 | 0 | L06 | 3 | L11 | 7 |
| L02 | 0 | L07 | 3 | L12 | 7 |
| L03 | 0 | L08 | 4 | L13 | 10 |
| L04 | 4 | L09 | 9 | L14 | 9 |
| L05 | 8 | L10 | 12 | L15 | 18 |

Tabel ini batas atas untuk 2 pemain. Pengali: 1 pemain ×0,75, 3 pemain ×1,15, 4 pemain ×1,3, dibulatkan ke bawah. Kejadian wajib di level itu selalu dijalankan minimal sekali, walau jatahnya kurang. Level menentukan kejadian dan waktunya di datanya sendiri; lihat [Kurva Level](../02-Level/Kurva-Level.md).

### Cara memilih

1. Tidak ada kejadian di 15% pertama dan 15 detik terakhir ronde. `CardiacArrest` tidak mulai di 25 detik terakhir.
2. Jalankan dulu kejadian dengan waktu tetap dari data level.
3. **Tidak ada kejadian acak di versi pertama.** Semua waktu ditulis di `chaos[].at` pada data level, supaya level bisa dilatih dan diuji ulang. Panas dan anggaran dipakai untuk memeriksa rancangan level, bukan untuk memilih kejadian.
4. Kalau panas sudah penuh, kejadian ditunda paling lama 15 detik, lalu dijalankan walau panas penuh.

### Pasangan yang dilarang

| Pasangan | Alasan |
|---|---|
| `Blackout` + `CardiacArrest` saat 1 pemain | Dua keadaan darurat di dua sudut ruangan |
| `Ambulance` + `BigOutbreak` | Terlalu banyak pasien, tidak ada ranjang |
| `Storm` + `RunawayTrolley` | Dua sumber dorongan yang susah dibaca |
| Dua `CardiacArrest` | Alat kejut cuma satu |
| `Blackout` pertama sebelum pemain memakai mesin listrik | Tidak terasa bedanya |

## 5. Bahasa peringatan

| Tahap | Lama | Tampilan |
|---|---|---|
| Firasat | 2 sampai 5 detik | Suara khusus + ikon kuning di tepi layar |
| Mulai | 1,5 detik | Tulisan besar satu sampai tiga kata + ikon |
| Berjalan | selama terjadi | Ikon kecil di HUD, penanda di dunia |
| Selesai | 1 detik | Suara lega, ikon menjadi centang |

- Hanya **satu** tulisan besar pada satu waktu. Antrean paling banyak dua, sisanya cukup ikon.
- Bingkai merah hanya untuk `CardiacArrest`, `Blackout`, dan pasien menuju pintu.
- Tulisan bahaya paling lama 1,5 detik supaya tidak menutupi ruangan.

## 6. Menyetel

Ubah satu hal per putaran uji:

| Yang terlihat | Ubah dulu |
|---|---|
| Pemain bingung sebabnya | Panjangkan firasat |
| Pemain paham tapi kewalahan | Turunkan batas panas |
| Pemain bosan di tengah ronde | Pendekkan jeda, bukan menambah jenis |
| Satu orang selalu mengurus kejadian yang sama | Pindahkan mesin penolong ke sisi lain ruangan |
| Dua kejadian terasa sama | Bedakan suaranya, lalu bentuk ikonnya |

Catat tiap ronde uji: jumlah kejadian, panas tertinggi, detik panas penuh, pasien hilang saat kejadian. Target awal: panas penuh 15 sampai 30% waktu di level Ujian, dan di bawah 10% di level lain.

## 7. Urutan uji

- [ ] 20 ronde simulasi tidak melewati batas panas karena kejadian terjadwal
- [ ] Kejadian wajib muncul di setiap ronde
- [ ] Tidak ada kejadian dari level yang lebih tinggi
- [ ] Ronde dengan `seed` sama menghasilkan urutan sama saat masukan pemain sama
- [ ] Pemain keluar saat `Blackout`: batas panas dihitung ulang, kejadian berjalan tidak dibatalkan
- [ ] Semua peringatan terbaca saat suara mati
- [ ] Semua peringatan terdengar saat kamera HP melihat sudut lain
