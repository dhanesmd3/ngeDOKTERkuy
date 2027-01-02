--!strict
-- What this doctor can do right now: Act (check, grab, give, carry) and Throw, with buttons for keyboard, gamepad and
-- touch. Also draws every thing and every doctor's arms. The server decides; this only asks.
-- Docs: docs/01-Desain/Gameplay-Inti.md §2 and §3.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SharedClient = ReplicatedStorage.SharedClient
local Button = require(SharedClient.UI.Button)
local DoctorMotion = require(SharedClient.DoctorMotion)
local KeyHint = require(SharedClient.UI.KeyHint)
local Layout = require(ReplicatedStorage.Clinic.Layout)
local Models = require(script.Parent.Models)
local Net = require(ReplicatedStorage.Shared.Net)
local Pops = require(SharedClient.Pops)
local Scale = require(SharedClient.UI.Scale)
local Style = require(SharedClient.UI.Style)
local Text = require(SharedClient.UI.Text)
local ThrowAim = require(SharedClient.ThrowAim)
local ThrowRules = require(SharedClient.ThrowRules)
local ThrownView = require(SharedClient.ThrownView)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Ward = require(ReplicatedStorage.Clinic.Ward)

Text.register({
	["clinic.act.check"] = "Check up",
	["clinic.act.grab"] = "Grab",
	["clinic.act.give"] = "Give",
	["clinic.act.carry"] = "Carry",
	["clinic.act.throw"] = "Throw",
})

type Choice = { id: string, label: string, place: Vector3, thing: any? }

local FLAT = Vector3.new(1, 0, 1)
local SHELF_REACH = 2.6

local Hands = {}

local function showButtons(act: string?, canThrow: boolean, onAct: () -> (), onThrow: () -> ()): ScreenGui
	local gui = Scale.screen("Hands", 15)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	Style.list(row, Enum.FillDirection.Horizontal, Style.space.s)
	row.Parent = gui
	Scale.apply(row)
	type Variant = "Primary" | "Secondary"
	local function add(order: number, text: string, key: Enum.KeyCode, button: Enum.KeyCode, variant: Variant, onPress: () -> ())
		KeyHint.new(row, { key = key, button = button }).LayoutOrder = order
		local made = Button.new(row, { variant = variant, content = text, onActivated = onPress })
		made.root.LayoutOrder = order + 1
		made.root.Selectable = false -- a gamepad uses the button in the hint
	end
	if act then
		add(1, act, Enum.KeyCode.E, Enum.KeyCode.ButtonA, "Primary", onAct)
	end
	if canThrow then
		add(3, "clinic.act.throw", Enum.KeyCode.F, Enum.KeyCode.ButtonX, if act then "Secondary" else "Primary", onThrow)
	end
	Scale.watch(row, function()
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			row.AnchorPoint = Vector2.new(1, 1)
			row.Position = UDim2.new(1, -Style.space.xl, 1, -Style.space.xl * 2)
		else
			row.AnchorPoint = Vector2.new(0.5, 1)
			row.Position = UDim2.new(0.5, 0, 1, -Style.space.l)
		end
	end)
	return gui
end

-- The one thing Act would do here: the closest to the spot in front of the doctor.
local function choose(me: Player, root: BasePart, facing: Vector3): Choice?
	local held = me:GetAttribute("HoldKind")
	local best: Choice?, bestDistance = nil, math.huge
	local function offer(id: string, label: string, place: Vector3, reach: number, thing: any?)
		local distance = ((place - root.Position) * FLAT).Magnitude
		local ahead = ((place - root.Position - facing * Tuning.Reach.itemAhead) * FLAT).Magnitude
		if distance <= reach and ahead < bestDistance then
			best, bestDistance = { id = id, label = label, place = place, thing = thing }, ahead
		end
	end
	if held == "Patient" then
		return nil
	end
	for _, thing in Ward.things() do
		local body = thing:FindFirstChild("Body")
		if not body then
			continue
		end
		local stage, bed = thing:GetAttribute("Stage"), thing:GetAttribute("Bed")
		if thing:GetAttribute("Kind") == "Patient" then
			if held and bed and stage == "Needs" then
				offer(thing.Name, "clinic.act.give", body.Position, Tuning.Reach.patient + 1, thing)
			elseif not held and stage == "New" and not thing:GetAttribute("CheckAt") then
				offer(thing.Name, "clinic.act.check", body.Position, Tuning.Reach.patient + 1, thing)
			elseif not held and stage == "Cured" and (bed or thing:GetAttribute("Free")) then
				offer(thing.Name, "clinic.act.carry", body.Position, Tuning.Reach.patient + 1, thing)
			end
		elseif not held and thing:GetAttribute("Free") then
			offer(thing.Name, "clinic.act.grab", body.Position, Tuning.Reach.item + 1, thing)
		end
	end
	if not held then
		for id, place in Layout.shelves do
			offer(id, "clinic.act.grab", place, SHELF_REACH, nil)
		end
	end
	return best
