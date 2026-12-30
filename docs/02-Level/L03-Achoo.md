# L03 Achoo!

Musim bersin. Pasien Flu menulari tetangganya dan meninggalkan genangan. Ranjang terbagi dua kelompok, jadi memisahkan pasien itu mungkin.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 1 Clinic, level ke-3 |
| Pembuat | **Alek**, tahap M1 |
| Durasi | 180 detik |
| Mesin baru | `MopStation` |
| Kekacauan baru | `Sneeze`: bersin menular, lantai licin |
| Mesin aktif | 5 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation` |
| Penyakit aktif | `Tummy`, `Flu` |

## Tujuan belajar

Setelah level ini pemain:

1. Mengenali Flu dari hidung hijau dan awan bersin.
2. Mengobati Flu lebih dulu, atau menjauhkannya.
3. Mengambil pel, membersihkan, lalu mengembalikan atau melempar pel ke teman.
4. Tahu lantai basah membuat dokter jatuh dan barang terlempar.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L03. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `MopStation`: Tangan mengambil pel, sepatu lewat di atas genangan, genangan hilang.

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `mop` | Genangan hijau sudah ada di tengah jalan menuju pasien pertama. Panah ke pel | Grab the mop | Ambil pelnya | `ItemTaken` di `MopStation` |
| 2 | `clean` | Genangan diberi lingkaran berkedip. Panah menempel di genangan, bukan di mesin | Walk over the puddle | Jalan di atas genangan | `PuddleCleaned` di `MopStation` |
| 3 | `put` | Bayangan pel di tempatnya. Menjatuhkan atau melempar pel juga dihitung | Put the mop down | Taruh pelnya | `ItemPlaced` di `MopStation` |
| 4 | `checkup` | Pasien pertama bersin, awan hijau muncul | Check the sneezy patient | Periksa pasien yang bersin | `TaskCompleted` di `Bed` |
| 5 | `cure` | Kartu pasien menampilkan botol dan ikon menular | Cure sneezers first! | Obati yang bersin dulu! | `PotionGiven` di `Bed` |
| 6 | `exit` | Keset Exit berdenyut | Bring them to the Exit | Antar ke pintu Exit | `PatientDischarged` di `ExitDoor` |

### Kalau pemain melenceng

| Yang terjadi | Jawaban game |
|---|---|
| Menginjak genangan sebelum mengambil pel | Terpeleset seperti biasa. Itu pelajarannya. Genangan tutorial tidak hilang karena diinjak |
| Langsung ke pasien tanpa mengepel | Boleh. Langkah `mop` sampai `put` dianggap selesai saat `Checkup` selesai |
| Berdiri di awan 1,1 detik | Dokter ikut bersin. Ikon hidung muncul di atas kepalanya |

Selama tutorial, bersin pasien pertama tidak menulari dan tidak menambah genangan baru.

## Denah

Dua Bed di kiri atas, dua Bed di tengah bawah. Jarak antar kelompok lebih dari 9 stud, jadi pasien bersih bisa diselamatkan dengan memindahkannya. Di dalam satu kelompok, jaraknya di bawah 9 stud dan menular. Pel ada di bawah kanan, satu lemparan dari ranjang bawah.

Rak panjang `T` memisahkan apotek di atas dan ranjang di bawah. Botol untuk Bed bawah paling cepat dilempar lewat atas rak. Genangan tutorial dipasang di petak (7, 10). Genangan dari bersin tidak pernah muncul di petak mesin atau di keset Exit.

**Lemparan andalan:** `PotionCabinet1` ke `Bed4`. Jalan kaki memutar ±41 stud (2,3 detik). Maju 6 stud lalu lempar ±28 stud lewat atas penghalang: 1 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB..........CCCCC......PPP....|
   2 |BBBB..........CCCCC......PPP....|
   3 |................................|
   4 |................................|
   5 |BBBB............................|
   6 |BBBB............................|
   7 |................................|
   8 |.......TTTTTTTTTTTTTT...........|
   9 |.......TTTTTTTTTTTTTT.........EE|
  10 |..............................EE|
  11 |..............................EE|
  12 |..............................EE|
  13 |................................|
  14 |................................|
  15 |.........BBBB...................|
  16 |.........BBBB...................|
  17 |................................|
  18 |................................|
  19 |.........BBBB...................|
  20 |.........BBBB........WW.........|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `T` rak rendah. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 10, 15 | 4 × 2 | -10, 10 |
| `Bed4` | 10, 19 | 4 × 2 | -10, 18 |
| `PotionCabinet1` | 15, 1 | 5 × 2 | 1, -18 |
| `ExitDoor1` | 31, 9 | 2 × 4 | 30, 0 |
| `PotionMachine1` | 26, 1 | 3 × 2 | 21, -18 |
| `MopStation1` | 22, 20 | 2 × 1 | 12, 19 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 6 petak (terdekat: `PotionMachine` dan `PotionCabinet`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 160), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Flu` | 1 | 0 | 0 | 0 | Pasien tutorial. Selalu Flu, botol biru, di Bed kiri atas |
| 20 | `Tummy` | 1 | 23 | 15 | 12 | Selalu botol kuning, ditaruh di Bed bawah. Aman dari bersin pertama |
| 40 | `Tummy` | 1 | 46 | 30 | 24 | Selalu merah muda |
| 59 | `Flu` | 1 | 68 | 44 | 35 | Flu kedua. Mulai sini bersin menular penuh |
| 78 | `Tummy` | 1 | 90 | 59 | 47 | Biasanya jatuh di sebelah Flu. Pilihan: obati atau pindahkan |
| 96 | `Tummy` | 1 | 111 | 72 | 58 |  |
| 114 | `Flu` | 1 | 132 | 86 | 68 | Flu ketiga, tempo mulai rapat |
| 132 | `Tummy` | 1 | 152 | 99 | 79 |  |
| 150 | `Flu` | 1 | tidak | 113 | 90 | Flu lagi. Puncak untuk 1 dan 2 pemain |
| 167 (tidak datang) | `Tummy` | 1 | tidak | 125 | 100 | Hanya sempat datang untuk 3 dan 4 pemain |
| 183 (tidak datang) | `Tummy` | 1 | tidak | 137 | 110 |  |
| 199 (tidak datang) | `Flu` | 1 | tidak | 149 | 119 | Flu untuk 3 dan 4 pemain, dekat bel |
| 215 (tidak datang) | `Tummy` | 1 | tidak | tidak | 129 |  |
| 231 (tidak datang) | `Flu` | 1 | tidak | tidak | 139 |  |
| 246 (tidak datang) | `Tummy` | 1 | tidak | tidak | 148 |  |
| 261 (tidak datang) | `Flu` | 1 | tidak | tidak | 157 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 9 | 12 | 16 |
| Sanggup sembuh menurut model | 7 | 9 | 12 | 16 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 70 | 120 | 160 | 220 |
| 2 bintang | 110 | 180 | 260 | 340 |
| 3 bintang | 200 | 350 | 490 | 650 |
| Potensi | 263 | 460 | 657 | 862 |
| Pasien untuk 3 bintang | ±4 | ±7 | ±9 | ±11 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 25%, 40%, 75% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Dokter terpeleset, botolnya terbang, dan kebetulan mendarat di pasien yang tepat.
- Dokter bersin sendiri lalu menjatuhkan pasien ke genangan.
- Pel dilempar ke teman yang sedang meluncur.

