# Kontrak Inti

> **Dokumen paling tinggi di proyek ini.** Kalau dokumen lain bertentangan dengan halaman ini, halaman ini yang benar. Mengubahnya butuh persetujuan Dhanes **dan** Alek, lalu dicatat sebagai ADR di `docs/07-Keputusan/`.

## 1. Identitas

| | |
|---|---|
| Nama kerja | **ngeDOKTERkuy** |
| Judul di Roblox | **ngeDOKTERkuy! [Co-op Hospital Chaos]** |
| Genre | Co-op chaos berbasis level, kamera dari atas |
| Pemain | 1 sampai 4. Solo ditemani bot |
| Perangkat | HP, PC, dan gamepad. HP adalah patokan pertama |
| Sesi | 1 level = 3 sampai 4 menit |
| Tim | **Dhanes** (GitHub `dhanesmd3`) dan **Alek** (GitHub `angseleong`) |
| Alat | Claude Code, Blender, Obsidian, Roblox Studio, Rojo |
| Bahasa dokumen | Indonesia |
| Bahasa kode, nama file kode, commit | Inggris |
| Bahasa di dalam game | Inggris sebagai sumber, diterjemahkan ke Indonesia lewat LocalizationTable |

**Kalimat inti:** dokter-dokter dadakan berebut waktu menyembuhkan pasien ngeyel, sambil saling lempar ramuan, alat, dan kadang pasiennya.

**Hubungan dengan General Practice:** kita belajar dari genrenya (diagnosis, mesin, resep, wabah, nilai per shift). Kita **tidak** menyalin nama, karakter, gambar, denah level, teks, atau suaranya.

## 2. Pilar desain

1. **Semua bisa dilempar.** Ramuan, alat, dan pasien. Lemparan selalu dibantu bidik supaya enak di HP.
2. **Satu level, satu mesin baru.** Diajarkan dengan pasien pertama yang aman, baru kemudian dibuat kacau.
3. **Pasien itu masalah yang bisa jalan.** Mereka tidak sabar, bersin, bangun, dan kabur.
4. **Dunia tidak pernah berhenti.** Task di mesin pendek (2 sampai 10 detik) dan ruangan tetap kelihatan.
5. **Gagal itu lucu.** Tidak ada adegan sedih. Pasien yang gagal "pindah rumah sakit".
6. **Selalu ada kerjaan untuk semua orang**, dan ada task yang lebih enak dikerjakan berdua.

## 3. Alur satu pasien

`Datang → Taruh di ranjang → Periksa → Langkah pengobatan (1 sampai 4) → Antar pulang → Koin`

- Penyakit **tidak diketahui** sampai pasien diperiksa. Kartu pasien menampilkan "?".
- Tiap pasien punya **Sabar**. Habis = pasien pergi (dihitung hilang). Mulai L02 dia **kabur** ke pintu dan masih bisa ditangkap satu kali; dihitung hilang saat melewati pintu.
- Pasien yang dibius punya **Tidur**. Habis = pasien bangun dan **kabur**. Tangkap sebelum sampai pintu.
- Pasien selesai diantar ke **Pintu Pulang**.

## 4. Kontrol

| Aksi | PC | HP | Gamepad |
|---|---|---|---|
| Jalan | WASD | Stik kiri | Stik kiri |
| Aksi (ambil, taruh, pakai mesin) | E | Tombol besar "Act" | A |
| Lempar | F | Tombol "Throw" | X |
| Lari (dash) | Shift | Tombol "Dash" | B |
| Tos | Q | Tombol "High five" | Y |
| Tutup task | X / jalan menjauh | Tombol X | B |
| Ping dan emote | Tahan Q | Tahan "High five" | Tahan Y |

Esc tidak dipakai karena selalu membuka menu Roblox.

Kamera: `Scriptable`, sudut ±58°, FOV 32 sampai 40. PC menampilkan seluruh ruangan. HP mengikuti pemain. Tidak ada lompat.

