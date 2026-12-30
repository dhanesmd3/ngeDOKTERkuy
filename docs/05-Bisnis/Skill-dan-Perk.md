# Skill dan Perk

Pemilik: Dhanes (D-20, toko dan data). Efek di dalam ronde: Alek (A-19). Tahap: **M4**.
Aturan uang ikut [Kontrak Inti §14](../00-Dasar/Kontrak-Inti.md#14-aturan-uang). Semua angka di sini **nilai awal**, belum diuji pemain.

## 1. Aturan pokok

1. Ada 15 skill di 3 cabang. Tiap skill punya 3 tingkat.
2. Semua skill, tingkat, dan slot bisa didapat gratis dengan main.
3. Skill dibayar dengan `Coins` di dompet, bukan koin ronde.
4. Slot aktif paling banyak 4, sama untuk semua orang. Robux hanya membuka satu slot lebih awal.
5. Skill diganti gratis di Lobby. Di dalam ronde tidak bisa diganti.
6. Efek yang sama dari dua dokter tidak dijumlah. Yang dipakai tingkat tertinggi.
7. Semua gabungan efek kena batas di §5.
8. Tidak ada skill yang menambah koin ronde, membuka level, atau menyelesaikan task sendiri.

## 2. Pohon skill

```mermaid
flowchart LR
  subgraph F[Fast Feet]
    QuickScrubs --> PiggybackPro --> BounceBack
    QuickScrubs --> GrippySocks --> MopStar
  end
  subgraph H[Clever Hands]
    StickyGloves --> SoftLob --> PumpPal
    StickyGloves --> SecondGuess --> SteadyHands
  end
  subgraph B[Big Heart]
    SuperFive --> ClownNose --> CozyBlanket
    SuperFive --> TissueBox --> LastSecondHero
  end
```

Panah berarti: butuh **tingkat 1** dari skill sebelumnya. Kolom "Buka di" berarti pemain sudah pernah memainkan level itu, supaya dia tahu mesinnya sebelum membeli skillnya.

Tanda **P** = terasa oleh seluruh pesta. **D** = hanya diri sendiri. Ada 8 skill P dan 7 skill D.

### Fast Feet: urusan kaki

| ID | Nama di game | Kena | Tingkat 1 / 2 / 3 | Angka dasar | Buka di | Lucunya |
|---|---|---|---|---|---|---|
| `QuickScrubs` | Quick Scrubs | D | Jalan +2% / +3% / +4% | 18 stud/detik | L01 | Celana dokter berkibar |
| `PiggybackPro` | Piggyback Pro | D | Jalan sambil bawa pasien +3% / +6% / +9% | 15 stud/detik | L02 | Pasien bilang "wheee" |
| `GrippySocks` | Grippy Socks | D | Waktu terpeleset −10% / −20% / −30% | 0,8 detik | L03 | Kaus kaki berdecit |
| `BounceBack` | Bounce Back | D | Waktu tumbang −10% / −20% / −30% | 0,6 sampai 1,3 detik | L04 | Badan memantul seperti jeli |
| `MopStar` | Mop Star | P | Jarak sapuan pel +10% / +20% / +30% | 3 stud | L03 | Pel berputar dengan gaya |

### Clever Hands: urusan tangan

| ID | Nama di game | Kena | Tingkat 1 / 2 / 3 | Angka dasar | Buka di | Lucunya |
|---|---|---|---|---|---|---|
| `StickyGloves` | Sticky Gloves | D | Bantuan bidik +1° / +2° / +4° | ±24° | L01 | Sarung tangan berbunyi "plop" |
| `SoftLob` | Soft Lob | P | Teman menangkap lemparanmu dari jarak +8% / +16% / +24% | 2,8 stud | L01 | Barang melayang pelan sebentar |
| `SecondGuess` | Second Guess | D | 1 / 2 / 3 panah salah per ronde tidak mengulang `PotionRecipe` | salah = ulang | L02 | Dokter pura-pura batuk |
| `SteadyHands` | Steady Hands | D | Zona hijau `CastWrap`, `GasDial`, `Surgery` +4% / +8% / +12% | lihat [Mesin](../01-Desain/Mesin.md) | L07 | Lidah dokter menjulur saat fokus |
| `PumpPal` | Pump Pal | P | Tidur per pompa `AirPump` +10% / +20% / +30% | +4 detik | L07 | Pompa berbunyi bebek |

### Big Heart: urusan pasien dan teman

| ID | Nama di game | Kena | Tingkat 1 / 2 / 3 | Angka dasar | Buka di | Lucunya |
|---|---|---|---|---|---|---|
| `SuperFive` | Super Five | P | Lari setelah tos +0,5 / +1 / +1,5 detik untuk **dua-duanya** | 8 detik | L01 | Telapak tangan membesar |
| `ClownNose` | Clown Nose | P | Sabar semua pasien turun 2% / 3% / 4% lebih lambat | 125 detik | L02 | Hidung badut kuning berbunyi |
| `TissueBox` | Tissue Box | P | Peluang tertular bersin −5% / −10% / −15% (relatif) | 40% | L03 | Tisu beterbangan |
| `CozyBlanket` | Cozy Blanket | P | Tidur awal semua pasien +3% / +6% / +10% | 50 detik | L07 | Pasien mendengkur nada lagu |
| `LastSecondHero` | Last Second Hero | P | Batas henti jantung +1 / +2 / +3 detik | 24 detik | L09 | Jubah muncul 1 detik |

Angka dasar milik kontrak, [Gameplay Inti](../01-Desain/Gameplay-Inti.md), dan [Pasien dan Penyakit](../01-Desain/Pasien-dan-Penyakit.md). Kalau angka dasarnya berubah, persennya tetap.

## 3. Harga dan cara dapat gratis

| Tingkat | Coins | Syarat |
|---|---|---|
| 1 | 250 | Skill sebelumnya tingkat 1, sudah main level "Buka di" |
| 2 | 700 | Tingkat 1 |
| 3 | 1.500 | Tingkat 2 |
| Satu skill penuh | **2.450** | |
| Semua 15 skill | **36.750** | |

**Lesson Ticket** menaikkan satu skill satu tingkat tanpa Coins. Syarat lain tetap berlaku.
Sumber gratis: 1 tiket saat pertama kali dapat bintang di tiap Ujian (L05, L10, L15).

| Target | Coins | Perkiraan main |
|---|---|---|
| Skill pertama tingkat 1 | 250 | 1 sampai 2 ronde. L01 dengan 2 bintang di hari pertama memberi 330 |
| 4 skill penuh, satu susunan lengkap | 9.800 | sekitar 9 sampai 10 jam |
| Semua skill penuh | 36.750 | sekitar 39 sampai 40 jam, tanpa menghitung tiket |

Hitungannya memakai asumsi 2.688 Coins dari sekali tamat L01 sampai L10, lalu 900 Coins per jam. Rinciannya di [Monetisasi §3](Monetisasi.md#3-coins-masuk-dan-keluar).

## 4. Slot aktif

| Slot | Syarat gratis |
|---|---|
| 1 | Selesai L01 |
| 2 | 6 bintang |
| 3 | 14 bintang |
| 4 | 24 bintang |

Bintang ini dihitung dari total semua level. Di rilis awal ada 12 level, jadi 24 bintang tercapai dengan rata-rata 2 bintang.

**Pass `ExtraPocket`** membuka **satu slot lebih awal**: pemilik selalu punya satu slot lebih banyak dari syarat bintangnya, tetap mentok di 4.

- Setelah 24 bintang, manfaat slotnya habis. Toko wajib menulis ini sebelum tombol beli.
- Supaya tetap berguna, pass juga memberi 3 susunan skill tersimpan dan hiasan saku besar di baju. Dua hal ini permanen dan tidak memengaruhi ronde.
- Pemain yang sudah punya 24 bintang melihat tulisan "You already have all 4 slots", bukan ajakan beli.

## 5. Batas gabungan efek

Batas ini menghitung **skill + barang tim** bersama-sama. Server memotong nilai yang lewat batas.

| Hal | Batas gabungan | Hasil akhir |
|---|---|---|
| Jalan | +9% | 19,6 stud/detik |
| Jalan sambil bawa pasien | +10%, sudah termasuk bonus jalan | 16,5 stud/detik. Tetap di bawah jalan biasa |
| Lama lari setelah tos | +1,5 detik | 9,5 detik |
| Bantuan bidik | +4° | ±28°. Ping "Throw it to me!" tetap paling lebar di ±32° |
| Zona hijau task | +12% | |
| Terpeleset dan tumbang | −30% | |
| Sabar turun lebih lambat | 8% | |
| Tidur awal | +10% | 55 detik |
| Peluang tertular | −15% relatif | 40% menjadi 34% |
| Henti jantung | +3 detik | 27 detik |
| Tidur per pompa | +30% | 5,2 detik |
| Sapuan pel, jarak tangkap, panah salah | tingkat 3 dari skillnya | tidak ada sumber lain |

Cara menghitung satu efek:

1. Ambil skill aktif semua pemain di pesta.
2. Untuk skill P, ambil tingkat tertinggi per ID. Untuk skill D, ambil milik pemain itu saja.
3. Jumlahkan skill dan barang tim yang mengubah hal yang sama.
4. Potong ke batas, lalu kalikan ke angka dasar satu kali.

## 6. Pengaruh ke bintang, dengan jujur

Skill **membantu** mendapat bintang. Ambang bintang sama untuk pemain dengan dan tanpa skill, jadi tidak benar kalau kita bilang skill "hanya untuk gaya". Yang kita jaga adalah besarnya.

- **Ambang ditentukan tanpa skill.** Semua playtest untuk `starCoins` memakai 0 skill dan 0 barang tim.
- **3 bintang harus bisa tanpa skill dan tanpa bayar** di setiap level. Ini syarat lolos M4 (R-32 di [Visi dan PRD](../00-Dasar/Visi-dan-PRD.md)).
- **Anggaran kekuatan: rata-rata koin ronde paling banyak naik 10%** saat semua orang memakai susunan terbaik ditambah satu barang tim.

Arti 10%: tim yang tanpa skill dapat kurang dari 91% ambang tetap tidak lolos. Tim yang sudah sangat dekat bisa terbantu lewat. Contoh ambang 270 koin: skill menolong tim yang biasanya dapat 246 ke atas, bukan tim yang dapat 190.

Cek angka ini sebelum rilis:

1. Main level yang sama 10 kali tanpa skill dan 10 kali dengan susunan terbaik. Orangnya sama, urutannya diselang-seling supaya efek hafal level terbagi rata.
2. Lakukan di L05 dan L10 dengan 1, 2, dan 4 pemain.
3. Kalau kenaikan rata-rata di atas 10%, turunkan angka skill. Jangan menaikkan ambang bintang.

Papan peringkat, kalau nanti dibuat, memakai ronde **tanpa skill dan tanpa barang tim**. Semua orang di papan itu bermain dengan kekuatan yang sama.

## 7. Bagaimana Robux masuk

| Yang dibeli | Efek | Versi gratisnya |
|---|---|---|
| Coins | Skill naik lebih cepat | Main ronde |
| `LessonTicket` | Satu skill naik satu tingkat | Ujian, atau bayar Coins |
| `ExtraPocket` | Satu slot lebih awal + 3 susunan tersimpan | Slot lewat bintang |
| `HospitalVip` | Coins setelah ronde +20% | Main lebih lama |

Yang **tidak** dijual: skill khusus pembayar, tingkat 4, slot ke-5, angka di atas batas §5, dan melewati syarat "Buka di". Harga ada di [Katalog Produk](Katalog-Produk.md).

Setelah semua skill penuh, Lesson Ticket hilang dari toko pemain itu. Jangan menjual barang yang tidak bisa dipakai.

## 8. Data dan pekerjaan

Bentuk simpanan (nama akhir ikut [Data Pemain](../03-Teknis/Data-Pemain.md)):

```luau
skills = { QuickScrubs = 2, ClownNose = 1 }   -- tingkat 1 sampai 3
activeSkills = { "ClownNose", "QuickScrubs" } -- paling banyak sejumlah slot
lessonTickets = 0
```

D-20 (Dhanes):

- [ ] `SkillCatalog` di `src/shared/`: ID, cabang, syarat, harga. Angka efek di `Tuning.luau`
- [ ] Server memeriksa harga, syarat, dan jumlah slot. Client hanya mengirim ID skill
- [ ] Layar pohon skill di Lobby. Tiap skill punya ikon, teks angka sebelum dan sesudah, dan tanda "Helps everyone"

A-19 (Alek):

- [ ] Hospital membaca skill dari data pemain, tidak pernah dari TeleportData
- [ ] Efek dihitung sekali saat ronde mulai. Pemain yang keluar tidak mengubah efek pesta sampai ronde selesai
- [ ] Penghitung batas §5 adalah fungsi murni dan punya tes: dua `ClownNose`, skill + barang tim, ID palsu, dan 5 skill aktif
- [ ] Ikon skill pesta yang aktif tampil 3 detik di awal ronde
