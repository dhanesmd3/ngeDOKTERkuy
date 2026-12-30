# Monetisasi

Pemilik: Dhanes. Dibangun di **M4**, hanya setelah gerbang M3 lolos. Batasnya ada di [Kontrak Inti §14](../00-Dasar/Kontrak-Inti.md#14-aturan-uang).

Berkas terkait: [Skill dan Perk](Skill-dan-Perk.md) (kekuatan), [Katalog Produk](Katalog-Produk.md) (daftar jualan), [Peluncuran](Peluncuran.md) (jangkauan).

## 1. Prinsip

1. Yang dijual: gaya, waktu, dan traktiran untuk tim. Kemenangan tidak dijual.
2. Setiap kekuatan punya jalan gratis yang masuk akal, dan pembayar mentok di batas yang sama.
3. Barang yang dipakai di ronde terasa oleh seluruh pesta.
4. Isi, harga, dan batas manfaat ditulis sebelum tombol beli.
5. Tidak ada tekanan. Banyak pemain kita anak-anak.
6. Pembelian tidak pernah hilang dan tidak pernah dobel.

Roblox tidak melarang menjual kecepatan atau alat, sejauh yang ditemukan di [panduan monetisasi](https://create.roblox.com/docs/production/game-design/monetization-foundations). Batas kita lebih ketat dari itu, karena main dengan orang asing jadi tidak enak kalau yang membayar jauh lebih kuat.

## 2. Tiga angka yang jangan tertukar

| Nama | Milik | Dipakai untuk | Bisa dibeli Robux? |
|---|---|---|---|
| Koin ronde (`roundCoins`) | Tim, satu ronde | Menentukan bintang | **Tidak pernah** |
| `Coins` (dompet) | Satu pemain, tersimpan | Skill, kosmetik, barang tim | Ya |
| Robux | Akun Roblox | Produk di katalog | |

Di layar, koin ronde dan Coins harus punya nama dan ikon berbeda: "Shift score" dengan ikon clipboard, "Coins" dengan ikon koin. Kalau sama, pemain akan mengira membeli Coins bisa membeli bintang.

## 3. Coins masuk dan keluar

### Sumber (nilai awal)

| Sumber | Coins | Catatan |
|---|---|---|
| Ronde selesai | (30 + 25 × bintang) × pengali bab | Pengali Bab 1 / 2 / 3 = 1 / 1,2 / 1,4 |
| Bintang baru | +75 per bintang | Sekali per bintang per level. 12 level = 2.700, 15 level = 3.375 |
| Ronde selesai pertama hari itu | +100 | Berganti jam 00.00 UTC |
| Pelanggan VIP | +20% dari "ronde selesai" | Bintang baru dan bonus harian tidak ikut |
| Teman satu pesta dengan VIP | +5% dari "ronde selesai" | Tidak dijumlah |

| Bintang | Bab 1 | Bab 2 | Bab 3 |
|---|---|---|---|
| 0 | 30 | 36 | 42 |
| 1 | 55 | 66 | 77 |
| 2 | 80 | 96 | 112 |
| 3 | 105 | 126 | 147 |

- Setiap anggota pesta dapat jumlah yang sama. Coins **tidak** dibagi, supaya main bareng tidak merugikan.
- Keluar sebelum ronde selesai = 0. Diam lebih dari setengah ronde = 0.
- Coins dihitung dan disimpan server saat hasil keluar.

### Perkiraan pendapatan pemain gratis

Asumsi: satu putaran (Lobby + ronde + hasil) 6 menit, jadi 10 ronde per jam. Angka ini belum diukur.

| Fase | Hitungan | Coins | Waktu |
|---|---|---|---|
| Tamat L01 sampai L10 pertama kali, 1,6 percobaan per level, rata-rata 1,5 bintang per percobaan, akhirnya 2 bintang | 8 × 67,5 + 8 × 81 + 20 × 75 | **2.688** | 1,6 jam |
| Main ulang, 2 bintang, campuran Bab 1 dan 2 | 10 × (80 + 96) ÷ 2 | **880 per jam** | |
| Bonus harian | | 100 per hari | |

Untuk hitungan kasar dipakai **900 Coins per jam**.

### Pengurasan

| Tujuan | Total Coins | Jam dari nol |
|---|---|---|
| 1 skill penuh | 2.450 | sekitar 1,5 |
| 4 skill penuh | 9.800 | sekitar 9,5 |
| Semua kosmetik Coins | 21.200 | sekitar 22 |
| Semua skill | 36.750 | sekitar 39,5 |
| Skill + kosmetik | 57.950 | sekitar 63 |
| Barang tim | 150 per ronde | berulang |

Rumus: `jam = 1,6 + (target − 2.688) ÷ 900` untuk target di atas 2.688.

Barang tim adalah pengurasan yang tidak pernah habis. Kalau dibawa tiap ronde oleh satu orang, dia rugi sekitar 54 sampai 70 Coins per ronde pada 2 bintang. Kalau pesta 4 orang bergantian membayar, tiap orang tetap untung. Itu perilaku yang kita mau.

**Tanda ekonomi rusak:**

| Tanda | Artinya | Ubah |
|---|---|---|
| Median dompet pemain aktif di atas 5.000 | Tidak ada yang menarik dibeli | Tambah kosmetik, jangan naikkan harga skill |
| Pemain dengan 10 bintang belum punya skill | Harga awal terlalu tinggi atau toko tidak ketemu | Periksa letak toko dulu, baru turunkan tingkat 1 |
| Barang tim dipakai di atas 60% ronde | Terasa wajib | Turunkan efeknya |

## 4. Kapan toko muncul

| Momen | Boleh? | Bentuk |
|---|---|---|
| Sebelum L01 selesai | Tidak | Toko tertutup papan "Opening soon" |
| Pertama kali masuk Lobby setelah L01 | Ya | Slot skill 1 terbuka. Tunjukkan skill gratis pertama, tanpa produk Robux |
| Di Lobby, pemain berjalan ke toko atau menekan tombol toko | Ya | Toko penuh |
| Di pad pesta | Ya | Pilihan barang tim. Bayar Coins atau token. Tidak ada tombol Robux |
| Kembali ke Lobby setelah gagal | Tidak otomatis | Jangan menawarkan barang tepat setelah kalah |
| Selama ronde, jeda, dan layar hasil | **Tidak** | Tidak ada tombol, spanduk, atau prompt |

Permintaan beli hanya muncul setelah pemain menekan tombol yang menampilkan harga. Tidak ada jendela otomatis.

Produk juga bisa dibeli di luar game lewat tab Store. Karena itu tanda terima bisa datang saat pemain ada di Hospital. Barangnya tetap diberikan, tapi pemberitahuannya menunggu sampai Lobby.

## 5. Hal yang dilarang

| Dilarang | Ganti dengan |
|---|---|
| Kotak acak berbayar | Isi terlihat, pemain memilih |
| Stok palsu, "tinggal sedikit" | Barang selalu ada, atau tanggal akhir yang benar |
| Diskon palsu dan coretan harga | Satu harga |
| Hitung mundur yang diulang | Tanpa hitung mundur |
| "GET IT NOW", "LAST CHANCE" | "View Item", "See Price", "Open Shop" |
| Tombol tutup yang kecil atau tersembunyi | Tombol X besar di pojok yang sama |
| Hadiah Robux untuk lomba | Hadiah kosmetik gratis di dalam game |
| Meminta anak membujuk orang tua atau teman | Tidak ada |

Empat baris tengah mengikuti anjuran Roblox: hindari kelangkaan palsu, diskon palsu, timer yang diulang, dan bahasa mendesak ke anak ([monetisasi](https://create.roblox.com/docs/production/monetization)). Lomba berhadiah Robux atau barang bernilai uang tidak boleh diadakan sendiri ([Community Standards](https://about.roblox.com/community-standards)).

Kotak acak berbayar punya aturan khusus: semua hasil dan peluang angka wajib tampil, dan harus cek `ArePaidRandomItemsRestricted` ([kebijakan](https://create.roblox.com/docs/production/monetization/randomized-virtual-items-policy)). Kita tidak memakainya sama sekali.

## 6. Alur `ProcessReceipt`

Fakta yang menentukan bentuk kode ([MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [developer products](https://create.roblox.com/docs/production/monetization/developer-products)):

- Tanpa callback, tanda terima **dianggap selesai otomatis** dan tidak bisa diminta lagi. Jadi callback wajib dipasang di place `Lobby` **dan** `Hospital`.
- Callback hanya dipasang satu kali, oleh satu script server.
- `NotProcessedYet` tidak dicoba ulang berdasarkan waktu. Panggilan berikutnya datang saat pemain membeli lagi atau masuk server lagi.
- Tanda terima yang sama bisa berjalan di dua server sekaligus.
- `PurchaseGranted` pun bisa gagal tercatat, lalu tanda terimanya datang lagi.
- `PromptProductPurchaseFinished` bukan bukti pembelian. Jangan memberi barang dari situ.

Aturan intinya: **barang dan `PurchaseId` disimpan dalam satu penulisan data yang sama.** Kalau tersimpan, dua-duanya tersimpan. Kalau gagal, dua-duanya tidak ada.

```mermaid
sequenceDiagram
  participant R as Roblox
  participant P as Purchases (server)
  participant D as PlayerData
  R->>P: receiptInfo (PurchaseId, PlayerId, ProductId)
  P->>D: commit(player, fn)
  D->>D: PurchaseId sudah ada? Tidak menambah lagi
  D->>D: tambah barang + catat PurchaseId
  D-->>P: true kalau sudah tersimpan
  P-->>R: PurchaseGranted, atau NotProcessedYet
```

Contoh untuk `src/sharedServer/Purchases.luau`. Belum dijalankan. `PlayerData.commit` adalah kebutuhan dari sisi pembelian; nama dan cara kerja akhirnya ikut [Data Pemain](../03-Teknis/Data-Pemain.md).

```luau
--!strict
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local PlayerData = require(script.Parent.PlayerData)
local ProductIds = require(script.Parent.ProductIds) -- [ProductId] = "CoinsSmall"

type Grant = (data: any) -> ()

-- Hanya mengubah tabel data. Tidak boleh yield, teleport, atau menyentuh pemain lain.
local GRANTS: { [string]: Grant } = {
	CoinsSmall = function(data) data.coins += 500 end,
	CoinsMedium = function(data) data.coins += 1200 end,
	CoinsLarge = function(data) data.coins += 2800 end,
	LessonTicket1 = function(data) data.lessonTickets += 1 end,
	LessonTicket3 = function(data) data.lessonTickets += 3 end,
	TeamTokens5 = function(data) data.teamTokens += 5 end,
	TeamTokens15 = function(data) data.teamTokens += 15 end,
}

local Purchases = {}

function Purchases.start()
	MarketplaceService.ProcessReceipt = function(receipt)
		local notYet = Enum.ProductPurchaseDecision.NotProcessedYet

		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then
			return notYet
		end

		local productKey = ProductIds[receipt.ProductId]
		local grant = productKey and GRANTS[productKey]
		if not grant then
			warn(`Produk tidak dikenal: {receipt.ProductId}`)
			return notYet
		end

		local receiptKey = tostring(receipt.PurchaseId)
		local ok, saved = pcall(function()
			return PlayerData.commit(player, function(data)
				if data.purchaseHistory[receiptKey] then
					return -- sudah diberi, cukup pastikan tersimpan
				end
				grant(data)
				data.purchaseHistory[receiptKey] = os.time()
			end)
		end)

		if ok and saved == true then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return notYet
	end
end

return Purchases
```

Syarat untuk `PlayerData.commit(player, fn): boolean`:

1. Menunggu data pemain selesai dimuat. Kalau server ini tidak memegang kunci sesi, kembalikan `false`.
2. Menjalankan `fn` tanpa yield, lalu menulis **seluruh** profil sekaligus. Barang dan `PurchaseId` selalu masuk satu tulisan.
3. Mengembalikan `true` hanya setelah DataStore menerima tulisannya.
4. Kalau penyimpanan gagal, perubahan di memori **dibiarkan**, bukan dibatalkan. Alasannya di [Data Pemain §6](../03-Teknis/Data-Pemain.md#6-pembelian-tepat-satu-kali).
5. Tidak ada dua `commit` berjalan bersamaan untuk pemain yang sama.
6. `purchaseHistory` menyimpan semua `PurchaseId` berumur di bawah 60 hari dan minimal 200 terbaru.

Tes yang wajib lolos (D-19, R-34):

- [ ] Tanda terima yang sama dikirim 3 kali: barang bertambah satu kali
- [ ] DataStore gagal di percobaan pertama: `NotProcessedYet`. Percobaan kedua: barang tetap tepat satu
- [ ] DataStore menyimpan tapi balasannya hilang: tetap tepat satu setelah masuk lagi
- [ ] Beli di Lobby lalu langsung teleport ke Hospital: tepat satu
- [ ] Pemain keluar saat callback berjalan: tepat satu setelah masuk lagi
- [ ] ID produk tidak dikenal: `NotProcessedYet`, tercatat sebagai galat

Pembelian **pass** dan **langganan** tidak lewat `ProcessReceipt`. Server memeriksa kepemilikannya saat pemain masuk, saat pembelian selesai, dan lewat `Players.UserSubscriptionStatusChanged` ([langganan](https://create.roblox.com/docs/production/monetization/subscriptions)). Kalau pengecekan gagal karena jaringan, coba lagi. Jangan menganggap langganannya habis.

`BindReceiptHandler` adalah pilihan yang lebih baru untuk hal yang sama. Mulai dengan `ProcessReceipt` karena hanya ada satu jenis tanda terima. Kalau pindah, aturan "satu penulisan data" tidak berubah.

## 7. Creator Rewards

Pengganti Premium Payouts. Dibayar oleh Roblox, bukan pemain ([Creator Rewards](https://create.roblox.com/docs/creator-rewards)).

| Jenis | Bayaran | Syarat penting |
|---|---|---|
| Daily Engagement | 5 Robux per Active Spender per hari | Dia main 10+ menit, dan game kita termasuk 3 game pertamanya hari itu. Active Spender = belanja $9,99+ dalam 60 hari |
| Audience Expansion | 35% dari $100 pertama yang dibelanjakan pengguna baru atau kembali dalam 60 hari | Dia datang lewat jalur yang dihitung. Kreator terverifikasi ID, rata-rata 100+ DAU |

Dua-duanya ditahan 60 hari.

Akibatnya untuk desain: satu ronde 3 sampai 4 menit, jadi 10 menit = sekitar 2 ronde ditambah waktu Lobby. Tombol **Next** di layar hasil lebih penting untuk pendapatan ini daripada toko. Setiap tautan promosi memakai Share Link supaya asal pemain tercatat.

## 8. Rumus proyeksi

> **Angka di contoh ini karangan untuk mengecek rumus. Ini bukan ramalan dan bukan target.** Ganti dengan data dashboard setelah rilis.

| Variabel | Arti | Contoh |
|---|---|---|
| `DAU` | Pemain harian rata-rata | 1.000 |
| `H` | Hari per bulan | 30 |
| `p` | Bagian DAU yang membeli produk atau pass hari itu | 1% |
| `a` | Rata-rata belanja per pembeli per hari, setelah harga regional | 90 Robux |
| `MAU` | Pemain bulanan | 12.000 |
| `s` | Bagian MAU yang berlangganan | 0,3% |
| `v` | Harga VIP rata-rata setelah harga regional | 149 Robux |
| `e` | Bagian DAU yang memenuhi syarat Daily Engagement | 2% |
| `g` | Bagian kreator | 70% |

```
Produk  = DAU × H × p × a × g   = 1.000 × 30 × 0,01 × 90 × 0,7   = 18.900
VIP     = MAU × s × v × g       = 12.000 × 0,003 × 149 × 0,7     =  3.755
Rewards = DAU × H × e × 5       = 1.000 × 30 × 0,02 × 5          =  3.000
Total   = Produk + VIP + Rewards                                 = 25.655 Robux
Dolar   = Total × 0,0038                                         = sekitar $97
```

- Bagian 70% berlaku untuk pass dan developer product ([monetisasi awal](https://create.roblox.com/docs/get-started/monetization)) dan langganan Robux ([langganan](https://create.roblox.com/docs/production/monetization/subscriptions)).
- Audience Expansion dan biaya iklan sengaja tidak dimasukkan. Belum ada dasar untuk menebaknya.
- Contoh ini **belum** mencapai batas minimal DevEx. Jangan mengeluarkan uang dengan harapan bulan pertama langsung bisa dicairkan.

## 9. DevEx dan bagi hasil

DevEx ([dokumen](https://create.roblox.com/docs/production/monetization/developer-exchange)):

- Kurs $0,0038 per Robux hasil. Minimal 30.000 Robux, sekitar $114.
- Umur 13+, email terverifikasi, dan formulir W-8 untuk wajib pajak di luar AS.
- Pembayaran ke Indonesia **belum dipastikan** (?). Pembayarannya lewat Tipalti. Cara memastikan: cek cakupan negara Tipalti dan pilihan negara di portal DevEx sebelum rilis.
- Pajak penghasilan di Indonesia juga **belum dipastikan**. Tanyakan ke konsultan pajak sebelum pencairan pertama.

Bagi hasil lewat Group ([dokumen Group](https://create.roblox.com/docs/projects/groups)):

1. Game dimiliki Group sejak pertama kali dipublikasikan. Membuat Group 100 Robux.
2. Usulan awal: **biaya bersama dulu, lalu 50/50.** Dhanes dan Alek harus menyetujui ini tertulis di ADR sebelum produk pertama dijual.
3. Pakai payout persentase berulang per game, misalnya 40% Dhanes, 40% Alek, 20% tinggal di kas Group untuk iklan dan aset.
4. Persentase private server mengikuti angka saat dibeli, walaupun pembagian diubah kemudian.
5. Roblox tidak menengahi perselisihan antaranggota. Tulis juga apa yang terjadi kalau salah satu berhenti.

Batas minimal DevEx berlaku per akun yang mencairkan, jadi hasil yang dibagi dua butuh waktu lebih lama untuk mencapainya.

## 10. Metrik

| Metrik | Hitungan | Dipakai untuk |
|---|---|---|
| Konversi pertama | Pemain yang pernah membeli ÷ pemain yang tamat L01 | Apakah ada yang layak dibeli |
| Toko dibuka → prompt → beli | Tiga langkah, per produk | Di mana orang berhenti |
| Robux per DAU | Pendapatan harian ÷ DAU | Membandingkan perubahan harga |
| VIP bertahan | Pelanggan yang lanjut ÷ yang jatuh tempo | Apakah isi VIP cukup |
| Coins masuk dan keluar per jam | Per sumber dan tujuan | Tanda ekonomi rusak di §3 |
| Bintang: skill aktif vs tanpa skill | Rata-rata per level dan jumlah pemain | Batas 10% di [Skill dan Perk §6](Skill-dan-Perk.md#6-pengaruh-ke-bintang-dengan-jujur) |
| Balik besok: pembeli vs bukan | D1 dan D7 | Apakah toko merusak rasa main |
| Tanda terima gagal | Jumlah `NotProcessedYet` per hari | Galat pembelian. Harus diperiksa hari itu |

Nama kejadiannya didaftarkan di [Analytics](../03-Teknis/Analytics.md). Data per level dan jumlah pemain selalu dipisah, karena rata-rata gabungan menyembunyikan masalah.

**Berhenti menambah produk** kalau D1 turun setelah toko dibuka, atau kalau tim tanpa skill makin jarang dapat 3 bintang. Perbaiki itu dulu.

## 11. Uji harga

Optimasi harga otomatis Roblox butuh sekitar 60.000 transaksi per 30 hari ([price optimization](https://create.roblox.com/docs/production/monetization/price-optimization)). Kita mulai dengan cara manual:

1. Pilih **satu** produk dan tulis dugaannya, misalnya "`ScrubsPack` 149 → 99 menaikkan Robux per DAU".
2. Catat data dengan harga lama selama jumlah hari penuh yang sama dengan masa uji. Bandingkan hari yang sama dalam minggu.
3. Ubah harga. Jangan mengubah hal lain di toko, dan jangan menguji saat ada update besar atau iklan.
4. Bandingkan Robux per DAU dan jumlah pembeli, bukan hanya jumlah penjualan.
5. Kalau pembelinya kurang dari 100 di salah satu masa, tulis "belum cukup data". Jangan menyimpulkan.
6. Catat hasilnya di [Playtest](../06-Kerja/Playtest.md), termasuk uji yang gagal.

Urutan uji pertama: `ExtraPocket`, `CoinsMedium`, `ScrubsPack`, lalu VIP.

- Harga VIP hanya bisa diubah sekali per 60 hari dan kenaikan butuh pemberitahuan 30 hari ([langganan](https://create.roblox.com/docs/production/monetization/subscriptions)). Uji yang lain dulu.
- Diskon harga regional paling besar 70% ([regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)). Pisahkan data per negara sebelum menyebut sebuah harga "terlalu mahal".
- Jangan menampilkan harga lama sebagai harga coret.

## 12. Belum masuk M4

| Ide | Kenapa ditunda |
|---|---|
| Iklan video berhadiah | Butuh minimal 2.000 pengunjung unik per bulan dan akun terverifikasi ID ([rewarded video ads](https://create.roblox.com/docs/production/promotion/rewarded-video-ads)). Nilai lagi setelah rilis |
| Battle pass | Butuh kosmetik baru terus-menerus. Tim cuma dua orang |
| Trading | Di luar batas versi pertama |
| Mengajak berlangganan Roblox Plus dari dalam game | Ada bayaran untuk kreator, tapi menambah satu ajakan beli lagi. Nilai setelah VIP punya data |