## 5. Ukuran dan angka awal

1 satuan prototipe web ≈ 3,3 stud. Semua angka tuning tinggal di `src/shared/Tuning.luau`, tidak boleh ditulis langsung di logika.

| Hal | Nilai awal |
|---|---|
| Ukuran ruangan | 64 × 40 stud |
| Kecepatan jalan / bawa pasien / dash | 18 / 15 / 33 stud per detik (dash 0,16 detik) |
| Jarak lempar maksimum | 28 stud, bantuan bidik ±24° |
| Sabar pasien | 125 detik, berhenti berkurang saat sedang dikerjakan |
| Tidur setelah dibius | 50 detik |
| Batas waktu henti jantung | 24 detik |
| Durasi level | 180 detik (Bab 1), 210 (Bab 2), 240 (Bab 3) |
| Kit operasi per ruangan | 3 |
| Pengali jumlah pasien | jarak datang ÷ (0,5 + 0,5 × jumlah pemain); bot dihitung 0,6 |

Angka ini berasal dari prototipe web dan simulasi, **belum** dari pemain sungguhan.

## 6. Mesin (ID tetap)

| ID | Nama di game | Fungsi | Task | Level muncul |
|---|---|---|---|---|
| `Bed` | Bed | Tempat pasien datang dan diperiksa | `Checkup`: tempel stetoskop ke 3 titik, pilih penyakit | L01 |
| `PotionCabinet` | Potion Cabinet | Ambil ramuan jadi sesuai warna | tanpa task, langsung ambil | L01 |
| `ExitDoor` | Exit | Antar pasien sembuh | tanpa task | L01 |
| `PotionMachine` | Potion Machine | Membuat ramuan dari resep panah | `PotionRecipe`: masukkan 4 sampai 6 panah | L02 |
| `MopStation` | Mop | Membersihkan genangan | pegang, lalu jalan di atas genangan | L03 |
| `CastStation` | Cast Station | Menggips tulang patah | `CastWrap`: putar perban mengikuti lingkaran | L04 |
| `XRay` | X-Ray | Menentukan langkah berikutnya | `XRayScan`: cari dan tahan lensa di benda | L06 |
| `Anesthesia` | Sleepy Gas | Membius | `GasDial`: hentikan jarum di zona hijau 3 kali | L07 |
| `OpTable` | Operating Table | Operasi | `Surgery`: sayat, keluarkan/ganti, jahit. Teman bisa bantu lewat `AirPump` | L07 |
| `KitRack` | Sterile Kits | Ambil kit steril | tanpa task | L08 |
| `Sink` | Sink | Mencuci kit kotor | `ScrubKit`: gosok noda | L08 |
| `Defib` | Zapper | Menghidupkan jantung yang berhenti | `Shock`: tekan di zona hijau 2 kali. Orang dekat meja ikut kesetrum | L09 |
| `FuseBox` | Fuse Box | Memperbaiki mati lampu | `WireMatch`: sambung kabel sewarna | L10 |
| `OrganFridge` | Organ Fridge | Ambil jantung donor | tanpa task | L11 |
| `BoosterBlaster` | Booster Blaster | Menembak balon ramuan ke pasien yang bergerak | bidik dan tembak, tanpa overlay | L12 |
| `Mixer` | Mixer | Menggabungkan 2 ramuan | `MixShake`: goyang sampai warna pas | L13 |
| `MRI` | MRI Magnet | Memindai, tapi menarik semua benda logam | `MagnetHold`: tahan tombol, lepas sebelum penuh | L14 |

Di L07, meja operasi sudah berisi kit steril yang tidak pernah kotor. Aturan kit mulai berlaku di L08.

## 7. Penyakit (ID tetap)

