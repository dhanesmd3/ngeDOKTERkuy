--!strict
-- The thrower's own screen: the dotted arc, the ring on the target, the glove above a friend, and the swing that
-- starts at once, before the server answers. `field` says where the throw goes (see PracticeField.plan).
-- Docs: docs/01-Desain/Kontrol-dan-Kamera.md §5.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icon = require("./UI/Icon")
local Net = require(ReplicatedStorage.Shared.Net)
local Pops = require("./Pops")
local Style = require("./UI/Style")
local ThrowRules = require("./ThrowRules")
local Tuning = require(ReplicatedStorage.Shared.Tuning)

local ARC_DOTS = 9
local STEP_SPEED = 9 -- a small step forward with an overhead throw

local ThrowAim = {}

function ThrowAim.start(field: any)
	local me = Players.LocalPlayer
	local ring = Pops.marker(Enum.PartType.Cylinder, Vector3.new(0.12, 4, 4), Style.color.primary)
	ring.Transparency = 0.35
	local dots: { Part } = {}
	for index = 1, ARC_DOTS do
		dots[index] = Pops.marker(Enum.PartType.Ball, Vector3.one * 0.35, Style.color.primary)
	end
	local glove = Instance.new("BillboardGui") -- above the friend who will catch
	glove.Size = UDim2.fromScale(1.6, 1.6)
	glove.StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0)
	glove.ResetOnSpawn = false
	Icon.new(glove, "hand", 0).root.Size = UDim2.fromScale(1, 1)
	glove.Parent = me:WaitForChild("PlayerGui")

	local swingAt: number? = nil
	local turning: { way: Vector3, endsAt: number, humanoid: Humanoid }? = nil

	local aim = {}

	function aim.swingAt(): number?
		return swingAt
	end

	function aim.isSwinging(now: number): boolean
		return swingAt ~= nil and now - swingAt < Tuning.Throw.styles[me:GetAttribute("ThrowStyle")].windup + 0.3
	end

	function aim.throw(root: BasePart, facing: Vector3)
		local now = workspace:GetServerTimeNow()
		local style = me:GetAttribute("ThrowStyle")
		local windup = Tuning.Throw.styles[style].windup
		local plan = field.plan(me, root, facing, style, now + windup)
		local way = ThrowRules.flat(plan.place - root.Position) or facing
		local humanoid = (root.Parent :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
		swingAt = now
		turning = { way = way, endsAt = now + windup + 0.15, humanoid = humanoid }
		if style == "Over" then
			task.delay(windup, function()
				root.AssemblyLinearVelocity += way * STEP_SPEED
			end)
		end
		Net.get("Throw"):FireServer({ facing = facing })
	end

	-- PreSimulation: the thrower faces where it goes.
	function aim.turn(now: number, dt: number)
		if not turning then
			return
		end
		local root = field.rootOf(me)
		turning.humanoid.AutoRotate = false
		if root then
			local goal = CFrame.lookAlong(root.Position, turning.way)
			root.CFrame = root.CFrame:Lerp(goal, 1 - math.exp(-dt * 22))
		end
		if now > turning.endsAt or not root then
			turning.humanoid.AutoRotate = true
			turning = nil
		end
	end

	-- PreRender: the arc and the target, while something is in the hands.
	function aim.preview(root: BasePart?, facing: Vector3, now: number)
		local holding = root ~= nil and me:GetAttribute("Holding") ~= nil and not aim.isSwinging(now)
		local target: ThrowRules.Target? = nil
		if root and holding then
			local style = me:GetAttribute("ThrowStyle")
			local plan = field.plan(me, root, facing, style, now + Tuning.Throw.styles[style].windup)
			target = plan.target
			if target then
				ring.CFrame = CFrame.new(plan.place.X, field.floorY() + 0.15, plan.place.Z) * CFrame.Angles(0, 0, math.rad(90))
			end
			for index, dot in dots do
				dot.Position = ThrowRules.position(plan.from, plan.velocity, plan.seconds * index / (ARC_DOTS + 1))
				dot.Color = if target then Style.color.primary else Style.color.edge
			end
		end
		for _, dot in dots do
			dot.Parent = if holding then workspace else nil
		end
		ring.Parent = if target then workspace else nil
		local friend = if target and target.isFriend then (target.key :: Player).Character else nil
		glove.Adornee = friend and friend:FindFirstChild("HumanoidRootPart") :: BasePart?
		glove.Enabled = glove.Adornee ~= nil
	end

	return aim
end

return ThrowAim
