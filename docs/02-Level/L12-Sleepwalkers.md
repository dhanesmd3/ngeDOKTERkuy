# L12 Sleepwalkers

Dek malam. Pasien turun dari ranjang sambil tidur dan berkeliaran. Satu meriam balon ramuan di tengah ruangan.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 3 Hospital Ship, level ke-12 |
| Pembuat | **Alek**, tahap M4 |
| Durasi | 240 detik |
| Mesin baru | `BoosterBlaster` |
| Kekacauan baru | `Sleepwalk`: pasien jalan sambil tidur |
| Mesin aktif | 12 jenis: `Bed` ×4, `ExitDoor`, `PotionMachine`, `CastStation`, `XRay`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib`, `OrganFridge`, `BoosterBlaster` |
| Penyakit aktif | `Mystery`, `Appendix`, `HeartSwap`, `Sleepwalk` |

## Tujuan belajar

Setelah level ini pemain:

1. Menembak pasien yang bergerak dengan `BoosterBlaster`.
2. Berdua: satu memegang pasien supaya diam, satu menembak.
3. Memeriksa pasien Sleepwalk hanya kalau penembaknya siap.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L12. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `BoosterBlaster`: Dokter naik ke dudukan, garis bidik mengikuti pasien, balon kena, pasien segar.

### Langkah

Pasien pertama memakai `startAt = "BoosterBlaster"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `mount` | Pasien pertama sudah diperiksa dan berjalan lambat di depan meriam. Panah ke dudukan | Hop on the Blaster | Naik ke meriam balon | `TaskStarted` di `BoosterBlaster` |
| 2 | `shoot` | Garis bidik dibuat 2 kali lebih panjang dan pasien berjalan setengah kecepatan | Splash the sleepwalker! | Ciprati yang jalan tidur! | `BoosterHit` di `BoosterBlaster` |
| 3 | `exit` | Pasien duduk segar di lantai dan melambai | Bring them to the Exit | Antar ke pintu Exit | `PatientDischarged` di `ExitDoor` |

## Denah

Meriam di tengah bawah. Dengan jarak tembak 40 stud dia menjangkau semua Bed, tapi dua OpTable dan sekat `T` memotong garis tembaknya. Pasien yang berkeliaran di balik sekat harus digiring atau dipegang teman.

**Lemparan andalan:** `Anesthesia1` ke `OpTable1`. Jalan kaki memutar ±18 stud (1,2 detik). Lempar ±13 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...XXXX...AAAA...PPP.....KKK|
   2 |BBBB...XXXX...AAAA...PPP.....KKK|
   3 |................................|
   4 |................................|
   5 |BBBB.....TTTTTTTTTT......TT.....|
   6 |BBBB.....................TT.....|
   7 |.........................TT.....|
   8 |...........OOOO.................|
   9 |BBBB.......OOOO.....OOOO........|
  10 |BBBB................OOOO........|
  11 |................................|
  12 |.......TT.....................EE|
  13 |BBBB...TT.....YY..............EE|
  14 |BBBB...TT.....YY..............EE|
  15 |.......TT.....................EE|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |.......GGG........HH....SSS.....|
  20 |.......GGG...ZZ...HH....SSS.....|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `E` `ExitDoor` · `P` `PotionMachine` · `G` `CastStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `H` `OrganFridge` · `Y` `BoosterBlaster` · `T` sekat rendah. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `ExitDoor1` | 31, 12 | 2 × 4 | 30, 6 |
| `PotionMachine1` | 22, 1 | 3 × 2 | 13, -18 |
| `CastStation1` | 8, 19 | 3 × 2 | -15, 18 |
| `XRay1` | 8, 1 | 4 × 2 | -14, -18 |
| `Anesthesia1` | 15, 1 | 4 × 2 | 0, -18 |
| `OpTable1` | 12, 8 | 4 × 2 | -6, -4 |
| `OpTable2` | 21, 9 | 4 × 2 | 12, -2 |
| `KitRack1` | 30, 1 | 3 × 2 | 29, -18 |
| `Sink1` | 25, 19 | 3 × 2 | 19, 18 |
| `Defib1` | 14, 20 | 2 × 1 | -4, 19 |
| `OrganFridge1` | 19, 19 | 2 × 2 | 6, 18 |
| `BoosterBlaster1` | 15, 13 | 2 × 2 | -2, 6 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `Bed` dan `XRay`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 220), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Sleepwalk` | 1 | 0 | 0 | 0 | Pasien tutorial, sudah berjalan sambil tidur |
| 25 | `Mystery` | 1 | 29 | 19 | 15 | Mystery: latihan ulang alur Bab 2 |
| 50 | `Sleepwalk` | 1 | 58 | 38 | 30 | Sleepwalk kedua, kecepatan normal |
| 74 | `Appendix` | 1 | 85 | 56 | 44 | Appendix. Pasien tidur di meja dan pasien jalan tidur sekaligus |
| 98 | `Sleepwalk` | 1 | 113 | 74 | 59 |  |
| 121 | `HeartSwap` | 1 | 140 | 91 | 73 | HeartSwap: alur paling mahal di level ini |
| 145 | `Mystery` | 1 | 167 | 109 | 87 |  |
| 168 | `Sleepwalk` | 1 | 194 | 126 | 101 | Biasanya dua pasien berkeliaran bersamaan |
| 190 | `Appendix` | 1 | 219 | 143 | 114 |  |
| 212 | `Sleepwalk` | 1 | tidak | 159 | 127 |  |
| 234 (tidak datang) | `Mystery` | 1 | tidak | 176 | 140 | Hanya sempat datang untuk 3 dan 4 pemain |
| 256 (tidak datang) | `Sleepwalk` | 1 | tidak | 192 | 154 |  |
| 277 (tidak datang) | `HeartSwap` | 1 | tidak | 208 | 166 |  |
| 297 (tidak datang) | `Sleepwalk` | 1 | tidak | tidak | 178 |  |
| 318 (tidak datang) | `Mystery` | 1 | tidak | tidak | 191 |  |
| 338 (tidak datang) | `Appendix` | 1 | tidak | tidak | 203 |  |
| 358 (tidak datang) | `Sleepwalk` | 1 | tidak | tidak | 215 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 9 | 10 | 13 | 17 |
| Sanggup sembuh menurut model | 6 | 10 | 12 | 16 |

