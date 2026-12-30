# L13 Shake It Up

Pasien Double Trouble butuh ramuan campuran dari dua botol. Badai datang dua kali dan menyapu apa pun yang tergeletak.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 3 Hospital Ship, level ke-13 |
| Pembuat | **Dhanes**, tahap M5 |
| Durasi | 240 detik |
| Mesin baru | `Mixer` |
| Kekacauan baru | `Storm`: badai, barang meluncur |
| Mesin aktif | 13 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation`, `XRay`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib`, `BoosterBlaster`, `Mixer` |
| Penyakit aktif | `Flu`, `Swallowed`, `Sleepwalk`, `Combo` |

## Tujuan belajar

Setelah level ini pemain:

1. Membuat campuran: dua ramuan dasar, masukkan, goyang.
2. Memakai lemari dan mesin ramuan bersamaan supaya dua bahan datang cepat.
3. Memegang atau menyimpan barang sebelum badai.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L13. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `Mixer`: Botol lingkaran dan botol bintang masuk, gagang digoyang, keluar botol dengan dua ikon.

### Langkah

Pasien pertama memakai `startAt = "Mixer"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `first` | Kartu pasien pertama menunjukkan satu botol hijau = biru + kuning. Pasien sudah diperiksa | Make a blue potion | Buat ramuan biru | `ItemTaken` di `PotionMachine` |
| 2 | `drop` | Dua lubang di atas Mixer, satu berkedip biru | Drop it in the Mixer | Masukkan ke Mixer | `ItemPlaced` di `Mixer` |
| 3 | `second` | Lubang kedua berkedip kuning. Panah menunjuk lemari dan mesin ramuan sekaligus | Now add a yellow one | Sekarang tambah yang kuning | `ItemPlaced` di `Mixer` |
| 4 | `shake` | Zona pas dibuat 2 kali lebih lebar | Shake until it matches | Goyang sampai pas | `TaskCompleted` di `Mixer` |
| 5 | `give` | Lengkung bidik ke pasien | Throw it to your patient! | Lempar ke pasienmu! | `PotionGiven` di `Bed` |

## Denah

Mixer di tengah kanan bawah, lemari di kiri bawah, mesin ramuan di dinding atas. Tiga titik ini membentuk segitiga dengan sisi 12 sampai 19 petak, pas untuk dilempar. Loker `T` di kanan memotong jalan dari rak kit ke meja kedua, jadi kit lebih cepat dilempar. Semua penghalang rendah supaya barang yang meluncur saat badai kelihatan.

Enam peti kayu ringan dipasang di map sebagai barang lepas, bukan `T`. Posisi awal: (9, 5), (18, 5), (27, 12), (8, 16), (18, 17), (26, 17). Peti hanya bergerak saat `Storm` dan kembali ke posisi awal 5 detik setelah badai.

**Lemparan andalan:** `KitRack1` ke `OpTable2`. Jalan kaki memutar ±22 stud (1,2 detik). Lempar ±17 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...XXXX...PPP..AAAA....KKK..|
   2 |BBBB...XXXX...PPP..AAAA....KKK..|
   3 |................................|
   4 |................................|
   5 |BBBB...............TTTTTTTTTTT..|
   6 |BBBB...............TTTTTTTTTTT..|
   7 |...........OOOO.................|
   8 |...........OOOO.................|
   9 |BBBB................OOOO........|
  10 |BBBB................OOOO......EE|
  11 |..............................EE|
  12 |..............................EE|
  13 |BBBB.........YY...............EE|
  14 |BBBB.........YY.........TT......|
  15 |........................TT......|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |......CCCCC........VVV....SSS...|
  20 |......CCCCCWW..ZZ..VVV....SSS...|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `Y` `BoosterBlaster` · `V` `Mixer` · `T` loker rendah dan tiang. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `PotionCabinet1` | 7, 19 | 5 × 2 | -15, 18 |
| `ExitDoor1` | 31, 10 | 2 × 4 | 30, 2 |
| `PotionMachine1` | 15, 1 | 3 × 2 | -1, -18 |
| `MopStation1` | 12, 20 | 2 × 1 | -8, 19 |
| `XRay1` | 8, 1 | 4 × 2 | -14, -18 |
| `Anesthesia1` | 20, 1 | 4 × 2 | 10, -18 |
| `OpTable1` | 12, 7 | 4 × 2 | -6, -6 |
| `OpTable2` | 21, 9 | 4 × 2 | 12, -2 |
| `KitRack1` | 28, 1 | 3 × 2 | 25, -18 |
| `Sink1` | 27, 19 | 3 × 2 | 23, 18 |
| `Defib1` | 16, 20 | 2 × 1 | 0, 19 |
| `BoosterBlaster1` | 14, 13 | 2 × 2 | -4, 6 |
| `Mixer1` | 20, 19 | 3 × 2 | 9, 18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `Bed` dan `XRay`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 220), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Combo` | 1 | 0 | 0 | 0 | Pasien tutorial. Selalu butuh Burp Brew (biru + kuning) |
| 24 | `Flu` | 1 | 28 | 18 | 14 | Flu, ramuan dasar |
| 48 | `Sleepwalk` | 1 | 55 | 36 | 29 | Sleepwalk. Badai datang 12 detik kemudian |
| 71 | `Combo` | 1 | 82 | 53 | 43 | Combo kedua, sesudah badai pertama |
| 94 | `Swallowed` | 1 | 108 | 71 | 56 | Swallowed, bersamaan dengan henti jantung detik 95 |
| 117 | `Flu` | 1 | 135 | 88 | 70 |  |
| 139 | `Combo` | 1 | 160 | 104 | 83 | Combo ketiga |
| 161 | `Sleepwalk` | 1 | 186 | 121 | 97 | Sleepwalk. Masih berkeliaran saat badai detik 190 kalau belum ditembak |
| 183 | `Flu` | 1 | 211 | 137 | 110 |  |
| 204 | `Combo` | 1 | tidak | 153 | 122 |  |
| 225 (tidak datang) | `Swallowed` | 1 | tidak | 169 | 135 | Hanya sempat datang untuk 3 dan 4 pemain |
| 246 (tidak datang) | `Sleepwalk` | 1 | tidak | 185 | 148 |  |
| 266 (tidak datang) | `Combo` | 1 | tidak | 200 | 160 |  |
| 286 (tidak datang) | `Flu` | 1 | tidak | 215 | 172 |  |
| 306 (tidak datang) | `Combo` | 1 | tidak | tidak | 184 |  |
| 325 (tidak datang) | `Sleepwalk` | 1 | tidak | tidak | 195 |  |
| 344 (tidak datang) | `Swallowed` | 1 | tidak | tidak | 206 |  |
| 363 (tidak datang) | `Combo` | 1 | tidak | tidak | 218 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 9 | 10 | 14 | 18 |
| Sanggup sembuh menurut model | 6 | 10 | 13 | 16 |

