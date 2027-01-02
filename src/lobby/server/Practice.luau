--!strict
-- The throwing corner: grab a doll, throw it to a friend or onto a bed. No Coins, so nobody camps here.
-- Docs: docs/01-Desain/Lobby.md §6. The Hospital gets its own Carry and Throw (task A-03); both use
-- ThrowRules, so a throw feels the same in both places.
-- Clients see: Player.Holding (doll name), ThrowStyle, SwingAt and CaughtAt; on each doll Free, FlightFrom,
-- FlightVelocity, FlightSpin, FlightRest, FlightFor (UserId of the friend it goes to) and FlightAt;
-- on the corner Catches (in a row) and the last Moment, MomentPosition, MomentAt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local PracticeField = require(ReplicatedStorage.Lobby.PracticeField)
local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local Tumble = require(ReplicatedStorage.SharedClient.Tumble)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

type Flight = {
	path: Tumble.Path,
	startedAt: number,
	thrower: Player,
	bounced: boolean, -- off somebody with full hands
	nextHit: number,
	bedAt: number?, -- lies on a bed since
	dropped: boolean, -- touched the floor
}
type Swing = { player: Player, style: ThrowRules.Style, facing: Vector3, plan: PracticeField.Plan, releaseAt: number }
type Doll = {
	model: Model,
	body: BasePart,
	home: CFrame,
	weld: Weld?,
	holder: Player?,
	swing: Swing?, -- on its way out of the hands
	flight: Flight?,
	droppedAt: number?, -- lies on the floor since
}

local HOLD_OFFSET = CFrame.new(0, 0.3, -1.7) -- in front of the chest
local BONK_REACH = 1.6
local BOUNCE_STUDS = 3
local BOUNCE_LIFT = 12
local BOUNCE_SPIN = 9
local MAX_HEAD_START = 0.2 -- seconds of network delay taken off the windup

local Practice = {}

