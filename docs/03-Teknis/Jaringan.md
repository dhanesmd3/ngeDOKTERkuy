# Jaringan

Daftar remote yang berlaku ada di `src/shared/Net.luau`. Halaman ini menjelaskan alasannya. Ubah dua-duanya dalam satu PR. Semua angka laju nilai awal.

## 1. Aturan

1. Client mengirim **niat** ("aku menekan Aksi, menghadap ke sini"), bukan hasil ("pasien ini sembuh").
2. Satu remote membawa tepat satu tabel. Bentuknya ditulis di `fields`.
3. Handler server dipasang lewat `Net.onServer(nama, handler)`. Bentuk data, NaN, teks panjang, dan batas laju sudah diperiksa di sana. Handler tetap wajib memeriksa **hak, jarak, dan keadaan**.
4. Permintaan yang tidak sah dibuang diam-diam. Alasan hanya dikirim kalau pemain jujur bisa mengalaminya, mis. mesin sedang dipakai.
5. Tidak ada `RemoteFunction`. Client yang macet tidak boleh menahan server.
6. Keadaan yang berlangsung lama dikirim lewat **atribut Instance**, bukan remote. Roblox menyalinnya sendiri, juga untuk pemain yang datang belakangan.

## 2. Keadaan lewat atribut

| Tempat | Atribut |
|---|---|
| `ReplicatedStorage.RoundState` | `Phase`, `LevelId`, `StartsAt`, `EndsAt`, `RoundCoins`, `Streak`, `Stars`, `Powered`, `CleanKits` |
| Model pasien | `PatientId`, `Place`, `Step`, `StepsLeft`, `Trait`, `BusyWith`, `ArrestActive`. `Illness` dan `Potion` **baru diisi setelah `Checkup`** |
| Model barang | `ItemId`, `Kind`, `Color` |
| Model mesin | `MachineKey`, `MachineId`, `InUseBy`, `HelpedBy` |
| Model pad di Lobby | `State`, `LevelId`, `LeaderId`, `Count`, `EndsAt` |
| `Player` di Lobby | `Departing` (ID level), `DepartingAt`, `ReturnedFrom` (ID level), `PartyAgainUntil` |
| `Player` di Lobby, pojok lempar dan baju | `Suit`, `Hat`, `Holding` (nama boneka), `ThrowStyle`, `SwingAt`, `CaughtAt` |
| Boneka di `Lobby.Practice.Dolls` | `Free`, `FlightFrom`, `FlightVelocity`, `FlightSpin`, `FlightRest`, `FlightFor`, `FlightAt` |
| `Lobby.Practice` | `Catches`, `Moment` (`Catch`, `Bonk`, `Bed`, `Drop`), `MomentPosition`, `MomentAt` |
| Karakter dokter | `DoctorId`, `BoostUntil`, `KnockedUntil`, `CalledUntil` |

**Bilah yang berkurang** (Sabar, Tidur, waktu henti jantung) memakai tiga atribut: nilai, waktu nilai itu dicatat, dan kecepatan berkurang. Contoh `Patience`, `PatienceAt`, `PatienceRate`. Client menghitung sendiri:

```luau
local left = patience - rate * (workspace:GetServerTimeNow() - at)
```

Server menulis ulang hanya saat kecepatannya berubah atau nilainya melompat. Sembilan pasien tidak menghasilkan sembilan kiriman per detik.

## 3. Remote

Laju ditulis `isi ulang per detik / isi maksimum`.

### Dua place

| Remote | Arah | Payload | Pemeriksaan server | Laju |
|---|---|---|---|---|
| `ClientReady` | C→S | kosong | Hanya yang pertama dihitung | 0,2 / 2 |
| `Emote` | C→S | `emoteId` | Dimiliki, tidak sedang ronde | 0,5 / 2 |
| `SetSetting` | C→S | `key`, `value` | Kunci ada di daftar, jenis dan rentang nilainya benar | 2 / 10 |
| `ProfileChanged` | S→C | `data` | Hanya bagian yang boleh dilihat. `purchaseHistory` tidak pernah dikirim | |
| `Notice` | S→C | `key`, `tone`, `args?` | `key` = kunci lokalisasi, bukan kalimat | |

