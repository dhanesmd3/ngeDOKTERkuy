# L15 Outbreak at Sea (Ujian)

Wabah di tengah laut. Semua yang pernah dipelajari datang bergantian, ditutup sekoci berisi empat pasien.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 3 Hospital Ship, level ke-15, **Ujian** |
| Pembuat | **Dhanes**, tahap M5 |
| Durasi | 240 detik |
| Mesin baru | tidak ada |
| Kekacauan baru | `BigOutbreak`: wabah besar, plus semua kejadian Bab 3 |
| Mesin aktif | 15 jenis: `Bed` ×5, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib`, `FuseBox`, `OrganFridge`, `BoosterBlaster`, `Mixer`, `MRI` |
| Penyakit aktif | `Flu`, `Appendix`, `HeartSwap`, `Sleepwalk`, `Combo`, `Magnetitis` |

## Tujuan belajar

Setelah level ini pemain:

1. Menyelesaikan kejadian berurutan tanpa panik: pilih, bagi, selesaikan.
2. Menekan wabah sebelum menular ke pasien operasi.
3. Menutup permainan dengan level yang terasa seperti kerja tim sungguhan.

## Tutorial mesin baru

Tidak ada mesin baru, jadi `tutorial = {}` dan jam level langsung jalan. Spanduk 3 detik di awal: "Final exam! All hands!" ("Ujian akhir! Semua turun tangan!"). Tiap tahap di bagian Kekacauan punya satu spanduk pendek sendiri, paling banyak 4 kata.

## Denah

Dek terbuka dengan satu deret peti rendah `T` di kanan. Peti menutup jalan lurus ke rak kit dan Exit, jadi mengoper lewat atasnya paling cepat. Lima Bed di sudut kiri atas dan sepanjang dinding atas, zona sekoci `u` di kiri bawah. MRI dan rak kit berseberangan. `FuseBox` di pojok kanan bawah. Semua 15 mesin tetap kelihatan karena petinya rendah.

`XRay` dan `CastStation` sengaja tidak dipasang: tempatnya dipakai `MRI`, `Mixer`, dan zona sekoci, dan penyakit yang butuh keduanya tidak muncul. Ini juga menahan jumlah mesin di 15, bukan 17. `RunawayTrolley` dan `Conveyor` adalah milik gedung di darat, jadi tidak ikut di kapal.

**Lemparan andalan:** `Bed5` ke `ExitDoor1`. Jalan kaki memutar ±39 stud (2,6 detik). Maju 7 stud lalu lempar ±27 stud lewat atas penghalang: 1,2 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB..BBBB..BBBB...PPP..AAAA....|
   2 |BBBB..BBBB..BBBB...PPP..AAAA....|
   3 |.........................TT.....|
   4 |.........................TT.....|
   5 |BBBB.....................TT..KKK|
   6 |BBBB.....................TT..KKK|
   7 |...........OOOO..........TT.....|
   8 |...........OOOO....OOOO..TT.....|
   9 |BBBB...............OOOO..TT...EE|
  10 |BBBB.....................TT...EE|
  11 |.........................TT...EE|
  12 |................YY............EE|
  13 |uuuuuu..RRRRR...YY..............|
  14 |uuuuuu..RRRRR...................|
  15 |uuuuuu..RRRRR................SSS|
  16 |uuuuuu.......................SSS|
  17 |uuuuuu..........................|
  18 |................................|
  19 |........CCCCC........VVV..HH....|
  20 |........CCCCCWW..ZZ..VVV..HH..FF|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `F` `FuseBox` · `H` `OrganFridge` · `Y` `BoosterBlaster` · `V` `Mixer` · `R` `MRI` · `T` peti rendah · `u` zona sekoci, bisa diinjak. Pintu datang ada di dinding kiri, baris 14 sampai 16.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 7, 1 | 4 × 2 | -16, -18 |
| `Bed5` | 13, 1 | 4 × 2 | -4, -18 |
| `PotionCabinet1` | 9, 19 | 5 × 2 | -11, 18 |
| `ExitDoor1` | 31, 9 | 2 × 4 | 30, 0 |
| `PotionMachine1` | 20, 1 | 3 × 2 | 9, -18 |
| `MopStation1` | 14, 20 | 2 × 1 | -4, 19 |
| `Anesthesia1` | 25, 1 | 4 × 2 | 20, -18 |
| `OpTable1` | 12, 7 | 4 × 2 | -6, -6 |
| `OpTable2` | 20, 8 | 4 × 2 | 10, -4 |
| `KitRack1` | 30, 5 | 3 × 2 | 29, -10 |
| `Sink1` | 30, 15 | 3 × 2 | 29, 10 |
| `Defib1` | 18, 20 | 2 × 1 | 4, 19 |
| `FuseBox1` | 31, 20 | 2 × 1 | 30, 19 |
| `OrganFridge1` | 27, 19 | 2 × 2 | 22, 18 |
| `BoosterBlaster1` | 17, 12 | 2 × 2 | 2, 4 |
| `Mixer1` | 22, 19 | 3 × 2 | 13, 18 |
| `MRI1` | 9, 13 | 5 × 3 | -11, 7 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `PotionMachine` dan `Bed`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 220), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Combo` | 1 | 0 | 0 | 0 | Pembuka: Mixer |
| 27 | `Sleepwalk` | 1 | 31 | 20 | 16 | Sleepwalk |
| 54 | `Appendix` | 1 | 62 | 41 | 32 | Appendix, bersamaan dengan badai dan jantung pertama |
| 80 | `Magnetitis` | 1 | 92 | 60 | 48 | Magnetitis saat atau menjelang gelap. Dahulukan MRI selagi listrik ada |
| 107 | `Flu` | 1 | 123 | 80 | 64 | Flu biasa, datang sebelum wabah |
| 133 | `HeartSwap` | 1 | 153 | 100 | 80 | HeartSwap. Selesaikan sebelum sekoci |
| 158 | `Sleepwalk` | 1 | 182 | 119 | 95 |  |
| 184 | `Combo` | 1 | 212 | 138 | 110 | Datang bersama sekoci |
| 209 | `Magnetitis` | 1 | tidak | 157 | 125 |  |
| 234 (tidak datang) | `Appendix` | 1 | tidak | 176 | 140 | Hanya sempat datang untuk 3 dan 4 pemain |
| 259 (tidak datang) | `Sleepwalk` | 1 | tidak | 194 | 155 |  |
| 283 (tidak datang) | `Flu` | 1 | tidak | 212 | 170 |  |
| 308 (tidak datang) | `Combo` | 1 | tidak | tidak | 185 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang (termasuk dari kejadian) | 15 | 16 | 19 | 20 |
| Sanggup sembuh menurut model | 7 | 10 | 14 | 17 |

