# L11 Heart to Heart

Naik kapal rumah sakit. Jantung donor ada di kulkas pojok, dan lantainya bergoyang.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 3 Hospital Ship, level ke-11 |
| Pembuat | **Alek**, tahap M4 |
| Durasi | 240 detik |
| Mesin baru | `OrganFridge` |
| Kekacauan baru | `ShipTilt`: lantai miring kena ombak |
| Mesin aktif | 11 jenis: `Bed` ×4, `ExitDoor`, `PotionMachine`, `MopStation`, `CastStation`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib`, `OrganFridge` |
| Penyakit aktif | `Flu`, `BrokenBone`, `Appendix`, `HeartSwap` |

## Tujuan belajar

Setelah level ini pemain:

1. Menyiapkan tiga hal untuk satu operasi: pasien tidur, kit steril, jantung donor.
2. Membaca arah miring sebelum melempar atau meletakkan barang.
3. Membawa jantung dan pasien secara paralel, bukan berurutan.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L11. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `OrganFridge`: Jantung keluar dari kulkas dan melompat ke meja pasien jantung retak.

### Langkah

Pasien pertama memakai `startAt = "OpTable"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `heart` | Pasien pertama tidur di OpTable, kartunya menampilkan jantung retak dan jantung baru. Tidur dibekukan. Panah ke kulkas | Grab a donor heart | Ambil jantung donor | `ItemTaken` di `OrganFridge` |
| 2 | `place` | Bayangan jantung di sisi meja. Kapal mulai miring pelan | Bring it to the table | Bawa ke meja operasi | `ItemPlaced` di `OpTable` |
| 3 | `operate` | Kalau kit belum ada, ikon kit berkedip di atas meja | Swap the heart | Ganti jantungnya | `TaskCompleted` di `OpTable` |

## Denah

Kulkas di kanan bawah, rak kit di kanan atas, dua meja di antaranya. Dua orang bisa berangkat dari meja ke arah berlawanan. Loker rendah `T` di atas meja pertama membuat pasien terbius lebih cepat dilempar. Dua tiang jadi pegangan mata saat lantai miring. Miringnya ke kiri dan kanan, jadi lorong atas dan bawah yang lurus kiri-kanan paling terasa.

**Lemparan andalan:** `Anesthesia1` ke `OpTable1`. Jalan kaki memutar ±18 stud (1,2 detik). Lempar ±13 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...PPP...AAAA..SSS.....KKK..|
   2 |BBBB...PPP...AAAA..SSS.....KKK..|
   3 |................................|
   4 |................................|
   5 |BBBB....TTTTTTTTTT......TT......|
   6 |BBBB....................TT......|
   7 |................................|
   8 |..........OOOO................EE|
   9 |BBBB......OOOO................EE|
  10 |BBBB..........................EE|
  11 |...................OOOO.......EE|
  12 |...................OOOO.........|
  13 |BBBB............................|
  14 |BBBB..........TT................|
  15 |..............TT................|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |......GGG.................HH....|
  20 |......GGG....ZZ...WW......HH....|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `G` `CastStation` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `H` `OrganFridge` · `T` loker rendah dan tiang. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `ExitDoor1` | 31, 8 | 2 × 4 | 30, -2 |
| `PotionMachine1` | 8, 1 | 3 × 2 | -15, -18 |
| `MopStation1` | 19, 20 | 2 × 1 | 6, 19 |
| `CastStation1` | 7, 19 | 3 × 2 | -17, 18 |
| `Anesthesia1` | 14, 1 | 4 × 2 | -2, -18 |
| `OpTable1` | 11, 8 | 4 × 2 | -8, -4 |
| `OpTable2` | 20, 11 | 4 × 2 | 10, 2 |
| `KitRack1` | 28, 1 | 3 × 2 | 25, -18 |
| `Sink1` | 20, 1 | 3 × 2 | 9, -18 |
| `Defib1` | 14, 20 | 2 × 1 | -4, 19 |
| `OrganFridge1` | 27, 19 | 2 × 2 | 22, 18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `PotionMachine` dan `Bed`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 220), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `HeartSwap` | 1 | 0 | 0 | 0 | Pasien tutorial, mulai di OpTable |
| 26 | `Flu` | 1 | 30 | 20 | 16 | Flu saat miring mulai penuh |
| 52 | `BrokenBone` | 1 | 60 | 39 | 31 | Istirahat: BrokenBone |
| 77 | `Appendix` | 1 | 89 | 58 | 46 | Appendix, dekat henti jantung detik 80 |
| 102 | `BrokenBone` | 1 | 118 | 77 | 61 |  |
| 127 | `HeartSwap` | 1 | 147 | 95 | 76 | HeartSwap kedua, tanpa panah |
| 151 | `Flu` | 1 | 174 | 113 | 91 |  |
| 175 | `Appendix` | 1 | 202 | 131 | 105 |  |
| 199 | `BrokenBone` | 1 | tidak | 149 | 119 |  |
| 222 (tidak datang) | `HeartSwap` | 1 | tidak | 167 | 133 | HeartSwap ketiga untuk 3 dan 4 pemain |
| 245 (tidak datang) | `Flu` | 1 | tidak | 184 | 147 | Hanya sempat datang untuk 3 dan 4 pemain |
| 268 (tidak datang) | `BrokenBone` | 1 | tidak | 201 | 161 |  |
| 290 (tidak datang) | `Appendix` | 1 | tidak | 218 | 174 |  |
| 312 (tidak datang) | `HeartSwap` | 1 | tidak | tidak | 187 |  |
| 334 (tidak datang) | `BrokenBone` | 1 | tidak | tidak | 200 |  |
| 355 (tidak datang) | `Flu` | 1 | tidak | tidak | 213 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 9 | 13 | 16 |
| Sanggup sembuh menurut model | 6 | 9 | 12 | 16 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 80, 160 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |
| `ShipTilt` | Selalu, mulai dari nol dan penuh di detik 12 | sepanjang ronde | Dorongan kiri kanan sampai 7 stud per detik, satu putaran 12,6 detik. Mengenai dokter, barang di lantai, dan pasien di lantai | Lempar searah miring, jangan menaruh barang di lantai |

