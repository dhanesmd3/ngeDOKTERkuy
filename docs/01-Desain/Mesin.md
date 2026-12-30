# Mesin

Satu berkas server per mesin di `src/hospital/server/Machines/<Id>.luau`, satu berkas task di `src/hospital/client/Tasks/<TaskId>.luau`. Semua angka nilai awal.

## Aturan umum

Tidak diulang di tiap mesin:

1. **Satu operator.** `OpTable` boleh punya satu penolong. `Sink` boleh dipakai dua orang untuk dua kit.
2. **Task dibuka server.** Client minta, server memeriksa jarak, syarat, dan kunci, lalu mengirim data task. Hasil dikirim balik sebagai masukan pemain, bukan "berhasil".
3. **Waktu minimum.** Server menolak hasil yang lebih cepat dari angka "Minimum". Angka itu sengaja jauh di bawah waktu orang tercepat.
4. **Sabar berhenti** selama pasien dikerjakan. Tidur tetap berjalan.
5. **Menutup task tidak dihukum.** PC: tombol X atau tahan arah jalan 0,25 detik. HP: X atau geser stik. Gamepad: B. Pengecualian: di `PotionRecipe` arah dipakai untuk resep, jadi hanya Esc, X, atau B.
6. **Panel task** paling besar 60% tinggi layar di HP dan 45% di PC. Ruangan tetap terlihat dan suara ruangan tetap terdengar.
7. **Kontrol gamepad:** stik kiri menggerakkan penunjuk, A menekan atau menahan.
8. **Salah menekan dua kali dalam 0,5 detik** dihitung satu kesalahan.
9. **Zona salah** berwarna abu-abu hangat, bukan merah. Merah hanya untuk alarm.
10. **Mesin listrik** mati saat lampu padam. Tandanya layar gelap dan ikon colokan.

| ID | Listrik | Tempat pasien | Task | Waktu target | Minimum |
|---|---|---|---|---|---|
| `Bed` | tidak | ya | `Checkup` | 4 detik | 1,5 |
| `PotionCabinet` | tidak | tidak | langsung | 0,5 | tidak ada |
| `ExitDoor` | tidak | tidak | langsung | 0,5 | tidak ada |
| `PotionMachine` | ya | tidak | `PotionRecipe` | 4 | 0,8 |
| `MopStation` | tidak | tidak | langsung | 0,5 | tidak ada |
| `CastStation` | tidak | ya | `CastWrap` | 5 | 1,8 |
| `XRay` | ya | ya | `XRayScan` | 4 | 1,2 |
| `Anesthesia` | ya | ya | `GasDial` | 4 | 1,2 |
| `OpTable` | tidak | ya | `Surgery` | 9 | 3 |
| `KitRack` | tidak | tidak | langsung | 0,5 | tidak ada |
| `Sink` | tidak | tidak | `ScrubKit` | 5 | 1,5 |
| `Defib` | baterai | tidak | `Shock` | 3 | 0,8 |
| `FuseBox` | sumbernya | tidak | `WireMatch` | 6 | 1,5 |
| `OrganFridge` | tidak | tidak | langsung | 0,5 | tidak ada |
| `BoosterBlaster` | tidak | tidak | bidik di ruangan | 3 | tidak ada |
| `Mixer` | ya | tidak | `MixShake` | 5 | 1,5 |
| `MRI` | ya | ya | `MagnetHold` | 6 | 3 |

### Hukuman baku

| Kesalahan | Sabar | Tidur | Lainnya |
|---|---|---|---|
| Diagnosis salah | −10 | tidak ada | Tebakan itu dicoret |
| Ramuan salah diberikan | −15 | tidak ada | Ramuan habis |
| Salah di `GasDial` | −4 | tidak ada | Jarum tidak mundur |
| Salah di `Surgery` | −6 | −4 | Jeli ungu anggur muncrat kecil, hilang dalam 1 detik. Tidak ada genangan |
| Salah di `CastWrap` atau `MagnetHold` | −5 | tidak ada | Lihat mesinnya |

