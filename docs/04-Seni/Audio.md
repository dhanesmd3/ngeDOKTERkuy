# Audio

Suara memberi tahu pemain apa yang terjadi di luar layar mereka. Lucu nomor dua. Angka adalah nilai awal.

## 1. Aturan

1. Setiap bahaya punya suara **khas** yang bisa dikenali dengan mata tertutup.
2. Setiap suara penting juga punya ikon atau gerak. Game harus bisa dimainkan tanpa suara.
3. Tidak ada kata yang diucapkan. Pasien bergumam bahasa ngawur, jadi tidak perlu diterjemahkan.
4. Tidak ada jeritan kesakitan, suara tulang atau daging sungguhan, atau bunyi monitor panjang datar tanda meninggal.
5. Musik memakai lagu tanpa lirik.

## 2. Jalur suara

| `SoundGroup` | Isi | Volume awal | Pengaturan pemain |
|---|---|---|---|
| `Music` | Musik | 0,35 | Music |
| `Alarm` | Bahaya | 1,0 | Sound effects |
| `World` | Mesin, barang, pasien | 0,7 | Sound effects |
| `Task` | Bunyi di dalam panel task, hanya terdengar operatornya | 0,6 | Sound effects |
| `Ui` | Tombol, bintang, koin | 0,5 | Sound effects |
| `Ambient` | Suasana ruangan | 0,2 | Sound effects |

- Alarm aktif: `Music` turun ke 40% dan `World` ke 70% dalam 0,2 detik, lalu naik lagi dalam 0,8 detik.
- Panel task terbuka: `World` turun ke 80%. Ruangan harus tetap terdengar.
- Paling banyak 16 suara `World` bersamaan. Yang paling jauh dan paling lama berbunyi dibuang dulu.
- Suara yang sama paling cepat berulang tiap 0,06 detik.

### Jarak

Kamera berada jauh di atas, jadi suara posisional biasa terdengar kecil dan rata.

- Pendengar dipasang di **badan pemain**, bukan di kamera (`SoundService:SetListener`).
- Suara dunia terdengar penuh sampai 15 stud, lalu mengecil sampai 20% di 70 stud. Tidak pernah hilang di dalam ruangan 64 × 40.
- `Alarm`, `Ui`, dan `Task` tidak memakai posisi.

### Urutan kalau bertabrakan

Henti jantung → pasien kabur → mati lampu → wabah → kejadian lain → pasien hampir pergi → sisanya. Hanya satu suara `Alarm` berulang yang berbunyi pada satu waktu. Yang kalah cukup berbunyi sekali di awal.

## 3. Variasi

1. Suara yang sering muncul punya 3 sampai 4 versi, dipilih acak tanpa mengulang yang terakhir.
2. Nada diacak ±6%, volume ±10%. Suara alarm tidak diacak.
3. Rangkaian berhasil menaikkan nada: panah resep, pasien pulang beruntun, titik `Checkup`. Naik satu nada tangga tiap langkah, paling banyak 8.
4. Gagal selalu turun nada dan pendek, di bawah 0,4 detik.

## 4. Daftar SFX

**V** = jumlah variasi. **P** 1 = wajib untuk level itu, 2 = penting, 3 = pemanis. Pemilik mengikuti pemegang level. Semua status: **belum**.

### Inti (M1, Alek)

