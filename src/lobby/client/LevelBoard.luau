--!strict
-- The window where the leader picks a level. Members see the same board and wait.
-- Docs: docs/04-Seni/UI.md §9 and docs/01-Desain/Lobby.md §4.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UI = ReplicatedStorage.SharedClient.UI
local BoardRules = require(script.Parent.BoardRules)
local Button = require(UI.Button)
local Card = require(UI.Card)
local Icon = require(UI.Icon)
local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local LevelText = require(script.Parent.LevelText)
local Modal = require(UI.Modal)
local Net = require(ReplicatedStorage.Shared.Net)
local PadPanel = require(script.Parent.PadPanel)
local Scale = require(UI.Scale)
local StarRow = require(UI.StarRow)
local Style = require(UI.Style)
local Text = require(UI.Text)
local Types = require(ReplicatedStorage.Shared.Types)

type Levels = { [string]: Types.LevelProgress }

Text.register({
	["board.title"] = "Choose a level",
	["board.new"] = "New",
	["board.soon"] = "Coming soon",
	["board.saved"] = "Saved for later",
	["board.locked.star"] = "Get 1 star in {Level}",
	["board.locked.stars"] = "{Have:int} / {Need:int} stars",
	["board.chapter.1"] = "Clinic",
	["board.chapter.2"] = "City Hospital",
	["board.chapter.3"] = "Hospital Ship",
	["board.chapter.gate"] = "{Name} {Have:int}/{Need:int}",
	["board.best"] = "Your best shift score: {Points:int}",
	["board.first"] = "No score yet. Go for it!",
	["board.leader_picks"] = "{Name} is choosing",
	["board.ahead"] = "You can play this now. Your stars are saved.",
	["board.start"] = "Start",
})

local TILE_HEIGHT = 84 -- real points
local STAR_SIZE = 20 -- real points
local THIN_STROKE = 2

type Tile = { root: TextButton, card: Card.Card, stroke: UIStroke }
type Open = { modal: Modal.Modal, draw: () -> () }

local LevelBoard = {}

local party: PadPanel.Party? = nil
local levels: Levels = {}
local current: Open? = nil

local function ownStars(): LevelCatalog.StarsByLevel
	local stars: LevelCatalog.StarsByLevel = {}
	for levelId, entry in levels do
		stars[levelId] = entry.stars
	end
	return stars
end

-- Members look at the leader's progress, everyone else at their own.
function LevelBoard.shownStars(): LevelCatalog.StarsByLevel
	if party and party.members[1].userId ~= Players.LocalPlayer.UserId then
		return party.leaderStars
	end
	return ownStars()
end

-- One short line that explains a level, for tiles, details and the wall in the Lobby.
function LevelBoard.reason(state: BoardRules.LevelState): Text.Content
	if state.needLevelId then
		return { key = "board.locked.star", args = { Level = state.needLevelId } }
	elseif state.needStars then
		return { key = "board.locked.stars", args = { Have = state.haveStars, Need = state.needStars } }
	end
	return if state.kind == "Soon" then "board.soon" else "board.new"
end

function LevelBoard.chapterName(stars: LevelCatalog.StarsByLevel, chapterId: number): Text.Content
	local have, need = BoardRules.chapterStars(stars, chapterId)
	local name = `board.chapter.{chapterId}`
	if have >= need then
		return name
	end
	return { key = "board.chapter.gate", args = { Name = Text.resolve(name), Have = have, Need = need } }
end

local function newTile(parent: Instance, order: number, onActivated: () -> ()): Tile
	local root = Instance.new("TextButton")
	root.Name = "Tile"
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.LayoutOrder = order
	local card = Card.new(root, { kind = "Card", size = UDim2.fromScale(1, 1) })
	local stroke = Style.outline(card.root, Style.color.edge, THIN_STROKE)
	local none = Instance.new("Frame") -- hides the default blue box
	none.BackgroundTransparency = 1
	root.SelectionImageObject = none
	local focus = Style.outline(card.face, Style.color.primary, Style.focusStroke)
	focus.Enabled = false
	root.SelectionGained:Connect(function()
		focus.Enabled = true
	end)
	root.SelectionLost:Connect(function()
		focus.Enabled = false
	end)
	root.Activated:Connect(onActivated)
	root.Parent = parent
	return { root = root, card = card, stroke = stroke }