| ID | Nama di game | Langkah setelah `Checkup` | Muncul |
|---|---|---|---|
| `Tummy` | Grumbly Tummy | `Potion` | L01 |
| `Flu` | Sneezy Flu | `Potion`, menular lewat bersin | L03 |
| `BrokenBone` | Noodle Arm | `Cast` | L04 |
| `Mystery` | Mystery Pain | `XRay` → hasilnya `Cast` atau `Potion` | L06 |
| `Swallowed` | Swallowed Something | `XRay` → `Anesthesia` → `Surgery` | L07 |
| `Appendix` | Angry Appendix | `Anesthesia` → `Surgery` | L08 |
| `HeartSwap` | Broken Heart | `Anesthesia` → `Surgery` (butuh jantung donor) | L11 |
| `Sleepwalk` | Sleepwalker | `Booster` (pasien jalan sendiri) | L12 |
| `Combo` | Double Trouble | `Potion` campuran dari `Mixer` | L13 |
| `Magnetitis` | Magnetitis | `MRI` → `Potion` | L14 |

Henti jantung (`CardiacArrest`) adalah **kejadian** yang bisa menimpa pasien mana pun mulai L09, bukan penyakit.

## 8. Lima belas level

Pola tiap level: **1 mesin baru + 1 kekacauan baru**. Level kelipatan 5 adalah **Ujian**: tidak ada mesin pengobatan baru, semua yang sudah dipelajari digabung.

| ID | Nama | Bab | Mesin baru | Kekacauan baru |
|---|---|---|---|---|
| L01 | First Day | 1 Clinic | `Bed`, `PotionCabinet`, `ExitDoor` | Belajar lempar |
| L02 | Doctor's Orders | 1 | `PotionMachine` | Pasien tidak sabar lalu kabur |
| L03 | Achoo! | 1 | `MopStation` | Bersin menular, lantai licin |
| L04 | Noodle Arms | 1 | `CastStation` | Troli nyelonong |
| L05 | Market Day (Ujian) | 1 | tidak ada | Ambulans menurunkan 4 pasien sekaligus |
| L06 | See-Through | 2 City Hospital | `XRay` | Lantai berjalan |
| L07 | Say Goodnight | 2 | `Anesthesia`, `OpTable` | Pasien bangun saat dioperasi |
| L08 | Wash Your Hands | 2 | `KitRack`, `Sink` | Kit kotor habis stok |
| L09 | Clear! | 2 | `Defib` | Henti jantung, teman ikut kesetrum |
| L10 | Night Shift (Ujian) | 2 | `FuseBox` (alat kejadian) | Mati lampu |
| L11 | Heart to Heart | 3 Hospital Ship | `OrganFridge` | Lantai miring kena ombak |
| L12 | Sleepwalkers | 3 | `BoosterBlaster` | Pasien jalan sambil tidur |
| L13 | Shake It Up | 3 | `Mixer` | Badai: barang meluncur |
| L14 | Attraction | 3 | `MRI` | Magnet menarik semua logam |
| L15 | Outbreak at Sea (Ujian) | 3 | tidak ada | Wabah besar + gabungan kejadian Bab 1 sampai 3 |

**ID kekacauan** (nama modul di `Events/`): `RunawayPatient` L02, `Sneeze` L03, `RunawayTrolley` L04, `Ambulance` L05, `Conveyor` L06, `WakeUp` L07, `DirtyKits` L08, `CardiacArrest` L09, `Blackout` L10, `ShipTilt` L11, `Sleepwalk` L12, `Storm` L13, `MagnetPull` L14, `BigOutbreak` L15.

- **Progres akun hanya dua:** bintang (membuka level) dan Coins (skill dan kosmetik). Tidak ada XP.
- **Bintang:** 0 sampai 3 per level dari jumlah koin, ambangnya beda per jumlah pemain.
- **Buka level:** level berikutnya butuh minimal 1 bintang di level sebelumnya. Bab 2 butuh 8 bintang, Bab 3 butuh 18 bintang.
- **Pesta:** pemimpin pesta harus sudah membuka level itu. Anggota boleh ikut dan bintangnya tetap tercatat, tapi level berikutnya baru terbuka untuknya setelah semua level sebelumnya punya bintang.
- **Keluar di tengah ronde:** barang yang dipegang jatuh di tempat. Tidak ada masuk ulang ke ronde yang sama di versi pertama.

