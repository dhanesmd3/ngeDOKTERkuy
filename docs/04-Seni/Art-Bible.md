# Art Bible

Gaya: **Klinik Mainan**. Semua benda terlihat seperti mainan plastik dan kayu yang baru keluar dari kotak: gemuk, membulat, warnanya rata. Angka di sini nilai awal.

Contoh yang sudah jadi: greybox mesin L01 sampai L03 di `assets/blender/`. Cara merender ada di [Pipeline Blender §8](Pipeline-Blender.md#8-pratinjau).

## 1. Tiga uji sebelum aset diterima

| Uji | Cara | Lolos kalau |
|---|---|---|
| **Kecil** | Render `lineup_phone.png` (844 × 390) dari skrip pratinjau | Mesin dikenali tanpa membaca tulisan |
| **Hitam putih** | Ubah gambar itu jadi abu-abu | Mesin masih beda satu sama lain, tiga botol masih beda |
| **Ramai** | Taruh 4 dokter dan 5 pasien di sekitarnya | Mata menemukan pasien dulu, baru mesin |

Aset yang cantik dari dekat tapi gagal uji Kecil dikerjakan ulang.

## 2. Bentuk untuk kamera atas

Kamera turun 58° dengan FOV 35 ([Kontrol dan Kamera §4](../01-Desain/Kontrol-dan-Kamera.md#4-kamera)). Pemain melihat **atap dan sisi depan**. Sisi belakang mesin tidak kelihatan, jadi jangan dimodel.

1. **Satu bentuk besar per mesin.** Lingkaran kuali, busur pintu, tiga botol. Bentuk itu minimal sepertiga lebar mesin.
2. **Warna atap = nama mesin.** Badan bawah krem atau putih, atap memakai warna mesin di §4.
3. **Keset lantai** di depan mesin memakai warna atap, bingkai toska tua, ikon putih. Keset menunjukkan tempat berdiri. `Bed` tidak punya keset karena didatangi dari segala sisi.
4. **Depan mesin menghadap kamera** kalau memungkinkan. Mesin di dinding samping boleh diputar, asal atapnya cukup untuk dikenali.
5. **Sudut tumpul** 0,15 sampai 0,3 stud supaya menangkap cahaya.
6. **Detail terkecil 0,3 stud.** Di bawah itu hilang di HP. Sekrup dan tombol mungil tidak perlu.
7. **Tidak ada tulisan di model.** Teks muncul lewat UI supaya bisa diterjemahkan.
8. **Yang bisa diambil menonjol ke atas** dan warnanya lebih jenuh dari mesinnya.
9. **Tinggi dibatasi.** Benda setinggi `h` menutupi lantai di belakangnya sejauh kira-kira `0,62 × h`.

| Letak | Tinggi maksimum |
|---|---|
| Menempel dinding belakang | 7 stud |
| Dinding samping | 5 stud |
| Tengah ruangan | 3,5 stud, kecuali tiang tipis |
| Dinding depan ruangan, dekat kamera | 1 stud |

## 3. Palet

### Dasar

| Nama | Hex | Dipakai untuk |
|---|---|---|
| Ink | `#143B36` | Garis tepi, bingkai keset, teks |
| Teal | `#17655A` | Latar layar, dinding gelap |
| Mint | `#BFE6DF` | Kain, bantal, tombol kedua |
| Cream | `#FFF4DC` | Badan mesin |
| White | `#FFFFFF` | Kasur, ikon keset |
| Steel | `#C9DDE2` | Logam terang |
| Steel dark | `#7D949A` | Kaki, pipa |
| Wood | `#D9A066` | Gagang, gabus botol |
| Yellow | `#FFD23F` | Tombol utama, sasaran bidik, firasat bahaya, Sabar menengah |
| Green | `#2FAE66` | Berhasil, pulang, Sabar aman |
| Green light | `#A9E5B8` | Langkah selesai |
| Amber | `#FF9F1C` | Aksen hangat, bukan tanda bahaya |
| Warm gray | `#B8ADA3` | Zona salah di task |
| Grape jelly | `#7A3FB0` | Cairan operasi. Sedikit, hilang dalam 1 detik |
| Snot green | `#9BD84A` | Genangan ingus |
| Soap | `#BFE6FF` | Genangan air sabun |
| **Danger red** | `#E3342F` | **Hanya bahaya dan alarm** |

### Merah boleh muncul di sini saja

Sabar di bawah 20%, Tidur di bawah 7 detik, henti jantung, mati lampu, lampu `FuseBox` saat rusak, pasien menuju pintu.

`Defib`, magnet, dan kotak P3K biasanya merah di dunia nyata. Di game ini tidak. Lambang palang merah juga tidak dipakai, dalam warna apa pun.

`export_asset.py` menolak merah di model, kecuali objeknya diberi custom property `allow_red`.

### Ramuan

Bentuk, ikon, dan nama ikut [Mesin](../01-Desain/Mesin.md).

| ID | Hex | Bentuk botol |
|---|---|---|
| `Blue` | `#3D6BFF` | Bulat, lingkaran |
| `Yellow` | `#FFC21A` | Kerucut, bintang |
| `Pink` | `#FF6FB1` | Kotak, persegi |
| `Green` | `#5CCB5F` | Dua bola, lingkaran + bintang |
| `Purple` | `#B57BFF` | Dua bola, lingkaran + persegi |
| `Orange` | `#FF8A3D` | Dua bola, bintang + persegi |

### Empat dokter

| Slot | Baju | Topi | Pola topi dari atas |
|---|---|---|---|
| 1 Blue | `#4D7CFF` | `#2F55C9` | Polos |
| 2 Orange | `#FF8A1C` | `#C85F00` | Satu garis tengah |
| 3 Pink | `#E84393` | `#A81E63` | Titik besar |
| 4 Purple | `#9A62D8` | `#6D3FA8` | Cincin |

- Tiap dokter punya **cincin lantai** warna timnya, jari-jari 1,4 stud. Cincin pemain sendiri berisi panah arah hadap.
- Hijau tidak dipakai sebagai warna tim karena berarti "berhasil".
- Intern: baju putih gading `#F7F4EA`, topi abu `#B9C4CC`.

## 4. Warna atap dan ikon lantai tiap mesin

| ID | Atap | Bentuk besar dari atas | Ikon keset |
|---|---|---|---|
| `Bed` | `#7CCFC2` | Kasur putih, bantal, selimut terlipat | tanpa keset |
| `PotionCabinet` | `#1FA39A` | Tiga botol di petak warnanya | lingkaran, bintang, persegi |
| `ExitDoor` | `#2FAE66` | Busur lebar + karpet panah | panah |
| `PotionMachine` | `#FF9F1C` | Kuali bundar + empat tombol kuning | tiga panah |
| `MopStation` | `#5BC0EB` | Ember bundar berbusa + pel | tetesan air |
| `CastStation` | `#F4C597` | Meja dengan gulungan perban raksasa | gulungan spiral |
| `XRay` | `#2F6FB5` | Meja biru + lengan lensa bundar | tulang |
| `Anesthesia` | `#8F74EA` | Dua balon gas ungu dan kuning | awan tidur |
| `OpTable` | `#EAF4F2` | Meja putih, lampu cincin, kotak kuning di lantai | gunting tumpul |
| `KitRack` | `#A9E5B8` | Tiga koper berdiri | koper |
| `Sink` | `#6DB9D8` | Bak bundar + keran melengkung | gelembung |
| `Defib` | `#FFD23F` | Kotak kuning + dua gagang bulat | petir |
| `FuseBox` | `#4A5A5E` | Kotak abu bergaris kuning, menempel dinding | colokan |
| `OrganFridge` | `#FFB3C6` | Kulkas gemuk + hiasan hati di atap | hati |
| `BoosterBlaster` | `#B6E34A` | Terompet mainan di piringan putar | balon |
| `Mixer` | `#6C7BFF` | Pengocok besar miring + dua corong | dua tetes menyatu |
| `MRI` | `#5B4B8A` | Cincin donat raksasa + ujung perak | magnet tapal kuda |

Ikon keset dibuat sebagai bentuk padat putih. Ikon yang sama dipakai di kartu pasien, jadi pemain mencocokkan gambar dengan gambar.

## 5. Palet per bab

Warna mesin **tidak berubah** antar bab. Yang berubah lantai, dinding, dan cahaya.

| | Bab 1 Clinic | Bab 2 City Hospital | Bab 3 Hospital Ship |
|---|---|---|---|
| Rasa | Pagi, kampung kecil, buatan tangan | Siang, kota, rapi dan mengilap | Sore di laut, kayu dan cat kapal |
| Lantai | `#E8F2F0`, ubin besar | `#EEE8F6`, garis jalur kuning | `#E9D3B0`, papan kayu lebar |
| Aksen lantai | `#CFE3DF` | `#D6CBE8` | `#D9BC90` |
| Dinding | `#17655A` + lis krem | `#5A3B73` + kaca `#BFE6FF` | `#1F5F8F` + lis putih |
| Di luar ruangan | Rumput `#8FD18A` | Jalan `#6B7A86` | Laut `#2C8FC9` |
| Hiasan | Pot bunga, papan tulis, kipas | Mesin minuman, papan arah, tanaman tinggi | Pelampung, tali, jendela bundar |

- Lantai selalu lebih terang dari mesin dan tidak bercorak ramai.
- Pelampung kapal memakai oranye dan putih.
- Level Ujian (L05, L10, L15) mendapat hiasan khusus: pasar, malam, badai. Warna dasarnya tetap milik bab itu.

## 6. Cahaya

| Hal | Nilai awal |
|---|---|
| Matahari | Satu, hangat, dari kiri atas layar. Bayangan lembut jatuh ke kanan |
| Cahaya sekitar | Terang. Bagian tergelap ruangan tidak lebih gelap dari 55% lantai |
| Lampu tambahan | Paling banyak 6 titik per map, tanpa bayangan |
| Bayangan kontak | Lingkaran gelap tembus pandang di bawah barang yang dilempar. Wajib, supaya tinggi benda terbaca |
| Efek akhir | Warna sedikit lebih jenuh. Tidak ada kabut, bintik film, atau blur |
| Mati lampu | Latar biru tua `#0A2A26`, tiap dokter membawa lingkaran cahaya 12 stud. Tidak pernah gelap total |

Bayangan matahari tidak boleh jadi satu-satunya tanda tinggi atau bahaya, karena pemain HP bisa memakai kualitas grafis rendah.

## 7. Material

- Satu material polos untuk semua. Warna dari vertex color, tanpa tekstur. Alasannya di [Pipeline Blender §4](Pipeline-Blender.md#4-warna).
- `SmoothPlastic` di Studio. Kilap tipis hanya untuk logam, cairan, dan lantai basah.
- Tekstur gambar hanya untuk wajah pasien dan garis lantai berjalan. Paling besar 512 × 512.
- Kaca dibuat dari biru muda padat. Benda tembus pandang berat di HP dan susah dibaca dari atas.

## 8. Pasien

Isi karakternya ada di [Pasien dan Penyakit §9](../01-Desain/Pasien-dan-Penyakit.md#9-karakter-pasien). Di sini cara menggambarnya.

| Hal | Ukuran awal |
|---|---|
| Tinggi | 4,6 stud (dokter ±5) |
| Kepala | 1,9 stud, sekitar 40% tinggi badan. Dari atas, kepala adalah wajah karakter |
| Badan | Kacang gemuk 2,2 × 1,6 stud, baju pasien biru muda `#A9DCEC` |
| Tangan dan kaki | Pendek, ujung bulat, tanpa jari |
| Topi atau rambut | Minimal 1,3 kali lebar kepala. Ini pembeda utama dari atas |
| Wajah | Di bagian atas depan kepala, sedikit menghadap langit supaya terlihat kamera |

Wajah: `Calm`, `Impatient`, `Angry`, `Scream`, `Sleep`, `Dizzy`, `Happy`. Mata bulat besar, garis tebal `#3A2218`.

### Keluarga Bob

Statusnya cadangan. Bentuk mereka jadi acuan proporsi:

| Nama | Kulit | Topi | Skala badan | Siluet dari atas |
|---|---|---|---|---|
| Mr. Bob | `#F2C39B` | Toska `#35B0A0` | 1 | Lingkaran dengan pucuk rajut |
| Mrs. Bob | `#E0A57C` | Pink `#FF7FA8` | 1 | Sanggul besar + topi lebar |
| Bob Junior | `#F7D3B0` | Oranye `#FF9F1C` | 0,75 | Topi baling-baling |
| Grandpa Bob | `#E8B48F` | Abu `#B9C4CC` | 0,9 | Topi datar, alis menonjol keluar |
| Uncle Bob | `#C98D62` | Biru ungu `#6C7BFF` | lebar 1,2 | Badan lebih lebar dari topi |
| Bob Twins | `#F2C39B` | Ungu `#9A62D8` | 0,9 | Dua topi bulu sama persis |

Penyakit terlihat dari gerak dan benda di badan, bukan luka: lengan mi, hidung pink, sendok menempel. Bagian dalam perut adalah ruang jeli ungu anggur polos berisi mainan.

Jantung donor berbentuk hati mainan warna pink `#FF6FA3` dengan mata dan mulut. Jantung lama abu-abu dan retak seperti mainan.

## 9. Bahasa gerak

| Kejadian | Gerak |
|---|---|
| Mesin dipakai | Memantul 6%, 0,15 detik |
| Berhasil | Memantul + bintang kuning |
| Butuh perhatian | Mengangguk pelan 1 kali per detik. Tidak berkedip cepat |
| Benda dilempar | Berputar, memanjang 15% searah terbang, gepeng saat mendarat |
| Pasien panik | Kaki berputar seperti roda, tangan di atas kepala |

Bagian yang bergerak dibuat sebagai mesh terpisah dengan pivot di engselnya, contohnya `ExitDoor_LeafL`.

## 10. Larangan

1. Merah di luar daftar §3.
2. Darah dalam bentuk apa pun, noda di baju atau lantai, luka, organ realistis. Jeli ungu tidak menggenang.
3. Pil, kapsul, permen obat, suntikan berjarum, tetesan infus, label resep, nama atau merek obat, palang merah.
4. Pasien mati, peti, batu nisan, kain menutup wajah.
5. Kemiripan dengan General Practice: denah, karakter, kombinasi warna layar, ikon, atau nama. Jangan membuka tangkapan layarnya sambil membuat model. Kalau dua orang yang kenal game itu menyebut namanya saat melihat aset kita, ubah aset itu.
6. Bentuk mirip senjata. `BoosterBlaster` adalah terompet.
7. Model atau tekstur dari orang lain tanpa catatan lisensi di [Daftar Aset](Daftar-Aset.md).
