# L05 Market Day (Ujian)

Hari pasar. Semua orang makan sembarangan, lalu ambulans datang dua kali. Tidak ada mesin baru.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 1 Clinic, level ke-5, **Ujian** |
| Pembuat | **Dhanes**, tahap M2 |
| Durasi | 180 detik |
| Mesin baru | tidak ada |
| Kekacauan baru | `Ambulance`: 4 pasien sekaligus |
| Mesin aktif | 6 jenis: `Bed` ×5, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation`, `CastStation` |
| Penyakit aktif | `Tummy`, `Flu`, `BrokenBone` |

## Tujuan belajar

Setelah level ini pemain:

1. Bekerja dalam mode banjir: periksa semua dulu, baru obati.
2. Memakai semua mesin Bab 1 tanpa petunjuk.
3. Mengoper dan melempar jadi kebiasaan, bukan pilihan.

## Tutorial mesin baru

Tidak ada mesin baru, jadi `tutorial = {}` dan jam level langsung jalan. Yang tampil hanya spanduk 3 detik di awal: "Exam day! Use everything!" ("Hari ujian! Pakai semuanya!"). Ambulans pertama diberi panah ke zona `u` sekali saja, dengan teks "Four patients incoming!" ("Empat pasien datang!").

## Denah

Bay ambulans `u` di kiri bawah, dekat pintu masuk, 5 Bed tersebar di atas dan bawah. Jalur troli pindah ke baris 9 dan 10. Kios pasar `T` jadi penghalang rendah yang bisa dilempari lewat atasnya.

**Lemparan andalan:** `PotionMachine1` ke `Bed1`. Jalan kaki memutar ±34 stud (1,9 detik). Lempar ±27 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB..BBBB..TT..PPP....CCCCC....|
   2 |BBBB..BBBB..TT..PPP....CCCCC....|
   3 |............TT..................|
   4 |............TT..................|
   5 |BBBB........TT......TTT.........|
   6 |BBBB........TT......TTT.........|
   7 |................................|
   8 |................................|
   9 |tttttttttttttttttttttttttttttttt|
  10 |tttttttttttttttttttttttttttttttt|
  11 |................................|
  12 |................................|
  13 |..............................EE|
  14 |uuuuuu.....TTT................EE|
  15 |uuuuuu.....TTT................EE|
  16 |uuuuuu........................EE|
  17 |uuuuuu..........................|
  18 |uuuuuu..........................|
  19 |........BBBB..BBBB......GGG.....|
  20 |........BBBB..BBBB..WW..GGG.....|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `G` `CastStation` · `T` kios pasar · `t` jalur troli, bisa diinjak · `u` zona ambulans, bisa diinjak. Pintu datang ada di dinding kiri, baris 15 sampai 17.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 7, 1 | 4 × 2 | -16, -18 |
| `Bed4` | 9, 19 | 4 × 2 | -12, 18 |
| `Bed5` | 15, 19 | 4 × 2 | 0, 18 |
| `PotionCabinet1` | 24, 1 | 5 × 2 | 19, -18 |
| `ExitDoor1` | 31, 13 | 2 × 4 | 30, 8 |
| `PotionMachine1` | 17, 1 | 3 × 2 | 3, -18 |
| `MopStation1` | 21, 20 | 2 × 1 | 10, 19 |
| `CastStation1` | 25, 19 | 3 × 2 | 19, 18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 4 petak (terdekat: `PotionMachine` dan `PotionCabinet`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 160), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Tummy` | 1 | 0 | 0 | 0 | Pasien biasa pertama |
| 27 | `BrokenBone` | 1 | 31 | 20 | 16 | Datang sebelum ambulans pertama. Selesaikan cepat |
| 54 | `Flu` | 1 | 62 | 41 | 32 | Flu tepat setelah ambulans. Bahaya menular di Bed atas |
| 80 | `Tummy` | 1 | 92 | 60 | 48 |  |
| 106 | `BrokenBone` | 1 | 122 | 80 | 64 | Tepat sebelum ambulans kedua |
| 132 | `Tummy` | 1 | 152 | 99 | 79 |  |
| 158 | `BrokenBone` | 1 | tidak | 119 | 95 |  |
| 183 (tidak datang) | `Flu` | 1 | tidak | 137 | 110 | Hanya sempat datang untuk 3 dan 4 pemain |
| 208 (tidak datang) | `Tummy` | 1 | tidak | 156 | 125 |  |
| 232 (tidak datang) | `BrokenBone` | 1 | tidak | tidak | 139 |  |
| 257 (tidak datang) | `Tummy` | 1 | tidak | tidak | 154 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang (termasuk dari kejadian) | 14 | 15 | 17 | 19 |
| Sanggup sembuh menurut model | 6 | 11 | 14 | 18 |

Pasien dari kejadian datang di luar tabel ini dan detiknya tidak dikalikan: `Ambulance` detik 45 dan 110 (`Tummy`, `Tummy`, `BrokenBone`, `Flu`).