Sabar tidak bisa turun di bawah 1 karena salah task. Pasien hanya pergi karena waktu, bukan karena satu pencetan.

### Ramuan

| ID warna | Nama di game | Bentuk botol | Dipakai |
|---|---|---|---|
| `Blue` | Hush Fizz | Bulat, ikon lingkaran | Ramuan dasar |
| `Yellow` | Zoom Juice | Kerucut, ikon bintang | Ramuan dasar |
| `Pink` | Giggle Goo | Kotak, ikon persegi | Ramuan dasar |
| `Green` | Burp Brew | Dua bola, ikon lingkaran + bintang | `Blue` + `Yellow` |
| `Purple` | Moon Milk | Dua bola, ikon lingkaran + persegi | `Blue` + `Pink` |
| `Orange` | Hiccup Punch | Dua bola, ikon bintang + persegi | `Yellow` + `Pink` |

Bentuk dan ikon selalu tampil bersama warna. Warna tidak dikaitkan dengan penyakit: tiap pasien mendapat warna acak saat datang, supaya pemain tetap membaca kartu.

Efek lucu ramuan salah: biru membuat pasien bersendawa gelembung, kuning membuatnya bergetar cepat, pink membuatnya tertawa. Ramuan campuran memakai dua efek sekaligus. Semuanya 2 detik dan hanya tampilan.

---

## `Bed`: ranjang

| | |
|---|---|
| **Fungsi** | Tempat pasien datang, diperiksa, minum ramuan, dan dititipkan |
| **Syarat** | Pasien ada di ranjang dan belum diperiksa. Tangan kosong |
| **Berhasil** | Tiga titik terisi, penyakit yang benar dipilih. Kartu pasien membuka langkah |
| **Gagal** | Memilih penyakit yang salah. Sabar −10, pilihan itu dicoret |

Langkah `Checkup`:

1. PC: gerakkan stetoskop ke kepala, dada, dan perut tanpa menekan. HP: geser jari di badan pasien.
2. Tiap titik terisi 0,4 detik. Gejalanya muncul sebagai ikon + kata.
3. Tekan nama penyakit. Pilihan hanya penyakit yang ada di level itu, paling banyak 6, ditambah satu pengecoh kalau levelnya hanya punya satu.
4. Boleh menebak sebelum tiga titik terisi. Risikonya ditanggung sendiri.

- **Co-op:** teman bisa melempar ramuan yang cocok langsung ke ranjang begitu hasil keluar.
- **Lucu kalau salah:** stetoskop menempel di hidung pasien dan mengeluarkan suara bebek.
- **Angka:** radius titik 26 dari 460 lebar panel, pasang minimal 44 titik sentuh di HP. Level pertama memakai 4 ranjang.
- **Umpan balik:** detak lembut naik nada per titik. Kartu berubah dari "?" ke ikon penyakit dengan suara cap.

## `PotionCabinet`: lemari ramuan

| | |
|---|---|
| **Fungsi** | Mengambil ramuan jadi. Mengajarkan mencocokkan warna sebelum ada resep |
| **Syarat** | Tangan kosong |
| **Berhasil** | Botol pindah ke tangan |
| **Gagal** | Tidak ada. Salah ambil bisa dikembalikan ke pintu mana pun di lemari |

1. Lemari punya tiga pintu selebar 3 stud. Tiap pintu adalah target Aksi sendiri dan menampilkan warna serta ikonnya.
2. Tekan Aksi di depan pintu yang diinginkan.