Pasien dari kejadian datang di luar tabel ini dan detiknya tidak dikalikan: `BigOutbreak` detik 140 (`Flu`, `Flu`, `Flu`); `Ambulance` detik 180 (`Flu`, `Magnetitis`, `Combo`, `Sleepwalk`).

Intern dimatikan: pengali 1,5, jadi 13 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 70, 205 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |
| `Blackout` | Jadwal | detik 100 | Lampu berkedip 3 detik lalu padam. `XRay`, `Anesthesia`, `PotionMachine`, `Mixer`, dan `MRI` mati. Tidur berkurang 1,6 kali lebih cepat | Selesaikan `WireMatch` di `FuseBox`. Listrik tidak menyala sendiri |
| `ShipTilt` | Selalu, mulai dari nol dan penuh di detik 12 | sepanjang ronde | Dorongan kiri kanan sampai 7 stud per detik, satu putaran 12,6 detik. Mengenai dokter, barang di lantai, dan pasien di lantai | Lempar searah miring, jangan menaruh barang di lantai |
| `Sleepwalk` | Pasien `Sleepwalk` 20 detik setelah datang, atau begitu selesai diperiksa | mengikuti keadaan | Pasien berjalan 8 stud per detik sambil tidur, menghalangi lemparan, menggeser barang di lantai | Tembak dengan `BoosterBlaster`. Teman boleh memegangi pasien, tapi dia lepas setelah 6 detik |
| `Storm` | Jadwal | detik 45 | Satu badai = 3 ombak berjarak 6 detik, tiap ombak diberi tanda 2 detik. Barang dan pasien di lantai meluncur 12 stud. Dokter yang sedang dash terpeleset | Pegang barang penting. Task tetap aman |
| `MagnetPull` | Seseorang menahan tombol di `MagnetHold`, atau magnet kelebihan isi | mengikuti keadaan | Logam dalam 26 stud meluncur 16 stud per detik ke MRI dan menempel: kit di lantai, Zapper yang tidak di tempatnya. Dokter yang memegang logam terseret 6 stud per detik. Kit di rak, wastafel, dan `OpTable` aman | Simpan logam di tempatnya dulu, baru tahan. Botol, jantung, dan pel tidak tertarik |
| `BigOutbreak` | Jadwal, satu kali | detik 140 | 35 detik: 3 pasien Flu datang beruntun, jeda bersin jadi 5 sampai 7 detik, dan pasien yang tertular ikut bersin (`chainInfection`) | Satu orang membuat ramuan, satu orang mengepel, pisahkan pasien bersih |
| `Ambulance` | Jadwal. Ditahan kalau pasien di ruangan lebih dari 3 + setengah jumlah pemain | detik 180 | Sirene 5 detik, lalu 4 pasien turun dalam 4 detik. Mereka mengisi Bed kosong, sisanya duduk di zona `u`. Sabar yang di lantai berkurang setengah kecepatan selama 20 detik pertama | Kosongkan Bed saat sirene, periksa yang ringan dulu |

Biaya kejadian terjadwal: 18 dari jatah 18 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

### Tahapan Ujian

