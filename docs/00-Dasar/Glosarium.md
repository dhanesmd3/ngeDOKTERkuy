# Glosarium

Satu hal, satu nama. Pakai kolom **Di kode** untuk nama tipe, field, dan ID. Pakai kolom **Istilah** di dokumen. ID mesin, penyakit, dan level ditetapkan [Kontrak Inti](Kontrak-Inti.md). Nama bertanda (usul) menjadi final saat masuk `src/shared/Types.luau`.

## 1. Orang

| Istilah | Di kode | Arti |
|---|---|---|
| Dokter | `Doctor` (usul) | Karakter yang dimainkan pemain atau bot |
| Pemain | `Player` | Orang sungguhan. Dipakai saat bicara akun, data, dan jumlah pemain |
| Intern, Dokter Magang | `Intern` | Bot penolong untuk solo |
| Pasien | `Patient` | Karakter yang harus disembuhkan |
| Pesta | `Party` | 1 sampai 4 pemain yang masuk level bersama |
| Pemimpin pesta | `leaderUserId` | Pemain yang memilih level. Dia harus sudah membukanya |
| Anggota | `partyUserIds` | Semua orang di pesta |

## 2. Tempat

| Istilah | Di kode | Arti |
|---|---|---|
| Lobby | place `Lobby` | Tempat berkumpul, memilih level, dan latihan |
| Rumah sakit | place `Hospital` | Tempat semua level dimainkan |
| Pad pesta | `PartyPad` (usul) | Lingkaran di Lobby tempat pesta berkumpul |
| Papan level | `LevelBoard` (usul) | Papan berisi 15 level, bintang, dan syarat buka |
| Ruang latihan lempar | `ThrowRange` (usul) | Area Lobby untuk mencoba lempar tanpa hukuman |
| Pintu Pulang | `ExitDoor` | Tujuan pasien sembuh, sekaligus tujuan pasien kabur |
| Pintu datang | `Entrance` (usul) | Tempat pasien baru muncul |
| Bab | `chapter` | Kelompok 5 level. 1 Clinic, 2 City Hospital, 3 Hospital Ship |
| Ujian | `isExam` (usul) | Level terakhir tiap bab: L05, L10, L15 |

## 3. Ronde

| Istilah | Di kode | Arti |
|---|---|---|
| Level | `levelId` | Satu susunan ruangan, pasien, dan kejadian. `L01` sampai `L15` |
| Ronde | `Round` | Satu kali memainkan sebuah level |
| Koin ronde | `roundCoins` (usul) | Nilai bersama di ronde berjalan. Menentukan bintang. Di layar: "Shift score" |
| Coins | `coins` (usul) | Dompet satu pemain yang tersimpan. Untuk skill dan kosmetik |
| Bintang | `stars` | Nilai 0 sampai 3 dari koin ronde |
| Ambang bintang | `starCoins` | Koin untuk 1, 2, dan 3 bintang, dipisah untuk 1 sampai 4 pemain |
| Beruntun | `streak` (usul) | Jumlah pasien sembuh berturut-turut tanpa ada yang hilang |
| Tenaga tim | `crewPower` (usul) | Jumlah pemain, dengan Intern dihitung 0,6 |
| Kejadian | `Event` | Kekacauan yang dimulai pengatur, mis. mati lampu |
| Akibat | `Consequence` (usul) | Kekacauan yang lahir dari ulah pemain atau pasien, mis. pasien kabur |
| Panas | `heat` (usul) | Ukuran seberapa ramai ruangan sekarang |
| Anggaran chaos | `chaosBudget` (usul) | Jatah kejadian satu ronde |

## 4. Pasien

| Istilah | Di kode | Arti |
|---|---|---|
| Sabar | `patience` (usul) | Sisa waktu sebelum pasien pergi |
| Tidur | `sleep` (usul) | Sisa waktu bius sebelum pasien bangun |
| Kartu pasien | `PatientCard` (usul) | Kotak HUD berisi wajah, langkah berikutnya, dan Sabar |
| Periksa | `Checkup` | Task yang membuka nama penyakit |
| Langkah | `Step` (usul) | Satu tindakan yang harus dilakukan berurutan |
| Kabur | `Runaway` (usul) | Pasien lari di ruangan |
| Hilang | `Lost` (usul) | Pasien pergi sebelum sembuh. Di game: "transferred to another hospital" |
| Pulang | `Discharged` (usul) | Pasien sembuh dan melewati Pintu Pulang |
| Tertular | `infected` (usul) | Pasien mendapat langkah tambahan `Potion` karena bersin |
| Henti jantung | `CardiacArrest` | Kejadian darurat 24 detik |
| Sifat | `Trait` (usul) | Kebiasaan unik pasien, mis. `Ticklish` |

### Langkah pengobatan

| Istilah | Di kode | Dikerjakan di |
|---|---|---|
| Minum ramuan | `Potion` | Tempat pasien berbaring, dengan ramuan yang cocok |
| Gips | `Cast` | `CastStation` |
| Rontgen | `XRay` | `XRay` |
| Bius | `Anesthesia` | `Anesthesia` |
| Operasi | `Surgery` | `OpTable` |
| Tembak balon ramuan | `Booster` | `BoosterBlaster` |
| Pindai magnet | `MRI` | `MRI` |

