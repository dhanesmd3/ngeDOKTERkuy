# L14 Attraction

Pasien yang ditempeli sendok dan panci. MRI melepasnya, sekaligus menarik kit dan Zapper yang tergeletak.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 3 Hospital Ship, level ke-14 |
| Pembuat | **Alek**, tahap M5 |
| Durasi | 240 detik |
| Mesin baru | `MRI` |
| Kekacauan baru | `MagnetPull`: magnet menarik semua logam |
| Mesin aktif | 13 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `CastStation`, `XRay`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib`, `Mixer`, `MRI` |
| Penyakit aktif | `BrokenBone`, `Swallowed`, `Combo`, `Magnetitis` |

## Tujuan belajar

Setelah level ini pemain:

1. Menahan dan melepas `MagnetHold` di zona yang pas, dua kali.
2. Membereskan logam di lantai sebelum menyalakan magnet.
3. Memakai magnet dengan sengaja untuk mengambil kit yang jauh.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L14. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `MRI`: Tombol ditahan, sendok di badan pasien dan kit di lantai terbang ke magnet, tombol dilepas sebelum penuh.

### Langkah

Pasien pertama memakai `startAt = "MRI"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `hold` | Pasien pertama sudah di MRI, badannya penuh sendok. Zona pas dibuat 2 kali lebih lebar. Satu kit diletakkan di lantai dekat MRI | Hold, release before full | Tahan, lepas sebelum penuh | `TaskCompleted` di `MRI` |
| 2 | `look` | Kit di lantai sudah menempel di mesin dan diberi lingkaran | Magnets grab metal! Take it | Magnet menarik logam! Ambil | `ItemTaken` di `MRI` |
| 3 | `put` | Panah ke rak kit | Store metal safely | Simpan logam di tempatnya | `ItemPlaced` di `KitRack` |
| 4 | `give` | Kartu menunjukkan botol berikutnya | Now give the potion | Sekarang beri ramuannya | `PotionGiven` di `MRI` |

Kit di lantai saat tutorial adalah satu dari 3 kit ruangan, bukan kit keempat. Kalau tutorial dilewati, ketiga kit mulai di rak. Ramuan boleh diberikan selagi pasien masih di meja MRI, tapi mejanya terpakai selama itu.

## Denah

MRI di tengah dinding atas. Radius tariknya 26 stud (13 petak) mencakup kedua OpTable, tapi kit yang sudah terpasang di meja aman. Rak kit dan Zapper sengaja di luar radius. Yang rawan adalah kit yang sedang dibawa dari rak ke meja. Rak `T` di sini dari kayu, jadi tidak ikut tertarik.

