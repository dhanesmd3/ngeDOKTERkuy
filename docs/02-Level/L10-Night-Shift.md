# L10 Night Shift (Ujian)

Jaga malam. Ronde dibuka dalam gelap, lalu listrik padam lagi dua kali. Pasien terbangun lebih cepat, dan sekringnya ada di sisi paling jauh.

Aturan umum ada di [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), urutan belajar di [Kurva Level](Kurva-Level.md), bentuk data di [Template Level](../Templates/Template-Level.md). Semua angka di halaman ini nilai awal.

## Ringkasan

| | |
|---|---|
| Bab | 2 City Hospital, level ke-10, **Ujian** |
| Pembuat | **Alek**, tahap M3 |
| Durasi | 210 detik |
| Mesin baru | `FuseBox` (alat kejadian) |
| Kekacauan baru | `Blackout`: mati lampu |
| Mesin aktif | 11 jenis: `Bed` ×5, `ExitDoor`, `PotionMachine`, `CastStation`, `XRay`, `Anesthesia`, `OpTable` ×2, `KitRack`, `Sink`, `Defib`, `FuseBox` |
| Penyakit aktif | `BrokenBone`, `Mystery`, `Swallowed`, `Appendix` |

## Tujuan belajar

Setelah level ini pemain:

1. Memperbaiki listrik tanpa meninggalkan operasi terbengkalai.
2. Memilih pekerjaan yang tidak butuh listrik saat gelap: `Checkup`, `Cast`, `Surgery`, `ScrubKit`.
3. Menggabungkan semua mesin Bab 2.

## Tutorial mesin baru

Jam level dan Sabar pasien pertama diam sampai langkah terakhir selesai. Kalau tutorial lebih dari 60 detik, jam level mulai jalan, tapi Sabar pasien pertama tetap diam.

Dilewati kalau semua pemain di ronde sudah punya minimal 1 bintang di L10. Kalau baru sebagian yang punya, tutorial tetap jalan dan teksnya hanya tampil di layar pemain yang belum punya bintang. Siapa pun boleh memenuhi syarat maju.

### Peragaan tanpa kata

Diputar berulang ±5 detik di balon di atas mesin sebelum dan selama langkahnya, dan berhenti begitu pemain memakai mesin itu. Teks hanya pendamping: tutorial harus tetap bisa diselesaikan dengan teks dimatikan.

- `FuseBox`: Lampu padam, kabel dengan ikon sama disambung, lampu menyala.

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `fuse` | Lampu padam sebelum jam level jalan. Cahaya dokter menyala, kotak sekring berkedip kuning, garis titik di lantai | Fix the fuse box! | Betulkan kotak sekringnya! | `TaskStarted` di `FuseBox` |
| 2 | `wires` | Dua kabel pertama diberi contoh garis putus-putus | Match the wire colors | Cocokkan warna kabel | `TaskCompleted` di `FuseBox` |

`FuseBox` adalah alat kejadian, bukan mesin pengobatan, jadi tetap boleh muncul di Ujian. Langkah `fuse` memakai `event = "Blackout"`, jadi ronde dibuka gelap. Pemadaman tutorial tidak memakai anggaran kejadian dan tidak terjadi kalau tutorial dilewati.

## Denah

`FuseBox` di dinding kanan, minimal 20 petak dari Bed mana pun. Sabuk `=` bergerak ke kanan, jadi dia mempercepat lari ke sekring. Sabuk tetap jalan saat gelap, jadi barang yang dititipkan ikut pergi. Lima Bed, dua di antaranya jauh di bawah.

**Lemparan andalan:** `Anesthesia1` ke `OpTable2`. Jalan kaki memutar ±28 stud (1,9 detik). Lempar ±23 stud lewat atas penghalang: 0,7 detik, dan pelempar tidak perlu jalan balik.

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
   6 |BBBB..........................FF|
   7 |......====================......|
   8 |......====================......|
   9 |......====================......|
  10 |................................|
  11 |................TTTTTTTTTTT.....|
  12 |..........OOOO................EE|
  13 |BBBB......OOOO................EE|
  14 |BBBB..............OOOO........EE|
  15 |..................OOOO........EE|
  16 |................................|
  17 |BBBB............................|
  18 |BBBB............................|
  19 |......BBBB...GGG..........SSS...|
  20 |......BBBB...GGG.....ZZ...SSS...|
     +--------------------------------+
