--!strict
-- How a thrown doll or item flies, bounces, tumbles and comes to rest. Pure math without Roblox
-- physics, so the server decides where it ends and every screen shows the same fall.
-- Docs: docs/01-Desain/Gameplay-Inti.md §3. Numbers: Tuning.Throw.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tuning = require(ReplicatedStorage.Shared.Tuning)

export type Box = {
	name: string,
	cframe: CFrame,
	size: Vector3,
	soft: boolean, -- a mattress: swallows speed
	offset: ((seconds: number) -> Vector3)?, -- a box that moves, seconds after the throw
}
export type World = { floor: number, low: Vector3, high: Vector3, boxes: { Box } }
-- spin: world axis, radians per second. scale: 1 = a practice doll.
export type Start = { cframe: CFrame, velocity: Vector3, spin: Vector3, scale: number? }
export type Hit = { at: number, speed: number, position: Vector3, on: string } -- on: "Floor", "Wall" or a box name
export type Path = { frames: { CFrame }, hits: { Hit }, seconds: number, on: string }

local STEP = 1 / 120
local FRAME_STEPS = 2 -- keep every second step: 60 frames per second
local REST_SECONDS = 0.12

-- A doll 2.8 studs tall: big head, round belly, two feet, two hands, measured from its mass middle.
local MIDDLE = Vector3.new(0, 0.45, 0)
local BALLS = {
	{ at = Vector3.new(0, 0.75, 0), radius = 0.68 },
	{ at = Vector3.new(0, -0.45, 0), radius = 0.55 },
	{ at = Vector3.new(0.35, -0.95, -0.25), radius = 0.32 },
	{ at = Vector3.new(-0.35, -0.95, -0.25), radius = 0.32 },
	{ at = Vector3.new(0.75, 0, -0.1), radius = 0.2 },
	{ at = Vector3.new(-0.75, 0, -0.1), radius = 0.2 },
}
local REACH = 1.45 -- nothing of the doll is farther from its mass middle
local EASE = Vector3.new(1.27, 3, 1.19) -- how easily it turns around each of its own axes

type Touch = { normal: Vector3, depth: number, on: string, soft: boolean, moving: Vector3 }

local Tumble = {}

local function touchBox(box: Box, center: Vector3, radius: number, where: CFrame, moving: Vector3): Touch?
	local half = box.size / 2
	local near = where:PointToObjectSpace(center)
	local closest = Vector3.new(
		math.clamp(near.X, -half.X, half.X),
		math.clamp(near.Y, -half.Y, half.Y),
		math.clamp(near.Z, -half.Z, half.Z)
	)
	local gap = near - closest
	local distance = gap.Magnitude
	if distance >= radius then
		return nil
	end
	local normal: Vector3
	local depth: number
	if distance > 0.001 then
		normal, depth = gap / distance, radius - distance
	else -- the middle is inside: leave through the closest side
		local out = half - near:Abs()
		if out.Y <= out.X and out.Y <= out.Z then
			normal, depth = Vector3.new(0, if near.Y < 0 then -1 else 1, 0), out.Y + radius
		elseif out.X <= out.Z then
			normal, depth = Vector3.new(if near.X < 0 then -1 else 1, 0, 0), out.X + radius
		else
			normal, depth = Vector3.new(0, 0, if near.Z < 0 then -1 else 1), out.Z + radius
		end
	end
	return { normal = where:VectorToWorldSpace(normal), depth = depth, on = box.name, soft = box.soft, moving = moving }
end

