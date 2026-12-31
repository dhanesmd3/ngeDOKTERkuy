--!strict
-- What makes the forecourt feel alive on this screen: words on the sign plates, the helicopter's
-- rotor, the ambulance lights and the two bouncy beds. Nothing here changes the game.
-- Docs: docs/01-Desain/Lobby.md §2.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local UI = ReplicatedStorage.SharedClient.UI
local Style = require(UI.Style)
local Text = require(UI.Text)

-- One key per plate: the part `Sign_Pads` shows "sign.Pads". Plates that share words share a key.
Text.register({
	["sign.Hospital"] = "HOSPITAL",
	["sign.Emergency"] = "EMERGENCY",
	["sign.Welcome"] = "See you soon!",
	["sign.Pads"] = "Start here",
	["sign.Throw"] = "Throw a doll",
	["sign.Scrubs"] = "Pick your scrubs",
	["sign.Shop"] = "Gift shop",
	["sign.Closed"] = "Gone to buy glue",
})

local PIXELS_PER_STUD = 40
local ROTOR_SPEED = 0.8 -- radians per second: idling, not taking off
local BLINK_SECONDS = 0.9 -- soft and slow, nobody gets a flashing light
local BOUNCE_SPEED = 78 -- studs per second, about 15 studs high
local BOUNCE_PAUSE = 0.3
local BOUNCE_PUSH = 0.3 -- deeper and the springs go through the frame

local Scenery = {}

local function isDark(color: Color3): boolean
	return color.R * 0.3 + color.G * 0.59 + color.B * 0.11 < 0.55
end

local function write(plate: BasePart)
	local gui = Instance.new("SurfaceGui")
	gui.Name = plate.Name
	gui.Adornee = plate
	gui.Face = (Enum.NormalId :: any)[plate:GetAttribute("Face") or "Back"] -- Back looks toward the spawn
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.ResetOnSpawn = false
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.92, 0.84)
	label.Font = Style.text.Title.font
	label.TextColor3 = if isDark(plate.Color) then Style.color.paper else Style.color.ink
	label.TextScaled = true
	Text.set(label, `sign.{plate:GetAttribute("Words")}`)
	label.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- A rotor blade carries the point it turns around.
local function spin(blade: BasePart, center: Vector3)
	local offset = blade.CFrame - center
	local turning = RunService.PreRender:Connect(function()
		blade.CFrame = CFrame.Angles(0, workspace:GetServerTimeNow() * ROTOR_SPEED % (2 * math.pi), 0) * offset + center
	end)
	blade.Destroying:Once(function()
		turning:Disconnect()
	end)
end

-- The two lamps take turns between bright and dim.
local function blink(lamp: BasePart, first: boolean)
	local bright = lamp.Color
	local dim = bright:Lerp(Style.color.ink, 0.6)
	lamp.Color = if first then bright else dim
	local info = TweenInfo.new(BLINK_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(lamp, info, { Color = if first then dim else bright }):Play()
end

-- Only the player's own character bounces here; everybody else bounces on their own screen.
local function makeBouncy(bed: BasePart)
	local rest: { [BasePart]: CFrame } = {}
	local last = 0
	-- The bed and what lies on it: the mattress and the blanket are parts of their own.
	local function push()
		for _, part in (bed.Parent :: Instance):GetChildren() do
			if part:IsA("BasePart") and (part == bed or part:GetAttribute("With") == bed.Name) then
				rest[part] = rest[part] or part.CFrame
				part.CFrame = rest[part] - Vector3.new(0, BOUNCE_PUSH, 0)
				TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Elastic), { CFrame = rest[part] }):Play()
			end
		end
	end
	bed.Touched:Connect(function(part)
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or not part:IsDescendantOf(character :: Model) then
			return
		end
		local isAbove = root.Position.Y > bed.Position.Y + bed.Size.Y / 2 + 1
		if not isAbove or humanoid.Health <= 0 or os.clock() - last < BOUNCE_PAUSE then
			return
		end
		last = os.clock()
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		local speed = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(speed.X, BOUNCE_SPEED, speed.Z)
		push()
	end)
end

local function add(thing: Instance)
	if not thing:IsA("BasePart") then
		return
	end
	local center = thing:GetAttribute("Center")
	local turn = thing:GetAttribute("Blink") -- "First" or "Second"
	if thing:GetAttribute("Words") then
		write(thing)
	elseif center then
		spin(thing, center)
	elseif thing:GetAttribute("Bouncy") then
		makeBouncy(thing)
	elseif turn then
		blink(thing, turn == "First")
	end
end

function Scenery.start()
	local lobby = workspace:WaitForChild("Lobby")
	lobby.DescendantAdded:Connect(add)
	for _, thing in lobby:GetDescendants() do
		add(thing)
	end
end

return Scenery
