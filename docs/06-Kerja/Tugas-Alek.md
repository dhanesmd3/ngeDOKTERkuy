# Tugas Alek

Hanya Alek (dan Claude-nya) yang mengubah file ini. Cara pakai status ada di [Board](Board.md).

## Berkas yang sedang saya buka

Tulis file `.blend` / `.rbxm` di sini sebelum membukanya, hapus setelah selesai.

- (kosong)

## Permintaan untuk Dhanes

- (kosong)

## M0 Fondasi

### [ ] A-01 Setujui fondasi bersama Dhanes
- **Tunggu:** tidak ada. Dikerjakan berdua dalam satu duduk, bersama D-01.
- **Wilayah:** `src/shared/`, `docs/00-Dasar/`
- **Baca dulu:** [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), [Setup Komputer](Setup-Komputer.md)
- **Kerjakan:** pasang alat di komputermu, baca `Types`, `Net`, `Tuning`, `LevelCatalog`, dan ubah yang tidak cocok bersama Dhanes.
- **Coba:** `rojo build` untuk dua project berhasil di komputermu. Tekan Play di Studio, Output menampilkan `[Tests] … checks passed`.
- **Wajib sebelum model lain:** impor `assets/models/Prop_Calibration.fbx` dan cocokkan ukurannya, lihat [Pipeline Blender](../04-Seni/Pipeline-Blender.md).

### [ ] A-02 Ruang uji, kamera, dan jalan
- **Tunggu:** A-01
- **Wilayah:** `src/hospital/client/`, `src/hospital/server/`, `hospital.project.json`
- **Baca dulu:** [Kontrol dan Kamera](../01-Desain/Kontrol-dan-Kamera.md)
- **Kerjakan:** ruangan kotak 64×40, kamera dari atas, jalan, dash, tanpa lompat, dan input PC/HP/gamepad.
- **Coba:** emulator HP dan PC: jalan enak, seluruh ruangan terlihat di PC, kamera mengikuti di HP.

### [ ] A-03 Pegang, taruh, lempar, tangkap
- **Tunggu:** A-02
- **Wilayah:** `src/hospital/server/`, `src/hospital/client/`
- **Baca dulu:** [Gameplay Inti](../01-Desain/Gameplay-Inti.md), [Jaringan](../03-Teknis/Jaringan.md)
- **Kerjakan:** satu sistem untuk kotak, botol, dan boneka pasien. Bantuan bidik, tangkapan otomatis oleh teman, dan tos.
- **Coba:** Local Server 2 pemain, 20 lemparan berturut-turut: mayoritas tertangkap, tidak ada barang hilang atau dobel.
- **Ini tugas terpenting di M0.** Jangan lanjut sebelum melempar terasa seru dengan kotak polos.

### [ ] A-04 Pola mesin dan task
- **Tunggu:** A-03
- **Wilayah:** `src/hospital/server/`, `src/hospital/client/`
- **Baca dulu:** [Arsitektur](../03-Teknis/Arsitektur.md), [Template Mesin](../Templates/Template-Mesin.md)
- **Kerjakan:** pemuat modul `Machines/`, `Tasks/`, `Events/`; kunci mesin (satu operator); jendela task; validasi server.
- **Coba:** satu mesin contoh bisa dipakai, dibatalkan saat berjalan menjauh, dan tidak bisa dipakai dua orang.

## M1 Bisa dimainkan

### [ ] A-05 Pasien dan ronde
- **Tunggu:** A-04
- **Wilayah:** `src/hospital/server/`
- **Baca dulu:** [Pasien dan Penyakit](../01-Desain/Pasien-dan-Penyakit.md), [Skor dan Progresi](../01-Desain/Skor-dan-Progresi.md)
- **Kerjakan:** datang, Sabar, langkah pengobatan, pulang, kabur, koin, dan akhir ronde. Aturannya ditulis sebagai logika murni yang bisa dites.
- **Coba:** satu ronde 180 detik selesai dengan pasien kotak dan angka koin yang benar.

### [ ] A-06 L01 First Day
- **Tunggu:** A-05
- **Wilayah:** `Levels/L01`, `maps/L01`, `Machines/{Bed,PotionCabinet,ExitDoor}`, `Tasks/Checkup`
- **Baca dulu:** [L01](../02-Level/L01-First-Day.md)
- **Coba:** daftar "Selesai kalau" di dokumen level.

### [ ] A-07 HUD dan kartu pasien
- **Tunggu:** A-05, D-02
- **Wilayah:** `src/hospital/client/`
- **Baca dulu:** [UI](../04-Seni/UI.md)
- **Coba:** di emulator HP kecil, tidak ada tombol yang menutupi pasien atau kartu.

### [ ] A-08 Terima pesta dari Lobby
- **Tunggu:** A-05
- **Wilayah:** `src/hospital/server/`
- **Baca dulu:** [Jaringan](../03-Teknis/Jaringan.md)
- **Kerjakan:** baca dan periksa `TeleportData`, tunggu anggota pesta, dan pakai L01 kalau datanya tidak sah.
- **Coba:** di Studio lewat `DevLevelId`. Uji sungguhan bersama D-07 di experience uji.

### [ ] A-09 Sistem tutorial + L02 Doctor's Orders + L03 Achoo!
- **Tunggu:** A-06, A-07
- **Wilayah:** `src/hospital/client/`, `Levels/L02`, `Levels/L03`, `maps/L02`, `maps/L03`, `Machines/{PotionMachine,MopStation}`, `Tasks/PotionRecipe`, `Events/{RunawayPatient,Sneeze}`
- **Baca dulu:** [L02](../02-Level/L02-Doctors-Orders.md), [L03](../02-Level/L03-Achoo.md)
- **Kerjakan:** tiga PR terpisah: tutorial (dipasang ke L01), lalu L02, lalu L03.
- **Coba:** orang baru menyelesaikan L01 tanpa penjelasan lisan.

