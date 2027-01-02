# Pipeline Blender

Dari bentuk di Blender sampai tampil di game. Jalur utama: skrip di `tools/blender/`, dijalankan tanpa membuka jendela Blender ([ADR-0010](../07-Keputusan/ADR-0010.md)).

| Sudah diuji di Blender 5.3.1 Windows | Belum diuji, wajib dicoba dulu |
|---|---|
| Tiga skrip, ukuran di dalam FBX, arah sumbu, vertex color, penolakan aset yang salah | Hasil impor di Studio: ukuran, arah, warna. Pakai kubus kalibrasi (§6) |

## 1. Perintah

Jalankan dari akar repo di PowerShell. Blender tidak ada di PATH, jadi pakai alamat lengkap:

```powershell
$blender = "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"

# Berkas baru
& $blender --background --factory-startup --python-exit-code 1 --python tools/blender/new_asset.py -- XRay

# Periksa saja
& $blender --background --factory-startup assets/blender/XRay.blend --python-exit-code 1 --python tools/blender/export_asset.py -- --check

# Periksa lalu ekspor ke assets/models/XRay.fbx
& $blender --background --factory-startup assets/blender/XRay.blend --python-exit-code 1 --python tools/blender/export_asset.py

# Bangun ulang greybox + gambar pratinjau
& $blender --background --factory-startup --python-exit-code 1 --python tools/blender/make_greybox.py -- Bed --force --preview C:/Temp/pratinjau
```

- `--factory-startup` mengabaikan pengaturan pribadi. Hasilnya sama di dua komputer, dan pengaturanmu tidak berubah.
- Alamat `.blend` ditulis **sebelum** `--python`.
- Semua skrip berakhir dengan kode 1 dan pesan `GAGAL:` kalau ada masalah.
- `new_asset.py` dan `make_greybox.py` tidak menimpa `.blend` yang sudah ada tanpa `--force`. `--force` menghapus kerja tangan di berkas itu.

## 2. Satuan dan arah

**1 unit Blender = 1 stud.** Unit System `None`, Unit Scale `1`. Tidak ada meter dan tidak ada konversi.

| Arah di Blender | Di dalam FBX, diharapkan sama di Roblox | Artinya |
|---|---|---|
| +Z | +Y | Atas |
| −Y (numpad 1) | +Z | **Depan mesin**, tempat dokter berdiri |
| +X | +X | Kanan |

Depan mesin jatuh di +Z, yaitu sisi **Back** menurut Roblox (`LookVector` menunjuk −Z). Ingat ini saat memutar mesin di map.

| Acuan ukuran | Stud |
|---|---|
| Avatar | 4 lebar × 1 tebal × 5 tinggi, sudah ada sebagai kotak garis di koleksi `Guide` |
| Ruangan | 64 × 40 |
| Jalur jalan | minimal 6, supaya dua dokter berpapasan |
| Tinggi meja | 2,2 sampai 2,5 |
| Barang yang dipegang | 1,2 sampai 2 |

## 3. Nama, pivot, dan isi berkas

Satu aset = satu `.blend` = satu `.fbx`, namanya sama.

