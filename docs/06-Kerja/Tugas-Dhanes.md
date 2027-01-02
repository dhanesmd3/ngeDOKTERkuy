# Tugas Dhanes

Hanya Dhanes (dan Claude-nya) yang mengubah file ini. Cara pakai status ada di [Board](Board.md).

## Berkas yang sedang saya buka

Tulis file `.blend` / `.rbxm` di sini sebelum membukanya, hapus setelah selesai.

- (kosong)

## Permintaan untuk Alek

- Dari D-03, untuk `src/hospital/server/init.server.luau`: panggil `PlayerData.start()` tepat setelah `Net.start("Hospital")`. Saat ronde selesai, panggil `PlayerData.recordResult(player, result)` untuk tiap pemain yang berhak. Balasannya `nil` berarti tidak tersimpan, dan pemain itu perlu diberi tahu. Cara pakainya di [Data Pemain §2](../03-Teknis/Data-Pemain.md#2-pintu-masuk).
- Dari D-07, untuk A-08: saat pemain pulang ke Lobby, sertakan `TeleportData` yang sama seperti saat mereka datang ([Jaringan §8](../03-Teknis/Jaringan.md#8-teleport)). Lobby memakainya untuk sambutan, bintang yang terbang, dan tombol "Party up again".
- Dari D-09, untuk A-03: rumus lempar sudah ada di `src/sharedClient/ThrowRules.luau` (bantuan bidik, lengkung, perkiraan teman yang berlari). Tolong pakai yang itu supaya lemparan di level sama dengan di pojok lempar. Kalau angkanya perlu diubah, ubah di `Tuning.Throw`.
- Dari D-09, untuk A-03, 1 Januari 2027: barang sekarang punya dua gaya lempar di `Tuning.Throw.styles` (angka `item` yang lama tidak dipakai lagi dan boleh dihapus setelah cabang ini digabung), dan jatuhnya dihitung `Tumble.run(start, world)`. Contoh pemakaiannya di `src/lobby/server/Practice.luau` dan `src/sharedClient/ThrownView.luau`. Angka pasien tidak berubah.
- Dari D-25, 2 Januari 2027: tolong baca [ADR-0014](../07-Keputusan/ADR-0014.md). Usulannya, satu orang memegang tampilan satu tema: Dhanes klinik, Alek rumah sakit kota dan kapal. Isi level tidak berpindah. Kalau setuju, L01 sampai L03 memakai set ruangan klinik dari D-25, jadi dinding dan hiasannya tidak perlu dibuat lagi di A-12. Ada juga klinik uji yang bisa dimainkan (`src/clinic`). Kodenya boleh dipakai sebagai contoh untuk A-02 sampai A-05, tapi tidak wajib. Tiga botol (`Item_PotionBlue`, `Yellow`, `Pink`) ikut dibuat untuk klinik uji itu. Silakan dipakai atau diganti.
- Dari D-09, untuk A-02 atau A-05: pasang baju di Hospital dengan `Outfits.wear(character, suit, hat)`, memakai `equipped.Suit` dan `equipped.Hat` dari `PlayerData`, atau `Outfits.default(userId)` kalau kosong. Kalau dua dokter memilih warna yang sama, beri salah satunya warna lain untuk ronde itu.

## M0 Fondasi

### [~] D-01 Setujui fondasi bersama Alek
- **Tunggu:** tidak ada. Dikerjakan berdua dalam satu duduk, bersama A-01.
- **Wilayah:** `src/shared/`, `docs/00-Dasar/`
- **Baca dulu:** [Kontrak Inti](../00-Dasar/Kontrak-Inti.md), [Kontrak Data](../03-Teknis/Kontrak-Data.md)
- **Kerjakan:** baca `Types`, `Net`, `Tuning`, `LevelCatalog`; ubah yang tidak cocok; buat Group Roblox dan place uji masing-masing; putuskan ADR yang masih "Diusulkan".
- **Coba:** `rojo build` untuk dua project berhasil di dua komputer. Tekan Play di Studio, Output menampilkan `[Tests] … checks passed`.
- **Hasil:** isi `src/shared/` cocok dengan dokumen, jadi tidak ada yang diubah. Build dan tes lolos di komputer Dhanes. Belum: persetujuan 11 ADR berdua, komputer Alek, Group Roblox (ditunda), dan place uji.

### [~] D-02 Kit UI "Klinik Mainan"
- **Tunggu:** D-01
- **Wilayah:** `src/sharedClient/UI/`, `assets/ui/`
- **Baca dulu:** [UI](../04-Seni/UI.md)
- **Kerjakan:** `Style` (warna, huruf), tombol, kartu, bilah, jendela, bintang, dan penyesuaian ukuran layar. Boleh mengambil ide dari `Style.luau` di repo ngeBEDAHkuy.
- **Tidak termasuk:** layar jadi. Ini cuma komponennya.
- **Coba:** layar contoh yang memajang semua komponen, dicek di emulator HP kecil dan PC.
- **Hasil:** semua komponen di [UI §4](../04-Seni/UI.md) ada di `Gallery`, dicek di 667 × 375, 844 × 390, 1024 × 768, dan 1920 × 1080 tanpa area sentuh di bawah 48. Belum: stik gamepad asli (fokus dan tombol B baru lewat simulasi) dan HP sungguhan. Ikon masih karakter sementara.

### [~] D-03 PlayerData
- **Tunggu:** D-01, dan keputusan pustaka di [ADR](../07-Keputusan/README.md)
- **Wilayah:** `src/sharedServer/`
- **Baca dulu:** [Data Pemain](../03-Teknis/Data-Pemain.md)
- **Kerjakan:** muat, simpan, kunci sesi, versi data, dan fungsi `getProgress`, `recordResult`, `canPlay`.
- **Coba:** dapat bintang, keluar, masuk lagi, bintang masih ada. Buka dua sesi bersamaan, data tidak tertimpa.
- **Hasil:** `PlayerData` jalan di Lobby dengan data sementara Studio: simpan, lepas kunci saat keluar, muat lagi, `commit` tepat satu kali, teleport batal, simpan gagal, dan data versi lebih baru ditolak. Kunci dari server lain ditiru lewat data buatan, dan bintang setelah masuk lagi dicek dengan salinan data karena Studio memberi ID baru. Belum: DataStore sungguhan, dua server sungguhan, dan akun yang sama masuk dua kali; butuh experience uji.

### [~] D-04 Kerangka Lobby
- **Tunggu:** D-01
- **Wilayah:** `src/lobby/`, `lobby.project.json`, `assets/maps/Lobby.rbxm`
- **Baca dulu:** [Lobby](../01-Desain/Lobby.md)
- **Kerjakan:** ruang greybox: tempat muncul, 4 pad pesta, papan level, pojok latihan lempar, dan tempat kosong untuk toko.
- **Coba:** Local Server 4 pemain, semua bisa berkeliling tanpa tersangkut.
- **Hasil:** map 88 Part, muncul menghadap pad dan papan level, terbaca di 667 × 375. Local Server 4 pemain yang digerakkan skrip: masing-masing mencapai 12 tempat, tersendat 0 kali, dan tidak terjebak setelah jalan asal. Belum: dijalankan tangan manusia dan HP sungguhan. Pad, papan, dan pojok lempar baru bentuknya.

## M1 Bisa dimainkan

### [~] D-05 Pad pesta
- **Tunggu:** D-04, D-02
- **Wilayah:** `src/lobby/`
- **Kerjakan:** masuk/keluar pad, pemimpin, hitung mundur, batal kalau pemimpin pergi, maksimal 4.
- **Coba:** Local Server 4 pemain: gabung, keluar di tengah hitungan, pemimpin keluar.
- **Hasil:** semua aturan di [Lobby §3](../01-Desain/Lobby.md#3-pad-pesta) jalan. Dicek dengan 4 client di Local Server yang digerakkan skrip (29 pemeriksaan, termasuk data ngawur ke remote) dan tampilan 667 × 375. Belum: "Friends only" dengan dua akun yang benar-benar berteman, dan dicoba tangan manusia. Saat hitungan habis, pesta kembali ke pad dengan pesan "The Hospital is not open yet" sampai D-07. Tombol Play solo dan main tanpa simpan ikut D-07. Di HP kecil panel masih menutupi badan karakter.

### [~] D-06 Papan level
- **Tunggu:** D-02, D-03, D-04
- **Wilayah:** `src/lobby/`
- **Kerjakan:** 15 level per bab dengan bintang, kunci, dan syarat bintang dari `LevelCatalog`. Hanya pemimpin yang memilih.
- **Coba:** akun baru hanya bisa memilih L01. Setelah 1 bintang, L02 terbuka.
- **Hasil:** langkah Coba lolos dengan klik di Studio. Papan dicek di 667 × 375, 844 × 390, 1024 × 768, dan 1920 × 1080 dengan Text size sampai 140%, dan dengan 4 client: anggota melihat papan pemimpin dan tidak bisa memilih. Belum: ikon mesin baru dan kekacauan baru, karena datanya ada di data level Hospital dan ikonnya belum dibuat; gamepad asli dan HP sungguhan.

### [~] D-07 Teleport ke Hospital dan balik
- **Tunggu:** D-05, D-06
- **Wilayah:** `src/lobby/`
- **Baca dulu:** [Jaringan](../03-Teknis/Jaringan.md)
- **Kerjakan:** server pribadi per pesta, layar tunggu, coba ulang kalau gagal, dan sambutan saat kembali.
- **Coba:** di experience uji yang sudah dipublikasikan: 2 akun sampai di server yang sama, lalu kembali.
- **Hasil:** sisi Lobby selesai: satu server pribadi per pesta, layar tunggu, ulangan 1, 2, 4 detik, susulan untuk yang tertinggal, Play solo, main L01 tanpa simpan, dan sambutan saat pulang. Dicek dengan 4 client di Local Server yang digerakkan skrip (38 pemeriksaan) memakai teleport tiruan; `TeleportAsync` asli dipanggil di Studio dan gagalnya ditangani dengan rapi. **Belum: langkah Coba**, karena kedua place belum dipublikasikan dan ID-nya belum ada di `Assets.places`. Belum dibuat: gambar mesin baru di layar tunggu dan pesan "New version! One moment.".

### [~] D-08 Lobby jadi cantik
- **Tunggu:** D-04
- **Wilayah:** `assets/blender/Lobby*`, `assets/maps/Lobby.rbxm`, `lobby.project.json` (cahaya)
- **Baca dulu:** [Art Bible](../04-Seni/Art-Bible.md), [Pipeline Blender](../04-Seni/Pipeline-Blender.md)
- **Coba:** emulator HP lancar, pad dan papan level langsung terlihat dari tempat muncul.
- **Hasil:** halaman klinik mainan lengkap: gedung klinik, 4 pad berkursi warna, papan level dengan tiga bangunan bab, pojok lempar, pojok baju, toko, ambulans, dan cahaya cerah di `lobby.project.json`. Semuanya dari Part, bukan mesh Blender, karena mesh harus diunggah orang dulu. Diukur di Studio: 556 Part, paling banyak 36 draw call dan 93 ribu segitiga. Pad dan papan terlihat dari tempat muncul di emulator 667 × 375, 844 × 390, 1024 × 768, dan 1920 × 1080, dan 4 client yang digerakkan skrip mencapai 12 tempat tanpa tersendat. Belum: kelancaran di HP sungguhan. Toko, pojok baju, dan pojok lempar baru bentuknya.
- **Revisi rumah sakit, 31 Desember 2026:** halamannya dibuat ulang jadi depan rumah sakit (isi lengkap di [Lobby §2](../01-Desain/Lobby.md#2-tata-ruang)), dari 599 jadi 3.657 Part. Diukur di Studio dengan 1 pemain dari 6 sudut: paling banyak 58 draw call dan 143 ribu segitiga, tipis di bawah batas 150 ribu. Dicek dengan satu pemain yang digerakkan skrip: 264 tes, 10 papan nama, trampolin, masuk dan duduk di ambulans. Belum: tampilan 667 × 375 di map baru, HP sungguhan, dan beban saat Lobby penuh. Part-nya melewati batas 800 yang ditulis untuk level di [Performa](../03-Teknis/Performa.md).
- **Model Blender, 1 Januari 2027:** 11 model Blender menggantikan ranjang, boks bayi, ambulans, helikopter, kursi roda, maskot, boneka beruang, pintu masuk, dan menara. Diukur di Studio dengan 1 pemain dari 5 sudut setinggi pemain: paling banyak 149 ribu segitiga dan 93 draw call. Kalau kamera dijauhkan ke pojok belakang atas, 169 ribu, di atas batas 150 ribu. Model diunggah lewat akun pribadi Dhanes untuk tes, jadi harus diimpor ulang setelah Group ada. Belum: HP sungguhan, tampilan 667 × 375, dan Lobby penuh.

### [~] D-09 Baju dokter dan pojok latihan
- **Tunggu:** D-04
- **Wilayah:** `src/lobby/`, `src/sharedClient/`
- **Kerjakan:** 4 warna dokter, topi, dan boneka pasien yang bisa dilempar sambil menunggu teman. Pojok ini memakai modul lempar dari A-03; selama belum ada, pakai bola biasa.
- **Coba:** 2 pemain bisa saling lempar boneka sambil menunggu hitungan.
- **Hasil:** 4 warna baju dengan pola topi berbeda, 3 topi, cermin, pilihan yang tersimpan, dan pojok lempar dengan 6 boneka, ranjang sasaran, ranjang berjalan, dan penghitung tangkapan. Dicek dengan 4 client yang digerakkan skrip (38 pemeriksaan, termasuk 20 dari 20 lemparan tertangkap, boneka selalu di dalam pagar, dan data ngawur ditolak), serta tampilannya di 667 × 375, 844 × 390, 1024 × 768, dan 1920 × 1080. A-03 belum ada, jadi rumus lemparnya dibuat di `src/sharedClient/ThrowRules.luau` supaya bisa dipakai Hospital. Uji pad pesta tetap 33 dari 33 kalau semua client lancar. Kalau dua client sengaja dibuat 3 gambar per detik, beberapa pemeriksaan pad gagal, di versi ini maupun di versi sebelumnya. Belum: dicoba tangan manusia, HP dan gamepad asli, bunyi (belum ada berkas suara), dan tos. Baju dan boneka dari Part, bukan mesh Blender.
- **Revisi rumah sakit, 31 Desember 2026:** baju dan 6 boneka dibuat jauh lebih detail (baju 57 sampai 60 Part per pemain). Dicek satu pemain di avatar R15: baju biru dan oranye, dua topi, cermin, ambil, lempar ke ranjang, dan boneka jatuh. Belum: avatar R6, warna pink dan ungu di pemain, lempar antar pemain dengan boneka baru.
- **Model Blender, 1 Januari 2027:** baju, 3 topi, dan 6 boneka memakai mesh Blender (15 atau 16 mesh per pemain). Kalau mesh gagal dimuat, bentuk Part lama tetap tampil. Pola silang di topi ungu jadi cincin. Dicek dengan satu pemain R15 yang digerakkan skrip: 12 kombinasi baju dan topi, ambil dan lempar boneka ke ranjang, 264 tes. Belum: avatar R6, HP sungguhan, lempar antar pemain.
- **Rasa lempar, 1 Januari 2027:** dokter memegang boneka dengan dua tangan, lalu melempar dengan Ayun Bawah atau Lempar Atas (acak). Boneka memantul, terguling, dan menabrak pagar, tidak lagi menempel di lantai. Dicek di Studio dengan satu pemain R15 dan satu dokter bot yang digerakkan skrip: oper bolak-balik, ranjang, lantai, "Bonk!", ambil boneka yang masih terguling, data ngawur, 295 tes. Hitungan terpisah: 600 dari 600 lemparan ke ranjang tetap di kasur, sekitar 1,5 ms per lemparan di laptop. Belum: dua pemain sungguhan, jaringan lambat, avatar R6, HP, bunyi. Boneka belum saling membentur.

### [ ] D-10 Gerbang M1 bersama Alek
- **Tunggu:** D-07, A-10
- **Kerjakan:** jalankan daftar gerbang M1 di [Roadmap](Roadmap.md) dan isi [Playtest](Playtest.md) dari minimal 5 orang luar.
- **Diperiksa 31 Desember 2026: belum lolos.** Lobby siap, tapi belum ada level yang bisa dimainkan.

| Syarat | Keadaan | Yang kurang |
|---|---|---|
| 4 orang lewat pad sampai di server yang sama | Sisi Lobby lolos dengan teleport tiruan | Lobby dan Hospital dipublikasikan di satu experience uji, ID-nya diisi di `Assets.places`, dan A-08 |
| L01 sampai L03 selesai, solo dan berempat | Belum bisa dicoba | A-02 sampai A-07, A-09, A-11 |
| Orang baru menyelesaikan L01 tanpa dijelaskan | Belum bisa dicoba | A-06, A-07, A-09, lalu satu orang yang belum pernah main |
| Bintang tersimpan dan L02 terbuka setelah L01 | Sisi Lobby lolos dengan data Studio | A-10, dan DataStore sungguhan di experience uji |
| Minimal 5 orang luar mencoba | Belum ada | Semua baris di atas |

### [~] D-25 Set ruangan klinik
- **Tunggu:** tidak ada. Pemakaiannya di L01 sampai L03 menunggu Alek menyetujui [ADR-0014](../07-Keputusan/ADR-0014.md).
- **Wilayah:** `tools/blender/clinic/`, `assets/blender/Map_Clinic*`, `assets/blender/Prop_Clinic*`, `assets/models/` untuk nama yang sama, `src/clinic/`, `clinic.project.json`
- **Baca dulu:** [Art Bible](../04-Seni/Art-Bible.md), [Pipeline Blender §14](../04-Seni/Pipeline-Blender.md#14-set-ruangan)
- **Kerjakan:** lantai, dinding, jendela, pintu datang, pagar depan, meja penghalang, kursi tunggu, dan hiasan yang dipakai L01 sampai L05.
- **Tidak termasuk:** mesin, denah level, jalur troli, kios pasar, dan bay ambulans.
- **Coba:** susunan L01 dan L02 dari set ini terbaca di layar HP, dan mesin tetap lebih menonjol dari ruangannya.
- **Hasil sementara:** 14 potongan bangunan dan 9 hiasan jadi di Blender, lalu disusun jadi klinik uji yang bisa dimainkan di Studio dengan alur L01. Dicoba di satu jendela Studio dengan dokter yang digerakkan skrip: satu giliran penuh (6 pasien pulang, 6 dari 6 lemparan botol masuk), botol salah ditolak, pasien yang kehabisan sabar pergi, dan main lagi. Tampilan HP baru lewat layar tiruan. Belum: dicoba Dhanes, dua pemain sungguhan, HP sungguhan, dan impor model ke akun (paketnya `build/impor/Clinic_Pack.fbx`, dibuat dengan `pack_import.py`). Ambang bintangnya kemungkinan terlalu mudah selama pemeriksaan cuma menunggu: satu dokter skrip dapat 367, sedangkan tiga bintang butuh 190.

## M2 Bab 1 tamat

### [ ] D-11 L04 Noodle Arms
- **Tunggu:** D-10
- **Wilayah:** `Levels/L04`, `maps/L04`, `Machines/CastStation`, `Tasks/CastWrap`, `Events/RunawayTrolley`
- **Baca dulu:** [L04](../02-Level/L04-Noodle-Arms.md)
- **Coba:** daftar "Selesai kalau" di dokumen level.

### [ ] D-12 L05 Market Day (Ujian)
- **Tunggu:** D-11
- **Wilayah:** `Levels/L05`, `maps/L05`, `Events/Ambulance`
- **Baca dulu:** [L05](../02-Level/L05-Market-Day.md)
- **Coba:** daftar "Selesai kalau" di dokumen level.

### [ ] D-13 Analytics
- **Tunggu:** D-03
- **Wilayah:** `src/sharedServer/Analytics.luau`
- **Baca dulu:** [Analytics](../03-Teknis/Analytics.md)
- **Coba:** main L01 di experience uji, event mulai dan selesai muncul di Creator Dashboard.

### [ ] D-14 Terjemahan Indonesia
- **Tunggu:** D-10
- **Wilayah:** `src/shared/` (PR kecil), `src/sharedClient/UI/`
- **Coba:** ganti bahasa akun ke Indonesia, tidak ada teks Inggris tersisa di L01 sampai L03.

## M3 Uji terbatas

### [ ] D-15 L08 Wash Your Hands
- **Tunggu:** D-12, A-14
- **Wilayah:** `Levels/L08`, `maps/L08`, `Machines/{KitRack,Sink}`, `Tasks/ScrubKit`, `Events/DirtyKits`
- **Baca dulu:** [L08](../02-Level/L08-Wash-Your-Hands.md)
- **Coba:** daftar "Selesai kalau" di dokumen level.

### [ ] D-16 L09 Clear!
- **Tunggu:** D-15
- **Wilayah:** `Levels/L09`, `maps/L09`, `Machines/Defib`, `Tasks/Shock`, `Events/CardiacArrest`
- **Baca dulu:** [L09](../02-Level/L09-Clear.md)
- **Coba:** daftar "Selesai kalau" di dokumen level.

### [ ] D-17 Persiapan publik
- **Tunggu:** D-12
- **Wilayah:** `docs/05-Bisnis/`
- **Baca dulu:** [Peluncuran](../05-Bisnis/Peluncuran.md)
- **Kerjakan:** verifikasi kreator, syarat akses di bawah 16 tahun, kuesioner konten, cek nama di Roblox, ikon dan thumbnail pertama. **Mulai lebih awal**, karena sebagian syarat butuh waktu tunggu dari Roblox.

## M4 Monetisasi dan rilis awal

Jangan mulai sebelum gerbang M3 lolos.

### [ ] D-18 Koin dan toko
- **Tunggu:** gerbang M3 (A-18)
- **Wilayah:** `src/lobby/`, `src/sharedServer/`
- **Baca dulu:** [Monetisasi](../05-Bisnis/Monetisasi.md), [Katalog Produk](../05-Bisnis/Katalog-Produk.md)

### [ ] D-19 Pembelian Robux
- **Tunggu:** D-18
- **Wilayah:** `src/sharedServer/Purchases.luau`
- **Coba:** beli barang uji, matikan server tepat setelah beli, masuk lagi: barang diterima tepat satu kali.

### [ ] D-20 Pohon skill
- **Tunggu:** D-18
- **Wilayah:** `src/lobby/`, `src/sharedServer/`, `src/shared/` (PR kecil)
- **Baca dulu:** [Skill dan Perk](../05-Bisnis/Skill-dan-Perk.md)
- **Tidak termasuk:** efek di dalam ronde, itu A-19.

### [ ] D-21 Langganan
- **Tunggu:** D-19
- **Coba:** langganan aktif, habis, dan diperpanjang, semuanya terbaca benar oleh server.

### [ ] D-22 Rilis awal bersama Alek
- **Tunggu:** D-17, D-19, D-20, A-19
- **Kerjakan:** daftar periksa hari rilis di [Peluncuran](../05-Bisnis/Peluncuran.md).

## M5 Bab 3 tamat

### [ ] D-23 L13 Shake It Up
- **Tunggu:** D-22, A-21
- **Wilayah:** `Levels/L13`, `maps/L13`, `Machines/Mixer`, `Tasks/MixShake`, `Events/Storm`
- **Baca dulu:** [L13](../02-Level/L13-Shake-It-Up.md)

### [ ] D-24 L15 Outbreak at Sea (Ujian)
- **Tunggu:** D-23, A-22
- **Wilayah:** `Levels/L15`, `maps/L15`, `Events/BigOutbreak`
- **Baca dulu:** [L15](../02-Level/L15-Outbreak-at-Sea.md)

## Ide

- (kosong)
