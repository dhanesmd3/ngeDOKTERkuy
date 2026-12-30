# L08 Wash Your Hands

Kit sekarang bisa kotor dan hanya ada 3. Operasi berhenti total kalau tidak ada yang mencuci.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 2 City Hospital, level ke-8 |
| Pembuat | **Dhanes**, tahap M3 |
| Durasi | 210 detik |
| Mesin baru | `KitRack`, `Sink` |
| Kekacauan baru | `DirtyKits`: kit kotor habis stok |
| Mesin aktif | 9 jenis: `Bed` ×4, `ExitDoor`, `PotionMachine`, `MopStation`, `XRay`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink` |
| Penyakit aktif | `Tummy`, `Flu`, `Swallowed`, `Appendix` |

## Tujuan belajar

Setelah level ini pemain:

1. Siklus kit: rak, meja, operasi, cuci, kembali ke rak.
2. Mencuci sebelum stok habis, bukan sesudahnya.
3. Berbagi peran: ahli bedah dan juru cuci.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L08. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `KitRack`: Kit diambil dari rak dan mendarat di meja operasi yang kosong.
- `Sink`: Kit belepotan jeli ungu masuk wastafel, digosok, lalu meluncur bersih ke rak.

### Langkah

Pasien pertama memakai `startAt = "OpTable"`: pemeriksaan dan langkah sebelum mesin itu dianggap sudah beres, supaya tutorial langsung ke hal baru. Kalau tutorial dilewati, `startAt` diabaikan dan pasien pertama datang seperti biasa.

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `kit` | Pasien pertama sudah tidur di meja operasi yang kosong dari kit. Tidurnya berhenti selama tutorial. Panah ke rak | Grab a clean kit | Ambil kit bersih | `ItemTaken` di `KitRack` |
| 2 | `place` | Bayangan kit di sisi meja | Put it on the table | Taruh di meja operasi | `ItemPlaced` di `OpTable` |
| 3 | `operate` | Tombol Act berdenyut | Now operate | Sekarang operasi | `TaskCompleted` di `OpTable` |
| 4 | `dirty` | Kit belepotan jeli ungu dan berbau (garis bau kartun) | Take the dirty kit | Ambil kit kotornya | `ItemTaken` di `OpTable` |
| 5 | `wash` | Noda berkedip di overlay | Scrub it clean | Gosok sampai bersih | `TaskCompleted` di `Sink` |

## Denah

Rak kit di sudut kanan atas, wastafel di kiri bawah. Jarak ini sengaja jauh: kit bersih meluncur lewat pipa ke rak, jadi yang mencuci bukan orang yang paling dekat untuk mengambil. Dua meja ada di antara keduanya. Lemari linen `T` menghalangi jalan lurus dari rak ke meja kedua, jadi kit lebih cepat dilempar.

**Lemparan andalan:** `KitRack1` ke `OpTable2`. Jalan kaki memutar ±33 stud (1,8 detik). Maju 2 stud lalu lempar ±27 stud lewat atas penghalang: 0,8 detik, dan pelempar tidak perlu jalan balik.

32 × 20 petak, 1 petak = 2 stud, jadi 64 × 40 stud. Baris 1 = dinding belakang (atas layar).

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |BBBB...XXXX...PPP...AAAA.....KKK|
   2 |BBBB...XXXX...PPP...AAAA.....KKK|
   3 |................................|
   4 |................................|
   5 |BBBB............................|
   6 |BBBB............................|
   7 |................................|
   8 |............OOOO................|
   9 |BBBB........OOOO...TTTTTTTTTTT..|
  10 |BBBB...............TTTTTTTTTTT..|
  11 |................................|
  12 |................................|
  13 |BBBB....TTT.......OOOO..........|
  14 |BBBB....TTT.......OOOO........EE|
  15 |..............................EE|
  16 |..............................EE|
  17 |..............................EE|
  18 |................................|
  19 |.......SSS......................|
  20 |.......SSS....WW................|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `E` `ExitDoor` · `P` `PotionMachine` · `W` `MopStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `T` lemari linen dan sekat. Pintu datang ada di dinding kiri, baris 17 sampai 18.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 9 | 4 × 2 | -28, -2 |
