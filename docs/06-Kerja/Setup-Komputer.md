# Setup Komputer

Untuk Windows 11. Ikuti dari atas, tiap langkah punya cara mengeceknya. Perintah dijalankan di PowerShell.

## Sudah ada di mana

| Alat | Komputer Dhanes | Komputer Alek |
|---|---|---|
| Git, Node.js, VS Code | sudah | cek dulu |
| Rokit + Rojo 7.7.1 | sudah | belum dicek |
| Roblox Studio | sudah | belum dicek |
| Plugin Rojo di Studio | sudah, tersambung 31 Des 2026 | belum dicek |
| Blender 5.3.1 | sudah | belum dicek |
| Obsidian 1.16 | sudah | belum dicek |

## 1. Ambil proyeknya

Dhanes sudah punya foldernya di `C:\Dhanes\ngeDOKTERkuy`. Alek mengambilnya dari GitHub:

```powershell
git clone https://github.com/dhanesmd3/ngeDOKTERkuy.git
```

Supaya bisa push, Alek harus diundang dulu: GitHub → Settings → Collaborators. Lalu pastikan identitas git benar, karena Claude memakainya untuk tahu siapa kamu:

```powershell
git config user.name
```

Namanya harus mengandung "Dhanes" untuk Dhanes, dan "Alek" atau `angseleong` untuk Alek. Kalau beda, atur khusus di repo ini dengan `git config user.name "Alek"`.

## 2. Rokit dan Rojo

