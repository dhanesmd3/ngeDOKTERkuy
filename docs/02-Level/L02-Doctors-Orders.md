# L02 Doctor's Orders

Lemari sekarang hampir selalu kosong: maksimal 1 botol per warna, terisi lagi tiap 30 detik. Sisanya dibuat sendiri di Potion Machine. Pasien yang kelamaan menunggu lari.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 1 Clinic, level ke-2 |
| Pembuat | **Alek**, tahap M1 |
| Durasi | 180 detik |
| Mesin baru | `PotionMachine` |
| Kekacauan baru | `RunawayPatient`: pasien tidak sabar lalu kabur |
| Mesin aktif | 4 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor`, `PotionMachine` |
| Penyakit aktif | `Tummy` |

## Tujuan belajar

Setelah level ini pemain:

1. Bisa membaca resep panah dan memasukkannya di `PotionMachine`.
2. Tahu lemari itu cepat tapi stoknya 1 per warna, mesin itu lambat tapi tidak pernah habis.
3. Memilih pasien berdasarkan Sabar, bukan urutan datang.
4. Tahu pasien kabur bisa ditangkap.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L02. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `PotionMachine`: Empat panah menyala satu per satu, tangan menekan panah yang sama, botol keluar.

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `checkup` | Panah ke pasien pertama. Kartunya selalu menunjukkan botol kuning kerucut berikon bintang | Check up your patient | Periksa pasienmu | `TaskCompleted` di `Bed` |
| 2 | `machine` | Pintu lemari terbuka, isinya kosong dan seekor ngengat keluar. Panah pindah ke mesin. Di level yang punya `PotionMachine`, lemari mulai kosong dan isi pertama muncul 30 detik setelah jam level jalan | Shelf is empty. Make one! | Lemari kosong. Buat sendiri! | `TaskStarted` di `PotionMachine` |
| 3 | `recipe` | Resep kuning disorot. Panah berikutnya yang harus ditekan membesar. Salah tekan hanya mengulang resep dari awal | Copy the arrows | Tiru panahnya | `ItemTaken` di `PotionMachine` |
| 4 | `give` | Lengkung bidik ke pasien | Throw it to your patient! | Lempar ke pasienmu! | `PotionGiven` di `Bed` |
| 5 | `exit` | Keset Exit berdenyut | Bring them to the Exit | Antar ke pintu Exit | `PatientDischarged` di `ExitDoor` |

### Pelajaran kabur

Tidak masuk daftar langkah, karena belum tentu terjadi. Saat pasien pertama di level ini kabur, muncul sekali saja teks "Catch the runner!" ("Tangkap yang kabur!") dengan panah di atas kepalanya.

### Kalau pemain melenceng

| Yang terjadi | Jawaban game |
|---|---|
| Membuat warna yang salah | Pasien menggeleng, kartu memperbesar botol kuning. Sabar tidak dikurangi untuk pasien pertama |
| Salah panah 3 kali | Resep berjalan pelan: panah berikutnya berkedip sampai ditekan |
| Menutup overlay di tengah resep | Panah menunjuk mesin lagi. Langkah tidak mundur lebih jauh dari `machine` |

## Denah

Mesin ramuan ada di balik konter `T` berbentuk L. Konter menutup jalan lurus ke ranjang, tapi botol lewat di atasnya, jadi botol buatan sendiri paling cepat dilempar. Lemari ada di ujung kanan konter yang terbuka, 20 petak (40 stud) dari Bed terdekat, jadi isinya enaknya dioper. Exit turun ke kanan bawah supaya jalur kabur melintasi ruangan.

Deret kursi tunggu di tengah memecah sisi bawah jadi dua lorong. Pasien kabur menempuh minimal 52 stud dengan 10 stud per detik, jadi ada 5 detik atau lebih untuk mencegat. Dokter berlari 18. Konter dan kursi setinggi 2,5 stud, bisa dilempari lewat atasnya.

**Lemparan andalan:** `PotionMachine1` ke `Bed1`. Jalan kaki memutar ±43 stud (2,4 detik). Lempar ±21 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...TT....PPP........CCCCC...|
   2 |BBBB...TT....PPP........CCCCC...|
   3 |.......TT.......................|
   4 |.......TT.......................|
   5 |BBBB...TTTTTTTTTT...............|
   6 |BBBB...TTTTTTTTTT...............|
   7 |................................|
   8 |................................|
   9 |BBBB............................|
  10 |BBBB............................|
  11 |................................|
  12 |................................|
  13 |BBBB.......TTTTTT.............EE|
  14 |BBBB.......TTTTTT.............EE|
  15 |..............................EE|
  16 |..............................EE|
  17 |................................|
  18 |................................|
  19 |................................|
  20 |................................|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `T` konter dan kursi tunggu. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `PotionCabinet1` | 25, 1 | 5 × 2 | 21, -18 |
| `ExitDoor1` | 31, 13 | 2 × 4 | 30, 8 |
| `PotionMachine1` | 14, 1 | 3 × 2 | -3, -18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 8 petak (terdekat: `PotionMachine` dan `PotionCabinet`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 160), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Tummy` | 1 | 0 | 0 | 0 | Pasien tutorial. Selalu botol kuning |
| 20 | `Tummy` | 1 | 23 | 15 | 12 | Selalu botol biru. Lemari masih kosong, mesin lagi |
| 40 | `Tummy` | 1 | 46 | 30 | 24 | Selalu merah muda. Lemari baru terisi, pemain sadar ada dua sumber |
| 59 | `Tummy` | 1 | 68 | 44 | 35 | Warna mulai diacak server |
| 78 | `Tummy` | 1 | 90 | 59 | 47 | Kalau pasien ke-3 belum beres, dia mulai kesal di sekitar sini |
| 96 | `Tummy` | 1 | 111 | 72 | 58 |  |
| 114 | `Tummy` | 1 | 132 | 86 | 68 |  |
| 132 | `Tummy` | 1 | 152 | 99 | 79 | Ritme rapat. Sabar pasien lama hampir habis kalau tidak dipilih |
| 150 | `Tummy` | 1 | tidak | 113 | 90 |  |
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
| Sanggup sembuh menurut model | 7 | 9 | 12 | 16 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |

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

