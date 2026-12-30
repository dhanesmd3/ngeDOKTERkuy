# Template Mesin

Cara pakai: salin bagian A ke deskripsi PR dan isi. Lalu salin kode di bagian B dan C ke dua berkas baru. Berkas inti tidak berubah. Alasan polanya ada di [Arsitektur §6](../03-Teknis/Arsitektur.md#6-mesin-task-dan-kejadian-adalah-modul).

## A. Lembar mesin

| | |
|---|---|
| ID | dari [Kontrak Inti §6](../00-Dasar/Kontrak-Inti.md#6-mesin-id-tetap) |
| Nama di game | |
| Task | ID task, atau "tanpa task" |
| Listrik | ya / tidak |
| Tempat pasien | ya / tidak |
| Langkah yang diselesaikan | ID langkah, atau tidak ada |
| Syarat | |
| Berhasil | |
| Gagal, dan apa lucunya | |
| Waktu target / minimum | detik |
| Yang dibuat server | mis. letak benda, urutan warna |
| Yang dikirim client sebagai jawaban | |
| Cara server memeriksa jawaban | |
| Sikap Intern | `Always` / `Emergency` / `Never` |
| Yang dikerjakan orang kedua | |

## B. Server: `src/hospital/server/Machines/<Id>.luau`

Contoh memakai `XRay`. Belum dijalankan; inti yang memanggilnya dibuat di A-04.

```luau
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Types = require(ReplicatedStorage.Shared.Types)

local OBJECTS = { "Duck", "Key", "ToyPhone" }
local FIND_RADIUS = Tuning.Tasks.XRayScan.findRadius -- share of the panel, same on the client

local XRay: Types.MachineModule = {
	id = "XRay",
	powered = true,
	holdsPatient = true,
	step = "XRay",
	taskId = "XRayScan",
	botPolicy = "Emergency",
}

-- `params` goes to the client. `secret` stays here.
function XRay.openTask(ctx: Types.RoundContext, session: Types.TaskSession)
	local x, y = ctx.random:NextNumber(0.26, 0.76), ctx.random:NextNumber(0.32, 0.72)
	session.params = { object = OBJECTS[ctx.random:NextInteger(1, #OBJECTS)], x = x, y = y }
	session.secret = { x = x, y = y }
end

-- `answer` comes from the client: check every type before using it.
function XRay.checkTask(_ctx: Types.RoundContext, session: Types.TaskSession, answer: { [string]: any }): boolean
	if type(answer.x) ~= "number" or type(answer.y) ~= "number" then
		return false
	end
	local dx, dy = answer.x - session.secret.x, answer.y - session.secret.y
	return dx * dx + dy * dy <= FIND_RADIUS * FIND_RADIUS -- NaN fails this too
end

function XRay.finishTask(ctx: Types.RoundContext, session: Types.TaskSession)
	if session.patient then
		ctx.completeStep(session.patient, "XRay")
	end
end

return XRay
```

Kapan tiap fungsi dipakai:

| Fungsi | Isi kalau mesin… |
|---|---|
| `setup` | Punya stok atau keadaan awal. Simpan di `machine.state` |
| `accepts` + `receive` | Menerima barang, ditaruh atau dilempar. `accepts` tidak boleh mengubah apa pun, karena bantuan bidik memanggilnya terus |
| `canUse` | Punya syarat sendiri di luar yang diperiksa inti. Kembalikan `false, "kunci.lokalisasi"` |
| `use` | Tidak punya task: lemari, rak, kulkas |
| `treats` | Tasknya terbuka dengan membawa barang ke pasien, seperti `Defib` |
| `openTask`, `checkTask`, `finishTask` | Punya task |
| `stepTask` | Perlu tahu kejadian di tengah task: kesalahan, fase, tombol ditahan |

Yang **sudah** diperiksa inti sebelum modulmu dipanggil: jarak, tumbang, tangan kosong, satu operator, listrik, langkah pasien, pemilik sesi, waktu minimum.

## C. Client: `src/hospital/client/Tasks/<TaskId>.luau`

```luau
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Types = require(ReplicatedStorage.Shared.Types)

local T = Tuning.Tasks.XRayScan

local XRayScan = { id = "XRayScan" :: Types.TaskId }

function XRayScan.open(panel: Frame, params: { [string]: any }, api: Types.TaskApi): () -> ()
	local lens = Instance.new("Frame")
	lens.AnchorPoint = Vector2.new(0.5, 0.5)
	lens.Size = UDim2.fromScale(0.2, 0.3)
	lens.Parent = panel

	local target = Vector2.new(params.x, params.y)
	local held, sent = 0, false
	local connection = RunService.RenderStepped:Connect(function(dt)
		local pointer = api.pointer()
		lens.Position = UDim2.fromScale(pointer.X, pointer.Y)
		local onTarget = (pointer - target).Magnitude < T.findRadius
		held = math.max(0, held + (if onTarget then dt else -1.5 * dt))
		if held >= T.holdSeconds and not sent then
			sent = true
			api.finish({ x = pointer.X, y = pointer.Y })
		end
	end)

	-- Runs on finish, cancel, knockout, blackout and round end.
	return function()
		connection:Disconnect()
		lens:Destroy()
	end
end

return XRayScan
```

- Ambil masukan hanya dari `api`. Mouse, sentuh, dan gamepad sudah disatukan di sana.
- Tampilan memakai kit di `ReplicatedStorage.SharedClient.UI`. `Frame` polos di atas hanya supaya contohnya pendek.
- Teks memakai kunci lokalisasi.
- Kirim `finish` satu kali. Kalau server menolak, task dibuka ulang dengan sesi baru.

## D. Kekacauan: `src/hospital/server/Events/<Id>.luau`

Pola yang sama. Contoh paling kecil:

```luau
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared.Types)

local Blackout: Types.EventModule = {
	id = "Blackout",
	kind = "Scheduled",
	major = true,
	start = function(ctx)
		ctx.setPowered(false)
	end,
	-- Over as soon as FuseBox turns the power back on.
	step = function(ctx)
		return ctx.isPowered()
	end,
	stop = function(ctx)
		ctx.setPowered(true)
	end,
}

return Blackout
```

Panas, biaya, dan lama peringatan ada di `Tuning.Events[id]`. `stop` harus aman dipanggil dua kali dan saat ronde berakhir di tengah kejadian.

## E. Selesai kalau

- [ ] Nama berkas sama dengan `id`. Server menyala tanpa galat
- [ ] Tidak ada `require` ke modul inti atau mesin lain
- [ ] Angka yang disetel ada di `Tuning.luau`
- [ ] Bagian yang bisa salah hitung jadi fungsi murni dan punya spec di `tests/`
- [ ] PC, emulator HP 667 × 375, dan gamepad
- [ ] Dua pemain menekan Aksi bersamaan: satu yang masuk, satunya mendapat pesan
- [ ] Pemain keluar saat task terbuka: mesin bebas lagi
- [ ] Mati lampu saat task terbuka, kalau mesinnya memakai listrik
- [ ] Jawaban palsu dan terlalu cepat ditolak
- [ ] Orang yang belum pernah melihatnya paham dalam 10 detik