## 9. Bot solo

Namanya **Intern** ("Dokter Magang"). Muncul otomatis saat main sendirian dan bisa dimatikan. Dia mengambil, mengantar, mencuci, dan membuat ramuan. Dia **tidak pernah** mengoperasi dan sengaja menunggu sebentar sebelum menolong henti jantung, supaya pemain tetap yang jadi pahlawan.

## 10. Bentuk teknis

- **Satu experience, dua place:** `Lobby` dan `Hospital`. Semua level berjalan di place `Hospital`, dipilih lewat `levelId`.
- **Server memegang kebenaran** untuk pasien, barang, koin, bintang, dan pembelian. Client hanya mengirim niat dan menampilkan hasil.
- **Level = data.** Satu file di `src/hospital/shared/Levels/L01.luau` + satu map di `assets/maps/L01.rbxm`. Logika tidak pernah menulis `if levelId == "L03"`.
- **Mesin = modul.** Satu file server di `src/hospital/server/Machines/<Id>.luau`, satu file task di `src/hospital/client/Tasks/<TaskId>.luau`.
- **Kekacauan = modul.** Satu file server di `src/hospital/server/Events/<Id>.luau`, dan kalau butuh efek tampilan, satu file di `src/hospital/client/Events/<Id>.luau`.

```
ngeDOKTERkuy/
├── lobby.project.json          place Lobby        (Dhanes)
├── hospital.project.json       place Hospital     (Alek)
├── src/
│   ├── shared/                 dipakai dua place  (BERSAMA, lihat §12)
│   │   ├── Types.luau          semua tipe data
│   │   ├── Tuning.luau         semua angka
│   │   ├── Net.luau            daftar remote dan payload
│   │   ├── LevelCatalog.luau   daftar level untuk papan level di Lobby
│   │   └── Assets.luau         ID aset yang sudah di-upload
│   ├── sharedServer/           (Dhanes) PlayerData, Purchases, Analytics
│   ├── sharedClient/UI/        (Dhanes) kit UI: warna, tombol, kartu, teks
│   ├── lobby/{server,client}/  (Dhanes)
│   └── hospital/
│       ├── shared/Levels/      satu file per level
│       ├── server/             Round, Patients, Carry, Throw, Bot
│       ├── server/Machines/    satu file per mesin
│       ├── server/Events/      satu file per kekacauan
│       ├── client/             kamera, HUD, input, tutorial, efek
│       ├── client/Tasks/       satu file per task
│       └── client/Events/      efek tampilan per kekacauan
├── assets/{blender,maps,models,ui,audio}/
├── tests/                      logika murni yang bisa dites tanpa Studio
├── tools/                      skrip bantu (Blender, cek dokumen)
└── docs/                       vault Obsidian
```

## 11. Data yang berpindah Lobby → Hospital

`TeleportData = { version = 1, levelId = "L03", leaderUserId = 123, partyUserIds = {…}, botEnabled = true }`

TeleportData bisa dipalsukan dari client. Server Hospital wajib memeriksa ulang ke data pemain apakah pemimpin sudah membuka level itu. Kalau tidak sah atau kosong, pakai `L01`. Di Studio, level dipilih lewat atribut Workspace `DevLevelId`.

Saat pulang ke Lobby, `TeleportData` yang sama disertakan hanya sebagai petunjuk tampilan ("Party up again"). Bintang dan Coins selalu dibaca dari data pemain, tidak pernah dari `TeleportData`.

## 12. Wilayah kerja, supaya tidak bertabrakan

