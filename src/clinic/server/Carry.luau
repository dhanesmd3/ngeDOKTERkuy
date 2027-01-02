--!strict
-- Patients and bottles in hands and in the air. Same rules and attributes as the Lobby's throwing corner:
-- Player.Holding (thing name), HoldKind, ThrowStyle, SwingAt, CaughtAt; on a thing Free, FlightFrom, FlightVelocity,
-- FlightSpin, FlightRest, FlightFor and FlightAt. What a landing means is decided by Care, through `on`.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local Tumble = require(ReplicatedStorage.SharedClient.Tumble)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Ward = require(ReplicatedStorage.Clinic.Ward)

type Flight = { path: Tumble.Path, startedAt: number, thrower: Player, friend: Player?, bounced: boolean, nextHit: number, landed: boolean }
type Swing = { player: Player, style: ThrowRules.Style, facing: Vector3, plan: Ward.Plan, releaseAt: number }
export type Thing = {
	model: Model,
	body: BasePart,
	kind: "Patient" | "Potion",
	scale: number,
	weld: Weld?,
	holder: Player?,
	swing: Swing?,
	flight: Flight?,
	restAt: number, -- lies still since
}

local HOLD_OFFSET = CFrame.new(0, 0.3, -1.7)
local BONK_REACH = 1.6
local MAX_HEAD_START = 0.2

local Carry = {}

-- Filled by Care. landed() returns true when the thing is used up or lies where it belongs; `bed` is nil on the floor.
Carry.on = {
	landed = function(_thing: Thing, _bed: number?, _thrower: Player): boolean
		return false
	end,
	moved = function(_thing: Thing, _position: Vector3): boolean
		return false
	end,
	effect = function(_name: string, _position: Vector3, _value: any) end,
}

local things: { [Model]: Thing } = {}
local random = Random.new()
local count = 0

local function luck(): Vector3
	return Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1))
end