| Jenis | Pola nama | Contoh |
|---|---|---|
| Mesin | ID persis dari [Kontrak Inti §6](../00-Dasar/Kontrak-Inti.md#6-mesin-id-tetap) | `PotionMachine` |
| Barang | `Item_` | `Item_PotionBlue` |
| Alat di tangan | `Tool_` | `Tool_Stethoscope` |
| Hiasan | `Prop_` | `Prop_PlantBig` |
| Pasien | `Patient_` | `Patient_Body` |
| Topi, baju | `Wear_` | `Wear_CapStripe` |
| Bangunan level | `Map_` | `Map_L01` |
| Bangunan Lobby | `Lobby_` | `Lobby_Pad` |

Isi `.blend`:

- Koleksi **`Export`**: semua yang diekspor, mesh saja. Objek utama bernama sama dengan berkas. Bagian lain memakai `Nama_Bagian`, misalnya `ExitDoor_LeafL`.
- Koleksi **`Guide`**: penanda pivot, panah depan, kotak avatar. Tidak ikut diekspor.

| Jenis | Pivot (titik 0,0,0) |
|---|---|
| Mesin, hiasan, pasien | Tengah alas badan, di lantai. Keset tidak dihitung |
| Barang, alat, topi | Titik yang dipegang atau menempel |
| Bagian bergerak | Di engsel atau sumbu putarnya |
| Bangunan | Tengah lantai ruangan |

Objek utama selalu di 0,0,0. Kalau perlu digeser, geser mesh di Edit Mode, bukan objeknya. Bagian bergerak boleh punya posisi, tapi rotasinya nol dan skalanya satu. Tidak ada parent.

## 4. Warna

**Satu material `VertexPaint`, warna ditulis di color attribute `Col`** (Face Corner, Byte Color). Tanpa tekstur dan tanpa UV.

Alasannya: satu mesin cukup satu mesh, palet bisa diganti lewat skrip, dan tidak ada gambar yang harus diunggah.

- Pakai hex dari [Art Bible §3](Art-Bible.md#3-palet).
- Roblox **mengalikan** vertex color dengan `MeshPart.Color`. Jadi `MeshPart.Color` harus **putih** supaya warna tampil apa adanya.
- Bagian yang warnanya diatur kode dibuat sebagai mesh terpisah dengan vertex color **putih**, lalu diwarnai lewat `MeshPart.Color`. Contoh: `PotionMachine_Liquid`.
- Melihat warna di Blender: Solid View > Viewport Shading > Color > **Attribute**. Tanpa itu semuanya tampak putih.

## 5. Anggaran segitiga

Batas Roblox: **20.000 segitiga per mesh** ([Specifications](https://create.roblox.com/docs/art/modeling/specifications)). Anggaran kita jauh lebih kecil karena patokannya HP. Nilai awal, dipaksa oleh `export_asset.py`:

| Jenis | Per berkas | Tinggi maksimum (stud) |
|---|---|---|
| Mesin | 3.000 | 8 |
| `Item_` | 500 | 4 |
| `Tool_` | 2.000 | 4 |
| `Prop_` | 1.000 | 8 |
| `Patient_` | 4.000 | 8 |
| `Wear_` | 800 | 4 |
| `Map_` | 40.000, dibagi beberapa mesh | 40 |
| `Lobby_` | 15.000 | 40 |

Berkas yang butuh angka lain, misalnya `Lobby_Ambulance` 7.000 atau `Wear_DoctorSuit` 2.600, tercatat di `BUDGET_FOR` pada skrip yang sama.

Greybox sekarang memakai 996 sampai 2.400. Target seluruh layar ada di [Performa](../03-Teknis/Performa.md).

Cara menghemat: silinder 16 sampai 24 sisi, sudut tumpul 1 sampai 2 segmen, jangan memodel sisi belakang dan bawah.

Kalau memakai tekstur, misalnya wajah pasien: paling besar 1024 × 1024 untuk peta UV, normal map format OpenGL ([Texture specifications](https://create.roblox.com/docs/art/modeling/texture-specifications)).

## 6. Langkah wajib pertama: kubus kalibrasi

Dikerjakan sekali sebelum mesin pertama diimpor. Ulangi kalau versi Blender atau setelan ekspor berubah.

`assets/models/Prop_Calibration.fbx` adalah kubus tepat 4 × 4 × 4 stud dengan sisi berwarna.

1. Buka experience uji milikmu di Studio.
2. **File > Import 3D**, pilih `Prop_Calibration.fbx`. Setelan ikut §7.
3. Pilih `MeshPart` hasilnya dan cocokkan:

| Periksa | Harus | Kalau tidak |
|---|---|---|
| `Size` | 4, 4, 4 | Coba **Scale Unit** lain di jendela impor. Tulis pilihan yang benar di tabel §7 |
| `Orientation` | 0, 0, 0 | Catat putarannya. Perbaiki di setelan ekspor, jangan per mesin |
| Sisi atas | hijau | Periksa World Up |
| Sisi kuning (depan) | menghadap −Z | Periksa World Forward |
| Sisi biru | menghadap −X | Hasil tercermin. Berhenti dan perbaiki setelan ekspor |
| Warna | sama dengan palet | Setel `Color` ke putih, lalu bandingkan dengan Part berwarna `#FFD23F` |

4. Tulis hasil dan tanggalnya di sini.

**Hasil 1 Januari 2027** (Blender 5.3, setelan §7): `Size` 4, 4, 4 dan `Orientation` 0, 0, 0. Warna dan ukuran 57 mesh Lobby cocok.

**Model berputar setengah lingkaran saat diimpor.** Depan model (−Y di Blender) menjadi −Z di Roblox, sama dengan arah hadap karakter. `read-import.mjs` sudah membalik X dan Z pada `offset`, dan memeriksa arah impor dari letak mesh di dalam satu aset.

## 7. Impor ke Studio

Mengimpor dan mengunggah dilakukan orang, bukan Claude. Arti tiap setelan ada di [3D Importer](https://create.roblox.com/docs/studio/importer).

1. Buka experience uji dengan akun yang boleh mengunggah untuk Group.
2. **File > Import 3D**, pilih berkas dari `assets/models/`.
3. Cocokkan setelan:

| Setelan | Nilai | Bawaan |
|---|---|---|
| **Creator** | **Group kita** | Periksa setiap kali |
| Upload to Roblox | nyala | nyala |
| Import Only As Model | mati, supaya tiap mesh jadi aset sendiri | nyala |
| Scale Unit | Studs | Studs |
| World Forward / World Up | Front / Top | sama |
| Merge Meshes | mati | mati |
| Ignore Vertex Colors | mati | mati |
| Make Double Sided | mati | mati |
| Use Imported Pivot | nyala | nyala |

4. Tekan Import. Aset baru bisa butuh beberapa saat sebelum dapat dimuat.
5. Salin `MeshId` tiap `MeshPart` ke `Assets.luau` (§9).
6. Hapus model hasil impor dari Workspace.

**Creator salah = kerja ulang.** Aset milik akun pribadi bisa gagal dimuat di game milik Group.

**Aset baru hanya boleh dipakai game yang diberi izin.** Menurut halaman 3D Importer, impor dari place yang sudah disimpan atau diterbitkan, dengan **Add to Workspace** nyala, sekaligus memberi izin ke game itu.

### Banyak model sekali impor

Sudah dipakai untuk 21 model Lobby, 1 Januari 2027, memakai akun pribadi Dhanes untuk tes. Impor ulang setelah Group ada.

1. Gabungkan. Semua mesh tetap terpisah:

```powershell
& $blender --background --factory-startup --python-exit-code 1 --python tools/blender/pack_import.py -- Lobby_Pack Lobby_WardBed Lobby_Bassinet
```

2. Impor `build/impor/Lobby_Pack.fbx` dengan setelan di atas.
3. Di Explorer, klik kanan model hasilnya > **Save to File**, simpan sebagai `build/impor/hasil.rbxm`.
4. Jalankan `node tools/read-import.mjs build/impor/hasil.rbxm`. Skrip mencocokkan nama, ukuran, dan arah, lalu menulis baris `Assets.luau` ke `build/impor/assets-lines.luau`. Tidak perlu menyalin ID satu per satu.

Tanpa menyimpan berkas: jalankan isi `tools/read-import.luau` di Studio, simpan hasil cetaknya sebagai `build/impor/hasil.txt`, lalu berikan berkas itu ke `read-import.mjs`.

Kenapa FBX, bukan GLB: halaman resmi [Export requirements](https://create.roblox.com/docs/art/modeling/export-requirements) memberi langkah lengkap FBX dari Blender. `export_asset.py` mengikutinya: FBX Unit Scale, Path Mode Copy + Embed Textures, tanpa Leaf Bones, tanpa Bake Animation.

## 8. Pratinjau

`--preview FOLDER` pada `make_greybox.py` membuat tiga jenis gambar:

| Gambar | Isi |
|---|---|
| `<Nama>_top.png` | Lurus dari atas |
| `<Nama>_game.png` | Sudut kamera game, dengan orang-orangan seukuran avatar |
| `lineup_phone.png` | Semua aset berjajar di layar 844 × 390, setinggi 30 stud |

Pratinjau membaca `.blend` yang tersimpan, jadi hasil kerja tangan ikut terlihat. Simpan gambarnya di luar repo. Warna di Studio bisa sedikit beda karena cahayanya beda.

Aset yang belum dikenal skrip ditambahkan dulu ke daftar `ASSETS` di `make_greybox.py`.

## 9. Memakai mesh di game

### Jebakan Rojo

`MeshPart.MeshId` tidak bisa diisi lewat **`rojo serve`** karena plugin tidak punya izin. Ini terbukti di repo lama: `.rbxm` berisi `MeshPart` sampai di Studio tanpa bentuk. **`rojo build`** aman: diuji dengan Rojo 7.7.1, ID mesh tetap ada di berkas place.

Jadi mesh dimuat **dari kode saat server menyala**, bukan dititipkan di `.rbxm`. Isi map selengkapnya ada di [Arsitektur](../03-Teknis/Arsitektur.md).

1. `assets/maps/L01.rbxm` berisi Part biasa: dinding, lantai, tabrakan, dan satu Part jangkar untuk tiap mesin yang **namanya** ID mesin + nomor, misalnya `Bed1`, `Bed2` (sama dengan tabel jangkar di dokumen level). Pivot Part itu di lantai.
2. `Assets.luau` menyimpan ID, ukuran, dan geseran tiap mesh.
3. Server membuat `MeshPart` sekali per nama, lalu menyalinnya ke setiap tempat.
4. Mesh gagal dimuat = Part tempatnya tetap terlihat. Game tidak rusak.

### Mengisi Assets.luau

`export_asset.py` mencetak baris yang tinggal ditempel:

```lua
ExitDoor = { id = "", size = Vector3.new(9, 6.16, 4.65), offset = Vector3.new(0, 3.08, 1.475) },
ExitDoor_LeafL = { id = "", size = Vector3.new(3.3, 4.7, 0.7), offset = Vector3.new(-1.72, 2.5, 0) },
```

- `id`: `rbxassetid://…` dari langkah impor.
- `size`: ukuran benar dalam stud. Dipasang ke `MeshPart.Size`, jadi mesh tetap pas walau importir mengubah skalanya.
- `offset`: jarak dari pivot ke tengah mesh, setelah X dan Z dibalik (§6). Baris dari `export_asset.py` belum dibalik, jadi pakai baris dari `read-import.mjs`.
  `MeshPart` berpusat di tengah kotaknya sendiri.

Pemuatnya sudah ada: `src/sharedClient/Meshes.luau`. Server memanggil `Meshes.load()` lalu `Meshes.dress(map)` satu kali. Map memberi tahu apa yang diganti lewat atribut di Part:

| Atribut | Arti |
|---|---|
| `Mesh` | Part tak terlihat ini diganti mesh dengan nama tersebut. Ukuran, letak, dan warna ikut Part ini |
| `For` | Kelompoknya, misalnya `Dolls` |
| `Old` | Bentuk lama yang hilang kalau kelompok itu lengkap. Yang padat tetap ada, tak terlihat |
| `Keep` | Bentuk lama ini tetap ada, tak terlihat, karena dipakai skrip |
| `Show` | Bagian yang baru terlihat kalau kelompok itu lengkap |

Satu kelompok hanya berganti kalau semua mesh-nya berhasil dimuat. Kalau ID kosong atau gagal dimuat, bentuk lama tetap tampil. Baju dan topi memakai aturan yang sama di `Outfits.luau`.

Sudah dicoba di Studio dengan 21 model Lobby. `RenderFidelity` Performance tidak mengurangi jumlah segitiga. Yang mahal justru Part bulat: bola 432 segitiga, tabung 84, balok 12.

Tabrakan memakai Part kotak di map. Mesh hanya tampilan. `src/shared/` milik bersama, jadi perubahan `Assets.luau` masuk lewat PR kecil tersendiri.

### Menyimpan .rbxm

1. Susun map di Studio dari Part. Grup jadi satu `Model` bernama ID level.
2. Klik kanan > **Save to File**, pilih format `.rbxm`, simpan ke `assets/maps/L01.rbxm`.
3. Jangan menyimpan skrip di dalamnya. Logika hanya ada di `src/`.
4. Jalankan `rojo build hospital.project.json -o build/hospital.rbxl` dan buka hasilnya sekali untuk memastikan map ikut.

## 10. Siapa boleh membuka apa

1. Pemilik aset ada di [Daftar Aset](Daftar-Aset.md).
2. Sebelum membuka `.blend` atau `.rbxm`, tulis namanya di "Berkas yang sedang saya buka" di dokumen tugasmu ([Cara Kerja Berdua](../06-Kerja/Cara-Kerja-Berdua.md)).
3. Aset yang dipakai banyak level (`Bed`, semua `Item_`) tetap satu pemilik. Butuh perubahan? Tulis permintaan.
4. `.blend` dan `.fbx` dikomit bersama. FBX tanpa `.blend` ditolak saat peninjauan.
5. Satu `.blend` di bawah 2 MB. Greybox sekarang sekitar 0,1 MB.
6. Aset final hasil tangan: hapus fungsinya dari `ASSETS` di `make_greybox.py`, supaya `--force` tidak bisa menimpanya.

## 11. Bekerja dengan Claude

Pakai `/buat-aset NamaAset`. Yang membuat hasilnya bagus:

1. Sebut bentuk besarnya. "Kuali bundar besar dan empat tombol" lebih berguna daripada "mesin ramuan yang keren".
2. Minta Claude menulis fungsi baru di `make_greybox.py` dengan pembantu yang ada: `box`, `cyl`, `ball`, `icon`, `arrow`, `bottle`, `mat`.
3. Minta render, dan minta dia **membuka gambarnya** sebelum bilang selesai.
4. Beri komentar pendek per putaran: "tombolnya terlalu kecil di lineup_phone".
5. Setelah siluetnya disetujui, haluskan di Blender dengan tangan kalau perlu.

Cocok untuk skrip: mesin, barang, hiasan, dinding. Lebih baik dengan tangan: kepala dan wajah pasien, baju.

MCP Blender adalah pilihan tambahan dan **belum dipasang**. Ia menjalankan kode Python buatan AI langsung di Blender yang sedang terbuka, jadi simpan pekerjaan dulu. Tautannya ada di [Setup Komputer](../06-Kerja/Setup-Komputer.md).

## 12. Pelajaran dari ngeBEDAHkuy

| Yang terjadi | Aturan sekarang |
|---|---|
| Ruangan 60 stud diimpor jadi 2048 stud. Angka di FBX kelewat besar, lalu Studio mengecilkannya sampai batas sisi terpanjang | Skala disimpan sebagai satuan FBX, angkanya sama dengan stud. Skrip membaca ulang FBX dan menolak ukuran yang beda |
| Faktor koreksi `60 / 2048` ditulis tetap di kode | `size` di `Assets.luau` dicatat per mesh |
| Vertex color dikalikan `MeshPart.Color` | `Color` harus putih, kecuali mesh yang memang diwarnai kode |
| Satu mesh per warna, 143 mesh untuk satu ruangan | Satu mesh per mesin, warna di vertex |
| `.rbxm` berisi mesh datang tanpa bentuk lewat `rojo serve` | Mesh dimuat dari kode |
| Brankar ikut tergabung di mesh ruangan dan harus dibuang lewat kode | Benda yang bisa bergerak atau berubah tidak digabung ke `Map_` |
| Bayangan dipanggang ke vertex, segitiga ruangan naik dari ±60 ribu ke ±216 ribu | Tidak memanggang bayangan |
| Tabrakan mesh terlalu kasar | Tabrakan dari Part kotak |
| Mesh terunggah ke akun pribadi | Creator = Group |
| Modul `Assets` lama tersimpan di Studio setelah ID diganti | Mulai sesi Play baru setelah mengubah `Assets.luau` |

## 13. Kalau ditolak export_asset.py

| Pesan | Perbaikan |
|---|---|
| skala atau rotasi belum di-apply | Object Mode > `Ctrl+A` > Scale atau Rotation |
| objek utama harus di titik 0,0,0 | `Alt+G`, lalu geser mesh di Edit Mode |
| punya parent | `Alt+P` > Clear and Keep Transformation |
| normal terbalik | Edit Mode > `A` > `Shift+N` |
| harus memakai tepat satu material | Hapus slot lain, pilih `VertexPaint` |
| belum punya color attribute 'Col' | Object Data > Color Attributes > `+`, nama `Col`, Face Corner, Byte Color |
| memakai merah | Ganti warnanya. Kalau memang tanda bahaya: Object Properties > Custom Properties > `allow_red` = 1 |
| total segitiga melewati anggaran | Kurangi sisi silinder dan segmen Bevel |
| titik terendah harus 0 | Naikkan atau turunkan mesh sampai menyentuh lantai. Hiasan gantung boleh di atas 0 |

Angka anggaran diubah di `BUDGET` pada `export_asset.py`, sekaligus di tabel §5.

## 14. Set ruangan

Satu tema = satu set potongan yang disusun ulang di tiap level. Klinik ada di `tools/blender/clinic/`: `room.py` membuat bangunan, `decor.py` membuat hiasan.

- **Dinding:** titik nol di tengah bawah sisi yang menghadap ruangan. Badannya di luar lantai 64 × 40, jadi petak denah tidak berkurang. Lebar 8 dan 4 stud, sama dengan 4 dan 2 petak.
- **Hiasan dinding:** titik nolnya juga di garis lantai dinding. Taruh di titik yang sama dengan dinding, tingginya sudah benar. Khusus dinding belakang, kecuali tanaman, kotak bunga, dan kursi.
- **Meja penghalang:** potongan lurus 4 stud boleh ditarik sedikit supaya pas, sekitar 3,3 sampai 4,4. Ujungnya 1 stud, sikunya 4 × 4. Ujung yang menempel dinding tidak perlu penutup.
- **Pintu datang** selebar 4, pas untuk baris 17 sampai 18 di L01 sampai L04. Di L05 pintunya 3 petak (baris 15 sampai 17), jadi butuh potongan sendiri.

Melihat satu ruangan utuh dengan kamera game:

```powershell
& $blender --background --factory-startup --python-exit-code 1 --python tools/blender/clinic/room_shot.py -- L01 game L02 phone
```

Gambarnya masuk `build/blender/klinik/`. Susunan L01 dan L02 di situ contoh mengikuti dokumen level, bukan map yang dipakai game.
