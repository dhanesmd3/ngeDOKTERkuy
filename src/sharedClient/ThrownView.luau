--!strict
-- How thrown things look on this screen: between the hands, in the air, bouncing. The server only says where a
-- throw starts and where it ends; everything between is worked out here with the same math.
-- `field` is the place they are thrown in: floorY, rootOf, world and isBed, like PracticeField.
-- Docs: docs/01-Desain/Lobby.md §6.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Style = require(ReplicatedStorage.SharedClient.UI.Style)
local ThrowPoses = require(ReplicatedStorage.SharedClient.ThrowPoses)
local Tumble = require(ReplicatedStorage.SharedClient.Tumble)

local BLEND = 0.12 -- seconds to get from the hands into the flight, and back into hands
local SPRING, CALM = 420, 20 -- squash and stretch
local DUST_SPEED = 7
local DUST = 7
local REACH_SECONDS = 0.55 -- a friend puts out the arms this long before it arrives

type View = {
	meshes: { [BasePart]: Vector3 }, -- with their normal size
	trail: Trail,
	shadow: Part,
	last: CFrame,
	blendFrom: CFrame,
	blendAt: number,
	flightAt: number?,
	path: Tumble.Path?,
	nextHit: number,
	holder: Instance?,
	stretch: number,
	push: number,
	stretched: boolean,
	sway: Vector3,
	swaySpeed: Vector3,
	speed: Vector3?,
}

local ThrownView = {}

local views: { [Model]: View } = {}

local function viewOf(doll: any): View
	if views[doll] then
		return views[doll]
	end
	local body = doll.Body :: BasePart
	local meshes: { [BasePart]: Vector3 } = {}
	for _, part in doll:GetChildren() do
		if part:IsA("MeshPart") and part.Transparency < 1 then
			meshes[part] = part.Size
		end
	end
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(0, 0.9, 0), Vector3.new(0, -0.3, 0)
	top.Parent, bottom.Parent = body, body
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Lifetime = 0.18
	trail.Color = ColorSequence.new(Style.color.paper)
	trail.Transparency = NumberSequence.new(0.45, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Enabled = false
	trail.Parent = body
	local shadow = Instance.new("Part") -- on the floor below, so the height can be read
	shadow.Shape = Enum.PartType.Cylinder
	shadow.Color = Style.color.ink
	shadow.Material = Enum.Material.SmoothPlastic
	shadow.Transparency = 0.6
	shadow.Anchored = true
	shadow.CanCollide, shadow.CanTouch, shadow.CanQuery, shadow.CastShadow = false, false, false, false
	local view: View = {
		meshes = meshes,
		trail = trail,
		shadow = shadow,
		last = body.CFrame,
		blendFrom = body.CFrame,
		blendAt = 0,
		nextHit = 1,
		stretch = 1,
		push = 0,
		stretched = false,
		sway = Vector3.zero,
		swaySpeed = Vector3.zero,
	}
	views[doll] = view
	return view
end

local function dust(position: Vector3, amount: number)
	for index = 1, DUST do
		local puff = Instance.new("Part")
		puff.Shape = Enum.PartType.Ball
		puff.Size = Vector3.one * (0.3 + (index % 3) * 0.12) * amount
		puff.Color = Style.color.paper
		puff.Material = Enum.Material.SmoothPlastic
		puff.Transparency = 0.25
		puff.Anchored = true
		puff.CanCollide, puff.CanTouch, puff.CanQuery, puff.CastShadow = false, false, false, false
		puff.Position = position
		puff.Parent = workspace
		local turn = index / DUST * 2 * math.pi
		local out = Vector3.new(math.cos(turn), 0.35, math.sin(turn)) * (1 + (index % 3) * 0.35) * amount
		TweenService:Create(puff, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = position + out,
			Transparency = 1,
			Size = Vector3.one * 0.1,
		}):Play()
		task.delay(0.45, puff.Destroy, puff)
	end
end

-- Between the two hands, turning with the arms and swaying when the doctor starts, stops or turns.
local function carry(doll: any, view: View, character: any, root: BasePart, now: number, dt: number)
	local weld = doll.Body:FindFirstChildOfClass("Weld")
	local torso, left, right = character:FindFirstChild("UpperTorso"), character:FindFirstChild("LeftHand"), character:FindFirstChild("RightHand")
	if not weld or not torso or not left or not right then
		return -- an R6 avatar: it stays in front of the chest
	end
	local shoulders = Vector3.new(0, torso.Size.Y * 0.35, 0)
	local hands = torso.CFrame:PointToObjectSpace((left.Position + right.Position) / 2) - shoulders
	local pitch = math.atan2(hands.Y, -hands.Z)
	if pitch < -2 then
		pitch += 2 * math.pi -- behind the head
	end
	local speed = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity * Vector3.new(1, 0, 1))
	local jolt = speed - (view.speed or speed)
	view.speed = speed
	view.swaySpeed += (-view.sway * 130 - view.swaySpeed * 9) * dt + Vector3.new(jolt.Z, 0, -jolt.X) * 0.2
	view.sway += view.swaySpeed * dt
	local goal = torso.CFrame
		* CFrame.new(shoulders + hands + hands.Unit * 0.45 * (doll:GetAttribute("Scale") or 1))
		* CFrame.Angles(pitch * 0.9, 0, 0)
		* CFrame.Angles(math.clamp(view.sway.X, -0.6, 0.6), 0, math.clamp(view.sway.Z, -0.6, 0.6))
	local share = math.clamp((now - view.blendAt) / BLEND, 0, 1)
	weld.C0 = root.CFrame:ToObjectSpace(view.blendFrom:Lerp(goal, share))