local function setSpeed(player: Player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = if player:GetAttribute("HoldKind") == "Patient" then Tuning.Doctor.carryPatientSpeed else Tuning.Doctor.walkSpeed
	end
end

-- `mesh`: the model the clients show. The server only moves an invisible body.
function Carry.add(kind: "Patient" | "Potion", mesh: string, scale: number, where: CFrame): Thing
	count += 1
	local model = Instance.new("Model")
	model.Name = `{kind}{count}`
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(1.4, 2.2, 1.4) * scale
	body.Transparency = 1
	body.Massless = true
	body.CanCollide, body.CanTouch, body.CanQuery = false, false, false
	body.Anchored = true
	body.CFrame = where
	body.Parent = model
	model.PrimaryPart = body
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Mesh", mesh)
	model:SetAttribute("Scale", scale)
	model:SetAttribute("Free", false)
	model.Parent = Ward.room().Things
	local thing: Thing = { model = model, body = body, kind = kind, scale = scale, restAt = workspace:GetServerTimeNow() }
	things[model] = thing
	return thing
end

-- Out of any hand or flight, down at `where`.
function Carry.place(thing: Thing, where: CFrame, free: boolean)
	if thing.weld then
		thing.weld:Destroy()
		thing.weld = nil
	end
	local holder = thing.holder
	if holder then
		holder:SetAttribute("Holding", nil)
		holder:SetAttribute("HoldKind", nil)
		thing.holder = nil
		setSpeed(holder)
	end
	thing.flight, thing.swing = nil, nil
	thing.restAt = workspace:GetServerTimeNow()
	thing.body.Anchored = true
	thing.body.CFrame = where
	thing.model:SetAttribute("FlightAt", nil)
	thing.model:SetAttribute("FlightFor", nil)
	thing.model:SetAttribute("Free", free)
end

function Carry.remove(thing: Thing)
	Carry.place(thing, thing.body.CFrame, false)
	things[thing.model] = nil
	thing.model:Destroy()
end

function Carry.clear()
	for _, thing in table.clone(things) do
		Carry.remove(thing)
	end
end

function Carry.find(name: string?): Thing?
	for model, thing in things do
		if model.Name == name then
			return thing
		end
	end
	return nil
end

function Carry.heldBy(player: Player): Thing?
	return Carry.find(player:GetAttribute("Holding") :: string?)
end

function Carry.hold(thing: Thing, player: Player, root: BasePart)
	Carry.place(thing, root.CFrame * HOLD_OFFSET, false)
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, thing.body
	weld.C0 = HOLD_OFFSET
	weld.Parent = thing.body
	thing.weld, thing.holder = weld, player
	thing.body.Anchored = false
	player:SetAttribute("ThrowStyle", ThrowRules.styles[random:NextInteger(1, #ThrowRules.styles)])
	player:SetAttribute("SwingAt", nil)
	player:SetAttribute("HoldKind", thing.kind)
	player:SetAttribute("Holding", thing.model.Name)
	setSpeed(player)
end

-- Where it is right now, in the air or still rolling.
function Carry.positionOf(thing: Thing): Vector3
	local flight = thing.flight
	return if flight
		then Tumble.at(flight.path, workspace:GetServerTimeNow() - flight.startedAt).Position
		else thing.body.Position
end

local function fly(thing: Thing, start: Tumble.Start, thrower: Player, friend: Player?, bounced: boolean)
	local now = workspace:GetServerTimeNow()
	start.scale = thing.scale
	local path = Tumble.run(start, Ward.world(now))
	Carry.place(thing, start.cframe, false)
	thing.flight = { path = path, startedAt = now, thrower = thrower, friend = friend, bounced = bounced, nextHit = 1, landed = false }
	local model = thing.model
	model:SetAttribute("FlightFrom", start.cframe)
	model:SetAttribute("FlightVelocity", start.velocity)
	model:SetAttribute("FlightSpin", start.spin)
	model:SetAttribute("FlightRest", path.frames[#path.frames])
	model:SetAttribute("FlightFor", if friend then friend.UserId else nil)
	model:SetAttribute("FlightAt", now)
end

-- The body swings first; the thing leaves the hands a moment later, in release().
local function onThrow(player: Player, payload: any)
	local root, thing, facing = Ward.rootOf(player), Carry.heldBy(player), ThrowRules.flat(payload.facing)
	if not root or not thing or not facing or thing.swing then
		return
	end
	local style = player:GetAttribute("ThrowStyle") :: ThrowRules.Style
	local windup = Tuning.Throw.styles[style].windup
	local headStart = math.clamp(player:GetNetworkPing() * 2, 0, MAX_HEAD_START)
	local releaseAt = workspace:GetServerTimeNow() + windup - headStart
	local plan = Ward.plan(player, root, facing, style, releaseAt)
	thing.swing = { player = player, style = style, facing = facing, plan = plan, releaseAt = releaseAt }
	player:SetAttribute("SwingAt", releaseAt - windup)
end

local function release(thing: Thing, swing: Swing, root: BasePart)
	local plan, style = swing.plan, swing.style
	local from = Ward.releasePoint(root, swing.facing, style)
	local velocity = ThrowRules.aim(from, plan.place, plan.seconds)
	local target = plan.target
	local friend = if target and target.isFriend then target.key :: Player else nil
	local way = ThrowRules.flat(velocity) or swing.facing
	fly(thing, {
		cframe = CFrame.lookAlong(from, way),
		velocity = velocity,
		spin = ThrowRules.spin(way, style, plan.seconds, friend ~= nil, luck()),
	}, swing.player, friend, false)
end

local function touching(position: Vector3, thrower: Player): (Player?, BasePart?)
	local best: Player?, bestRoot: BasePart?, bestDistance = nil, nil, math.huge
	if position.Y > Tuning.Throw.catchHeight then
		return nil, nil
	end
	for _, player in Players:GetPlayers() do
		local root = player ~= thrower and Ward.rootOf(player)
		if root then
			local distance = ((root.Position - position) * Vector3.new(1, 0, 1)).Magnitude
			local reach = if player:GetAttribute("Holding") then BONK_REACH else Tuning.Throw.catchRadius
			if distance <= reach and distance < bestDistance then
				best, bestRoot, bestDistance = player, root, distance
			end
		end
	end
	return best, bestRoot
end

-- Into somebody's hands or against somebody's full hands.
local function meet(thing: Thing, flight: Flight, at: CFrame): boolean
	local player, root = touching(at.Position, flight.thrower)
	if not player or not root then
		return false
	end
	if not player:GetAttribute("Holding") then
		Carry.hold(thing, player, root)
		player:SetAttribute("CaughtAt", workspace:GetServerTimeNow())
		Carry.on.effect("Catch", at.Position, 0)
		return true
	end
	Carry.on.effect("Bonk", at.Position, 0)
	local back = ThrowRules.flat(at.Position - root.Position) or Vector3.zAxis
	fly(thing, { cframe = at, velocity = back * 3 + Vector3.new(0, 12, 0), spin = luck() * 9 }, flight.thrower, nil, true)
	return true
end

local function stepFlight(thing: Thing, flight: Flight, now: number)
	local path, time = flight.path, now - flight.startedAt
	local at = Tumble.at(path, time)
	if Carry.on.moved(thing, at.Position) then
		return
	end
	local hit = path.hits[flight.nextHit]
	while hit and hit.at <= time do
		flight.nextHit += 1
		local bed = tonumber(hit.on:match("^Bed(%d)"))
		if not flight.landed and (bed or hit.on == "Floor") then
			flight.landed = true
			if Carry.on.landed(thing, bed, flight.thrower) then
				return
			end
			thing.model:SetAttribute("Free", true) -- may be picked up while it still rolls
		end
		hit = path.hits[flight.nextHit]
	end
	if not flight.landed and not flight.bounced and meet(thing, flight, at) then
		return
	end
	if time >= path.seconds then
		Carry.place(thing, path.frames[#path.frames], true)
	end
end

function Carry.step(now: number)
	for _, thing in table.clone(things) do
		local holder, flight, swing = thing.holder, thing.flight, thing.swing
		if holder then
			local root = Ward.rootOf(holder)
			if not root then -- left the game or fell over
				local at = Ward.clamp(thing.body.Position)
				Carry.place(thing, CFrame.new(at.X, 0.95 * thing.scale, at.Z), true)
			elseif swing and now >= swing.releaseAt then
				release(thing, swing, root)
			else
				Carry.on.moved(thing, root.Position)
			end
		elseif flight then
			stepFlight(thing, flight, now)
		end
	end
end

function Carry.start()
	Net.onServer("Throw", onThrow)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			setSpeed(player)
		end)
	end)
end

return Carry