**Lemparan andalan:** `Anesthesia1` ke `OpTable2`. Jalan kaki memutar ±27 stud (1,8 detik). Lempar ±21 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...PPP...RRRRR....AAAA...VVV|
   2 |BBBB...PPP...RRRRR....AAAA...VVV|
   3 |.............RRRRR..............|
   4 |................................|
   5 |BBBB............................|
   6 |BBBB.............TTTTTTTTTTT....|
   7 |.................TTTTTTTTTTT..EE|
   8 |..............................EE|
   9 |BBBB.......OOOO...............EE|
  10 |BBBB.......OOOO...............EE|
  11 |................................|
  12 |...................OOOO.........|
  13 |BBBB..TTTT.........OOOO.........|
  14 |BBBB..TTTT...................KKK|
  15 |.............................KKK|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |......XXXX..CCCCC....SSS..GGG...|
  20 |......XXXX..CCCCCZZ..SSS..GGG...|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `G` `CastStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `V` `Mixer` · `R` `MRI` · `T` rak kayu. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `PotionCabinet1` | 13, 19 | 5 × 2 | -3, 18 |
| `ExitDoor1` | 31, 7 | 2 × 4 | 30, -4 |
| `PotionMachine1` | 8, 1 | 3 × 2 | -15, -18 |
| `CastStation1` | 27, 19 | 3 × 2 | 23, 18 |
| `XRay1` | 7, 19 | 4 × 2 | -16, 18 |
| `Anesthesia1` | 23, 1 | 4 × 2 | 16, -18 |
| `OpTable1` | 12, 9 | 4 × 2 | -6, -2 |
| `OpTable2` | 20, 12 | 4 × 2 | 10, 4 |
| `KitRack1` | 30, 14 | 3 × 2 | 29, 8 |
| `Sink1` | 22, 19 | 3 × 2 | 13, 18 |
| `Defib1` | 18, 20 | 2 × 1 | 4, 19 |
| `Mixer1` | 30, 1 | 3 × 2 | 29, -18 |
| `MRI1` | 14, 1 | 5 × 3 | -1, -17 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `PotionMachine` dan `Bed`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 220), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Magnetitis` | 1 | 0 | 0 | 0 | Pasien tutorial, mulai di MRI |
| 24 | `BrokenBone` | 1 | 28 | 18 | 14 | Istirahat: gips |
| 48 | `Combo` | 1 | 55 | 36 | 29 | Combo untuk melatih Mixer lagi |
| 71 | `Magnetitis` | 1 | 82 | 53 | 43 | Magnetitis kedua, dekat henti jantung detik 85 |
| 94 | `Swallowed` | 1 | 108 | 71 | 56 | Swallowed: kit berpindah saat magnet mungkin menyala |
| 117 | `BrokenBone` | 1 | 135 | 88 | 70 |  |
| 139 | `Magnetitis` | 1 | 160 | 104 | 83 | Magnetitis ketiga |
| 161 | `Combo` | 1 | 186 | 121 | 97 |  |
| 183 | `BrokenBone` | 1 | 211 | 137 | 110 |  |
| 204 | `Magnetitis` | 1 | tidak | 153 | 122 |  |
| 225 (tidak datang) | `Swallowed` | 1 | tidak | 169 | 135 | Hanya sempat datang untuk 3 dan 4 pemain |
| 246 (tidak datang) | `Combo` | 1 | tidak | 185 | 148 |  |
| 266 (tidak datang) | `Magnetitis` | 1 | tidak | 200 | 160 |  |
| 286 (tidak datang) | `BrokenBone` | 1 | tidak | 215 | 172 |  |
| 306 (tidak datang) | `Magnetitis` | 1 | tidak | tidak | 184 |  |
| 325 (tidak datang) | `Combo` | 1 | tidak | tidak | 195 |  |
| 344 (tidak datang) | `Swallowed` | 1 | tidak | tidak | 206 |  |
| 363 (tidak datang) | `Magnetitis` | 1 | tidak | tidak | 218 |  |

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
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 85, 165 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |
| `ShipTilt` | Selalu, mulai dari nol dan penuh di detik 12 | sepanjang ronde, kekuatan 0,5 | Dorongan kiri kanan sampai 7 stud per detik, satu putaran 12,6 detik. Mengenai dokter, barang di lantai, dan pasien di lantai | Lempar searah miring, jangan menaruh barang di lantai |
| `MagnetPull` | Seseorang menahan tombol di `MagnetHold`, atau magnet kelebihan isi | mengikuti keadaan | Logam dalam 26 stud meluncur 16 stud per detik ke MRI dan menempel: kit di lantai, Zapper yang tidak di tempatnya. Dokter yang memegang logam terseret 6 stud per detik. Kit di rak, wastafel, dan `OpTable` aman | Simpan logam di tempatnya dulu, baru tahan. Botol, jantung, dan pel tidak tertarik |

Biaya kejadian terjadwal: 6 dari jatah 9 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 180 | 290 | 440 | 550 |
| 2 bintang | 310 | 490 | 760 | 950 |
| 3 bintang | 410 | 660 | 1020 | 1260 |
| Potensi | 513 | 823 | 1271 | 1581 |
| Pasien untuk 3 bintang | ±5 | ±8 | ±11 | ±13 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Dokter yang memegang kit terseret mundur sambil tetap mencoba berjalan maju.
- Zapper terbang tepat saat dibutuhkan.
- Pasien Magnetitis kabur dan ditarik pulang oleh magnet.