| Detik | Tahap | Isi |
|---|---|---|
| 0 sampai 45 | Air tenang | Pasien Bab 3 satu per satu |
| 45 sampai 70 | Badai | Tiga ombak. Barang di lantai meluncur |
| 70 sampai 100 | Jantung | Henti jantung pertama, biasanya saat Appendix menunggu operasi |
| 100 sampai 140 | Gelap | Listrik padam. Mesin ramuan, Mixer, dan MRI mati, jadi botol dari lemari jadi berharga |
| 140 sampai 175 | Wabah | 3 pasien Flu beruntun, bersin lebih sering, yang tertular ikut bersin |
| 180 sampai 205 | Sekoci | 4 pasien berbeda penyakit. Memakai `Ambulance` dengan tampilan sekoci |
| 205 sampai 240 | Ombak terakhir | Henti jantung kedua, lalu sapu bersih tanpa kejadian baru |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 160 | 290 | 420 | 520 |
| 2 bintang | 270 | 490 | 720 | 890 |
| 3 bintang | 360 | 660 | 960 | 1180 |
| Potensi | 446 | 820 | 1201 | 1481 |
| Pasien untuk 3 bintang | ±5 | ±8 | ±12 | ±14 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Tiga pasien bersin serempak dan semua dokter tumbang.
- Sekoci menabrak masuk dan pasien meluncur sampai ke MRI.
- Semua orang tos di detik terakhir sambil lantai masih miring.

## Main sendirian

- Intern membuat dan mengantar ramuan selama wabah, dan mengepel kalau ada 3 genangan atau lebih.
- Saat sekoci datang dia memindahkan pasien ke Bed kosong.
- Saat gelap dia berdiri di `FuseBox` dan melambai. Pemain yang menyambung kabel.
- Aturan lamanya tetap berlaku: tidak mengoperasi, menunggu 8 detik saat henti jantung.

## Aset khusus

- Dek kapal terbuka dengan langit badai.
- Sekoci oranye yang menabrak pintu bay (tampilan untuk `Ambulance`).
- Lampu alarm wabah dan spanduk tahap.
- Musik khusus Ujian Bab 3 dengan lapisan yang bertambah tiap tahap.
- Layar tamat: foto bersama semua pasien, stempel "Chapter 3 complete".

## Selesai kalau

- [ ] `DevLevelId = "L15"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 240.
- [ ] Tidak ada tutorial, hanya spanduk pembuka 3 detik.
- [ ] Jumlah pasien datang: 15 (1 + Intern), 16 (2 pemain), 19 (3 pemain), 20 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 290, 490, 660 memberi 1, 2, 3 bintang. Koin 289 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Tujuh tahap berurutan seperti tabel untuk 2 pemain. Kejadian tidak pernah mundur lebih dari 15 detik.
- [ ] `BigOutbreak` dan `Ambulance` tidak pernah aktif bersamaan.
- [ ] Pasien yang tertular saat wabah tidak kehilangan kemajuan langkahnya.
- [ ] HP patokan tetap lancar di tahap Sekoci dengan 4 pemain (ukur lewat MicroProfiler).
- [ ] Tidak ada kejadian terjadwal baru setelah detik 220.
- [ ] Layar tamat muncul setelah layar hasil, sekali saja per pemain.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L15.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L15",
	chapter = 3,
	order = 15,
	name = "Outbreak at Sea",
	durationSeconds = 240,
	mapAsset = "L15",
	newMachine = {},
	machines = {
		{ id = "Bed", count = 5 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
		{ id = "FuseBox", count = 1 },
		{ id = "OrganFridge", count = 1 },
		{ id = "BoosterBlaster", count = 1 },
		{ id = "Mixer", count = 1 },
		{ id = "MRI", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "CardiacArrest", at = { 70, 205 } },
		{ id = "Blackout", at = { 100 } },
		{ id = "ShipTilt", at = {}, strength = 1 },
		{ id = "Sleepwalk", at = {} },
		{ id = "Storm", at = { 45 } },
		{ id = "MagnetPull", at = {} },
		{ id = "BigOutbreak", at = { 140 }, illnesses = { "Flu", "Flu", "Flu" } },
		{ id = "Ambulance", at = { 180 }, illnesses = { "Flu", "Magnetitis", "Combo", "Sleepwalk" } },
	},
	waves = {
		{ at = 0, illness = "Combo", count = 1 },
		{ at = 27, illness = "Sleepwalk", count = 1 },
		{ at = 54, illness = "Appendix", count = 1 },
		{ at = 80, illness = "Magnetitis", count = 1 },
		{ at = 107, illness = "Flu", count = 1 },
		{ at = 133, illness = "HeartSwap", count = 1 },
		{ at = 158, illness = "Sleepwalk", count = 1 },
		{ at = 184, illness = "Combo", count = 1 },
		{ at = 209, illness = "Magnetitis", count = 1 },
		{ at = 234, illness = "Appendix", count = 1 },
		{ at = 259, illness = "Sleepwalk", count = 1 },
		{ at = 283, illness = "Flu", count = 1 },
		{ at = 308, illness = "Combo", count = 1 },
	},
	starCoins = {
		[1] = { 160, 270, 360 },
		[2] = { 290, 490, 660 },
		[3] = { 420, 720, 960 },
		[4] = { 520, 890, 1180 },
	},
	tutorial = {},
}

return level
```
