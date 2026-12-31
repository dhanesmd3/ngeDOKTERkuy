--!strict
-- Party panel at the top of the screen, shown while the player is on a pad. The world stays visible
-- and walkable. It only sends requests; the server answers with PartyChanged.
-- Docs: docs/04-Seni/UI.md §9.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local Card = require(UI.Card)
local Icon = require(UI.Icon)
local LevelText = require(script.Parent.LevelText)
local Modal = require(UI.Modal)
local Net = require(ReplicatedStorage.Shared.Net)
local Scale = require(UI.Scale)
local Style = require(UI.Style)
local TeleportContract = require(ReplicatedStorage.Shared.TeleportContract)
local Text = require(UI.Text)

-- What the server sends in PartyChanged. The first member is the leader.
export type Member = { userId: number, name: string, ready: boolean, loaded: boolean }
export type Party = {
	state: "Choosing" | "Countdown" | "Teleporting",
	levelId: string,
	endsAt: number?, -- workspace:GetServerTimeNow()
	friendsOnly: boolean,
	intern: boolean,
	members: { Member },
	leaderStars: { [string]: number },
}

Text.register({
	["party.waiting"] = "Waiting for {Name}",
	["party.pick"] = "Ready when you are!",
	["party.starting"] = "Starting in {Seconds:int}",
	["party.leaving"] = "Here we go!",
	["party.start"] = "Start",
	["party.levels"] = "Levels",
	["party.cancel"] = "Cancel",
	["party.leave"] = "Leave",
	["party.ready"] = "Ready",
	["party.not_ready"] = "Not yet",
	["party.friends_on"] = "Friends only: On",
	["party.friends_off"] = "Friends only: Off",
	["party.intern_on"] = "Intern: On",
	["party.intern_off"] = "Intern: Off",
	["party.seat.empty"] = "Free seat",
	["party.seat.leader"] = "Leader",
	["party.seat.ready"] = "Ready!",
	["party.seat.waiting"] = "Not ready",
	["party.seat.loading"] = "Loading...",
	["party.remove.title"] = "Remove {Name}?",
	["party.remove.body"] = "They can come back to this pad after one minute.",
	["party.remove.confirm"] = "Remove",
	["party.removed"] = "The leader wants another party. Try the next pad!",
	["party.refused.full"] = "This pad is full. Try another one!",
	["party.refused.leaving"] = "This party is about to leave",
	["party.refused.removed"] = "Try another pad for now",
	["party.refused.friends"] = "Friends of the leader only",
	["party.idle.warn"] = "Still there? Start or pick a level",
	["party.idle.moved"] = "You were moved off the pad",
	["party.wait_data"] = "Wait a moment, someone is still loading",
	["party.start_failed"] = "Couldn't start. Try again?",
	["party.not_open"] = "The Hospital is not open yet. Your party stays together!",
})

local WIDTH = 760
local PHONE_WIDTH = 900
local SEAT_HEIGHT = 64
local REMOVE_DIAMETER = 40

local PadPanel = {}

type View = { gui: ScreenGui, update: (party: Party) -> () }

local view: View? = nil
local openLevels: () -> () = function() end

local function send(name: string, payload: { [string]: any }?)
	Net.get(name):FireServer(payload or {})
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

