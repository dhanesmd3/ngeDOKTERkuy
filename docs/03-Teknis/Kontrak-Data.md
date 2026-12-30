# Kontrak Data

Penjelasan `src/shared/Types.luau`. Berkas kode itu yang berlaku; halaman ini menjelaskan artinya. Ubah dua-duanya dalam satu PR kecil yang disetujui berdua.

## 1. Aturan

1. ID ditulis persis seperti [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), sebagai union string. Salah ketik ditandai `--!strict` di editor.
2. ID yang sudah masuk data tersimpan tidak pernah diganti nama.
3. Waktu dalam detik, jarak dalam stud, sudut dalam derajat.
4. `Types.luau` hanya berisi tipe. Angka ada di `Tuning.luau`, remote di `Net.luau`.
5. Field opsional berakhiran `?`. Kosong selalu punya arti yang tertulis di sini.

## 2. ID

| Tipe | Isi | Sumber |
|---|---|---|
| `LevelId` | `L01` sampai `L15` | Kontrak Inti §8 |
| `MachineId` | 17 mesin | Kontrak Inti §6 |
| `TaskId` | 12 task, termasuk `AirPump` | Kontrak Inti §6 |
| `IllnessId` | 10 penyakit | Kontrak Inti §7 |
| `StepId` | `Checkup`, `Potion`, `Cast`, `XRay`, `Anesthesia`, `Surgery`, `Booster`, `MRI` | Kontrak Inti §7 |
| `EventId` | 14 kekacauan | [Chaos §2](../01-Desain/Chaos.md#2-lima-belas-kekacauan) |
| `TraitId` | 8 sifat pasien | [Pasien §7](../01-Desain/Pasien-dan-Penyakit.md#7-sifat-pasien) |
| `PotionColor` | 3 dasar, 3 campuran | [Mesin, Ramuan](../01-Desain/Mesin.md#ramuan) |
| `ItemKind` | `Potion`, `MixedPotion`, `Kit`, `DirtyKit`, `DonorHeart`, `Mop`, `Paddles` | [Glosarium §6](../00-Dasar/Glosarium.md#6-barang) |
| `PingKind` | `Help`, `ThrowToMe`, `Need`, `OnIt` | [Gameplay Inti §6](../01-Desain/Gameplay-Inti.md#6-kerja-sama-tanpa-chat) |

`DirtyKit` adalah barang, `DirtyKits` adalah kekacauan.

## 3. Pasien dan penyakit

`Patient` memisahkan **tempat** (satu nilai) dari **kondisi** (beberapa nilai). Artinya ada di [Pasien dan Penyakit §1](../01-Desain/Pasien-dan-Penyakit.md#1-dua-hal-yang-disimpan-terpisah).

| Field | Catatan |
|---|---|
| `steps`, `stepIndex` | Langkah berikutnya = `steps[stepIndex]`. Lewat dari akhir = siap pulang. Tertular menyisipkan `Potion` di `stepIndex` |
| `illness` | Hanya di server sampai `Checkup` selesai |
| `machine`, `holder` | Paling banyak satu yang terisi. `machine` saat `Placed`, `holder` saat `Held` |
| `sleep`, `arrestLeft` | Kosong = tidak sedang tidur, tidak sedang henti jantung |
| `goneReason` | Hanya terisi saat `Gone`. `RanAway` dan `Transferred` dihitung hilang |

Daftar langkah tiap penyakit tidak ada di `Types`. Letaknya di `src/hospital/shared/Illnesses.luau`, dibuat di A-05.

Hubungan yang harus selalu benar, diperiksa di Studio tiap langkah simulasi:

- `patient.holder == doctor` jika dan hanya jika `doctor.patient == patient`
- `patient.machine == machine` jika dan hanya jika `machine.patient == patient`
- Dokter memegang paling banyak satu dari `item` dan `patient`
- `machine.operator.session.machine == machine`

## 4. LevelDef

Satu berkas per level: `src/hospital/shared/Levels/<Lxx>.luau`. Bentuk dan contoh ada di [Template Level](../Templates/Template-Level.md), arti tiap field juga di sana. `Types.luau` memakai bentuk yang sama. Bedanya hanya nama: `ChaosId` di template = `EventId` di kode, dan `id` bertipe `LevelId`.

Yang perlu diketahui penulis kode:

| Field | Dipakai oleh | Catatan |
|---|---|---|
| `id`, `chapter`, `order`, `name` | `LevelLoader` | Harus sama dengan `LevelCatalog` |
| `machines` | `LevelLoader` | Jumlah jangkar di map harus sama. `cabinetStock` dan `sterileForever` disalin ke `machine.state` sebelum `setup` |
| `waves` | `Round` | Waktu datang = `Tuning.waveTime(at, crewPower)`. Lewat dari durasi − 20 detik = tidak datang |
| `chaos` | `EventDirector` | `at = {}` berarti aktif sejak awal ronde atau dipicu ulah pemain. Kejadian yang tidak disebut tidak pernah terjadi |
| `chaos[].strength` | modul kejadian | Diteruskan lewat `params.strength`, sudah berisi 1 kalau kosong. `illnesses` lewat `params.illnesses` |
| `starCoins` | `Round` | Indeks = jumlah pemain sungguhan. Intern tidak dihitung |
| `tutorial` | `Tutorial` di client, syarat maju dihitung server | Dilewati kalau **semua** pemain di ronde sudah punya bintang di level itu. Kalau baru sebagian, teks hanya tampil untuk yang belum |

Data level tidak berisi fungsi. Kalau sebuah level butuh aturan khusus, aturannya masuk modul mesin atau kejadian, dan level hanya menyalakannya.

Yang diperiksa `LevelSpec` untuk tiap level:

- `waves` berurutan, `waves[1].at` = 0
- Tiap langkah penyakit di `waves` punya mesinnya di `machines`
- `starCoins` punya 4 baris berisi 3 angka yang naik
- Jumlah biaya semua `at` ≤ `Tuning.Chaos.budgetByLevel[order]`
- `target` tutorial ada di `machines`

## 5. Isi ronde

| Tipe | Arti |
|---|---|
| `Doctor` | Pemain atau Intern. `player` kosong = Intern. Kode aturan tidak boleh membedakan keduanya selain lewat `botPolicy` |
| `Item` | Satu barang. `color` hanya untuk ramuan |
| `Machine` | Satu mesin yang terpasang. `key` unik di map, `id` jenisnya. `state` hanya ditulis modul mesin itu |
| `TaskSession` | Satu task yang terbuka. `params` dikirim ke client, `secret` tidak pernah |
| `RoundContext` | Satu-satunya pintu dari modul mesin dan kejadian ke inti |
| `RoundResult` | Isi layar hasil dan masukan `PlayerData.recordResult`. `seed` untuk mengulang ronde aneh |

`TaskSession.moduleId` biasanya sama dengan `machine.id`. Bedanya hanya saat barang dipakai ke pasien di tempat lain: alat kejut dari `Defib` pada pasien di `Bed` punya `moduleId = "Defib"` dan `machine` = ranjang itu.

## 6. Bentuk modul

| Tipe | Berkas |
|---|---|
| `MachineModule` | `src/hospital/server/Machines/<Id>.luau` |
| `EventModule` | `src/hospital/server/Events/<Id>.luau` |
| `TaskClient`, `TaskApi` | `src/hospital/client/Tasks/<TaskId>.luau` |
| `EventClient` | `src/hospital/client/Events/<Id>.luau` |

Contoh lengkap dan arti tiap fungsi ada di [Template Mesin](../Templates/Template-Mesin.md).

| `kind` kejadian | Kapan jalan |
|---|---|
| `Scheduled` | Dipilih `EventDirector`: peringatan → `start` → `step` sampai bernilai benar → `stop` |
| `Consequence` | `start` di awal ronde. `step` mencari pemicunya sendiri |
| `Environment` | `start` di awal ronde, aktif terus |

## 7. Antar place dan tersimpan

- `TeleportData`: bentuknya di [Kontrak Inti §11](../00-Dasar/Kontrak-Inti.md#11-data-yang-berpindah-lobby--hospital). Dibuat dan diperiksa hanya lewat `TeleportContract.luau`. Bentuk berubah = naikkan `version`; server lama menolak dan memakai `L01`.
- `PlayerProfile` dan `LevelProgress`: arti tiap field dan cara migrasi di [Data Pemain](Data-Pemain.md).

## 8. LevelCatalog

`src/shared/LevelCatalog.luau` memuat yang dibutuhkan papan level di Lobby. Lobby tidak pernah memuat `LevelDef`.

| | |
|---|---|
| `levels` | 15 baris: `id`, `order`, `chapter`, `name`, `isExam` |
| `chapters` | `starsRequired`: 0, 8, 18 |
| `releasedThrough` | Urutan level tertinggi yang boleh dimainkan. Sekarang 3 (M1) |
| `isUnlocked(stars, levelId)` | Aturan [Skor §6](../01-Desain/Skor-dan-Progresi.md#6-buka-level) |
| `canPlay(stars, levelId)` | Sudah rilis **dan** terbuka. Ini yang dipanggil Lobby dan Hospital |
