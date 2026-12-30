# Kerja Dengan Claude

Claude cepat menulis, tapi tidak bisa merasakan apakah game-nya seru. Bagi kerjanya seperti ini: **kalian memutuskan dan mencoba, Claude membuat dan memeriksa.**

## Perintah siap pakai

Ketik di Claude Code saat berada di folder ini.

| Perintah | Kapan |
|---|---|
| `/mulai-tugas A-05` | Memulai tugas: baca dokumen, buat cabang, rencana |
| `/buat-level L04` | Membangun satu level dari dokumennya |
| `/buat-mesin XRay` | Membuat satu mesin dan task-nya |
| `/buat-aset PotionMachine` | Membuat model lewat Blender |
| `/cek-wilayah` | Memastikan tidak menyentuh wilayah teman |
| `/tutup-tugas A-05` | Build, cek, perbarui dokumen, siapkan PR |

Dua agen pembantu: minta "pakai **peninjau-luau**" sebelum PR, dan "pakai **penguji-level** untuk L04" saat level hampir jadi.

## Kebiasaan yang menghemat waktu

1. **Satu sesi, satu tugas.** Mulai sesi baru untuk tugas baru. Konteks lama bikin Claude salah sambung.
2. **Minta rencana dulu** untuk tugas yang menyentuh lebih dari 3 file. Baca, koreksi, baru suruh kerjakan.
3. **Sebut hasil, bukan cara.** "Lemparan terasa berat, mau yang lebih melayang dan gampang ditangkap" lebih berguna daripada "ubah gravitasi".
4. **Beri bukti saat ada bug.** Tempel isi Output Studio atau tangkapan layar. Kalau MCP Studio menyala, minta Claude membacanya sendiri.
5. **Greybox dulu, cantik belakangan.** Kotak polos yang seru lebih berharga daripada model bagus yang membosankan.
6. **Commit sebelum percobaan berani.** Kalau hasilnya jelek, tinggal kembali.

## Contoh permintaan yang bagus

> /mulai-tugas A-03. Fokus ke rasa lempar di HP. Aku mau 8 dari 10 lemparan ke teman tertangkap walau bidikannya meleset sedikit. Bikin angkanya di Tuning supaya bisa kusetel.

> Di L02 pasien kabur terlalu cepat. Baca dokumen levelnya, jelaskan 3 kemungkinan penyebab, dan usulkan perubahan angka terkecil. Jangan ubah dulu.

## Kalau dua Claude jalan bersamaan

- Claude Dhanes dan Claude Alek **tidak saling tahu**. Penghubungnya cuma git dan dokumen tugas. Dorong perubahan sering-sering.
- Masing-masing hanya mengubah dokumen tugas pemiliknya.
- Mau menjalankan dua sesi di komputer yang sama? Pakai git worktree supaya foldernya terpisah.

## Yang tetap dikerjakan manusia

- Main gamenya dan menilai seru atau tidak
- Mengimpor mesh, mengunggah aset, mempublikasikan place
- Mengisi kuesioner konten, verifikasi identitas, dan urusan uang
- Menyetujui perubahan Kontrak Inti

## Tanda Claude perlu dihentikan

- Mengubah file yang tidak kamu sebut
- Bilang "selesai" tanpa menyebut cara mencobanya
- Memperbaiki bug yang sama untuk ketiga kalinya. Suruh berhenti, jelaskan penyebabnya dulu.
- Menambah sistem besar "untuk nanti"
