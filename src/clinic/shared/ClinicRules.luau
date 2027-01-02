--!strict
-- The numbers and the math of one clinic shift. Pure, so tests can run it.
-- Arrivals and stars: docs/02-Level/L01-First-Day.md. Pay: docs/01-Desain/Skor-dan-Progresi.md §2.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tuning = require(ReplicatedStorage.Shared.Tuning)

export type Potion = "Blue" | "Yellow" | "Pink"
export type Arrival = { at: number, potion: Potion? } -- without a potion the server picks one

local ClinicRules = {}

ClinicRules.seconds = 180
ClinicRules.potions = { "Blue", "Yellow", "Pink" } :: { Potion }
ClinicRules.checkSeconds = 2.2 -- standing next to the patient; the real Checkup task comes with A-06
ClinicRules.emptySeconds = 3 -- an empty clinic gets its next patient this soon
ClinicRules.firstPatientSeconds = 60 -- the clock waits for the first patient, but not longer than this

local WAVES: { Arrival } = {
	{ at = 20, potion = "Yellow" },
	{ at = 40, potion = "Pink" },
	{ at = 59 }, { at = 78 }, { at = 96 }, { at = 114 }, { at = 132 }, { at = 150 }, { at = 167 },
	{ at = 183 }, { at = 199 }, { at = 215 }, { at = 231 }, { at = 246 }, { at = 261 },
}
local STAR_COINS = { { 60, 100, 190 }, { 110, 180, 330 }, { 160, 250, 470 }, { 200, 330, 610 } }

-- Everyone after the first patient, who is there from the start.
function ClinicRules.arrivals(players: number): { Arrival }
	local list: { Arrival } = {}
	for _, wave in WAVES do
		local at = Tuning.waveTime(wave.at, Tuning.crewPower(players, false))
		if at <= ClinicRules.seconds - Tuning.Patient.noArrivalsBeforeEnd then
			table.insert(list, { at = at, potion = wave.potion })
		end
	end
	return list
end

-- `streak`: 1 for the first patient since the start or since somebody was lost.
function ClinicRules.pay(patience: number, streak: number): number
	local pay = Tuning.Pay
	local share = math.clamp(patience / Tuning.Patient.patience, 0, 1)
	local factor = 1 + pay.streakStep * math.clamp(streak - 1, 0, pay.streakMaxSteps)
	return math.floor((pay.base.Tummy + pay.patienceBonus * share) * factor + 0.5)
end

function ClinicRules.starCoins(players: number): { number }
	return STAR_COINS[math.clamp(players, 1, #STAR_COINS)]
end

function ClinicRules.stars(coins: number, players: number): number
	local stars = 0
	for _, needed in ClinicRules.starCoins(players) do
		stars += if coins >= needed then 1 else 0
	end
	return stars
end

return ClinicRules