## Main sendirian

- Intern membuat dan mengantar ramuan. Urutannya ikut Sabar terkecil, jadi mendahulukan Flu tetap keputusan pemain.
- Dia mengepel kalau ada 3 genangan atau lebih dan tidak ada pekerjaan lain.
- Dia bisa terpeleset dan ikut bersin, sama seperti pemain.
- Dia tidak memindahkan pasien antar Bed.

## Aset khusus

- `MopStation`: ember biru dan pel berumbai.
- Genangan jeli hijau muda, tepi putih tebal supaya kelihatan di lantai terang, plus ikon tetes.
- Awan bersin: gumpalan hijau muda, memudar 5 detik.
- Animasi terpeleset dokter dan animasi bersin untuk dokter dan pasien.
- Pasien Flu: hidung hijau berdenyut, syal, bunyi "achoo" yang beda-beda.

## Selesai kalau

- [ ] `DevLevelId = "L03"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 180.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 9 (2 pemain), 12 (3 pemain), 16 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 120, 180, 350 memberi 1, 2, 3 bintang. Koin 119 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Pasien di Bed bawah tidak pernah tertular dari Bed kiri atas.
- [ ] Pasien yang tertular mendapat langkah `Potion` tambahan dan kartunya berubah.
- [ ] Dokter yang memegang pel tidak terpeleset dan mendapat +2 koin per genangan.
- [ ] Barang yang terlempar karena terpeleset bisa ditangkap teman.
- [ ] Jumlah genangan paling banyak 12 dan yang tertua hilang lebih dulu.
- [ ] Pemain yang tidak bisa membedakan hijau dan krem tetap mengenali genangan dari tepi dan ikonnya.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L03.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L03",
	chapter = 1,
	order = 3,
	name = "Achoo!",
	durationSeconds = 180,
	mapAsset = "L03",
	newMachine = { "MopStation" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Sneeze", at = {} },
	},
	waves = {
		{ at = 0, illness = "Flu", count = 1, potion = "Blue" },
		{ at = 20, illness = "Tummy", count = 1, potion = "Yellow" },
		{ at = 40, illness = "Tummy", count = 1, potion = "Pink" },
		{ at = 59, illness = "Flu", count = 1 },
		{ at = 78, illness = "Tummy", count = 1 },
		{ at = 96, illness = "Tummy", count = 1 },
		{ at = 114, illness = "Flu", count = 1 },
		{ at = 132, illness = "Tummy", count = 1 },
		{ at = 150, illness = "Flu", count = 1 },
		{ at = 167, illness = "Tummy", count = 1 },
		{ at = 183, illness = "Tummy", count = 1 },
		{ at = 199, illness = "Flu", count = 1 },
		{ at = 215, illness = "Tummy", count = 1 },
		{ at = 231, illness = "Flu", count = 1 },
		{ at = 246, illness = "Tummy", count = 1 },
		{ at = 261, illness = "Flu", count = 1 },
	},
	starCoins = {
		[1] = { 70, 110, 200 },
		[2] = { 120, 180, 350 },
		[3] = { 160, 260, 490 },
		[4] = { 220, 340, 650 },
	},
	tutorial = {
		{ key = "mop", target = "MopStation", text = "Grab the mop", advance = "ItemTaken" },
		{ key = "clean", target = "MopStation", text = "Walk over the puddle", advance = "PuddleCleaned" },
		{ key = "put", target = "MopStation", text = "Put the mop down", advance = "ItemPlaced" },
		{ key = "checkup", target = "Bed", text = "Check the sneezy patient", advance = "TaskCompleted" },
		{ key = "cure", target = "Bed", text = "Cure sneezers first!", advance = "PotionGiven" },
		{ key = "exit", target = "ExitDoor", text = "Bring them to the Exit", advance = "PatientDischarged" },
	},
}

return level
```
