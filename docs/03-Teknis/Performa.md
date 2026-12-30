# Performa

Patokan: HP Android kelas menengah, 4 pemain, level Ujian. Semua angka di sini **nilai awal buatan kita**, bukan batas resmi Roblox. Ganti setelah diukur di HP sungguhan pada A-17.

## 1. Target

| Hal | HP patokan | PC |
|---|---|---|
| FPS saat ramai | 30 stabil, tidak pernah di bawah 25 lebih dari 1 detik | 60 |
| Waktu per frame | ≤ 33 ms | ≤ 16,6 ms |
| Memori client | ≤ 900 MB | ≤ 1,5 GB |
| Masuk Hospital sampai bisa jalan | ≤ 15 detik | ≤ 8 detik |
| Server: satu langkah simulasi | ≤ 4 ms | |

HP patokan belum dipilih. Tulis merek dan RAM-nya di sini saat A-17 dimulai.

## 2. Anggaran satu level

| Hal | Batas | Catatan |
|---|---|---|
| Draw call | 300 | Roblox memberi contoh "di bawah 1.000" untuk perangkat patokan; ruangan kita kecil |
| Segitiga di layar | 150.000 | Contoh Roblox: di bawah 1.000.000 |
| Part dan MeshPart di map | 800 | Hiasan digabung per warna di Blender |
| Part bergerak bersamaan | 60 | |
| Part tanpa `Anchored`, di luar karakter | 0 | Lihat [Jaringan §5](Jaringan.md#5-siapa-memegang-fisika) |
| Cahaya dinamis | 8, berbayang 1 | Bayangan hanya dari matahari |
| Emitter partikel aktif | 12 | Masing-masing ≤ 20 partikel per detik di HP |
| Suara bersamaan | 12 | |

Contoh angka Roblox: [Design for performance](https://create.roblox.com/docs/performance-optimization/design).

### Per benda

Batas segitiga per jenis aset ada di [Pipeline Blender §5](../04-Seni/Pipeline-Blender.md#5-anggaran-segitiga) dan dipaksa skrip ekspor. Hitungan kasarnya untuk layar paling ramai:

| Isi | Hitungan | Segitiga |
|---|---|---|
| Bangunan level | 1 × 40.000 | 40.000 |
| Mesin | 10 × 3.000 | 30.000 |
| Pasien | 9 × 4.000 | 36.000 |
| Avatar pemain | 4 × ±8.000 (perkiraan, avatar Roblox berbeda-beda) | 32.000 |
| Barang dan hiasan | | 12.000 |
| **Total** | | **150.000** |

- Warna memakai vertex color, tanpa tekstur. Kalau terpaksa bertekstur: paling besar 512, yang kecil 256 atau kurang. 1024 memakai memori empat kali 512 ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- Mesh yang sama dipakai berulang lewat salinan. Jangan mengunggah dua kali.
- `CollisionFidelity` = Box untuk semua hiasan. Tabrakan mesin memakai satu part kotak tak terlihat.
- `RenderFidelity` = Automatic. `CastShadow` mati untuk benda di bawah 1 stud.
- Transparansi 0 atau 1. Hindari nilai di antaranya, kecuali awan dan genangan.

## 3. Jaringan

| Hal | Rata-rata | Puncak |
|---|---|---|
| Client → server per pemain | 4 per detik | 15 per detik |
| Server → tiap client, remote | 6 per detik | 25 per detik |
| Perubahan atribut, seluruh ruangan | 30 per detik | 120 per detik |
| Data masuk per client | 20 KB/detik | 50 KB/detik |

Cara tetap di bawahnya:

- Bilah memakai nilai + waktu + kecepatan, tidak dikirim tiap detik ([Jaringan §2](Jaringan.md#2-keadaan-lewat-atribut)).
- Benda terbang memakai satu busur, tidak dikirim tiap langkah.
- `Effect` boleh dibuang server kalau sudah 20 dalam detik itu.
- Server tidak pernah memakai `TweenService`. Animasi dibuat client.

## 4. Kode

1. Satu putaran simulasi server 20 kali per detik (`Tuning.Server.simulationHz`). Modul mesin dan kejadian tidak membuat putaran sendiri.
2. Client: satu `RenderStepped` untuk kamera dan benda bergerak. HUD diperbarui saat atribut berubah; bilah paling sering 10 kali per detik.
3. Pasien bukan `Humanoid`. Pakai `AnimationController`.
4. Pasien, barang, genangan, dan awan dipakai ulang dari kolam, tidak dibuat baru tiap kali.
5. Koneksi dan Instance satu ronde dibersihkan saat ronde selesai. `Replay` 10 kali tidak boleh menaikkan memori lebih dari 5%.
6. Panel task dibuat saat dibuka dan dihancurkan saat ditutup.

`StreamingEnabled` mati di Hospital: ruangannya 64 × 40 stud dan semua orang melihat semuanya. Lobby memakai bawaan.

## 5. Mode ringan

Menyala otomatis kalau FPS di bawah 25 selama 5 detik, bisa diatur di pengaturan. Yang dimatikan, berurutan: bayangan, partikel hiasan, animasi hiasan, jejak lemparan. Yang **tidak** pernah dimatikan: tanda bahaya, sorotan target, awan bersin, dan genangan.

## 6. Mengukur

| Alat | Cara buka | Dilihat |
|---|---|---|
| MicroProfiler | Ctrl+F6 | Frame yang melonjak dan sebabnya |
| Developer Console | F9 | Memori, jaringan, waktu script |
| Render Stats | Di Studio saat Play | Draw call, segitiga |
| Emulator perangkat | Test → Device | Hanya tata letak, **bukan** kecepatan |

Prosedur A-17:

1. HP sungguhan, baterai di atas 50%, tidak sedang diisi daya, kecerahan sedang.
2. L10 dengan 4 pemain, dua ronde berturut-turut. Ronde kedua yang dicatat, karena HP sudah hangat.
3. Catat FPS terendah, memori akhir, dan momen melonjak.
4. Perbaiki satu hal, ukur lagi. Tulis angka sebelum dan sesudah di PR.

Hasil ukur masuk tabel ini:

| Tanggal | HP | Level | FPS terendah | Memori | Catatan |
|---|---|---|---|---|---|
| belum ada | | | | | |