### Penyakit

| Istilah | Di kode | Nama di game |
|---|---|---|
| Sakit perut | `Tummy` | Grumbly Tummy |
| Flu | `Flu` | Sneezy Flu |
| Patah tulang | `BrokenBone` | Noodle Arm |
| Sakit misterius | `Mystery` | Mystery Pain |
| Tertelan benda | `Swallowed` | Swallowed Something |
| Usus buntu | `Appendix` | Angry Appendix |
| Ganti jantung | `HeartSwap` | Broken Heart |
| Jalan tidur | `Sleepwalk` | Sleepwalker |
| Sakit dobel | `Combo` | Double Trouble |
| Kena magnet | `Magnetitis` | Magnetitis |

## 5. Mesin dan task

| Istilah | Di kode | Task |
|---|---|---|
| Ranjang | `Bed` | `Checkup` |
| Lemari ramuan | `PotionCabinet` | tanpa task |
| Pintu Pulang | `ExitDoor` | tanpa task |
| Mesin ramuan | `PotionMachine` | `PotionRecipe` |
| Tempat pel | `MopStation` | tanpa overlay |
| Meja gips | `CastStation` | `CastWrap` |
| Rontgen | `XRay` | `XRayScan` |
| Mesin gas ngantuk | `Anesthesia` | `GasDial` |
| Meja operasi | `OpTable` | `Surgery`, dibantu `AirPump` |
| Rak kit | `KitRack` | tanpa task |
| Wastafel | `Sink` | `ScrubKit` |
| Alat kejut | `Defib` | `Shock` |
| Kotak sekring | `FuseBox` | `WireMatch` |
| Kulkas organ | `OrganFridge` | tanpa task |
| Meriam balon | `BoosterBlaster` | tanpa overlay |
| Pencampur | `Mixer` | `MixShake` |
| Magnet MRI | `MRI` | `MagnetHold` |

Kata lain:

| Istilah | Di kode | Arti |
|---|---|---|
| Mesin | `Machine` | Semua benda tetap yang bisa dipakai, termasuk ranjang dan pintu |
| Task | `Task` | Permainan kecil 2 sampai 10 detik di sebuah mesin |
| Zona hijau | `goodZone` (usul) | Bagian yang benar pada task berbasis waktu |
| Penolong | `helper` (usul) | Pemain kedua di mesin yang sama |
| Terkunci | `inUse` (usul) | Mesin sedang dikerjakan seseorang |

## 6. Barang

| Istilah | Di kode | Arti |
|---|---|---|
| Barang | `Item` | Semua benda yang bisa dipegang selain pasien |
| Ramuan | `Potion` | Botol berwarna. Tidak pernah disebut pil atau suntikan |
| Ramuan campuran | `MixedPotion` (usul) | Hasil `Mixer` |
| Kit steril | `Kit` (usul) | Alat operasi bersih |
| Kit kotor | `DirtyKit` (usul) | Kit setelah satu operasi |
| Jantung donor | `DonorHeart` (usul) | Jantung kartun dari `OrganFridge` |
| Pel | `Mop` (usul) | Pembersih genangan, satu per tempat pel |
| Alat kejut | `Paddles` (usul) | Bagian `Defib` yang dibawa ke pasien |
| Logam | tag `Metal` (usul) | Benda yang ditarik `MRI` |

## 7. Aksi

| Istilah | Di kode | Arti |
|---|---|---|
| Aksi | `Act` | Satu tombol untuk ambil, taruh, pakai, dan tangkap |
| Lempar | `Throw` | Melepas benda ke arah hadap dengan bantuan bidik |
| Bantuan bidik | `aimAssist` (usul) | Membelokkan lemparan ke tujuan dalam ±24° |
| Lari sekejap | `Dash` | Dorongan 0,16 detik |
| Tos | `HighFive` (usul) | Dua dokter mendapat lari kencang sebentar |
| Ping | `Ping` (usul) | Pesan ikon di dunia, dipilih dari roda |
| Emote | `Emote` (usul) | Gaya pendek tanpa pengaruh permainan |
| Terpeleset | `Slip` (usul) | Hilang kendali 0,8 detik dan barang terlempar |
| Tumbang | `Knocked` (usul) | Hilang kendali karena bersin, troli, atau kesetrum |
| Genangan | `Puddle` (usul) | Lantai licin: ingus hijau atau air sabun |
| Jeli | `Jelly` (usul) | Cairan operasi ungu anggur. Tidak pernah menggenang |

## 8. Kata yang tidak dipakai

| Hindari | Pakai | Alasan |
|---|---|---|
| obat, pil, permen, suntikan | ramuan, balon ramuan | Aturan konten kontrak §13 |
| darah | jeli ungu | Aturan konten kontrak §13 |
| XP, level dokter | bintang, Coins | Progres akun hanya dua |
| mati, meninggal | pindah rumah sakit, hilang | Gagal itu lucu |
| stasiun | mesin | Nama lama dari prototipe |
| party untuk pasien gelombang | rombongan | "Pesta" sudah berarti kelompok pemain |
| shift | ronde atau level | Nama lama dari prototipe. Pengecualian: teks layar "Shift score" |
| skor | koin ronde | Bintang dihitung dari koin |
