# L04 Noodle Arms

Lengan mi dan troli tanpa rem. Jalur troli membelah ruangan, dan meja gips ada di seberangnya.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 1 Clinic, level ke-4 |
| Pembuat | **Dhanes**, tahap M2 |
| Durasi | 180 detik |
| Mesin baru | `CastStation` |
| Kekacauan baru | `RunawayTrolley`: troli nyelonong |
| Mesin aktif | 6 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation`, `CastStation` |
| Penyakit aktif | `Tummy`, `Flu`, `BrokenBone` |

## Tujuan belajar

Setelah level ini pemain:

1. Memakai `CastStation` untuk BrokenBone.
2. Mendengar bel dan berhenti sebelum jalur troli.
3. Membagi ruangan: sisi atas ramuan, sisi bawah gips.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L04. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `CastStation`: Pasien ditaruh di meja, jari memutar satu lingkaran, lengan mi jadi lurus.

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `checkup` | Pasien pertama BrokenBone, lengannya bergoyang seperti mi | Check up your patient | Periksa pasienmu | `TaskCompleted` di `Bed` |
| 2 | `carry` | Garis titik dari Bed ke meja gips, menyeberangi jalur troli. Troli tidak lewat selama tutorial | Carry them to the Cast Station | Bawa ke meja gips | `PatientPlaced` di `CastStation` |
| 3 | `wrap` | Overlay terbuka dengan contoh gerakan jari satu putaran, lalu diserahkan ke pemain | Follow the circle | Ikuti lingkarannya | `TaskCompleted` di `CastStation` |
| 4 | `exit` | Jalur troli menyala sekali tanpa troli dan bel berbunyi, supaya bunyinya dikenal | Hear the bell? Stop! | Dengar bel? Berhenti! | `PatientDischarged` di `ExitDoor` |

## Denah

Jalur troli `t` baris 10 dan 11 dari dinding ke dinding. Ramuan di atas jalur, gips dan pel di bawah, Bed di kedua sisi. Sekat `T` di kiri atas membuat botol lebih cepat dilempar ke Bed atas. Hampir setiap BrokenBone memaksa satu kali menyeberang atau satu kali melempar.

**Lemparan andalan:** `PotionCabinet1` ke `Bed1`. Jalan kaki memutar ±41 stud (2,3 detik). Maju 8 stud lalu lempar ±27 stud lewat atas penghalang: 1,1 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...TT...PPP.....CCCCC.......|
   2 |BBBB...TT...PPP.....CCCCC.......|
   3 |.......TT.......................|
   4 |.......TT.......................|
   5 |BBBB...TT.......................|
   6 |BBBB...TT........TTT............|
   7 |.................TTT............|
   8 |................................|
   9 |................................|
  10 |tttttttttttttttttttttttttttttttt|
  11 |tttttttttttttttttttttttttttttttt|
  12 |................................|
  13 |..............................EE|
  14 |BBBB..........................EE|
  15 |BBBB..........................EE|
  16 |..............................EE|
  17 |................................|
  18 |................................|
  19 |......BBBB...........GGG........|
  20 |......BBBB....WW.....GGG........|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `G` `CastStation` · `T` sekat rendah · `t` jalur troli, bisa diinjak. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 14 | 4 × 2 | -28, 8 |
| `Bed4` | 7, 19 | 4 × 2 | -16, 18 |
| `PotionCabinet1` | 21, 1 | 5 × 2 | 13, -18 |
| `ExitDoor1` | 31, 13 | 2 × 4 | 30, 8 |
| `PotionMachine1` | 13, 1 | 3 × 2 | -5, -18 |
| `MopStation1` | 15, 20 | 2 × 1 | -2, 19 |
| `CastStation1` | 22, 19 | 3 × 2 | 13, 18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 5 petak (terdekat: `PotionMachine` dan `PotionCabinet`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 160), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `BrokenBone` | 1 | 0 | 0 | 0 | Pasien tutorial. Selalu BrokenBone |
| 19 | `Tummy` | 1 | 22 | 14 | 11 | Istirahat: alur yang sudah hafal |
| 38 | `BrokenBone` | 1 | 44 | 29 | 23 | BrokenBone kedua, sebelum troli pertama di detik 45 |
| 56 | `Tummy` | 1 | 65 | 42 | 34 |  |
| 74 | `Flu` | 1 | 85 | 56 | 44 | Flu pertama. Tiga penyakit aktif |
| 91 | `BrokenBone` | 1 | 105 | 68 | 55 |  |
| 109 | `Tummy` | 1 | 126 | 82 | 65 |  |
| 126 | `BrokenBone` | 1 | 145 | 95 | 76 |  |
| 142 | `Tummy` | 1 | tidak | 107 | 85 | Troli lewat berdekatan dengan kedatangan ini |
| 158 | `BrokenBone` | 1 | tidak | 119 | 95 |  |
| 174 (tidak datang) | `Flu` | 1 | tidak | 131 | 104 | Hanya sempat datang untuk 3 dan 4 pemain |
| 190 (tidak datang) | `Tummy` | 1 | tidak | 143 | 114 |  |
| 205 (tidak datang) | `BrokenBone` | 1 | tidak | 154 | 123 |  |
| 219 (tidak datang) | `Tummy` | 1 | tidak | tidak | 131 |  |
| 234 (tidak datang) | `BrokenBone` | 1 | tidak | tidak | 140 |  |
| 248 (tidak datang) | `Tummy` | 1 | tidak | tidak | 149 |  |
| 262 (tidak datang) | `BrokenBone` | 1 | tidak | tidak | 157 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 10 | 13 | 17 |
| Sanggup sembuh menurut model | 7 | 10 | 13 | 17 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `RunawayTrolley` | Jadwal | detik 45, 85, 120, 155 | Lonceng dan panah kuning 2 detik, lalu troli melintas 22 stud per detik. Dokter di jalur tumbang 1 detik. Barang dan pasien di lantai terbawa ke ujung jalur | Berhenti sebelum garis, atau dash menyeberang |

Biaya kejadian terjadwal: 4 dari jatah 4 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 90 | 130 | 190 | 240 |
| 2 bintang | 150 | 210 | 300 | 380 |
| 3 bintang | 280 | 400 | 560 | 720 |
| Potensi | 378 | 527 | 747 | 959 |
| Pasien untuk 3 bintang | ±5 | ±7 | ±9 | ±11 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 25%, 40%, 75% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Dokter menang adu cepat dengan troli tapi pasiennya tidak.
- Pasien dilempar melewati atas troli dan mendarat di Bed.
- Troli menyeret Intern sampai dinding, lalu dia berdiri dan hormat.

## Main sendirian

- Intern membuat ramuan dan mengantar pasien BrokenBone ke `CastStation`.
- Dia menunggu di luar jalur saat lonceng berbunyi.
- `CastWrap` dia kerjakan hanya sebagai bantuan darurat, setelah pemain pernah memakainya sekali.

## Aset khusus

- `CastStation`: meja berbaring dengan gulungan perban besar.
- Troli makanan dengan roda goyang, bel, dan tumpukan nampan.
- Jalur di lantai: garis kuning putus-putus dan lampu di kedua ujung.
- Pasien BrokenBone: satu lengan bergoyang panjang, versi digips putih.

## Selesai kalau

- [ ] `DevLevelId = "L04"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 180.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 10 (2 pemain), 13 (3 pemain), 17 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 130, 210, 400 memberi 1, 2, 3 bintang. Koin 129 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Lonceng dan panah kuning menyala tepat 2 detik sebelum troli masuk ruangan.
- [ ] Troli tidak pernah mengenai dokter yang berdiri di luar baris 10 dan 11.
- [ ] Barang dan pasien di lantai terbawa ke ujung jalur tanpa kehilangan Sabar.
- [ ] Pasien BrokenBone bisa dilempar dari seberang jalur dan terpasang di `CastStation` kosong.
- [ ] Teman yang memegang lengan pasien menurunkan putaran `CastWrap` dari 3 ke 2.
- [ ] Empat troli lewat sesuai daftar `at` untuk 2 pemain. Untuk 1 pemain, pengatur kejadian boleh mengurangi jadi 3.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L04.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L04",
	chapter = 1,
	order = 4,
	name = "Noodle Arms",
	durationSeconds = 180,
	mapAsset = "L04",
	newMachine = { "CastStation" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "CastStation", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "RunawayTrolley", at = { 45, 85, 120, 155 } },
	},
	waves = {
		{ at = 0, illness = "BrokenBone", count = 1 },
		{ at = 19, illness = "Tummy", count = 1 },
		{ at = 38, illness = "BrokenBone", count = 1 },
		{ at = 56, illness = "Tummy", count = 1 },
		{ at = 74, illness = "Flu", count = 1 },
		{ at = 91, illness = "BrokenBone", count = 1 },
		{ at = 109, illness = "Tummy", count = 1 },
		{ at = 126, illness = "BrokenBone", count = 1 },
		{ at = 142, illness = "Tummy", count = 1 },
		{ at = 158, illness = "BrokenBone", count = 1 },
		{ at = 174, illness = "Flu", count = 1 },
		{ at = 190, illness = "Tummy", count = 1 },
		{ at = 205, illness = "BrokenBone", count = 1 },
		{ at = 219, illness = "Tummy", count = 1 },
		{ at = 234, illness = "BrokenBone", count = 1 },
		{ at = 248, illness = "Tummy", count = 1 },
		{ at = 262, illness = "BrokenBone", count = 1 },
	},
	starCoins = {
		[1] = { 90, 150, 280 },
		[2] = { 130, 210, 400 },
		[3] = { 190, 300, 560 },
		[4] = { 240, 380, 720 },
	},
	tutorial = {
		{ key = "checkup", target = "Bed", text = "Check up your patient", advance = "TaskCompleted" },
		{ key = "carry", target = "CastStation", text = "Carry them to the Cast Station", advance = "PatientPlaced" },
		{ key = "wrap", target = "CastStation", text = "Follow the circle", advance = "TaskCompleted" },
		{ key = "exit", target = "ExitDoor", text = "Hear the bell? Stop!", advance = "PatientDischarged" },
	},
}

return level
```
