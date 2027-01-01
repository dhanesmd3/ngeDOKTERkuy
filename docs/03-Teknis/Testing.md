# Testing

Empat lapis, dari yang paling cepat. Bug sebaiknya tertangkap di lapis paling atas yang mungkin.

| Lapis | Menangkap | Kapan | Butuh |
|---|---|---|---|
| Logika murni | Aturan bintang, koin, target Aksi, busur, pengatur kejadian | Tiap Play di Studio | tidak ada |
| Solo di Studio | Alur satu pemain, task, HUD | Tiap tugas | Studio |
| Local Server | Rebutan, lempar tangkap, pemain keluar | Tiap tugas yang menyentuh server | Studio |
| Experience uji | Teleport sungguhan, data, pembelian, analytics, HP asli | Akhir tahap M | Akun kedua |

## 1. Logika murni

Berkas di `tests/`:

| Berkas | Isi |
|---|---|
| `SharedSpec.luau` | Pemeriksaan untuk `LevelCatalog`, `TeleportContract`, `Tuning` |
| `UISpec.luau` | Ukuran layar, teks, dan bilah di kit UI |
| `ProfileSpec.luau` | Hadiah ronde, migrasi, dan tanda terima di `ProfileRules` |
| `PartySpec.luau` | Aturan pad pesta di `PartyRules`. Hanya jalan di Lobby |
| `BoardSpec.luau` | Keadaan level di `BoardRules`, dicocokkan dengan `LevelCatalog`. Hanya jalan di Lobby |
| `DepartureSpec.luau` | Jeda ulangan teleport di `Departure`. Hanya jalan di Lobby |
| `ThrowSpec.luau` | Pilihan sasaran dan lengkung lemparan di `ThrowRules`, jatuh dan pantulan di `Tumble`, daftar baju di `Outfits` |
| `Run.server.luau` | Menjalankan semua spec saat Play. Diam di server asli |

Tekan Play. Output harus memuat `[Tests] … checks passed`. Baris merah dengan pesan = gagal.

Aturan menulis spec:

1. Satu berkas `<Nama>Spec.luau` mengembalikan fungsi yang **menerima modulnya sebagai argumen** dan mengembalikan jumlah pemeriksaan. Spec tidak memanggil `require` atau `game`.
2. Tambah satu baris di `Run.server.luau`.
3. Yang wajib punya spec: semua yang punya cabang dan memengaruhi koin, bintang, data, atau pilihan otomatis. Tampilan tidak perlu.
4. Keacakan masuk sebagai argumen (`Random` atau angka), supaya hasilnya bisa diulang.

Spec berikutnya dan sumber contohnya:

| Spec | Contoh yang harus lolos |
|---|---|
| Koin ronde | [Skor §2](../01-Desain/Skor-dan-Progresi.md#2-rumus-koin-ronde): satu ronde = 275 |
| Target Aksi | [Gameplay Inti §4](../01-Desain/Gameplay-Inti.md#4-prioritas-tombol-aksi) |
| Pilihan Intern | [Bot Intern §6](../01-Desain/Bot-Intern.md#6-bentuk-logika) |
| Pengatur kejadian | [Chaos §7](../01-Desain/Chaos.md#7-urutan-uji) |
| Data level | [Kontrak Data](Kontrak-Data.md#4-leveldef) |

**Nanti dengan Lune.** Lune menjalankan Luau tanpa Studio, cocok untuk CI. Versi yang dicek: 0.11.2. Belum dipasang; butuh persetujuan berdua. Karena modul `src/shared` saling memanggil lewat `require("./Nama")` dan spec menerima argumen, pembungkusnya cukup satu berkas kecil di luar `tests/`, mis. `tools/run-tests.luau`:

```luau
local spec = require("../tests/SharedSpec")
print(spec(
	require("../src/shared/LevelCatalog"),
	require("../src/shared/TeleportContract"),
	require("../src/shared/Tuning")
))
```

Modul yang mau dites di Lune tidak boleh memanggil `game:GetService` di baris paling atas.

## 2. Solo di Studio

1. `rojo build hospital.project.json -o build/hospital.rbxl`, buka di Studio.
2. `rojo serve hospital.project.json`, lalu Connect.
3. Workspace → Attributes → tambah `DevLevelId` (string), isi `L03`.
4. Play. Output: `[Hospital] server ready, level L03, …`.

| Atribut Workspace | Jenis | Guna |
|---|---|---|
| `DevLevelId` | string | Level yang dimuat. Mengabaikan kunci bintang dan level belum rilis |
| `DevGallery` | boolean | Di place Lobby: membuka layar pajangan semua komponen UI |
| `DevRealData` | boolean | DataStore sungguhan, lihat [Data Pemain §7](Data-Pemain.md#7-studio-dan-pengujian) |

Semua atribut `Dev…` hanya dibaca kalau `RunService:IsStudio()`. Di server asli diabaikan.

## 3. Local Server

Test → Clients and Servers → 2 pemain. Yang selalu dicoba:

- [ ] Dua pemain menekan Aksi pada benda yang sama
- [ ] Lempar, tangkap, 20 kali. Tidak ada benda hilang atau dobel
- [ ] Satu client ditutup saat memegang pasien, saat task terbuka, saat di `BoosterBlaster`
- [ ] Jaringan lambat: Studio Settings → Network → Incoming Replication Lag, coba 0,15 detik

## 4. Teleport

Menurut [dokumen teleport](https://create.roblox.com/docs/projects/teleport), `TeleportAsync` bisa diuji di mode Test dan Team Test Studio tanpa mempublikasikan perubahan. Tempat tujuan terbuka sebagai server uji baru. **Belum kami coba di proyek ini**, karena kedua place belum dipublikasikan. Di place lokal, `TeleportAsync` selalu gagal, jadi yang bisa dicek di sana hanya layar tunggu, ulangan, dan pesan gagalnya.

Batasnya:

- Kedua place harus satu experience, jadi place lokal hasil `rojo build` yang belum pernah diunggah tidak bisa menjadi tujuan.
- Di mode Test, `PrivateServerId` dan `JobId` selalu kosong. Jangan membuat logika yang bergantung padanya.
- Uji akhir tetap di experience uji yang dipublikasikan, dengan 2 akun.

Tanpa teleport sama sekali, Hospital tetap bisa dikerjakan lewat `DevLevelId`.

## 5. HP

- Emulator: Studio → Test → Device. Selalu coba 667 × 375.
- Emulator tidak meniru kecepatan HP. Sekali per tahap M, main di HP sungguhan sesuai [Performa](Performa.md).
- Tiap aksi dicoba dengan sentuhan, keyboard, dan gamepad.

## 6. Sebelum PR

- [ ] `rojo build` untuk dua project berhasil
- [ ] `[Tests]` lolos dan tidak ada galat di Output
- [ ] Baris **Coba** di tugas sudah dijalankan
- [ ] Yang belum dicoba ditulis di PR
- [ ] Dokumen berubah: `node tools/check-docs.mjs`

`rojo build` **tidak** memeriksa sintaks atau tipe Luau. Build yang berhasil bukan bukti kodenya jalan. Buka Studio dan lihat Output.