- **Co-op:** satu orang berdiri di lemari dan melempar sesuai ping "Need this!".
- **Lucu kalau salah:** pintu yang dibuka tiga kali beruntun melontarkan botol ke dada dokter.
- **Angka:** stok tanpa batas di L01. Kalau sebuah level memiliki lemari dan `PotionMachine`, stok lemari diatur `cabinetStock`, nilai awal 1 per warna, isi ulang 30 detik.
- **Umpan balik:** pintu berayun, botol berdenting. Warna yang dibutuhkan pasien terdepan berkedip pelan di L01.

## `ExitDoor`: Pintu Pulang

| | |
|---|---|
| **Fungsi** | Menerima pasien sembuh dan membayar. Juga tujuan pasien kabur |
| **Syarat** | Memegang pasien yang semua langkahnya selesai, atau melemparnya ke pintu |
| **Berhasil** | Pasien melambai, koin masuk, beruntun naik |
| **Gagal** | Pasien belum selesai: pintu menolak dan menyebut langkah berikutnya. Tidak ada hukuman |

1. Bawa pasien ke area 3 × 8 stud di depan pintu.
2. Tekan Aksi, atau lempar dari jarak sampai 28 stud.

- **Co-op:** orang di dekat pintu bisa menangkap pasien kabur.
- **Lucu kalau salah:** pintu putar mengembalikan pasien ke pelukan dokter.
- **Angka:** rumus bayaran ada di [Skor dan Progresi](Skor-dan-Progresi.md).
- **Umpan balik:** lampu hijau saat membawa pasien yang benar. Mesin kasir + tambahan "Shift score" besar. Nada kasir naik mengikuti beruntun.

## `PotionMachine`: mesin ramuan

| | |
|---|---|
| **Fungsi** | Membuat ramuan `Blue`, `Yellow`, atau `Pink` dari resep panah |
| **Syarat** | Tangan kosong, listrik menyala |
| **Berhasil** | Urutan cocok dengan satu resep. Botol langsung di tangan |
| **Gagal** | Panah tidak cocok dengan awalan resep mana pun. Urutan kosong lagi, mesin batuk |

Langkah `PotionRecipe`:

1. Tiga resep tampil bersama warnanya. Resep yang dibutuhkan pasien diberi bingkai kuning dan tulisan "Needed".
2. PC: WASD atau tombol panah. HP: empat tombol panah di panel. Gamepad: D-pad atau stik kiri.
3. Panah terakhir benar = selesai otomatis. Tidak ada tombol konfirmasi.

- **Co-op:** orang kedua berdiri di luar jalur dan siap menangkap. Setelah selesai, Lempar langsung bekerja tanpa jeda.
- **Lucu kalau salah:** mesin menyemprotkan busa ke wajah dokter. Tiga kali salah beruntun membuat alis dokter terbakar kartun sampai ronde selesai.
- **Angka:** 4 panah di Bab 1, 5 di Bab 2, 6 di Bab 3. Resep diacak tiap ronde dan sama untuk semua pemain. Tidak ada resep yang menjadi awalan resep lain, dan panah pertama ketiganya berbeda.
- **Umpan balik:** tiap panah benar menaikkan nada. Tangki terisi warna. Salah berbunyi "pfft".

## `MopStation`: tempat pel

| | |
|---|---|
| **Fungsi** | Membersihkan genangan ingus hijau dan air sabun |
| **Syarat** | Tangan kosong, pel ada di tempatnya |
| **Berhasil** | Jalan dalam 3 stud dari genangan sambil memegang pel. Genangan hilang, koin +2 |
| **Gagal** | Tidak ada task yang bisa gagal |

1. Ambil pel dengan Aksi.
2. Jalan di atas genangan. Tidak perlu menekan tombol.
3. Kembalikan ke ember, atau lempar pel ke teman.

- **Co-op:** pemegang pel membuka jalan untuk pembawa pasien.
- **Lucu kalau salah:** pel yang dilempar ke kepala teman menempel jadi wig selama 3 detik, lalu jatuh.
- **Angka:** 1 pel per tempat pel. Genangan ingus hidup 34 detik, air sabun 26 detik, paling banyak 12 di ruangan.
- **Umpan balik:** lantai berkilau, suara berdecit pendek, angka +2 kecil.

