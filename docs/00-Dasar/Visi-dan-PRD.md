# Visi dan PRD

Dokumen ini menjawab "apa yang dibuat dan kapan dianggap selesai". Nama, ID, dan angka dasar ikut [Kontrak Inti](Kontrak-Inti.md). Istilah ada di [Glosarium](Glosarium.md).

## 1. Masalah dan peluang

| Masalah pemain | Jawaban ngeDOKTERkuy |
|---|---|
| Game co-op sering membuat satu orang sibuk dan yang lain menonton | Beberapa pasien dan mesin jalan bersamaan. Semua orang selalu punya kerjaan |
| Kerja sama butuh ngobrol, padahal chat di Roblox dibatasi umur | Lempar, tos, dan roda ping cukup untuk bekerja sama tanpa mengetik |
| Main sendirian di game co-op terasa sepi | Intern membantu mengambil dan mengantar |
| Game dari atas sering susah di HP | Tombol besar, bantuan bidik, kamera mengikuti pemain, task satu jari |
| Kalah terasa menyebalkan | Salah selalu menghasilkan kejadian lucu, dan level cuma 3 sampai 4 menit |

Bukti yang kita punya sekarang: prototipe web sudah dimainkan pemilik dan terasa seru. Itu **belum** membuktikan orang asing akan suka. Gerbang M1 dan M3 dipakai untuk mencari tahu.

Batasan dari luar yang ikut membentuk desain:

