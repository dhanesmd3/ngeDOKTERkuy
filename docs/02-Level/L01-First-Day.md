# L01 First Day

Klinik kecil yang rapi. Satu penyakit, tiga mesin, satu meja panjang di tengah yang membuat melempar lebih cepat daripada berjalan.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 1 Clinic, level ke-1 |
| Pembuat | **Alek**, tahap M1 |
| Durasi | 180 detik |
| Mesin baru | `Bed`, `PotionCabinet`, `ExitDoor` |
| Kekacauan baru | Belajar lempar (bukan gangguan, diajarkan lewat tutorial) |
| Mesin aktif | 3 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor` |
| Penyakit aktif | `Tummy` |

## Tujuan belajar

Setelah level ini pemain:

1. Tahu alur dasar tanpa membaca: periksa, ambil botol yang tandanya sama, beri ke pasien, antar ke Exit.
2. Pernah melempar botol ke pasien minimal sekali.
3. Tahu kartu "?" berubah jadi gambar botol (warna, bentuk, ikon) setelah `Checkup`.
4. Berdua atau lebih: sadar bahwa satu orang di sisi kanan meja dan satu di sisi kiri jauh lebih cepat.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L01. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `Bed`: Dokter menempelkan stetoskop ke kepala, dada, perut. Tanda "?" di atas pasien pecah jadi gambar botol.
- `PotionCabinet`: Kartu pasien dan pintu lemari yang bentuknya sama berkedip bersamaan. Tangan mengambil botol, botol terbang ke pasien.
- `ExitDoor`: Pasien diangkat, dibawa ke keset hijau, koin melompat keluar.

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `walk` | Panah besar memantul di atas pasien pertama, garis titik di lantai dari dokter ke Bed | Walk to the patient | Dekati pasiennya | `NearTarget` di `Bed` |
| 2 | `checkup` | Tombol Act berdenyut. Setelah overlay terbuka: tiga titik stetoskop berkedip bergantian, lalu tombol penyakit yang benar diberi bingkai kuning | Press {Act} to check up | Tekan {Act} untuk memeriksa | `TaskCompleted` di `Bed` |
| 3 | `bottle` | Kartu pasien membesar sebentar dan menunjukkan botol biru bulat berikon lingkaran. Pintu lemari dengan tanda yang sama berdenyut | Grab the blue bottle | Ambil botol biru | `ItemTaken` di `PotionCabinet` |
| 4 | `throw` | Lengkung bidik putih dari tangan ke pasien, tombol Throw berdenyut. Selama langkah ini bantuan bidik dikunci ke pasien pertama | Throw it to your patient! | Lempar ke pasienmu! | `PotionGiven` di `Bed` |
| 5 | `carry` | Pasien bersorak dan mengangkat tangan minta digendong | Pick up your patient | Gendong pasiennya | `PatientTaken` di `Bed` |
| 6 | `exit` | Keset hijau Exit berdenyut, garis titik ke pintu | Bring them to the Exit | Antar ke pintu Exit | `PatientDischarged` di `ExitDoor` |

### Kalau pemain melenceng

| Yang terjadi | Jawaban game |
|---|---|
| Diam 8 detik | Panah membesar dan memantul lebih keras. Tidak ada teks tambahan |
| Mengambil botol warna lain | Pasien menggeleng, pintu lemari yang benar berkedip. Sabar tidak dikurangi |
| Lemparan meleset | Botol mental seperti karet dan tergeletak di lantai, bisa diambil lagi. Panah menunjuk botolnya |
| Memberi botol dengan jalan kaki | Tetap maju. Lengkung bidik muncul lagi di pasien kedua dan ketiga sampai pemain pernah melempar sekali |
| Menggendong pasien sebelum diperiksa lalu ke Exit | Pintu menolak dengan bunyi lucu, kartu "?" bergoyang |

## Denah

Meja panjang `T` memisahkan sisi ranjang (kiri) dan sisi lemari (kanan). Lewatnya hanya di gerbang tengah baris 9 sampai 12 dan lorong bawah. Dari lemari, tepi Bed terdekat 17 petak (34 stud), lebih jauh dari batas lempar 28 stud. Jadi cara tercepat: maju ke meja, lempar lewat atasnya, lalu balik ke lemari. Gerbangnya lurus dengan Exit supaya rute pulang gampang ditebak.

Lebar meja 2 petak, tinggi 3 stud: botol dan pasien lewat di atasnya, dokter tidak. Semua Bed kelihatan dari lemari. Kamera HP yang berdiri di meja tengah harus memuat Bed dan lemari sekaligus.

**Lemparan andalan:** `PotionCabinet1` ke `Bed1`. Jalan kaki memutar ±47 stud (2,6 detik). Maju 12 stud lalu lempar ±27 stud lewat atas penghalang: 1,4 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB.........TT.......CCCCC.....|
   2 |BBBB.........TT.......CCCCC.....|
   3 |.............TT.................|
   4 |.............TT.................|
   5 |BBBB.........TT.................|
   6 |BBBB.........TT.................|
   7 |.............TT.................|
   8 |.............TT.................|
   9 |BBBB............................|
  10 |BBBB..........................EE|
  11 |..............................EE|
  12 |..............................EE|
  13 |BBBB.........TT...............EE|
  14 |BBBB.........TT.................|
  15 |.............TT.................|
  16 |.............TT.................|
  17 |.............TT.................|
  18 |.............TT.................|
  19 |................................|
  20 |................................|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `T` meja panjang. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `PotionCabinet1` | 23, 1 | 5 × 2 | 17, -18 |
| `ExitDoor1` | 31, 10 | 2 × 4 | 30, 2 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 18 petak (terdekat: `PotionCabinet` dan `Bed`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 160), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Tummy` | 1 | 0 | 0 | 0 | Pasien tutorial. Selalu botol biru (Hush Fizz) |
| 20 | `Tummy` | 1 | 23 | 15 | 12 | Botol kuning (Zoom Juice). Pemain mengulang alur tanpa panah |
| 40 | `Tummy` | 1 | 46 | 30 | 24 | Botol merah muda (Giggle Goo). Ketiga warna sudah pernah dilihat |
| 59 | `Tummy` | 1 | 68 | 44 | 35 | Pertama kali dua pasien bisa ada bersamaan |
| 78 | `Tummy` | 1 | 90 | 59 | 47 |  |
| 96 | `Tummy` | 1 | 111 | 72 | 58 | Mulai sini warna diacak server |
| 114 | `Tummy` | 1 | 132 | 86 | 68 |  |
| 132 | `Tummy` | 1 | 152 | 99 | 79 |  |
| 150 | `Tummy` | 1 | tidak | 113 | 90 | Kalau berdua, di sini biasanya pembagian sisi terbentuk sendiri |
| 167 (tidak datang) | `Tummy` | 1 | tidak | 125 | 100 | Hanya sempat datang untuk 3 dan 4 pemain |
| 183 (tidak datang) | `Tummy` | 1 | tidak | 137 | 110 |  |
| 199 (tidak datang) | `Tummy` | 1 | tidak | 149 | 119 |  |
| 215 (tidak datang) | `Tummy` | 1 | tidak | tidak | 129 |  |
| 231 (tidak datang) | `Tummy` | 1 | tidak | tidak | 139 |  |
| 246 (tidak datang) | `Tummy` | 1 | tidak | tidak | 148 |  |
| 261 (tidak datang) | `Tummy` | 1 | tidak | tidak | 157 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 9 | 12 | 16 |
| Sanggup sembuh menurut model | 8 | 9 | 12 | 16 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Tidak ada kejadian: `chaos = {}`. Satu-satunya tekanan adalah Sabar, dan di level ini pasien yang bosan berjalan pulang tanpa lari.

