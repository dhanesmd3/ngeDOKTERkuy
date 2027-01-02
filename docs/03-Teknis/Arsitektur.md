# Arsitektur

Satu experience, dua place. Lobby dan Hospital berbagi `src/shared`, `src/sharedServer`, dan `src/sharedClient`, tapi tidak pernah saling memanggil.

```mermaid
flowchart LR
  subgraph L[Place Lobby]
    LS[lobby/server] --- LC[lobby/client]
  end
  subgraph H[Place Hospital]
    HS[hospital/server] --- HC[hospital/client]
  end
  LS -- TeleportData --> HS
  HS -- pulang --> LS
  LS --> PD[(PlayerData<br>DataStore)]
  HS --> PD
```

## 1. Letak kode di Studio

| Folder | Di dalam game | Alasan |
|---|---|---|
| `src/shared` | `ReplicatedStorage.Shared` | Dibaca server dan client |
| `src/lobby/shared` | `ReplicatedStorage.Lobby` | Aturan Lobby yang dihitung di dua sisi |
| `src/sharedServer` | `ServerScriptService.SharedServer` | Tidak pernah sampai ke client |
| `src/sharedClient` | `ReplicatedStorage.SharedClient` | Satu alamat tetap. Kalau di `StarterPlayerScripts`, isinya disalin ke tiap pemain dan alamat `require`-nya berubah. Isinya UI, baju, dan rumus lemparan; tidak ada rahasia |
| `src/hospital/shared` | `ReplicatedStorage.Hospital` | Data level dan aturan yang dihitung di dua sisi |
| `src/<place>/server` | `ServerScriptService.Server` | `init.server.luau` = titik masuk, sisanya anak modulnya |
| `src/<place>/client` | `StarterPlayerScripts.Client` | `init.client.luau` = titik masuk |
| `assets/maps` | `ServerStorage.Maps` (Hospital) | Hanya map level yang dipakai yang disalin ke Workspace |
| `tests` | `ServerScriptService.Tests` | Jalan saat Play di Studio saja |

`DevFloor` di `hospital.project.json` adalah lantai sementara supaya Play tidak membuat pemain jatuh. Hapus saat map asli sudah dimuat (A-06). Lobby memuat `assets/maps/Lobby.rbxm` sebagai `Workspace.Lobby`.

### Rojo: apa yang milik git, apa yang milik Studio

