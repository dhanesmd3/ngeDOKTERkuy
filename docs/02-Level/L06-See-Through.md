# L06 See-Through

Rumah sakit kota. Sakitnya tidak kelihatan dari luar, jadi harus difoto. Lantai berjalan di tengah membantu dan mengganggu.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 2 City Hospital, level ke-6 |
| Pembuat | **Alek**, tahap M2 |
| Durasi | 210 detik |
| Mesin baru | `XRay` |
| Kekacauan baru | `Conveyor`: lantai berjalan |
| Mesin aktif | 7 jenis: `Bed` ×4, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation`, `CastStation`, `XRay` |
| Penyakit aktif | `Tummy`, `Flu`, `BrokenBone`, `Mystery` |

## Tujuan belajar

Setelah level ini pemain:

1. Memakai `XRay` untuk membuka langkah berikutnya.
2. Tahu hasil Mystery bisa `Cast` atau `Potion`.
3. Memakai lantai berjalan sebagai kurir.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L06. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `XRay`: Pasien ditaruh di meja, lensa digeser, berhenti di bebek karet, lingkaran penuh.

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `checkup` | Pasien pertama Mystery. Setelah diperiksa kartunya menampilkan ikon tulang bertanda tanya | Check up your patient | Periksa pasienmu | `TaskCompleted` di `Bed` |
| 2 | `carry` | Panah dari pasien ke mesin X-Ray | Carry them to the X-Ray | Bawa ke mesin X-Ray | `PatientPlaced` di `XRay` |
| 3 | `scan` | Overlay: lensa bergerak sendiri 1 detik sebagai contoh, lalu diserahkan ke pemain | Find it, then hold | Cari, lalu tahan | `TaskCompleted` di `XRay` |
| 4 | `next` | Kartu berubah jadi gips atau botol. Panah menunjuk mesin yang sesuai | Now you know. Treat them! | Sekarang sudah jelas. Obati! | `PatientDischarged` di `ExitDoor` |

## Denah

Sabuk `=` 20 × 3 petak bergerak ke kanan, ke arah Exit. Bed ada di kiri, XRay di atas, gips di bawah, jadi hasil foto menentukan apakah pasien menyeberang sabuk. Sekat `T` di kiri atas bisa dilewati lemparan pasien dari Bed langsung ke meja foto. Naik sabuk dari ujung kiri menghemat jalan ke Exit.

**Lemparan andalan:** `Bed1` ke `XRay1`. Jalan kaki memutar ±27 stud (1,8 detik). Lempar ±19 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB....TT..XXXX...CCCCC...PPP..|
   2 |BBBB....TT..XXXX...CCCCC...PPP..|
   3 |........TT......................|
   4 |........TT......................|
   5 |BBBB....TT......................|
   6 |BBBB....TT......................|
   7 |................................|
   8 |......====================......|
   9 |......====================......|
  10 |......====================......|
  11 |................................|
  12 |................................|
  13 |BBBB...TT.....................EE|
  14 |BBBB...TT.........TTT.........EE|
  15 |.......TT.........TTT.........EE|
  16 |.......TT.....................EE|
  17 |BBBB...TT.......................|
  18 |BBBB...TT.......................|
  19 |............GGG.................|
  20 |............GGG.....WW..........|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `C` `PotionCabinet` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `G` `CastStation` · `X` `XRay` · `T` sekat rendah · `=` lantai berjalan ke kanan, bisa diinjak. Pintu datang ada di dinding kiri, baris 9 sampai 10.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 13 | 4 × 2 | -28, 6 |
| `Bed4` | 1, 17 | 4 × 2 | -28, 14 |
| `PotionCabinet1` | 20, 1 | 5 × 2 | 11, -18 |
| `ExitDoor1` | 31, 13 | 2 × 4 | 30, 8 |
| `PotionMachine1` | 28, 1 | 3 × 2 | 25, -18 |
| `MopStation1` | 21, 20 | 2 × 1 | 10, 19 |
| `CastStation1` | 13, 19 | 3 × 2 | -5, 18 |
| `XRay1` | 13, 1 | 4 × 2 | -4, -18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `PotionMachine` dan `PotionCabinet`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 190), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Mystery` | 1 | 0 | 0 | 0 | Pasien tutorial. Hasil foto selalu `Cast` |
| 22 | `Tummy` | 1 | 25 | 17 | 13 | Istirahat |
| 44 | `BrokenBone` | 1 | 51 | 33 | 26 |  |
| 65 | `Mystery` | 1 | 75 | 49 | 39 | Mystery kedua. Hasil selalu `Potion`, supaya kedua hasil pernah dilihat |
| 86 | `Tummy` | 1 | 99 | 65 | 52 |  |
| 107 | `Mystery` | 1 | 123 | 80 | 64 |  |
| 128 | `Flu` | 1 | 148 | 96 | 77 | Flu pertama di level ini |
| 148 | `BrokenBone` | 1 | 171 | 111 | 89 |  |
| 168 | `Mystery` | 1 | tidak | 126 | 101 |  |
| 187 | `Tummy` | 1 | tidak | 140 | 112 |  |
| 207 (tidak datang) | `Mystery` | 1 | tidak | 155 | 124 | Hanya sempat datang untuk 3 dan 4 pemain |
| 226 (tidak datang) | `BrokenBone` | 1 | tidak | 170 | 136 |  |
| 245 (tidak datang) | `Tummy` | 1 | tidak | 184 | 147 |  |
| 263 (tidak datang) | `Mystery` | 1 | tidak | tidak | 158 |  |
| 281 (tidak datang) | `Flu` | 1 | tidak | tidak | 169 |  |
| 299 (tidak datang) | `Mystery` | 1 | tidak | tidak | 179 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 10 | 13 | 16 |
| Sanggup sembuh menurut model | 7 | 10 | 13 | 16 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `Conveyor` | Selalu menyala | sepanjang ronde | Lantai bergaris panah menggeser dokter, barang, dan pasien kabur ke kanan 7,5 stud per detik. Dokter yang sedang task tidak bergeser | Naik searah supaya cepat, titip barang di atasnya |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 140 | 230 | 320 | 390 |
| 2 bintang | 250 | 400 | 540 | 680 |
| 3 bintang | 330 | 530 | 720 | 900 |
| Potensi | 409 | 659 | 901 | 1128 |
| Pasien untuk 3 bintang | ±6 | ±8 | ±10 | ±12 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Foto memperlihatkan bebek karet padahal pasien mengaku tidak makan apa-apa.
- Pasien ditaruh di sabuk, dokternya lupa, pasien sampai duluan di Exit dan ditolak.
- Dokter melawan arah sabuk sambil bersin.

