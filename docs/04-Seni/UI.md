# UI

Gaya Klinik Mainan: panel putih gemuk, tepi bawah seperti plastik mainan, sudut besar. Pemilik kit: Dhanes (`src/sharedClient/UI/`). Pemakai: Dhanes di Lobby, Alek di Hospital. Angka adalah nilai awal.

Letak tombol HP, ukuran tombol, dan daftar pengaturan ditetapkan [Kontrol dan Kamera](../01-Desain/Kontrol-dan-Kamera.md). Dokumen ini mengatur tampilannya.

## 1. Aturan dasar

1. **Ruangan nomor satu.** Selama ronde, UI permanen paling banyak 20% layar HP.
2. **Ikon dulu, lalu teks.** Setiap info penting punya warna, ikon, dan teks atau suara.
3. **Merah hanya untuk bahaya.** Tombol tutup, batal, dan "keluar" memakai mint atau putih.
4. **Satu tombol kuning per layar.** Itu tindakan utamanya.
5. **Toko tidak muncul di ronde.** Tidak ada tombol beli di HUD, panel task, atau layar hasil.
6. **Tiga angka, tiga nama:**

| Angka | Ikon | Tampil di |
|---|---|---|
| Shift score | Clipboard | HUD dan layar hasil |
| Stars | Bintang | HUD, layar hasil, papan level |
| Coins | Koin | Lobby, toko, bagian hadiah di layar hasil |

Tidak ada XP atau tingkat akun di layar mana pun.

## 2. Token gaya

