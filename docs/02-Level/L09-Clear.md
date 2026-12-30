# L09 Clear!

Alarm merah bisa berbunyi kapan saja. Satu Zapper untuk seluruh ruangan, dan teman yang berdiri terlalu dekat ikut terbang.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 2 City Hospital, level ke-9 |
| Pembuat | **Dhanes**, tahap M3 |
| Durasi | 210 detik |
| Mesin baru | `Defib` |
| Kekacauan baru | `CardiacArrest`: henti jantung, teman ikut kesetrum |
| Mesin aktif | 10 jenis: `Bed` ×4, `ExitDoor`, `PotionMachine`, `MopStation`, `XRay`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib` |
| Penyakit aktif | `Tummy`, `Flu`, `Swallowed`, `Appendix` |

## Tujuan belajar

Setelah level ini pemain:

1. Meninggalkan pekerjaan untuk menolong dalam 24 detik.
2. Tahu letak `Defib` tanpa mencari.
3. Menjauh dari pasien saat ada yang memegang Zapper.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L09. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `Defib`: Garis detak datar, tangan mengambil Zapper, dua kali tekan di hijau. Dokter di dalam lingkaran bahaya ikut terpental.

### Langkah

Pasien pertama memakai `startAt = "OpTable"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `alarm` | Pasien pertama ada di OpTable, jantungnya langsung berhenti. Hitungan 24 detik tampil tapi dibekukan. Panah ke Zapper | Heart stopped! Grab the Zapper | Jantung berhenti! Ambil Zapper | `ItemTaken` di `Defib` |
| 2 | `shock` | Lingkaran bahaya 5,6 stud di lantai sekitar pasien. Overlay: zona hijau berkedip | Hit green two times | Tekan di hijau dua kali | `PatientRevived` di `OpTable` |
| 3 | `return` | Bayangan Zapper di tempatnya | Put the Zapper back | Kembalikan Zappernya | `ItemPlaced` di `Defib` |

## Denah

Zapper di tengah dinding bawah. Kedua meja operasi dalam 14 petak, Bed paling jauh ada di sudut kiri atas. Bagian tengah ruangan dibiarkan kosong untuk jalur lari darurat.

**Lemparan andalan:** `Anesthesia1` ke `OpTable1`. Jalan kaki memutar ±16 stud (1,1 detik). Lempar ±12 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...AAAA...PPP..XXXX......KKK|
   2 |BBBB...AAAA...PPP..XXXX......KKK|
   3 |................................|
   4 |................................|
   5 |BBBB...TTTTTTTTTT...............|
   6 |BBBB............................|
   7 |................................|
   8 |...........OOOO...............EE|
   9 |BBBB.......OOOO...............EE|
  10 |BBBB..........................EE|
  11 |..............................EE|
  12 |.........TTT.......OOOO.........|
  13 |BBBB.....TTT.......OOOO.........|
  14 |BBBB............................|
  15 |................................|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |........SSS.....................|
  20 |........SSS.....ZZ......WW......|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `T` sekat rendah. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `ExitDoor1` | 31, 8 | 2 × 4 | 30, -2 |
