# L07 Say Goodnight

Operasi pertama. Bius dulu, lalu berpacu dengan waktu tidur 50 detik. Meja sudah punya kit yang tidak pernah kotor.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 2 City Hospital, level ke-7 |
| Pembuat | **Alek**, tahap M2 |
| Durasi | 210 detik |
| Mesin baru | `Anesthesia`, `OpTable` |
| Kekacauan baru | `WakeUp`: pasien bangun saat dioperasi |
| Mesin aktif | 7 jenis: `Bed` ×4, `ExitDoor`, `PotionMachine`, `CastStation`, `XRay`, `Anesthesia`, `OpTable` ×2 |
| Penyakit aktif | `Tummy`, `BrokenBone`, `Mystery`, `Swallowed` |

## Tujuan belajar

Setelah level ini pemain:

1. Urutan operasi: foto, bius, meja, sayat, keluarkan, jahit.
2. Memastikan meja kosong sebelum membius.
3. Berdua: satu mengoperasi, satu menekan `AirPump`.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L07. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `Anesthesia`: Jarum berayun, tangan menekan saat jarum di hijau, pasien tertidur dan jam Tidur muncul.
- `OpTable`: Pasien tidur dilempar ke meja, tiga gambar bergantian: sayat, keluarkan, jahit.

### Langkah

Pasien pertama memakai `startAt = "Anesthesia"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `gas` | Pasien pertama sudah diperiksa dan difoto, terbaring di meja bius. Zona hijau dibuat 2 kali lebih lebar | Stop the needle on green | Hentikan jarum di hijau | `TaskCompleted` di `Anesthesia` |
| 2 | `table` | Jam Tidur muncul di atas pasien, berdenyut sekali. Panah ke meja terdekat | Asleep! Rush to the table | Sudah tidur! Cepat ke meja | `PatientPlaced` di `OpTable` |
| 3 | `surgery` | Tiap tahap overlay menyorot alatnya. Tidur pasien pertama berhenti di 15 detik terakhir sampai operasi selesai | Cut, pull out, stitch up | Sayat, keluarkan, jahit | `TaskCompleted` di `OpTable` |
| 4 | `exit` | Pasien masih mengantuk dan tersenyum | Bring them to the Exit | Antar ke pintu Exit | `PatientDischarged` di `ExitDoor` |

### Pelajaran memompa

Hanya kalau ada 2 pemain atau lebih: saat seseorang mulai `Surgery`, teman yang mendekat melihat "Help pump air!" ("Bantu pompa udara!"). Ini petunjuk, bukan syarat maju.

## Denah

Alur operasi berjalan searah jarum jam: Bed, XRay, Anesthesia, OpTable, Exit. Meja pertama 6 petak dari meja bius, meja kedua lebih dekat Exit. Konter panjang `T` di bawah dinding mesin membuat pasien terbius paling cepat dilempar ke meja operasi. Sekat kecil di kiri memberi pasien kabur satu tikungan.

**Lemparan andalan:** `Anesthesia1` ke `OpTable1`. Jalan kaki memutar ±30 stud (2 detik). Lempar ±23 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...XXXX....PPP....AAAA......|
   2 |BBBB...XXXX....PPP....AAAA......|
   3 |................................|
   4 |................................|
   5 |BBBB.......TTTTTTTTTTTTTTT......|
   6 |BBBB.......TTTTTTTTTTTTTTT......|
   7 |................................|
   8 |..............................EE|
   9 |BBBB........OOOO..............EE|
  10 |BBBB........OOOO..............EE|
  11 |..............................EE|
  12 |.......TT.......................|
  13 |BBBB...TT...........OOOO........|
  14 |BBBB...TT...........OOOO........|
  15 |.......TT.......................|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |.......GGG......................|
  20 |.......GGG......................|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `E` `ExitDoor` · `P` `PotionMachine` · `G` `CastStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `T` konter rendah dan sekat. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `ExitDoor1` | 31, 8 | 2 × 4 | 30, -2 |