-- The whole way of one throw, from the hand until it lies still.
function Tumble.run(start: Start, world: World, limit: number?): Path
	local gravity, fall = Tuning.Throw.gravity, Tuning.Throw.fall
	local turn = start.cframe.Rotation
	local scale = start.scale or 1
	local heart, reach, ease = MIDDLE * scale, REACH * scale, EASE / (scale * scale)
	local middle = start.cframe * heart
	local velocity, spin = start.velocity, start.spin
	local frames: { CFrame }, hits: { Hit } = { start.cframe }, {}
	local still, on = 0, "Floor"
	local lastHit: { [string]: number } = {}
	local steps = math.ceil((limit or fall.maxSeconds) / STEP)

	for step = 1, steps do
		local time = step * STEP
		middle += velocity * STEP - Vector3.new(0, gravity * STEP * STEP / 2, 0)
		velocity -= Vector3.new(0, gravity * STEP, 0)
		local rate = spin.Magnitude
		if rate > 0.001 then
			turn = (CFrame.fromAxisAngle(spin / rate, rate * STEP) * turn):Orthonormalize()
		end

		local near: { { box: Box, where: CFrame, moving: Vector3 } } = {}
		for _, box in world.boxes do
			local where, moving = box.cframe, Vector3.zero
			if box.offset then
				local now = box.offset(time)
				where, moving = where + now, (now - box.offset(time - STEP)) / STEP
			end
			if (middle - where.Position).Magnitude < box.size.Magnitude / 2 + reach then
				table.insert(near, { box = box, where = where, moving = moving })
			end
		end

		local touched, soft, carried = false, false, Vector3.zero
		local push = Vector3.zero
		for _, ball in BALLS do
			local center, radius = middle + turn * (ball.at * scale), ball.radius * scale
			local touches: { Touch } = {}
			local function plane(normal: Vector3, depth: number, name: string)
				if depth > 0 then
					table.insert(touches, { normal = normal, depth = depth, on = name, soft = false, moving = Vector3.zero })
				end
			end
			plane(Vector3.yAxis, world.floor + radius - center.Y, "Floor")
			plane(Vector3.xAxis, world.low.X + radius - center.X, "Wall")
			plane(-Vector3.xAxis, center.X + radius - world.high.X, "Wall")
			plane(Vector3.zAxis, world.low.Z + radius - center.Z, "Wall")
			plane(-Vector3.zAxis, center.Z + radius - world.high.Z, "Wall")
			for _, thing in near do
				local touch = touchBox(thing.box, center, radius, thing.where, thing.moving)
				if touch then
					table.insert(touches, touch)
				end
			end
			for _, touch in touches do
				local normal = touch.normal
				local arm = center - normal * radius - middle
				local speed = velocity + spin:Cross(arm) - touch.moving
				local into = -speed:Dot(normal)
				touched = true
				soft = soft or touch.soft
				if normal.Y > 0.5 then
					on, carried = touch.on, touch.moving
				end
				if touch.depth > push.Magnitude then
					push = normal * touch.depth
				end
				if into > 0 then
					local function resist(direction: Vector3): (number, Vector3)
						local twist = turn:VectorToObjectSpace(arm:Cross(direction)) * ease
						local world_ = turn:VectorToWorldSpace(twist)
						return 1 + world_:Cross(arm):Dot(direction), world_
					end
					local weight, twist = resist(normal)
					local bounce = if into > fall.stickSpeed then (if touch.soft then fall.softBounce else fall.bounce) else 0
					local kick = (1 + bounce) * into / weight
					velocity += normal * kick
					spin += twist * kick
					local slide = speed + normal * into
					if slide.Magnitude > 0.01 then
						local against = -slide.Unit
						local slideWeight, slideTwist = resist(against)
						local grip = math.min(fall.friction * kick, slide.Magnitude / slideWeight)
						velocity += against * grip
						spin += slideTwist * grip
					end
					if into > fall.stickSpeed and time - (lastHit[touch.on] or -1) > 0.1 then
						lastHit[touch.on] = time
						local keep = if touch.soft then fall.softKeep else fall.keep -- it is a soft toy, not a ball
						local own = velocity - touch.moving
						velocity = touch.moving + Vector3.new(own.X * keep, own.Y, own.Z * keep)
						spin *= keep
						table.insert(hits, { at = time, speed = into, position = center - normal * radius, on = touch.on })
					end
				end
			end
		end
		if touched then
			middle += push * 0.5
			spin *= math.exp(-STEP * fall.spinLoss)
			local calm = math.exp(-STEP * (if soft then fall.softLoss else fall.slideLoss))
			local own = velocity - carried
			velocity = carried + Vector3.new(own.X * calm, own.Y, own.Z * calm)
			still = if own.Magnitude < 0.7 and spin.Magnitude < 0.8 then still + STEP else 0
		else
			still = 0
		end
		if step % FRAME_STEPS == 0 then
			table.insert(frames, turn + middle - turn * heart)
		end
		if still > REST_SECONDS and carried.Magnitude == 0 then
			break
		end
	end
	return { frames = frames, hits = hits, seconds = (#frames - 1) * STEP * FRAME_STEPS, on = on }
end

-- Where it is `seconds` after the throw.
function Tumble.at(path: Path, seconds: number): CFrame
	local place = math.clamp(seconds / (STEP * FRAME_STEPS), 0, #path.frames - 1)
	local index = math.min(math.floor(place), #path.frames - 2)
	if index < 0 then
		return path.frames[1]
	end
	return path.frames[index + 1]:Lerp(path.frames[index + 2], place - index)
end

return Tumble
