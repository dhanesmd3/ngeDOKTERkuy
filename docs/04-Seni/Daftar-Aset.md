# Daftar Aset

Satu nama = satu berkas `.blend` + `.fbx` di `assets/`, kecuali `.rbxm` dan `.png`. Baris hiasan (`Prop_…Decor`) boleh dipecah jadi beberapa berkas kalau melewati anggaran. Aturan nama dan anggaran ada di [Pipeline Blender](Pipeline-Blender.md). Pemilik ikut [Kontrak Inti §12](../00-Dasar/Kontrak-Inti.md#12-wilayah-kerja-supaya-tidak-bertabrakan): siapa yang memegang level, dia yang membuat asetnya.

## Cara membaca

| Kolom | Isi |
|---|---|
| **P** | Prioritas. 1 = level tidak bisa dimainkan tanpa ini. 2 = level bisa dimainkan tapi membingungkan. 3 = hiasan |
| **Status** | `belum` → `greybox` → `final` → `terpasang` (ID sudah ada di `Assets.luau` dan terlihat di Studio) |

Aturan:

1. Kerjakan P1 satu level sampai `terpasang` sebelum menyentuh P3 level mana pun.
2. Aset yang muncul lagi di level berikutnya tidak ditulis ulang. Cari di level pertamanya.
3. Status diubah dalam PR yang sama dengan asetnya.
4. Aset dari luar dicatat di bagian Lisensi sebelum masuk repo.

## Dipakai semua level

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Prop_Calibration` | Uji | Kubus 4 × 4 × 4 untuk mengecek impor | Alek | M0 | 1 | greybox |
| `Patient_Body` | Pasien | Badan, tangan, kaki, baju pasien. Kulit dan baju sebagai mesh putih terpisah supaya bisa diwarnai | Alek | M1 | 1 | belum |
| `Patient_HeadRound` + 5 lainnya | Pasien | 6 bentuk kepala, satu berkas per bentuk, pivot di leher | Alek | M1 | 1 | belum |
| `Wear_HairBun` + 7 lainnya | Pasien | 8 rambut atau topi pasien, satu berkas per bentuk | Alek | M1 | 2 | belum |
| `patient_faces.png` | Gambar | 7 wajah: Calm, Impatient, Angry, Scream, Sleep, Dizzy, Happy | Alek | M1 | 1 | belum |
| `Wear_DoctorSuit` | Baju | Baju dokter di atas avatar, mesh putih diwarnai kode | Dhanes | M1 | 1 | terpasang |
| `Wear_ScrubCap`, `Wear_HeadMirror`, `Wear_TallCap` | Baju | 3 topi. Tiap berkas berisi pola garis, titik, dan cincin | Dhanes | M1 | 1 | terpasang |
| `Wear_InternCap` | Karakter | Topi abu dan papan dada Intern. Badannya memakai rig dokter | Alek | M1 | 2 | belum |
| `Prop_TeamRing` | Penanda | Cincin lantai + panah arah, mesh putih | Alek | M0 | 1 | belum |
| `Prop_TargetRing` | Penanda | Cincin kuning sasaran lempar dan bayangan kontak | Alek | M0 | 1 | belum |
| `Prop_Puddle` | Efek | Genangan pipih putih, diwarnai hijau ingus atau biru sabun | Alek | M1 | 1 | belum |

Dinding, lantai, dan tabrakan greybox dibuat dari Part di Studio. `Map_Lxx` di bawah adalah versi cantiknya.

## Lobby

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Lobby.rbxm` di `assets/maps/` | Map | Susunan Part: halaman depan rumah sakit, gedung, 4 pad, papan, pojok lempar, pojok baju, toko tertutup, ambulans | Dhanes | M0 | 1 | final |
| `Lobby_Shell` | Bangunan | Halaman klinik mainan: lantai, pagar rendah, pintu masuk | Dhanes | M1 | 2 | belum |
| `Lobby_Pad` | Bangunan | Pad bundar 4 kursi mainan + papan kecil | Dhanes | M1 | 1 | belum |
| `Lobby_LevelBoard` | Bangunan | Papan tiga bab: klinik, rumah sakit kota, kapal | Dhanes | M1 | 1 | belum |
| `Lobby_ThrowCorner` | Bangunan | Ranjang sasaran, ranjang beroda, rak boneka | Dhanes | M1 | 2 | belum |
| `Item_DollSleepy`, `Item_DollLaugh`, `Item_DollBrave`, `Item_DollCool`, `Item_DollBunny`, `Item_DollGrumpy` | Barang | 6 boneka pasien untuk latihan | Dhanes | M1 | 2 | terpasang |
| `Lobby_WardBed`, `Lobby_Bassinet`, `Lobby_BounceBed` | Perabot | Ranjang sasaran dan ranjang berjalan, boks bayi, ranjang trampolin | Dhanes | M1 | 2 | terpasang |
| `Lobby_Entrance`, `Lobby_Tower` | Bangunan | Pintu masuk dan ruang depan, menara jantung | Dhanes | M1 | 2 | terpasang |
| `Lobby_Ambulance`, `Lobby_AmbulanceSmall`, `Lobby_Helicopter`, `Lobby_Wheelchair` | Kendaraan | Ambulans yang bisa dimasuki, ambulans jauh, helikopter, kursi roda | Dhanes | M1 | 3 | terpasang |
| `Lobby_HeartMascot`, `Lobby_Teddy` | Hiasan | Maskot hati di air mancur, boneka beruang toko | Dhanes | M1 | 3 | terpasang |
| `Lobby_Wardrobe` | Bangunan | Cermin, gantungan baju, boneka pajangan | Dhanes | M1 | 2 | greybox |
| `Lobby_RecordWall` | Bangunan | Dinding rekor pribadi | Dhanes | M2 | 3 | belum |
| `Lobby_Shop` | Bangunan | Toko: rak, meja kasir, tirai | Dhanes | M4 | 1 | belum |
| `Prop_LobbyDecor` | Hiasan | Bangku, balon, ambulans mainan parkir | Dhanes | M1 | 3 | belum |

Halaman, pad, papan, pojok lempar, pojok baju, toko, dan hiasan di atas sudah punya versi Part di `Lobby.rbxm` (D-08). Model Blender-nya baru perlu dibuat kalau versi Part dirasa kurang, karena mesh harus diunggah orang dulu.

Kalau menambah Part ke Lobby, ingat harganya. Taksiran dari pengukuran di Studio: bola sekitar 540 segitiga, silinder 95, kotak 12. Pakai bola hanya untuk benda besar atau yang dilihat dari dekat.

## Bab 1: Clinic

### Set ruangan klinik, dipakai L01 sampai L05

Usulan [ADR-0014](../07-Keputusan/ADR-0014.md), menunggu Alek. Kalau disetujui, set ini menggantikan `Map_L01` sampai `Map_L05` dan `Prop_ClinicDecor` di bawah. Cara menyusunnya ada di [Pipeline Blender §14](Pipeline-Blender.md#14-set-ruangan).

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Map_ClinicFloor` | Bangunan | Lantai 64 × 40, ubin krem, tepi mint | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Map_ClinicWall`, `Map_ClinicWallHalf`, `Map_ClinicWallWindow` | Bangunan | Dinding belakang setinggi 7, lebar 8, 4, dan 8 berjendela | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Map_ClinicSide`, `Map_ClinicSideHalf`, `Map_ClinicSideWindow` | Bangunan | Dinding samping setinggi 5, lebar 8, 4, dan 8 berjendela | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Map_ClinicCurb` | Bangunan | Pagar depan setinggi 1, lebar 8 | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Map_ClinicPost`, `Map_ClinicPostLow` | Bangunan | Tiang sudut belakang dan depan | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Map_ClinicDoor` | Bangunan | Pintu datang pasien, lebar 4, dua daun terpisah yang bisa digeser | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Map_ClinicCounter`, `Map_ClinicCounterEnd`, `Map_ClinicCounterCorner` | Bangunan | Meja penghalang `T`, lebar 4, tinggi 2,8: lurus, ujung, siku | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Prop_ClinicBench` | Hiasan | Kursi tunggu saling membelakangi, 6 × 4, tinggi 2,5 | Dhanes | M1 | 2 | model jadi, belum diimpor |
| `Prop_ClinicPlant`, `Prop_ClinicFlowers` | Hiasan | Pot besar untuk sudut, kotak bunga | Dhanes | M1 | 3 | model jadi, belum diimpor |
| `Prop_ClinicClock`, `Prop_ClinicBoard`, `Prop_ClinicPosters`, `Prop_ClinicGiraffe`, `Prop_ClinicShelf`, `Prop_ClinicFan` | Hiasan | Hiasan dinding belakang. Baling-baling kipas terpisah | Dhanes | M1 | 3 | model jadi, belum diimpor |

### L01 First Day

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Bed` | Mesin | Ranjang | Alek | M1 | 1 | greybox |
| `PotionCabinet` | Mesin | Lemari tiga pintu, tiap pintu 3 stud | Alek | M1 | 1 | greybox |
| `ExitDoor` | Mesin | Busur, karpet, dua daun pintu | Alek | M1 | 1 | greybox |
| `Item_PotionBlue` | Barang | Botol bulat | Alek | M1 | 1 | model jadi (Dhanes, untuk klinik uji), belum diimpor |
| `Item_PotionYellow` | Barang | Botol kerucut | Alek | M1 | 1 | model jadi (Dhanes, untuk klinik uji), belum diimpor |
| `Item_PotionPink` | Barang | Botol kotak | Alek | M1 | 1 | model jadi (Dhanes, untuk klinik uji), belum diimpor |
| `Tool_Stethoscope` | Alat peraga | Menempel di leher dokter saat `Checkup` | Alek | M1 | 3 | belum |
| `L01.rbxm` di `assets/maps/` | Map | Susunan ruangan | Alek | M1 | 1 | belum |
| `Map_L01` | Bangunan | Dinding klinik, lis, jendela, pintu datang | Alek | M1 | 2 | belum |
| `Prop_ClinicDecor` | Hiasan | Pot bunga, kipas, papan tulis, bangku tunggu. Dipakai L01 sampai L05 | Alek | M1 | 3 | belum |

### L02 Doctor's Orders

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `PotionMachine` | Mesin | Kuali, empat tombol, tiga tabung, cairan terpisah | Alek | M1 | 1 | greybox |
| `Prop_AngrySteam` | Efek | Uap telinga pasien marah | Alek | M1 | 2 | belum |
| `L02.rbxm` | Map | Susunan ruangan | Alek | M1 | 1 | belum |
| `Map_L02` | Bangunan | Dinding klinik versi L02 | Alek | M1 | 2 | belum |

### L03 Achoo!

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `MopStation` | Mesin | Ember busa + pel terpisah yang bisa dibawa | Alek | M1 | 1 | greybox |
| `Prop_SneezeCloud` | Efek | Awan hijau muda gemuk, 3 bagian | Alek | M1 | 1 | belum |
| `Prop_WetSign` | Hiasan | Papan lantai licin bergambar, tanpa tulisan | Alek | M1 | 3 | belum |
| `L03.rbxm` | Map | Susunan ruangan | Alek | M1 | 1 | belum |
| `Map_L03` | Bangunan | Dinding klinik versi L03 | Alek | M1 | 2 | belum |

### L04 Noodle Arms

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `CastStation` | Mesin | Meja + gulungan perban raksasa | Dhanes | M2 | 1 | belum |
| `Wear_NoodleArm` | Pasien | Lengan mi beruas supaya bisa bergoyang | Dhanes | M2 | 1 | belum |
| `Wear_PatientCast` | Pasien | Lengan gips, versi mumi | Dhanes | M2 | 2 | belum |
| `Prop_Trolley` | Kejadian | Troli nyelonong bermuatan kardus | Dhanes | M2 | 1 | belum |
| `Prop_TrolleyTrack` | Penanda | Garis jalur dan panah kuning | Dhanes | M2 | 1 | belum |
| `L04.rbxm` | Map | Susunan ruangan | Dhanes | M2 | 1 | belum |
| `Map_L04` | Bangunan | Lorong klinik dengan jalur troli | Dhanes | M2 | 2 | belum |

### L05 Market Day (Ujian)

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Prop_Ambulance` | Kejadian | Ambulans mainan, pintu belakang terpisah, lampu biru | Dhanes | M2 | 1 | belum |
| `Prop_MarketDecor` | Hiasan | Tenda pasar, keranjang buah, lampion | Dhanes | M2 | 3 | belum |
| `L05.rbxm` | Map | Susunan ruangan | Dhanes | M2 | 1 | belum |
| `Map_L05` | Bangunan | Klinik terbuka ke pasar | Dhanes | M2 | 2 | belum |

## Bab 2: City Hospital

### L06 See-Through

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `XRay` | Mesin | Meja biru, lengan lensa, layar dinding terpisah | Alek | M2 | 1 | belum |
| `Prop_ConveyorBelt` | Lingkungan | Satu ruas lantai berjalan, bisa disambung | Alek | M2 | 1 | belum |
| `conveyor_arrows.png` | Gambar | Panah kuning yang bergeser | Alek | M2 | 1 | belum |
| `Prop_CityDecor` | Hiasan | Mesin minuman, tanaman tinggi, papan arah. Dipakai L06 sampai L10 | Alek | M2 | 3 | belum |
| `L06.rbxm` | Map | Susunan ruangan | Alek | M2 | 1 | belum |
| `Map_L06` | Bangunan | Dinding kota, kaca besar | Alek | M2 | 2 | belum |

### L07 Say Goodnight

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Anesthesia` | Mesin | Meja, dua balon gas, corong wajah mainan | Alek | M2 | 1 | belum |
| `OpTable` | Mesin | Meja, lampu cincin, kotak kuning di lantai, pompa penolong terpisah | Alek | M2 | 1 | belum |
| `Prop_SleepBubble` | Efek | Gelembung Zzz tanpa huruf | Alek | M2 | 2 | belum |
| `Prop_JellyBlob` | Efek | Muncratan jeli ungu anggur kecil | Alek | M2 | 2 | belum |
| `Item_ToyDuck`, `Item_ToyKey`, `Item_ToyPhone`, `Item_ToyGlove` | Barang | Benda yang tertelan, satu berkas per benda | Alek | M2 | 2 | belum |
| `Wear_PatientPlaster` | Pasien | Plester besar di perut | Alek | M2 | 2 | belum |
| `L07.rbxm` | Map | Susunan ruangan | Alek | M2 | 1 | belum |
| `Map_L07` | Bangunan | Sayap operasi | Alek | M2 | 2 | belum |

### L08 Wash Your Hands

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `KitRack` | Mesin | Rak tiga tempat dengan siluet kosong | Dhanes | M3 | 1 | belum |
| `Sink` | Mesin | Bak, keran, pipa ke rak | Dhanes | M3 | 1 | belum |
| `Item_KitClean` | Barang | Koper perak bergaris hijau muda, berkilau | Dhanes | M3 | 1 | belum |
| `Item_KitDirty` | Barang | Koper sama, noda selai cokelat dan lalat kartun | Dhanes | M3 | 1 | belum |
| `Tool_Sponge` | Alat peraga | Spons besar di tangan saat `ScrubKit` | Dhanes | M3 | 3 | belum |
| `L08.rbxm` | Map | Susunan ruangan | Dhanes | M3 | 1 | belum |
| `Map_L08` | Bangunan | Sayap operasi dengan ruang cuci | Dhanes | M3 | 2 | belum |

### L09 Clear!

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Defib` | Mesin | Tempat alat + `Defib_Zapper` yang bisa dibawa. Kuning | Dhanes | M3 | 1 | belum |
| `Prop_ShockRing` | Penanda | Lingkaran bahaya 5,6 stud | Dhanes | M3 | 1 | belum |
| `Prop_ToySkeleton` | Efek | Kerangka kartun yang terlihat sebentar | Dhanes | M3 | 2 | belum |
| `Prop_HeartMonitor` | Hiasan | Monitor beroda dengan layar terpisah | Dhanes | M3 | 2 | belum |
| `L09.rbxm` | Map | Susunan ruangan | Dhanes | M3 | 1 | belum |
| `Map_L09` | Bangunan | Ruang gawat kota | Dhanes | M3 | 2 | belum |

### L10 Night Shift (Ujian)

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `FuseBox` | Mesin | Kotak dinding, pintu terpisah, lampu terpisah (`allow_red`) | Alek | M3 | 1 | belum |
| `Prop_HeadTorch` | Efek | Senter kepala dokter saat gelap | Alek | M3 | 2 | belum |
| `Prop_NightDecor` | Hiasan | Jendela malam, hujan, lampu meja | Alek | M3 | 3 | belum |
| `L10.rbxm` | Map | Susunan ruangan | Alek | M3 | 1 | belum |
| `Map_L10` | Bangunan | Rumah sakit kota malam hari | Alek | M3 | 2 | belum |

## Bab 3: Hospital Ship

### L11 Heart to Heart

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `OrganFridge` | Mesin | Kulkas gemuk, pintu terpisah | Alek | M4 | 1 | belum |
| `Item_Heart` | Barang | Hati mainan pink bermata | Alek | M4 | 1 | belum |
| `Item_HeartOld` | Barang | Hati mainan abu-abu retak | Alek | M4 | 2 | belum |
| `Prop_ShipLamp` | Penanda | Lampu gantung yang berayun sebelum lantai miring | Alek | M4 | 1 | belum |
| `Prop_ShipDecor` | Hiasan | Pelampung, tali, jangkar mainan. Dipakai L11 sampai L15 | Alek | M4 | 3 | belum |
| `L11.rbxm` | Map | Susunan ruangan | Alek | M4 | 1 | belum |
| `Map_L11` | Bangunan | Geladak, jendela bundar, laut | Alek | M4 | 2 | belum |

### L12 Sleepwalkers

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `BoosterBlaster` | Mesin | Dudukan + `BoosterBlaster_Horn` yang berputar | Alek | M4 | 1 | belum |
| `Item_SplashBalloon` | Barang | Balon ramuan + bentuk pecah | Alek | M4 | 1 | belum |
| `Wear_NightCap` | Pasien | Topi tidur panjang untuk pasien `Sleepwalk` | Alek | M4 | 2 | belum |
| `L12.rbxm` | Map | Susunan ruangan | Alek | M4 | 1 | belum |
| `Map_L12` | Bangunan | Dek kabin tidur | Alek | M4 | 2 | belum |

### L13 Shake It Up

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Mixer` | Mesin | Pengocok miring, dua corong, isi terpisah | Dhanes | M5 | 1 | belum |
| `Item_PotionGreen` | Barang | Dua bola: lingkaran + bintang | Dhanes | M5 | 1 | belum |
| `Item_PotionPurple` | Barang | Dua bola: lingkaran + persegi | Dhanes | M5 | 1 | belum |
| `Item_PotionOrange` | Barang | Dua bola: bintang + persegi | Dhanes | M5 | 1 | belum |
| `Prop_WaveShadow` | Penanda | Bayangan ombak di lantai | Dhanes | M5 | 1 | belum |
| `L13.rbxm` | Map | Susunan ruangan | Dhanes | M5 | 1 | belum |
| `Map_L13` | Bangunan | Dek terbuka saat badai | Dhanes | M5 | 2 | belum |

### L14 Attraction

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `MRI` | Mesin | Donat raksasa ungu, ujung perak, meja geser | Alek | M5 | 1 | belum |
| `Prop_MagnetArcs` | Efek | Lengkung biru garis magnet | Alek | M5 | 1 | belum |
| `Wear_StuckSpoons` | Pasien | Sendok dan wajan menempel di badan | Alek | M5 | 2 | belum |
| `Prop_MetalJunk` | Hiasan | Wajan, sendok, kaleng yang ikut tertarik | Alek | M5 | 3 | belum |
| `L14.rbxm` | Map | Susunan ruangan | Alek | M5 | 1 | belum |
| `Map_L14` | Bangunan | Ruang mesin kapal | Alek | M5 | 2 | belum |

### L15 Outbreak at Sea (Ujian)

| Nama berkas | Jenis | Isi | Pemilik | Tahap | P | Status |
|---|---|---|---|---|---|---|
| `Prop_OutbreakDecor` | Hiasan | Balon hijau, spanduk bergambar awan, kipas besar | Dhanes | M5 | 3 | belum |
| `L15.rbxm` | Map | Susunan ruangan | Dhanes | M5 | 1 | belum |
| `Map_L15` | Bangunan | Geladak utama, semua mesin | Dhanes | M5 | 2 | belum |

## Gambar UI

PNG di `assets/ui/`, pemilik Dhanes. Ukuran dan pemakaian di [UI](UI.md).

| Nama berkas | Isi | Tahap | P | Status |
|---|---|---|---|---|
| `icons_steps.png` | Ikon tiap langkah dan mesin, sama dengan ikon keset | M1 | 1 | belum |
| `icons_potions.png` | Lingkaran, bintang, persegi, dan gabungannya | M1 | 1 | belum |
| `icons_status.png` | Jam, tidur, awan, petir, magnet, plus tanda seru | M1 | 1 | belum |
| `icons_score.png` | Clipboard, bintang, koin | M1 | 1 | belum |
| `icons_ping.png` | Tangan, sarung tangan, benda, centang | M1 | 1 | belum |
| `icons_buttons.png` | Act, Throw, Dash, High five, roda gigi, X | M0 | 1 | belum |
| `icons_illness.png` | 10 penyakit | M1 | 1 | belum |
| `icons_traits.png` | 8 sifat pasien | M2 | 2 | belum |
| `icons_skills.png` | 15 skill | M4 | 1 | belum |
| `panel_9slice.png` | Panel putih dengan tepi bawah plastik | M0 | 2 | belum |

Barang toko (baju VIP, topi, jejak, kostum Intern) didaftar di [Katalog Produk](../05-Bisnis/Katalog-Produk.md) dan baru dibuat di M4. Suara didaftar di [Audio](Audio.md).

## Lisensi aset luar

Belum ada aset luar. Setiap tambahan ditulis di sini sebelum dikomit:

| Berkas | Sumber (URL) | Pembuat | Lisensi | Diambil tanggal | Diubah apa |
|---|---|---|---|---|---|