| Nama | Kejadian | Bunyi | Jalur | V | P |
|---|---|---|---|---|---|
| `Pickup` | Ambil barang | "Pop" naik | World | 3 | 1 |
| `PutDown` | Taruh barang | "Tup" turun | World | 3 | 1 |
| `Throw` | Lempar | "Whoosh" | World | 3 | 1 |
| `Catch` | Tertangkap teman | Sarung tangan "plok" + kilau | World | 3 | 1 |
| `Bonk` | Kena teman yang tangannya penuh | "Bonk" kayu | World | 2 | 2 |
| `ItemLand` | Barang jatuh ke lantai | Karet memantul | World | 3 | 2 |
| `PatientLift` | Pasien diangkat | "Hup!" gumam | World | 4 | 2 |
| `PatientThrow` | Pasien dilempar | "Wheee!" | World | 4 | 1 |
| `PatientFloor` | Pasien jatuh | Bantal + peluit turun | World | 3 | 1 |
| `Dash` | Dash | Angin pendek | World | 2 | 2 |
| `Step` | Langkah dokter | Sepatu karet, sangat pelan | World | 4 | 3 |
| `HighFive` | Tos berhasil | Tepuk besar + lonceng | World | 2 | 1 |
| `Denied` | Aksi ditolak | Dua ketuk rendah | Ui | 1 | 1 |
| `PatientArrive` | Pasien datang | Bel pintu | World | 2 | 1 |
| `PatienceLow` | Sabar di bawah 20% | Gerutu + ketukan kaki | World | 3 | 1 |
| `PatientHome` | Pasien pulang | Mesin kasir, nada naik mengikuti beruntun | Ui | 1 | 1 |
| `PatientLost` | Pasien hilang | Terompet "wah-wah" pendek | Ui | 1 | 1 |
| `StepDone` | Langkah selesai | Dua nada naik | Ui | 1 | 1 |
| `TaskOpen` / `TaskClose` | Panel task | Kotak mainan buka dan tutup | Task | 1 | 2 |
| `TaskWrong` | Salah di task | Nada turun lucu | Task | 2 | 1 |
| `PingHelp` `PingThrow` `PingNeed` `PingOnIt` | Empat ping | Empat motif dua nada yang berbeda | Ui | 1 | 1 |
| `RoundStart` | Ronde mulai | Peluit + gong kecil | Ui | 1 | 1 |
| `LastFifteen` | 15 detik terakhir | Detik jam, tiap detik | Ui | 1 | 1 |
| `RoundEnd` | Waktu habis | Bel sekolah | Ui | 1 | 1 |
| `StarGet` | Bintang di layar hasil | Tiga nada makin tinggi | Ui | 3 | 1 |

### Per level

