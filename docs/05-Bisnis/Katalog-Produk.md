# Katalog Produk

Pemilik: Dhanes. Semua produk dibangun di **M4** kecuali ditulis lain. Alasan dan ekonominya ada di [Monetisasi](Monetisasi.md).

**Semua harga adalah hipotesis**, belum diuji. Harga yang tampil ke pemain harus dibaca dari Roblox, bukan ditulis tetap di UI, karena harga regional bisa berbeda per negara ([regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)).

## 1. Ringkasan

| Jenis | Jumlah | Dipakai untuk | API |
|---|---|---|---|
| Langganan | 1 | Manfaat bulanan | `PromptSubscriptionPurchase`, `GetUserSubscriptionStatusAsync` |
| Pass | 7 | Sekali beli, dimiliki terus | `PromptGamePassPurchase`, `UserOwnsGamePassAsync` |
| Developer product | 7 | Bisa dibeli berulang | `PromptProductPurchase`, `ProcessReceipt` |
| Private server | 1 | Lobby khusus teman | Diatur di Creator Dashboard |

ID internal tidak pernah berubah. ID angka dari Roblox disimpan di satu tabel `ProductIds` per lingkungan (uji dan publik).

## 2. Langganan

| ID internal | Nama | Harga awal | Jenis API | Tahap | Syarat |
|---|---|---|---|---|---|
| `HospitalVip` | Hospital VIP | **149 Robux per bulan** (hipotesis) | Subscription, harga Robux | M4 | Stok 12 baju VIP sudah jadi sebelum dijual |

Isi, tulis sama persis di toko:

1. **Coins setelah ronde +20%** untuk pelanggan.
2. **VIP Treats:** anggota pesta lain dapat Coins setelah ronde +5%. Dua VIP di satu pesta tidak dijumlah. VIP sendiri tidak dapat tambahan 5%.
3. **VIP Locker:** tiap bulan kalender pilih 1 dari 12 baju VIP. Baju yang sudah dipilih tetap milik pemain setelah berhenti langganan.
4. Papan nama emas di Lobby dan clipboard emas di layar hasil, selama berlangganan.
5. 3 susunan skill tersimpan, selama berlangganan.

VIP **tidak** menambah koin ronde, bintang, kecepatan, atau slot skill.