Pelajaran lempar datang dari denah dan langkah `throw`.

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 60 | 110 | 160 | 200 |
| 2 bintang | 100 | 180 | 250 | 330 |
| 3 bintang | 190 | 330 | 470 | 610 |
| Potensi | 252 | 441 | 630 | 819 |
| Pasien untuk 3 bintang | ±4 | ±7 | ±9 | ±11 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 25%, 40%, 75% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Botol nyasar mendarat di pasien yang salah dan dia bersendawa pelangi.
- Pasien sembuh dilempar lewat atas meja ke teman yang berdiri di Exit.
- Dua dokter sama-sama menggendong pasien dan saling mempersilakan di gerbang tengah.

## Main sendirian

- Intern mengambil botol yang cocok untuk pasien yang sudah diperiksa, lalu mengantarnya dengan berjalan. Dia tidak melempar.
- Dia mengantar pasien sembuh ke Exit kalau pemain tidak ada di dekat pasien itu.
- Selama tutorial dia diam dan melambaikan tangan, supaya pemain melakukan setiap langkah sendiri.
- Dia tidak membantu `Checkup` sampai pemain memakai Bed satu kali sendiri. Setelah itu hanya bantuan darurat.

## Aset khusus

- Denah klinik: lantai ubin krem, dinding hijau mint, jendela, pot tanaman di sudut.
- Meja panjang rendah dengan alur kaca, tinggi 3 stud.
- `Bed`, `PotionCabinet` (3 pintu: Blue, Yellow, Pink), `ExitDoor` dengan keset hijau.
- Botol ramuan: Hush Fizz (biru, bulat, lingkaran), Zoom Juice (kuning, kerucut, bintang), Giggle Goo (merah muda, kotak, persegi).
- Pasien Tummy: perut bergelembung, bunyi keroncongan.

