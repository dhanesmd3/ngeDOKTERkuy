--!strict
-- The big board behind the pads: every level with stars or a lock. Shows the leader's progress while
-- the player is in a party, else their own.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local UI = ReplicatedStorage.SharedClient.UI
local BoardRules = require(script.Parent.BoardRules)
local Icon = require(UI.Icon)
local LevelBoard = require(script.Parent.LevelBoard)
local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local StarRow = require(UI.StarRow)
local Style = require(UI.Style)
local Text = require(UI.Text)

local PIXELS_PER_STUD = 30
local STAR_SIZE = 30

local FLY_SECONDS = 0.8

Text.register({
	["board.loading"] = "Loading...",
	["board.saving"] = "Saving...",
})

local WallBoard = {}

local newest: LevelCatalog.StarsByLevel = {}
local waitingFor: Text.Content? = "board.loading" -- shown instead of numbers that may be old
local drawers: { () -> () } = {}

local function surface(part: BasePart): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = `{part.Name}Wall`
	gui.Adornee = part
	gui.Face = Enum.NormalId.Back -- toward the spawn
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.ResetOnSpawn = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

local function line(parent: Instance, y: number, height: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = Style.text.Title.font
	label.Position = UDim2.fromScale(0.05, y)
	label.Size = UDim2.fromScale(0.9, height)
	label.TextColor3 = color
	label.TextScaled = true
	label.Parent = parent
	return label
end

local function addLevel(part: BasePart, levelId: string)
	local gui = surface(part)
	Text.set(line(gui, 0.06, 0.4, Style.color.ink), { raw = levelId })
	local small = line(gui, 0.58, 0.28, Style.color.ink)
	local stars = StarRow.new(gui, STAR_SIZE)
	stars.root.AnchorPoint = Vector2.new(0.5, 0.5)
	stars.root.Position = UDim2.fromScale(0.5, 0.72)
	local lock = Icon.new(gui, "lock", 40)
	lock.root.AnchorPoint = Vector2.new(0.5, 0.5)
	lock.root.Position = UDim2.fromScale(0.5, 0.72)
	table.insert(drawers, function()
		local state = BoardRules.stateOf(newest, levelId)
		part.Color = if state.kind == "New" or state.kind == "Stars" then Style.color.paper else Style.color.disabledEdge
		stars.root.Visible = state.kind == "Stars" or state.kind == "Saved"
		stars.set(state.stars)
		lock.root.Visible = state.kind == "Locked"
		small.Visible = state.kind == "New" or state.kind == "Soon"
		Text.set(small, LevelBoard.reason(state))
	end)
end

local function redraw()
	for _, draw in drawers do
		draw()
	end
end

function WallBoard.start()
	task.spawn(function()
		local model = workspace:WaitForChild("Lobby"):WaitForChild("LevelBoard")
		for _, chapter in LevelCatalog.chapters do
			local header = line(surface(model:WaitForChild(`Chapter{chapter.id}`):WaitForChild("Header") :: BasePart), 0.15, 0.7, Style.color.ink)
			if chapter.id == 2 then
				header.TextColor3 = Style.color.paper -- dark blue panel
			end
			table.insert(drawers, function()
				Text.set(header, waitingFor or LevelBoard.chapterName(newest, chapter.id))
			end)
		end
		for _, level in LevelCatalog.levels do
			addLevel(model:WaitForChild(`Chapter{level.chapter}`):WaitForChild(level.id) :: BasePart, level.id)
		end
		redraw()
	end)
end

-- Back from a level: the board waits for the saved result.
function WallBoard.showSaving()
	waitingFor = "board.saving"
	redraw()
end

function WallBoard.update(stars: LevelCatalog.StarsByLevel)
	waitingFor = nil
	newest = stars
	redraw()
end

-- Stars of the level the player just came back from fly to the board. The next level opens when they land.
function WallBoard.celebrate(stars: LevelCatalog.StarsByLevel, levelId: string)
	local count = stars[levelId] or 0
	local level = LevelCatalog.get(levelId)
	local character = Players.LocalPlayer.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if count == 0 or not level or not head then
		return
	end
	local before = table.clone(stars)
	before[levelId] = 0
	WallBoard.update(before)
	local tile = workspace.Lobby.LevelBoard[`Chapter{level.chapter}`][levelId] :: BasePart
	for index = 1, count do
		local carrier = Instance.new("Part")
		carrier.Anchored, carrier.CanCollide, carrier.CanQuery, carrier.CanTouch = true, false, false, false
		carrier.Transparency = 1
		carrier.Size = Vector3.one
		carrier.Position = head.Position + Vector3.new(0, 3, 0)
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(3, 3)
		gui.Adornee = carrier
		Icon.new(gui, "star", 0, Style.color.primary).root.Size = UDim2.fromScale(1, 1)
		gui.Parent = carrier
		carrier.Parent = workspace
		local info = TweenInfo.new(FLY_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(carrier, info, { Position = tile.Position }):Play()
		task.delay(FLY_SECONDS, function()
			carrier:Destroy()
			before[levelId] = index
			WallBoard.update(if index == count then stars else before)
		end)
		task.wait(FLY_SECONDS / 2)
	end
end

return WallBoard