## `CastStation`: meja gips

| | |
|---|---|
| **Fungsi** | Menyelesaikan langkah `Cast` |
| **Syarat** | Pasien dengan langkah `Cast` berbaring di sini. Tangan kosong |
| **Berhasil** | Perban berputar 3 kali penuh mengikuti lingkaran |
| **Gagal** | Keluar jalur lebih dari 0,4 detik. Kemajuan mundur seperempat putaran, Sabar −5 |

Langkah `CastWrap`:

1. PC: tahan klik di gulungan, putar mengikuti panah melingkar. HP: tahan dan putar satu jari. Gamepad: putar stik kiri.
2. Ikuti titik penuntun. Lebih cepat dari 2 putaran per detik membuat perban kusut, dihitung keluar jalur.
3. Setelah cukup, perban mengeras otomatis.

- **Co-op:** teman menekan Aksi di sisi meja untuk memegang lengan pasien. Putaran turun dari 3 ke 2.
- **Lucu kalau salah:** tangan dokter ikut tergulung. Setelah 3 kesalahan, pasien pulang seperti mumi. Bayarannya tetap.
- **Angka:** lebar jalur 30 dari 460, kecepatan penuntun 0,7 putaran per detik.
- **Umpan balik:** suara plester berputar. Lengan pasien yang tadinya seperti mi menjadi lurus dengan bunyi "toing".

## `XRay`: rontgen

| | |
|---|---|
| **Fungsi** | Membuka langkah `Mystery` dan menyelesaikan langkah pertama `Swallowed` |
| **Syarat** | Pasien dengan langkah `XRay` di meja, listrik menyala |
| **Berhasil** | Lensa menahan benda aneh selama 1 detik |
| **Gagal** | Lensa lepas: lingkaran kemajuan turun 1,5 kali lebih cepat. Tidak mengurangi Sabar |

Langkah `XRayScan`:

1. PC: gerakkan mouse. HP: geser jari, lensa muncul 60 titik di atas jari supaya tidak tertutup. Gamepad: stik kiri.
2. Cari benda di antara tulang. Radar kecil berbunyi makin cepat saat dekat.
3. Tahan di atasnya sampai lingkaran penuh.

Hasil `Mystery` diputuskan server saat pasien datang: 50% `Cast` (tulang seperti mi), 50% `Potion` (gelembung warna di perut). Hasil langsung terlihat oleh semua pemain di kartu.

- **Co-op:** layar besar di dinding menampilkan gambar yang sama. Teman bisa mengambil barang untuk langkah berikutnya sebelum task selesai.
- **Lucu kalau salah:** lensa di kepala pasien memperlihatkan seekor ikan kecil berenang.
- **Angka:** radius lensa 46, radius benda 34 dari panel 460 × 300. Benda diacak: bebek karet, kunci, mainan telepon.
- **Umpan balik:** kilat lembut saat selesai. Mode kilat mati mengganti kilat dengan bingkai putih.

## `Anesthesia`: gas ngantuk

| | |
|---|---|
| **Fungsi** | Membuat pasien tidur 50 detik supaya bisa dioperasi |
| **Syarat** | Pasien dengan langkah `Anesthesia` di meja, listrik menyala |
| **Berhasil** | Jarum dihentikan di zona hijau 3 kali. Tidur mulai dari 50 |
| **Gagal** | Berhenti di luar zona. Sabar −4, hitungan yang sudah didapat tetap |

Langkah `GasDial`:

1. Jarum berayun kiri dan kanan. Tekan saat berada di zona hijau.
2. PC: Spasi, E, atau klik. HP: ketuk di mana saja di panel. Gamepad: A.
3. Tiap berhasil, jarum makin cepat dan zona pindah.