| Level | Nama | Kejadian | Bunyi | Jalur | P |
|---|---|---|---|---|---|
| L01 | `CheckupSpot` | Titik terisi | Detak lembut naik nada | Task | 1 |
| L01 | `DiagnosisStamp` | Diagnosis benar | Cap kertas | Task | 1 |
| L01 | `CabinetDoor` | Ambil ramuan | Pintu kecil + denting botol | World | 1 |
| L01 | `PotionDrink` | Pasien minum | "Glug glug" + sendawa | World | 1 |
| L01 | `PotionWrong` | Ramuan salah | Gelembung, getar, atau tawa sesuai warna | World | 2 |
| L02 | `RecipeArrow` | Panah benar | Nada naik | Task | 1 |
| L02 | `RecipePuff` | Resep salah | "Pfft" + batuk mesin | World | 1 |
| L02 | `PotionReady` | Ramuan jadi | "Ting!" + tutup gabus | World | 1 |
| L02 | `PatientRunaway` | Pasien lari | Kaki kartun berputar + peluit, berulang | Alarm | 1 |
| L03 | `SneezeWindup` | Firasat bersin | "Ah... ah..." | World | 1 |
| L03 | `SneezeBurst` | Bersin | "CHOO!" + tiupan balon | World | 1 |
| L03 | `Slip` | Terpeleset | Peluit meluncur turun | World | 1 |
| L03 | `MopSwish` | Genangan hilang | Decit basah pendek | World | 2 |
| L04 | `CastWrap` | Perban diputar | Selotip ditarik, berulang | Task | 1 |
| L04 | `CastPop` | Lengan lurus | "Toing" | World | 1 |
| L04 | `TrolleyBell` | Firasat troli | Lonceng sepeda dua kali | Alarm | 1 |
| L04 | `TrolleyRoll` | Troli melintas | Roda berderit | World | 1 |
| L05 | `AmbulanceSiren` | Firasat ambulans | Sirene mainan "ni-no" mendekat | Alarm | 1 |
| L05 | `AmbulanceDoor` | Pasien turun | Pintu + empat "hup" | World | 2 |
| L06 | `XRayRadar` | Lensa mendekat | Bip makin rapat | Task | 1 |
| L06 | `XRayDone` | Benda ketemu | Jepret kamera lembut | World | 1 |
| L06 | `ConveyorHum` | Lantai berjalan | Dengung + klik, berulang | Ambient | 2 |
| L06 | `ConveyorFlip` | Arah akan berbalik | Tiga bip | Alarm | 1 |
| L07 | `GasHit` | Jarum pas | "Pshh" + nada | Task | 1 |
| L07 | `Snore` | Pasien tidur | Dengkur lucu. Tersendat di 7 detik terakhir | World | 1 |
| L07 | `WakeUp` | Pasien bangun | Jam weker + teriakan ngawur | Alarm | 1 |
| L07 | `SurgeryCut` `SurgeryPull` `SurgeryStitch` | Tiga fase | Ritsleting, "plop", ritsleting tutup | Task | 1 |
| L07 | `AirPump` | Pompa pas atau meleset | Pompa balon atau balon kentut | World | 1 |
| L08 | `Scrub` | Menggosok | Decit makin tinggi | Task | 1 |
| L08 | `KitClean` | Kit bersih | Kilau + meluncur di pipa | World | 1 |
| L08 | `KitEmpty` | Rak kosong | Engsel kosong + ngengat | World | 2 |
| L09 | `ArrestAlarm` | Henti jantung | Tiga bip cepat, berulang. Makin rapat di 8 detik terakhir | Alarm | 1 |
| L09 | `ShockCharge` | Bilah daya | Dengung naik turun | Task | 1 |
| L09 | `ShockZap` | Kejutan | "Bzzt" mainan | World | 1 |
| L09 | `HeartBack` | Jantung kembali | Detak ceria + sorak kecil | Ui | 1 |
| L10 | `BlackoutWarn` | Lampu berkedip | Dengung turun dua kali | Alarm | 1 |
| L10 | `BlackoutHit` | Lampu mati | Saklar besar + "aww" | Alarm | 1 |
| L10 | `WireSnap` | Kabel benar atau salah | Klik atau percikan | Task | 1 |
| L10 | `PowerOn` | Lampu menyala | Mesin hidup berurutan | World | 1 |
| L11 | `FridgeOpen` | Ambil jantung | Pintu kulkas + kabut | World | 2 |
| L11 | `HeartBeatCarry` | Jantung dipegang | Detak kecil, berulang | World | 2 |
| L11 | `ShipCreak` | Lantai akan miring | Kayu berderit dari sisi yang turun | World | 1 |
| L12 | `BlasterToot` | Menembak | Terompet mainan | World | 1 |
| L12 | `BalloonSplash` | Balon pecah | "Splash" | World | 1 |
| L12 | `SleepwalkHum` | Pasien jalan tidur | Gumam lagu tidur, berulang | World | 2 |
| L13 | `ShakeLoop` | Mengocok | Cairan, makin kental | Task | 1 |
| L13 | `MixDone` | Campuran jadi | Dua nada menyatu | World | 1 |
| L13 | `StormWarn` | Firasat ombak | Guntur jauh | Alarm | 1 |
| L13 | `WaveHit` | Ombak datang | Ombak + barang meluncur | World | 1 |
| L14 | `MagnetHum` | Magnet menyala | Dengung naik, berulang | World | 1 |
| L14 | `MetalClang` | Logam menempel | "Klang" 4 variasi | World | 1 |
| L15 | `OutbreakCall` | Firasat wabah | Pengeras suara ngawur + "ting tong" | Alarm | 1 |

Satu variasi kalau tidak disebut. Suara dari level sebelumnya dipakai lagi.

### Lobby dan UI (Dhanes)