| `PotionMachine1` | 16, 1 | 3 × 2 | 1, -18 |
| `CastStation1` | 8, 19 | 3 × 2 | -15, 18 |
| `XRay1` | 8, 1 | 4 × 2 | -14, -18 |
| `Anesthesia1` | 23, 1 | 4 × 2 | 16, -18 |
| `OpTable1` | 13, 9 | 4 × 2 | -4, -2 |
| `OpTable2` | 21, 13 | 4 × 2 | 12, 6 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `Bed` dan `XRay`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 190), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Swallowed` | 1 | 0 | 0 | 0 | Pasien tutorial, mulai di meja bius |
| 24 | `Tummy` | 1 | 28 | 18 | 14 | Istirahat |
| 48 | `Mystery` | 1 | 55 | 36 | 29 | Mystery: melatih `XRay` lagi |
| 71 | `BrokenBone` | 1 | 82 | 53 | 43 |  |
| 95 | `Swallowed` | 1 | 110 | 71 | 57 | Swallowed kedua, tanpa panah |
| 118 | `Tummy` | 1 | 136 | 89 | 71 |  |
| 141 | `Mystery` | 1 | 163 | 106 | 85 | Mystery terakhir sebelum babak akhir |
| 164 | `Tummy` | 1 | 189 | 123 | 98 |  |
| 187 | `Swallowed` | 1 | tidak | 140 | 112 | Swallowed ketiga. Hanya keburu kalau tim cepat |
| 209 (tidak datang) | `BrokenBone` | 1 | tidak | 157 | 125 | Hanya sempat datang untuk 3 dan 4 pemain |
| 232 (tidak datang) | `Tummy` | 1 | tidak | 174 | 139 |  |
| 254 (tidak datang) | `Swallowed` | 1 | tidak | tidak | 152 |  |
| 276 (tidak datang) | `Mystery` | 1 | tidak | tidak | 166 |  |
| 297 (tidak datang) | `Tummy` | 1 | tidak | tidak | 178 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 9 | 11 | 14 |
| Sanggup sembuh menurut model | 5 | 8 | 11 | 14 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 130 | 210 | 270 | 370 |
| 2 bintang | 220 | 350 | 470 | 630 |
| 3 bintang | 290 | 470 | 620 | 840 |
| Potensi | 367 | 586 | 780 | 1044 |
| Pasien untuk 3 bintang | ±5 | ±7 | ±9 | ±11 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Pasien bangun saat dijahit dan lari dengan benang masih menempel.
- Benda yang keluar dari perut lebih besar dari pasiennya, belepotan jeli ungu.
- Dokter pemompa terlalu semangat, pasien menggembung sebentar.

## Main sendirian

- Intern mengantar pasien ke `XRay`, `Anesthesia`, dan `OpTable`.
- Dia tidak mengantar ke `Anesthesia` kalau sudah ada pasien tidur dan semua OpTable terisi.
- Dia tidak pernah mengoperasi dan tidak memompa. Dia memegang papan "You got this!" di dekat meja.
- Dia mengantar pasien pulang setelah operasi.

## Aset khusus

- `Anesthesia`: meja ungu, tabung gas bening, jarum besar.
- `OpTable` dengan lampu bundar dan garis batas di lantai.
- Overlay `Surgery`: ruang jeli polos dan sedikit cairan jeli ungu anggur. Tanpa darah, tanpa organ realistis.
- Benda tertelan: bebek, kunci, telepon mainan, garpu taman.
- Tirai dan sekat rendah.

## Selesai kalau

- [ ] `DevLevelId = "L07"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 210.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 9 (2 pemain), 11 (3 pemain), 14 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 210, 350, 470 memberi 1, 2, 3 bintang. Koin 209 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] `OpTable` memakai `sterileForever = true`: kit selalu steril dan tidak bisa diangkat.
- [ ] Pasien yang bangun mundur ke langkah `Anesthesia`, bukan ke `Checkup`, dan fase `Surgery` yang sudah selesai tetap tersimpan.
- [ ] `AirPump` hanya bisa dipakai saat orang lain sedang `Surgery` di meja itu.
- [ ] Overlay `Surgery` tertutup sendiri kalau pasien bangun, dan pemain bisa langsung mengejar.
- [ ] Pasien Swallowed melewati `XRay`, `Anesthesia`, `OpTable`, dan Exit tanpa langkah yang dilewati.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L07.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L07",
	chapter = 2,
	order = 7,
	name = "Say Goodnight",
	durationSeconds = 210,
	mapAsset = "L07",
	newMachine = { "Anesthesia", "OpTable" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "CastStation", count = 1 },
		{ id = "XRay", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2, sterileForever = true },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "WakeUp", at = {} },
	},
	waves = {
		{ at = 0, illness = "Swallowed", count = 1, startAt = "Anesthesia" },
		{ at = 24, illness = "Tummy", count = 1 },
		{ at = 48, illness = "Mystery", count = 1 },
		{ at = 71, illness = "BrokenBone", count = 1 },
		{ at = 95, illness = "Swallowed", count = 1 },
		{ at = 118, illness = "Tummy", count = 1 },
		{ at = 141, illness = "Mystery", count = 1 },
		{ at = 164, illness = "Tummy", count = 1 },
		{ at = 187, illness = "Swallowed", count = 1 },
		{ at = 209, illness = "BrokenBone", count = 1 },
		{ at = 232, illness = "Tummy", count = 1 },
		{ at = 254, illness = "Swallowed", count = 1 },
		{ at = 276, illness = "Mystery", count = 1 },
		{ at = 297, illness = "Tummy", count = 1 },
	},
	starCoins = {
		[1] = { 130, 220, 290 },
		[2] = { 210, 350, 470 },
		[3] = { 270, 470, 620 },
		[4] = { 370, 630, 840 },
	},
	tutorial = {
		{ key = "gas", target = "Anesthesia", text = "Stop the needle on green", advance = "TaskCompleted" },
		{ key = "table", target = "OpTable", text = "Asleep! Rush to the table", advance = "PatientPlaced" },
		{ key = "surgery", target = "OpTable", text = "Cut, pull out, stitch up", advance = "TaskCompleted" },
		{ key = "exit", target = "ExitDoor", text = "Bring them to the Exit", advance = "PatientDischarged" },
	},
}

return level
```