- **Co-op:** jangan membius sebelum `OpTable` kosong. Teman menyiapkan kit saat jarum kedua.
- **Lucu kalau salah:** gas bocor. Dokter menguap besar dan suaranya melengking 5 detik.
- **Angka:** lebar zona 21% busur, ayunan awal 1,9 rad/detik, bertambah 0,7 tiap berhasil.
- **Umpan balik:** gelembung "Zzz" membesar. Jam Tidur muncul di atas pasien dan di kartu, berubah menjadi kuning di 15 detik, merah berkedip di 7 detik.

## `OpTable`: meja operasi

| | |
|---|---|
| **Fungsi** | Menyelesaikan `Swallowed`, `Appendix`, dan `HeartSwap` |
| **Syarat** | Pasien tidur dengan langkah `Surgery`, kit steril di meja. `HeartSwap` juga butuh jantung donor di meja |
| **Berhasil** | Tiga fase selesai. Pasien bangun tenang dan siap pulang. Kit menjadi kotor |
| **Gagal** | Salah gerak: Sabar −6, Tidur −4, jeli ungu muncrat kecil. Tidur habis: pasien bangun dan kabur |

Langkah `Surgery`:

| Fase | Yang dilakukan | PC | HP |
|---|---|---|---|
| 1. Sayat | Ikuti garis putus-putus dari kiri ke kanan | Tahan klik dan geser | Tahan jari dan geser, alat tampil di atas jari |
| 2a. `Swallowed` | Tarik 2 sampai 3 benda aneh ke nampan | Seret | Seret |
| 2b. `Appendix` | Gunting 3 tali sesuai urutan warna dan ikon di atas | Klik | Ketuk |
| 2c. `HeartSwap` | Seret jantung lama ke nampan, pasang yang baru, tekan 3 kali saat membesar | Seret, klik | Seret, ketuk |
| 3. Jahit | Sentuh 6 titik dari kiri ke kanan | Tahan klik dan geser | Geser jari |

Gamepad: stik kiri menggerakkan alat dengan bantuan tempel ke jalur, A menahan atau menekan.

Aturan:

1. Fase yang selesai disimpan di pasien. Kalau dia bangun, langkahnya kembali ke `Anesthesia`, tapi fase operasi lanjut dari yang terakhir.
2. Kit tetap terpasang selama pasien yang sama belum selesai. Kalau pasien kabur, kit masih steril dan tetap di meja.
3. Di L07, `sterileForever = true`: meja selalu punya kit dan tidak pernah kotor. Mulai L08 kit harus dibawa.
4. Pasien berikutnya ditolak dari operasi sampai kit kotor diangkat. Aksi pertama di meja mengangkatnya.
5. Bagian dalam perut berupa ruang jeli ungu anggur yang polos, berisi benda kartun. Tidak ada warna merah, organ realistis, atau noda di baju, meja, dan lantai. Garis sayat berwarna ungu. Pasien yang kabur dengan operasi belum selesai memakai plester besar di perut.

`AirPump` untuk penolong:

1. Lingkaran mengecil ke garis hijau. Tekan saat pas. Kontrol sama dengan `GasDial`.
2. Pas: Tidur +4 detik, maksimal 50. Meleset: tidak ada tambahan dan balon berbunyi kentut.
3. Satu lingkaran setiap 1,33 detik. Selesai otomatis saat operasi selesai.

- **Lucu kalau salah:** sarung tangan dokter tertinggal di dalam dan menambah satu benda yang harus ditarik. Hanya terjadi satu kali per operasi, pada kesalahan ketiga.
- **Angka:** lebar jalur sayat ±24, dihitung keluar di ±36. Panel 460 × 300. Jantung membesar 30% dari tiap ketukan 0,87 detik.
- **Umpan balik:** monitor meja berbunyi mengikuti sisa Tidur. Tiap fase selesai, musik menambah satu lapisan.