| Wilayah | Pemilik | Yang lain boleh? |
|---|---|---|
| `src/lobby/`, `src/sharedServer/`, `src/sharedClient/`, `assets/ui/`, `lobby.project.json`, `docs/05-Bisnis/` | **Dhanes** | Baca saja. Minta lewat tugas |
| `src/hospital/server` selain `Machines/` dan `Events/`, `src/hospital/client` selain `Tasks/` dan `Events/`, `hospital.project.json` | **Alek** | Baca saja. Minta lewat tugas |
| `src/hospital/shared/Levels/Lxx`, `assets/maps/Lxx`, `Machines/<Id>`, `Tasks/<TaskId>`, `Events/<Id>`, `docs/02-Level/Lxx` | Pemegang level itu (tabel di bawah) | Tidak, sampai level selesai |
| `src/shared/`, `docs/00-Dasar/`, `AGENTS.md`, `rokit.toml` | **BERSAMA** | Boleh, tapi lewat PR kecil tersendiri yang disetujui yang satunya |

File `.blend` dan `.rbxm` tidak bisa digabung git. **Satu file biner hanya boleh dibuka satu orang**, dan namanya ditulis di bagian "Berkas yang sedang saya buka" di dokumen tugas masing-masing.

| Tahap | Dhanes | Alek |
|---|---|---|
| **M0 Fondasi** | `sharedClient/UI`, kerangka Lobby, `PlayerData` | Kerangka Hospital: ambil, taruh, lempar, kamera |
| **M1 Bisa dimainkan** | Lobby lengkap: pesta, papan level, teleport, data, baju dokter | Mesin inti + **L01, L02, L03** + Intern + HUD + sistem tutorial + layar hasil |
| **M2 Bab 1 tamat** | **L04, L05**, analytics, terjemahan Indonesia | Mesin periksa dan operasi: **L06, L07** |
| **M3 Uji terbatas** | **L08, L09** | **L10**, performa HP, perbaikan hasil uji |
| **M4 Monetisasi + rilis awal** | Toko, skill, langganan, halaman game | Bab 3: **L11, L12** |
| **M5 Bab 3 tamat** | **L13, L15** | **L14**, kejadian mingguan |

M0 dikerjakan paling dulu karena `src/shared/` dipakai berdua. Setelah `Types`, `Net`, dan `Tuning` versi pertama disetujui, Dhanes dan Alek bisa jalan sendiri-sendiri.

## 13. Aturan konten

1. Kartun lucu. Tidak ada darah merah: cairan operasi adalah **jeli ungu anggur**, sedikit, dan tidak pernah menggenang atau menodai baju. Tidak ada luka atau organ realistis, tidak ada kematian. Panduan Roblox menggolongkan darah merah dan genangan darah sebagai realistis, yang menaikkan label ke Moderate. Target label kita **Mild atau lebih rendah**. Genangan di lantai selalu air sabun atau ingus hijau.
2. Obat selalu berupa **ramuan fiktif** dalam botol lucu berwarna (Zoom Juice, Hush Fizz, dan sejenisnya). **Tidak ada** pil, kapsul, permen obat, suntikan berjarum, nama obat sungguhan, atau merek. Alasannya: Community Standards Roblox melarang menggambarkan produk farmasi dan tidak menyebut pengecualian untuk tema medis.
3. Merah **khusus** untuk bahaya dan alarm.
4. Setiap informasi penting punya warna, ikon, **dan** teks atau suara.

## 14. Aturan uang

1. Semua level, mesin, dan skill bisa didapat gratis dengan main. Harga langganan memakai **Robux**, karena langganan mata uang lokal tidak tersedia untuk pembeli di Indonesia.
2. Robux mempercepat atau mempercantik. Tidak ada level, bintang, atau papan peringkat yang butuh Robux.
3. Tidak ada kotak acak berbayar.
4. Keuntungan berbayar di dalam ronde sebaiknya terasa oleh **seluruh pesta**.
5. Toko tidak pernah muncul di tengah ronde.
6. Monetisasi baru dibangun di M4, setelah hasil uji M3 menunjukkan pemain balik lagi.

## 15. Batas versi pertama

Tidak dibuat sebelum rilis awal: PvP, trading, editor level, musuh, dunia terbuka, voice khusus, sistem clan.
