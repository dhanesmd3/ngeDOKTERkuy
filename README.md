# ngeDOKTERkuy! [Co-op Hospital Chaos]

Game co-op Roblox untuk 1 sampai 4 pemain. Periksa pasien ngeyel, racik ramuan, operasi bareng, dan lempar apa pun yang bisa dilempar. 15 level, tiap level mengajarkan satu mesin baru.

**Status:** dokumen dan kerangka proyek siap. Fitur game belum dibuat. Tugas pertama: D-01 dan A-01.

## Mulai

1. Siapkan komputer: [docs/06-Kerja/Setup-Komputer.md](docs/06-Kerja/Setup-Komputer.md)
2. Buka folder `docs` sebagai vault Obsidian, mulai dari [Home](docs/Home.md)
3. Ambil tugas: [Dhanes](docs/06-Kerja/Tugas-Dhanes.md) · [Alek](docs/06-Kerja/Tugas-Alek.md)

## Build

```powershell
rojo build lobby.project.json -o build/lobby.rbxl
```

```powershell
rojo build hospital.project.json -o build/hospital.rbxl
```

## Isi folder

| Folder | Isi |
|---|---|
| `src/shared` | Tipe data, angka, dan daftar remote yang dipakai dua place |
| `src/lobby` | Place Lobby (Dhanes) |
| `src/hospital` | Place Hospital: semua level (Alek, dan pemegang tiap level) |
| `src/sharedServer`, `src/sharedClient` | Data pemain, pembelian, kit UI (Dhanes) |
| `assets` | Blender, map, model, UI, suara |
| `docs` | Semua dokumen, sekaligus vault Obsidian |
| `tools` | Skrip bantu |
| `.claude` | Perintah dan agen untuk Claude Code |

Aturan untuk Claude ada di [AGENTS.md](AGENTS.md).