Intern dimatikan: pengali 1,5, jadi 7 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 95, 150 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |
| `ShipTilt` | Selalu, mulai dari nol dan penuh di detik 12 | sepanjang ronde, kekuatan 0,75 | Dorongan kiri kanan sampai 7 stud per detik, satu putaran 12,6 detik. Mengenai dokter, barang di lantai, dan pasien di lantai | Lempar searah miring, jangan menaruh barang di lantai |
| `Sleepwalk` | Pasien `Sleepwalk` 20 detik setelah datang, atau begitu selesai diperiksa | mengikuti keadaan | Pasien berjalan 8 stud per detik sambil tidur, menghalangi lemparan, menggeser barang di lantai | Tembak dengan `BoosterBlaster`. Teman boleh memegangi pasien, tapi dia lepas setelah 6 detik |
| `Storm` | Jadwal | detik 60, 190 | Satu badai = 3 ombak berjarak 6 detik, tiap ombak diberi tanda 2 detik. Barang dan pasien di lantai meluncur 12 stud. Dokter yang sedang dash terpeleset | Pegang barang penting. Task tetap aman |

Biaya kejadian terjadwal: 10 dari jatah 10 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 160 | 250 | 400 | 490 |
| 2 bintang | 270 | 430 | 680 | 840 |
| 3 bintang | 370 | 580 | 910 | 1120 |
| Potensi | 458 | 723 | 1133 | 1398 |
| Pasien untuk 3 bintang | ±5 | ±8 | ±11 | ±13 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Dokter mengocok Mixer sampai badannya ikut bergetar.
- Badai menyapu tiga botol langsung ke kaki Intern.
- Pasien jalan tidur berselancar di atas peti.

