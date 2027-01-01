# Lobby

Pemilik: Dhanes. Lobby tempat menunggu yang sudah menyenangkan, bukan menu yang menghalangi. Tujuan utamanya: secepat mungkin masuk level bersama teman. Angka di sini nilai awal.

## 1. Alur

```mermaid
flowchart TD
    A[Masuk game] --> B{Data termuat?}
    B -- gagal --> B1[Coba lagi otomatis<br>tombol Play terkunci]
    B1 --> B
    B -- ya --> C{Pernah main?}
    C -- belum --> D[Kamera menunjuk pad<br>panah kuning di lantai]
    C -- sudah --> E[Bebas di Lobby]
    D --> F[Injak pad]
    E --> F
    E --> P[Tombol Play solo]
    F --> G[Pemimpin memilih level]
    G --> H[Hitung mundur 10 detik]
    H --> I{Teleport}
    P --> I
    I -- berhasil --> J[Hospital]
    I -- gagal --> K[Kembali ke pad<br>pesan dan coba lagi]
    K --> G
    J --> L[Layar hasil]
    L -- Lobby --> E
    L -- Replay / Next --> J
```

Pemain baru harus bisa mencapai L01 dengan dua tindakan: injak pad, lalu tekan Start. Level sudah terpilih otomatis.

## 2. Tata ruang

Lobby adalah halaman depan rumah sakit: pemain baru turun di depan pintu masuk, dan level dimulai dari sana. Ukuran sekitar 120 × 90 stud. Kamera di Lobby memakai kamera Roblox biasa, supaya pemain bisa melihat baju mereka dari dekat. Lompat boleh di Lobby.

| Area | Letak | Isi | Tahap |
|---|---|---|---|
| Tempat muncul | Tengah belakang | Langsung menghadap pad dan papan level | M0 |
| 4 pad pesta | Tengah | Tiap pad untuk 1 sampai 4 orang | M0 |
| Papan level | Di belakang pad | 15 level, bintang, kunci | M0 bentuk, M1 fungsi |
| Ruang latihan lempar | Kiri, 15 stud dari pad | Boneka pasien, ranjang, sasaran | M1 |
| Ruang ganti | Kanan depan | Warna baju, topi | M1 |
| Toko | Kanan belakang | Pintu tertutup "Opening soon" sampai M4 | M4 |
| Dinding rekor | Dekat papan level | Rekor pribadi per level | M2 |

Suasana di sekitarnya:

| Benda | Letak | Yang bisa dilakukan |
|---|---|---|
| Gedung rumah sakit | Belakang papan level | Dilihat saja: menara berlambang hati, sayap rawat inap, sayap Emergency, helipad dengan baling-baling berputar pelan |
| Garis pemandu di lantai | Dari tempat muncul | Hijau ke pad, kuning ke pojok lempar, ungu ke ruang ganti |
| Ambulans | Kanan | Bisa dimasuki dari belakang, ada 2 tempat duduk |
| 2 ranjang trampolin | Kiri dan kanan air mancur | Memantulkan pemain sekitar 15 stud |
| Kursi roda, bangku, halte | Tersebar | Bisa diduduki. Kursi roda tidak bisa jalan |
| Air mancur maskot hati, gapura, skuter, taman | Halaman | Hiasan |

Tidak ada lambang palang dalam warna apa pun. Penanda rumah sakitnya hati, garis detak, dan huruf H. Tulisan di papan nama dipasang oleh `Scenery` di client, jadi bisa diterjemahkan.

Batas pemain Lobby awal: 20 orang. Tidak ada kegiatan di Lobby yang menghasilkan Coins.

## 3. Pad pesta

Setiap pad adalah lingkaran bergaris 4 tempat duduk mainan. Papan kecil di atasnya menunjukkan level, pemimpin, dan jumlah orang.

### Keadaan pad

| Keadaan | Masuk | Yang terlihat | Keluar |
|---|---|---|---|
| `Empty` | tidak ada orang | "Step in!" | Seseorang masuk → `Choosing` |
| `Choosing` | ada pemimpin | Layar level untuk pemimpin, "Waiting for …" untuk anggota | Start → `Countdown` |
| `Countdown` | level sah | Angka 10 ke 0 | 0 → `Teleporting`; pemimpin batal → `Choosing` |
| `Teleporting` | hitungan habis | Pintu pad tertutup, layar tunggu | berhasil → `Empty`; gagal → `Choosing` |

### Aturan

