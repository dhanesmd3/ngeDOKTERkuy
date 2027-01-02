--!strict
-- One shift: the first patient without a clock, then 180 seconds, then the score and another round.
-- Clients see on workspace.Clinic: Phase ("First", "Play", "Over"), EndsAt, Coins, Crew, Stars, Healed and Lost.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Care = require(script.Parent.Care)
local Carry = require(script.Parent.Carry)
local ClinicRules = require(ReplicatedStorage.Clinic.ClinicRules)
local Net = require(ReplicatedStorage.Shared.Net)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Ward = require(ReplicatedStorage.Clinic.Ward)

local BREAK_SECONDS = 2 -- between the score and a new shift

local Shift = {}

local room: any
local random = Random.new()
local arrivals: { ClinicRules.Arrival } = {}
local startedAt, firstAt, emptySince = 0, 0, 0
local streak = 0

local function effect(name: string, position: Vector3, value: any)
	Net.get("Effect"):FireAllClients({ name = name, position = position, value = value })
end

local function add(name: string, amount: number)
	room:SetAttribute(name, math.max(0, room:GetAttribute(name) + amount))
end

local function prepare()
	for _, name in { "Coins", "Stars", "Healed", "Lost" } do
		room:SetAttribute(name, 0)
	end
	room:SetAttribute("EndsAt", nil)
	room:SetAttribute("Crew", math.max(1, #Players:GetPlayers()))
	streak = 0
	firstAt = workspace:GetServerTimeNow()
	Care.open()
	Care.admit(1, "Blue", true)
	room:SetAttribute("Phase", "First")
end

local function startClock(now: number)
	local crew = math.clamp(#Players:GetPlayers(), 1, 4)
	room:SetAttribute("Crew", crew)
	arrivals = ClinicRules.arrivals(crew)
	startedAt, emptySince = now, now
	room:SetAttribute("EndsAt", now + ClinicRules.seconds)
	room:SetAttribute("Phase", "Play")
end

local function finish()
	room:SetAttribute("Stars", ClinicRules.stars(room:GetAttribute("Coins"), room:GetAttribute("Crew")))
	Care.close()
	room:SetAttribute("Phase", "Over")
end

local function stepArrivals(now: number)
	if Care.count() > 0 then
		emptySince = now
	end
	local nextOne = arrivals[1]
	if not nextOne then
		return
	end
	local early = nextOne.at - (now - startedAt)
	if early > 0 and now - emptySince >= ClinicRules.emptySeconds then
		for _, arrival in arrivals do -- nobody waits in an empty clinic
			arrival.at -= early
		end
		early = 0
	end
	local bed = Care.freeBed()
	if early <= 0 and bed then
		table.remove(arrivals, 1)
		Care.admit(bed, nextOne.potion or ClinicRules.potions[random:NextInteger(1, 3)], false)
	end
end

local function step(dt: number)
	local now = workspace:GetServerTimeNow()
	local phase = room:GetAttribute("Phase")
	if phase == "First" or phase == "Play" then
		Carry.step(now)
		Care.step(now, dt)
	end
	if phase == "First" and (room:GetAttribute("Healed") > 0 or now - firstAt > ClinicRules.firstPatientSeconds) then
		startClock(now)
	elseif phase == "Play" then
		stepArrivals(now)
		if now - startedAt >= ClinicRules.seconds then
			finish()
		end
	end
end

function Shift.start()
	room = Ward.room()
	Care.on.discharged = function(patience: number, position: Vector3)
		streak += 1
		local pay = ClinicRules.pay(patience, streak)
		add("Coins", pay)
		add("Healed", 1)
		effect("Home", position, pay)
	end
	Care.on.lost = function(position: Vector3)
		streak = 0
		add("Coins", -Tuning.Pay.lostPenalty)
		add("Lost", 1)
		effect("Lost", position, 0)
	end
	Care.start()
	local isWaiting = false
	Net.onServer("ResultsVote", function(_player, payload)
		if payload.choice == "Replay" and room:GetAttribute("Phase") == "Over" and not isWaiting then
			isWaiting = true
			room:SetAttribute("Phase", "Break")
			task.wait(BREAK_SECONDS)
			isWaiting = false
			prepare()
		end
	end)
	while #Players:GetPlayers() == 0 or not Ward.rootOf(Players:GetPlayers()[1]) do
		task.wait(0.2)
	end
	prepare()
	RunService.Heartbeat:Connect(step)
end

return Shift
