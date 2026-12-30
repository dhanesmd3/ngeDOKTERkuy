# Analytics

Pemilik: Dhanes (`src/sharedServer/Analytics.luau`, D-13). Tujuannya menjawab empat pertanyaan, bukan mencatat semuanya:

1. Di mana pemain baru berhenti sebelum menyelesaikan L01?
2. Level mana yang terlalu susah atau ditinggal di tengah?
3. Mesin mana yang membingungkan?
4. Apakah main bareng membuat orang lanjut?

## 1. API yang dipakai

Dicek 30 Desember 2026 di [AnalyticsService](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService). Semua dipanggil dari server.

| Fungsi | Dipakai untuk |
|---|---|
| `LogOnboardingFunnelStepEvent(player, step, stepName, customFields)` | Funnel pemain baru, sekali seumur akun |
| `LogFunnelStepEvent(player, funnelName, funnelSessionId, step, stepName, customFields)` | Funnel level, pesta, toko |
| `LogCustomEvent(player, eventName, value, customFields)` | Angka lain |
| `LogEconomyEvent(player, flowType, currencyType, amount, endingBalance, transactionType, itemSku, customFields)` | Coins masuk dan keluar |

Tidak dipakai: semua `Fire…` (usang) dan `LogProgression…` (menurut dokumennya belum tampil di grafik bawaan Roblox).

