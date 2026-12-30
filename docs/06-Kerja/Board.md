# Board

Halaman ini hanya peta. Status tugas ada di dokumen masing-masing, jadi tidak ada satu file yang diubah berdua.

- [Tugas Dhanes](Tugas-Dhanes.md)
- [Tugas Alek](Tugas-Alek.md)
- [Roadmap dan gerbang tiap tahap](Roadmap.md)

## Cara membaca status

| Tanda | Arti |
|---|---|
| `[ ]` | Belum |
| `[~]` | Sedang dikerjakan (maksimal 1 tugas kode + 1 tugas aset per orang) |
| `[x]` | Selesai, sudah dicoba teman, dan masuk `main` |

Kolom **Tunggu** berisi kode tugas yang harus `[x]` dulu. Kalau tertulis "tidak ada", tugas itu bisa dimulai kapan saja.

## Siapa mengerjakan apa

```mermaid
flowchart TB
  F["D-01 + A-01<br>Setujui fondasi berdua"]
  F --> D1["Dhanes: kit UI, data pemain, Lobby"]
  F --> A1["Alek: pegang, lempar, kamera, ronde"]
  D1 --> D2["Dhanes: pesta, papan level, teleport"]
  A1 --> A2["Alek: mesin inti, L01, L02, L03, Intern"]
  D2 --> G1{{"Gerbang M1<br>main bareng dari Lobby sampai bintang"}}
  A2 --> G1
  G1 --> D3["Dhanes: L04, L05"]
  G1 --> A3["Alek: L06, L07"]
  D3 --> D5["Dhanes: L08, L09"]
  A3 --> A5["Alek: L10, performa HP"]
  D5 --> G3{{"Gerbang M3<br>uji ke orang luar"}}
  A5 --> G3
  G3 --> D4["Dhanes: toko, skill, langganan, L13, L15"]
  G3 --> A4["Alek: L11, L12, L14"]
```

## Titik temu

Cuma ini saat kalian saling menunggu. Di luar itu jalan sendiri-sendiri.

| Titik | Dhanes menyerahkan | Alek menyerahkan |
|---|---|---|
| Awal M0 | Persetujuan `src/shared/` | Persetujuan `src/shared/` |
| Tengah M0 | D-02 kit UI, dipakai HUD | tidak ada |
| M1 | D-07 `TeleportData` dari Lobby | A-08 ronde membaca `TeleportData` |
| M1 | D-03 `PlayerData` | A-10 layar hasil menyimpan bintang lewat `PlayerData` |
| Awal M2 | tidak ada | A-04 pola mesin, A-09 tutorial, dipakai Dhanes untuk L04 |
| Tengah M2 | D-11 `CastStation`, dipakai di L06 dan L07 | tidak ada |
| Awal M3 | tidak ada | A-14 mesin operasi, dipakai Dhanes untuk L08 dan L09 |
| M4 | D-20 skill aktif di data pemain | A-19 menerapkan efek skill di ronde |

Selama barang dari teman belum jadi, pakai pengganti: Alek memakai atribut `DevLevelId` di Studio tanpa Lobby, Dhanes memakai place Hospital kosong sebagai tujuan teleport.