## Selesai kalau

- [ ] `DevLevelId = "L01"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 180.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 9 (2 pemain), 12 (3 pemain), 16 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 110, 180, 330 memberi 1, 2, 3 bintang. Koin 109 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Orang yang belum pernah main menyelesaikan enam langkah tutorial tanpa dijelaskan siapa pun.
- [ ] Lemparan dari tepi meja ke Bed yang kira-kira sebaris berhasil minimal 9 dari 10 kali di emulator HP.
- [ ] Pasien yang dilempar ke Exit dari jarak 10 stud dihitung pulang.
- [ ] Botol yang salah tidak menghukum pasien tutorial, tapi mengurangi Sabar pasien berikutnya.
- [ ] Pasien yang Sabarnya habis berjalan keluar tanpa lari (kabur baru ada di L02).
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L01.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L01",
	chapter = 1,
	order = 1,
	name = "First Day",
	durationSeconds = 180,
	mapAsset = "L01",
	newMachine = { "Bed", "PotionCabinet", "ExitDoor" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1 },
		{ id = "ExitDoor", count = 1 },
	},
	chaos = {},
	waves = {
		{ at = 0, illness = "Tummy", count = 1, potion = "Blue" },
		{ at = 20, illness = "Tummy", count = 1, potion = "Yellow" },
		{ at = 40, illness = "Tummy", count = 1, potion = "Pink" },
		{ at = 59, illness = "Tummy", count = 1 },
		{ at = 78, illness = "Tummy", count = 1 },
		{ at = 96, illness = "Tummy", count = 1 },
		{ at = 114, illness = "Tummy", count = 1 },
		{ at = 132, illness = "Tummy", count = 1 },
		{ at = 150, illness = "Tummy", count = 1 },
		{ at = 167, illness = "Tummy", count = 1 },
		{ at = 183, illness = "Tummy", count = 1 },
		{ at = 199, illness = "Tummy", count = 1 },
		{ at = 215, illness = "Tummy", count = 1 },
		{ at = 231, illness = "Tummy", count = 1 },
		{ at = 246, illness = "Tummy", count = 1 },
		{ at = 261, illness = "Tummy", count = 1 },
	},
	starCoins = {
		[1] = { 60, 100, 190 },
		[2] = { 110, 180, 330 },
		[3] = { 160, 250, 470 },
		[4] = { 200, 330, 610 },
	},
	tutorial = {
		{ key = "walk", target = "Bed", text = "Walk to the patient", advance = "NearTarget" },
		{ key = "checkup", target = "Bed", text = "Press {Act} to check up", advance = "TaskCompleted" },
		{ key = "bottle", target = "PotionCabinet", text = "Grab the blue bottle", advance = "ItemTaken" },
		{ key = "throw", target = "Bed", text = "Throw it to your patient!", advance = "PotionGiven" },
		{ key = "carry", target = "Bed", text = "Pick up your patient", advance = "PatientTaken" },
		{ key = "exit", target = "ExitDoor", text = "Bring them to the Exit", advance = "PatientDischarged" },
	},
}

return level
```