Batas yang membentuk rancangan ini ([Event types](https://create.roblox.com/docs/production/analytics/event-types), [Custom fields](https://create.roblox.com/docs/production/analytics/custom-fields)):

| Batas | Akibatnya |
|---|---|
| 10 funnel, masing-masing 100 langkah | **Tidak bisa satu funnel per level.** Satu funnel `LevelRun` untuk 15 level, levelnya jadi custom field |
| 3 custom field, isinya teks | Angka diubah dengan `tostring` |
| 8.000 gabungan nilai custom field | Jangan memasukkan `UserId`, waktu, atau ID sesi |
| 100 nama custom event | Nama tetap, rincian masuk custom field |
| 120 + 20 × pemain online permintaan per menit | Hal yang sering terjadi dijumlah, dikirim sekali di akhir ronde |
| Mata uang: 5 menurut halaman kelas, 10 menurut panduan | Kita memakai 1, jadi tidak masalah |
| Event hanya terkirim dari server di game yang sudah dipublikasikan | Di Studio, `Analytics` mencetak ke Output |
| Grafik dihitung harian, bisa terlambat sampai 24 jam | Jangan menunggu angka langsung saat uji |

## 2. Funnel

### Pemain baru (`LogOnboardingFunnelStepEvent`)

| Langkah | `stepName` | Dicatat di | Saat |
|---|---|---|---|
| 1 | Lobby loaded | Lobby | `ClientReady` pertama |
| 2 | Joined a pad | Lobby | Masuk pad atau Play solo |
| 3 | Level started | Lobby | Teleport diminta |
| 4 | Hospital loaded | Hospital | `ClientReady` |
| 5 | First checkup | Hospital | `Checkup` pertama selesai |
| 6 | First potion given | Hospital | Langkah `Potion` pertama |
| 7 | First discharge | Hospital | Pasien pertama pulang |
| 8 | L01 finished | Hospital | Ronde L01 sampai akhir |
| 9 | L01 star | Hospital | ≥ 1 bintang |
| 10 | L02 started | Hospital | Ronde L02 mulai |

### Satu ronde (`LevelRun`)

| Langkah | `stepName` | Saat |
|---|---|---|
| 1 | Started | Ronde mulai |
| 2 | First discharge | Pasien pertama pulang |
| 3 | Halfway | 50% waktu dan pemain masih ada |
| 4 | Finished | Ronde selesai dan pemain masih ada |
| 5 | 1 star | |
| 6 | 2 stars | |
| 7 | 3 stars | |

- `funnelSessionId` = GUID baru per ronde, sama untuk semua anggota.
- Custom field diisi di **langkah 1**, karena rincian funnel hanya memakai nilai dari langkah pertama: `01` = level (`L03`), `02` = jumlah pemain (`1+Intern`, `2`, …), `03` = percobaan ke- (`1`, `2`, `3-5`, `6+`).
- Langkah yang dilompati dianggap selesai. Kalau ronde berakhir tanpa pasien pulang, funnel tetap menghitung langkah 2. Untuk kasus itu pakai `RoundDischarged` di §3.

### Pesta (`PartyStart`)

1 Choosing → 2 Countdown → 3 Teleport requested → 4 Arrived. `funnelSessionId` = `ReservedServerId`. Di Hospital nilainya dibaca dari `game.PrivateServerId`, yang sama dengannya di game asli.

### Toko (`Shop`, M4)

1 Shop entered → 2 Item viewed → 3 Prompt opened → 4 Purchased. `funnelSessionId` = GUID per kunjungan toko.

Terpakai 3 dari 10 funnel ditambah onboarding. Sisanya jangan dihabiskan tanpa pertanyaan yang jelas.

## 3. Custom event

Dijumlah selama ronde, dikirim sekali di akhir. Semua membawa field `01` = level, `02` = jumlah pemain.

| `eventName` | `value` | Field `03` | Menjawab |
|---|---|---|---|
| `RoundCoins` | Koin ronde | Bintang | Ambang bintang pas? |
| `RoundDischarged` | Pasien pulang | tidak ada | |
| `RoundLost` | Pasien hilang | Alasan: `RanAway`, `Transferred` | Kekacauan mana yang menjatuhkan |
| `TaskMistakes` | Jumlah salah | `TaskId` | Mesin mana yang membingungkan |
| `TaskSeconds` | Rata-rata lama task | `TaskId` | Waktu target pas? |
| `TaskRejected` | Jumlah ditolak server | `TaskId` | Curang, atau waktu minimum terlalu ketat |
| `ThrowsCaught` | Lemparan yang ditangkap teman | tidak ada | Pilar pertama dipakai? |
| `IdleSeconds` | Detik tanpa aksi padahal ada pasien | tidak ada | Ada yang menganggur? |
| `HeatFullSeconds` | Detik panas penuh | tidak ada | Chaos terlalu padat? |
| `RoundQuit` | Detik saat keluar | tidak ada | Dikirim saat pemain keluar di tengah ronde |

Angka seluruh tim (`RoundCoins`, `RoundDischarged`, `RoundLost`, `HeatFullSeconds`) dikirim **satu kali per ronde**, atas nama satu pemain yang masih ada. Kalau dikirim atas nama semua orang, ronde 4 pemain terhitung empat kali.

Event teknis, dikirim saat terjadi dan jarang:

| `eventName` | Field `01` |
|---|---|
| `DataLoadFailed` | `Lobby` atau `Hospital` |
| `TeleportFailed` | Nama `Enum.TeleportResult` |
| `BadTeleportData` | Alasan dari `TeleportContract` |

`BadTeleportData` yang melonjak setelah rilis berarti bug kita, lebih mungkin daripada orang curang.

## 4. Ekonomi

Satu mata uang: `Coins`. Dicatat setiap saldo berubah.

| Kejadian | Arah | `transactionType` | `itemSku` |
|---|---|---|---|
| Hadiah ronde | `Source` | `Gameplay` | Level |
| Bonus bintang baru | `Source` | `Gameplay` | `NewStar` |
| Bonus harian | `Source` | `TimedReward` | `Daily` |
| Paket Coins | `Source` | `IAP` | ID produk |
| Skill, kosmetik, barang tim | `Sink` | `Shop` | ID barang |

`amount` selalu positif, `endingBalance` saldo setelahnya. Koin ronde bukan mata uang dan tidak dicatat di sini.

## 5. Bentuk modul

```luau
Analytics.onboarding(player, step, name)
Analytics.levelRun(player, roundId, step, name, fields)
Analytics.party(player, reservedServerId, step, name)
Analytics.count(player, eventName, value, fields)
Analytics.coins(player, flow, amount, balance, transactionType, sku)
```

- Kunci custom field: `Enum.AnalyticsCustomFieldKeys.CustomField01.Name`, `02`, `03`. Kunci lain diabaikan Roblox.
- Semua panggilan dalam `pcall`. Analytics yang gagal tidak boleh mengganggu ronde.
- Di Studio: cetak `[Analytics] LevelRun 1 Started L03` dan jangan memanggil API.
- Tidak ada data pribadi: tidak ada nama pemain atau isi chat.

## 6. Membaca hasil

| Yang terlihat | Dugaan pertama | Yang dilakukan |
|---|---|---|
| Turun tajam di onboarding 2 → 4 | Teleport atau muat lama | Cek `TeleportFailed`, waktu muat di HP |
| Turun tajam 4 → 5 | Tidak tahu harus apa | Perbaiki petunjuk L01 |
| `LevelRun` 3 → 4 rendah di satu level | Kewalahan atau bosan | Baca `HeatFullSeconds` dan `IdleSeconds` level itu |
| Selesai tinggi, 1 bintang rendah | Ambang terlalu tinggi | Turunkan `starCoins` |
| `TaskMistakes` satu task jauh di atas yang lain | Kontrol atau tampilan buruk | Tonton orang main task itu |
| Pesta 2+ lanjut lebih jauh daripada solo | Sesuai harapan | Dahulukan ajakan main bareng |

Jangan menyimpulkan dari kurang dari 100 pemain. Retensi hari 1, 7, dan 30 sudah dihitung Roblox di dashboard; tidak perlu dibuat sendiri.

## 7. Urutan uji

- [ ] Studio: satu ronde mencetak langkah 1 sampai 4 sekali per pemain
- [ ] Ronde 4 pemain: `RoundCoins` tercetak satu kali
- [ ] Keluar di tengah: `RoundQuit` tercetak, langkah 4 tidak
- [ ] Experience uji: event muncul di Creator Dashboard keesokan harinya