local function askToRemove(member: Member)
	local modal: Modal.Modal
	modal = Modal.open({
		title = { key = "party.remove.title", args = { Name = member.name } },
		size = Vector2.new(560, 320),
	})
	Style.list(modal.body, Enum.FillDirection.Vertical, Style.space.l)
	Text.new(modal.body, "party.remove.body", "Body", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Button.new(modal.body, {
		variant = "Secondary",
		content = "party.remove.confirm",
		onActivated = function()
			send("KickMember", { userId = member.userId })
			modal.close()
		end,
	}).root.LayoutOrder = 2
end

type Seat = { set: (member: Member?, isLeader: boolean, canRemove: boolean) -> () }

local function newSeat(parent: Instance, order: number): Seat
	local card = Card.new(parent, { kind = "Card", size = UDim2.new(1 / TeleportContract.maxParty, -6, 0, SEAT_HEIGHT) })
	card.root.LayoutOrder = order
	Style.pad(card.face, Style.space.s, 0)
	local crown = Icon.new(card.face, "crown", 24)
	crown.root.AnchorPoint = Vector2.new(0, 0.5)
	crown.root.Position = UDim2.fromScale(0, 0.5)
	local function line(role: Style.TextRole, y: number): TextLabel
		return Text.new(card.face, { raw = "" }, role, {
			AnchorPoint = Vector2.new(0, y),
			AutomaticSize = Enum.AutomaticSize.None,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end
	local name = line("Body", 0)
	local status = line("Small", 1)

	local current: Member? = nil
	local remove = Button.new(card.face, {
		variant = "Round",
		icon = "close",
		diameter = REMOVE_DIAMETER,
		onActivated = function()
			if current then
				askToRemove(current)
			end
		end,
	})
	remove.root.AnchorPoint = Vector2.new(1, 0.5)
	remove.root.Position = UDim2.new(1, 4, 0.5, 0)

	local function place()
		local left = if crown.root.Visible then 30 else 0
		local right = if remove.root.Visible then remove.root.Size.X.Offset else 0
		name.Position = UDim2.new(0, left, 0, 6)
		name.Size = UDim2.new(1, -left - right, 0.5, 0)
		status.Position = UDim2.new(0, left, 1, -6)
		status.Size = UDim2.new(1, -left - right, 0.4, 0)
	end
	Scale.watch(card.root, function(scale)
		-- Two lines of text need more room when Text size is 140%.
		local lines = (Scale.textSize("Body", scale) + Scale.textSize("Small", scale)) * 1.1 + 16
		local height = math.ceil(math.max(SEAT_HEIGHT, lines, Scale.atLeast(Style.minTouch, scale) + 8))
		card.root.Size = UDim2.new(1 / TeleportContract.maxParty, -6, 0, height)
		place()
	end)

	return {
		set = function(member: Member?, isLeader: boolean, canRemove: boolean)
			current = member
			crown.root.Visible = isLeader
			remove.root.Visible = canRemove
			card.face.BackgroundColor3 = if not member
				then Style.color.disabled
				elseif member.ready then Style.color.secondary
				else Style.color.paper
			name.TextColor3 = if member then Style.color.ink else Style.color.disabledText
			Text.set(name, if member then { raw = member.name } else "party.seat.empty")
			local key = "party.seat.waiting"
			if member then
				if not member.loaded then
					key = "party.seat.loading"
				elseif member.ready then
					key = "party.seat.ready"
				elseif isLeader then
					key = "party.seat.leader"
				end
			end
			Text.set(status, if member then key else { raw = "" })
			place()
		end,
	}
end

local function build(): View
	local gui = Scale.screen("PadPanel", 20)
	local panel = Card.new(gui, {
		kind = "Panel",
		size = UDim2.fromOffset(WIDTH, 0),
		position = UDim2.new(0.5, 0, 0, Style.space.s),
		anchor = Vector2.new(0.5, 0),
	})
	Scale.apply(panel.root)
	panel.root.AutomaticSize = Enum.AutomaticSize.Y
	panel.face.Size = UDim2.fromScale(1, 0)
	panel.face.AutomaticSize = Enum.AutomaticSize.Y
	local edge = Instance.new("UIPadding") -- keeps the bottom edge visible while the panel grows
	edge.PaddingBottom = UDim.new(0, Style.edgeDepth)
	edge.Parent = panel.root
	Style.pad(panel.face, Style.space.l, Style.space.m)
	Style.list(panel.face, Enum.FillDirection.Vertical, Style.space.s)

	local header = row(panel.face, 1)
	local title = Text.new(header, { raw = "" }, "Number", { -- "Title" cuts long names at Text size 140%
		Size = UDim2.fromScale(0.68, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local status = Text.new(header, { raw = "" }, "Body", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromScale(0.32, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = true,
	})

	local seatRow = row(panel.face, 2)
	Style.list(seatRow, Enum.FillDirection.Horizontal, Style.space.s)
	local seats: { Seat } = {}
	for index = 1, TeleportContract.maxParty do
		seats[index] = newSeat(seatRow, index)
	end

	local buttons = row(panel.face, 3)
	local layout = Style.list(buttons, Enum.FillDirection.Horizontal, 10)
	layout.Wraps = true
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right

	local party: Party
	local me = Players.LocalPlayer.UserId
	local function myReady(): boolean
		for _, member in party.members do
			if member.userId == me then
				return member.ready
			end
		end
		return false
	end
	local function button(order: number, variant: any, key: string, onActivated: () -> ()): Button.Button
		local made = Button.new(buttons, { variant = variant, content = key, onActivated = onActivated })
		made.root.LayoutOrder = order
		return made
	end
	local leave = button(1, "Secondary", "party.leave", function()
		send("LeaveParty")
	end)
	local pickLevel = button(2, "Secondary", "party.levels", function()
		openLevels()
	end)
	local friendsOnly = button(3, "Secondary", "party.friends_off", function()
		send("SetFriendsOnly", { enabled = not party.friendsOnly })
	end)
	local intern = button(4, "Secondary", "party.intern_on", function()
		send("SetIntern", { enabled = not party.intern })
	end)
	local cancel = button(5, "Secondary", "party.cancel", function()
		send("CancelStart")
	end)
	local ready = button(6, "Primary", "party.ready", function()
		send("SetReady", { ready = not myReady() })
	end)
	local start = button(7, "Primary", "party.start", function()
		send("StartParty")
	end)

	local function showStatus()
		if party.state == "Countdown" and party.endsAt then
			local left = math.max(0, math.ceil(party.endsAt - workspace:GetServerTimeNow()))
			Text.set(status, { key = "party.starting", args = { Seconds = left } })
		elseif party.state == "Teleporting" then
			Text.set(status, "party.leaving")
		elseif party.members[1].userId == me then
			Text.set(status, "party.pick")
		else
			Text.set(status, { key = "party.waiting", args = { Name = party.members[1].name } })
		end
	end
	local ticking = RunService.Heartbeat:Connect(function()
		if party and party.state == "Countdown" then
			showStatus()
		end
	end)

	-- Phones: as wide as the screen allows, below Roblox's own buttons when they would overlap.
	local function fit()
		local scale = Scale.current().factor
		local want = if Scale.current().isPhone then PHONE_WIDTH else WIDTH
		local width = math.min(want, gui.AbsoluteSize.X / scale - 24)
		panel.root.Size = UDim2.fromOffset(width, 0)
		local topbar = GuiService.TopbarInset
		local left = (gui.AbsoluteSize.X - width * scale) / 2 + gui.AbsolutePosition.X
		local y = if left < topbar.Min.X then topbar.Max.Y else Style.space.s
		panel.root.Position = UDim2.new(0.5, 0, 0, y + Style.panelStroke)
	end
	Scale.watch(panel.root, fit)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local topbarChanged = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	gui.Destroying:Once(function()
		ticking:Disconnect()
		topbarChanged:Disconnect()
	end)

	return {
		gui = gui,
		update = function(new: Party)
			party = new
			Text.set(title, LevelText.title(party.levelId))
			showStatus()
			local leads = party.members[1].userId == me
			local choosing, counting = party.state == "Choosing", party.state == "Countdown"
			for index, seat in seats do
				local member = party.members[index]
				seat.set(member, index == 1, leads and index > 1 and member ~= nil and party.state ~= "Teleporting")
			end
			leave.root.Visible = choosing or counting
			pickLevel.root.Visible = choosing
			friendsOnly.root.Visible = leads and choosing
			friendsOnly.setContent(if party.friendsOnly then "party.friends_on" else "party.friends_off")
			intern.root.Visible = leads and choosing and #party.members == 1
			intern.setContent(if party.intern then "party.intern_on" else "party.intern_off")
			cancel.root.Visible = leads and counting
			ready.root.Visible = counting or (choosing and not leads)
			ready.setContent(if myReady() then "party.not_ready" else "party.ready")
			start.root.Visible = leads and choosing
			local everyoneLoaded = true
			for _, member in party.members do
				everyoneLoaded = everyoneLoaded and member.loaded
			end
			start.setEnabled(everyoneLoaded)
		end,
	}
end

-- `onLevels` opens the level board.
function PadPanel.start(onLevels: () -> ())
	openLevels = onLevels
end

-- nil = not on a pad.
function PadPanel.show(party: Party?)
	if not party then
		if view then
			view.gui:Destroy()
			view = nil
		end
		return
	end
	local current = view or build()
	view = current
	current.update(party)
end

return PadPanel