Semua di `Style.luau`. Warna lengkap di [Art Bible §3](Art-Bible.md#3-palet).

| Token | Nilai |
|---|---|
| `ink` | `#143B36`, teks dan garis tepi |
| `paper` | `#FFFFFF`, muka panel |
| `edge` | `#B5CBC7`, tepi bawah panel putih |
| `primary` / `primaryEdge` | `#FFD23F` / `#C99700` |
| `secondary` / `secondaryEdge` | `#BFE6DF` / `#6FB0A5` |
| `hud` | `#0F4A42`, latar gelap teks putih |
| `danger` | `#E3342F` |
| Sudut | Panel 22, kartu 12, tombol 14, tombol jempol bulat |
| Garis tepi panel | 4, warna `ink` |
| Tepi bawah | 5, tombol turun 4 saat ditekan |
| Jarak | 4, 8, 12, 16, 24 |

| Teks | Font | HP | PC |
|---|---|---|---|
| Teriakan bahaya | Luckiest Guy | 34 | 56 |
| Judul layar | Luckiest Guy | 28 | 44 |
| Angka HUD | Luckiest Guy | 26 | 34 |
| Tombol | Fredoka tebal | 18 | 20 |
| Isi | Fredoka | 16 | 18 |
| Terkecil yang boleh | Fredoka | 13 | 14 |

Luckiest Guy hanya untuk teks pendek. Terjemahan Indonesia memakai font yang sama.

## 3. Ukuran layar dan zona aman

- Semua `ScreenGui` memakai `ScreenInsets = DeviceSafeInsets`, supaya tidak tertutup poni layar. Layar hitam atau gelap penuh memakai `None`.
- Sudut kiri atas dipakai tombol Roblox. HUD mulai di bawahnya atau di sebelah kanannya. Cek posisinya di emulator, jangan ditebak.
- Desain digambar untuk tinggi 720 di PC. `Scale.luau` mengecilkan panel dan kartu mengikuti tinggi layar, dengan batas 0,7 sampai 1,3.
- **Tombol jempol tidak ikut dikecilkan.** Ukurannya tetap dan hanya mengikuti pengaturan Button size.
- Area sentuh minimal **48 × 48**, jarak antar tombol 10. Kalau gambarnya lebih kecil, area sentuhnya tetap 48.
- Tombol bertumpuk tidak boleh saling menutupi pada Button size 120%.

Uji di: 667 × 375, 844 × 390, 1024 × 768, 1920 × 1080.

## 4. Kit di `src/sharedClient/UI/`

| Modul | Isi | Catatan |
|---|---|---|
| `Style.luau` | Token warna, font, sudut, jarak | Satu-satunya tempat hex UI |
| `Scale.luau` | Skala layar, zona aman, Button size, Text size | |
| `Text.luau` | Label dari kunci lokalisasi | Menolak kunci yang tidak ada saat di Studio |
| `Button.luau` | Utama, kedua, bulat, kecil | Tekan, fokus gamepad, mati, sedang memuat |
| `Card.luau` | Panel putih dengan tepi bawah | |
| `Meter.luau` | Bilah: Sabar, Tidur, bintang, kemajuan task | Warna + ikon ikut ambang |
| `Icon.luau` | Ikon dari nama, bukan ID gambar | ID ada di `Assets.luau` |
| `StarRow.luau` | 0 sampai 3 bintang dengan animasi | |
| `Modal.luau` | Latar gelap + panel + tombol tutup | Mengatur fokus gamepad |
| `Toast.luau` | Pesan pendek di bawah | Antrean 2 |
| `Shout.luau` | Teriakan bahaya besar | Hanya satu pada satu waktu |
| `KeyHint.luau` | Gambar tombol sesuai perangkat aktif | |
| `Gallery.luau` | Layar pajangan semua komponen | Untuk uji, hanya di Studio |

Diambil dari repo lama: cara `Style.card` menumpuk bayangan, tepi, dan muka; `Style.scale` yang mengikuti tinggi layar; `Style.text` dengan batas ukuran. Warna toska kusamnya tidak dipakai.

Cara pakai:

```lua
local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local Text = require(UI.Text)

Text.register({ ["result.next"] = "Next: {Level}" }) -- sekali per file, teks sumber bahasa Inggris

Button.new(parent, {
	variant = "Primary",
	content = { key = "result.next", args = { Level = levelName } },
	onActivated = function() end,
})
```

- Isi teks punya tiga bentuk: `"kunci"`, `{ key, args }`, atau `{ raw = … }` untuk yang tidak diterjemahkan, seperti nama pemain.
- Mulai layar dengan `Scale.screen(nama, urutan)`, lalu `Scale.apply(panel)` pada panelnya. Teks dan area sentuh menyesuaikan sendiri.
- Contoh setiap komponen ada di `Gallery.luau`. Membukanya: atribut `DevGallery`, lihat [Testing §2](../03-Teknis/Testing.md#2-solo-di-studio).
- Selama `Assets.images` kosong, `Icon` memakai karakter sementara.

Aturan pemakaian:

1. Kit tidak tahu apa pun tentang pasien, level, atau Coins. Data masuk lewat argumen.
2. Alek butuh komponen baru: tulis permintaan ke Dhanes. Sementara itu boleh membuat versi lokal di `src/hospital/client/`.
3. Animasi UI paling lama 0,25 detik dan tidak menahan input.

## 5. HUD

Pemilik: Alek. Tahap M1.

```
HP 844 x 390
+----------------------------------------------------------------+
| [Roblox]  2:41      [kartu][kartu][kartu][kartu] +2     (gear) |
|           [clip] 130                                           |
|           ==*===*==*                                           |
|                                                                |
|                            ruangan                             |
|                                                       ( Dash ) |
|                                            ( High 5 )          |
|   ( stik )         [ E  Give Blue potion ]    ( Throw ) ( ACT )|
+----------------------------------------------------------------+
```

| Bagian | Isi | Perilaku |
|---|---|---|
| Jam | Sisa waktu | 15 detik terakhir membesar dan berdenyut. Kuning, bukan merah |
| Shift score | Clipboard + angka | Angka terbang masuk saat pasien pulang |
| Bilah bintang | 3 tanda ambang | Bintang menyala saat ambang lewat |
| Petunjuk Aksi | Tombol + kata kerja pendek | Muncul hanya saat ada target sah |
| Alasan ditolak | Kalimat pendek, 1,5 detik | "Needs a check-up first" |
| Ikon tepi layar | Hal penting di luar kamera, maksimal 4 | HP dan tablet |
| Ikon kejadian | Di bawah jam, maksimal 2 | Selama kejadian berjalan |

PC memakai susunan sama tanpa tombol jempol. Petunjuk Aksi melayang di dekat target.

### Teriakan bahaya

```
        ( ! )
   HEART STOPPED!
```

- Satu sampai tiga kata + ikon, paling lama 1,5 detik, sepertiga atas layar.
- Firasat memakai ikon kuning. Bingkai merah hanya untuk henti jantung, mati lampu, dan pasien menuju pintu.
- Wabah memakai bingkai hijau dan ikon awan.

## 6. Kartu pasien

Pemilik: Alek. Tahap M1.

```
Belum diperiksa        Sudah diperiksa          Gawat
+--------------+      +--------------+      +--------------+
| (o_o)    ?   |      | (o_o)  Tummy |      | (>_<)  Flu ! |
| [ ? ]        |      | [v][botol o] |      | [v][botol *] |
| ########==== |      | #####======= |      | ##========== |
+--------------+      +--------------+      +--------------+
   Sabar hijau           Sabar kuning         merah + goyang
```

| Hal | HP | PC |
|---|---|---|
| Ukuran | 104 × 58 | 158 × 86 |
| Terlihat | 4, sisanya "+2" | 8 |
| Nama penyakit | ikon saja | ikon + teks |
| Ikon langkah | 24 | 31 |

1. Urutan kartu tetap sesuai kedatangan. Kartu tidak meloncat-loncat; yang gawat bergoyang di tempat.
2. Pasien gawat yang berada di "+2" menggantikan kartu paling tenang.
3. Langkah: selesai = hijau muda + centang, sekarang = kuning, nanti = mint pucat.
4. Langkah ramuan menampilkan **bentuk botol** dan ikonnya, bukan hanya warna.
5. Pasien tidur mendapat bilah Tidur ungu di bawah bilah Sabar, dengan ikon bulan.
6. Henti jantung mengganti seluruh kartu dengan angka mundur dan ikon petir.
7. Ketuk kartu di HP: kamera menengok ke pasien itu 1 detik.
8. Gelembung di atas kepala pasien di dunia berisi ikon langkah berikutnya, sama dengan yang di kartu.

## 7. Overlay task

Pemilik: pemegang level mesinnya. Kerangka panel: Alek.

```
+----------------------------------------------------------------+
|  2:18                 [kartu][kartu][kartu]                    |
|          +--------------------------------------+              |
|          | [ikon] CHECK-UP      Mr. Lee    ( X )|              |
|          |                                      |              |
|          |            area main                 |              |
|          |            460 x 300                 |              |
|          |                                      |              |
|          | Drag to the glowing spots   [Tidur]  |              |
|          +--------------------------------------+              |
| ( stik tipis )                                      ( High 5 ) |
+----------------------------------------------------------------+
```

1. Tinggi panel paling besar 60% layar HP dan 45% layar PC. Latar ruangan digelapkan paling banyak 40%.
2. Area main digambar di kanvas 460 × 300, lalu diskalakan. Semua angka task di [Mesin](../01-Desain/Mesin.md) memakai kanvas itu.
3. Bantuan satu baris dengan gambar tangan yang bergerak pada 2 kali pertama. Setelah itu ikon saja.
4. Salah: panel goyang 0,3 detik, warna abu-abu hangat. Bukan merah.
5. Berhasil: centang besar 0,3 detik lalu panel tertutup sendiri.
6. Tombol X 56 × 56 di HP. Latar mint. PC menampilkan tanda tombol `X`.
7. Jari menutupi benda kecil. Alat ditampilkan 60 titik di atas jari.
8. Panel masuk dalam 0,15 detik dan langsung menerima input.

## 8. Roda ping

Muncul di sekitar tombol High five atau kursor. Diameter 180 di HP, tiap pilihan minimal 56.

```
            [tangan]
           Help here!
 [centang]     ( )     [sarung tangan]
  On it!             Throw it to me!
            [benda]
           Need this!
```

Pilihan yang disorot membesar dan kuning. Di Lobby isinya emote.

## 9. Pesta dan papan level

Pemilik: Dhanes. Tahap M1.

### Papan level

```
+----------------------------------------------------------------+
|  CHOOSE A LEVEL                            [bintang] 6     (X) |
|  [ Clinic ]   [ City Hospital 6/8 ]   [ Hospital Ship ]        |
|                                                                |
|  +------+  +------+  +------+  +------+  +------+              |
|  | L01  |  | L02  |  | L03  |  | L04  |  | L05  |              |
|  | ***  |  | **-  |  | *--  |  | NEW  |  |gembok|              |
|  +------+  +------+  +------+  +------+  +------+              |
|                                                                |
|  L04 Noodle Arms   [mesin baru]  [kekacauan baru]   [ START ]  |
+----------------------------------------------------------------+
```

- Tiap kotak minimal 96 × 84 di HP. Lima kotak muat satu baris di 667 lebar.
- Level terkunci menampilkan gembok **dan** syaratnya: "Get 1 star in L04".
- Anggota melihat papan yang sama dengan tulisan "Leader is choosing".

### Layar pesta

```
+--------------------------------------------------+
|  L04 NOODLE ARMS                 Starting in 8   |
|  (mahkota)                                       |
|  [ Dhan ]   [ Alek ]   [ kosong ]   [ kosong ]   |
|    Ready      ...                                |
|  [ ] Friends only      [ ] Bring the Intern      |
|  [ Leave ]                 [ READY ] / [ START ] |
+--------------------------------------------------+
```

"Bring the Intern" hanya tampil kalau pesta berisi 1 orang. Aturan pad ada di [Lobby §3](../01-Desain/Lobby.md#3-pad-pesta).

### Layar tunggu

Nama level, gambar mesin baru, satu tips bergambar, dan ambulans kecil yang berjalan. Setelah 30 detik muncul tombol "Back to pad".

## 10. Layar hasil

Pemilik: Alek. Tahap M1. Urutan isinya dari [Skor dan Progresi §4](../01-Desain/Skor-dan-Progresi.md#4-layar-hasil).

```
+----------------------------------------------------------------+
|  SHIFT DONE!                                 [*]  [*]  [ ]     |
|  [clip] Shift score 412        37 more for 3 stars             |
|                                                                |
|  Sent home 9        Lost 1        Best streak 5                |
|                                                                |
|  [Dhan]           [Alek]                                       |
|  Longest throw    Slipped the most                             |
|                                                                |
|  You got   [koin] +85  shift 40 · new star 45                  |
|                                                                |
|  [ LOBBY ]                 [ REPLAY ]        [ NEXT LEVEL ]    |
+----------------------------------------------------------------+
```

- Bisa dilewati dengan satu ketukan. Ketukan pertama menampilkan semua angka, baru yang kedua menekan tombol.
- 0 bintang tetap ceria: "So close! The patients want a rematch."
- Coins memakai ikon koin dan baru tampil mulai M4. Sebelum itu baris "You got" berisi bintang baru saja.
- Pemain tanpa hadiah melihat satu kalimat alasannya.
- Next terkunci menampilkan syaratnya di dalam tombol.

## 11. Toko dan skill (M4)

Pemilik: Dhanes. Hanya di ruangan toko di Lobby.

```
+----------------------------------------------------------------+
|  SHOP     [Skills] [Outfits] [Team] [VIP]     [koin] 1,240 (X) |
|                                                                |
|  +---------------+   Quick Scrubs                              |
|  |  coba di      |   Walk a little faster                      |
|  |  cermin       |   Level 1 > 2      +2% > +3%                |
|  +---------------+   Just for you                              |
|                                                                |
|                      [ BUY  700 Coins ]                        |
+----------------------------------------------------------------+
```

1. Harga Robux dibaca dari Roblox saat itu juga, bukan ditulis di UI. Ikon Robux dan ikon koin tidak pernah berdampingan di tombol yang sama.
2. Tiap skill menampilkan "Just for you" atau "Helps your party".
3. Kurang Coins: tombol mati + "350 more to go". Tidak otomatis menawarkan Robux.
4. Tidak ada hitung mundur, "tinggal 2 lagi", atau harga dicoret palsu.
5. Membeli dengan Coins di atas 1.000 butuh satu konfirmasi.
6. Barang bisa dicoba sebelum dibeli.

Isi dan harga: [Katalog Produk](../05-Bisnis/Katalog-Produk.md).

## 12. Pengaturan

```
+--------------------------------------------------+
|  SETTINGS                                  ( X ) |
|  Sound      Music ====o----   Effects ======o    |
|  Screen     Camera shake [On]   Flashes [On]     |
|             Text size  [100] 120  140            |
|  Controls   Button size  85 [100] 120            |
|             Left-handed [Off]   Easy hold [Off]  |
|             Aim help  [Normal] Strong            |
|             Vibration [On]                       |
|  Lobby      Intern [On]                          |
+--------------------------------------------------+
```

Perubahan langsung terasa tanpa tombol simpan. Saat dibuka di tengah ronde, ruangan tetap jalan dan panelnya tidak menutupi jam. Baris Intern hanya tampil di Lobby.

## 13. Aksesibilitas

| Aturan | Cara mengecek |
|---|---|
| Kontras teks minimal 4,5 : 1 | Teks putih hanya di atas `hud`, `ink`, atau `danger`. Di atas kuning dan mint selalu `ink` |
| Tidak mengandalkan warna | Tangkapan layar abu-abu tetap bisa dimainkan |
| Tidak mengandalkan suara | Main L01 tanpa suara |
| Text size 140% muat | Buka semua layar di 667 × 375 |
| Gamepad | Setiap layar punya fokus awal, B menutup, fokus terlihat dengan garis kuning 4 |
| Kedip | Paling banyak 3 kali per detik, mati kalau Flashes = Off |
| Goyangan panel | Mati kalau Camera shake = Off, diganti ikon |

## 14. Teks dan lokalisasi

Sumber teks bahasa Inggris, diterjemahkan ke Indonesia ([ADR-0007](../07-Keputusan/ADR-0007.md)).

1. Kode tidak pernah berisi kalimat yang dilihat pemain. Yang ditulis adalah **kunci**.
2. Pola kunci: `layar.bagian.nama`, huruf kecil dan garis bawah.

| Kunci | Inggris | Indonesia |
|---|---|---|
| `hud.score.label` | Shift score | Skor shift |
| `hud.hint.give_potion` | Give {Potion} potion | Beri ramuan {Potion} |
| `alert.cardiac_arrest` | HEART STOPPED! | JANTUNG BERHENTI! |
| `task.checkup.help` | Drag to the glowing spots | Geser ke titik menyala |
| `results.more_for_star` | {Points:int} more for {Stars:int} stars | Kurang {Points:int} lagi untuk {Stars:int} bintang |
| `board.locked.star` | Get 1 star in {Level} | Dapatkan 1 bintang di {Level} |

3. Angka dan nama masuk lewat parameter. Jangan menyambung potongan kalimat, karena urutan katanya beda.
4. Terjemahan dipanggil lewat `Translator:FormatByKey`, dan `GetTranslatorForPlayerAsync` dibungkus `pcall` karena bisa gagal ([dokumentasi](https://create.roblox.com/docs/production/localization/localize-with-scripting)). Kalau gagal, pakai teks Inggris.
5. Nama game, "Intern", dan nama pasien tidak diterjemahkan.
6. Teks Indonesia sering lebih panjang. Sediakan ruang 40% lebih.
7. Kalimat paling panjang 8 kata di dalam ronde dan 14 kata di Lobby.
8. Kata "pil", "dosis", "suntik", "darah", dan nama obat tidak dipakai di teks mana pun.

## 15. Selesai kalau

- [ ] `Gallery` menampilkan semua komponen, termasuk keadaan mati dan fokus gamepad
- [ ] Semua layar muat di 667 × 375 dengan Text size 140% dan bahasa Indonesia
- [ ] Tidak ada area sentuh di bawah 48
- [ ] Orang baru menunjuk pasien yang paling mendesak dalam 2 detik dari melihat kartu
