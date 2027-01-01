# Gameplay Inti

Semua angka di sini nilai awal dari prototipe web (1 satuan ≈ 3,3 stud) dan tinggal di `src/shared/Tuning.luau`. Angka dasar kontrak ada di [Kontrak Inti §5](../00-Dasar/Kontrak-Inti.md#5-ukuran-dan-angka-awal).

## 1. Loop

| Skala | Yang dilakukan | Yang dirasakan |
|---|---|---|
| **5 detik** | Lihat kartu pasien → ambil benda → lempar atau antar → satu task pendek | "Kena!" |
| **1 menit** | Satu pasien dari ranjang sampai pulang, sambil dua pasien lain memburuk | "Kamu itu, aku ini" |
| **1 level** | Pasien pertama aman → kekacauan baru muncul → 60 detik terakhir penuh | "Sedikit lagi bintang tiga" |
| **Antar sesi** | Bintang → level baru → mesin baru. Coins → baju dan skill | "Besok lanjut Bab 2" |

Bentuk satu ronde:

| Bagian ronde | Isi |
|---|---|
| 0 sampai 15% | Pasien pertama aman. Tidak ada kejadian terjadwal |
| 15 sampai 60% | Pasien bertumpuk. Kejadian datang satu per satu |
| 60 sampai 90% | Puncak. Batas kejadian bersamaan boleh terpakai penuh |
| 15 detik terakhir | Tidak ada kejadian baru. Musik cepat, jam membesar |

## 2. Yang bisa dipegang

Satu dokter memegang **satu** benda. Tidak ada tas.

| Benda | Diambil dari | Dipakai di | Kalau di lantai |
|---|---|---|---|
| Pasien | Ranjang, mesin, lantai, atau saat kabur | Mesin langkah berikutnya, `ExitDoor` | Sabar tetap berkurang |
| Ramuan | `PotionCabinet`, `PotionMachine`, `Mixer` | Pasien yang butuh warna itu, `Mixer` | Hilang setelah 45 detik |
| Kit steril | `KitRack` | `OpTable`, kembali ke `KitRack` | Tetap ada dan tetap steril |
| Kit kotor | `OpTable` setelah operasi | `Sink` | Tetap ada |
| Jantung donor | `OrganFridge` | `OpTable` dengan pasien `HeartSwap` | Hilang setelah 45 detik |
| Pel | `MopStation` | Genangan | Tetap ada |
| Alat kejut | `Defib` | Pasien henti jantung | Tetap ada |

Kit yang jatuh tidak menjadi kotor. Lemparan meleset sudah membuang waktu, jadi tidak perlu dihukum dua kali.

## 3. Pegang, taruh, lempar, tangkap

### Pegang dan taruh

1. Tekan Aksi menghadap benda atau mesin. Server memeriksa jarak: mesin maksimal 8,5 stud, pasien dan barang maksimal 10 stud dari posisi menurut server.
2. Benda menempel di depan dada, di ketinggian 3,5 stud. Pasien digendong di atas kepala supaya jalan di depan tetap kelihatan.
3. Aksi di mesin yang cocok = benda pindah ke mesin.
4. Aksi di mesin yang tidak cocok = benda tetap di tangan, muncul satu kalimat alasan.
5. Aksi saat tidak ada tujuan = tidak terjadi apa-apa. Benda tidak jatuh. Untuk melepas, pakai Lempar.

### Lempar

Barang dilempar dengan salah satu dari dua gaya. Gayanya dipilih acak saat barang diambil, jadi busur yang terlihat sebelum melempar sudah benar.

| Hal | Ayun Bawah (`Under`) | Lempar Atas (`Over`) | Pasien |
|---|---|---|---|
| Gerak | Jongkok, lalu mengayun ke atas | Dari belakang kepala, badan membungkuk | Belum dibuat (A-03) |
| Ancang-ancang sesudah tombol | 0,3 detik | 0,27 detik | belum ditentukan |
| Kecepatan datar | 20 stud/detik | 36 stud/detik | 28 stud/detik |
| Waktu terbang | 0,5 sampai 1 detik, ikut jarak | 0,3 sampai 0,8 detik, ikut jarak | 0,77 detik |
| Jarak tanpa tujuan | 14 stud | 18 stud | ikut kecepatan |
| Gravitasi khusus lemparan | 46 stud/detik² | 46 stud/detik² | 46 stud/detik² |
| Jarak bantuan bidik | 4,5 sampai 28 stud | 4,5 sampai 28 stud | 4,5 sampai 28 stud |

Server menghitung busur dari angka di atas. Jangan memakai fisika bebas Roblox untuk benda yang memengaruhi koin, karena hasilnya bisa berbeda di tiap layar. Client boleh menambah jejak, debu, dan gepeng.

**Jatuh, memantul, terguling.** `src/sharedClient/Tumble.luau` menghitung seluruh jalan benda dari tangan sampai diam: kepala, perut, kaki, dan tangan boneka masing-masing bisa membentur lantai, pagar, dan perabot. Ini hitungan sendiri, bukan fisika Roblox, jadi server menentukan titik berhentinya dan semua layar menampilkan jatuh yang sama. Putaran awalnya sedikit acak supaya tidak ada jatuh yang sama persis. Kasur meredam, jadi benda yang dibidik ke ranjang tetap di ranjang. Angkanya di `Tuning.Throw.fall`.

### Bantuan bidik

Saat Lempar ditekan, server mencari tujuan dalam ±24° dari arah hadap:

1. Kumpulkan **mesin yang mau menerima** benda itu sekarang. Contoh: ramuan biru hanya menganggap pasien yang sudah diperiksa dan butuh biru.
2. Kumpulkan **teman yang bisa menangkap**: tangan kosong, tidak sedang task, tidak tumbang.
3. Pilih yang sudutnya paling dekat dengan arah hadap. Kalau selisihnya kurang dari 4°, teman menang.
4. Belokkan arah dan sesuaikan kecepatan datar supaya jatuh tepat di tujuan.
5. Tidak ada tujuan = lempar lurus sejauh kecepatan biasa.

Teman yang bergerak dibidik ke posisi perkiraan saat benda sampai, maksimal 6 stud dari posisi sekarang. Tujuan yang akan dipilih diberi lingkaran kuning **sebelum** tombol ditekan, jadi pemain belajar mempercayainya.

### Tangkapan teman

- Syarat: tangan kosong, tidak sedang task, tidak tumbang, benda berada di bawah 7 stud dari lantai dan dalam 2,8 stud dari badan.
- Penangkap tidak perlu menekan apa pun.
- Pelempar tidak bisa menangkap lemparannya sendiri.
- Menangkap **pasien** mendorong penangkap mundur 3 stud. Lucu, tanpa kehilangan kendali.
- Teman yang tangannya penuh kena "Bonk!": kepala mengangguk dan benda memantul jatuh. Tidak ada hukuman.
- Kalau dua teman sama-sama bisa, yang terdekat dengan benda menang. Seri dipilih dari `UserId` terkecil supaya hasilnya tetap.

### Jatuh

| Kejadian | Hasil |
|---|---|
| Barang mendarat di mesin yang menerimanya | Sama seperti ditaruh |
| Ramuan salah mendarat di pasien | Diminum. Hukuman salah ramuan berlaku |
| Barang jatuh ke lantai | Tergeletak. Tidak pecah |
| Pasien mendarat di ranjang atau mesin kosong yang cocok | Terpasang, tulisan "Nice throw!" |
| Pasien jatuh ke lantai | Suara "krek" kartun, Sabar −5. Pasien bius juga kehilangan 4 detik Tidur |
| Benda jatuh di dalam mesin atau dinding | Digeser ke titik lantai kosong terdekat |

## 4. Prioritas tombol Aksi

Masalah yang dipecahkan: di ruangan penuh, tombol Aksi sering mengambil benda yang salah.

**Aturan pertama: mesin yang tepat di depan pemain menang**, asalkan mesin itu punya aksi yang sah sekarang.

Urutan pencarian dari server dan client memakai fungsi yang sama:

1. **Garis depan.** Tarik garis dari badan ke arah hadap, sejauh 4,5 stud. Mesin pertama yang tersentuh dan punya aksi sah menjadi target. Kalau pasien kabur atau pasien di lantai berada di garis itu **sebelum** mesin, pasien itu yang menang.
2. **Pasien dekat.** Tangan kosong dan ada pasien di lantai atau sedang kabur dalam 5,8 stud. Pilih yang terdekat.
3. **Barang dekat.** Tangan kosong dan ada barang di lantai dalam 3 stud dari titik 1,6 stud di depan badan.
4. **Mesin dekat.** Mesin dengan aksi sah yang tepinya paling dekat, maksimal 3,5 stud dari titik depan.
5. **Tidak ada yang sah.** Kalau langkah 1 menemukan mesin tanpa aksi sah, tampilkan alasannya. Selain itu diam.

Target yang dipilih selalu diberi garis tepi putih dan label pendek. Label sama dengan hasil tombol, mis. "Give Blue potion". Target lama dipertahankan selama selisih jarak kurang dari 0,5 stud supaya sorotan tidak berkedip.

Uji wajib (R-03):

| Keadaan | Target yang benar |
|---|---|
| Menghadap ranjang berisi pasien, ada ramuan di lantai dekat kaki | Pasien di ranjang |
| Menghadap `FuseBox` saat listrik menyala, ada kit di lantai dekat kaki | Kit |
| Memegang ramuan biru, menghadap pasien yang butuh biru, `Mixer` di samping | Pasien |
| Pasien kabur lewat di antara pemain dan mesin | Pasien kabur |
| Pasien kabur lewat di belakang punggung, menghadap mesin yang sah | Mesin |
| Memegang pasien sembuh, menghadap dinding dekat `ExitDoor` | `ExitDoor` |

### Arti Aksi di mesin berisi pasien

Diperiksa dari atas. Baris pertama yang cocok dijalankan.

| Tangan | Keadaan pasien | Hasil |
|---|---|---|
| Alat kejut | Henti jantung | Mulai `Shock` |
| Apa pun selain alat kejut | Henti jantung | Pesan "Get the Zapper!" |
| Kosong | Sedang dioperasi teman, tempat penolong kosong | Mulai `AirPump` |
| Apa pun | Sedang dikerjakan teman | Pesan "Dr. … is on it" |
| Barang yang cocok | Butuh barang itu | Barang diberikan |
| Kosong | Langkah berikutnya dikerjakan di mesin ini | Mulai task |
| Kosong | Langkah berikutnya di tempat lain | Angkat pasien |

## 5. Gerak dan kontak

| Aksi | Aturan | Nilai awal |
|---|---|---|
| Jalan | Percepatan cepat supaya terasa tajam | 18 stud/detik, 90% kecepatan dalam 0,18 detik |
| Bawa pasien | Lebih lambat dan badan condong | 15 stud/detik |
| Dash | Satu dorongan ke arah gerak. Bisa sambil memegang apa pun | 33 stud/detik selama 0,16 detik, jeda 0,6 detik |
| Tos | Lihat di bawah | Lari ×1,3 selama 8 detik, jeda 14 detik |
| Terpeleset | Menginjak genangan dengan kecepatan di atas 6,6 stud/detik | Hilang kendali 0,8 detik, meluncur 20 stud/detik |
| Tumbang | Bersin, troli, atau kesetrum | 0,6 / 1,0 / 1,3 detik |

Dokter tidak bertabrakan dengan dokter lain. Kalau bertabrakan, orang iseng bisa menutup pintu mesin.

**Tos.** Tekan sebentar tombol Tos. Tangan terangkat 0,9 detik. Kalau teman dalam 6,6 stud juga mengangkat tangan, dua-duanya dapat lari kencang dan suara tepuk besar. Intern selalu membalas kalau dia tidak sibuk. Tos bisa dilakukan sambil memegang benda, tapi tidak sambil task. Tos yang gagal punya animasi canggung menggaruk kepala.

**Terpeleset.** Benda di tangan terlempar ke arah gerak. Genangannya hilang karena sudah terinjak. Dokter yang memegang pel kebal. Setelah terpeleset ada kebal 1,5 detik supaya tidak beruntun.

**Kebal.** Setelah tumbang karena sebab apa pun, dokter kebal tumbang selama 1,5 detik.

## 6. Kerja sama tanpa chat

Chat di Roblox dibatasi umur, jadi semua informasi penting harus bisa dikirim tanpa mengetik.

### Roda ping

Tahan tombol Tos 0,25 detik. Muncul roda 4 pilihan di sekitar jari atau kursor. Geser ke pilihan, lalu lepas. Lepas di tengah = batal.

| Arah | Ping | Arti | Di dunia |
|---|---|---|---|
| Atas | **Help here!** | Butuh orang di sini | Ikon tangan di mesin atau tempat berdiri |
| Kanan | **Throw it to me!** | Aku siap menangkap | Ikon sarung tangan di atas kepala. Bantuan bidik ke pemain ini melebar jadi ±32° selama 4 detik |
| Bawah | **Need this!** | Butuh benda untuk mesin atau pasien ini | Ikon benda yang kurang, dipilih otomatis: ramuan warna tertentu, kit, jantung, alat kejut |
| Kiri | **On it!** | Aku yang kerjakan | Ikon centang di target selama 6 detik |

Aturan ping:

- Target ping = target tombol Aksi saat roda dibuka. Tanpa target, ping menempel di pemain.
- Ping terlihat di dunia 4 detik, di tepi layar kalau targetnya di luar kamera, dan punya suara pendek yang berbeda.
- Batas: 1 ping per detik dan 3 ping per 6 detik per pemain. Kelebihan diabaikan diam-diam.
- Pemain tetap bisa jalan saat roda terbuka.
- "Need this!" yang tidak menemukan kebutuhan berubah menjadi "Help here!".
- Saat task terbuka, roda tetap bisa dipakai. Ini penting untuk operator `Surgery` yang butuh pemompa.

### Panggilan otomatis

Game memanggil sendiri untuk hal yang sering dilupakan. Panggilan otomatis tidak memakai jatah ping.

| Pemicu | Panggilan |
|---|---|
| Tidur pasien operasi di bawah 15 detik dan belum ada penolong | "Air pump!" di `OpTable` |
| Kit steril habis dan ada kit kotor | Ikon tetesan di `Sink` |
| Pasien henti jantung belum ditolong 5 detik | Panah besar ke `Defib` |
| Pasien kabur menuju pintu | Panah bergerak ke pasien |

### Emote

Emote tersedia di Lobby dan layar hasil lewat roda yang sama. Empat emote awal gratis: Wave, Dance, Facepalm, Bow. Selama ronde roda berisi ping supaya tidak salah pilih.

## 7. Peran alami

Tidak ada pilihan peran. Tabel ini dipakai untuk memeriksa apakah denah dan jumlah pasien memberi kerjaan untuk semua.

| Jumlah | Pembagian yang diharapkan | Yang harus dijaga desainer |
|---|---|---|
| **1 + Intern** | Pemain memeriksa dan mengerjakan task. Intern mengantar dan membuat ramuan | Tidak ada langkah yang butuh dua orang sungguhan |
| **1 tanpa Intern** | Pemain melempar pasien dan barang untuk menghemat jalan | Jarak datang pasien ikut pengali 1,0 |
| **2** | Satu di sisi ranjang, satu di sisi mesin. Bertukar lewat lempar | Ada garis lempar bebas antara dua sisi |
| **3** | Pemeriksa, pengantar, operator | Pengantar punya kerjaan saat operator sibuk: pel, cuci, pulang |
| **4** | Dua pasang yang saling memotong jalan | Lorong utama selebar 10 stud, minimal dua `OpTable` mulai L08 |

Tanda ada orang menganggur: tidak ada input aksi selama 8 detik padahal ada pasien. Catat di analytics uji. Kalau sering terjadi, tambah pasien atau pecah pekerjaan, jangan tambah kejadian.

## 8. Task bersama

| Task | Orang pertama | Orang kedua | Untungnya |
|---|---|---|---|
| `Surgery` | Mengoperasi | `AirPump` | Tidur +4 detik per pompa pas |
| `CastWrap` | Memutar perban | Memegang tangan pasien | Putaran yang dibutuhkan turun dari 3 ke 2 |
| `ScrubKit` | Menggosok | Menggosok kit kedua di wastafel yang sama | Dua kit selesai bersamaan |
| `BoosterBlaster` | Menembak | Memegang pasien yang jalan tidur | Target diam |
| `MagnetHold` | Menahan tombol | Mengamankan barang logam | Tidak ada barang terbang |

Detail tiap task ada di [Mesin](Mesin.md). Semua task selesai oleh satu orang; orang kedua hanya mempercepat atau mengamankan.

## 9. Kasus tepi

### Mesin

| Kasus | Aturan |
|---|---|
| Dua pemain menekan mesin kosong di saat yang sama | Permintaan yang diproses server lebih dulu menang. Yang lain melihat "Dr. … is on it" |
| Pemain menutup task | Mesin langsung bebas. Task biasa mulai dari awal. Fase `Surgery` yang sudah selesai tetap tersimpan |
| Pemain task terlempar atau tumbang | Sama seperti menutup task |
| Listrik mati saat task di mesin listrik | Task tertutup tanpa hukuman |
| Pasien kena henti jantung saat dikerjakan | Tidak bisa terjadi. Kejadian memilih pasien yang tidak sedang dikerjakan |
| Pasien di mesin yang salah | Boleh hanya untuk `Bed`. Mesin lain menolak pasien yang langkahnya bukan di situ |
| Pasien selesai langkah dan masih di mesin | Tetap di sana, menghalangi mesin, Sabar berjalan |
| Semua ranjang penuh | Pasien baru menunggu di pintu datang, paling banyak 2, Sabar belum berjalan |
| Task selesai menurut client tapi terlalu cepat | Server menolak dan membuka ulang task. Waktu minimum ada di Mesin |

### Pemain

| Kasus | Aturan |
|---|---|
| Keluar saat memegang pasien | Pasien turun pelan ke lantai di tempat itu. Sabar tidak dikurangi |
| Keluar saat memegang barang | Barang jatuh di tempat |
| Keluar saat mengerjakan task | Mesin bebas, fase operasi tersimpan |
| Pemimpin keluar | Ronde lanjut. Pemimpin baru = pemain yang paling lama di server. Hak buka level diperiksa lagi untuk level berikutnya |
| Tinggal satu pemain | Setelah 10 detik Intern masuk, kalau `botEnabled` bernilai benar |
| Semua keluar | Ronde dibuang tanpa hadiah |
| Diam 45 detik | Ikon "Zzz" di atas kepala. Tenaga tim tidak menghitung pemain ini sampai dia bergerak |
| Diam atau tidak ikut bekerja sepanjang ronde | Syarat hadiah ada di [Skor dan Progresi](Skor-dan-Progresi.md) |

Tidak ada masuk ulang di tengah ronde pada versi pertama.

### Pasien dan barang

| Kasus | Aturan |
|---|---|
| Ronde selesai saat pasien digendong ke pintu | Tidak dihitung. Tidak ada denda |
| Sabar habis saat digendong | Pasien melepaskan diri dan kabur. Di L01 dia langsung berjalan pulang |
| Tidur habis saat digendong atau terbang | Digendong: langsung bangun. Terbang: tunggu mendarat, lalu bangun |
| Pasien kabur dilempar | Boleh. Dia mendarat di ranjang dan diam lagi |
| Pasien sembuh dilempar ke `ExitDoor` | Diterima dan dibayar penuh |
| Pasien belum sembuh dibawa ke `ExitDoor` | Pintu menolak dan menyebut langkah berikutnya |
| Dua pemain menekan Aksi pada pasien yang sama | Yang pertama diproses server mendapatkannya |
| Barang di lantai lebih dari 24 | Hapus ramuan paling tua dulu. Kit, pel, dan alat kejut tidak pernah dihapus |
| Barang keluar dari batas ruangan | Kembali ke titik lantai kosong terdekat. Kit, pel, dan alat kejut kembali ke tempat asal setelah 3 detik |

## 10. Umpan balik wajib

| Momen | Visual | Suara | Getar HP/gamepad |
|---|---|---|---|
| Ambil dan taruh | Benda memantul kecil | "Pop" naik, "tup" turun | tidak ada |
| Lempar | Jejak putih pendek | "Whoosh" | ringan |
| Tangkapan | Kilau kuning, "Nice catch!" | Sarung tangan "plok" | ringan |
| Langkah selesai | Centang di kartu pasien | Dua nada naik | ringan |
| Salah | Panel goyang, wajah pasien kaget | Nada turun lucu | sedang |
| Bahaya baru | Bingkai merah + ikon + tulisan | Suara khusus tiap kejadian | kuat, sekali |
| Pasien pulang | Angka + ikon clipboard terbang ke "Shift score" | Mesin kasir | ringan |

Urutan suara kalau bertabrakan: henti jantung, pasien kabur, mati lampu, lalu sisanya.