| Nama | Kejadian | Tahap | P |
|---|---|---|---|
| `Tap` `Back` `Focus` | Tombol ditekan, kembali, fokus gamepad | M1 | 1 |
| `PadJoin` `PadLeave` | Masuk dan keluar pad | M1 | 1 |
| `Countdown` | Hitungan terakhir 3, 2, 1 | M1 | 1 |
| `DepartHorn` | Berangkat | M1 | 2 |
| `LevelUnlock` | Gembok terbuka | M1 | 1 |
| `DollHit` | Boneka kena sasaran | M1 | 2 |
| `CoinsIn` | Coins masuk dompet | M4 | 1 |
| `Purchase` | Pembelian berhasil. Satu bunyi pendek, bukan pesta | M4 | 1 |

`CoinsIn` harus terdengar beda dari `PatientHome`, supaya Coins tidak tertukar dengan Shift score.

## 5. Musik

| Nama | Dipakai | Rasa | Tahap | P |
|---|---|---|---|---|
| `MusicLobby` | Lobby | Santai, ukulele, tepuk tangan | M1 | 1 |
| `MusicClinic` | Bab 1 | Ceria, xilofon, tuba | M1 | 1 |
| `MusicCity` | Bab 2 | Funk ringan, bas | M3 | 1 |
| `MusicShip` | Bab 3 | Akordeon, lagu pelaut tanpa lirik | M4 | 1 |
| `MusicResults` | Layar hasil | Pendek, bisa diulang | M1 | 2 |
| `MusicBlackout` | Selama mati lampu | Kontrabas mengendap | M3 | 3 |

- Lagu ronde bisa diulang tanpa terdengar sambungannya, 90 sampai 150 detik.
- 60 detik terakhir: `PlaybackSpeed` naik ke 1,08. 15 detik terakhir: 1,15.
- L05, L10, dan L15 memakai lagu babnya mulai dari 1,05.

## 6. Sumber dan lisensi

| Urutan | Sumber | Syarat |
|---|---|---|
| 1 | Audio di Creator Store Roblox | Bisa langsung dipakai lewat ID. Periksa pembuatnya resmi atau tepercaya |
| 2 | Rekaman sendiri | Mulut, dapur, dan mainan. Paling cocok untuk suara pasien |
| 3 | Pustaka dengan lisensi CC0 atau lisensi komersial jelas | Simpan tangkapan halaman lisensi per berkas |
| Dilarang | Lagu populer, potongan film, meme bersuara, suara dari game lain | |

Batas unggah menurut [Audio assets](https://create.roblox.com/docs/audio/assets), dibaca 30 Des 2026:

- Format `.mp3`, `.ogg`, `.wav`, atau `.flac`. Di bawah 20 MB, di bawah 7 menit, paling tinggi 48 kHz.
- 100 unggahan gratis per 30 hari, atau 2.000 kalau akun sudah verifikasi ID.
- Audio yang diunggah bersifat privat. Unggah atas nama **Group**, lalu pastikan experience punya izin memakainya.

## 7. Berkas

1. Sumber disimpan di `assets/audio/` sebagai `.ogg`: `sfx_throw_1.ogg`, `music_clinic.ogg`. Mono untuk SFX, stereo untuk musik.
2. Potong hening di depan. Suara harus mulai di bawah 0,02 detik.
3. Samakan keras suara antar berkas sebelum diunggah. Volume akhir diatur di kode.
4. ID dicatat di `src/shared/Assets.luau`: `sounds = { Throw = { "rbxassetid://…", … } }`. Lewat PR kecil tersendiri.
5. Kode memutar suara lewat nama, misalnya `Audio.play("Throw", part)`. Nama yang tidak ada memberi peringatan di Studio, bukan error.
6. Asal dan lisensi tiap berkas ditulis di tabel ini:

| Berkas | Sumber (URL) | Pembuat | Lisensi | Diambil tanggal |
|---|---|---|---|---|

## 8. Uji

- [ ] Mata tertutup: orang baru membedakan pasien kabur, henti jantung, dan mati lampu
- [ ] Suara mati: L01 sampai L03 tetap bisa dapat 1 bintang
- [ ] Speaker HP kecil: alarm terdengar di atas musik
- [ ] Empat pemain melempar bersamaan: suara tidak pecah
- [ ] 10 ronde berturut-turut: tidak ada suara yang bikin kesal