## `KitRack`: rak kit

| | |
|---|---|
| **Fungsi** | Menyimpan kit steril |
| **Syarat** | Tangan kosong untuk mengambil, atau memegang kit steril untuk mengembalikan |
| **Berhasil** | Kit pindah. Jumlah di rak selalu terlihat |
| **Gagal** | Rak kosong: "No clean kits! Wash some" dan `Sink` disorot 2 detik |

1. Tekan Aksi untuk mengambil satu kit.
2. Taruh di `OpTable` dengan Aksi atau lempar dari jauh.

- **Co-op:** pencuci mengisi rak, pengantar melempar kit ke operator.
- **Lucu kalau salah:** rak kosong mengeluarkan ngengat kecil.
- **Angka:** 3 kit per ruangan untuk semua jumlah pemain.
- **Umpan balik:** tiga siluet kit di rak. Yang hilang tinggal garis putus-putus.

## `Sink`: wastafel

| | |
|---|---|
| **Fungsi** | Mengubah kit kotor menjadi steril |
| **Syarat** | Ada kit kotor di wastafel. Tangan kosong untuk menggosok |
| **Berhasil** | Semua noda hilang. Kit bersih pindah otomatis ke `KitRack` |
| **Gagal** | Berhenti di tengah: noda yang sudah bersih tetap bersih |

Langkah `ScrubKit`:

1. Taruh atau lempar kit kotor ke wastafel.
2. PC: tahan klik dan gosok 6 noda. HP: gosok dengan jari. Gamepad: putar stik kiri di atas noda, spons menempel ke noda terdekat.
3. Noda terakhir hilang = selesai.

- **Co-op:** dua orang bisa mencuci dua kit bersamaan.
- **Lucu kalau salah:** menggosok terlalu cepat lebih dari 3 detik memenuhi wastafel dengan busa, memberi dokter janggut busa, dan menumpahkan satu genangan air sabun di depan wastafel.
- **Angka:** jarak gosok total per noda 170 dari panel 460. Kapasitas 3 kit kotor.
- **Umpan balik:** suara berdecit makin tinggi. Kit bersih berkilau dan meluncur di pipa ke rak dalam 0,6 detik.

## `Defib`: Zapper

| | |
|---|---|
| **Fungsi** | Menolong `CardiacArrest` |
| **Syarat** | Ambil alat kejut, lalu tekan Aksi pada pasien yang jantungnya berhenti |
| **Berhasil** | Dua kejutan di zona hijau. Detak kembali, Sabar +25 |
| **Gagal** | Di luar zona: percobaan itu batal dan waktu terus berjalan |

Langkah `Shock`:

1. Bilah daya naik turun. Tekan saat berada di 26% paling kanan, dua kali.
2. PC: Spasi, E, atau klik. HP: ketuk di mana saja. Gamepad: A.
3. Kembalikan alat ke tempatnya, atau letakkan di dekat meja untuk keadaan berikutnya.

- **Co-op:** semua dokter lain dalam 5,6 stud dari tempat pasien kesetrum 1,3 detik dan menjatuhkan benda. Operator aman. Penolong yang baik menjauh sambil mengirim ping "On it!".
- **Lucu kalau salah:** rambut semua orang berdiri dan rangka kartun terlihat sebentar.
- **Angka:** waktu pasien 24 detik. Selama `Shock` terbuka, hitungannya melambat jadi 30%. Alat memakai baterai, jadi tetap bekerja saat mati lampu.
- **Umpan balik:** garis detak datar menjadi ramai. Lingkaran bahaya di lantai menunjukkan jarak setrum sebelum kejutan.

## `FuseBox`: kotak sekring

| | |
|---|---|
| **Fungsi** | Menyalakan listrik lagi |
| **Syarat** | Sedang mati lampu. Tangan kosong |
| **Berhasil** | Empat kabel tersambung ke pasangan yang sama |
| **Gagal** | Salah pasangan: percikan, kabel itu lepas. Tidak ada hukuman lain |