```

Semua `T` setinggi 2,5 sampai 3 stud: menghalangi dokter, tidak menghalangi lemparan.

Legenda: `.` lantai · `B` `Bed` · `E` `ExitDoor` · `P` `PotionMachine` · `G` `CastStation` · `X` `XRay` · `A` `Anesthesia` · `O` `OpTable` · `K` `KitRack` · `S` `Sink` · `Z` `Defib` · `F` `FuseBox` · `T` sekat rendah · `=` lantai berjalan ke kanan, bisa diinjak. Pintu datang ada di dinding kiri, baris 9 sampai 10.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |
| `Bed2` | 1, 5 | 4 × 2 | -28, -10 |
| `Bed3` | 1, 13 | 4 × 2 | -28, 6 |
| `Bed4` | 1, 17 | 4 × 2 | -28, 14 |
| `Bed5` | 7, 19 | 4 × 2 | -16, 18 |
| `ExitDoor1` | 31, 12 | 2 × 4 | 30, 6 |
| `PotionMachine1` | 15, 1 | 3 × 2 | -1, -18 |
| `CastStation1` | 14, 19 | 3 × 2 | -3, 18 |
| `XRay1` | 8, 1 | 4 × 2 | -14, -18 |
| `Anesthesia1` | 21, 1 | 4 × 2 | 12, -18 |
| `OpTable1` | 11, 12 | 4 × 2 | -8, 4 |
| `OpTable2` | 19, 14 | 4 × 2 | 8, 8 |
| `KitRack1` | 30, 1 | 3 × 2 | 29, -18 |
| `Sink1` | 27, 19 | 3 × 2 | 23, 18 |
| `Defib1` | 22, 20 | 2 × 1 | 12, 19 |
| `FuseBox1` | 31, 6 | 2 × 1 | 30, -9 |

Titik (0, 0) = tengah ruangan. Sudah diperiksa skrip: tidak ada tumpang tindih, semua lantai terhubung, jalan tersempit 2 petak, dan pasangan mesin yang sering dipakai bersama berjarak minimal 3 petak (terdekat: `Bed` dan `XRay`).

## Jadwal pasien

Patokan 2 pemain. Detik dihitung sejak jam level jalan. Untuk jumlah lain server mengalikan detiknya memakai pengali Kontrak Inti §5: 1 pemain + Intern × 1,15, 3 pemain × 0,75, 4 pemain × 0,6. Pasien berhenti datang 20 detik sebelum bel (detik 190), jadi "tidak" berarti baris itu tidak sempat datang.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Appendix` | 1 | 0 | 0 | 0 | Pasien pertama. Sabarnya diam sampai listrik menyala |
| 23 | `Mystery` | 1 | 27 | 17 | 14 | Butuh `XRay`, jadi listrik harus sudah menyala |
| 46 | `BrokenBone` | 1 | 53 | 35 | 28 |  |
| 68 | `Swallowed` | 1 | 78 | 51 | 41 | Swallowed. Usahakan selesai bius sebelum detik 85 |
| 90 | `Mystery` | 1 | 104 | 68 | 54 | Butuh `XRay` tepat setelah lampu padam di detik 85 |
| 111 | `Appendix` | 1 | 128 | 83 | 67 |  |
| 132 | `BrokenBone` | 1 | 152 | 99 | 79 |  |
| 153 | `Mystery` | 1 | 177 | 115 | 92 | Datang tepat setelah lampu padam di detik 150 |
| 173 | `Swallowed` | 1 | tidak | 130 | 104 | Swallowed kedua |
| 193 (tidak datang) | `BrokenBone` | 1 | tidak | 145 | 116 | Hanya sempat datang untuk 3 dan 4 pemain |
| 212 (tidak datang) | `Appendix` | 1 | tidak | 159 | 127 |  |
| 231 (tidak datang) | `Mystery` | 1 | tidak | 173 | 139 |  |
| 250 (tidak datang) | `BrokenBone` | 1 | tidak | 188 | 150 |  |
| 268 (tidak datang) | `Mystery` | 1 | tidak | tidak | 161 |  |
| 286 (tidak datang) | `Appendix` | 1 | tidak | tidak | 172 |  |
| 303 (tidak datang) | `BrokenBone` | 1 | tidak | tidak | 182 |  |

| | 1 + Intern | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| Pasien datang | 8 | 9 | 13 | 16 |
| Sanggup sembuh menurut model | 5 | 8 | 12 | 15 |

