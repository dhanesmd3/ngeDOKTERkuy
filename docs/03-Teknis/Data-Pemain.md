# Data Pemain

Pemilik: Dhanes (`src/sharedServer/PlayerData.luau`, tugas D-03). Dipakai di Lobby dan Hospital. Tipe resminya `PlayerProfile` di `src/shared/Types.luau`.

Penyimpanannya memakai [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) 1.0.3 (Apache-2.0), disahkan lewat [ADR-0009](../07-Keputusan/ADR-0009.md). Salinannya di `src/sharedServer/Vendor/ProfileStore.luau`, sama persis dengan commit `45c9847`, dan **tidak diedit**. Semua akses dibungkus `PlayerData`, jadi menggantinya hanya mengubah satu berkas.

## 1. Skema versi 1

| Field | Isi awal | Catatan |
|---|---|---|
| `version` | 1 | Lihat §3 |
| `levels` | `{}` | `levels.L01 = { stars = 2, bestCoins = { 210, 0, 0, 0 }, plays = 3 }`. `stars` hanya naik. `bestCoins` = rekor untuk 1, 2, 3, 4 pemain |
| `coins` | 0 | Dompet `Coins`, bukan koin ronde |
| `skills` | `{}` | ID skill → tingkat 1 sampai 3. Dipakai mulai M4 |
| `activeSkills` | `{}` | Daftar ID, paling banyak sejumlah slot |
| `lessonTickets`, `teamTokens` | 0 | Isi [Katalog Produk](../05-Bisnis/Katalog-Produk.md), M4 |
| `owned` | `{}` | ID kosmetik → `true` |
| `equipped` | `{}` | Slot → ID kosmetik |
| `vipClaims` | `{}` | `"2027-03"` → ID baju |
| `lastDailyBonus` | `""` | Tanggal UTC bonus ronde pertama hari itu |
| `purchaseHistory` | `{}` | `PurchaseId` → `os.time()` |
| `settings` | `{}` | Suara, goyangan kamera, kilat |
| `seen` | `{}` | Tutorial dan pesan sekali tampil |
| `saveMark` | 0 | Nomor `commit` terakhir. Hanya dipakai `PlayerData` untuk mengenali simpanan yang sudah sampai. Tidak ada di `Types` dan tidak dikirim ke pemain |

**Tidak disimpan:** level terbuka (dihitung `LevelCatalog.isUnlocked`), total bintang, slot skill (dihitung dari bintang), kepemilikan pass, dan status langganan. Semua ini dihitung atau ditanya ulang, jadi tidak bisa basi. Tidak ada XP atau level akun.

Tiga susunan skill tersimpan (pass `ExtraPocket` dan VIP) ditambah sebagai field `loadouts` saat D-20 dikerjakan.

Nama store `PlayerData`, kunci `Player_<UserId>`. Tiap orang punya experience uji sendiri, jadi datanya terpisah dari game utama dengan sendirinya.

## 2. Pintu masuk

Modul lain tidak pernah menyentuh ProfileStore atau tabel datanya langsung.

```luau
PlayerData.start()                                -- once per server
PlayerData.waitFor(player, timeout): boolean      -- true once loaded
PlayerData.read(player): Types.PlayerProfile?     -- treat as read-only
PlayerData.getProgress(player): { [string]: number }  -- levelId -> stars
PlayerData.canPlay(player, levelId): boolean      -- LevelCatalog.canPlay
PlayerData.recordResult(player, result): Reward?  -- stars, best round coins, plays, Coins. nil = nothing saved
PlayerData.update(player, fn): boolean            -- change memory, saved by auto-save
PlayerData.commit(player, fn): boolean            -- change and confirm it reached the DataStore
PlayerData.beginTeleport(player): boolean         -- freeze and save. false = do not teleport
PlayerData.cancelTeleport(player)                 -- the teleport failed
```

`start` dipanggil setelah `Net.start`. `fn` menerima tabel data dan tidak boleh yield. Setelah tiap perubahan, `PlayerData` mengirim `ProfileChanged` ke pemain itu, tanpa `purchaseHistory` dan `saveMark`.

`recordResult` hanya dipanggil untuk pemain yang berhak dapat hadiah ([Skor](../01-Desain/Skor-dan-Progresi.md)). Isinya fungsi murni `applyResult(data, result, today) -> Reward` di `ProfileRules.luau`, bersama migrasi dan pemangkasan tanda terima. Tesnya di `tests/ProfileSpec.luau`. Bonus VIP belum dihitung (D-20).

## 3. Versi dan migrasi

1. Data dimuat → `migrate(data)` → baru dipakai.
2. Tiap versi punya satu fungsi: `migrations[1]` mengubah versi 1 menjadi 2, dan seterusnya. Dijalankan berurutan.
3. Fungsi lama tidak pernah diubah setelah rilis.
4. Menambah field dengan isi awal **tidak** butuh versi baru. `Reconcile()` mengisinya. Mengganti nama, arti, atau bentuk field butuh versi baru.
5. Versi data lebih baru dari yang dikenal server = server lama saat pembaruan. **Jangan dimuat dan jangan disimpan.** Minta pemain masuk lagi.
6. Dua salinan data bertemu: ambil nilai terbesar per level, jangan menimpa seluruh tabel `levels`.
7. ID di Kontrak Inti tidak pernah diganti nama, karena menjadi kunci data.

