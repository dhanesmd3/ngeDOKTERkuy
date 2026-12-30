# Bot Intern

Intern membuat solo terasa ramai tanpa memainkan gamenya untuk kamu. Batas dasar ada di [Kontrak Inti §9](../00-Dasar/Kontrak-Inti.md#9-bot-solo). Angka adalah nilai awal dari prototipe.

## 1. Kapan muncul

| Keadaan | Intern |
|---|---|
| Pesta 1 orang, `botEnabled = true` | Muncul sejak awal |
| Pesta 1 orang, `botEnabled = false` | Tidak ada |
| Pesta 2 sampai 4 orang | Tidak ada |
| Pesta menjadi 1 orang di tengah ronde, `botEnabled = true` | Masuk lewat pintu setelah 10 detik |
| Pemain kedua tidak pernah sampai | Dianggap pesta 1 orang |

Hanya ada satu Intern. Dia dihitung 0,6 pemain untuk jarak datang pasien. Ambang bintang tetap memakai kolom 1 pemain.

## 2. Boleh dan tidak

| Kerjaan | Boleh | Catatan |
|---|---|---|
| Mengangkat dan mengantar pasien | ya | Termasuk ke `ExitDoor` |
| Mengambil dan mengantar ramuan, kit, jantung | ya | |
| `PotionRecipe` | ya | 5 detik |
| `ScrubKit` | ya | 4,5 detik |
| `Shock` | ya, terlambat | Menunggu 8 detik setelah jantung berhenti |
| Mengepel | ya, prioritas rendah | Hanya kalau ada 3 genangan atau lebih |
| Membalas tos | ya | Kalau tidak sedang task |
| Menangkap lemparan | ya | Hanya kalau sedang kosong. Peluang berhasil 70% |
| `Checkup`, `CastWrap`, `XRayScan`, `GasDial`, `MixShake`, `MagnetHold` | hanya bantuan darurat | Lihat di bawah |
| `Surgery` | **tidak pernah** | Tidak ada pengaturan untuk menyalakannya |
| `AirPump` | tidak | Pemain solo menang lewat ketelitian |
| `WireMatch` | tidak | Dia berdiri di `FuseBox` dan melambai |
| `BoosterBlaster` | tidak | Dia memegang pasien supaya diam |
| Menangkap pasien kabur | tidak | Dia menunjuk dan berteriak |
| Melempar | tidak | Mengantar dengan berjalan |

**Bantuan darurat.** Pasien yang butuh task tersebut sudah menunggu 12 detik tanpa disentuh dan Sabarnya di bawah 50%. Intern lalu mengerjakannya dalam 1,5 kali waktu target. Ini mencegah ronde macet untuk pemula. Bantuan darurat mati untuk mesin yang baru diperkenalkan di level itu sampai pemain memakainya satu kali sendiri.

## 3. Prioritas

Diperiksa dari atas setiap kali dia selesai bertindak atau target hilang.

### Kalau tangannya penuh

1. Pasien → mesin langkah berikutnya yang kosong. Tidak ada: ranjang kosong. Tidak ada juga: berdiri di dekat mesin dan menunggu.
2. Kit steril → `OpTable` berisi pasien tanpa kit. Tidak ada: `KitRack`.
3. Jantung → meja `HeartSwap`. Tidak ada: `OrganFridge`.
4. Ramuan → pasien yang butuh warna itu. Tidak ada lagi: taruh di lantai dekat ranjang.
5. Kit kotor → `Sink`.
6. Alat kejut → pasien henti jantung. Tidak ada: kembalikan.
7. Pel → genangan terdekat. Habis: kembalikan.

### Kalau tangannya kosong

| Urutan | Pekerjaan | Syarat |
|---|---|---|
| 1 | Jawab ping "Help here!" atau "Need this!" | Termasuk kerjaan yang boleh. Berlaku 6 detik |
| 2 | Ambil alat kejut | Henti jantung sudah 8 detik, belum ada yang memegang alat |
| 3 | Antar pasien sembuh | Tidak ada pemain dalam 6 stud dari pasien itu |
| 4 | Angkat kit kotor dari meja yang ditunggu pasien | Meja tidak dipakai |
| 5 | Ambil kit untuk meja yang butuh | Pemain belum memegang kit |
| 6 | Ambil jantung untuk meja yang butuh | Pemain belum memegang jantung |
| 7 | Buat ramuan yang dibutuhkan | Mesin kosong dan listrik menyala |
| 8 | Pindahkan pasien ke langkah berikutnya | Mesinnya kosong |
| 9 | Bantuan darurat | Syarat di §2 |
| 10 | Cuci kit | Ada kit kotor |
| 11 | Mengepel | 3 genangan atau lebih |
| 12 | Menganggur | Berdiri dekat pemain, 6 sampai 8 stud |

Di dalam satu urutan, pilih pasien dengan langkah terjauh, lalu Sabar terkecil.

### Rem

- Tidak memindahkan pasien ke `Anesthesia` kalau sudah ada satu pasien tidur dan semua `OpTable` terisi. Tanpa rem ini dia membuat pasien bangun sendiri.
- Tidak mengambil pekerjaan yang sudah menjadi target tombol Aksi pemain selama 0,5 detik terakhir.
- Tidak memegang kit terakhir kalau pemain sedang menuju rak.
- Tidak menghalangi: di lorong sempit dia mundur kalau pemain datang dari depan.

## 4. Gerak dan rasa

| Hal | Nilai awal |
|---|---|
| Kecepatan | 13 stud/detik, 10,5 saat membawa pasien |
| Jeda berpikir setelah tiap tindakan | 0,35 detik |
| Jeda setelah task | 0,4 detik |
| Lama task | Tabel §2, atau 1,5 × waktu target |
| Membalas tos | Dalam 0,4 detik |
| Terpeleset, bersin, kesetrum | Sama seperti pemain |

Dia sengaja kikuk dalam tampilan, tidak dalam hasil: mencatat di papan, menyapa pasien, dan menjatuhkan pulpen saat menganggur. Setiap akan bekerja, ikon kecil di atas kepalanya menunjukkan tujuannya, mis. botol biru. Pemain harus bisa menebak apa yang akan dia lakukan.

Suaranya gumaman pendek, bukan kalimat. Teks balon paling banyak tiga kata dan tidak muncul saat ada peringatan besar.

## 5. Macet

| Tanda | Tindakan |
|---|---|
| Tidak maju 1 stud dalam 1 detik padahal punya rute | Hitung ulang rute |
| Tiga kali hitung ulang gagal | Tandai target itu "buruk" 8 detik, pilih kerjaan lain |
| Target dipakai pemain | Batalkan. Kalau memegang benda, jalankan aturan tangan penuh |
| Target pergi, mis. pasien kabur | Batalkan saat itu juga |
| Memegang benda sama 15 detik tanpa tujuan | Taruh di lantai, jangan ambil lagi 5 detik |
| Berada di dalam mesin atau dinding | Pindah ke titik lantai kosong terdekat |
| Diam 3 detik karena error | Hapus kerjaan, catat di log, mulai dari menganggur |
| Tiga kali error dalam satu ronde | Intern pamit "Coffee break!" dan keluar. Tenaga tim dihitung ulang |

Tidak pernah berteleport di depan pemain, kecuali saat berada di dalam dinding.

## 6. Bentuk logika

1. Fungsi murni `chooseJob(state, botState) -> Job?` memilih kerjaan. Bisa diuji tanpa Studio.
2. Pelaksana menjalankan rute dan memanggil **pintu masuk yang sama** dengan pemain (`act`), jadi semua syarat mesin ikut berlaku.
3. Intern tidak membuka panel task. Dia mengunci mesin, menunggu lama task, lalu memanggil hasil berhasil.
4. Keputusan dibuat paling sering 5 kali per detik. Gerak dihitung tiap langkah server.
5. Mesin baru harus mendaftarkan sikapnya: `botPolicy = "Always"`, `"Emergency"`, atau `"Never"`. Tanpa nilai, dianggap `"Never"`.

Contoh yang wajib lolos di `tests/`:

| Keadaan | Hasil |
|---|---|
| Pasien siap dioperasi, kit terpasang | Bukan `Surgery` |
| Henti jantung baru 3 detik | Bukan ambil alat kejut |
| Henti jantung 9 detik, alat di tempat | Ambil alat kejut |
| Dua pasien sembuh, Sabar 10 dan 60 | Antar yang Sabarnya 10 |
| Pemain memegang kit dan satu meja butuh kit | Bukan ambil kit |
| Satu pasien tidur, semua meja penuh, satu pasien butuh bius | Bukan pindah ke `Anesthesia` |

## 7. Menyetel

Target: solo dengan Intern mendapat koin sekitar 30 sampai 45% lebih banyak daripada solo tanpa Intern di level yang sama. Intern sendirian, tanpa masukan pemain, tidak boleh mendapat 1 bintang mulai L02.

| Yang terlihat | Ubah |
|---|---|
| Pemain merasa tidak berguna | Naikkan jeda berpikir ke 0,6, lalu waktu bantuan darurat ke 18 detik |
| Pemain kewalahan di L02 dan L03 | Turunkan waktu bantuan darurat ke 8 detik |
| Rebutan pekerjaan | Naikkan batas 0,5 detik di bagian Rem |
| Intern selalu menolong jantung lebih dulu | Naikkan penundaan 8 detik, paling banyak 12 |
| Tersangkut di satu map | Perbaiki lorong map, minimal 5 stud. Jangan menambah pengecualian di kode |

Catat per ronde uji: jumlah kerjaan per jenis, detik menganggur, jumlah hitung ulang rute, dan berapa kali kerjaan batal karena pemain.

- [ ] 20 ronde solo di L01 sampai L03 tanpa tersangkut lebih dari 3 detik
- [ ] Mematikan Intern di Lobby benar-benar menghilangkannya
- [ ] Teman keluar di tengah ronde: Intern masuk dan langsung berguna
- [ ] `FuseBox` tetap dikerjakan pemain, dan Intern tidak berputar-putar dalam gelap