end

local function row(parent: Instance, order: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.LayoutOrder = order
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	return frame
end

local function fillTile(tile: Tile, levelId: string, state: BoardRules.LevelState)
	local face = tile.card.face
	face.BackgroundColor3 = if state.kind == "New" or state.kind == "Stars" then Style.color.paper else Style.color.disabled
	local list = Style.list(face, Enum.FillDirection.Vertical, Style.space.xs)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	Text.new(face, { raw = levelId }, "Button")

	local middle = Instance.new("Frame")
	middle.BackgroundTransparency = 1
	middle.AutomaticSize = Enum.AutomaticSize.XY
	middle.LayoutOrder = 2
	Style.list(middle, Enum.FillDirection.Horizontal, Style.space.xs)
	middle.Parent = face
	Scale.watch(middle, function(scale)
		middle:ClearAllChildren()
		Style.list(middle, Enum.FillDirection.Horizontal, Style.space.xs)
		local size = Scale.atLeast(STAR_SIZE, scale)
		if state.kind == "Locked" or state.kind == "Saved" then
			Icon.new(middle, "lock", size)
		end
		if state.stars > 0 then
			StarRow.new(middle, if state.kind == "Saved" then math.floor(size * 0.7) else size).set(state.stars)
		end
	end)
	if state.kind ~= "Stars" then
		local content: Text.Content = if state.kind == "Saved" then "board.saved" else LevelBoard.reason(state)
		Text.new(face, content, "Small", {
			LayoutOrder = 3,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextColor3 = if state.kind == "New" then Style.color.ink else Style.color.disabledText,
		})
	end
end

function LevelBoard.open()
	local opened = party
	if current or not opened then
		return
	end
	local me = Players.LocalPlayer.UserId
	local looking = opened.levelId
	local chapter = (LevelCatalog.get(looking) :: LevelCatalog.Entry).chapter

	local modal = Modal.open({
		title = "board.title",
		size = Vector2.new(1000, 470),
		onClose = function()
			current = nil
		end,
	})
	Style.list(modal.body, Enum.FillDirection.Vertical, Style.space.m)
	local inset = Instance.new("UIPadding") -- room for outlines, which the scrolling frame would cut off
	inset.PaddingLeft, inset.PaddingRight = UDim.new(0, 5), UDim.new(0, 12)
	inset.PaddingTop, inset.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	inset.Parent = modal.body
	local tabs = row(modal.body, 1)
	Style.list(tabs, Enum.FillDirection.Horizontal, 10)
	local grid = row(modal.body, 2)
	Style.list(grid, Enum.FillDirection.Horizontal, 10)
	local details = row(modal.body, 3)
	local words = row(details, 1)
	words.Size = UDim2.fromScale(0.68, 0)
	words.AnchorPoint = Vector2.new(0, 0.5)
	words.Position = UDim2.fromScale(0, 0.5)
	Style.list(words, Enum.FillDirection.Vertical, 2)
	local function line(role: Style.TextRole, order: number): TextLabel
		return Text.new(words, { raw = "" }, role, {
			LayoutOrder = order,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	end
	local name = line("Button", 1)
	local note = line("Body", 2)
	local start = Button.new(details, {
		variant = "Primary",
		content = "board.start",
		onActivated = function()
			Net.get("StartParty"):FireServer({})
			modal.close()
		end,
	})
	start.root.AnchorPoint = Vector2.new(1, 0)
	start.root.Position = UDim2.fromScale(1, 0)

	local draw: () -> ()
	local tabTiles: { Tile } = {}
	local tabLabels: { TextLabel } = {}
	for index in LevelCatalog.chapters do
		local tile = newTile(tabs, index, function()
			chapter = index
			draw()
		end)
		tabTiles[index] = tile
		tabLabels[index] = Text.new(tile.card.face, { raw = "" }, "Body", {
			Size = UDim2.fromScale(1, 1),
			AutomaticSize = Enum.AutomaticSize.None,
			TextWrapped = true,
		})
		Scale.watch(tile.root, function(scale)
			tile.root.Size = UDim2.new(1 / 3, -7, 0, Scale.atLeast(Style.minTouch, scale))
		end)
	end

	-- Tiles are kept while the same chapter with the same stars is shown, so gamepad focus stays.
	local tiles: { [string]: Tile } = {}
	local drawn = ""
	local function drawGrid(stars: LevelCatalog.StarsByLevel)
		local signature = tostring(chapter)
		for _, level in LevelCatalog.levels do
			signature ..= `,{stars[level.id] or 0}`
		end
		if signature ~= drawn then
			drawn = signature
			for _, tile in tiles do
				tile.root:Destroy()
			end
			table.clear(tiles)
			for _, level in LevelCatalog.levels do
				if level.chapter == chapter then
					local state = BoardRules.stateOf(stars, level.id)
					local tile = newTile(grid, level.order, function()
						looking = level.id
						local now = party
						local canPick = state.kind == "New" or state.kind == "Stars"
						if now and canPick and now.members[1].userId == me and now.levelId ~= level.id then
							Net.get("SelectLevel"):FireServer({ levelId = level.id })
						end
						draw()
					end)
					tiles[level.id] = tile
					fillTile(tile, level.id, state)
					Scale.watch(tile.root, function(scale)
						-- Text size 140% needs taller tiles.
						local text = (Scale.textSize("Button", scale) + 2 * Scale.textSize("Small", scale)) * 1.15
						local height = math.max(Scale.atLeast(TILE_HEIGHT, scale), text + Scale.atLeast(STAR_SIZE, scale) + 20)
						tile.root.Size = UDim2.new(1 / 5, -8, 0, math.ceil(height))
					end)
				end
			end
		end
		for levelId, tile in tiles do
			local chosen = levelId == looking
			tile.stroke.Color = if chosen then Style.color.ink else Style.color.edge
			tile.stroke.Thickness = if chosen then Style.focusStroke else THIN_STROKE
		end
	end

	draw = function()
		local now = party
		if not now then
			return
		end
		local stars = LevelBoard.shownStars()
		local leads = now.members[1].userId == me
		for index, tile in tabTiles do
			local chosen = index == chapter
			tile.card.face.BackgroundColor3 = if chosen then Style.color.hud else Style.color.secondary
			tabLabels[index].TextColor3 = if chosen then Style.color.paper else Style.color.ink
			Text.set(tabLabels[index], LevelBoard.chapterName(stars, index))
		end
		drawGrid(stars)

		local state = BoardRules.stateOf(stars, looking)
		local open = state.kind == "New" or state.kind == "Stars"
		local mine = levels[looking]
		local best = if mine then mine.bestCoins[#now.members] or 0 else 0
		Text.set(name, LevelText.title(looking))
		if not open then
			Text.set(note, LevelBoard.reason(state))
		elseif not leads and not LevelCatalog.canPlay(ownStars(), looking) then
			Text.set(note, "board.ahead")
		elseif not leads then
			Text.set(note, { key = "board.leader_picks", args = { Name = now.members[1].name } })
		elseif best > 0 then
			Text.set(note, { key = "board.best", args = { Points = best } })
		else
			Text.set(note, "board.first")
		end
		local everyoneLoaded = true
		for _, member in now.members do
			everyoneLoaded = everyoneLoaded and member.loaded
		end
		start.root.Visible = leads
		start.setEnabled(open and now.levelId == looking and everyoneLoaded)
	end

	draw()
	modal.focus(tiles[looking].root)
	current = { modal = modal, draw = draw }
end

-- Call on every PartyChanged and ProfileChanged. The window closes when there is nothing left to choose.
function LevelBoard.update(newParty: PadPanel.Party?, newLevels: Levels)
	party = newParty
	levels = newLevels
	if current then
		if newParty and newParty.state == "Choosing" then
			current.draw()
		else
			current.modal.close()
		end
	end
end

return LevelBoard