Langkah `WireMatch`:

1. PC: seret ujung kabel kiri ke kanan. HP: seret dengan jari, area sentuh 56 titik. Gamepad: pilih kiri, lalu pilih kanan.
2. Tiap kabel punya warna **dan** ikon: biru lingkaran, kuning bintang, pink persegi, putih segitiga.
3. Kabel keempat menyalakan lampu.

- **Co-op:** satu orang menyambung, yang lain menjaga pasien bius karena Tidur lebih cepat habis saat gelap.
- **Lucu kalau salah:** radio menyala sendiri dan memutar lagu lift.
- **Angka:** urutan kabel diacak tiap kejadian. Kabel yang sudah benar tetap tersambung saat task ditutup.
- **Umpan balik:** kotak berkedip merah dan bersuara dengung. Panah tepi layar menunjuk ke sini di HP.

## `OrganFridge`: kulkas organ

| | |
|---|---|
| **Fungsi** | Menyediakan jantung donor kartun |
| **Syarat** | Tangan kosong |
| **Berhasil** | Jantung di tangan |
| **Gagal** | Tidak ada |

1. Tekan Aksi untuk mengambil.
2. Bawa atau lempar ke `OpTable` yang berisi pasien `HeartSwap`.
3. Kalau berlebih, kembalikan ke kulkas.

- **Co-op:** jantung menjadi alasan melempar jauh. Bantuan bidik langsung memilih meja yang butuh.
- **Lucu kalau salah:** jantung menggigil dan bersin. Kalau tergeletak, dia melompat kecil mengikuti detak.
- **Angka:** stok tanpa batas, pintu butuh 0,8 detik untuk siap lagi. Jantung di lantai hilang setelah 45 detik.
- **Umpan balik:** kabut dingin, suara detak dari benda yang dipegang.

## `BoosterBlaster`: meriam balon

| | |
|---|---|
| **Fungsi** | Memberi langkah `Booster` ke pasien yang bergerak |
| **Syarat** | Tangan kosong. Dokter naik ke dudukan meriam |
| **Berhasil** | Balon ramuan mengenai pasien `Sleepwalk` yang sudah diperiksa. Pasien sadar, duduk di tempat, siap diantar pulang |
| **Gagal** | Meleset: balon pecah menjadi cipratan yang hilang 3 detik. Tidak ada genangan |

1. Tekan Aksi di meriam. Dokter tidak bisa jalan, kamera melebar 10%.
2. PC: mouse atau A/D mengarahkan. HP: stik kiri mengarahkan. Gamepad: stik kiri.
3. Aksi menembak. Lempar juga menembak. X (PC, HP) atau B (gamepad) turun.

- **Co-op:** teman memegang pasien supaya diam. Pasien `Sleepwalk` melepaskan diri dari gendongan setelah 6 detik.
- **Lucu kalau salah:** balon mengenai teman. Teman melayang seperti balon 0,8 detik, lalu bersendawa.
- **Angka:** busur putar ±70°, jarak 40 stud, kecepatan balon 60 stud/detik, jeda 1 detik, radius kena 1,8 stud, bantuan bidik ±8°. Amunisi tanpa batas.
- **Umpan balik:** garis bidik putus-putus sejauh 12 stud. "Splash!" dan warna di baju pasien. Tidak ada jarum atau bentuk senjata sungguhan; bentuknya terompet mainan.

## `Mixer`: pencampur

| | |
|---|---|
| **Fungsi** | Mengubah 2 ramuan dasar berbeda menjadi ramuan campuran |
| **Syarat** | Dua ramuan dasar berbeda di dalam, listrik menyala, tangan kosong |
| **Berhasil** | Penunjuk warna berhenti di zona pas selama 0,5 detik. Ramuan campuran di tangan |
| **Gagal** | Terlalu banyak goyang: busa meluap, kemajuan kembali ke 50%. Tiga kali meluap: isi terbuang dan mesin membilas diri, meninggalkan satu genangan air sabun |