### [ ] A-10 Layar hasil dan simpan bintang
- **Tunggu:** A-07, D-03
- **Wilayah:** `src/hospital/`
- **Kerjakan:** koin, bintang, "momen paling kacau", Next, Replay, dan Lobby. Menyimpan lewat `PlayerData`.
- **Coba:** bintang yang didapat muncul di papan level Lobby.

### [ ] A-11 Intern untuk main sendiri
- **Tunggu:** A-09
- **Wilayah:** `src/hospital/server/`
- **Baca dulu:** [Bot Intern](../01-Desain/Bot-Intern.md)
- **Coba:** main L01 sampai L03 sendirian dan dapat minimal 2 bintang. Intern tidak pernah tersangkut lebih dari 3 detik.

### [ ] A-12 Mesin L01 sampai L03 jadi cantik
- **Tunggu:** A-06
- **Wilayah:** `assets/blender/`, `assets/models/`, `assets/maps/L01` sampai `L03`
- **Baca dulu:** [Pipeline Blender](../04-Seni/Pipeline-Blender.md), [Daftar Aset](../04-Seni/Daftar-Aset.md)
- **Coba:** tiap mesin langsung dikenali dari kamera atas tanpa membaca tulisannya.

## M2 Bab 1 tamat

### [ ] A-13 L06 See-Through
- **Tunggu:** gerbang M1 (D-10)
- **Wilayah:** `Levels/L06`, `maps/L06`, `Machines/XRay`, `Tasks/XRayScan`, `Events/Conveyor`
- **Baca dulu:** [L06](../02-Level/L06-See-Through.md)
- **Catatan:** `Mystery` memakai `CastStation` buatan Dhanes (D-11). Selama itu belum masuk `main`, uji dengan hasil rontgen yang selalu `Potion`.
- **Coba:** daftar "Selesai kalau" di dokumen level.

### [ ] A-14 L07 Say Goodnight
- **Tunggu:** A-13
- **Wilayah:** `Levels/L07`, `maps/L07`, `Machines/{Anesthesia,OpTable}`, `Tasks/{GasDial,Surgery,AirPump}`, `Events/WakeUp`
- **Baca dulu:** [L07](../02-Level/L07-Say-Goodnight.md)
- **Coba:** daftar "Selesai kalau" di dokumen level, wajib dengan 2 pemain karena ada `AirPump`.

## M3 Uji terbatas

### [ ] A-15 L10 Night Shift (Ujian)
- **Tunggu:** A-14
- **Wilayah:** `Levels/L10`, `maps/L10`, `Machines/FuseBox`, `Tasks/WireMatch`, `Events/Blackout`
- **Baca dulu:** [L10](../02-Level/L10-Night-Shift.md)
- **Catatan:** bangun mesin, map, dan mati lampu lebih dulu. Kit dan henti jantung menyusul dari Dhanes.

### [ ] A-16 Main penuh L06 sampai L10
- **Tunggu:** A-15, D-15, D-16
- **Wilayah:** `Levels/L06`, `Levels/L07`, `Levels/L10`
- **Coba:** lima level dimainkan berurutan dengan mesin asli, solo dan berdua.

### [ ] A-17 Performa HP
- **Tunggu:** A-15
- **Wilayah:** `src/hospital/`, `assets/maps/` milik Alek
- **Baca dulu:** [Performa](../03-Teknis/Performa.md)
- **Coba:** HP kelas menengah sungguhan, 4 pemain, L10, sesuai target.

### [ ] A-18 Uji terbatas bersama Dhanes
- **Tunggu:** A-16, A-17
- **Kerjakan:** daftar gerbang M3 di [Roadmap](Roadmap.md).

## M4 Monetisasi dan rilis awal

### [ ] A-19 Efek skill di dalam ronde
- **Tunggu:** D-20
- **Wilayah:** `src/hospital/server/`
- **Baca dulu:** [Skill dan Perk](../05-Bisnis/Skill-dan-Perk.md)
- **Coba:** efek hanya dibaca dari data server, dan gabungan efek tidak melewati batas di dokumen.

### [ ] A-20 L11 Heart to Heart
- **Tunggu:** A-18
- **Wilayah:** `Levels/L11`, `maps/L11`, `Machines/OrganFridge`, `Events/ShipTilt`
- **Baca dulu:** [L11](../02-Level/L11-Heart-to-Heart.md)

### [ ] A-21 L12 Sleepwalkers
- **Tunggu:** A-20
- **Wilayah:** `Levels/L12`, `maps/L12`, `Machines/BoosterBlaster`, `Events/Sleepwalk`
- **Baca dulu:** [L12](../02-Level/L12-Sleepwalkers.md)

## M5 Bab 3 tamat

### [ ] A-22 L14 Attraction
- **Tunggu:** A-21
- **Wilayah:** `Levels/L14`, `maps/L14`, `Machines/MRI`, `Tasks/MagnetHold`, `Events/MagnetPull`
- **Baca dulu:** [L14](../02-Level/L14-Attraction.md)

### [ ] A-23 Kejadian mingguan
- **Tunggu:** A-22, D-24
- **Kerjakan:** pengubah aturan yang dipilih lewat data, misalnya "semua lantai licin" atau "gravitasi rendah", tanpa update kode.

## Ide

- (kosong)
