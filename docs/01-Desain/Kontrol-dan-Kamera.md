# Kontrol dan Kamera

Tombol dasar ditetapkan [Kontrak Inti §4](../00-Dasar/Kontrak-Inti.md#4-kontrol). Dokumen ini menambah rinciannya. Angka adalah nilai awal.

## 1. Pemetaan lengkap

| Aksi | PC | HP | Gamepad | Kapan aktif |
|---|---|---|---|---|
| Jalan | WASD atau panah | Stik kiri | Stik kiri | Tidak sedang task atau tumbang |
| Aksi | E atau Spasi | Act | A | Ada target sah |
| Lempar | F | Throw | X | Memegang benda |
| Dash | Shift | Dash | B | Bergerak, jeda habis, tidak sedang task |
| Tos | Ketuk Q | Ketuk High five | Ketuk Y | Tidak sedang task |
| Roda ping | Tahan Q, gerakkan mouse | Tahan High five, geser | Tahan Y, stik kanan | Selalu, termasuk saat task |
| Tutup task | X atau tahan arah jalan 0,25 detik | X | B | Sedang task |
| Pengaturan | Tombol roda gigi | Tombol roda gigi | D-pad bawah | Selalu |

Catatan:

- Arah hadap = arah gerak terakhir. PC tidak membidik dengan mouse, supaya rasa lempar sama di semua perangkat.
- Input dibuat sebagai niat (`Act`, `Throw`, …), bukan tombol. Logika tidak boleh memeriksa `KeyCode`.
- Perangkat aktif diganti dari input terakhir. Petunjuk tombol di layar ikut berubah saat itu juga.

### Ketuk dan tahan

| Lama tekan tombol Tos | Hasil |
|---|---|
| di bawah 0,25 detik, dilepas | Tos |
| 0,25 detik atau lebih | Roda ping terbuka |
| Roda terbuka, lepas di tengah | Batal, tidak ada tos |
| Roda terbuka, lepas di satu arah | Ping dikirim |

Isi roda dan aturan batas ada di [Gameplay Inti §6](Gameplay-Inti.md#6-kerja-sama-tanpa-chat).

### Input yang ditahan sebentar

Aksi atau Lempar yang ditekan 0,12 detik sebelum bisa dijalankan tetap dihitung. Contoh: menekan Lempar tepat sebelum `PotionRecipe` selesai langsung melempar botolnya. Lempar yang ditahan saat task tidak dihitung.

## 2. Tata letak HP

HP dipegang mendatar. Ukuran memakai titik layar Roblox, dihitung di dalam area aman.

```
+--------------------------------------------------------------+
| [jam] [score + bintang]    [kartu pasien x4]      [roda gigi] |
|                                                              |
|                                                              |
|                      ruangan                                 |
|                                                              |
|                                                    (Dash)    |
|   ( stik )                            (High five)            |
|   ( kiri )          [petunjuk]           (Throw)   ( ACT )   |
+--------------------------------------------------------------+
```

| Elemen | Ukuran | Letak | Catatan |
|---|---|---|---|
| Stik kiri | 130 | Muncul di tempat jempol menyentuh, separuh kiri bawah | Radius mati 12% |
| Act | 96 | Kanan bawah, 28 dari tepi | Ikon berubah sesuai target |
| Throw | 76 | Kiri dari Act | Redup kalau tangan kosong |
| Dash | 64 | Di atas Act | Lingkaran jeda mengisi |
| High five | 64 | Antara Throw dan Dash | Ditahan = roda ping |
| Kartu pasien | 104 × 58 | Tengah atas, 4 terlihat | Sisanya "+2" |
| Tombol X task | 56 | Kanan atas panel task | Tidak dekat Act |

Aturan:

1. Area sentuh minimal 48 titik walau gambarnya lebih kecil. Jarak antar tombol minimal 10 titik.
2. Tombol tidak menutupi 60% lebar tengah layar.
3. Tombol lompat bawaan Roblox dimatikan. Stik bawaan diganti supaya letaknya konsisten.
4. Saat task terbuka, Act, Throw, dan Dash disembunyikan. Stik kiri tetap terlihat tipis, High five tetap ada untuk ping.
5. Pengaturan "Left-handed" menukar kiri dan kanan.
6. Pengaturan ukuran tombol: 85%, 100%, 120%.
7. Tablet memakai ukuran sama, tapi tombol tetap dekat tepi bawah, bukan di tengah tinggi layar.
8. Dua jempol harus bisa bekerja bersamaan: stik + Throw, stik + Dash.

Periksa di emulator: HP kecil 667 × 375, HP panjang 844 × 390, tablet 1024 × 768.

## 3. Tampilan PC dan gamepad

- Petunjuk tombol muncul di dekat target, mis. `E` Give Blue potion. Tidak ada barisan tombol permanen.
- Petunjuk yang sudah dipakai benar 5 kali mengecil jadi ikon saja. Tersimpan per akun.
- Gamepad memakai gambar tombol sesuai perangkat yang diberikan Roblox.
- Semua layar menu bisa dijalankan dengan gamepad: fokus awal jelas, B selalu kembali.
- Getar gamepad mengikuti tabel [Gameplay Inti §10](Gameplay-Inti.md#10-umpan-balik-wajib).

## 4. Kamera

Kamera `Scriptable`, menghadap ke dinding mesin, tidak bisa diputar pemain.

| Hal | PC dan gamepad | HP | Tablet |
|---|---|---|---|
| Yang terlihat | Seluruh ruangan 64 × 40 stud | Selebar ±42 stud | Selebar ±52 stud |
| Sudut turun | 58° | 58° | 58° |
| FOV | 35 | 35 | 35 |
| Jarak | Dihitung supaya ruangan muat + tepi 3 stud | Dihitung dari lebar yang diinginkan | Sama dengan HP |
| Mengikuti pemain | Tidak | Ya | Ya |

### Menghitung jarak

1. Hitung jarak untuk lebar: `lebar / (2 × tan(FOV/2) × rasio layar)`.
2. Hitung jarak untuk kedalaman: `40 × sin(58°) / (2 × tan(FOV/2))` + ruang untuk tinggi dinding.
3. Pakai yang terbesar. Hitung ulang saat ukuran jendela berubah.
4. Kalau hasilnya terlalu jauh pada layar sempit, pindah ke cara HP. Batasnya: satu dokter lebih kecil dari 34 titik di layar.

### Mengikuti di HP

- Pusat kamera = posisi pemain + 4 stud ke arah hadap + 2 stud ke arah dinding mesin.
- Gerak halus dengan waktu susul 0,18 detik. Zona diam 1,5 stud supaya tidak goyang saat berhenti.
- Pusat dibatasi supaya tidak memperlihatkan lebih dari 3 stud di luar ruangan.
- Saat melempar, kamera **tidak** mengejar benda.
- Saat task terbuka, kamera bergeser supaya pasien berada di bagian layar yang tidak tertutup panel.

### Yang di luar layar

Di HP, benda penting di luar layar diwakili ikon di tepi. Maksimal 4, urut dari yang paling mendesak:

1. Pasien henti jantung
2. Pasien kabur
3. `FuseBox` saat mati lampu
4. Ping teman
5. Pasien dengan Sabar di bawah 20%
6. Teman yang siap menangkap, hanya saat memegang benda

Ikon tepi bisa diketuk untuk melihat ke sana selama 1 detik. Pemain tidak bisa jalan ke arah yang salah karena kamera kembali sendiri.

### Goyangan

| Kejadian | Goyangan | Saat pengaturan mati |
|---|---|---|
| Pasien hilang | 0,25 detik, 0,4 stud | Kartu pasien bergoyang |
| Kesetrum | 0,2 detik, 0,5 stud | Bingkai berkedip satu kali |
| Badai | 0,4 detik per ombak, 0,6 stud | Lampu gantung bergerak |
| Kapal miring | Miring sampai 2° | 0° |

Hanya pemain yang dekat atau terlibat yang merasakan goyangan. Dinding depan yang menutupi pemain dibuat rendah di map, bukan ditransparankan lewat kode.

## 5. Bantuan bidik dari sisi pemain

Cara server memilih tujuan ada di [Gameplay Inti §3](Gameplay-Inti.md#3-pegang-taruh-lempar-tangkap). Bagian ini mengatur yang terlihat dan rasanya.

| Situasi | Tampilan |
|---|---|
| Memegang benda, ada tujuan | Lingkaran kuning di tujuan + busur titik-titik |
| Memegang benda, tidak ada tujuan | Busur pendek abu-abu ke arah hadap |
| Tujuan adalah teman | Ikon sarung tangan di atas teman itu |
| Teman sedang mengirim "Throw it to me!" | Lingkaran lebih tebal, kerucut ±32° |
| Tujuan di luar layar HP | Lingkaran di ikon tepi |

1. Perkiraan dihitung client dengan fungsi yang sama seperti server. Hasil akhir tetap milik server.
2. Tujuan dipertahankan selama masih dalam ±28° supaya lingkaran tidak berpindah-pindah.
3. HP: menahan Throw menampilkan busur dan memperlambat putaran hadap 40%. Dilepas = dilempar. Ketuk cepat langsung melempar.
4. PC dan gamepad: Throw melempar saat ditekan. Tidak ada tahan. Badan langsung mengambil ancang-ancang, lalu benda lepas 0,27 sampai 0,3 detik kemudian. Tujuannya dikunci saat tombol ditekan.
5. Dokter memegang benda dengan dua tangan, menghadap ke tujuan saat melempar, dan penangkap mengulurkan tangan sebelum benda sampai. Kaki tetap berjalan kalau pemain sedang berjalan. Posenya di `ThrowPoses`.
6. Pilihan **Aim help**: Normal (±24°) atau Strong (±32°). Pilihan ini gratis dan tersedia di semua perangkat. Tidak bisa dimatikan pada versi pertama.
7. Pasien selalu diutamakan ke tempat yang sesuai langkah berikutnya. Kalau tidak ada, ke ranjang kosong.

## 6. Aksesibilitas

| Kebutuhan | Yang disediakan | Tahap |
|---|---|---|
| Buta warna | Setiap warna punya bentuk atau ikon: ramuan, kabel, zona, tim | M1 |
| Tidak mendengar | Semua suara penting punya ikon atau gerak | M1 |
| Peka gerak | Matikan goyangan, miring, dan gerak kamera halus | M2 |
| Peka kilat | Matikan kilat rontgen, kejut, lampu berkedip, kamera penggemar | M2 |
| Penglihatan kurang | Ukuran teks 100, 120, 140%. Garis tepi target tebal | M2 |
| Satu tangan atau jari lambat | "Easy hold": semua tahan menjadi ketuk mulai dan ketuk selesai | M3 |
| Susah menekan berulang | Tidak ada task yang butuh ketukan cepat | M1 |
| Belum lancar membaca | Ikon selalu mendahului teks. Nama penyakit punya gambar | M1 |

Aturan tetap:

- Tidak ada kedipan lebih dari 3 kali per detik di area besar layar.
- Kontras teks terhadap latar minimal 4,5 banding 1.
- Warna tim: biru, oranye, pink, ungu, masing-masing dengan pola topi berbeda.
- "Easy hold" di `MagnetHold`: ketuk untuk mulai, ketuk lagi untuk lepas. Zona tetap sama.
- Pengaturan tersimpan di data pemain dan berlaku di Lobby serta Hospital.
- Pakai pilihan gerak berkurang dari Roblox kalau tersedia sebagai nilai awal. Ketersediaannya **belum dipastikan**; periksa properti `GuiService` di dokumentasi saat mengerjakan M2.

## 7. Pengaturan yang tersedia

| Pengaturan | Pilihan | Nilai awal |
|---|---|---|
| Music, Sound effects | 0 sampai 100 | 60, 100 |
| Camera shake | On, Off | On |
| Flashes | On, Off | On |
| Button size | 85, 100, 120% | 100% |
| Text size | 100, 120, 140% | 100% |
| Left-handed | On, Off | Off |
| Aim help | Normal, Strong | Normal |
| Easy hold | On, Off | Off |
| Vibration | On, Off | On |
| Intern | On, Off | On, hanya di Lobby |

## 8. Urutan uji

- [ ] Memutar stik dan menekan Throw bersamaan di HP sungguhan
- [ ] Menahan High five lalu melepas di tengah tidak menghasilkan tos
- [ ] Ganti dari keyboard ke gamepad saat task terbuka: petunjuk berubah, task tidak tertutup
- [ ] Panel task tidak menutupi pasien yang dikerjakan di layar 667 × 375
- [ ] Semua teks bahasa Indonesia muat di tombol pada ukuran 120%
- [ ] Jendela PC diubah menjadi kotak: ruangan tetap terbaca
- [ ] Orang baru bisa menebak fungsi Act dalam 10 detik