Biaya kejadian terjadwal: 6 dari jatah 7 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 130 | 270 | 350 | 460 |
| 2 bintang | 230 | 460 | 590 | 790 |
| 3 bintang | 300 | 620 | 790 | 1050 |
| Potensi | 378 | 774 | 991 | 1316 |
| Pasien untuk 3 bintang | ±5 | ±8 | ±10 | ±12 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Jantung donor meluncur di lantai dan melompat mengikuti detaknya sendiri.
- Semua orang condong ke kiri bersamaan.
- Pasien kabur melawan kemiringan dan lari di tempat.

## Main sendirian

- Intern mengambil jantung donor dan kit untuk meja yang butuh, kalau pemain belum memegangnya.
- Dia tidak mengantar pasien ke `Anesthesia` kalau sudah ada pasien tidur dan semua OpTable terisi.
- Dia ikut bergeser karena miring, sama seperti pemain.

## Aset khusus

- Denah kapal: lantai kayu biru, jendela bundar, laut bergerak di luar.
- `OrganFridge` merah muda dengan kabut dingin.
- Jantung donor kartun bertangkai seperti mainan.
- Indikator gelembung air di HUD yang menunjukkan arah miring.
- Peluit kapal dan suara ombak.

## Selesai kalau

- [ ] `DevLevelId = "L11"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 240.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 9 (2 pemain), 13 (3 pemain), 16 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 270, 460, 620 memberi 1, 2, 3 bintang. Koin 269 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Pasien di ranjang dan mesin tidak pernah bergeser.
- [ ] Dokter yang sedang task tidak bergeser.
- [ ] Barang yang bergeser tidak menembus mesin atau dinding.
- [ ] Kemiringan kamera bisa dimatikan di pengaturan, pergeserannya tetap sama.
- [ ] `Surgery` untuk HeartSwap ditolak sampai jantung dan kit ada di meja, dengan alasan yang jelas.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L11.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L11",
	chapter = 3,
	order = 11,
	name = "Heart to Heart",
	durationSeconds = 240,
	mapAsset = "L11",
	newMachine = { "OrganFridge" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "CastStation", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
		{ id = "OrganFridge", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "CardiacArrest", at = { 80, 160 } },
		{ id = "ShipTilt", at = {}, strength = 1 },
	},
	waves = {
		{ at = 0, illness = "HeartSwap", count = 1, startAt = "OpTable" },
		{ at = 26, illness = "Flu", count = 1 },
		{ at = 52, illness = "BrokenBone", count = 1 },
		{ at = 77, illness = "Appendix", count = 1 },
		{ at = 102, illness = "BrokenBone", count = 1 },
		{ at = 127, illness = "HeartSwap", count = 1 },
		{ at = 151, illness = "Flu", count = 1 },
		{ at = 175, illness = "Appendix", count = 1 },
		{ at = 199, illness = "BrokenBone", count = 1 },
		{ at = 222, illness = "HeartSwap", count = 1 },
		{ at = 245, illness = "Flu", count = 1 },
		{ at = 268, illness = "BrokenBone", count = 1 },
		{ at = 290, illness = "Appendix", count = 1 },
		{ at = 312, illness = "HeartSwap", count = 1 },
		{ at = 334, illness = "BrokenBone", count = 1 },
		{ at = 355, illness = "Flu", count = 1 },
	},
	starCoins = {
		[1] = { 130, 230, 300 },
		[2] = { 270, 460, 620 },
		[3] = { 350, 590, 790 },
		[4] = { 460, 790, 1050 },
	},
	tutorial = {
		{ key = "heart", target = "OrganFridge", text = "Grab a donor heart", advance = "ItemTaken" },
		{ key = "place", target = "OpTable", text = "Bring it to the table", advance = "ItemPlaced" },
		{ key = "operate", target = "OpTable", text = "Swap the heart", advance = "TaskCompleted" },
	},
}

return level
```