Intern dimatikan: pengali 1,5, jadi 6 pasien datang. Kalau semua Bed penuh, pasien menunggu di pintu datang dan Sabarnya belum berjalan.

## Kekacauan

Aturan lengkap tiap kejadian ada di [Chaos](../01-Desain/Chaos.md).

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | Sabar pasien habis | mengikuti keadaan | Setelah menggerutu ±25 detik, pasien lari 10 stud per detik langsung ke Exit. Baru dihitung hilang saat melewati pintu | Tangkap dengan tangan kosong. Sabarnya diisi ke 25, sekali per pasien |
| `Conveyor` | Selalu menyala | sepanjang ronde | Lantai bergaris panah menggeser dokter, barang, dan pasien kabur ke kanan 7,5 stud per detik. Dokter yang sedang task tidak bergeser | Naik searah supaya cepat, titip barang di atasnya |
| `WakeUp` | Tidur pasien habis (50 detik setelah dibius) | mengikuti keadaan | Pasien bangun, lari ke 4 titik acak 14 stud per detik, lalu ke Exit. Langkahnya mundur ke `Anesthesia` | Siapkan meja sebelum membius. Teman menahan Tidur lewat `AirPump` (+4 detik per pompa pas) |
| `DirtyKits` | Tidak ada kit di rak dan ada pasien menunggu operasi | mengikuti keadaan | Tiap operasi mengotori satu dari 3 kit. Rak kosong, siluet garis putus-putus, `Sink` berkedip | Angkat kit kotor ke `Sink`, gosok, kit bersih kembali sendiri ke `KitRack` |
| `CardiacArrest` | Jadwal. Korban: pasien yang sudah diperiksa, berbaring, dan tidak sedang dikerjakan | detik 60, 125 | Tanda 2 detik, lalu alarm dan hitungan 24 detik. Habis = pasien pindah rumah sakit | Bawa Zapper dari `Defib`, selesaikan `Shock`. Dokter lain dalam 5,6 stud tumbang 1,3 detik |
| `Blackout` | Jadwal | detik 85, 150 | Lampu berkedip 3 detik lalu padam. `XRay`, `Anesthesia`, `PotionMachine`, `Mixer`, dan `MRI` mati. Tidur berkurang 1,6 kali lebih cepat | Selesaikan `WireMatch` di `FuseBox`. Listrik tidak menyala sendiri |

Biaya kejadian terjadwal: 12 dari jatah 12 poin untuk 2 pemain. Detiknya tidak dikalikan jumlah pemain. Pengatur kejadian boleh menundanya paling lama 15 detik, dan untuk 1 pemain boleh membuang sebagian karena jatahnya lebih kecil.

Tutorial menyalakan satu `Blackout` sendiri lewat field `event`. Yang itu tidak memakai jatah.

### Tahapan Ujian

| Detik | Tahap | Isi |
|---|---|---|
| 0 sampai 60 | Pembuka | Pemadaman tutorial sebelum jam jalan, lalu ritme normal |
| 60 sampai 85 | Jantung pertama | Henti jantung saat lampu masih menyala |
| 85 sampai 125 | Gelap pertama | Biasanya ada 1 pasien terbius saat ini. Tidurnya habis 1,6 kali lebih cepat |
| 125 sampai 150 | Jantung kedua | Kit mulai habis |
| 150 sampai 180 | Gelap kedua | Sekring dan operasi harus berjalan bersamaan |
| 180 sampai 210 | Penutup | Tanpa kejadian baru. Sapu bersih |

## Bintang

Ambang koin, nilai awal:

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | 100 | 230 | 300 | 420 |
| 2 bintang | 180 | 390 | 510 | 730 |
| 3 bintang | 230 | 520 | 680 | 970 |
| Potensi | 292 | 651 | 845 | 1210 |
| Pasien untuk 3 bintang | ±4 | ±7 | ±9 | ±12 |

