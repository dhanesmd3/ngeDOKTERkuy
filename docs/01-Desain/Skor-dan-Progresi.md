# Skor dan Progresi

Semua angka nilai awal. Server yang menghitung semuanya; client hanya menampilkan.

## 1. Tiga angka yang jangan tertukar

| Nama | Milik | Tersimpan | Gunanya |
|---|---|---|---|
| **Koin ronde** (`roundCoins`), di layar "Shift score" | Seluruh pesta, satu ronde | Hanya rekor pribadi | Menentukan bintang |
| **Bintang** (`stars`) | Tiap pemain, per level | Ya, nilai tertinggi | Membuka level |
| **Coins** (`coins`) | Tiap pemain | Ya | Skill dan kosmetik di Lobby mulai M4 |

Progres akun hanya bintang dan Coins. Tidak ada angka tingkat akun yang lain.

Kata "koin" tanpa keterangan di dokumen desain selalu berarti koin ronde. Di layar keduanya memakai nama dan ikon berbeda; aturannya ada di [Monetisasi §2](../05-Bisnis/Monetisasi.md#2-tiga-angka-yang-jangan-tertukar).

## 2. Rumus koin ronde

### Pasien pulang

```
bayaran = bulatkan( (dasar + 20 × Sabar sisa ÷ 125) × beruntun )
beruntun = 1 + 0,1 × min(5, urutan − 1)
```

`urutan` = 1 untuk pasien sembuh pertama setelah awal ronde atau setelah ada pasien hilang. Jadi pasien ke-6 dan seterusnya mendapat ×1,5.

| Penyakit | Dasar | Paling kecil | Paling besar |
|---|---|---|---|
| `Tummy` | 30 | 30 | 75 |
| `Flu` | 35 | 35 | 83 |
| `BrokenBone` | 45 | 45 | 98 |
| `Mystery` | 50 | 50 | 105 |
| `Swallowed` | 60 | 60 | 120 |
| `Appendix` | 50 | 50 | 105 |
| `HeartSwap` | 85 | 85 | 158 |
| `Sleepwalk` | 45 | 45 | 98 |
| `Combo` | 60 | 60 | 120 |
| `Magnetitis` | 65 | 65 | 128 |

Paling besar = Sabar penuh dan beruntun ×1,5. Pembulatan setengah ke atas.

### Lainnya

| Kejadian | Koin | Beruntun |
|---|---|---|
| Mengepel satu genangan | +2 | tetap |
| Pasien hilang karena apa pun | −20 | kembali ke awal |
| Pasien kabur lalu tertangkap | 0 | tetap |
| Salah di task | 0 | tetap |
| Pasien masih di ruangan saat waktu habis | 0 | tetap |

Aturan:

1. Koin tidak pernah di bawah 0. Denda saat koin 12 menghasilkan 0, bukan utang.
2. Pasien tertular tidak dibayar lebih. Mencegah lebih menguntungkan daripada mengobati.
3. Pasien pulang dihitung saat melewati `ExitDoor`, sebelum jam menyentuh 0. Kalau sama-sama di langkah server yang sama, pasien dihitung dulu.
4. Koin milik tim. Tidak ada skor per orang, supaya tidak ada yang berebut mengantar.
5. Skill dan barang tim tidak mengalikan koin ronde.
6. Bonus sifat dari [Pasien dan Penyakit §7](Pasien-dan-Penyakit.md#7-sifat-pasien): `Twins` +20 setelah pasangan lengkap dan `Celebrity` ×1,5 pada bayaran akhir. Keduanya **tidak** dihitung saat menetapkan ambang bintang.

### Contoh satu ronde

| # | Kejadian | Hitungan | Koin | Total |
|---|---|---|---|---|
| 1 | `Tummy`, Sabar 100 | (30 + 16) × 1,0 | 46 | 46 |
| 2 | `Tummy`, Sabar 75 | (30 + 12) × 1,1 = 46,2 | 46 | 92 |
| 3 | `Flu`, Sabar 60 | (35 + 9,6) × 1,2 = 53,5 | 54 | 146 |
| 4 | Mengepel 2 genangan | 2 × 2 | 4 | 150 |
| 5 | Pasien kabur lewat pintu | denda | −20 | 130 |
| 6 | `BrokenBone`, Sabar 75 | (45 + 12) × 1,0 | 57 | 187 |
| 7 | `Flu`, Sabar 50 | (35 + 8) × 1,1 = 47,3 | 47 | 234 |
| 8 | `Tummy`, Sabar 25 | (30 + 4) × 1,2 = 40,8 | 41 | 275 |

Kehilangan satu pasien di baris 5 sebenarnya lebih mahal dari 20 koin. Tanpa kehilangan itu, baris 6 sampai 8 memakai ×1,3, ×1,4, dan ×1,5, jadi 74 + 60 + 51 = 185, bukan 145. Selisih totalnya 60.

## 3. Bintang

1. Tiap level punya `starCoins`: tiga angka untuk masing-masing 1, 2, 3, dan 4 pemain. Angkanya ditulis di dokumen level dan data level. Ringkasannya di [Kurva Level](../02-Level/Kurva-Level.md). Jangan menyalinnya ke sini.
2. Bintang = jumlah ambang yang dicapai koin ronde di akhir. Tepat sama dengan ambang = dapat.
3. HUD menampilkan bilah ke ambang berikutnya sejak awal ronde.
4. Semua anggota yang memenuhi syarat hadiah mendapat bintang yang sama.
5. Yang tersimpan nilai tertinggi. Main ulang tidak pernah menurunkan bintang.
6. Menyelesaikan ronde dengan 0 bintang tidak membuka level berikutnya.

### Menetapkan ambang

Dipakai penulis level untuk angka pertama, lalu diganti hasil uji:

1. Hitung pasien yang masih sempat selesai: datang paling lambat 40 detik sebelum ronde habis. Pakai jarak datang level itu dan pengali kontrak untuk 1, 2, 3, 4 pemain.
2. Hitung koin kalau semuanya sembuh dengan Sabar tersisa 60%, sesuai campuran penyakit, dan beruntun tidak putus. Ini **potensi**.
3. Titik awal **Bab 1**: 1 bintang = 25% potensi, 2 bintang = 40%, 3 bintang = 75%. **Bab 2 dan 3**: 35%, 60%, 80%. Bulatkan ke kelipatan 10. Cara lengkapnya di [Kurva Level](../02-Level/Kurva-Level.md#cara-menghitung-bintang).
4. Mainkan 5 ronde per jumlah pemain **tanpa skill dan tanpa barang tim**. Geser sampai: di Bab 1 tim yang baru pertama main biasanya dapat 2. Mulai Bab 2 tim baru dapat 1, tim yang sudah pernah menang dapat 2. Tim rapi selalu bisa 3.
5. Periksa bahwa 3 bintang pernah dicapai minimal sekali tiap jumlah pemain sebelum level dianggap selesai.

Contoh cara hitung, **bukan** ambang resmi: 8 pasien dengan dasar 35. Tiap pasien 35 + 12 = 47. Jumlah pengali beruntun 1 + 1,1 + 1,2 + 1,3 + 1,4 + 1,5 × 3 = 10,5. Potensi ±494. Dengan persen Bab 2, titik awalnya 170 / 300 / 400 setelah dibulatkan.

### Jumlah pemain untuk ambang

| Keadaan | Kolom yang dipakai |
|---|---|
| Solo, dengan atau tanpa Intern | 1 pemain |
| Tidak ada yang keluar | Jumlah pemain saat ronde mulai |
| Ada yang keluar | Rata-rata jumlah pemain menurut waktu, dibulatkan ke terdekat; tepat setengah dibulatkan ke bawah |

Contoh: 3 orang main 240 detik, satu keluar di detik 60. Rata-rata (3 × 60 + 2 × 180) ÷ 240 = 2,25 → kolom 2 pemain. Kolom hanya boleh turun selama ronde. HUD memberi tahu saat ambang berubah.

Pemain diam tetap dihitung untuk ambang. Yang turun hanya jarak datang pasien. Kalau ambang ikut turun, orang bisa sengaja diam untuk mempermudah.

## 4. Layar hasil

Urutan tampil, paling lama 6 detik dan bisa dilewati:

1. "Shift score" menghitung naik, bintang berbunyi satu per satu.
2. Kalau kurang dari 3 bintang: "37 more for 3 stars".
3. Tiga angka: pasien pulang, pasien hilang, beruntun terpanjang.
4. Satu gelar lucu per orang, dari hal yang tercatat: lemparan terjauh, paling sering terpeleset, tangkapan terbanyak, paling banyak kesetrum, paling rajin mengepel. Tidak ada gelar "paling jelek".
5. Hadiah pribadi: Coins, dipisah menjadi ronde selesai, bintang baru, dan bonus harian.
6. Tombol Next, Replay, Lobby. Aturannya di [Lobby §9](Lobby.md#9-kembali-dari-level).

## 5. Syarat hadiah

Bintang dan Coins hanya diberikan ke pemain yang:

1. masih di server saat ronde selesai,
2. tidak diam lebih dari separuh ronde (diam = tanpa gerak dan tanpa aksi selama 45 detik; hitungan diam dimulai dari detik pertama), dan
3. melakukan minimal 3 aksi sah: mengambil dari mesin, menaruh di tempat yang cocok, menyelesaikan task, menangkap, atau mengantar pulang.

Yang gagal melihat alasannya di layar hasil. Tidak ada hukuman lain. Putus sambungan sebelum hasil = tidak ada hadiah di versi pertama.

## 6. Buka level

### Aturan

Level N terbuka untuk seorang pemain kalau **semua** ini benar:

1. **Rantai:** L01 sampai level N−1 masing-masing sudah punya minimal 1 bintang di akun itu.
2. **Gerbang Bab 2 (L06):** jumlah bintang L01 sampai L05 minimal **8** dari 15.
3. **Gerbang Bab 3 (L11):** jumlah bintang L01 sampai L10 minimal **18** dari 30.

L01 selalu terbuka. Gerbang hanya menghitung bintang dari level **sebelum** bab itu. Bintang dari L08 tidak bisa membantu membuka Bab 2.

Kodenya sudah ada di `LevelCatalog.isUnlocked` (`src/shared/LevelCatalog.luau`). Syarat 8 dan 18 bintang tersimpan di `LevelCatalog.chapters`. Contoh di bawah sudah jadi tes di `tests/SharedSpec.luau`.

Status terbuka **dihitung dari bintang**, tidak disimpan sebagai data sendiri. Jadi tidak ada dua sumber yang bisa berbeda.

### Ikut teman ke level yang belum terbuka

- Yang diperiksa hanya **pemimpin**. Anggota boleh ikut ke level mana pun yang terbuka untuk pemimpin.
- Bintang anggota tetap tersimpan penuh.
- Bintang itu **tidak** membuka level berikutnya sampai rantainya tersambung. Papan level menandainya "Saved for later".
- Begitu level yang bolong terisi, bintang simpanan langsung ikut dihitung dan level di depannya terbuka tanpa harus diulang.
- Kalau pemimpin keluar, pemain lain tidak mewarisi hak bukanya. Next memeriksa pemimpin baru.

### Contoh yang wajib jadi uji otomatis (R-22)

| # | Bintang | Ditanya | Hasil | Alasan |
|---|---|---|---|---|
| 1 | kosong | L01 | terbuka | Selalu |
| 2 | L01 = 0 | L02 | terkunci | 0 bintang tidak cukup |
| 3 | L01 = 1 | L02 | terbuka | |
| 4 | L01 = 1, L09 = 3 | L10 | terkunci | Rantai putus di L02 |
| 5 | L01 = 1, L03 = 2 | L04 | terkunci | L02 kosong |
| 6 | L01 = 1, L02 = 1, L03 = 2 | L04 | terbuka | Bintang L03 dari ikut teman langsung dipakai |
| 7 | L01 sampai L05 = 1 semua | L06 | terkunci | 5 dari 8 |
| 8 | L01 sampai L05 = 2, 2, 2, 1, 1 | L06 | terbuka | Tepat 8 |
| 9 | L01 sampai L05 = 1 semua, L06 sampai L08 = 3 semua | L06 | terkunci | Bintang Bab 2 tidak dihitung untuk gerbang Bab 2 |
| 10 | Sama dengan 9, lalu L01 menjadi 3 dan L02 menjadi 2 | L09 | terbuka | Gerbang 8 terpenuhi, L06 sampai L08 sudah berbintang |
| 11 | L01 sampai L10 = 17 total, semua minimal 1 | L11 | terkunci | 17 dari 18 |
| 12 | L01 sampai L10 = 18 total, semua minimal 1, Bab 1 = 8 | L11 | terbuka | |

Celah lain yang ditutup:

- `levelId` dari client atau `TeleportData` tidak dipercaya. Hospital menghitung `isUnlocked` untuk pemimpin dari data tersimpan.
- Pemimpin diganti saat hitung mundur di Lobby: hak diperiksa ulang.
- Dua server menyimpan level yang sama: gabungkan dengan nilai terbesar per level, jangan menimpa seluruh tabel.
- Level belum dirilis selalu terkunci walau syaratnya terpenuhi. Bintangnya tidak bisa didapat.
- Ambang bintang yang berubah tidak menghapus bintang lama.

## 7. Coins setelah ronde

Rumus, bonus bintang baru, bonus harian, dan contoh pendapatan hanya ditulis di [Monetisasi §3](../05-Bisnis/Monetisasi.md#3-coins-masuk-dan-keluar). Hospital memberi masukan ini ke pemberi hadiah: `levelId`, bintang ronde ini, bintang terbaik sebelumnya, dan apakah pemain memenuhi syarat §5.

M1 sampai M3: Coins sudah dihitung dan disimpan, tapi belum ada tempat belanja. Sebelum rilis awal, putuskan berdua apakah saldo pemain uji dipertahankan.

## 8. Hadiah

| Hadiah | Didapat dari | Kapan terasa |
|---|---|---|
| Level dan mesin baru | Rantai bintang di §6 | Hampir tiap ronde di Bab 1 |
| Bab baru | 8 dan 18 bintang | Setelah Ujian |
| Coins | Ronde selesai dan bintang baru | Tiap ronde |
| Slot skill | Jumlah bintang, lihat [Skill dan Perk §4](../05-Bisnis/Skill-dan-Perk.md#4-slot-aktif) | Beberapa kali sepanjang game |
| Lesson Ticket | Bintang pertama di tiap Ujian, lihat [Skill dan Perk §3](../05-Bisnis/Skill-dan-Perk.md#3-harga-dan-cara-dapat-gratis) | Tiga kali |
| Kosmetik | Dibeli dengan Coins | Saat pemain mau |

Tidak ada hadiah yang hilang karena kalah, tidak main, atau berhenti beberapa hari.

## 9. Alasan main ulang

| Alasan | Yang ditampilkan |
|---|---|
| Bintang kurang | Papan level: bintang kosong berdenyut di level terendah yang belum 3 |
| Rekor pribadi | Koin tertinggi per level dan per jumlah pemain |
| Gerbang bab | "2 more stars opens City Hospital" + saran level yang paling dekat ambangnya |
| Teman | "Party up again" setelah ronde |
| Kejadian mingguan (M5) | Aturan iseng untuk level lama |

## 10. Urutan uji

- [ ] Contoh satu ronde di §2 menghasilkan 275 di uji otomatis
- [ ] Denda saat koin 12 menghasilkan 0
- [ ] Koin tepat di ambang memberi bintang
- [ ] 12 contoh buka level lolos
- [ ] Pemain diam sepanjang ronde tidak mendapat hadiah, temannya tetap mendapat
- [ ] Keluar di detik terakhir lalu masuk: tidak ada bintang dobel atau setengah tersimpan
- [ ] Replay dengan hasil lebih buruk tidak menurunkan bintang dan rekor
- [ ] Layar hasil, papan level, dan data tersimpan menunjukkan bintang yang sama