| Isi | Sumber kebenaran | Cara sampai ke Studio |
|---|---|---|
| Kode dan data level | git | `rojo serve` langsung |
| Map greybox (Part, titik, atribut) | `assets/maps/Lxx.rbxm`, satu berkas satu pemilik | `rojo build`, lalu buka |
| Mesh | Aset Roblox, ID-nya di `Assets.luau` | Dibuat kode saat server menyala, lihat [Pipeline Blender §9](../04-Seni/Pipeline-Blender.md#9-memakai-mesh-di-game) |

`rojo serve` tidak bisa mengisi MeshPart dan Terrain. Karena itu `Workspace` dan `Maps` memakai `$ignoreUnknownInstances`: benda yang sedang kamu susun di Studio tidak dihapus saat tersambung. Yang belum disimpan ke `.rbxm` tetap hilang saat place dibangun ulang. Sumber: [Partially managed Rojo](https://create.roblox.com/docs/projects/rojo/partially-managed).

## 2. Hidup satu level

```mermaid
stateDiagram-v2
  [*] --> Boot
  Boot --> Waiting: remote dan modul siap
  Waiting --> Loading: level diputuskan
  Loading --> Intro: map, mesin, dan dokter terpasang
  Intro --> Playing: hitungan 3, 2, 1
  Playing --> Results: waktu habis
  Results --> Loading: Next atau Replay
  Results --> Leaving: Lobby, atau 30 detik tanpa pilihan
  Playing --> Closed: semua pemain keluar
  Leaving --> Closed
  Closed --> [*]
```

| Tahap | Yang terjadi | Pemilik |
|---|---|---|
| `Boot` | `Net.start`, muat semua modul mesin, kejadian, level. Modul rusak = galat saat itu juga, bukan di tengah ronde | `init.server` |
| `Waiting` | Tunggu pesta, periksa hak pemimpin ([Jaringan §8](Jaringan.md#8-teleport)) | `Session` |
| `Loading` | Salin map, pasang mesin, jalankan `setup` tiap mesin, siapkan `Random.new(seed)` | `LevelLoader` |
| `Intro` | Pemain bisa jalan, pasien belum datang | `Round` |
| `Playing` | Satu putaran simulasi, 20 kali per detik | `Round` |
| `Results` | Hitung bintang, `PlayerData.recordResult`, kirim `RoundEnded` | `Round` |

Urutan dalam satu langkah `Playing` selalu sama: input yang antre → gerak dan busur → pasien (henti jantung → Tidur → Sabar → bersin → gerak) → kejadian → Intern → jam. Urutan tetap berarti satu pasien tidak bisa memicu dua akhir.

Semua yang dibuat selama ronde masuk satu folder dan satu daftar pembersih. `Loading` berikutnya mulai dari kosong.

## 3. Modul Hospital

Pemilik: Alek, kecuali `Machines`, `Tasks`, `Events`, `Levels` yang ikut pemegang level.

### Server (`src/hospital/server/`)

| Modul | Tanggung jawab | Boleh memanggil |
|---|---|---|
| `init.server` | Menyalakan semuanya, memuat folder modul | semua |
| `Session` | Pesta, pemimpin, level terpilih, pulang ke Lobby | `PlayerData`, `TeleportContract`, `Round` |
| `Round` | Tahap, jam, putaran simulasi, koin ronde, bintang, `RoundContext` | semua di bawah |
| `LevelLoader` | Map, titik, daftar mesin | `Levels`, `Assets` |
| `Doctors` | Daftar dokter, posisi sah, tumbang, tos, ping | `Net` |
| `Carry` | Pegang, taruh, barang, stok | `Doctors`, `Machines` |
| `Throw` | Busur, tangkapan, pendaratan | `Carry`, `Aim` |
| `Patients` | Datang, langkah, Sabar, Tidur, kabur, pulang | `Carry`, `Paths` |
| `TaskSessions` | Sesi task, pemeriksaan umum, buka dan tutup | `Doctors`, `Patients` |
| `EventDirector` | Panas, anggaran, jadwal kejadian | modul `Events` |
| `Paths` | Grid rute, titik lantai kosong | tidak ada |
| `Bot` | Intern: pilih kerjaan, jalankan | pintu masuk yang sama dengan pemain |
| `Machines/<Id>` | Aturan satu mesin | hanya `RoundContext` |
| `Events/<Id>` | Aturan satu kekacauan | hanya `RoundContext` |

### Dipakai dua sisi (`src/hospital/shared/`)

| Modul | Isi |
|---|---|
| `Levels/<Lxx>` | Data level, bentuknya `LevelDef` |
| `Aim` | Target tombol Aksi dan bantuan bidik |
| `Flight` | Rumus busur dan ruas jalan |

### Client (`src/hospital/client/`)

| Modul | Tanggung jawab |
|---|---|
| `init.client` | Menyalakan semuanya |
| `Controls` | Keyboard, sentuh, gamepad → niat yang sama |
| `Camera` | Kamera atas, ikut pemain di HP |
| `Movement` | Jalan, dash, tumbang, dorongan |
| `WorldView` | Menggambar busur, ruas jalan, pasien, barang dari atribut |
| `Hud` | Kartu pasien, jam, bilah bintang, ping |
| `TaskWindow` | Jendela task, membuka modul `Tasks/<TaskId>` |
| `Alerts` | Peringatan kejadian dan antreannya |
| `Tutorial` | Petunjuk dari data level |
| `Results` | Layar hasil |
| `Tasks/<TaskId>` | Satu permainan kecil |
| `Events/<Id>` | Tampilan satu kekacauan, kalau perlu |

## 4. Modul Lobby

Pemilik: Dhanes.

| Sisi | Modul | Tanggung jawab |
|---|---|---|
| Server | `PartyRules` | Aturan satu pad sebagai fungsi murni: pemimpin, level, hitung mundur, siapa yang ditolak |
| Server | `Pads` | Siapa berdiri di pad mana, permintaan dari panel, dan kiriman ke client |
| Server | `Departure` | Teleport, ulangan, kegagalan |
| Server | `Welcome` | Pemain yang pulang dari Hospital: muncul dekat pad dan "Party up again" |
| Server | `Wardrobe` | Baju dan topi: memeriksa pilihan, memasang, menyimpan ke `equipped` |
| Server | `Practice` | Pojok lempar: siapa memegang boneka apa, lemparan, tangkapan |
| Dua sisi | `PracticeField` (`src/lobby/shared`) | Batas pojok lempar, ranjang berjalan, dan daftar sasaran |
| Server | `Shop` (M4) | Belanja Coins |
| Client | `PadPanel`, `LevelBoard`, `WardrobeView`, `ShopView` (M4) | Tampilan |
| Client | `BoardRules` | Keadaan tiap level di papan dan alasan terkuncinya, sebagai fungsi murni |
| Client | `WallBoard` | Papan besar di belakang pad |
| Client | `WaitScreen`, `PlayButtons` | Layar tunggu saat berangkat; tombol "Play solo" dan "Party up again" |
| Client | `PadSigns` | Papan kecil di tiap pad dan mahkota pemimpin, dari atribut |
| Client | `Practice` | Pojok lempar: tombol, garis lemparan, sorotan, papan petunjuk |
| Client | `Scenery` | Suasana halaman: tulisan papan nama, baling-baling, lampu ambulans, ranjang trampolin. Dibaca dari atribut Part di `Lobby.rbxm` |

Modul di `src/sharedClient` ini dipakai Lobby dan Hospital. Jangan disalin:

| Modul | Tanggung jawab |
|---|---|
| `ThrowRules` | Memilih sasaran dan menghitung lemparan, sebagai fungsi murni. Hospital memakainya untuk `Aim` dan `Flight` (A-03) |
| `Tumble` | Jalan benda yang dilempar sampai diam: terbang, memantul, terguling. Fungsi murni, dipakai server dan client |
| `ThrowPoses`, `DoctorMotion` | Pose membawa, melempar, dan menangkap, lalu memasangnya ke badan di atas animasi jalan. Client saja |
| `ThrowAim` | Tombol lempar di layar pemain sendiri: ayunan, garis lemparan, lingkaran sasaran. Client saja |
| `ThrownView` | Benda di tangan, di udara, dan saat memantul, dengan jejak, debu, dan bayangan. Client saja |
| `Pops` | Tulisan dan kertas warna yang melompat sebentar di dalam dunia. Client saja |
| `Outfits` | Daftar baju dan topi, dan memasangnya ke karakter dengan `Outfits.wear(character, suit, hat)` |

**Klinik uji.** `src/clinic` dan `clinic.project.json` adalah place kecil untuk mencoba set ruangan klinik (D-25) dengan alur L01. Ini bukan Hospital: tidak menyimpan apa pun, tanpa Intern, dan pemeriksaannya cuma menunggu sebentar. Hospital yang sebenarnya tetap di `src/hospital`. Modelnya belum diunggah, jadi bentuknya disusun di Studio dari `build/klinik-pratinjau`, yang ditulis `tools/blender/clinic/preview.py`.

`src/sharedServer`: `PlayerData` ([Data Pemain](Data-Pemain.md)), `Purchases` (M4), `Analytics` ([Analytics](Analytics.md)).

## 5. Arah ketergantungan

```mermaid
flowchart TD
  M[Machines / Events] --> C[RoundContext]
  I[Inti Hospital] --> C
  I --> SS[sharedServer]
  I --> HSh[hospital/shared]
  LV[lobby/server] --> SS
  M --> S[shared]
  HSh --> S
  SS --> S
  T[client Tasks / Events] --> UI[sharedClient/UI]
  UI --> S
```

1. Panah hanya ke satu arah. `shared` tidak memanggil siapa pun selain sesama `shared`.
2. Mesin dan kejadian **tidak pernah** `require` modul inti atau modul mesin lain. Semua lewat `ctx`. Butuh hal baru dari inti? Tambah fungsi di `RoundContext` lewat permintaan ke Alek dan PR `src/shared`.
3. Inti tidak pernah menyebut ID mesin, kejadian, atau level tertentu. Perilaku khusus dijawab oleh modul lewat field seperti `powered`, `holdsPatient`, `botPolicy`.
4. Client tidak menghitung koin, Sabar, atau bintang. Dia membaca atribut.
5. Dua modul yang saling membutuhkan = salah satunya kebesaran. Pindahkan bagian bersamanya ke bawah.

## 6. Mesin, task, dan kejadian adalah modul

`src/shared/ModuleFolder.luau` memuat **semua** ModuleScript di sebuah folder dan mencatatnya menurut `id`. Tidak ada daftar yang harus diubah.

```luau
local machines = ModuleFolder.load(script.Machines)
local events = ModuleFolder.load(script.Events)
```

Aturannya: nama berkas = `id`. Kalau berbeda, server berhenti saat menyala dengan pesan yang menyebut berkasnya. Bentuk tiap modul ada di `Types.luau` (`MachineModule`, `TaskClient`, `EventModule`, `EventClient`) dan contohnya di [Template Mesin](../Templates/Template-Mesin.md).

Yang dikerjakan inti, supaya tidak ditulis ulang di tiap mesin: jarak, tangan kosong, satu operator, listrik, langkah pasien cocok, waktu minimum, menutup task saat operator pergi, dan Sabar yang berhenti saat dikerjakan.

### Menambah mesin

1. ID sudah ada di Kontrak Inti §6 dan `Types.luau`.
2. `src/hospital/server/Machines/<Id>.luau`
3. `src/hospital/client/Tasks/<TaskId>.luau` kalau ada task
4. Angka di `Tuning.luau` (PR kecil tersendiri)
5. Tempatkan di map dan data level

Berkas inti yang berubah: tidak ada.

### Menambah kekacauan

1. `src/hospital/server/Events/<Id>.luau`
2. `src/hospital/client/Events/<Id>.luau` kalau butuh tampilan khusus
3. Sebut di data level

`EventDirector` hanya menjadwalkan yang `kind = "Scheduled"`. `Consequence` dan `Environment` hidup sepanjang ronde kalau disebut level; `step` mereka yang mencari pemicunya.

### Menambah level

1. `src/hospital/shared/Levels/<Lxx>.luau`, bentuknya di [Kontrak Data §4](Kontrak-Data.md#4-leveldef)
2. `assets/maps/<Lxx>.rbxm`
3. Coba lewat `DevLevelId`
4. Siap dirilis: naikkan `LevelCatalog.releasedThrough` (PR kecil tersendiri)

## 7. Bentuk map

Satu `Model` bernama ID level, pusat lantai di 0, 0, 0. Isinya:

| Nama | Isi |
|---|---|
| `Anchors` | Satu Part tak terlihat per mesin, bernama ID + nomor: `Bed1`, `Bed2`. ID mesin dan mesh dibaca dari nama itu. Pivot di lantai |
| `Zones` | Part untuk jalur troli, lantai berjalan, zona ambulans |
| `Arrival` | Satu Part di pintu datang, sisi depannya menghadap ke dalam ruangan. Dokter muncul berjajar 4 stud di depannya |
| `Decor` | Part tempat hiasan, atribut `MeshName` |
| `Walls`, `Floor` | Part untuk tabrakan |

`LevelLoader` menolak map tanpa `Arrival` atau yang jumlah jangkarnya tidak sama dengan `machines` di data level, dan menyebut apa yang kurang.

## 8. Menjalankan sendirian di Studio

1. `rojo build hospital.project.json -o build/hospital.rbxl`, buka berkasnya.
2. `rojo serve hospital.project.json`, Connect.
3. Klik Workspace → Attributes → tambah `DevLevelId`, jenis **string**, isi `L03`.
4. Play.

Tanpa atribut, level yang dimuat `L01`. ID yang salah ketik memberi peringatan dan memakai `L01`. Atribut ini hanya dibaca di Studio, jadi tidak bisa dipakai di game asli untuk melompati kunci bintang. Di Studio pesta selalu berisi semua pemain di server itu, dan `botEnabled` dianggap benar.

Kerangka sekarang baru mencetak pesan siap dan memuat folder modul. Memuat level dikerjakan di A-05 dan A-06.

## 9. ID place dan produk

`Assets.places[game.GameId]` menyimpan ID place Lobby dan Hospital untuk game utama dan tiap experience uji. Kode yang sama jalan di ketiganya tanpa diubah. ID produk Robux memakai pola yang sama di M4.