local corner: any
local dolls: { Doll } = {}
local random = Random.new()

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
	doll.swing = nil
	doll.droppedAt = nil
	doll.body.Anchored = true
	doll.body.CFrame = where
	doll.model:SetAttribute("FlightAt", nil)
	doll.model:SetAttribute("FlightFor", nil)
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
	-- Known before the throw, so the preview shows the right arc.
	player:SetAttribute("ThrowStyle", ThrowRules.styles[random:NextInteger(1, #ThrowRules.styles)])
	player:SetAttribute("SwingAt", nil)
	player:SetAttribute("Holding", doll.model.Name)
end

-- Where the doll is right now, in the air or still rolling.
local function positionOf(doll: Doll, now: number): Vector3
	local flight = doll.flight
	return if flight then Tumble.at(flight.path, now - flight.startedAt).Position else doll.body.Position
end

local function fly(doll: Doll, start: Tumble.Start, thrower: Player, friend: Player?, bounced: boolean)
	local now = workspace:GetServerTimeNow()
	local path = Tumble.run(start, PracticeField.world(now))
	place(doll, start.cframe, false)
	doll.flight = {
		path = path,
		startedAt = now,
		thrower = thrower,
		bounced = bounced,
		nextHit = 1,
		dropped = false,
	}
	local model = doll.model
	model:SetAttribute("FlightFrom", start.cframe)
	model:SetAttribute("FlightVelocity", start.velocity)
	model:SetAttribute("FlightSpin", start.spin)
	model:SetAttribute("FlightRest", path.frames[#path.frames])
	model:SetAttribute("FlightFor", if friend then friend.UserId else nil)
	model:SetAttribute("FlightAt", now)
end

local function luck(): Vector3
	return Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1))
end

local function onAct(player: Player, payload: any)
	local root = PracticeField.rootOf(player)
	if not root or dollOf(player) then
		return
	end
	for _, doll in dolls do
		if doll.model.Name == payload.targetId and doll.model:GetAttribute("Free") then
			if (positionOf(doll, workspace:GetServerTimeNow()) - root.Position).Magnitude <= Tuning.Reach.serverPickup then
				hold(doll, player, root)
			end
			return
		end
	end
end

-- The body swings first; the doll leaves the hands a moment later, in release().
local function onThrow(player: Player, payload: any)
	local root = PracticeField.rootOf(player)
	local doll = dollOf(player)
	local facing = ThrowRules.flat(payload.facing)
	if not root or not doll or not facing or doll.swing then
		return
	end
	local style = player:GetAttribute("ThrowStyle") :: ThrowRules.Style
	local windup = Tuning.Throw.styles[style].windup
	-- The thrower's screen already started swinging, so the trip to the server and back counts as windup.
	local headStart = math.clamp(player:GetNetworkPing() * 2, 0, MAX_HEAD_START)
	local releaseAt = workspace:GetServerTimeNow() + windup - headStart
	doll.swing = {
		player = player,
		style = style,
		facing = facing,
		plan = PracticeField.plan(player, root, facing, style, releaseAt),
		releaseAt = releaseAt,
	}
	player:SetAttribute("SwingAt", releaseAt - windup)
end

-- Goes where it was aimed when the button was pressed, from where the thrower is now.
local function release(doll: Doll, swing: Swing)
	local root = PracticeField.rootOf(swing.player) :: BasePart
	local plan, style = swing.plan, swing.style
	local from = PracticeField.releasePoint(root, swing.facing, style)
	local velocity = ThrowRules.aim(from, plan.place, plan.seconds)
	local target = plan.target
	local friend = if target and target.isFriend then target.key :: Player else nil
	local way = ThrowRules.flat(velocity) or swing.facing
	fly(doll, {
		cframe = CFrame.lookAlong(from, way),
		velocity = velocity,
		spin = ThrowRules.spin(way, style, plan.seconds, friend ~= nil, luck()),
	}, swing.player, friend, false)
end

-- The closest player the doll touches right now. Ties go to the smallest UserId.
local function touching(position: Vector3, thrower: Player): (Player?, BasePart?)
	local best: Player?, bestRoot: BasePart?, bestDistance = nil, nil, math.huge
	if position.Y - PracticeField.floorY() > Tuning.Throw.catchHeight then
		return nil, nil
	end
	for _, player in PracticeField.people() do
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

-- Returns true when the flight ended in somebody's hands or on somebody's head.
local function meet(doll: Doll, flight: Flight, at: CFrame): boolean
	local player, root = touching(at.Position, flight.thrower)
	if not player or not root then
		return false
	end
	if not player:GetAttribute("Holding") then
		hold(doll, player, root)
		player:SetAttribute("CaughtAt", workspace:GetServerTimeNow())
		corner:SetAttribute("Catches", corner:GetAttribute("Catches") + 1)
		moment("Catch", at.Position)
		return true
	end
	moment("Bonk", at.Position)
	local back = ThrowRules.flat(at.Position - root.Position) or Vector3.zAxis
	fly(doll, {
		cframe = at,
		velocity = back * BOUNCE_STUDS + Vector3.new(0, BOUNCE_LIFT, 0),
		spin = luck() * BOUNCE_SPIN,
	}, flight.thrower, nil, true)
	return true
end

local function stepFlight(doll: Doll, flight: Flight, now: number)
	local path, time = flight.path, now - flight.startedAt
	local hit = path.hits[flight.nextHit]
	while hit and hit.at <= time do
		flight.nextHit += 1
		if PracticeField.isBed(hit.on) and not flight.bedAt and not flight.dropped then
			flight.bedAt = now
			moment("Bed", hit.position)
		elseif hit.on == "Floor" and not flight.bedAt and not flight.dropped then
			flight.dropped = true
			corner:SetAttribute("Catches", 0)
			moment("Drop", hit.position)
			doll.model:SetAttribute("Free", true) -- may be picked up while it still rolls
		end
		hit = path.hits[flight.nextHit]
	end
	if flight.bedAt then
		if now - flight.bedAt > Tuning.Practice.bedRestSeconds then
			goHome(doll)
		end
	elseif not flight.dropped and not flight.bounced and meet(doll, flight, Tumble.at(path, time)) then
		return
	elseif time >= path.seconds then
		if path.on ~= "Floor" then
			goHome(doll) -- on a bed or on the rack
		else
			place(doll, path.frames[#path.frames], true)
			doll.droppedAt = now
		end
	end
end

local function step()
	local now = workspace:GetServerTimeNow()
	for _, doll in dolls do
		if doll.holder then
			if not PracticeField.rootOf(doll.holder) then
				goHome(doll) -- left the corner, the game, or fell over
			elseif doll.swing and now >= doll.swing.releaseAt then
				release(doll, doll.swing)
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