## Main sendirian

- Intern membawa pasien ke `XRay`, lalu kembali membuat ramuan. Pemain yang memfoto.
- Setelah hasil foto keluar dia mengantar pasien ke `CastStation` atau mengantar ramuannya.
- `XRayScan` dan `CastWrap` hanya dia kerjakan sebagai bantuan darurat.

## Aset khusus

- `XRay`: meja, lengan lensa, layar biru.
- Lantai berjalan dengan tekstur panah bergerak.
- Gambar benda lucu untuk overlay: bebek karet, kunci, telepon mainan.
- Denah kota: lantai abu muda, jendela tinggi, pemandangan gedung.

## Selesai kalau

- [ ] `DevLevelId = "L06"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 210.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 10 (2 pemain), 13 (3 pemain), 16 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 230, 400, 530 memberi 1, 2, 3 bintang. Koin 229 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Kartu Mystery tidak menampilkan `Cast` atau `Potion` sebelum foto selesai.
- [ ] Botol, pasien, dan dokter di sabuk bergeser sama cepat. Dokter yang sedang task tidak bergeser.
- [ ] Barang di ujung kanan sabuk berhenti di petak 27, tidak menembus dinding.
- [ ] Pasien di `XRay` tidak bergeser walau meja dekat sabuk.
- [ ] Client lain melihat posisi barang di sabuk tanpa tersentak di jaringan lambat (uji lewat simulasi latensi Studio).
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L06.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L06",
	chapter = 2,
	order = 6,
	name = "See-Through",
	durationSeconds = 210,
	mapAsset = "L06",
	newMachine = { "XRay" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "MopStation", count = 1 },
		{ id = "CastStation", count = 1 },
		{ id = "XRay", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "Conveyor", at = {} },
	},
	waves = {
		{ at = 0, illness = "Mystery", count = 1, xrayResult = "Cast" },
		{ at = 22, illness = "Tummy", count = 1 },
		{ at = 44, illness = "BrokenBone", count = 1 },
		{ at = 65, illness = "Mystery", count = 1, xrayResult = "Potion" },
		{ at = 86, illness = "Tummy", count = 1 },
		{ at = 107, illness = "Mystery", count = 1 },
		{ at = 128, illness = "Flu", count = 1 },
		{ at = 148, illness = "BrokenBone", count = 1 },
		{ at = 168, illness = "Mystery", count = 1 },
		{ at = 187, illness = "Tummy", count = 1 },
		{ at = 207, illness = "Mystery", count = 1 },
		{ at = 226, illness = "BrokenBone", count = 1 },
		{ at = 245, illness = "Tummy", count = 1 },
		{ at = 263, illness = "Mystery", count = 1 },
		{ at = 281, illness = "Flu", count = 1 },
		{ at = 299, illness = "Mystery", count = 1 },
	},
	starCoins = {
		[1] = { 140, 250, 330 },
		[2] = { 230, 400, 530 },
		[3] = { 320, 540, 720 },
		[4] = { 390, 680, 900 },
	},
	tutorial = {
		{ key = "checkup", target = "Bed", text = "Check up your patient", advance = "TaskCompleted" },
		{ key = "carry", target = "XRay", text = "Carry them to the X-Ray", advance = "PatientPlaced" },
		{ key = "scan", target = "XRay", text = "Find it, then hold", advance = "TaskCompleted" },
		{ key = "next", target = "ExitDoor", text = "Now you know. Treat them!", advance = "PatientDischarged" },
	},
}

return level
```