Aturan Roblox yang mengikat ([dokumen langganan](https://create.roblox.com/docs/production/monetization/subscriptions)):

- Harga minimal 49 Robux. Kita menerima 70% tiap bulan. Tersedia di semua negara yang didukung Roblox.
- Langganan mata uang lokal tidak tersedia di Indonesia, jadi tidak dipakai.
- Tidak boleh ada tingkatan yang saling meniadakan seperti Bronze/Silver/Gold. Karena itu hanya ada **satu** VIP.
- Manfaat harus sama di semua platform dan berlaku penuh sepanjang periode. Jangan mengecilkan isi VIP untuk orang yang sudah membayar.
- Harga boleh diubah sekali per 60 hari. Kenaikan butuh pemberitahuan minimal 30 hari.
- Nama langganan tidak bisa diedit setelah dibuat. Pastikan namanya sebelum aktif.
- Langganan Robux tidak bisa di-refund. Tulis "Renews monthly. Cancel anytime in Roblox settings." di dekat harga.

Baju VIP bulan berjalan dicatat sebagai `vipClaims["2027-03"] = "baju"`, jadi tombol yang ditekan dua kali tidak memberi dua baju.

## 3. Pass

| ID internal | Nama | Isi | Harga awal (hipotesis) | Tahap | Syarat |
|---|---|---|---|---|---|
| `ExtraPocket` | Extra Pocket | 1 slot skill lebih awal (maksimal tetap 4), 3 susunan tersimpan, hiasan saku besar | 199 | M4 | Skill sudah jalan. Peringatan 24 bintang tampil sebelum beli |
| `ScrubsPack` | Silly Scrubs Pack | 6 baju dokter: pisang, awan, bebek, piyama, astronot, koki | 149 | M4 | Tidak ada baju merah |
| `TrailPack` | Trail Pack | 5 jejak: gelembung, perban, not musik, jejak bebek, bintang kecil | 129 | M4 | Tidak mirip genangan licin |
| `HighFivePack` | High Five Sounds | 6 suara tos: bebek, terompet, gong, balon, tepuk tangan penonton, kerupuk | 79 | M4 | Volume dibatasi, ikut pengaturan suara |
| `EmotePack` | Doctor Emotes | 6 emote: joget stetoskop, pingsan dramatis, selamat, bungkuk, pura-pura sibuk, menunjuk teman | 129 | M4 | Tidak menggantikan ping gratis |
| `InternPack` | Intern Costumes | 4 model Intern: robot kaleng, pinguin, kaktus, dokter kakek | 149 | M4 | Hanya tampilan. Kecepatan dan otaknya sama |
| `DischargeConfetti` | Discharge Party | Efek kecil saat pasien yang kamu antar pulang | 79 | M5 | Tidak menutup layar atau alarm |

Tidak ada pass yang bersifat acak. Semua isi terlihat dan bisa dicoba di cermin Lobby sebelum beli.

Cara cek kepemilikan ([dokumen pass](https://create.roblox.com/docs/production/monetization/passes)): panggil `UserOwnsGamePassAsync` di server saat masuk dan saat dibutuhkan, dalam `pcall`. Jangan menyimpan "punya pass" sebagai data permanen. Untuk barang yang ditulis permanen ke data, pakai `GetPassOwnershipAsync` dan periksa `Owned`, karena masa coba gratis juga dihitung punya akses.

## 4. Developer product

| ID internal | Nama | Isi | Harga awal (hipotesis) | Tahap | Syarat |
|---|---|---|---|---|---|
| `CoinsSmall` | Pocket Change | 500 Coins | 49 | M4 | |
| `CoinsMedium` | Tip Jar | 1.200 Coins | 99 | M4 | |
| `CoinsLarge` | Piggy Bank | 2.800 Coins | 199 | M4 | |
| `LessonTicket1` | Lesson Ticket | 1 tiket: satu skill naik satu tingkat | 79 | M4 | Hanya tampil kalau masih ada skill yang bisa naik |
| `LessonTicket3` | Lesson Ticket x3 | 3 tiket | 199 | M4 | Hanya tampil kalau minimal 3 kenaikan tersisa |
| `TeamTokens5` | Team Tokens x5 | 5 token untuk ditukar barang tim pilihan sendiri | 49 | M4 | Isi dan nilai tukar ditulis |
| `TeamTokens15` | Team Tokens x15 | 15 token | 129 | M5 | |

Nilai perbandingan, supaya harga tidak saling mematikan:

| Produk | Coins setara | Coins per Robux |
|---|---|---|
| `CoinsSmall` | 500 | 10,2 |
| `CoinsMedium` | 1.200 | 12,1 |
| `CoinsLarge` | 2.800 | 14,1 |
| `LessonTicket1` di tingkat 3 | 1.500 | 19,0 |
| `TeamTokens5` | 750 | 15,3 |

Tiket paling hemat dipakai di tingkat 3. Tulis itu di toko, supaya pemain tidak menghabiskannya untuk tingkat 1 yang harganya 250 Coins.

Roblox Plus memberi pelanggannya potongan 10 sampai 20% yang ditanggung Roblox, bukan kita ([Roblox Plus](https://create.roblox.com/docs/production/monetization/roblox-plus)). Jadi harga di layar mereka bisa berbeda dari tabel ini.

## 5. Barang tim, sekali pakai

Satu pesta membawa **paling banyak satu** barang tim per ronde. Barang dipilih di pad Lobby, terlihat oleh semua, dan terpakai saat ronde mulai. Satu orang membayar, semua merasakan.

Harga: **150 Coins atau 1 Team Token**. Tidak ada barang yang hanya bisa dibeli dengan Robux.

| ID | Nama | Efek untuk seluruh pesta | Buka di |
|---|---|---|---|
| `CocoaCart` | Cocoa Cart | Jalan +5% selama 60 detik pertama | L01 |
| `ComfyPillows` | Comfy Pillows | Sabar turun 4% lebih lambat sepanjang ronde | L02 |
| `WetFloorSign` | Wet Floor Sign | 3 genangan pertama kering sendiri setelah 10 detik | L03 |
| `SecondOpinion` | Second Opinion | Satu pasien pertama yang Sabarnya habis tinggal 20 detik lagi. Kalau sembuh: 0 koin ronde, tapi beruntun tidak putus dan tidak dihitung hilang | L05 |
| `GlowSticks` | Glow Sticks | Semua mesin menyala saat mati lampu | L10 |

- Semua ikut batas gabungan di [Skill dan Perk §5](Skill-dan-Perk.md#5-batas-gabungan-efek).
- Barang dipotong dari pembayar pada **detik ke-30 ronde**, atau saat dia keluar lebih dulu. Teleport gagal atau server mati sebelum itu tidak menghabiskan barang.
- Tidak ada barang tim yang menambah stok `KitRack`. Jumlah kit per ruangan tetap 3.
- Intern tidak pernah membeli atau menghabiskan barang pemain.

## 6. Private server

| ID internal | Nama | Harga awal | Tahap | Syarat |
|---|---|---|---|---|
| `PrivateServer` | Private Lobby | **Gratis** (keputusan awal) | M4 | Game sudah publik |

Alasan gratis: pad pesta sudah membawa 1 sampai 4 orang ke server Hospital yang terpisah, jadi private server hanya menambah Lobby sepi. Gunanya untuk teman bermain dan pembuat video, dan itu lebih berharga sebagai promosi.

Kalau nanti dibuat berbayar:

- Mengganti harga membatalkan semua langganan server yang aktif ([private servers](https://create.roblox.com/docs/production/monetization/private-servers)).
- Pemilik Roblox Plus masuk tanpa bayar. Kita hanya dibayar kalau mereka cukup lama main di server itu, dan teleport ke Hospital bisa membuat waktunya tidak terhitung ([pengumuman DevForum](https://devforum.roblox.com/t/changes-to-roblox-plus-private-server-limits/4739922)). Pengaruhnya ke susunan dua place kita **belum dipastikan**. Cara memastikan: tanya di DevForum dan lihat laporan pendapatan setelah satu periode.

## 7. Barang yang dibeli dengan Coins

| Kelompok | Jumlah awal | Harga satuan | Total |
|---|---|---|---|
| Topi dan kacamata dokter | 8 | 400 | 3.200 |
| Baju dokter polos dan motif | 8 | 900 | 7.200 |
| Suara tos dan jejak sederhana | 4 | 1.200 | 4.800 |
| Kostum Intern gratisan | 2 | 3.000 | 6.000 |
| **Total** | **22** | | **21.200** |

Kosmetik Robux dan Coins sama bagusnya. Bedanya tema, bukan mutu.

## 8. Tidak dijual

- Kotak, roda, telur, atau hadiah acak berbayar.
- Level, bintang, ambang bintang, ulang ronde, atau tambahan waktu.
- Tempat di papan peringkat.
- Barang yang mengganggu pemain lain.
- Barang mirip pil, kapsul, jarum, atau obat sungguhan, termasuk kosmetik.

## 9. Daftar periksa sebelum satu produk dinyalakan

- [ ] Nama, isi, dan ikon di Creator Dashboard sama dengan di toko
- [ ] ID uji dan ID publik tidak tertukar
- [ ] Harga di UI dibaca dari Roblox
- [ ] Beli, batal, uang kurang, dan putus sambungan sudah dicoba (D-19)
- [ ] Barang diterima tepat satu kali di Lobby maupun di Hospital
- [ ] Teks tidak memakai "LAST CHANCE", "HURRY", atau hitung mundur
- [ ] Teks Indonesia tidak terpotong di HP
- [ ] Pembelian tercatat di [Analytics](../03-Teknis/Analytics.md)