| `Bed4` | 1, 13 | 4 × 2 | -28, 6 |
| `ExitDoor1` | 31, 14 | 2 × 4 | 30, 10 |
| `PotionMachine1` | 15, 1 | 3 × 2 | -1, -18 |
| `MopStation1` | 15, 20 | 2 × 1 | -2, 19 |
| `XRay1` | 8, 1 | 4 × 2 | -14, -18 |
| `Anesthesia1` | 21, 1 | 4 × 2 | 12, -18 |
| `OpTable1` | 13, 8 | 4 × 2 | -4, -4 |
| `OpTable2` | 19, 13 | 4 × 2 | 8, 6 |
| `KitRack1` | 30, 1 | 3 × 2 | 29, -18 |
| `Sink1` | 8, 19 | 3 × 2 | -15, 18 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `Bed` dan `XRay`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 190), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Appendix` | 1 | 0 | 0 | 0 | Pasien tutorial, mulai di OpTable tanpa kit |
| 27 | `Tummy` | 1 | 31 | 20 | 16 | Istirahat |
| 54 | `Flu` | 1 | 62 | 41 | 32 | Flu dekat jalur steril. Obati cepat |
| 80 | `Appendix` | 1 | 92 | 60 | 48 |  |
| 106 | `Swallowed` | 1 | 122 | 80 | 64 | Swallowed: alur terpanjang |
| 132 | `Tummy` | 1 | 152 | 99 | 79 |  |
| 158 | `Appendix` | 1 | 182 | 119 | 95 | Operasi keempat. Kalau belum ada yang mencuci, rak kosong di sini |
| 183 | `Flu` | 1 | tidak | 137 | 110 |  |
| 208 (tidak datang) | `Tummy` | 1 | tidak | 156 | 125 | Hanya sempat datang untuk 3 dan 4 pemain |
| 233 (tidak datang) | `Swallowed` | 1 | tidak | 175 | 140 |  |
| 257 (tidak datang) | `Appendix` | 1 | tidak | tidak | 154 |  |
| 281 (tidak datang) | `Tummy` | 1 | tidak | tidak | 169 |  |
| 305 (tidak datang) | `Flu` | 1 | tidak | tidak | 183 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 7 | 8 | 10 | 13 |
| Sanggup sembuh menurut model | 5 | 8 | 9 | 13 |

Intern dimatikan: pengali 1,5, jadi 5 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Sneeze` | Pasien `Flu` yang belum minum ramuan, tiap 7 sampai 10 detik | mengikuti keadaan | Awan hijau radius 4,6 stud selama 5 detik, 50% meninggalkan genangan 34 detik. Pasien berbaring dalam 9 stud punya peluang 40% tertular (tambah langkah `Potion`). Dokter yang 1,1 detik di awan ikut bersin dan menjatuhkan barang | Obati Flu dulu, pindahkan pasien ke Bed yang jauh, pel genangan (+2 koin) |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 90 | 180 | 220 | 320 |
| 2 bintang | 150 | 300 | 380 | 540 |
| 3 bintang | 200 | 400 | 510 | 720 |
| Potensi | 245 | 502 | 636 | 900 |
| Pasien untuk 3 bintang | ±4 | ±6 | ±8 | ±10 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Kit kotor dilempar ke wastafel dari ujung ruangan dan masuk.
- Semua orang mengira orang lain yang mencuci.
- Dokter yang mencuci ketularan bersin, busa terbang ke mana-mana.

## Main sendirian

- Intern mengangkat kit kotor dari meja yang ditunggu pasien, lalu mencucinya (4,5 detik).
- Dia mengambil kit bersih untuk meja yang butuh, kecuali pemain sudah memegang kit atau sedang menuju rak.
- Dia membuat ramuan di sela-selanya. Dia tidak mengoperasi.

## Aset khusus

- `KitRack` hijau toska dengan 3 slot yang kelihatan dari jauh.
- `Sink` dengan keran besar dan busa.
- Kit steril (biru muda, ikon kilau) dan kit kotor (belepotan jeli ungu, ikon lalat).
- Ikon stok kit di HUD: 3 kotak.

## Selesai kalau

- [ ] `DevLevelId = "L08"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 210.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 7 (1 + Intern), 8 (2 pemain), 10 (3 pemain), 13 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 180, 300, 400 memberi 1, 2, 3 bintang. Koin 179 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Jumlah kit di ruangan selalu tepat 3: rak + meja + tangan + lantai + wastafel.
- [ ] Meja dengan kit kotor menolak `Surgery` dan menjelaskan kenapa.
- [ ] Kit yang dilempar ke rak, meja, atau wastafel diterima sesuai kondisinya.
- [ ] Kit yang jatuh ke lantai tetap pada kondisinya.
- [ ] Aturan kit tidak aktif di L07 karena `OpTable` di data L07 memakai `sterileForever = true`.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L08.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L08",
	chapter = 2,
	order = 8,
	name = "Wash Your Hands",
	durationSeconds = 210,
	mapAsset = "L08",
	newMachine = { "KitRack", "Sink" },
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
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Sneeze", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
	},
	waves = {
		{ at = 0, illness = "Appendix", count = 1, startAt = "OpTable" },
		{ at = 27, illness = "Tummy", count = 1 },
		{ at = 54, illness = "Flu", count = 1 },
		{ at = 80, illness = "Appendix", count = 1 },
		{ at = 106, illness = "Swallowed", count = 1 },
		{ at = 132, illness = "Tummy", count = 1 },
		{ at = 158, illness = "Appendix", count = 1 },
		{ at = 183, illness = "Flu", count = 1 },
		{ at = 208, illness = "Tummy", count = 1 },
		{ at = 233, illness = "Swallowed", count = 1 },
		{ at = 257, illness = "Appendix", count = 1 },
		{ at = 281, illness = "Tummy", count = 1 },
		{ at = 305, illness = "Flu", count = 1 },
	},
	starCoins = {
		[1] = { 90, 150, 200 },
		[2] = { 180, 300, 400 },
		[3] = { 220, 380, 510 },
		[4] = { 320, 540, 720 },
	},
	tutorial = {
		{ key = "kit", target = "KitRack", text = "Grab a clean kit", advance = "ItemTaken" },
		{ key = "place", target = "OpTable", text = "Put it on the table", advance = "ItemPlaced" },
		{ key = "operate", target = "OpTable", text = "Now operate", advance = "TaskCompleted" },
		{ key = "dirty", target = "OpTable", text = "Take the dirty kit", advance = "ItemTaken" },
		{ key = "wash", target = "Sink", text = "Scrub it clean", advance = "TaskCompleted" },
	},
}

return level
```
