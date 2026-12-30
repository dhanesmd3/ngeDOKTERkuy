# Lxx Nama Level

> Salin berkas ini ke `docs/02-Level/Lxx-Nama-Level.md`. Judul bagian harus sama persis. Hapus semua kalimat petunjuk yang dikutip seperti ini.

Satu atau dua kalimat: suasana, hal baru, dan masalahnya.

## Ringkasan

| | |
|---|---|
| Bab | nomor dan nama, level ke berapa |
| Pembuat | nama, tahap |
| Durasi | 180 / 210 / 240 detik |
| Mesin baru | ID mesin |
| Kekacauan baru | ID kejadian |
| Mesin aktif | jumlah jenis dan daftarnya |
| Penyakit aktif | ID penyakit |

## Tujuan belajar

> Dua sampai empat hal yang bisa dilakukan pemain setelah level ini, bukan yang dilihatnya.

1. …

## Tutorial mesin baru

> Aturan umum di [Kurva Level](../02-Level/Kurva-Level.md#aturan-tutorial). Teks Inggris maksimal 6 kata. Ujian tanpa mesin baru menulis `tutorial = {}` dan satu spanduk pembuka.

### Peragaan tanpa kata

> Satu baris per mesin baru: apa yang terlihat dalam ±5 detik berulang, tanpa tulisan.

- `IdMesin`: …

### Langkah

| # | `key` | Yang ditampilkan | Teks Inggris | Indonesia | Maju kalau |
|---|---|---|---|---|---|
| 1 | `nama` | panah, sorotan | Short English text | Terjemahan | `EventMaju` di `MesinTarget` |

## Denah

> Satu paragraf alasan: di mana macetnya. Lalu satu **lemparan andalan** yang menghemat jalan memutar: dari mana ke mana, jarak jalan, jarak lempar.

```text
               1         2         3  
      12345678901234567890123456789012
     +--------------------------------+
   1 |................................|
   2 |................................|
   3 |................................|
   4 |................................|
   5 |................................|
   6 |................................|
   7 |................................|
   8 |................................|
   9 |................................|
  10 |................................|
  11 |................................|
  12 |................................|
  13 |................................|
  14 |................................|
  15 |................................|
  16 |................................|
  17 |................................|
  18 |................................|
  19 |................................|
  20 |................................|
     +--------------------------------+
```

Huruf dan ukuran baku (petak, 1 petak = 2 stud):

| Huruf | Mesin | Ukuran | Huruf | Mesin | Ukuran |
|---|---|---|---|---|---|
| `B` | `Bed` | 4 × 2 | `K` | `KitRack` | 3 × 2 |
| `C` | `PotionCabinet` | 5 × 2 | `S` | `Sink` | 3 × 2 |
| `E` | `ExitDoor` | 2 × 4 | `Z` | `Defib` | 2 × 1 |
| `P` | `PotionMachine` | 3 × 2 | `F` | `FuseBox` | 2 × 1 |
| `W` | `MopStation` | 2 × 1 | `H` | `OrganFridge` | 2 × 2 |
| `G` | `CastStation` | 3 × 2 | `Y` | `BoosterBlaster` | 2 × 2 |
| `X` | `XRay` | 4 × 2 | `V` | `Mixer` | 3 × 2 |
| `A` | `Anesthesia` | 4 × 2 | `R` | `MRI` | 5 × 3 |
| `O` | `OpTable` | 4 × 2 |  | |  |

`.` lantai, `T` penghalang rendah yang bisa dilempari lewat atasnya, `t` jalur troli, `=` lantai berjalan, `u` zona ambulans.

| Jangkar | Petak (kolom, baris) | Ukuran petak | Titik tengah X, Z (stud) |
|---|---|---|---|
| `Bed1` | 1, 1 | 4 × 2 | -28, -18 |

> Titik tengah: X = (kolom − 1 + lebar ÷ 2) × 2 − 32, Z = (baris − 1 + tinggi ÷ 2) × 2 − 20.

## Jadwal pasien

> Patokan 2 pemain. Lanjutkan daftar sampai (durasi − 20) ÷ 0,6 detik, supaya 4 pemain tidak kehabisan pasien. Kolom lain = detik × pengali, atau "tidak" kalau lewat 20 detik sebelum bel.

| Detik ke- | Penyakit | Jumlah | 1 + Intern | 3 pemain | 4 pemain | Catatan |
|---|---|---|---|---|---|---|
| 0 | `Tummy` | 1 | 0 | 0 | 0 | Pasien tutorial |

## Kekacauan

| ID | Pemicu | Jadwal di level ini | Yang terjadi | Cara melawan |
|---|---|---|---|---|
| `RunawayPatient` | | | | |

> Level Ujian menambah tabel `### Tahapan Ujian`: detik, tahap, isi.

## Bintang

| | 1 pemain | 2 pemain | 3 pemain | 4 pemain |
|---|---|---|---|---|
| 1 bintang | | | | |
| 2 bintang | | | | |
| 3 bintang | | | | |
| Potensi | | | | |
| Pasien untuk 3 bintang | | | | |

> Hitung dengan cara di [Kurva Level](../02-Level/Kurva-Level.md#cara-menghitung-bintang).

## Momen lucu yang diincar

- …

## Main sendirian

> Apa yang dikerjakan Intern. Batasnya ada di [Bot Intern](../01-Desain/Bot-Intern.md).

- …

## Aset khusus

- …

## Selesai kalau

> Tiap baris harus bisa dicoba di Studio dan dijawab ya atau tidak.

- [ ] `DevLevelId = "Lxx"` di Studio membuka level ini tanpa galat di Output, dan ronde berakhir tepat waktu.
- [ ] Sabar pasien pertama tidak bergerak selama tutorial. Akun yang sudah punya bintang langsung main tanpa tutorial.
- [ ] Tutorial bisa diselesaikan dengan teks dimatikan.
- [ ] Jumlah pasien datang untuk 1, 2, 3, dan 4 pemain sesuai tabel.
- [ ] Koin tepat di ambang memberi bintang, koin kurang 1 tidak.
- [ ] Lemparan andalan lebih cepat daripada berjalan, diukur dengan jam.
- [ ] Jangkar di map cocok dengan jumlah di `machines`, dan dokter yang menggendong pasien bisa lewat di semua jalan.
- [ ] Dimainkan di emulator HP dan tamat dengan minimal 1 bintang.

## Data level

> Isi `src/hospital/shared/Levels/Lxx.luau`. Bentuknya sama persis di semua level.

```luau
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local level: Types.LevelDef = {
	id = "Lxx",
	chapter = 1,
	order = 1,
	name = "Level Name",
	durationSeconds = 180,
	mapAsset = "Lxx",
	newMachine = { "Bed" },
	machines = {
		{ id = "Bed", count = 4 },
		{ id = "PotionCabinet", count = 1, cabinetStock = 1 },
	},
	chaos = {
		{ id = "RunawayPatient", at = {} },
		{ id = "Ambulance", at = { 45, 110 }, illnesses = { "Tummy", "Tummy", "BrokenBone", "Flu" } },
	},
	waves = {
		{ at = 0, illness = "Tummy", count = 1, potion = "Blue" },
		{ at = 20, illness = "Tummy", count = 1 },
	},
	starCoins = {
		[1] = { 0, 0, 0 },
		[2] = { 0, 0, 0 },
		[3] = { 0, 0, 0 },
		[4] = { 0, 0, 0 },
	},
	tutorial = {
		{ key = "walk", target = "Bed", text = "Walk to the patient", advance = "NearTarget" },
	},
}

return level
```

### Bentuk lengkap `LevelDef`

Usulan untuk `src/shared/Types.luau`. Kelima belas dokumen level sudah memakai bentuk ini.

```luau
export type MachineId =
	"Bed"
	| "PotionCabinet"
	| "ExitDoor"
	| "PotionMachine"
	| "MopStation"
	| "CastStation"
	| "XRay"
	| "Anesthesia"
	| "OpTable"
	| "KitRack"
	| "Sink"
	| "Defib"
	| "FuseBox"
	| "OrganFridge"
	| "BoosterBlaster"
	| "Mixer"
	| "MRI"

export type IllnessId =
	"Tummy"
	| "Flu"
	| "BrokenBone"
	| "Mystery"
	| "Swallowed"
	| "Appendix"
	| "HeartSwap"
	| "Sleepwalk"
	| "Combo"
	| "Magnetitis"

export type ChaosId =
	"RunawayPatient"
	| "Sneeze"
	| "RunawayTrolley"
	| "Ambulance"
	| "Conveyor"
	| "WakeUp"
	| "DirtyKits"
	| "CardiacArrest"
	| "Blackout"
	| "ShipTilt"
	| "Sleepwalk"
	| "Storm"
	| "MagnetPull"
	| "BigOutbreak"

export type PotionColor = "Blue" | "Yellow" | "Pink" | "Green" | "Purple" | "Orange"

export type TutorialEvent =
	"NearTarget"
	| "TaskCompleted"
	| "ItemTaken"
	| "PotionGiven"
	| "PatientTaken"
	| "PatientDischarged"
	| "TaskStarted"
	| "PuddleCleaned"
	| "ItemPlaced"
	| "PatientPlaced"
	| "PatientRevived"
	| "BoosterHit"

export type LevelMachine = {
	id: MachineId,
	count: number,
	cabinetStock: number?,
	sterileForever: boolean?,
}

export type LevelChaos = {
	id: ChaosId,
	at: { number },
	illnesses: { IllnessId }?,
	strength: number?,
}

export type Wave = {
	at: number,
	illness: IllnessId,
	count: number,
	startAt: MachineId?,
	potion: PotionColor?,
	xrayResult: ("Cast" | "Potion")?,
}

export type TutorialStep = {
	key: string,
	target: MachineId,
	text: string,
	advance: TutorialEvent,
	event: ChaosId?,
}

export type LevelDef = {
	id: string,
	chapter: number,
	order: number,
	name: string,
	durationSeconds: number,
	mapAsset: string,
	newMachine: { MachineId },
	machines: { LevelMachine },
	chaos: { LevelChaos },
	waves: { Wave },
	starCoins: { [number]: { number } },
	tutorial: { TutorialStep },
}
```

| Field | Arti |
|---|---|
| `newMachine` | Selalu daftar. `{}` untuk Ujian tanpa mesin baru. Tiap ID di sini memutar peragaan ±5 detik miliknya; peragaan melekat ke ID mesin, bukan ke level |
| `machines[].count` | Harus sama dengan jumlah jangkar `<Id>1`, `<Id>2`, … di map |
| `cabinetStock` | Hanya `PotionCabinet`. Kosong = tanpa batas (L01). Isi = botol paling banyak per warna, lemari mulai kosong |
| `sterileForever` | Hanya `OpTable`, hanya L07 |
| `chaos[].at` | Detik jam level, tidak dikalikan jumlah pemain. `{}` = dipicu keadaan atau selalu aktif |
| `chaos[].illnesses` | Pasien yang dibawa kejadian itu, dipakai tiap kali kejadian berjalan |
| `chaos[].strength` | Pengali untuk angka di `Tuning.luau`. Kosong = 1 |
| `waves[].at` | Detik untuk 2 pemain. Server mengalikan 1,5 ÷ (0,5 + 0,5 × jumlah pemain), Intern dihitung 0,6 |
| `waves[1]` | Selalu pasien tutorial |
| `startAt` | Hanya saat tutorial jalan: langkah sebelum mesin itu sudah beres. Pasien muncul di mesin itu, atau di Bed kalau mesinnya bukan tempat berbaring |
| `potion`, `xrayResult` | Kosong = diacak server. Di layar, ramuan selalu tampil sebagai warna + bentuk botol + ikon |
| `starCoins[n]` | Ambang 1, 2, 3 bintang untuk n pemain |
| `tutorial[].event` | Kejadian yang dinyalakan saat langkah itu mulai, di luar jadwal dan jatah |

Kehadiran `RunawayPatient` di `chaos` = pasien marah lari. Tanpa itu dia berjalan pulang. Peluang sifat pasien diambil dari `chapter`, jadi tidak ditulis di level. Angka fisik (kecepatan troli, radius magnet, lama bius) tetap di `Tuning.luau`.

| `advance` | Terpenuhi saat |
|---|---|
| `NearTarget` | dokter dalam 8 stud dari target |
| `TaskCompleted` | task di target selesai menurut server |
| `ItemTaken` | barang diambil dari target |
| `PotionGiven` | ramuan yang benar sampai ke pasien pertama |
| `PatientTaken` | pasien pertama digendong |
| `PatientDischarged` | pasien pertama lewat `ExitDoor` |
| `TaskStarted` | task di target terbuka |
| `PuddleCleaned` | satu genangan dipel |
| `ItemPlaced` | barang diterima target |
| `PatientPlaced` | pasien pertama ditaruh di target |
| `PatientRevived` | `Shock` berhasil |
| `BoosterHit` | balon mengenai pasien jalan tidur |

Isi map `assets/maps/Lxx.rbxm`: folder `Anchors` (satu Part tak terlihat per mesin, nama `Bed1`, `Bed2`, …), folder `Zones` untuk jalur troli, lantai berjalan, atau zona ambulans, dan `Arrival` untuk pintu datang.