- Chat Roblox butuh cek umur dan terbatas untuk umur yang mirip ([sumber resmi](https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat)). Jadi level tidak boleh butuh chat untuk selesai.
- Community Standards Roblox melarang menggambarkan produk farmasi ([sumber resmi](https://about.roblox.com/community-standards)). Jadi obat di sini adalah ramuan fiktif dalam botol.
- Operasi kartun tidak dibahas jelas di aturan itu, jadi **belum dipastikan**. Cara memastikannya: isi kuesioner konten sebelum gerbang M3 selesai dan pakai label yang keluar sebagai patokan.

## 2. Target pemain

| Kelompok | Kebiasaan yang diasumsikan | Yang harus terasa |
|---|---|---|
| **Utama: 2 sampai 3 teman di HP** | Main sebentar, sering ditinggal di tengah | Masuk level cepat, langsung ketawa |
| **Kedua: pemain sendirian** | Mencoba dulu sebelum mengajak teman | L01 selesai tanpa bantuan, Intern berguna |
| **Ketiga: pesta 4 orang di PC atau gamepad** | Mengejar 3 bintang | Ada pembagian kerja dan rekor yang layak dikejar |
| **Penonton video** | Melihat potongan 10 detik | Lempar pasien, pasien kabur, dan teman kesetrum langsung dipahami |

Semua baris di atas asumsi. Periksa lewat analytics mulai M2 dan [Playtest](../06-Kerja/Playtest.md) mulai M1.

## 3. Janji pengalaman

> Dalam 60 detik pertama kamu sudah melempar sesuatu ke teman, dan dalam 4 menit kamu punya satu cerita bodoh untuk diulang.

Janji itu dipecah jadi lima hal yang bisa diperiksa:

1. **Cepat masuk.** Dari menginjak pad sampai pasien pertama muncul terasa singkat. Ukur di R-08.
2. **Selalu ada yang dikerjakan.** Pemain tidak menganggur lebih dari 8 detik berturut-turut (nilai awal).
3. **Kekacauan bisa dibaca.** Setiap kejadian besar punya tanda minimal 2 detik sebelumnya.
4. **Salah itu lucu.** Setiap kegagalan mesin punya animasi atau suara sendiri.
5. **Mau sekali lagi.** Layar hasil langsung menunjukkan kurang berapa koin untuk bintang berikutnya.

## 4. Ruang lingkup per tahap

| Tahap | Yang bisa dilakukan pemain | Mesin yang siap | Belum ada |
|---|---|---|---|
| **M0 Fondasi** | Jalan, ambil, taruh, lempar, tangkap kotak di ruangan abu-abu. Data tersimpan | tidak ada | Pasien, level, pesta |
| **M1 Bisa dimainkan** | Lobby → L01, L02, L03 → bintang → balik ke Lobby. Solo dengan Intern atau 2 sampai 4 orang | `Bed`, `PotionCabinet`, `ExitDoor`, `PotionMachine`, `MopStation` | Operasi, toko |
| **M2 Bab 1 tamat** | L04 dan L05 lengkap, analytics, terjemahan Indonesia. L06 dan L07 bisa diuji | tambah `CastStation`, `XRay`, `Anesthesia`, `OpTable` | Bab 2 belum dibuka untuk pemain |
| **M3 Uji terbatas** | L01 sampai L10 tersambung | tambah `KitRack`, `Sink`, `Defib`, `FuseBox` | Toko |
| **M4 Monetisasi + rilis awal** | Toko, skill, langganan, L11, L12 | tambah `OrganFridge`, `BoosterBlaster` | L13 sampai L15 |
| **M5 Bab 3 tamat** | L13 sampai L15, kejadian mingguan | tambah `Mixer`, `MRI` | tidak ada |

## 5. Kebutuhan bernomor

Kolom **Tahap** = kapan harus lolos. Kolom **Lolos kalau** harus bisa dicek orang lain tanpa bertanya.

### Inti ronde

| ID | Kebutuhan | Tahap | Lolos kalau |
|---|---|---|---|
| R-01 | Pemain bisa mengambil, menaruh, melempar, dan menangkap barang | M0 | 2 pemain di Local Server melempar dan menangkap 20 kali, tidak ada barang hilang atau dobel |
| R-02 | Bantuan bidik memilih tujuan yang masuk akal | M0 | Di emulator HP, 8 dari 10 lemparan ke arah umum teman atau mesin yang cocok sampai tujuan |
| R-03 | Tombol Aksi mendahulukan mesin yang tepat di depan pemain | M0 | Semua baris uji di [Gameplay Inti](../01-Desain/Gameplay-Inti.md) §4 lolos |
| R-04 | Penyakit tersembunyi sampai `Checkup` selesai | M1 | Client tidak menerima ID penyakit sebelum diperiksa. Cek isi remote di Studio |
| R-05 | Pasien punya Sabar, bisa kabur, bisa ditangkap lagi | M1 | Pasien L02 yang Sabarnya habis lari, bisa ditangkap, dan dihitung hilang kalau sampai pintu |
| R-06 | Ronde selesai tepat waktu dan menampilkan hasil | M1 | Koin di layar hasil sama dengan hitungan di log server |
| R-07 | Semua task bisa selesai dengan PC, HP, dan gamepad | sesuai mesinnya | Satu orang menyelesaikan tiap task di 3 perangkat tanpa petunjuk tambahan |
| R-08 | Masuk level terasa cepat | M1 | Waktu dari hitung mundur habis sampai bisa bergerak tercatat. Target awal: di bawah 15 detik pada HP uji |

### Pasien, mesin, dan kekacauan

| ID | Kebutuhan | Tahap | Lolos kalau |
|---|---|---|---|
| R-09 | Mesin L01 sampai L03 berfungsi sesuai [Mesin](../01-Desain/Mesin.md) | M1 | Kondisi berhasil dan gagal tiap mesin dicoba dan cocok |
| R-10 | Bersin menulari pasien dan membuat genangan | M1 | Pasien di dekat `Flu` mendapat langkah tambahan `Potion`, kartunya berubah |
| R-11 | Bius, operasi, dan pompa bekerja bersama | M2 | 1 orang mengoperasi dan 1 orang memompa. Tidur bertambah di dua layar |
| R-12 | Pasien bangun di tengah operasi tanpa merusak ronde | M2 | Pasien kabur, ditangkap, dibius lagi, dan operasi lanjut dari fase terakhir |
| R-13 | Stok kit tidak pernah bocor | M3 | Kit bersih + kotor + di tangan + di meja + di lantai selalu 3 selama 10 ronde |
| R-14 | Henti jantung bisa ditolong dan punya batas 24 detik | M3 | Ditolong = lanjut. Dibiarkan = pasien pindah rumah sakit tanpa adegan sedih |
| R-15 | Mati lampu tidak pernah mengunci ronde | M3 | `FuseBox` selalu bisa dicapai dan terlihat dalam gelap di HP |
| R-16 | Pengatur kejadian menghormati batas [Chaos](../01-Desain/Chaos.md) | M2 | Log 20 ronde simulasi tidak pernah melewati batas panas |
| R-17 | Mesin dan level ditambah lewat data dan modul | M1 | Menambah L03 tidak mengubah berkas logika ronde |

### Pemain, pesta, dan Lobby

| ID | Kebutuhan | Tahap | Lolos kalau |
|---|---|---|---|
| R-18 | Pesta 1 sampai 4 orang lewat pad | M1 | 4 orang sampai di server Hospital yang sama |
| R-19 | Teleport gagal tidak menjebak pemain | M1 | Gagal buatan memunculkan pesan dan pemain bisa mencoba lagi dari pad |
| R-20 | Server memeriksa hak pemimpin membuka level | M1 | `levelId` palsu dari client jatuh ke `L01` |
| R-21 | Bintang dan Coins tersimpan, level terbuka dihitung benar darinya | M1 | Keluar masuk 5 kali, datanya sama |
| R-22 | Buka level mengikuti rantai tanpa celah | M1 | Semua contoh di [Skor dan Progresi](../01-Desain/Skor-dan-Progresi.md) §6 lolos sebagai uji otomatis |
| R-23 | Pemain keluar di tengah ronde tidak merusak level | M1 | Barang dan pasien di tangannya jatuh, task terbuka lagi, ronde lanjut |
| R-24 | Intern membantu solo tanpa mengambil peran utama | M1 | Solo dengan Intern menyelesaikan L01 sampai L03. Intern tidak pernah membuka `Surgery` |
| R-25 | Kerja sama tanpa chat | M1 | 2 orang yang tidak boleh bicara menyelesaikan L03 memakai ping, lempar, dan ikon |

### Tampilan, akses, dan mutu

| ID | Kebutuhan | Tahap | Lolos kalau |
|---|---|---|---|
| R-26 | Informasi penting punya warna, ikon, dan teks atau suara | M1 | Tangkapan layar hitam putih tetap bisa dibaca |
| R-27 | Goyangan kamera dan kilat bisa dimatikan | M2 | Pengaturan langsung berlaku tanpa memulai ulang |
| R-28 | Lancar di HP patokan | M3 | Memenuhi target di [Performa](../03-Teknis/Performa.md) |
| R-29 | Teks game tersedia dalam Inggris dan Indonesia | M3 | Tidak ada teks penting yang terpotong di dua bahasa |
| R-30 | Konten lolos aturan §13 kontrak | tiap level | Tidak ada pil, kapsul, permen obat, jarum, nama obat asli, darah merah, genangan jeli, organ realistis, atau kematian |
| R-31 | Analytics mencatat mulai, selesai, bintang, dan titik berhenti | M2 | Satu ronde uji muncul lengkap di dashboard |

### Uang

| ID | Kebutuhan | Tahap | Lolos kalau |
|---|---|---|---|
| R-32 | 3 bintang bisa didapat tanpa membayar di semua level | M4 | Akun tanpa pembelian mendapat 3 bintang di L01 sampai L12 |
| R-33 | Toko hanya di Lobby | M4 | Tidak ada tombol beli selama ronde atau di layar hasil |
| R-34 | Pembelian yang terputus tetap diberikan sekali | M4 | Uji putus sambungan tidak menghasilkan barang hilang atau dobel |

## 6. Syarat selesai

Sebuah level selesai kalau:

1. Bisa 1 bintang solo dengan Intern oleh orang yang baru pertama melihat level itu, maksimal 3 percobaan (nilai awal).
2. Bisa 3 bintang oleh Dhanes dan Alek berdua, tanpa skill berbayar.
3. Mesin barunya dipahami tanpa penjelasan lisan.
4. Setiap kekacauan di level itu pernah muncul saat uji dan terlihat tandanya.
5. Tidak ada error di Output server dan client selama 3 ronde berturut-turut.
6. Dimainkan di emulator HP dan minimal satu HP sungguhan.

Sebuah tahap selesai kalau semua gerbang di [Roadmap](../06-Kerja/Roadmap.md) dan semua R bertahap itu lolos.

**Keputusan lanjut ke M4** butuh data, bukan perasaan. Sebelum M3 dimulai, tulis berdua angka minimal untuk tiga hal ini di Roadmap: berapa persen yang menamatkan L01, berapa persen yang lanjut ke L02, dan berapa persen yang balik besoknya. Roblox tidak menetapkan target balik besok yang berlaku untuk semua game ([dokumen retensi](https://create.roblox.com/docs/production/analytics/retention)), jadi bandingkan dengan persentil game serupa di dashboard.

## 7. Risiko teratas

| # | Risiko | Tanda awal | Tindakan |
|---|---|---|---|
| 1 | Lempar terasa meleset di HP | Pemain berhenti melempar setelah menit pertama | Perlebar bantuan bidik dulu, baru percepat barang. Selesaikan di M0 |
| 2 | Terlalu ramai untuk dibaca | Penguji bertanya "tadi kenapa?" | Turunkan batas panas di Chaos, perpanjang tanda peringatan |
| 3 | Pemain muda belum bisa mengakses game | Status kelayakan umur belum terpenuhi di dashboard | Urus syaratnya jauh sebelum rilis. Daftarnya di [Peluncuran](../05-Bisnis/Peluncuran.md) |
| 4 | Moderasi menolak tema medis | Aset, ikon, atau label ditahan | Pegang R-30, unggah aset berisiko lebih awal, pakai jeli ungu anggur, target label Mild atau lebih rendah |
| 5 | Posisi pasien dan barang tidak sama antar pemain | "Aku sudah tangkap kok hilang" | Server memutuskan. Uji dengan sambungan lambat sejak M0 |
| 6 | Dua orang mengerjakan 15 level terlalu banyak | M2 molor karena mesin dan map belum stabil | Potong sesuai urutan di Roadmap. 10 level cukup untuk rilis |
| 7 | Solo membosankan atau Intern terlalu pintar | Solo menang sambil diam, atau berhenti di L02 | Setel lewat angka di [Bot Intern](../01-Desain/Bot-Intern.md) |
| 8 | Bintang gratis dari teman jago merusak progresi | Pemain baru langsung ada di Bab 3 | Rantai buka level di Skor dan Progresi §6 |

## 8. Sengaja tidak dibuat

Daftar batas versi pertama ada di Kontrak §15. Tambahan keputusan desain:

| Tidak dibuat | Alasan |
|---|---|
| Lompat | Melompati ranjang merusak rute dan menambah satu tombol di HP |
| Tas atau slot barang | Satu orang memegang satu benda. Itu yang membuat melempar berguna |
| Pilihan peran sebelum ronde | Peran muncul sendiri dari keadaan ruangan |
| Teman bisa saling menyakiti | Tabrakan dan kesetrum hanya membuat jatuh sebentar |
| Masuk di tengah ronde | Ronde pendek. Yang terlambat menunggu di Lobby |
| Tingkat kesulitan easy/hard | Jumlah pemain dan ambang bintang sudah mengatur kesulitan |
| Papan peringkat dunia di M1 sampai M3 | Rekor pribadi cukup sampai angka koin stabil |
| Hukuman permanen | Kalah tidak pernah mengurangi bintang, atau Coins |