## Main sendirian

- Intern membuat dan mengantar bahan ke `Mixer`, warna yang belum ada di dalam.
- `MixShake` hanya dia kerjakan sebagai bantuan darurat, setelah pemain memakainya sekali.
- Dia ikut terdorong ombak kalau tidak sedang task.

## Aset khusus

- `Mixer` dengan tabung bening dan gagang besar.
- Tiga botol campuran: Burp Brew, Moon Milk, Hiccup Punch.
- Peti kayu ringan, 6 buah.
- Hujan di jendela, petir tanpa kilatan keras (ikut pengaturan mode kilat mati).

## Selesai kalau

- [ ] `DevLevelId = "L13"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 240.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 9 (1 + Intern), 10 (2 pemain), 14 (3 pemain), 18 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 250, 430, 580 memberi 1, 2, 3 bintang. Koin 249 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Dua ramuan sewarna ditolak Mixer.
- [ ] Isi Mixer kelihatan oleh semua pemain dan tetap ada kalau pembuatnya keluar.
- [ ] Tiap ombak diberi tanda 2 detik. Dokter yang sedang task tidak tergeser.
- [ ] Tidak ada peti yang menutup Exit atau terjepit di jalur 2 petak setelah badai.
- [ ] Mode kilat mati mengganti petir dengan bingkai putih.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L13.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L13",
	chapter = 3,
	order = 13,
	name = "Shake It Up",
	durationSeconds = 240,
	mapAsset = "L13",
	newMachine = { "Mixer" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "XRay", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
		{ id = "BoosterBlaster", count = 1 },
		{ id = "Mixer", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "CardiacArrest", at = { 95, 150 } },
		{ id = "ShipTilt", at = {}, strength = 0.75 },
		{ id = "Sleepwalk", at = {} },
		{ id = "Storm", at = { 60, 190 } },
	},
	waves = {
		{ at = 0, illness = "Combo", count = 1, startAt = "Mixer", potion = "Green" },
		{ at = 24, illness = "Flu", count = 1 },
		{ at = 48, illness = "Sleepwalk", count = 1 },
		{ at = 71, illness = "Combo", count = 1 },
		{ at = 94, illness = "Swallowed", count = 1 },
		{ at = 117, illness = "Flu", count = 1 },
		{ at = 139, illness = "Combo", count = 1 },
		{ at = 161, illness = "Sleepwalk", count = 1 },
		{ at = 183, illness = "Flu", count = 1 },
		{ at = 204, illness = "Combo", count = 1 },
		{ at = 225, illness = "Swallowed", count = 1 },
		{ at = 246, illness = "Sleepwalk", count = 1 },
		{ at = 266, illness = "Combo", count = 1 },
		{ at = 286, illness = "Flu", count = 1 },
		{ at = 306, illness = "Combo", count = 1 },
		{ at = 325, illness = "Sleepwalk", count = 1 },
		{ at = 344, illness = "Swallowed", count = 1 },
		{ at = 363, illness = "Combo", count = 1 },
	},
	starCoins = {
		[1] = { 160, 270, 370 },
		[2] = { 250, 430, 580 },
		[3] = { 400, 680, 910 },
		[4] = { 490, 840, 1120 },
	},
	tutorial = {
		{ key = "first", target = "PotionMachine", text = "Make a blue potion", advance = "ItemTaken" },
		{ key = "drop", target = "Mixer", text = "Drop it in the Mixer", advance = "ItemPlaced" },
		{ key = "second", target = "Mixer", text = "Now add a yellow one", advance = "ItemPlaced" },
		{ key = "shake", target = "Mixer", text = "Shake until it matches", advance = "TaskCompleted" },
		{ key = "give", target = "Bed", text = "Throw it to your patient!", advance = "PotionGiven" },
	},
}

return level
```