end

-- The model of a thing, around the server's invisible body. False while it is still loading.
local function dress(thing: any): boolean
	if thing:FindFirstChild("Look") then
		return true
	end
	local mesh, body = thing:GetAttribute("Mesh"), thing:FindFirstChild("Body")
	if not body or not mesh or not Models.has(mesh) then
		return false
	end
	local look = Models.copy(mesh, body.CFrame, Vector3.one * thing:GetAttribute("Scale"))
	look.Name = "Look"
	look.Massless = true
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = body, look
	weld.Parent = look
	look.Anchored = false
	look.Parent = thing
	return true
end

function Hands.start()
	local me = Players.LocalPlayer
	local aim = ThrowAim.start(Ward)
	local facing = Vector3.zAxis
	local choice: Choice? = nil
	local outline = Instance.new("Highlight")
	outline.FillTransparency = 1
	outline.OutlineColor = Style.color.primary
	outline.Enabled = false
	outline.Parent = workspace
	local spot = Pops.marker(Enum.PartType.Cylinder, Vector3.new(0.1, 2.8, 2.8), Style.color.primary) -- in front of a shelf
	spot.Transparency = 0.4

	local function act()
		if choice then
			Net.get("Act"):FireServer({ facing = facing, targetId = choice.id })
		end
	end
	local function throw()
		local root = Ward.rootOf(me)
		if root and me:GetAttribute("Holding") and not aim.isSwinging(workspace:GetServerTimeNow()) then
			aim.throw(root, facing)
		end
	end
	local function bind(name: string, run: () -> (), ...: Enum.KeyCode)
		ContextActionService:BindAction(name, function(_, state: Enum.UserInputState)
			if state == Enum.UserInputState.Begin then
				run()
			end
			return Enum.ContextActionResult.Sink
		end, false, ...)
	end
	bind("ClinicAct", act, Enum.KeyCode.E, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	bind("ClinicThrow", throw, Enum.KeyCode.F, Enum.KeyCode.ButtonX)

	RunService.PreSimulation:Connect(function(dt: number)
		local now = workspace:GetServerTimeNow()
		for _, person in Players:GetPlayers() do
			local character: any = person.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				local swingAt = person:GetAttribute("SwingAt")
				if person == me then
					swingAt = aim.swingAt() or swingAt
				end
				local pose, quick = ThrownView.pose(Ward, person, Ward.things(), swingAt, now)
				DoctorMotion.step(character, root, pose, quick, dt)
			end
		end
		aim.turn(now, dt)
	end)

	local shown = ""
	local gui: ScreenGui? = nil
	RunService.PreRender:Connect(function(dt: number)
		local now = workspace:GetServerTimeNow()
		local ready: { any } = {}
		for _, thing in Ward.things() do
			if dress(thing) then
				table.insert(ready, thing)
				local walkAt = thing:GetAttribute("WalkAt")
				if walkAt then
					local isLeaving = thing:GetAttribute("Walk") == "Out"
					local at = Ward.walk(thing:GetAttribute("Bed"), isLeaving, math.max(0, now - walkAt))
					thing.Body.CFrame = at or (if isLeaving then CFrame.new(0, -20, 0) else Ward.lying(thing:GetAttribute("Bed")))
				end
			end
		end
		local holders: { [string]: any } = {}
		for _, person in Players:GetPlayers() do
			local held = person:GetAttribute("Holding")
			if held then
				holders[held] = person
			end
		end
		ThrownView.step(Ward, ready, holders, now, dt)

		local root = Ward.rootOf(me)
		if root then
			facing = ThrowRules.flat(root.CFrame.LookVector) or facing
		end
		aim.preview(root, facing, now)
		local isSwinging = me:GetAttribute("Holding") ~= nil and aim.isSwinging(now)
		choice = if root and not isSwinging then choose(me, root, facing) else nil
		outline.Adornee = choice and choice.thing
		outline.Enabled = outline.Adornee ~= nil
		spot.Parent = if choice and not choice.thing then workspace else nil
		if choice then
			spot.CFrame = CFrame.new(choice.place.X, 0.16, choice.place.Z) * CFrame.Angles(0, 0, math.pi / 2)
		end

		local canThrow = me:GetAttribute("Holding") ~= nil
		local wanted = `{if choice then choice.label else ""}|{canThrow}`
		if wanted ~= shown then
			shown = wanted
			if gui then
				gui:Destroy()
				gui = nil
			end
			if choice or canThrow then
				gui = showButtons(choice and choice.label, canThrow, act, throw)
			end
		end
	end)
end

return Hands
