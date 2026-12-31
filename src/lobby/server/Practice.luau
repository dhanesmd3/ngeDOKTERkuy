--!strict
-- The throwing corner: grab a doll, throw it to a friend or onto a bed. No Coins, so nobody camps here.
-- Docs: docs/01-Desain/Lobby.md §6. The Hospital gets its own Carry and Throw (task A-03); both use
-- ThrowRules, so a throw feels the same in both places.
-- Clients see: Player.Holding (doll name); on each doll Free, FlightFrom, FlightVelocity, FlightAt;
-- on the corner Catches (in a row) and the last Moment, MomentPosition, MomentAt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local PracticeField = require(ReplicatedStorage.Lobby.PracticeField)
local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

type Flight = {
	from: Vector3,
	velocity: Vector3,
	startedAt: number,
	seconds: number,
	thrower: Player,
	bed: boolean, -- arrives on a bed
	bounced: boolean,
}
type Doll = {
	model: Model,
	body: BasePart,
	home: CFrame,
	weld: Weld?,
	holder: Player?,
	flight: Flight?,
	droppedAt: number?, -- lies on the floor since
}

local HOLD_OFFSET = CFrame.new(0, 0.3, -1.7) -- in front of the chest
local DOLL_BOTTOM = 0.7 -- from the middle of the body to the floor
local BONK_REACH = 1.6
local BOUNCE_STUDS = 3
local BOUNCE_LIFT = 12

local Practice = {}

local corner: any
local dolls: { Doll } = {}

local function dollOf(player: Player): Doll?
	for _, doll in dolls do
		if doll.holder == player then
			return doll
		end
	end
	return nil
end

local function moment(kind: string, position: Vector3)
	corner:SetAttribute("Moment", kind)
	corner:SetAttribute("MomentPosition", position)
	corner:SetAttribute("MomentAt", workspace:GetServerTimeNow())
end

-- Takes the doll out of any hand or flight and puts it down at `where`.
local function place(doll: Doll, where: CFrame, free: boolean)
	if doll.weld then
		doll.weld:Destroy()
		doll.weld = nil
	end
	if doll.holder then
		doll.holder:SetAttribute("Holding", nil)
		doll.holder = nil
	end
	doll.flight = nil
	doll.droppedAt = nil
	doll.body.Anchored = true
	doll.body.CFrame = where
	doll.model:SetAttribute("FlightAt", nil)
	doll.model:SetAttribute("Free", free)
end

local function goHome(doll: Doll)
	place(doll, doll.home, true)
end

local function hold(doll: Doll, player: Player, root: BasePart)
	place(doll, root.CFrame * HOLD_OFFSET, false)
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, doll.body
	weld.C0 = HOLD_OFFSET
	weld.Parent = doll.body
	doll.weld = weld
	doll.holder = player
	doll.body.Anchored = false
	player:SetAttribute("Holding", doll.model.Name)
end

local function fly(doll: Doll, flight: Flight)
	place(doll, CFrame.new(flight.from), false)
	doll.flight = flight
	doll.model:SetAttribute("FlightFrom", flight.from)
	doll.model:SetAttribute("FlightVelocity", flight.velocity)
	doll.model:SetAttribute("FlightAt", flight.startedAt)
end

-- Ends on the floor inside the fence, whatever the throw was.
local function flyToFloor(doll: Doll, thrower: Player, from: Vector3, velocity: Vector3, bounced: boolean)
	local floor = PracticeField.floorY() + DOLL_BOTTOM
	local seconds = ThrowRules.landSeconds(from, velocity, floor)
	local landing = PracticeField.clamp(ThrowRules.position(from, velocity, seconds))
	fly(doll, {
		from = from,
		velocity = ThrowRules.aim(from, landing, seconds),
		startedAt = workspace:GetServerTimeNow(),
		seconds = seconds,
		thrower = thrower,
		bed = false,
		bounced = bounced,
	})
end

local function onAct(player: Player, payload: any)
	local root = PracticeField.rootOf(player)
	if not root or dollOf(player) then
		return
	end
	for _, doll in dolls do
		if doll.model.Name == payload.targetId and not doll.holder and not doll.flight then
			if (doll.body.Position - root.Position).Magnitude <= Tuning.Reach.serverPickup then
				hold(doll, player, root)
			end
			return
		end
	end