1. Orang pertama di pad menjadi pemimpin. Mahkota kecil di atas kepalanya.
2. Masuk pesta = berdiri di pad 0,5 detik. Keluar = melangkah keluar atau menekan Leave.
3. Pemimpin pergi: orang yang paling lama di pad menjadi pemimpin. Hitung mundur batal. Kalau pemimpin baru belum membuka level itu, pilihan kembali ke level tertingginya.
4. Pad penuh menolak orang kelima dengan dorongan lembut.
5. Pemimpin bisa menekan "Friends only". Pad lalu hanya menerima teman Roblox dari pemimpin.
6. Pemimpin bisa mengeluarkan anggota. Yang dikeluarkan tidak bisa masuk pad itu selama 60 detik.
7. Anggota baru saat hitungan di bawah 3 detik ditolak supaya daftar teleport tidak berubah.
8. Pemimpin yang tidak melakukan apa pun selama 45 detik diberi peringatan, lalu dipindah ke luar pad 15 detik kemudian.
9. Start tersedia untuk 1 orang juga. Pilihan "Bring the Intern" muncul hanya kalau pesta berisi 1 orang.
10. Hitungan bisa dipercepat menjadi 3 detik kalau semua orang menekan Ready.

Tombol **Play solo** di layar memakai level terakhir yang bisa dilanjutkan dan melewati pad.

## 4. Papan level

- Tiga bab ditampilkan sebagai tiga gambar: klinik kecil, rumah sakit kota, kapal.
- Tiap level menampilkan nama, 0 sampai 3 bintang, mesin baru, dan ikon kekacauan baru.
- Data berasal dari `LevelCatalog` dan data pemain di server.

| Keadaan level | Tampilan | Bisa dipilih pemimpin |
|---|---|---|
| Terbuka, belum punya bintang | Terang + tulisan "New" | ya |
| Sudah berbintang | Bintang + rekor pribadi | ya |
| Terkunci karena level sebelumnya | Gembok + "Get 1 star in L03" | tidak |
| Terkunci karena bintang bab | Gembok + "6 / 8 stars" | tidak |
| Terkunci tapi sudah punya bintang dari ikut teman | Gembok + bintang + "Saved for later" | tidak |
| Belum dirilis | Siluet "Coming soon" | tidak |

