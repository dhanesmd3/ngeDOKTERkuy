# Pasien dan Penyakit

ID penyakit dan urutan langkah ikut [Kontrak Inti §7](../00-Dasar/Kontrak-Inti.md#7-penyakit-id-tetap). Angka di sini nilai awal.

## 1. Dua hal yang disimpan terpisah

Jangan membuat satu daftar status raksasa. Pasien punya **tempat** (satu nilai) dan **kondisi** (beberapa nilai yang bisa berlaku bersamaan).

### Tempat

```mermaid
stateDiagram-v2
    [*] --> Arriving
    Arriving --> Placed: ranjang kosong
    Arriving --> Floor: ambulans dan ranjang penuh
    Placed --> Held: diangkat
    Held --> Placed: ditaruh di tempat yang cocok
    Held --> Flying: dilempar
    Flying --> Placed: mendarat di tempat yang cocok
    Flying --> Held: ditangkap teman
    Flying --> Floor: jatuh
    Floor --> Held: diangkat
    Placed --> Running: Tidur habis atau Sabar habis
    Held --> Running: Tidur habis atau Sabar habis
    Floor --> Running: Tidur habis atau Sabar habis
    Running --> Held: ditangkap
    Placed --> Wandering: Sleepwalk mulai jalan
    Held --> Wandering: Sleepwalk lepas setelah 6 detik
    Floor --> Wandering: Sleepwalk belum diberi Booster
    Wandering --> Held: diangkat
    Wandering --> Floor: kena Booster
    Wandering --> Running: Sabar habis
    Held --> Gone: sembuh dan sampai ExitDoor
    Flying --> Gone: sembuh dan masuk ExitDoor
    Running --> Gone: lolos lewat ExitDoor
    Placed --> Gone: henti jantung habis waktu
    Floor --> Gone: henti jantung habis waktu
    Gone --> [*]
```

`Gone` menyimpan alasan: `Discharged`, `RanAway`, atau `Transferred`. Dua yang terakhir dihitung hilang.

### Kondisi

| Field (usul) | Isi | Berlaku |
|---|---|---|
| `illness` | ID penyakit | Sejak datang. Tidak dikirim ke client sebelum diperiksa |
| `steps`, `stepIndex` | Langkah dan posisi sekarang | Sejak datang. `Checkup` adalah langkah pertama |
| `patience` | 0 sampai 125 | Sejak menempati ranjang atau lantai |
| `sleep` | kosong atau 0 sampai 50 | Setelah `Anesthesia`, sampai operasi selesai |
| `arrestLeft` | kosong atau 0 sampai 24 | Selama `CardiacArrest` |
| `infected` | ya atau tidak | Setelah tertular. Satu kali per pasien |
| `calmed` | ya atau tidak | Setelah tertangkap karena kabur marah |
| `surgeryPhase` | 0 sampai 3 | Tidak pernah mundur |
| `potion` | warna ramuan | Dipilih saat datang |
| `trait` | ID sifat atau kosong | Dipilih saat datang |
| `workedBy` | siapa yang mengerjakan | Selama task terbuka |

Aturan urutan pemeriksaan tiap langkah server: henti jantung → Tidur → Sabar → bersin → gerak. Dengan urutan ini satu pasien tidak bisa memicu dua akhir sekaligus.

## 2. Sabar

| Keadaan | Kecepatan berkurang |
|---|---|
| Menunggu di pintu datang | 0 |
| Di ranjang, mesin, lantai, atau tangan | ×1 |
| Sedang dikerjakan | 0 |
| Tidur karena bius | ×1 |
| Kabur karena bangun | ×0,4 |
| Jalan tidur | ×1 |
| Henti jantung | 0. Hitungan 24 detik yang berjalan |

| Perubahan | Nilai |
|---|---|
| Ramuan benar | +15 |
| Jantung kembali berdetak | +25 |
| Pasien marah tertangkap pertama kali | diisi ke 25 |
| Jatuh ke lantai | −5 |
| Kesalahan task | Lihat [Mesin](Mesin.md) |

Batas atas 125. Tampilan di kartu dan di atas kepala:

| Sisa | Warna bilah | Wajah | Ikon |
|---|---|---|---|
| di atas 50% | hijau | santai | jam |
| 20 sampai 50% | kuning | mengetuk kaki | jam miring |
| di bawah 20% | merah berkedip | merah padam, berdiri di ranjang | tanda seru + suara gerutu |

**Saat Sabar habis:**

- **L01:** pasien berjalan pulang sambil cemberut. Tidak perlu dikejar. Dihitung hilang.
- **Mulai L02** (`RunawayPatient` ada di `chaos` data level): pasien lari ke `ExitDoor`. Dia baru dihitung hilang saat melewati pintu. Tertangkap pertama kali = Sabar menjadi 25 dan `calmed = true`. Habis untuk kedua kali = pergi tanpa bisa ditenangkan lagi.

## 3. Tidur dan bangun

1. `Anesthesia` selesai → Tidur 50 detik.
2. Tidur terus berkurang saat digendong, menunggu, dan dioperasi. Mati lampu membuatnya ×1,6.
3. `AirPump` menambah 4 detik per pompa, paling banyak 50.
4. Tanda: kuning di 15 detik, kelopak mata bergetar di 10, merah + dengkuran tersendat di 7.
5. Operasi selesai sebelum habis → Tidur dihapus. Pasien tenang dan tidak bisa bangun kabur.
6. Habis → pasien duduk tegak, berteriak "WAIT, WHAT?!", lalu kabur. Langkahnya kembali ke `Anesthesia`. Fase operasi tersimpan.

## 4. Kabur dan rute

Ada dua jenis, dibedakan supaya pemain bisa membaca niatnya:

| | Bangun kaget | Marah |
|---|---|---|
| Pemicu | Tidur habis | Sabar habis |
| Rute | 4 titik acak dulu, lalu ke pintu | Langsung ke pintu |
| Kecepatan | 14 stud/detik | 10 stud/detik |
| Tanda | Baju pasien berkibar, bintang di kepala | Uap dari telinga |
| Setelah ditangkap | Harus dibius lagi | Lanjut langkah terakhir |

Aturan rute:

1. Grid rute 1,65 stud, dibuat sekali saat map dimuat. Titik bebas = tidak tertutup mesin dan dinding dengan jarak 1,5 stud.
2. Titik acak dipilih minimal 11,5 stud dari dokter terdekat, supaya dia tidak berlari ke pelukan pemain.
3. Setelah 4 titik, peringatan "Heading for the exit!" muncul dan pintu berkedip.
4. Rute dihitung ulang kalau pasien tidak maju 1 stud dalam 1 detik.
5. Lantai berjalan, kemiringan, genangan, dan troli memengaruhi pasien juga. Menginjak genangan membuatnya jatuh 0,8 detik. Itu kesempatan emas menangkap.
6. Pasien kabur tidak menabrak dokter dan tidak menjatuhkan benda.

Menangkap: Aksi dalam 5,8 stud, tangan kosong. Tidak ada lompatan atau tekan cepat. Dokter lebih cepat dari pasien, jadi satu orang selalu bisa mengejar kalau dia tidak terhalang.

## 5. Tertular

1. Pasien `Flu` bersin tiap 7 sampai 10 detik selama belum minum ramuan, tidak digendong, dan tidak henti jantung.
2. Bersin membuat awan hijau di depan wajah: radius 4,6 stud, hidup 5 detik.
3. 50% bersin juga meninggalkan genangan ingus.
4. Pasien lain dalam 9 stud, sedang berbaring, dan belum kebal: 40% kemungkinan tertular.
5. Tertular = langkah `Potion` disisipkan **sebelum langkah yang sedang ditunggu**, setelah `Checkup`. Warna ramuannya memakai `potion` pasien itu. Kalau dia sedang dikerjakan, task tertutup.
6. Satu pasien hanya bisa tertular sekali. Pasien sembuh, `Flu`, dan pasien tidur karena bius kebal.
7. Pasien yang tertular tidak ikut bersin, kecuali data level menyalakan `chainInfection` (dipakai kejadian `BigOutbreak`).
8. Dokter di dalam awan lebih dari 1,1 detik ikut bersin: tumbang 0,6 detik dan benda terlempar. Kebal 9 detik.

Pencegahan yang bisa dipelajari pemain: obati `Flu` dulu, pisahkan ranjangnya, atau gendong dia keluar dari barisan. Pasien yang digendong tidak bersin.

## 6. Sepuluh penyakit

Tiga titik `Checkup` selalu kepala, dada, perut. Satu gejala khas, satu petunjuk, satu normal. Gejala ditulis dalam Inggris sebagai sumber.

| ID | Kepala | Dada | Perut | Tampilan sebelum diperiksa | Bayaran dasar |
|---|---|---|---|---|---|
| `Tummy` | Queasy face | Normal | **Grumble grumble** | Memegang perut, gelembung kecil | 30 |
| `Flu` | **Runny nose** | Wheezy squeak | Normal | Hidung merah muda, bersin | 35 |
| `BrokenBone` | Seeing stars | **Arm goes boing** | Normal | Lengan bergoyang seperti mi | 45 |
| `Mystery` | Confused | ??? | **???** | Tanda tanya berputar di mata | 50 |
| `Swallowed` | Drooling | Normal | **Something rattles** | Perut bergetar dan berbunyi | 60 |
| `Appendix` | Cold sweat | Normal | **Angry growl** | Perut kanan berdenyut | 50 |
| `HeartSwap` | Pale and blue | **Thump... clunk** | Normal | Dada berbunyi mesin rusak | 85 |
| `Sleepwalk` | **Snoring, eyes open** | Slow yawn | Normal | Tangan terulur ke depan | 45 |
| `Combo` | **Two color spots** | Hiccup and giggle | Bubbly | Pipi kiri dan kanan beda warna | 60 |
| `Magnetitis` | Hair points north | **Buzzing** | Clink clink | Sendok menempel di badan | 65 |

Gejala tebal adalah pembeda. Pemain yang hafal boleh menebak setelah melihat satu titik.

### Rincian

**`Tummy`**: `Checkup` → `Potion`. Pasien pertama game ini. Di L01 dia tidak punya sifat dan memakai Sabar 125 penuh.

**`Flu`**: `Checkup` → `Potion`. Satu-satunya penyakit yang makin berbahaya kalau dibiarkan. Selesai minum, awannya hilang dan dia mengacungkan jempol.

**`BrokenBone`**: `Checkup` → `Cast`. Digendong dengan lengan terseret di lantai. Lengan mi bisa menyapu barang kecil, hanya tampilan.

**`Mystery`**: `Checkup` → `XRay` → `Cast` atau `Potion`. Kartu menampilkan dua ikon samar dengan tanda tanya sampai rontgen selesai.

**`Swallowed`**: `Checkup` → `XRay` → `Anesthesia` → `Surgery`. Benda di rontgen sama dengan benda yang ditarik saat operasi. Setelah pulang, bendanya dibawa sebagai kenang-kenangan.

**`Appendix`**: `Checkup` → `Anesthesia` → `Surgery`. Lebih pendek dari `Swallowed`, tapi fase dua butuh urutan yang benar.

**`HeartSwap`**: `Checkup` → `Anesthesia` → `Surgery` dengan jantung donor. Jantung lama tampil sebagai mainan retak berwarna abu-abu.

**`Sleepwalk`**: `Checkup` → `Booster`. Selama 20 detik pertama dia mendengkur di ranjang. Setelah itu, atau begitu selesai diperiksa, dia berjalan 8 stud/detik antar titik acak. Kalau belum diperiksa, tangkap dan kembalikan ke ranjang; dia diam 8 detik lagi. Balon ramuan yang mengenai pasien belum diperiksa hanya membasahi.

**`Combo`**: `Checkup` → `Potion` campuran. Kartu menampilkan dua bahan dan hasilnya. Memberi satu bahan dasar dihitung ramuan salah.

**`Magnetitis`**: `Checkup` → `MRI` → `Potion`. Sebelum `MRI`, benda logam di lantai dalam 6 stud meluncur pelan ke arahnya. Dia tidak menarik kit yang sudah terpasang.

### Hal yang berlaku untuk semua

- Ramuan boleh diberikan di tempat pasien berbaring mana pun, tidak harus di `Bed`.
- Pasien di lantai tidak bisa minum, diperiksa, atau dikerjakan. Angkat dulu.
- `CardiacArrest` hanya memilih pasien yang sudah diperiksa, berbaring, belum selesai, dan tidak sedang dikerjakan.

## 7. Sifat pasien

Sifat memberi variasi tanpa penyakit baru. Mulai dipakai di L04. Paling banyak satu sifat per pasien. Ikon sifat terlihat sejak datang.

| ID (usul) | Nama di game | Mulai | Pengaruh | Cara menghadapi |
|---|---|---|---|---|
| `Ticklish` | Ticklish | L04 | Titik `Checkup` bergeser pelan karena dia menggeliat | Ikuti titiknya |
| `Chatty` | Chatty | L04 | Balon ucapan besar menutupi area di sekitarnya, Sabar berkurang ×0,8 | Pindahkan dari jalur ramai |
| `Heavy` | Big Boned | L05 | Digendong 12 stud/detik, jarak lempar 20 stud | Dua orang: lempar pendek berantai |
| `Bouncy` | Bouncy | L05 | Jatuh ke lantai memantul sekali dan tidak kehilangan Sabar | Aman untuk lempar jauh |
| `GasShy` | Holds Breath | L08 | Zona hijau `GasDial` 15% lebih sempit | Serahkan ke operator paling tenang |
| `LightSleeper` | Light Sleeper | L08 | Tidur mulai dari 38 detik | Siapkan kit sebelum membius |
| `Twins` | Twins | L09 | Datang berdua dengan wajah sama dan penyakit berbeda. Keduanya pulang dalam selisih 20 detik: bonus 20 koin | Baca kartu, jangan wajah |
| `Celebrity` | Celebrity | L10 | Bayaran ×1,5, Sabar mulai 90, kilat kamera penggemar | Dahulukan |

Aturan pemakaian:

1. Pasien pertama tiap level tidak punya sifat.
2. Peluang sifat ditulis di data level. Nilai awal 15% di Bab 1, 25% di Bab 2, 35% di Bab 3.
3. `GasShy` dan `LightSleeper` hanya untuk pasien yang butuh bius.
4. Jangan mengacak dua pasien `Heavy` beruntun saat solo.
5. Kilat `Celebrity` mati kalau pengaturan kilat dimatikan.

## 8. Datang dan memilih pasien

1. Daftar pasien pertama tiap level sudah ditentukan. Pasien pertama selalu mengajarkan mesin baru.
2. Setelah daftar itu habis, pilih acak berbobot dari data level.
3. Tidak boleh tiga penyakit sama berturut-turut, kecuali saat `BigOutbreak`.
4. Batas pasien di ruangan: 5 + jumlah pemain. Kalau penuh, pasien berikutnya menunggu.
5. Kalau semua tempat berbaring penuh dan tidak ada yang bisa dipindah, server menahan pasien baru sampai satu ranjang kosong.
6. Pasien baru berhenti datang di 20 detik terakhir. Pasien yang masih ada saat waktu habis tidak didenda.
7. Jarak datang ditulis di data level, lalu dibagi pengali kontrak §5. Acuan prototipe: tiga pasien pertama berjarak 9 detik, setelah itu mulai 27 detik dan mengecil sampai 17 detik.

## 9. Karakter pasien

### Warga biasa

Semua pasien dibuat dari satu rig, 6 bentuk kepala, 6 warna kulit, 8 rambut atau topi, dan 6 warna baju. Bentuk badan cukup besar supaya terbaca dari kamera atas.

### Keluarga Bob

Karakter orisinal dari prototipe dan proyek lama kita. Statusnya **cadangan**: dipakai sebagai pasien istimewa kalau warga biasa terasa kurang berkarakter setelah uji M1. Nama tampil di kartu.

| Nama di game | Ciri dari atas | Kebiasaan |
|---|---|---|
| Mr. Bob | Topi hijau toska | Selalu bilang dia baik-baik saja |
| Mrs. Bob | Rambut besar, topi pink | Sabar turun sambil menulis ulasan |
| Bob Junior | Kecil, topi oranye | Cocok dengan `Bouncy` |
| Grandpa Bob | Topi abu-abu, alis tebal | Cocok dengan `LightSleeper` |
| Uncle Bob | Badan lebar, topi ungu kebiruan | Cocok dengan `Heavy` |
| Bob Twins | Dua topi ungu | Selalu `Twins` |

Sebelum dipakai sebagai wajah game, cek dulu apakah nama dan bentuknya bertabrakan dengan karakter game lain. Hasil pengecekan **belum dipastikan**. Sampai selesai dicek, jangan taruh keluarga Bob di ikon atau thumbnail.

## 10. Urutan uji

- [ ] ID penyakit tidak terkirim ke client sebelum `Checkup`
- [ ] Tidur habis tepat saat operasi selesai: operasi menang
- [ ] Sabar habis saat task terbuka: tidak mungkin, karena Sabar berhenti
- [ ] Pasien yang sudah dibius terkena awan bersin: tidak tertular
- [ ] Pasien kabur dilempar ke ranjang: berhenti kabur, langkah tetap
- [ ] Pasien `Swallowed` bangun setelah fase 1: dibius lagi, mulai dari fase 2
- [ ] Dua pasien kabur ke pintu yang sama: keduanya bisa ditangkap
- [ ] `Sleepwalk` lepas dari gendongan tepat di depan mesin: tidak masuk ke dalam mesin