### Lobby

| Remote | Arah | Payload | Pemeriksaan server | Laju |
|---|---|---|---|---|
| `SelectLevel` | C→S | `levelId` | Pengirim pemimpin, `LevelCatalog.canPlay` dari data tersimpan, pad `Choosing` | 3 / 5 |
| `SetIntern` | C→S | `enabled` | Pemimpin, pesta 1 orang | 1 / 3 |
| `SetFriendsOnly` | C→S | `enabled` | Pemimpin | 1 / 3 |
| `SetReady` | C→S | `ready` | Anggota pad | 1 / 3 |
| `StartParty` | C→S | kosong | Pemimpin, level terbuka, data semua anggota termuat | 0,5 / 2 |
| `CancelStart` | C→S | kosong | Pemimpin, pad `Countdown` | 0,5 / 2 |
| `LeaveParty` | C→S | kosong | Anggota pad, belum `Teleporting` | 1 / 2 |
| `KickMember` | C→S | `userId` | Pemimpin, target anggota lain di pad yang sama | 1 / 2 |
| `PlaySolo` | C→S | kosong | Tidak di pad, tidak sedang berangkat. Level dipilih server; data yang belum termuat berarti L01 tanpa simpan | 0,2 / 1 |
| `PartyAgain` | C→S | kosong | Datang bersama dari Hospital, belum lewat 60 detik, ada pad kosong | 0,5 / 2 |
| `Equip` | C→S | `slot`, `itemId` | Slot `Suit` atau `Hat`, barang gratis atau dimiliki | 2 / 5 |
| `PartyChanged` | S→C | `party?` | Dikirim ke anggota pad. Kosong = keluar. Isinya tipe `Party` di `PadPanel.luau`; anggota pertama adalah pemimpin | |

Masuk pad tidak memakai remote. Server melihat posisi karakter.

Toko dan skill menambah remote di M4: `BuyWithCoins`, `SetActiveSkills`, `SelectTeamItem`. Jangan dibuat lebih awal.

### Hospital