Tes wajib: contoh data tiap versi lama masuk, versi terbaru keluar, dijalankan dua kali hasilnya sama.

## 4. Kunci sesi

Masalahnya: Lobby dan Hospital adalah dua server. Kalau Hospital membaca sebelum Lobby selesai menulis, koin kembali ke angka lama.

ProfileStore mencatat server mana yang memegang data. Server kedua meminta, server pertama menyimpan lalu melepas.

```mermaid
sequenceDiagram
  participant L as Lobby
  participant D as DataStore
  participant H as Hospital
  L->>D: Save() sebelum teleport
  L->>L: tandai pemain "teleporting"
  L->>H: TeleportAsync
  H->>D: StartSessionAsync
  Note over L,H: Lobby masih memegang kunci? ProfileStore meminta Lobby melepas
  L->>D: PlayerRemoving → EndSession, simpan terakhir
  D-->>H: data terbaru + kunci
```

Aturan:

- `StartSessionAsync` memakai `Cancel` yang bernilai benar saat pemain sudah pergi.
- `EndSession` dipanggil di `PlayerRemoving`, **bukan** sebelum teleport. Teleport bisa gagal dan pemain masih butuh datanya.
- `OnSessionEnd` biasanya mengeluarkan pemain. Kecualikan pemain yang bertanda "teleporting", supaya dia tidak ditendang di tengah perjalanan.
- Tidak ada perubahan data setelah tanda "teleporting", kecuali tanda terima pembelian.
- Teleport gagal → tanda dihapus, semua normal lagi.
- `Steal` tidak pernah dipakai di game. Itu melewati kunci.

Data tidak termuat dalam 30 detik:

| Tempat | Yang terjadi |
|---|---|
| Lobby | Tombol main terkunci, coba lagi otomatis. Terus gagal: boleh L01 tanpa simpan setelah pemain setuju |
| Hospital, pemimpin | Bintangnya dianggap kosong, jadi level menjadi `L01` |
| Hospital, anggota | Tetap ikut main. Hasilnya tidak disimpan dan dia diberi tahu |

Data kosong karena gagal muat **tidak pernah** disimpan.

## 5. Kapan disimpan

| Saat | Cara |
|---|---|
| Berkala | Simpan otomatis bawaan pustaka |
| Ronde selesai | `update`, lalu satu `Save()` |
| Sebelum teleport dari Lobby | `Save()` |
| Pembelian Robux | `commit` |
| Belanja Coins, ganti baju, pengaturan | `update` saja |
| Pemain keluar atau server mati | `EndSession` |

Batas DataStore per server: baca dan tulis masing-masing 60 + 40 × jumlah pemain per menit ([batas](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)). Pola di atas jauh di bawahnya. Jangan memanggil `Save()` di dalam loop.

## 6. Pembelian tepat satu kali

Kode `ProcessReceipt` dan daftar tesnya ada di [Monetisasi §6](../05-Bisnis/Monetisasi.md#6-alur-processreceipt). Dipasang di **Lobby dan Hospital**, karena tanda terima bisa datang di mana saja.

Cara `commit` bekerja:

1. Tunggu data termuat. Tidak memegang kunci sesi → `false`.
2. Antre: satu `commit` per pemain pada satu waktu.
3. Jalankan `fn(data)`. Barang dan `purchaseHistory[PurchaseId]` berubah di tabel yang sama, tanpa yield di antaranya, jadi keduanya masuk satu tulisan.
4. `Save()`, lalu tunggu sampai `LastSavedData` memuat perubahan itu. Batas 30 detik.
5. Terlihat → `true`. Tidak → `false`.

**Kalau langkah 4 gagal, perubahan di memori dibiarkan.** Jangan dibatalkan. Tulisan yang balasannya hilang bisa jadi sudah tersimpan, dan membatalkannya membuat barang hilang. Karena `PurchaseId` sudah tercatat bersama barangnya, tanda terima yang datang lagi tidak menambah apa pun; dia hanya memastikan penyimpanan.

`purchaseHistory` menyimpan semua yang berumur di bawah 60 hari dan minimal 200 terbaru.

## 7. Studio dan pengujian

- Bawaan di Studio: `ProfileStore.Mock`, data hilang saat berhenti. Tidak ada yang tersimpan tanpa sengaja.
- Atribut Workspace `DevRealData = true` memakai DataStore sungguhan di experience uji sendiri. **Studio Access to API Services** harus nyala.
- Experience utama tidak pernah dibuka dengan `DevRealData`.

## 8. Urutan uji

- [ ] Dapat bintang, keluar, masuk lagi: bintang ada
- [ ] Main ulang dengan hasil lebih jelek: bintang tidak turun
- [ ] Dua sesi akun yang sama: sesi lama tertutup, tidak ada angka mundur
- [ ] Lobby → Hospital → Lobby 10 kali cepat: koin selalu benar
- [ ] Teleport dibuat gagal: pemain tidak ditendang, data masih bisa berubah
- [ ] Server dimatikan di tengah ronde: hasil ronde sebelumnya tersimpan
- [ ] Data versi 2 dibuka server versi 1: ditolak, tidak tertimpa
- [ ] DataStore mati total: game tetap bisa dimainkan, tidak ada data kosong yang tersimpan