| `PotionMachine1` | 15, 1 | 3 × 2 | -1, -18 |
| `MopStation1` | 25, 20 | 2 × 1 | 18, 19 |
| `XRay1` | 20, 1 | 4 × 2 | 10, -18 |
| `Anesthesia1` | 8, 1 | 4 × 2 | -14, -18 |
| `OpTable1` | 12, 8 | 4 × 2 | -6, -4 |
| `OpTable2` | 20, 12 | 4 × 2 | 10, 4 |
| `KitRack1` | 30, 1 | 3 × 2 | 29, -18 |
| `Sink1` | 9, 19 | 3 × 2 | -13, 18 |
| `Defib1` | 17, 20 | 2 × 1 | 2, 19 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `Bed` dan `Anesthesia`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 190), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Appendix` | 1 | 0 | 0 | 0 | Pasien tutorial, mulai di OpTable, jantungnya berhenti begitu tutorial mulai |
| 26 | `Tummy` | 1 | 30 | 20 | 16 | Istirahat setelah kejutan pertama |
| 52 | `Swallowed` | 1 | 60 | 39 | 31 | Datang sebelum henti jantung detik 60 |
| 77 | `Flu` | 1 | 89 | 58 | 46 | Flu bersamaan dengan antrean kit |
| 103 | `Appendix` | 1 | 119 | 77 | 62 | Appendix, hampir bersamaan dengan henti jantung detik 105 |
| 128 | `Tummy` | 1 | 148 | 96 | 77 |  |
| 153 | `Flu` | 1 | 177 | 115 | 92 |  |
| 178 | `Appendix` | 1 | tidak | 134 | 107 | Biasanya dua operasi berjalan bersamaan |
| 202 (tidak datang) | `Tummy` | 1 | tidak | 152 | 121 | Hanya sempat datang untuk 3 dan 4 pemain |
| 226 (tidak datang) | `Swallowed` | 1 | tidak | 170 | 136 |  |
| 250 (tidak datang) | `Tummy` | 1 | tidak | 188 | 150 |  |
| 274 (tidak datang) | `Flu` | 1 | tidak | tidak | 164 |  |
| 298 (tidak datang) | `Appendix` | 1 | tidak | tidak | 179 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 7 | 8 | 11 | 13 |
| Sanggup sembuh menurut model | 5 | 7 | 10 | 12 |

Intern dimatikan: pengali 1,5, jadi 5 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 60, 105, 150 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |

Biaya kejadian terjadwal: 9 dari jatah 9 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

Tutorial menyalakan satu `CardiacArrest` sendiri lewat field `event`. Yang itu tidak memakai jatah.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 90 | 170 | 220 | 310 |
| 2 bintang | 150 | 290 | 380 | 520 |
| 3 bintang | 200 | 380 | 510 | 700 |
| Potensi | 255 | 476 | 632 | 874 |
| Pasien untuk 3 bintang | ±4 | ±6 | ±8 | ±10 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Dokter yang mau membantu malah ikut kesetrum dan rambutnya berdiri.
- Zapper dilempar melintasi ruangan dan ditangkap.
- Tiga dokter jatuh bersamaan, pasiennya bangun segar.

## Main sendirian

- Intern menunggu 8 detik setelah jantung berhenti, baru mengambil Zapper.
- Kalau pemain sudah memegang Zapper, Intern meneruskan pekerjaannya.
- Di luar itu dia mengantar pasien, mengambil kit, dan mencuci.

## Aset khusus

- `Defib`: kotak putih dengan dua gagang, sarung tangan karet, petir kuning.
- Lingkaran bahaya di lantai dan alarm merah di tepi layar.
- Efek rambut berdiri dan wajah gosong kartun 2 detik.
- Bunyi detak jantung yang makin cepat dan bunyi hidup kembali.

## Selesai kalau

- [ ] `DevLevelId = "L09"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 210.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 7 (1 + Intern), 8 (2 pemain), 11 (3 pemain), 13 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 170, 290, 380 memberi 1, 2, 3 bintang. Koin 169 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Server yang menghitung 24 detik. Mengerjakan `Shock` memperlambat hitungan jadi 0,3 kali.
- [ ] Dokter dalam 5,6 stud jatuh dan menjatuhkan barang. Pemegang Zapper tidak.
- [ ] Tidak pernah ada dua henti jantung bersamaan.
- [ ] Tidak ada henti jantung baru dalam 24 detik terakhir level, supaya hitungannya sempat selesai.
- [ ] Kalau tidak ada pasien yang memenuhi syarat, kejadian ditunda 3 detik, bukan dibatalkan.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L09.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L09",
	chapter = 2,
	order = 9,
	name = "Clear!",
	durationSeconds = 210,
	mapAsset = "L09",
	newMachine = { "Defib" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "XRay", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "CardiacArrest", at = { 60, 105, 150 } },
	},
	waves = {
		{ at = 0, illness = "Appendix", count = 1, startAt = "OpTable" },
		{ at = 26, illness = "Tummy", count = 1 },
		{ at = 52, illness = "Swallowed", count = 1 },
		{ at = 77, illness = "Flu", count = 1 },
		{ at = 103, illness = "Appendix", count = 1 },
		{ at = 128, illness = "Tummy", count = 1 },
		{ at = 153, illness = "Flu", count = 1 },
		{ at = 178, illness = "Appendix", count = 1 },
		{ at = 202, illness = "Tummy", count = 1 },
		{ at = 226, illness = "Swallowed", count = 1 },
		{ at = 250, illness = "Tummy", count = 1 },
		{ at = 274, illness = "Flu", count = 1 },
		{ at = 298, illness = "Appendix", count = 1 },
	},
	starCoins = {
		[1] = { 90, 150, 200 },
		[2] = { 170, 290, 380 },
		[3] = { 220, 380, 510 },
		[4] = { 310, 520, 700 },
	},
	tutorial = {
		{ key = "alarm", target = "Defib", text = "Heart stopped! Grab the Zapper", advance = "ItemTaken", event = "CardiacArrest" },
		{ key = "shock", target = "OpTable", text = "Hit green two times", advance = "PatientRevived" },
		{ key = "return", target = "Defib", text = "Put the Zapper back", advance = "ItemPlaced" },
	},
}

return level
```
