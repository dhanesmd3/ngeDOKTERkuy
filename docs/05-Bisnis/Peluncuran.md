# Peluncuran

Pemilik: Dhanes (D-17, D-22), dibantu Alek. Persiapan akun dan gerbang umur dimulai **saat M3**, bukan di hari rilis. Kebijakan dicek 30 Desember 2026. Buka lagi tautannya sebelum bertindak, karena Roblox sering mengubahnya.

## 1. Gerbang umur di bawah 16

Ini penentu jangkauan. Sebelum lolos, game hanya terbuka untuk pemain 16+ yang sudah cek umur dan Trusted Friends. Sumber: [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select).

| Kelompok | Umur | Label yang boleh |
|---|---|---|
| Roblox Kids | 5 sampai 8 | Minimal, Mild |
| Roblox Select | 9 sampai 15 | Minimal, Mild, Moderate |
| Roblox | 16+ | Semua, kecuali Restricted yang khusus 18+ |

**Target kita: Mild atau lebih rendah.** Moderate menutup pintu umur 5 sampai 8.

### Syarat dan urutan

| # | Langkah | Siapa | Bukti selesai |
|---|---|---|---|
| 1 | Putuskan siapa pemilik Group. Syarat Kids dan Select dilihat dari **pemilik Group**, bukan anggota | Berdua | Tertulis di ADR |
| 2 | Pemilik Group verifikasi: ID pemerintah untuk 18+, perkiraan umur wajah untuk di bawah 18 | Pemilik | Status terverifikasi |
| 3 | Pemilik Group menyalakan 2FA. Alek dan Dhanes sama-sama cek umur, karena Team Create membutuhkannya ([kolaborasi](https://create.roblox.com/docs/projects/collaboration)) | Berdua | Dua akun bisa Team Create |
| 4 | Pilih salah satu: Roblox Plus/Premium aktif 2 bulan berturut-turut, **atau** biaya 1.000 Robux per game yang bisa kembali ([biaya](https://create.roblox.com/docs/production/publishing/publish-games-and-places)) | Pemilik | Status di Creator Dashboard |
| 5 | Isi kuesioner konten **lengkap**. Mengisi pertanyaan pertama saja memberi label Content May Vary, yang hanya untuk 16+ | Berdua | Label Minimal atau Mild |
| 6 | Buka untuk 16+ dan kumpulkan **100 kali main unik dalam 60 hari** dari pemain yang memenuhi syarat | Berdua | Creator Hub > game > Publish Settings > Manage Audience |
| 7 | Tinjauan keamanan Roblox | Roblox | Status Kids dan Select terbuka |

**Langkah 6 lebih berat dari kelihatannya.** Yang dihitung bukan sembarang orang. Pemainnya harus 16+, sudah cek umur, akunnya cukup lama, cukup lama main di game kita, dan pernah belanja di Roblox dalam 60 hari terakhir. Belanjanya tidak harus di game kita. Batas pasti umur akun, waktu main, dan jumlah belanja tidak diumumkan, jadi **belum dipastikan**. Uji dengan 30 teman bisa menghasilkan jauh lebih sedikit dari 30 hitungan.

Cara mengumpulkannya:

1. Ajak pemain Roblox 16+ sungguhan dari komunitas co-op dan teman kampus atau kerja.
2. Coba iklan dengan tujuan "Qualify for Roblox Kids and Select", yang memang dibuat untuk ini ([Ads Manager](https://create.roblox.com/docs/production/promotion/ads-manager)).
3. Pantau angkanya. Penilaiannya diperbarui tiap jam.
4. Jangan memakai bot, akun ganda, atau membayar orang untuk masuk sebentar.

**Jalan pintas:** review cepat 50.000 Robux yang bisa kembali, 48 jam. Pelanggaran kecil membuat 48 jamnya mulai lagi. Uangnya tidak kembali kalau game diturunkan permanen karena melanggar Community Standards ([biaya](https://create.roblox.com/docs/production/publishing/publish-games-and-places)). Keputusan awal: **tidak dipakai**.

Yang belum dipastikan:

- **Kapan 1.000 Robux kembali.** Halaman biaya menyebut 25 pemain aktif selama 60 hari tanpa moderasi. Halaman Kids and Select menyebut otomatis setelah 90 hari. Anggap uangnya tertahan sampai kembali, dan tanya dukungan Roblox kalau penting.
- **Aturan umur di Indonesia (?).** Kabarnya Kids menjadi 5 sampai 12 dan Select 13 sampai 15 karena PP Tunas. Status setelah Mei 2026 belum jelas ([Antara](https://en.antaranews.com/news/414211/roblox-complies-with-pp-tunas-sets-rules-for-childrens-game-access)). Cara memastikan: lihat halaman game dari akun anak di Indonesia dan cek pengumuman resmi Roblox.

Aturan rilis juga berlaku untuk **setiap update**, jadi akun yang menekan Publish harus tetap memenuhi syarat.

Chat butuh cek umur, terbatas untuk umur yang mirip, dan mati bawaan di bawah 9 tahun ([pengumuman](https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat)). Game harus bisa ditamatkan tanpa chat, memakai ping dan emote.

## 2. Risiko moderasi tema medis

Community Standards melarang menggambarkan atau mempromosikan "controlled substances such as pharmaceutical products" dan tidak menyebut pengecualian medis ([sumber](https://about.roblox.com/community-standards)). Kabar baiknya, panduan rating menulis bahwa barang fantasi seperti ramuan kesehatan **bukan** narkoba fantasi, selama tampilan dan perilakunya tidak meniru yang asli ([content ratings](https://create.roblox.com/docs/production/promotion/content-ratings)).

| Risiko | Bagian game | Cara mengurangi |
|---|---|---|
| Ramuan terlihat seperti obat | `PotionCabinet`, `PotionMachine`, `Mixer` | Botol lucu bening berwarna. Tidak ada pil, kapsul, label resep, dosis, atau tetesan. Nama seperti Zoom Juice |
| Efek ramuan terlihat seperti mabuk | Semua ramuan | Pasien sembuh, berkilau, atau bersendawa pelangi. Tidak teler atau berjalan sempoyongan karena ramuan |
| Bius terlihat seperti obat atau kekerasan | `Anesthesia` | Selalu disebut Sleepy Gas. Awan kartun, dengkur, domba. Tidak ada masker paksa atau jarum |
| Operasi dianggap gore | `OpTable`, L07, L08, L11 | Tidak ada organ terbuka atau luka. "Sayat" = garis putus-putus yang dibuka seperti ritsleting. Isinya mainan. Jantung donor berbentuk hati kartun dengan wajah |
| Darah dinilai realistis | `Surgery` | Lihat kotak di bawah |
| Kejut listrik terlihat menyakiti | `Defib` | Rambut berdiri, tulang tidak terlihat, pasien duduk dan melambai |
| Tembakan di rumah sakit | `BoosterBlaster` | Bentuk mainan balon. Jangan tampil di ikon dan thumbnail, karena senjata di rumah sakit dilarang di sana ([ikon](https://create.roblox.com/docs/production/publishing/experience-icons)) |
| Dikira memberi saran kesehatan | Deskripsi, teks, video | Penyakit fiktif. Tidak pernah menulis "learn real medicine" atau memeriksa kesehatan **pemain** |
| Ingus dan bersin | `Flu` | Kabut kuning-hijau tipis dan tisu. Dijawab jujur sebagai crude humor |

> **Darah merah adalah risiko label.** Panduan kuesioner menaruh "red blood", darah dari luka, dan darah yang menggenang atau menodai baju di kelompok **realistis**. Darah realistis sedikit saja masuk deskripsi Moderate. Partikel merah minim detail dan warna tidak alami masuk kelompok tidak realistis. Karena itu [Kontrak §13](../00-Dasar/Kontrak-Inti.md#13-aturan-konten) memakai **jeli ungu anggur**, sedikit, tanpa genangan dan noda ([ADR-0013](../07-Keputusan/ADR-0013.md)).

Suntikan dan operasi kartun tidak dibahas khusus oleh Roblox, jadi penilaiannya **belum dipastikan** (?). Cara mengurangi ketidakpastian:

1. Unggah mesin operasi lebih awal di game uji, jangan menunggu Bab 2 lengkap. Aset yang diunggah juga dimoderasi terpisah dari label game.
2. Jangan mengunggah gambar rujukan medis nyata, sekalipun sementara.
3. Simpan catatan aset yang ditolak: nama, gambar, alasan, tanggal.
4. Kalau ditolak, ubah bentuknya dulu, baru banding. Jangan mengunggah ulang file yang sama berkali-kali.

## 3. Kuesioner konten

Diisi berdasarkan isi paling ekstrem yang bisa ditemui pemain. Jawaban yang salah bisa berujung moderasi. Kalau update mengubah jawaban, kuesioner **wajib** diisi ulang ([content ratings](https://create.roblox.com/docs/production/promotion/content-ratings)).

Siapkan jawaban ini sambil melihat game, bukan dari ingatan. Rencana jawaban, bukan jaminan label:

| Topik | Isi game kita | Rencana jawaban |
|---|---|---|
| Jenis aplikasi | Game | Game |
| Kekerasan | Tabrakan troli, terpeleset, kesetrum, semuanya slapstick | Baca contohnya. Ungkapkan sebagai ringan dan kartun |
| Darah | Jeli kartun saat operasi, bukan dari kekerasan | Ada, bukan dari kekerasan, tidak realistis, sedikit |
| Gore | Tidak ada | Tidak. Periksa L11 sekali lagi |
| Takut | Mati lampu L10, musik tegang | Ringan. Tidak ada jumpscare |
| Zat terkontrol | Ramuan fiktif | Tidak, selama semua aturan §2 dipenuhi |
| Humor jorok | Bersin, sendawa | Ya, ingus dan sendawa. Tidak ada kentut, muntah, atau kotoran |
| Judi | Tidak ada | Tidak |
| Pembelian digital | Pass, developer product, langganan | Ya, mulai M4 |
| Barang acak berbayar | Tidak ada | Tidak |
| Komunikasi pemain | Emote, ping, chat bawaan | Ya |
| Bisa dibatasi ke teman | Private server | Ya, kalau sudah dinyalakan |

Isi ulang di: L07 (operasi), L10 (gelap), L11 (jantung), M4 (toko), L14, dan L15. Simpan tangkapan layar jawaban di folder bersama.

## 4. Nama dan Group

Judul: **ngeDOKTERkuy! [Co-op Hospital Chaos]**

- [ ] Cari "ngeDOKTERkuy", "dokterkuy", dan "Hospital Chaos" di Roblox, YouTube, TikTok, dan Google. Catat game yang mirip
- [ ] Cari nama yang sama di basis data merek DJKI. Hasilnya bahan pertimbangan, bukan nasihat hukum
- [ ] Cek apakah nama Group, akun TikTok, dan YouTube masih kosong
- [ ] Tunjukkan judul ke 5 orang Indonesia dan 5 orang luar. Tanya "ini game tentang apa?"
- [ ] Lihat judul terpotong seperti apa di HP. Batas huruf judul dan deskripsi **belum dipastikan**, jadi lihat di form Creator Dashboard

Judul, gambar, dan deskripsi harus unik dan sesuai isi. Kata kunci yang tidak nyambung dan judul yang menonjolkan hadiah uang mengurangi jangkauan ([discovery](https://create.roblox.com/docs/discovery)).

**Group** ([dokumen](https://create.roblox.com/docs/projects/groups)):

- [ ] Dibuat pemilik yang sudah memenuhi §1. Biaya 100 Robux
- [ ] Game dipublikasikan dari Group **sejak awal**. Memindahkan game nanti belum kami pastikan aman untuk data dan produk
- [ ] Izin Alek dan Dhanes: edit dan publish. Izin uang hanya untuk yang perlu, dengan 2FA
- [ ] Bagi hasil tertulis di ADR, lihat [Monetisasi §9](Monetisasi.md#9-devex-dan-bagi-hasil)

## 5. Ikon, thumbnail, dan deskripsi

### Ikon

Kotak, minimal 512 × 512 piksel ([ikon](https://create.roblox.com/docs/production/publishing/experience-icons)). Satu dokter panik memegang pasien di atas kepala, latar kuning atau toska. Tanpa teks panjang. Harus terbaca di 150 × 150 piksel.

### Tiga ide thumbnail

| | A. Lemparan | B. Pasien kabur | C. Gelap gulita |
|---|---|---|---|
| Gambar | Pasien melayang di udara ke arah dokter lain yang siap menangkap | Pasien berbaju rumah sakit lari ke pintu, 3 dokter mengejar sambil terpeleset | Ruangan gelap, 4 pasang mata menyala, satu dokter memegang glow stick |
| Teks di gambar | CATCH! | GET BACK HERE! | WHO TURNED OFF THE LIGHTS? |
| Yang diuji | Aksi utama yang unik | Cerita lucu | Rasa penasaran |
| Level di gambar | L02 | L07 | L10 |

- Ukuran 1920 × 1080, 16:9. Untuk personalisasi Home, tiap gambar di bawah 3 MB. Pasang 2 sampai 5 thumbnail dan biarkan aktif bersamaan ([thumbnail](https://create.roblox.com/docs/production/promotion/thumbnails)).
- Thumbnail khusus wajib supaya game bisa muncul di Home ([discovery](https://create.roblox.com/docs/discovery)).
- Tidak ada darah, organ, atau `BoosterBlaster`. Merah hanya untuk alarm.
- Teks penting jauh dari tepi bawah karena bisa tertutup jumlah pemain.
- Adegan harus sungguh terjadi di game. Pakai render dari map asli.
- Siapkan versi teks Indonesia.

### Deskripsi Inggris

Untuk rilis berisi L01 sampai L12. Hapus baris yang isinya belum ada saat rilis.

```
You are a doctor. Technically.

Patients are pouring in, the floor is wet, and someone just threw a patient at you. Work together, cure everyone, and try not to zap your friends!

🩺 Check patients and find out what is wrong
🧪 Mix silly potions and throw them across the room
🏃 Catch patients who wake up and run away
💡 Keep going when the lights go out
🚢 Take your shift to a rocking hospital ship

Play with 1 to 4 players. Playing alone? The Intern will help. Mostly.

Every level adds a new machine and a new way for things to go wrong. Earn up to 3 stars, unlock skills, and dress up your doctor.

Works on phone, PC, and gamepad. No chat needed.

All illnesses and potions are made up. All levels are free to play.
```

### Deskripsi Indonesia

```
Kamu dokter. Secara teknis.

Pasien berdatangan, lantai licin, dan temanmu baru saja melempar pasien ke arahmu. Kerja bareng, sembuhkan semua orang, dan jangan sampai teman ikut kesetrum!

🩺 Periksa pasien dan cari tahu sakitnya
🧪 Racik ramuan aneh lalu lempar ke seberang ruangan
🏃 Tangkap pasien yang bangun dan kabur
💡 Tetap kerja walau mati lampu
🚢 Pindah tugas ke kapal rumah sakit yang goyang

Main 1 sampai 4 orang. Sendirian? Ada Dokter Magang yang membantu. Kadang-kadang.

Tiap level punya mesin baru dan kekacauan baru. Kumpulkan sampai 3 bintang, buka skill, dan dandani doktermu.

Bisa di HP, PC, dan gamepad. Tidak perlu chat.

Semua penyakit dan ramuan cuma karangan. Semua level gratis.
```

Jangan menulis alamat situs di deskripsi atau di dalam game. Tautan sosial hanya lewat fitur Social Links di halaman game, dan hanya terlihat oleh pengguna 16+ yang sudah cek umur ([social links](https://create.roblox.com/docs/production/promotion/social-media-links)).

## 6. Uji terbatas

Empat lingkaran. Pindah ke lingkaran berikutnya hanya kalau syaratnya lolos.

| Lingkaran | Siapa | Pengaturan | Yang dicari | Lanjut kalau |
|---|---|---|---|---|
| 1 | Dhanes dan Alek | Hanya akses Edit | Galat, data hilang, moderasi aset | 10 ronde berturut-turut tanpa galat penghenti |
| 2 | Orang yang diundang | Early testers atau Playtesters di Manage Access | Tutorial, rasa lempar, HP kelas menengah | L01 selesai tanpa dijelaskan oleh 5 orang baru |
| 3 | Publik 16+, tanpa promosi | Publik, "Exclude from recommendations" menyala | Teleport, server ramai, titik berhenti | Tidak ada data hilang, tiga keluhan terbanyak beres |
| 4 | Publik 16+, rekomendasi menyala | Publik penuh | 100 kali main yang memenuhi syarat | Gerbang §1 lolos |

Pengaturan akses ada di [publish games](https://create.roblox.com/docs/production/publishing/publish-games-and-places). Undangan early tester dibatasi 10 teman seumuran.

Lingkaran 1 sampai 3 adalah M3 dan belum punya toko. Toko masuk di antara lingkaran 3 dan 4, saat M4. Untuk penguji anak-anak, ikuti aturan di [Playtest](../06-Kerja/Playtest.md).

## 7. Metrik yang ditonton

Tidak ada target D1 yang berlaku untuk semua game. Dashboard menampilkan persentil 50 sampai 90 dibanding game serupa. Bagian seru harus tercapai dalam 5 menit ([retention](https://create.roblox.com/docs/production/analytics/retention)).

Sinyal Home menurut [discovery](https://create.roblox.com/docs/discovery), dan apa yang kita ubah:

| Sinyal | Kalau jelek, periksa |
|---|---|
| Rasio lihat jadi main | Ikon, thumbnail, judul |
| Keluar di bawah 60 detik | Waktu muat, layar pertama, apakah pemain langsung bisa bergerak |
| Keluar di 61 sampai 180 detik | Tutorial L01, antre pad, teleport gagal |
| Hari main per pemain | Alasan kembali: level berikutnya, skill, bonus harian |
| Waktu main | Tombol Next, jeda antar ronde |
| Hari main bareng teman | Undangan, pad pesta, jumlah pemain per ronde |

Metrik milik kita:

| Metrik | Kapan khawatir (nilai awal) |
|---|---|
| Masuk Lobby → mulai L01 | Di bawah 80% |
| Teleport berhasil | Di bawah 98% |
| Mulai L01 → selesai L01 | Di bawah 80% |
| Tamat L01 → mulai L02 | Di bawah 60% |
| Kegagalan menyimpan data | Berapa pun di atas 0. Hentikan rilis |

Batas khawatir itu tebakan kita, bukan standar Roblox. Ganti dengan persentil di dashboard setelah ada data.

## 8. Iklan

1. Jangan beriklan sebelum kebocoran di L01 beres. Pemain dari iklan tidak dihitung dalam pemeringkatan Home, jadi iklan tidak menutupi retensi yang jelek ([discovery](https://create.roblox.com/docs/discovery)).
2. Akun Group hanya bisa membayar dengan ad credit. Menukar Robux ke ad credit **tidak bisa dibatalkan** ([Ads Manager](https://create.roblox.com/docs/production/promotion/ads-manager)). Tukar sedikit dulu.
3. Minimal anggaran kampanye **belum dipastikan**. Lihat di form Ads Manager.
4. Kampanye 1: tujuan "Qualify for Roblox Kids and Select", hanya kalau hitungan 100 pemain macet.
5. Kampanye 2: tujuan "All plays" dengan 3 thumbnail di §5, setelah akses di bawah 16 terbuka.
6. Bandingkan biaya per main dan waktu sesi rata-rata per thumbnail. Hentikan kalau pemain iklan jauh lebih cepat keluar dari pemain biasa.

Tulis batas uang total di ADR sebelum mulai. Kalau habis, berhenti dan evaluasi. Jangan menambah di tengah jalan.

## 9. TikTok dan YouTube Shorts

Sepuluh ide yang memang terjadi di game:

| # | Judul video | 2 detik pertama | Dari level |
|---|---|---|---|
| 1 | "Pasiennya kabur pas dioperasi" | Pasien duduk tegak, semua dokter diam | L07 |
| 2 | "Dokter paling jago melempar pasien" | Pasien sudah melayang | L02 |
| 3 | "Jangan berdiri dekat dia" | Tombol zap ditekan, teman di belakang ikut kaku | L09 |
| 4 | "Satu bersin" | Satu "achoo", lalu kartu semua pasien berubah | L03 |
| 5 | "Kit terakhir di rumah sakit" | 4 dokter berebut satu kit | L08 |
| 6 | "Mati lampu pas lagi operasi" | Layar gelap, hanya suara panik | L10 |
| 7 | "Empat pasien turun dari satu ambulans" | Pintu ambulans terbuka, badan bertumpuk | L05 |
| 8 | "Lantai berjalan membawa pasienku" | Dokter lari di tempat | L06 |
| 9 | "Aku menyuruh Intern menjaga rumah sakit" | Intern berdiri menatap pasien yang marah | solo |
| 10 | "Troli ini benci aku" | Troli menabrak dokter yang baru saja berdiri | L04 |

Kalau sebuah adegan ternyata tidak bisa terjadi di game, ganti idenya. Jangan merekayasa.

- Rekam dari ronde sungguhan. Suara asli dan tawa lebih penting daripada editan.
- Lucunya harus jelas tanpa suara. Pakai teks Indonesia, dan versi Inggris untuk ide terbaik.
- Akhiri dengan nama game. Tautan ditaruh di profil atau deskripsi.
- Pakai [Share Link](https://create.roblox.com/docs/production/promotion/share-links) berbeda untuk TikTok, YouTube, dan komunitas, dengan nama kampanye jelas. Ini juga jalur yang dihitung Audience Expansion.
- Minta izin sebelum memakai suara atau nama pemain lain. Jangan menampilkan data anak.
- Simpan video terbaik untuk **setelah** akses di bawah 16 terbuka. Sebelum itu, sebagian besar penonton muda tidak bisa masuk.
- Video di halaman Roblox punya aturan sendiri: gameplay asli, tanpa narasi suara dan klaim promosi, maksimal 3 unggahan per bulan ([thumbnail](https://create.roblox.com/docs/production/promotion/thumbnails)).

## 10. Daftar periksa hari rilis

Hari rilis = lingkaran 4 dibuka atau akses di bawah 16 dinyalakan. Jalankan dua kali.

**Sebelum membuka**

- [ ] Semua gerbang M4 di [Roadmap](../06-Kerja/Roadmap.md) lolos
- [ ] Kuesioner sesuai build ini. Label masih Minimal atau Mild
- [ ] Status umur di Manage Audience difoto
- [ ] Versi yang dirilis ditandai di git. Versi sebelumnya bisa dikembalikan dan sudah dicoba
- [ ] Jumlah pemain maksimum tiap place benar di Creator Dashboard
- [ ] `ProcessReceipt` aktif di `Lobby` dan `Hospital`
- [ ] Semua ID produk memakai ID publik. Satu pembelian kecil dicoba dari akun biasa
- [ ] `DevLevelId` dan perintah uji tidak bekerja di server publik
- [ ] Ikon, 3 thumbnail, dan dua deskripsi tampil benar di HP dan PC
- [ ] Tidak ada fitur di deskripsi yang belum ada di game

**Setelah membuka**

- [ ] Dhanes dan Alek masuk dari akun biasa di HP, main L01 berdua, lalu solo
- [ ] Teleport berhasil 10 dari 10
- [ ] Data tersimpan setelah keluar masuk
- [ ] Log galat diperiksa tiap 15 menit pada jam pertama
- [ ] Tidak ada update lain hari itu, kecuali perbaikan galat berat

**Kembalikan versi lama kalau:** data hilang, pembelian hilang atau dobel, teleport gagal lebih dari 1 dari 10, atau L01 tidak bisa diselesaikan. Matikan toko dulu, kembalikan versi, baru cari sebabnya.

## 11. Empat minggu pertama setelah rilis

Ini urutan kegiatan, bukan perkiraan kerja. Kalau satu minggu belum beres, jangan lompat.

| Minggu | Fokus | Lakukan | Jangan |
|---|---|---|---|
| 1. Stabil | Galat, data, teleport, pembelian | Baca log tiap hari. Tonton 5 rekaman pemain baru. Balas laporan bug | Menambah fitur, mengubah harga, beriklan |
| 2. Pintu depan | Titik keluar di 60 dan 180 detik, L01 ke L02 | Perbaiki satu titik berhenti terbesar. Bandingkan data thumbnail | Mengubah lebih dari satu hal di L01 sekaligus |
| 3. Jangkauan | Video, komunitas, iklan kecil | Terbitkan 3 sampai 5 video. Lihat Share Link mana yang membawa pemain bertahan. Uji satu harga | Menambah produk baru |
| 4. Alasan kembali | Hari main per pemain | Umumkan L13. Coba satu kejadian mingguan secara manual. Rapat hasil: lanjut Bab 3 atau perbaiki inti | Menjanjikan tanggal ke pemain |

Pengumuman update di Roblox maksimal 60 karakter dan sekali per 3 hari ([events](https://create.roblox.com/docs/production/promotion/experience-events)).

Akhir minggu 4, jawab tertulis: di level mana pemain berhenti, apakah mereka main bareng, dan apakah yang membeli tetap kembali. Kalau pemain berhenti sebelum L03, Bab 3 menunggu.

## 12. Kejadian mingguan

Otomatisnya dibangun di **M5** dan harus berjalan tanpa update kode. Isinya hanya data: aturan yang sudah ada dengan angka berbeda.

| Nama | Perubahan | Level | Syarat isi |
|---|---|---|---|
| Slippery Week | Genangan dua kali lebih banyak | L03, L05 | L03 |
| Runaway Week | Tidur lebih pendek, pasien lebih sering kabur | L07, L08 | L07 |
| Butterfingers | Semua lemparan lebih jauh | L01 sampai L05 | L01 |
| Blackout Friday | Mati lampu dua kali | L10 | L10 |
| Noodle Week | Setengah pasien `BrokenBone`, troli dua kali lebih sering | L04, L05 | L04 |
| Achoo Season | Setengah pasien `Flu` | L03, L05 | L03 |

Aturan:

1. Mulai dan selesai di waktu tetap yang sama tiap minggu, dalam UTC, dan tampil di Lobby.
2. Main 3 ronde kejadian = kosmetik gratis. Ada satu saja per kejadian.
3. Kosmetik kejadian akan muncul lagi di putaran berikutnya. Tulis itu, supaya tidak ada rasa takut ketinggalan.
4. Ronde kejadian memberi Coins biasa dan **tidak** memberi bintang, karena ambang bintang dibuat untuk aturan normal.
5. Tidak ada produk Robux khusus kejadian.
6. Buat kejadian di Creator Dashboard supaya pemain bisa memilih "Notify Me". Maksimal 10 kejadian yang berjalan atau akan datang ([events](https://create.roblox.com/docs/production/promotion/experience-events)).

Kejadian dinilai dari hari main per pemain, dibanding minggu tanpa kejadian. Kalau tiga kejadian tidak menaikkan apa pun, berhenti dan buat level.