Intern dimatikan: pengali 1,5, jadi 13 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `RunawayTrolley` | Jadwal | detik 85, 150 | Lonceng dan panah kuning 2 detik, lalu troli melintas 22 stud per detik. Dokter di jalur tumbang 1 detik. Barang dan pasien di lantai terbawa ke ujung jalur | Berhenti sebelum garis, atau dash menyeberang |
| `Ambulance` | Jadwal. Ditahan kalau pasien di ruangan lebih dari 3 + setengah jumlah pemain | detik 45, 110 | Sirene 5 detik, lalu 4 pasien turun dalam 4 detik. Mereka mengisi Bed kosong, sisanya duduk di zona `u`. Sabar yang di lantai berkurang setengah kecepatan selama 20 detik pertama | Kosongkan Bed saat sirene, periksa yang ringan dulu |

Biaya kejadian terjadwal: 8 dari jatah 8 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

### Tahapan Ujian

| Detik | Tahap | Isi |
|---|---|---|
| 0 sampai 45 | Pemanasan | Pasien biasa datang jarang. Tim sempat mengosongkan Bed |
| 45 sampai 80 | Ambulans pertama | 4 pasien mengisi Bed kosong. 5 Bed cukup kalau sisa pasien lama maksimal 1 |
| 80 sampai 110 | Napas pendek | Troli lewat sekali di detik 85, pasien biasa tetap datang |
| 110 sampai 150 | Ambulans kedua | Komposisi sama, tapi Bed biasanya masih terisi. Tim harus memilih |
| 150 sampai 180 | Sapu bersih | Troli terakhir di detik 150. Kosongkan ruangan |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 90 | 180 | 230 | 310 |
| 2 bintang | 140 | 280 | 370 | 490 |
| 3 bintang | 270 | 530 | 700 | 920 |
| Potensi | 361 | 707 | 927 | 1233 |
| Pasien untuk 3 bintang | ±5 | ±9 | ±11 | ±14 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 25%, 40%, 75% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Empat pasien meluncur dari ambulans seperti bola boling.
- Satu orang jadi tukang lempar pasien dari bay ke Bed yang baru kosong.
- Troli menyapu pasien yang baru turun dari ambulans.

## Main sendirian

- Saat ambulans datang Intern memindahkan pasien dari zona `u` ke Bed yang kosong.
- Setelah zona kosong dia kembali membuat dan mengantar ramuan.
- Ambulans tetap membawa 4 pasien saat solo. Ambang koin 1 pemain sudah menghitung bahwa sebagian tidak tertolong.

## Aset khusus

- Pintu bay ambulans dengan lampu dan tirai plastik.
- Bagian belakang ambulans kartun (hanya setengah badan yang masuk ruangan).
- Kios pasar, spanduk, keranjang buah.
- Musik khusus Ujian Bab 1.
- Layar hasil khusus: stempel "Chapter 1 complete".

## Selesai kalau

- [ ] `DevLevelId = "L05"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 180.
- [ ] Tidak ada tutorial, hanya spanduk pembuka 3 detik.
- [ ] Jumlah pasien datang: 14 (1 + Intern), 15 (2 pemain), 17 (3 pemain), 19 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 180, 280, 530 memberi 1, 2, 3 bintang. Koin 179 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Empat pasien ambulans turun dalam 4 detik, mengisi Bed kosong dulu, dan sisanya duduk di zona `u` tanpa saling menumpuk.
- [ ] Sabar pasien di zona `u` berkurang setengah kecepatan selama 20 detik pertama.
- [ ] Pasien biasa menunggu di pintu datang kalau semua Bed penuh, pasien ambulans tetap turun.
- [ ] Dua ambulans datang di detik 45 dan 110. Pengatur kejadian boleh menundanya paling lama 15 detik.
- [ ] Menamatkan level ini dengan total 8 bintang membuka Bab 2 di Lobby.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L05.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L05",
	chapter = 1,
	order = 5,
	name = "Market Day",
	durationSeconds = 180,
	mapAsset = "L05",
	newMachine = {},
	machines = {
		{ id = "Bed", count = 5 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "CastStation", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "RunawayTrolley", at = { 85, 150 } },
		{ id = "Ambulance", at = { 45, 110 }, illnesses = { "Tummy", "Tummy", "BrokenBone", "Flu" } },
	},
	waves = {
		{ at = 0, illness = "Tummy", count = 1 },
		{ at = 27, illness = "BrokenBone", count = 1 },
		{ at = 54, illness = "Flu", count = 1 },
		{ at = 80, illness = "Tummy", count = 1 },
		{ at = 106, illness = "BrokenBone", count = 1 },
		{ at = 132, illness = "Tummy", count = 1 },
		{ at = 158, illness = "BrokenBone", count = 1 },
		{ at = 183, illness = "Flu", count = 1 },
		{ at = 208, illness = "Tummy", count = 1 },
		{ at = 232, illness = "BrokenBone", count = 1 },
		{ at = 257, illness = "Tummy", count = 1 },
	},
	starCoins = {
		[1] = { 90, 140, 270 },
		[2] = { 180, 280, 530 },
		[3] = { 230, 370, 700 },
		[4] = { 310, 490, 920 },
	},
	tutorial = {},
}

return level
```