end

local function onThrow(player: Player, payload: any)
	local root = PracticeField.rootOf(player)
	local doll = dollOf(player)
	local facing = ThrowRules.flat(payload.facing)
	if not root or not doll or not facing then
		return
	end
	local now = workspace:GetServerTimeNow()
	local from = PracticeField.clamp(PracticeField.releasePoint(root, facing))
	local target = ThrowRules.pick(from, facing, PracticeField.targets(player, now))
	if not target then
		flyToFloor(doll, player, from, ThrowRules.straight(facing, "item"), false)
		return
	end
	local seconds = ThrowRules.secondsTo("item", target.isFriend)
	local velocity = ThrowRules.aim(from, target.position, seconds)
	if target.isFriend then
		flyToFloor(doll, player, from, velocity, false) -- the catch happens on the way
	else
		fly(doll, {
			from = from,
			velocity = velocity,
			startedAt = now,
			seconds = seconds,
			thrower = player,
			bed = true,
			bounced = false,
		})
	end
end

-- The closest player the doll touches right now. Ties go to the smallest UserId.
local function touching(position: Vector3, thrower: Player): (Player?, BasePart?)
	local best: Player?, bestRoot: BasePart?, bestDistance = nil, nil, math.huge
	if position.Y - PracticeField.floorY() > Tuning.Throw.catchHeight then
		return nil, nil
	end
	for _, player in Players:GetPlayers() do
		local root = player ~= thrower and PracticeField.rootOf(player)
		if root then
			local distance = ((root.Position - position) * Vector3.new(1, 0, 1)).Magnitude
			local reach = if player:GetAttribute("Holding") then BONK_REACH else Tuning.Throw.catchRadius
			local closer = distance < bestDistance
				or (distance == bestDistance and best ~= nil and player.UserId < best.UserId)
			if distance <= reach and closer then
				best, bestRoot, bestDistance = player, root, distance
			end
		end
	end
	return best, bestRoot
end

local function stepFlight(doll: Doll, flight: Flight, now: number)
	local time = math.min(now - flight.startedAt, flight.seconds)
	local position = ThrowRules.position(flight.from, flight.velocity, time)
	if not flight.bounced then
		local player, root = touching(position, flight.thrower)
		if player and root then
			if not player:GetAttribute("Holding") then
				hold(doll, player, root)
				corner:SetAttribute("Catches", corner:GetAttribute("Catches") + 1)
				moment("Catch", position)
			else
				moment("Bonk", position)
				local back = ThrowRules.flat(-flight.velocity) or Vector3.zAxis
				flyToFloor(doll, flight.thrower, position, back * BOUNCE_STUDS + Vector3.new(0, BOUNCE_LIFT, 0), true)
			end
			return
		end
	end
	if time < flight.seconds then
		return
	end
	if flight.bed then
		moment("Bed", position)
		goHome(doll)
	else
		corner:SetAttribute("Catches", 0)
		moment("Drop", position)
		place(doll, CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)), true)
		doll.droppedAt = now
	end
end

local function step()
	local now = workspace:GetServerTimeNow()
	for _, doll in dolls do
		if doll.holder then
			if not PracticeField.rootOf(doll.holder) then
				goHome(doll) -- left the corner, the game, or fell over
			end
		elseif doll.flight then
			stepFlight(doll, doll.flight, now)
		elseif doll.droppedAt and now - doll.droppedAt > Tuning.Practice.dollIdleSeconds then
			goHome(doll)
		end
	end
end

local function prepare(model: Model)
	local body = (model :: any).Body :: BasePart
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.Massless = true
			if part ~= body then
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1 = body, part
				weld.Parent = part
				part.Anchored = false
			end
		end
	end
	model:SetAttribute("Free", true)
	table.insert(dolls, { model = model, body = body, home = body.CFrame })
end

function Practice.start()
	corner = workspace.Lobby.Practice
	corner:SetAttribute("Catches", 0)
	corner.MovingBed:SetAttribute("Home", corner.MovingBed.Base.Position)
	for _, model in corner.Dolls:GetChildren() do
		prepare(model)
	end
	Net.onServer("Act", onAct)
	Net.onServer("Throw", onThrow)
	RunService.Heartbeat:Connect(step)
end

return Practice