end

local function fly(field: any, doll: any, view: View, startedAt: number, now: number)
	if view.flightAt ~= startedAt then
		view.flightAt = startedAt
		view.blendFrom, view.blendAt = view.last, now
		view.nextHit = 1
		view.push += 5
		view.path = Tumble.run({
			cframe = doll:GetAttribute("FlightFrom"),
			velocity = doll:GetAttribute("FlightVelocity"),
			spin = doll:GetAttribute("FlightSpin"),
			scale = doll:GetAttribute("Scale"),
		}, field.world(startedAt))
	end
	local path = view.path :: Tumble.Path
	local time = math.max(0, now - startedAt)
	local where = Tumble.at(path, time)
	local hit = path.hits[view.nextHit]
	while hit and hit.at <= time do
		view.nextHit += 1
		view.push -= math.min(hit.speed * 0.7, 12)
		if hit.speed > DUST_SPEED and not field.isBed(hit.on) then
			dust(hit.position, math.clamp(hit.speed / 18, 0.5, 1.2))
		end
		hit = path.hits[view.nextHit]
	end
	-- Another processor may round a little differently; end exactly where the server says.
	local first = path.hits[1]
	if first and time > first.at then
		local share = math.clamp((time - first.at) / math.max(path.seconds - first.at, 0.1), 0, 1)
		local error_ = path.frames[#path.frames]:ToObjectSpace(doll:GetAttribute("FlightRest"))
		where *= CFrame.identity:Lerp(error_, share)
	end
	view.trail.Enabled = first == nil or time < first.at
	local floor = field.floorY()
	local wide = math.clamp(2 - (where.Y - floor) * 0.12, 0.8, 2)
	view.shadow.Size = Vector3.new(0.04, wide, wide)
	view.shadow.CFrame = CFrame.new(where.X, floor + 0.04, where.Z) * CFrame.Angles(0, 0, math.pi / 2)
	doll.Body.CFrame = view.blendFrom:Lerp(where, math.clamp((now - view.blendAt) / BLEND, 0, 1))
end

local function squash(view: View, dt: number)
	view.push += ((1 - view.stretch) * SPRING - view.push * CALM) * dt
	view.stretch = math.clamp(view.stretch + view.push * dt, 0.6, 1.35)
	local stretched = math.abs(view.stretch - 1) > 0.004
	if stretched or view.stretched then
		local tall = if stretched then view.stretch else 1
		local wide = 1 / math.sqrt(tall)
		for part, size in view.meshes do
			part.Size = size * Vector3.new(wide, tall, wide)
		end
	end
	view.stretched = stretched
end

-- Every frame, after the doctors moved. `holders`: doll name to the person who holds it.
function ThrownView.step(field: any, dolls: { any }, holders: { [string]: any }, now: number, dt: number)
	dt = math.min(dt, 1 / 30)
	for _, doll in dolls do
		local view = viewOf(doll)
		local holder = holders[doll.Name]
		local root = holder and field.rootOf(holder)
		local startedAt = doll:GetAttribute("FlightAt")
		if holder ~= view.holder then
			view.holder = holder
			if holder then
				view.blendFrom, view.blendAt = view.last, now
				view.push -= 7
				view.sway, view.swaySpeed, view.speed = Vector3.zero, Vector3.zero, nil
			end
		end
		if root then
			view.trail.Enabled = false
			carry(doll, view, root.Parent, root, now, dt)
		elseif startedAt then
			fly(field, doll, view, startedAt, now)
		else
			view.trail.Enabled = false
			if view.flightAt then
				view.flightAt, view.path = nil, nil
				if (doll.Body.Position - view.last.Position).Magnitude > 2 then
					view.push -= 9 -- pops up in its own bed again
				end
			end
		end
		view.shadow.Parent = if startedAt and not root then workspace else nil
		view.last = doll.Body.CFrame
		squash(view, dt / 2)
		squash(view, dt / 2)
	end
end

-- What a doctor's body should be doing now, and how fast it follows. `swingAt`: start of that doctor's last throw.
function ThrownView.pose(field: any, person: any, dolls: { any }, swingAt: number?, now: number): (ThrowPoses.Pose, number)
	local style = person:GetAttribute("ThrowStyle")
	if style and swingAt and now - swingAt < ThrowPoses.swingSeconds(style) then
		return ThrowPoses.swing(style, now - swingAt), 60
	end
	if person:GetAttribute("Holding") then
		local caughtAt = person:GetAttribute("CaughtAt")
		if caughtAt and now - caughtAt < ThrowPoses.catchSeconds then
			return ThrowPoses.caught(now - caughtAt), 60
		end
		return ThrowPoses.carry, 16
	end
	for _, doll in dolls do
		if doll:GetAttribute("FlightAt") and doll:GetAttribute("FlightFor") == person.UserId then
			local root = field.rootOf(person)
			local way = doll:GetAttribute("FlightVelocity") * Vector3.new(1, 0, 1)
			local left = if root then (root.Position - doll.Body.Position):Dot(way.Unit) / way.Magnitude else -1
			if left > -0.1 and left < REACH_SECONDS then
				return ThrowPoses.reach, 16
			end
		end
	end
	return ThrowPoses.none, 9
end

return ThrownView