Langkah `MixShake`:

1. Masukkan ramuan pertama dan kedua. Ramuan berwarna sama ditolak. Isi terlihat dari luar.
2. PC: tahan klik dan geser kiri kanan, atau tekan A dan D bergantian. HP: geser gagang kiri kanan. Gamepad: stik kiri kiri kanan.
3. Goyang menaikkan bilah, diam menurunkannya. Jaga di zona 70 sampai 90%.

- **Co-op:** dua orang melempar bahan dari dua sisi. Isi pertama menunggu sampai diambil.
- **Lucu kalau salah:** seluruh badan dokter ikut bergetar sampai sepatunya jalan sendiri.
- **Angka:** bilah naik 0 sampai 70% dalam ±3 detik goyangan normal, turun 25% per detik saat diam. Aksi dengan isi satu ramuan mengambilnya kembali.
- **Umpan balik:** warna perlahan menyatu dan ikonnya bergabung. Suara cairan makin kental. HP memakai geser layar, tidak mengandalkan sensor gerak.

## `MRI`: magnet

| | |
|---|---|
| **Fungsi** | Menyelesaikan langkah `MRI` untuk `Magnetitis` |
| **Syarat** | Pasien di meja, listrik menyala, tangan kosong |
| **Berhasil** | Lepas tombol di zona 80 sampai 95%, dua kali. Benda logam lepas dari badan pasien |
| **Gagal** | Lepas terlalu cepat: ulang pengisian. Sampai penuh: Sabar −5 dan magnet menyala liar 3 detik |

Langkah `MagnetHold`:

1. PC: tahan klik, Spasi, atau E. HP: tahan di panel. Gamepad: tahan A.
2. Bilah terisi dalam 3 detik. Lepas sebelum penuh.
3. Ulangi sekali lagi. Isian kedua 20% lebih cepat.

Selama tombol ditahan, semua benda logam tertarik. Aturan logam:

| Benda | Tertarik | Catatan |
|---|---|---|
| Kit steril dan kotor di lantai | ya | Meluncur dan menempel di mesin |
| Kit di rak, wastafel, atau `OpTable` | tidak | Supaya operasi teman tidak rusak |
| Alat kejut | ya, kecuali di tempatnya | |
| Troli | ya | Membelok ke arah magnet |
| Dokter yang memegang logam | ya, 6 stud/detik | Masih bisa melawan dengan berjalan |
| Pasien `Magnetitis` lain | ya, kalau di lantai atau kabur | |
| Ramuan, jantung, pel | tidak | Botol, jeli, dan plastik |

- **Co-op:** teman memindahkan logam dulu, atau sengaja memakai magnet untuk menarik kit yang jauh.
- **Lucu kalau salah:** dokter operator tertempel di mesin oleh gespernya selama 1 detik.
- **Angka:** radius tarik 26 stud, kecepatan benda 16 stud/detik. Benda yang menempel bisa diambil dengan Aksi.
- **Umpan balik:** dengung naik, garis magnet berupa lengkung biru. Ikon magnet kecil muncul di atas semua benda yang akan tertarik.

---

## Daftar periksa saat menambah mesin

1. Salin [Template Mesin](../Templates/Template-Mesin.md).
2. Isi syarat, berhasil, gagal, waktu target, dan minimum.
3. Tentukan apakah mesin listrik dan apakah tempat pasien.
4. Tambah angka ke `Tuning.luau`, bukan ke modul.
5. Coba lewat PC, emulator HP, dan gamepad.
6. Coba dua orang menekan Aksi di saat yang sama.
7. Coba keluar dari game saat task terbuka.
8. Pastikan salahnya lucu tanpa membaca tulisan.