| Remote | Arah | Payload | Pemeriksaan server | Laju |
|---|---|---|---|---|
| `Act` (dua place) | C→S | `facing`, `targetId?` | Lobby: pengirim di pojok lempar, tangan kosong, `targetId` nama boneka yang bebas dan dalam jarak. Hospital: tidak tumbang, tidak sedang task. Server mencari target sendiri dengan urutan [Gameplay Inti §4](../01-Desain/Gameplay-Inti.md#4-prioritas-tombol-aksi). `targetId` hanya dipakai kalau sah dan dalam jarak server | 6 / 8 |
| `Throw` (dua place) | C→S | `facing` | Memegang sesuatu, atau sedang di `BoosterBlaster`. Tidak tumbang, tidak sedang task | 4 / 4 |
| `HighFive` | C→S | kosong | Jeda 14 detik lewat, tidak sedang task | 1 / 2 |
| `Ping` | C→S | `kind`, `targetId?` | Jenis dikenal, target ada, 3 per 6 detik | 1 / 3 |
| `TaskStep` | C→S | `sessionId`, `kind`, `value?` | Sesi milik pengirim dan masih terbuka, `kind` dikenal modul mesin | 10 / 15 |
| `TaskFinish` | C→S | `sessionId`, `answer` | Lihat §4 | 2 / 3 |
| `TaskCancel` | C→S | `sessionId` | Sesi milik pengirim | 3 / 5 |
| `ResultsVote` | C→S | `choice` | Layar hasil terbuka. `Next` dan `Replay` hanya dijalankan untuk pemimpin | 1 / 3 |
| `TaskOpened` | S→C | `sessionId`, `taskId`, `machineId`, `patientId?`, `params` | Hanya ke operator atau penolong | |
| `TaskClosed` | S→C | `sessionId`, `reason` | Hanya ke pemilik sesi | |
| `Knocked` | S→C | `cause`, `seconds`, `velocity` | Hanya ke dokter yang tumbang. Lihat §5 | |
| `Pinged` | S→C | `userId`, `kind`, `position`, `targetId?` | Semua | |
| `EventChanged` | S→C | `eventId`, `phase`, `endsAt?`, `data?` | Semua. `phase` = `Warn`, `Start`, `End` | |
| `RoundEnded` | S→C | `result` | Semua | |
| `Effect` | S→C, tidak dijamin sampai | `name`, `position`, `value` | Kilau dan suara saja. Hilang satu tidak apa-apa | |

`facing` diratakan ke lantai lalu dijadikan panjang 1 di server. Panjang nol ditolak.

Batas dari Roblox: sekitar 500 `FireServer` per detik per client, dibagi semua remote sejenis ([RemoteEvent](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent)). `UnreliableRemoteEvent` membuang payload di atas 1.000 byte dan urutannya tidak dijamin ([dokumen](https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent)). Pemakaian kita jauh di bawahnya; anggaran ada di [Performa](Performa.md).

## 4. Task: jalan di client, diperiksa server

```mermaid
sequenceDiagram
  participant C as Client operator
  participant S as Server
  C->>S: Act { facing, targetId }
  S->>S: jarak, tangan, langkah, listrik, kunci mesin
  S->>S: buat sesi, isi params dan secret
  S-->>C: TaskOpened { sessionId, params }
  C->>C: task langsung terasa, tanpa menunggu server
  C->>S: TaskStep { kind = "Mistake" }
  S->>S: potong Sabar, catat kesalahan
  C->>S: TaskFinish { sessionId, answer }
  S->>S: pemilik, jarak, waktu minimum, jawaban
  alt sah
    S->>S: finishTask, tutup sesi
    S-->>C: TaskClosed { reason = "Done" }
  else ditolak
    S-->>C: TaskOpened lagi dengan sesi baru
  end
```

Pemeriksaan `TaskFinish`, dari atas:

1. Sesi ada, belum ditutup, dan milik pengirim.
2. Operator masih dalam 8,5 stud dari mesin menurut posisi server.
3. Pasien di mesin masih pasien yang sama, dan langkahnya masih langkah itu.
4. Waktu sejak dibuka ≥ `Tuning.Tasks[taskId].min`.
5. `checkTask` milik modul mesin menerima jawabannya.

Yang bisa dan tidak bisa diperiksa:

| Task | Dibuat server | Jawaban yang dikirim | Diperiksa |
|---|---|---|---|
| `Checkup` | Gejala dan daftar pilihan, tanpa ID jawaban | Penyakit yang dipilih | Pasti benar atau salah |
| `PotionRecipe` | Tiga resep per ronde | Urutan panah | Pasti. Warna botol diputuskan server dari urutan |
| `XRayScan` | Letak dan jenis benda | Letak lensa saat selesai | Jarak ke benda |
| `Surgery` | Benda, urutan tali | Fase lewat `TaskStep`, urutan tali, jumlah benda | Fase berurutan dan ada jeda minimum antar fase |
| `WireMatch` | Acakan kabel | Pasangan kabel | Pasti |
| `GasDial`, `Shock`, `AirPump`, `MagnetHold` | Letak zona, kecepatan | Waktu tiap tekanan sejak task dibuka | Dihitung ulang dari rumus yang sama, toleransi 0,15 detik |
| `CastWrap`, `ScrubKit`, `MixShake` | Benih acak | Jumlah putaran, noda, atau lama di zona | Waktu minimum saja |

Tiga task terakhir masih bisa dicurangi sampai secepat waktu minimum. Itu diterima: kerugiannya hanya beberapa detik per task dan tidak ada PvP. Penolakan dihitung di [Analytics](Analytics.md) supaya terlihat kalau meledak.

Gejala `Checkup` pada akhirnya membocorkan penyakit ke client yang diubah. Itu juga diterima, karena pemain yang hafal pun boleh menebak.

## 5. Siapa memegang fisika

Roblox menyerahkan fisika benda lepas ke client terdekat, dan hasil dari client itu tidak bisa dipercaya ([network ownership](https://create.roblox.com/docs/physics/network-ownership)). Karena itu benda permainan tidak pernah memakai fisika bebas.

| Benda | Keadaan | Yang menghitung | Caranya |
|---|---|---|---|
| Karakter dokter | selalu | Client pemiliknya | Humanoid biasa. Server memeriksa kecepatan |
| Barang, pasien | dipegang | Ikut karakter pemegang | `WeldConstraint`, semua part `Massless` dan `CanCollide = false` |
| Barang, pasien | di lantai atau mesin | Server | `Anchored` |
| Barang, pasien | terbang | Server | `Anchored`, posisi dari rumus busur |
| Pasien kabur, jalan tidur, Intern | bergerak | Server | `Anchored`, ruas lurus dari titik ke titik |
| Troli, lantai berjalan, ombak | mendorong barang | Server | Ruas lurus baru saat arah berubah |
| Dokter terdorong | lantai, ombak, tumbang | Client pemiliknya | Server mengirim `Knocked` atau data `EventChanged`; client menggerakkan diri |

**Busur lemparan.** Server menghitung tujuan dan kecepatan sekali, lalu menulis atribut `FlightFrom`, `FlightVelocity`, `FlightAt`. Semua client menggambar dari rumus yang sama:

```luau
local t = workspace:GetServerTimeNow() - flightAt
local position = from + velocity * t + Vector3.new(0, -Tuning.Throw.gravity * t * t / 2, 0)
```

Server memakai rumus itu 20 kali per detik untuk mencari tangkapan dan pendaratan. Yang diperiksa **ruas** antara dua langkah, bukan titiknya saja. Dengan kecepatan 47 stud/detik, satu langkah menempuh 2,3 stud.

**Ruas jalan** pasien memakai pola sama: `MoveFrom`, `MoveTo`, `MoveAt`, `MoveSpeed`. Kalau ternyata patah-patah di uji A-03, pilihan cadangannya fisika biasa dengan `SetNetworkOwner(nil)`. Roblox sendiri memperingatkan cara itu bisa terlihat tersendat di client.

## 6. Yang ditebak client

| Aksi | Langsung di client | Menunggu server | Kalau server menolak |
|---|---|---|---|
| Jalan, dash | Semua | Tidak ada | Posisi dikembalikan hanya kalau jauh melewati batas |
| Aksi | Animasi tangan, suara kecil | Benda pindah, task terbuka | Animasi selesai, label alasan |
| Lempar | Animasi, bunyi, benda di tangan disembunyikan, bayangan benda terbang | Busur asli | Benda muncul lagi di tangan setelah paling lama 0,5 detik |
| Sorotan target | Semua, dengan fungsi yang sama seperti server | Tidak ada | Tidak ada |
| Task | Semua gerak dan suara | Hasil akhir | Task dibuka ulang |
| Terpeleset | Tidak ditebak | `Knocked` | |

Fungsi yang dipakai dua sisi (target Aksi, bantuan bidik, busur) adalah **satu modul** di `src/hospital/shared/`. Jangan menulis versi kedua di client.

Koin, Sabar, dan bintang tidak pernah ditebak.

## 7. Memeriksa gerak

Server mencatat posisi tiap dokter 20 kali per detik dan membandingkan jarak dalam 1 detik terakhir dengan batas:

`batas = (kecepatan sekarang × 1 + dash × 0,16 + dorongan) × 1,35`

- Lewat batas sekali: abaikan, bisa jadi jaringan tersendat.
- Lewat batas 3 kali dalam 10 detik: kembalikan ke posisi sah terakhir.
- Tidak ada tendangan otomatis di versi pertama. Salah tuduh lebih merusak daripada satu orang curang di pestanya sendiri.

## 8. Teleport

Bentuk `TeleportData` ditetapkan [Kontrak Inti §11](../00-Dasar/Kontrak-Inti.md#11-data-yang-berpindah-lobby--hospital). Pembuat dan pemeriksanya `src/shared/TeleportContract.luau`.

Sisi Lobby, dari server:

```luau
local options = Instance.new("TeleportOptions")
options.ReservedServerId = HttpService:GenerateGUID(false)
options:SetTeleportData(TeleportContract.build(levelId, leaderUserId, partyUserIds, botEnabled))
local ok, err = pcall(function()
	TeleportService:TeleportAsync(hospitalPlaceId, players, options)
end)
```

- Simpan `ReservedServerId` sampai semua anggota sampai. Mengirim ulang anggota yang tertinggal memakai ID yang sama.
- Panggilan bisa berhasil lalu gagal di detik terakhir. Tangani `TeleportService.TeleportInitFailed`: `Flooded` tunggu ±15 detik, `Failure` tunggu sebentar, selain itu berhenti dan tampilkan pesan. Jumlah ulangan ada di [Lobby §5](../01-Desain/Lobby.md#5-teleport), angkanya di `Tuning.Travel`.
- ID place tujuan diambil dari `Assets.places[game.GameId]`. Selama barisnya belum ada, Lobby menampilkan "The Hospital is not open yet".
- `ReserveServerAsync`, `ShouldReserveServer`, dan `ReservedServerAccessCode` sudah usang.
- Setel **Access Control** place Hospital supaya hanya bisa dimasuki lewat teleport dari experience kita.

Sisi Hospital:

1. Tiap pemain datang: ambil `player:GetJoinData().TeleportData`.
2. Pemain yang `UserId`-nya sama dengan `leaderUserId` di datanya sendiri adalah pemimpin. Salinan milik anggota lain tidak menentukan level.
3. Tunggu data tersimpan pemimpin, lalu panggil `TeleportContract.resolveLevel(raw, userId, bintangPemimpin)`.
4. Tidak sah, terkunci, atau pemimpin tidak datang dalam 15 detik → `L01`.
5. Tunggu anggota lain paling lama 15 detik sejak orang pertama. `partyUserIds` hanya dipakai untuk tahu siapa yang ditunggu.
6. Kunci levelnya. Pemain yang datang setelah itu dikirim balik ke Lobby.

`Next` dan `Replay` tidak memakai teleport. Server memuat map baru di server yang sama setelah memeriksa hak pemimpin.

Kembali ke Lobby: kirim semua yang pulang bersama dalam satu panggilan `TeleportAsync` tanpa `ReservedServerId`. `TeleportData` yang sama disertakan hanya sebagai petunjuk tampilan untuk tombol "Party up again".

Sumber: [Teleport antar place](https://create.roblox.com/docs/projects/teleport). Menurut dokumen itu `TeleportAsync` bisa diuji di mode Test dan Team Test Studio; lihat batasnya di [Testing](Testing.md#4-teleport).

## 9. Daftar periksa remote baru

- [ ] Tidak bisa diganti atribut?
- [ ] Ada di `Net.luau` dan tabel di atas
- [ ] Handler memeriksa hak, jarak, dan keadaan
- [ ] Payload tidak memuat koin, bintang, harga, atau kata "berhasil"
- [ ] Dicoba dengan data ngawur dari Command Bar client: `nil`, teks, NaN, ID palsu, 100 kali beruntun
- [ ] Pemain keluar tepat setelah mengirim