- Pasien kabur dicegat dengan lemparan pasien lain.
- Satu orang teriak urutan panah, temannya salah dengar.
- Pasien ditangkap satu langkah sebelum pintu.

## Main sendirian

- Setelah pemain membuat satu ramuan sendiri, Intern membuat ramuan yang dibutuhkan (5 detik per botol).
- Dia melepas pekerjaannya kalau pemain sedang menuju mesin yang sama.
- Dia mengantar pasien sembuh.
- Dia tidak mengejar pasien kabur, hanya menunjuk dan berteriak. Menangkap itu bagian pemain.

## Aset khusus

- `PotionMachine`: badan jingga, tabung bening, layar resep, 3 bola warna.
- Keadaan kosong per pintu di `PotionCabinet`: tanda "OUT", ikon silang, jam isi ulang kecil.
- Animasi pasien kesal bertahap (menghela napas, mengetuk kaki, berdiri) dan animasi lari panik.
- Konter apotek berbentuk L dan kursi tunggu berderet.

## Selesai kalau

- [ ] `DevLevelId = "L02"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 180.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 9 (2 pemain), 12 (3 pemain), 16 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 110, 180, 330 memberi 1, 2, 3 bintang. Koin 109 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Resep kuning, merah muda, dan biru berbeda, panah pertamanya berbeda, dan diacak tiap ronde.
- [ ] Lemari tidak pernah memegang lebih dari 1 botol per warna (`cabinetStock = 1`).
- [ ] Dua pemain tidak bisa memakai `PotionMachine` bersamaan. Yang kedua melihat nama pemakainya.
- [ ] Pasien dengan Sabar 0 turun, lari langsung ke Exit, dan baru dihitung hilang saat melewatinya.
- [ ] Pasien yang ditangkap Sabarnya jadi 25 dan bisa ditaruh lagi di Bed. Kabur kedua kali tidak bisa ditenangkan.
- [ ] `RunawayPatient` membaca data level, tidak ada pengecekan nama level di kode.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L02.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L02",
	chapter = 1,
	order = 2,
	name = "Doctor's Orders",
	durationSeconds = 180,
	mapAsset = "L02",
	newMachine = { "PotionMachine" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
	},
	waves = {
		{ at = 0, illness = "Tummy", count = 1, potion = "Yellow" },
		{ at = 20, illness = "Tummy", count = 1, potion = "Blue" },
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
		{ key = "checkup", target = "Bed", text = "Check up your patient", advance = "TaskCompleted" },
		{ key = "machine", target = "PotionMachine", text = "Shelf is empty. Make one!", advance = "TaskStarted" },
		{ key = "recipe", target = "PotionMachine", text = "Copy the arrows", advance = "ItemTaken" },
		{ key = "give", target = "Bed", text = "Throw it to your patient!", advance = "PotionGiven" },
		{ key = "exit", target = "ExitDoor", text = "Bring them to the Exit", advance = "PatientDischarged" },
	},
}

return level
```