Rokit memasang versi alat yang sama untuk kalian berdua. Kalau `rokit --version` belum dikenali, unduh `rokit-*-windows-x86_64.zip` dari [halaman rilis Rokit](https://github.com/rojo-rbx/rokit/releases), ekstrak, jalankan `rokit.exe self-install`, lalu buka terminal baru.

```powershell
rokit install
```

```powershell
rojo --version
```

Harus muncul `Rojo 7.7.1`.

## 3. Plugin Rojo di Studio

Tutup Studio dulu, lalu:

```powershell
rojo plugin install
```

Buka Studio. Tab **Plugins** harus punya tombol **Rojo**.

## 4. Coba build dan tes pertama

```powershell
rojo build hospital.project.json -o build/hospital.rbxl
```

```powershell
rojo build lobby.project.json -o build/lobby.rbxl
```

Kalau folder `build` belum ada, buat dulu dengan `mkdir build`. Buka `build/hospital.rbxl` di Studio, tekan **Play**, lalu lihat Output (View → Output). Harus muncul `[Tests] … checks passed` dan `[Hospital] server ready`. Terakhir lolos di komputer Dhanes pada 31 Des 2026: 147 pemeriksaan, di Hospital dan Lobby. Kalau ada galat, tempel ke Claude.

## 5. Sinkron langsung saat mengerjakan

```powershell
rojo serve hospital.project.json
```

Di Studio: Plugins → Rojo → Connect. Untuk Lobby, jalankan `rojo serve lobby.project.json --port 34873` dan ganti nomor port di plugin.

Sebelum menekan **Connect**, cocokkan nama proyek di plugin dengan place yang terbuka. Plugin tetap menawarkan proyek Hospital saat yang terbuka place Lobby.

**Penting:** tiap orang memakai place uji **miliknya sendiri**. Jangan menyambungkan dua Rojo ke satu place Team Create yang sama, karena keduanya akan saling menimpa.

## 6. Claude dan Roblox Studio

Studio sekarang punya server MCP bawaan, jadi tidak perlu memasang apa pun.

1. Studio: buka **Assistant** → menu titik tiga → **Manage MCP Servers** → nyalakan **Enable Studio as MCP server**.
2. Buka Claude Code di folder ini. Dia menemukan `.mcp.json` dan meminta izin sekali. Setujui `Roblox_Studio`.
3. Tes: minta Claude "sebutkan Studio yang sedang terbuka".

Claude bisa membaca dan mengubah place apa pun yang terbuka di Studio. Tutup place lain yang tidak ada hubungannya.

Sumber: [dokumentasi Studio MCP](https://create.roblox.com/docs/studio/mcp).

## 7. Blender

Blender tidak perlu masuk PATH. Skrip dipanggil dengan alamat lengkap:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --version
```

Jalur utama kita adalah **skrip Python di `tools/blender/`** yang ditulis Claude dan dijalankan tanpa membuka jendela Blender. Hasilnya bisa diulang dan ditinjau. Lihat [Pipeline Blender](../04-Seni/Pipeline-Blender.md).

**Pilihan tambahan:** MCP Blender supaya Claude bisa mengubah adegan yang sedang kamu buka. Belum dipasang. Ada versi [resmi dari Blender](https://www.blender.org/lab/mcp-server/) dan versi [komunitas](https://github.com/ahujasid/mcp-for-blender). Keduanya menjalankan kode Python buatan AI di komputermu, jadi pakai salinan file `.blend` dan pasang salah satu saja.

## 8. Obsidian

1. Obsidian → **Open folder as vault** → pilih folder `docs`, bukan akar repo.
2. Buka [Home](../Home.md). Pengaturan tautan, templat, dan warna grafik sudah ikut di repo.
3. Tekan `Ctrl+O` untuk lompat ke dokumen, `Ctrl+G` untuk melihat grafik.

Jangan memasang plugin yang meng-commit otomatis. Vault ini satu repo dengan kode, jadi kode setengah jadi ikut terkirim.

## 9. Roblox

- [ ] Group Roblox milik berdua sudah dibuat (biayanya 100 Robux)
- [ ] Pemilik Group sudah verifikasi umur dan menyalakan verifikasi dua langkah
- [ ] Experience utama dibuat atas nama Group dengan dua place: Lobby dan Hospital
- [ ] Experience uji milik masing-masing dibuat, dengan **Allow HTTP** mati dan **Studio Access to API Services** nyala
- [ ] ID place dicatat di `Assets.places` (`src/shared/Assets.luau`), lihat [Arsitektur](../03-Teknis/Arsitektur.md)

## Alat tambahan yang disarankan, belum dipasang

Semuanya lewat Rokit. Putuskan berdua di D-01/A-01, tercatat di [ADR](../07-Keputusan/README.md).

| Alat | Guna | Perintah |
|---|---|---|
| StyLua | Merapikan kode otomatis | `rokit add JohnnyMorganz/StyLua` |
| Selene | Menangkap kesalahan umum | `rokit add Kampfkarren/selene` |
| Lune | Menjalankan tes logika tanpa Studio | `rokit add lune-org/lune` |
| Wally | Memasang paket seperti ProfileStore | `rokit add UpliftGames/wally` |
| asphalt | Mengunggah gambar dan suara massal | `rokit add jackTabsCode/asphalt` |

## Kalau bermasalah

| Gejala | Sebab yang sering | Perbaikan |
|---|---|---|
| `rokit` tidak dikenali | Terminal dibuka sebelum pemasangan | Tutup semua terminal, buka lagi |
| Rojo tidak bisa tersambung | Versi plugin dan CLI berbeda | `rojo plugin install`, buka ulang Studio |
| Jendela "Confirm sync" Rojo tidak bisa diklik | Pernah terjadi setelah Play ditekan saat jendela itu masih terbuka | Tutup dan buka ulang Studio, tekan **Accept** dulu, baru Play |
| Script balik ke versi lama | Diubah di Studio, bukan di disk | Ubah di VS Code atau lewat Claude |
| Teleport gagal di Studio | Mode Play biasa. Menurut dokumen Roblox bisa dicoba di mode Test/Team Test, belum kami buktikan | Uji di experience uji yang dipublikasikan, lihat [Testing](../03-Teknis/Testing.md) |
| Data tidak tersimpan di Studio | Akses API mati | Game Settings → Security → nyalakan akses API |