Intern dimatikan: pengali 1,5, jadi 7 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 75, 150 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |
| `ShipTilt` | Selalu, mulai dari nol dan penuh di detik 12 | sepanjang ronde, kekuatan 0,5 | Dorongan kiri kanan sampai 7 stud per detik, satu putaran 12,6 detik. Mengenai dokter, barang di lantai, dan pasien di lantai | Lempar searah miring, jangan menaruh barang di lantai |
| `Sleepwalk` | Pasien `Sleepwalk` 20 detik setelah datang, atau begitu selesai diperiksa | mengikuti keadaan | Pasien berjalan 8 stud per detik sambil tidur, menghalangi lemparan, menggeser barang di lantai | Tembak dengan `BoosterBlaster`. Teman boleh memegangi pasien, tapi dia lepas setelah 6 detik |

Biaya kejadian terjadwal: 6 dari jatah 7 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 120 | 270 | 360 | 480 |
| 2 bintang | 210 | 460 | 620 | 820 |
| 3 bintang | 280 | 620 | 830 | 1090 |
| Potensi | 354 | 772 | 1037 | 1362 |
| Pasien untuk 3 bintang | ±5 | ±8 | ±10 | ±13 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Pasien jalan tidur naik ke meja operasi dan mengira itu kamarnya.
- Balon mengenai teman, dia melayang sebentar lalu bersendawa.
- Dua pasien jalan tidur bertabrakan dan saling minta maaf sambil mendengkur.

## Main sendirian

- Intern memegang pasien jalan tidur supaya diam di garis tembak. Pasien lepas setelah 6 detik.
- Dia tidak naik `BoosterBlaster`.
- Dia mengantar pasien yang sudah segar, mengambil kit, dan mencuci.

## Aset khusus

- `BoosterBlaster` berbentuk terompet mainan di dudukan putar.
- Balon ramuan dan cipratan warna yang hilang 3 detik.
- Pasien Sleepwalk: penutup mata, bantal, topi tidur, tangan lurus ke depan.
- Lampu malam bergaya dek kapal, tetap cukup terang.

## Selesai kalau

- [ ] `DevLevelId = "L12"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 240.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 9 (1 + Intern), 10 (2 pemain), 13 (3 pemain), 17 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 270, 460, 620 memberi 1, 2, 3 bintang. Koin 269 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Pasien Sleepwalk tidak pernah keluar lewat Exit saat tidur.
- [ ] Balon mengenai pasien di layar penembak = kena menurut server, dengan toleransi jaringan yang wajar (uji di latensi 150 ms).
- [ ] Pasien Sleepwalk yang digendong lepas sendiri setelah 6 detik.
- [ ] Balon tidak mengurangi Sabar pasien lain yang terkena.
- [ ] Meriam bisa dipakai dengan satu stik di HP tanpa menutupi ruangan.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L12.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L12",
	chapter = 3,
	order = 12,
	name = "Sleepwalkers",
	durationSeconds = 240,
	mapAsset = "L12",
	newMachine = { "BoosterBlaster" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "CastStation", count = 1 },
		{ id = "XRay", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
		{ id = "OrganFridge", count = 1 },
		{ id = "BoosterBlaster", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "CardiacArrest", at = { 75, 150 } },
		{ id = "ShipTilt", at = {}, strength = 0.5 },
		{ id = "Sleepwalk", at = {} },
	},
	waves = {
		{ at = 0, illness = "Sleepwalk", count = 1, startAt = "BoosterBlaster" },
		{ at = 25, illness = "Mystery", count = 1 },
		{ at = 50, illness = "Sleepwalk", count = 1 },
		{ at = 74, illness = "Appendix", count = 1 },
		{ at = 98, illness = "Sleepwalk", count = 1 },
		{ at = 121, illness = "HeartSwap", count = 1 },
		{ at = 145, illness = "Mystery", count = 1 },
		{ at = 168, illness = "Sleepwalk", count = 1 },
		{ at = 190, illness = "Appendix", count = 1 },
		{ at = 212, illness = "Sleepwalk", count = 1 },
		{ at = 234, illness = "Mystery", count = 1 },
		{ at = 256, illness = "Sleepwalk", count = 1 },
		{ at = 277, illness = "HeartSwap", count = 1 },
		{ at = 297, illness = "Sleepwalk", count = 1 },
		{ at = 318, illness = "Mystery", count = 1 },
		{ at = 338, illness = "Appendix", count = 1 },
		{ at = 358, illness = "Sleepwalk", count = 1 },
	},
	starCoins = {
		[1] = { 120, 210, 280 },
		[2] = { 270, 460, 620 },
		[3] = { 360, 620, 830 },
		[4] = { 480, 820, 1090 },
	},
	tutorial = {
		{ key = "mount", target = "BoosterBlaster", text = "Hop on the Blaster", advance = "TaskStarted" },
		{ key = "shoot", target = "BoosterBlaster", text = "Splash the sleepwalker!", advance = "BoosterHit" },
		{ key = "exit", target = "ExitDoor", text = "Bring them to the Exit", advance = "PatientDischarged" },
	},
}

return level
```