Cara menghitung, sama di semua level bab ini: 1, 2, 3 bintang = 35%, 60%, 80% dari potensi, dibulatkan ke 10 terdekat. Rumus potensi ada di [Kurva Level](Kurva-Level.md#cara-menghitung-bintang). Ambang 1 pemain memakai angka terkecil antara Intern nyala dan Intern mati.

## Momen lucu yang diincar

- Empat lingkaran cahaya berkumpul di sudut yang salah.
- Pasien bangun dalam gelap dan yang kelihatan cuma matanya.
- Dokter membawa pasien ke FuseBox karena salah lihat.

## Main sendirian

- Intern tidak mengerjakan `WireMatch`. Dia berdiri di `FuseBox` dan melambai, jadi sekaligus jadi penunjuk arah.
- Saat gelap dia mengerjakan yang tidak butuh listrik: mencuci kit dan mengantar pasien.
- Dia menunggu 8 detik sebelum menolong henti jantung.

## Aset khusus

- `FuseBox` kuning dengan lampu indikator dan percikan.
- Lingkaran cahaya 12 stud di sekitar dokter.
- Mata pasien menyala di gelap.
- Setelan cahaya malam: jendela kota gelap, lampu darurat.
- Musik khusus Ujian Bab 2 dan stempel "Chapter 2 complete".

## Selesai kalau

- [ ] `DevLevelId = "L10"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir di detik 210.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang di level ini langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan, hanya dari peragaan dan panah.
- [ ] Jumlah pasien datang: 8 (1 + Intern), 9 (2 pemain), 13 (3 pemain), 16 (4 pemain). Diuji dengan ranjang yang selalu dikosongkan.
- [ ] Dengan 2 pemain, koin 230, 390, 520 memberi 1, 2, 3 bintang. Koin 229 memberi 0.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Semua mesin listrik menolak dipakai saat gelap dan menampilkan ikon petir coret.
- [ ] Task yang sedang berjalan di mesin listrik tertutup saat padam. Pasien tetap di mesin.
- [ ] Di HP dengan kecerahan sedang, jalan dan label mesin tetap terbaca saat gelap.
- [ ] `FuseBox` hanya menerima satu orang.
- [ ] Panah di sabuk tetap menyala saat gelap, supaya arahnya terbaca.
- [ ] Tidak ada henti jantung dan pemadaman yang mulai pada detik yang sama.
- [ ] Dimainkan di emulator HP: semua tombol dan label mesin terbaca, level tamat dengan minimal 1 bintang.

## Data level

Isi `src/hospital/shared/Levels/L10.luau`:

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "L10",
	chapter = 2,
	order = 10,
	name = "Night Shift",
	durationSeconds = 210,
	mapAsset = "L10",
	newMachine = { "FuseBox" },
	machines = {
		{ id = "Bed", count = 5 },
		{ id = "ExitDoor", count = 1 },
		{ id = "PotionMachine", count = 1 },
		{ id = "CastStation", count = 1 },
		{ id = "XRay", count = 1 },
		{ id = "Anesthesia", count = 1 },
		{ id = "OpTable", count = 2 },
		{ id = "KitRack", count = 1 },
		{ id = "Sink", count = 1 },
		{ id = "Defib", count = 1 },
		{ id = "FuseBox", count = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Conveyor", at = {} },
		{ id = "WakeUp", at = {} },
		{ id = "DirtyKits", at = {} },
		{ id = "CardiacArrest", at = { 60, 125 } },
		{ id = "Blackout", at = { 85, 150 } },
	},
	waves = {
		{ at = 0, illness = "Appendix", count = 1 },
		{ at = 23, illness = "Mystery", count = 1 },
		{ at = 46, illness = "BrokenBone", count = 1 },
		{ at = 68, illness = "Swallowed", count = 1 },
		{ at = 90, illness = "Mystery", count = 1 },
		{ at = 111, illness = "Appendix", count = 1 },
		{ at = 132, illness = "BrokenBone", count = 1 },
		{ at = 153, illness = "Mystery", count = 1 },
		{ at = 173, illness = "Swallowed", count = 1 },
		{ at = 193, illness = "BrokenBone", count = 1 },
		{ at = 212, illness = "Appendix", count = 1 },
		{ at = 231, illness = "Mystery", count = 1 },
		{ at = 250, illness = "BrokenBone", count = 1 },
		{ at = 268, illness = "Mystery", count = 1 },
		{ at = 286, illness = "Appendix", count = 1 },
		{ at = 303, illness = "BrokenBone", count = 1 },
	},
	starCoins = {
		[1] = { 100, 180, 230 },
		[2] = { 230, 390, 520 },
		[3] = { 300, 510, 680 },
		[4] = { 420, 730, 970 },
	},
	tutorial = {
		{ key = "fuse", target = "FuseBox", text = "Fix the fuse box!", advance = "TaskStarted", event = "Blackout" },
		{ key = "wires", target = "FuseBox", text = "Match the wire colors", advance = "TaskCompleted" },
	},
}

return level
```