## Main sendirian

- Intern mengantar pasien ke `MRI` dan membuat ramuan setelah pemindaian selesai.
- `MagnetHold` hanya dia kerjakan sebagai bantuan darurat, setelah pemain memakainya sekali.
- Kalau dia memegang kit saat magnet menyala, dia ikut terseret. Itu disengaja.

## Aset khusus

- `MRI` berbentuk donat raksasa dengan garis magnet biru.
- Pasien Magnetitis: sendok, panci, dan garpu taman menempel di baju.
- Ikon magnet kecil di atas benda logam.
- Dengung rendah yang naik nadanya.

## Selesai kalau

- [ ] `DevLevelId = "L14"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 240.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 9 (1 + Intern), 10 (2 pemain), 14 (3 pemain), 18 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 290, 490, 660 memberi 1, 2, 3 bintang. Koin 289 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Hanya benda bertanda logam yang tertarik. Botol, jantung, dan pel diam.
- [ ] Kit di `KitRack`, `Sink`, dan `OpTable` tidak pernah tertarik.
- [ ] Jumlah kit tetap 3 setelah magnet dipakai 20 kali.
- [ ] Dokter yang terseret masih bisa melawan dengan berjalan.
- [ ] Magnet mati saat tombol dilepas, overlay ditutup, atau pemain keluar.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L14.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L14",
	chapter = 3,
	order = 14,
	name = "Attraction",
	durationSeconds = 240,
	mapAsset = "L14",
	newMachine = { "MRI" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "CastStation", count = 1 },
		{ id = "XRay", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
		{ id = "Mixer", count = 1 },
		{ id = "MRI", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "CardiacArrest", at = { 85, 165 } },
		{ id = "ShipTilt", at = {}, strength = 0.5 },
		{ id = "MagnetPull", at = {} },
	},
	waves = {
		{ at = 0, illness = "Magnetitis", count = 1, startAt = "MRI" },
		{ at = 24, illness = "BrokenBone", count = 1 },
		{ at = 48, illness = "Combo", count = 1 },
		{ at = 71, illness = "Magnetitis", count = 1 },
		{ at = 94, illness = "Swallowed", count = 1 },
		{ at = 117, illness = "BrokenBone", count = 1 },
		{ at = 139, illness = "Magnetitis", count = 1 },
		{ at = 161, illness = "Combo", count = 1 },
		{ at = 183, illness = "BrokenBone", count = 1 },
		{ at = 204, illness = "Magnetitis", count = 1 },
		{ at = 225, illness = "Swallowed", count = 1 },
		{ at = 246, illness = "Combo", count = 1 },
		{ at = 266, illness = "Magnetitis", count = 1 },
		{ at = 286, illness = "BrokenBone", count = 1 },
		{ at = 306, illness = "Magnetitis", count = 1 },
		{ at = 325, illness = "Combo", count = 1 },
		{ at = 344, illness = "Swallowed", count = 1 },
		{ at = 363, illness = "Magnetitis", count = 1 },
	},
	starCoins = {
		[1] = { 180, 310, 410 },
		[2] = { 290, 490, 660 },
		[3] = { 440, 760, 1020 },
		[4] = { 550, 950, 1260 },
	},
	tutorial = {
		{ key = "hold", target = "MRI", text = "Hold, release before full", advance = "TaskCompleted" },
		{ key = "look", target = "MRI", text = "Magnets grab metal! Take it", advance = "ItemTaken" },
		{ key = "put", target = "KitRack", text = "Store metal safely", advance = "ItemPlaced" },
		{ key = "give", target = "MRI", text = "Now give the potion", advance = "PotionGiven" },
	},
}

return level
```