Anggota melihat papan milik pemimpin. Kalau level lebih tinggi dari progres mereka, muncul catatan: "You can play this now. Your stars are saved." Aturan buka lengkap ada di [Skor dan Progresi §6](Skor-dan-Progresi.md#6-buka-level).

## 5. Teleport

Urutan di server Lobby:

1. Kunci daftar anggota dan level.
2. Periksa lagi: pemimpin masih ada, level terbuka untuknya, 1 sampai 4 orang, data semua anggota termuat.
3. Simpan data semua anggota.
4. Buat satu server pribadi untuk pesta dan kirim semua anggota dalam satu panggilan.
5. Isi `TeleportData` persis seperti [Kontrak Inti §11](../00-Dasar/Kontrak-Inti.md#11-data-yang-berpindah-lobby--hospital).
6. Client menampilkan layar tunggu berisi nama level, mesin baru, dan satu tips bergambar.

Cara memanggil API ada di [Jaringan](../03-Teknis/Jaringan.md).

### Kasus gagal

| Kasus | Yang dilakukan game | Yang dilihat pemain |
|---|---|---|
| Panggilan teleport error | Ulang 3 kali dengan jeda 1, 2, 4 detik | "Ambulance won't start. Trying again..." |
| Tiga kali gagal | Pad kembali ke `Choosing`, pesta tetap utuh | "Couldn't start. Try again?" Tombol Start di panel pad dipakai untuk mencoba lagi |
| Satu anggota gagal, yang lain berangkat | Kirim ulang dia ke server yang sama sekali lagi | "Catching up with your party..." |
| Anggota itu gagal lagi | Dia kembali ke Lobby, ronde tetap jalan | "Your party started without you" |
| Anggota keluar saat hitungan | Hitungan lanjut tanpa dia | Kursinya kosong |
| Data belum termuat | Start terkunci | Ikon putar di kursi orang itu |
| Data gagal dimuat terus | Boleh main L01 tanpa simpan setelah persetujuan pemain | "Progress won't be saved" |
| Layar tunggu lebih dari 30 detik | Tampilkan tombol kembali | "Back to pad" |
| `TeleportData` kosong atau palsu di Hospital | Hospital memakai `L01` | L01 dimulai |
| Server dimatikan untuk pembaruan (belum dibuat) | Pad ditutup, orang dipindah ke server Lobby baru | "New version! One moment." |

Hospital menunggu anggota yang terdaftar paling lama 15 detik setelah orang pertama datang, lalu mulai dengan yang ada. Orang yang tiba setelah itu dikirim kembali ke Lobby dengan pesan yang jelas.

## 6. Ruang latihan lempar

Tujuannya membuat orang bermain sambil menunggu dan belajar melempar tanpa dibaca-bacai.

| Isi | Cara kerja |
|---|---|
| Boneka pasien | 6 tokoh berbeda di boks bayi. Diambil dan dilempar dengan modul lempar yang sama dengan level |
| Ranjang sasaran | Mengeluarkan konfeti saat kena, lalu boneka kembali ke rak. Bunyi menyusul saat berkas suara sudah ada |
| Sasaran bergerak | Ranjang beroda yang maju mundur |
| Penghitung tangkapan | Angka tangkapan beruntun antar pemain, kembali ke 0 saat jatuh |
| Papan petunjuk | Tiga gambar: ambil, hadap, lempar |

- Dua gaya lempar dipilih acak setiap boneka diambil ([Gameplay Inti §3](Gameplay-Inti.md#3-pegang-taruh-lempar-tangkap)).
- Boneka yang jatuh memantul dari lantai dan pagar, terguling, lalu diam. Boleh diambil lagi selagi terguling.
- Boneka yang masuk ranjang berbaring 1,6 detik, lalu kembali ke rak.
- Kontrol dan bantuan bidik sama persis dengan di level. Kamera tetap kamera Lobby. Tos menyusul bersama A-03.
- Teman bertangan kosong menangkap sendiri. Teman yang sudah memegang boneka kena "Bonk!" dan boneka memantul.
- Tidak ada Coins. Kalau diberi hadiah, orang akan berdiam di sini.
- Boneka paling banyak 6 di ruangan dan kembali ke rak setelah 20 detik tidak disentuh.
- Boneka tidak bisa keluar dari pagar rendah, supaya tidak mengganggu pad.
- Pemain di pad tidak bisa ditimpuk.

## 7. Ruang ganti

M1: 4 warna baju dan 3 topi (topi bedah, topi cermin, topi tinggi), semuanya gratis. Panelnya terbuka saat berdiri di panggung bundar depan cermin dan tertutup saat turun. Pola di atas topi mengikuti warna baju, jadi warna tetap terbaca tanpa melihat warna. Yang belum memilih mendapat warna dari UserId-nya. Kalau dua orang di pesta memakai warna sama, Hospital memberi warna lain di ronde itu supaya cincin pemain tetap beda. Avatar Roblox tetap dipakai sebagai badan; baju dokter menjadi lapisan luar: baju berkerah V dengan saku, tali pinggang, stetoskop, kartu nama, dan sepatu.

## 8. Toko

Dibangun di **M4**, setelah gerbang M3. Isi dan harga ada di [Monetisasi](../05-Bisnis/Monetisasi.md) dan [Katalog Produk](../05-Bisnis/Katalog-Produk.md).

Aturan tempatnya:

1. Toko adalah ruangan yang didatangi. Tidak ada jendela toko yang terbuka sendiri.
2. Pad dan toko berjauhan. Orang tidak bisa menekan beli karena salah ketuk saat hitungan.
3. Selama hitung mundur dan layar tunggu, semua tombol beli mati.
4. Barang ditampilkan di boneka pajangan dan bisa dicoba di cermin sebelum dibeli.
5. Sebelum M4, pintunya berisi lelucon "Doctor went to buy glue", tanpa janji tanggal.

## 9. Kembali dari level

Layar hasil muncul di **Hospital**:

| Tombol | Siapa | Hasil |
|---|---|---|
| **Next** | Pemimpin | Level berikutnya kalau terbuka untuk pemimpin. Kalau belum, tombol menampilkan syaratnya |
| **Replay** | Pemimpin | Level yang sama di server yang sama |
| **Lobby** | Siapa saja | Hanya orang itu yang kembali |

- Anggota bisa menekan "I want this" pada Next atau Replay. Pilihan mereka terlihat sebagai ikon.
- Pemimpin tidak memilih selama 30 detik: semua kembali ke Lobby bersama.
- Next memeriksa hak pemimpin dari data yang baru disimpan. Hak itu tidak datang dari client.
- Pemimpin pergi: hak memilih pindah ke pemain terlama di server.

Saat tiba di Lobby:

1. Data dimuat ulang dari simpanan, bukan dari `TeleportData`.
2. Bintang baru terbang ke papan level. Level yang baru terbuka membuka gemboknya.
3. Pemain muncul dekat pad, bukan di tempat muncul awal.
4. Pesta yang kembali bersama mendapat tombol "Party up again" selama 60 detik, yang memindahkan semuanya ke satu pad kosong.
5. Kalau penyimpanan masih berlangsung, papan menampilkan "Saving..." dan tidak menampilkan angka lama.

## 10. Urutan uji

- [ ] Akun baru sampai di L01 tanpa membuka menu apa pun
- [ ] 4 orang masuk pad, satu keluar di hitungan 2, tiga orang tetap berangkat
- [ ] Pemimpin keluar di hitungan 1: tidak ada yang terkirim
- [ ] Pemimpin baru yang belum membuka level tidak bisa memulainya
- [ ] Teleport dibuat gagal: pesta utuh dan bisa mencoba lagi
- [ ] Dua pad berangkat di detik yang sama: dua server berbeda
- [ ] Pemain menekan Lobby sendirian saat tiga lainnya menekan Next
- [ ] Pad dan papan terlihat jelas di HP 667 × 375 dari tempat muncul
