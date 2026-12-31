--!strict
-- Every component on one screen, for checking looks on each device. Studio only.
-- Open it: Workspace attribute DevGallery = true, then Play the Lobby.

local Button = require("./Button")
local Card = require("./Card")
local Icon = require("./Icon")
local KeyHint = require("./KeyHint")
local Meter = require("./Meter")
local Modal = require("./Modal")
local Scale = require("./Scale")
local Shout = require("./Shout")
local StarRow = require("./StarRow")
local Style = require("./Style")
local Text = require("./Text")
local Toast = require("./Toast")

Text.register({
	["gallery.title"] = "UI gallery",
	["gallery.section.settings"] = "Settings",
	["gallery.section.buttons"] = "Buttons",
	["gallery.section.meters"] = "Meters",
	["gallery.section.stars"] = "Stars",
	["gallery.section.hints"] = "Key hints",
	["gallery.section.icons"] = "Icons",
	["gallery.section.text"] = "Text",
	["gallery.section.messages"] = "Messages",
	["gallery.text_size"] = "Text {Percent:int}%",
	["gallery.button_size"] = "Thumb {Percent:int}%",
	["gallery.primary"] = "Start",
	["gallery.secondary"] = "Leave",
	["gallery.small"] = "Details",
	["gallery.disabled"] = "Locked",
	["gallery.loading"] = "Loading",
	["gallery.replay"] = "Replay",
	["gallery.act"] = "Act",
	["gallery.sample.shout"] = "Watch out!",
	["gallery.sample.title"] = "Shift done!",
	["gallery.sample.number"] = "2:41",
	["gallery.sample.body"] = "Needs a check-up first",
	["gallery.sample.small"] = "Just for you",
	["gallery.sample.long"] = "Dapatkan satu bintang lagi di level sebelumnya untuk membuka level ini",
	["gallery.toast"] = "Toast",
	["gallery.toast.text"] = "Party up again?",
	["gallery.shout_warn"] = "Warning",
	["gallery.shout_danger"] = "Danger",
	["gallery.modal"] = "Window",
	["gallery.modal.title"] = "Settings",
})

local BANDS: { Meter.Band } = {
	{ upTo = 0.2, color = Style.color.danger, icon = "alert" },
	{ upTo = 0.5, color = Style.color.warn, icon = "clock" },
	{ upTo = 1, color = Style.color.good, icon = "check" },
}

local Gallery = {}

local function nothing() end

local function section(parent: Instance, order: number, key: string): Frame
	local card = Card.new(parent, { kind = "Card", size = UDim2.new(1, -12, 0, 0), color = Style.color.paper })
	card.root.LayoutOrder = order
	card.root.AutomaticSize = Enum.AutomaticSize.Y
	card.face.Size = UDim2.fromScale(1, 0)
	card.face.AutomaticSize = Enum.AutomaticSize.Y
	local edge = Instance.new("UIPadding") -- keeps the bottom edge visible while the card grows
	edge.PaddingBottom = UDim.new(0, Style.edgeDepth)
	edge.Parent = card.root
	Style.pad(card.face, Style.space.l, Style.space.m)
	Style.list(card.face, Enum.FillDirection.Vertical, Style.space.s)
	Text.new(card.face, key, "Small")

	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.LayoutOrder = 2
	row.Size = UDim2.fromScale(1, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	Style.list(row, Enum.FillDirection.Horizontal, 10).Wraps = true
	row.Parent = card.face
	return row
end

function Gallery.open()
	assert(game:GetService("RunService"):IsStudio(), "the gallery is for Studio only")
	local modal = Modal.open({ title = "gallery.title", size = Vector2.new(1040, 660) })
	Style.list(modal.body, Enum.FillDirection.Vertical, Style.space.m)

	local settings = section(modal.body, 1, "gallery.section.settings")
	for _, percent in { 100, 120, 140 } do
		Button.new(settings, {
			variant = "Small",
			content = { key = "gallery.text_size", args = { Percent = percent } },
			onActivated = function()
				Scale.setTextSize(percent / 100)
			end,
		})
	end
	for _, percent in { 85, 100, 120 } do
		Button.new(settings, {
			variant = "Small",
			content = { key = "gallery.button_size", args = { Percent = percent } },
			onActivated = function()
				Scale.setButtonSize(percent / 100)
			end,
		})
	end

	local buttons = section(modal.body, 2, "gallery.section.buttons")
	local start = Button.new(buttons, { variant = "Primary", content = "gallery.primary", onActivated = nothing })
	modal.focus(start.root)
	Button.new(buttons, { variant = "Secondary", content = "gallery.secondary", onActivated = nothing })
	Button.new(buttons, { variant = "Small", content = "gallery.small", onActivated = nothing })
	Button.new(buttons, { variant = "Secondary", content = "gallery.disabled", icon = "lock", onActivated = nothing })
		.setEnabled(false)
	Button.new(buttons, { variant = "Primary", content = "gallery.loading", onActivated = nothing }).setLoading(true)
	Button.new(buttons, { variant = "Round", icon = "hand", diameter = 96, onActivated = nothing })
	Button.new(buttons, { variant = "Round", icon = "bolt", diameter = 64, onActivated = nothing })

	local meters = section(modal.body, 3, "gallery.section.meters")
	for _, value in { 0.9, 0.4, 0.15 } do
		Meter.new(meters, { bands = BANDS, width = UDim.new(0, 220) }).set(value)
	end
	Meter.new(meters, {
		bands = { { upTo = 1, color = Style.color.primary, icon = "star" } },
		width = UDim.new(0, 320),
		ticks = { 0.4, 0.7, 0.95 },
	}).set(0.55)
	Meter.new(meters, {
		bands = { { upTo = 1, color = Style.color.sleep, icon = "moon" } },
		width = UDim.new(0, 220),
		height = 12,
	}).set(0.6)

	local stars = section(modal.body, 4, "gallery.section.stars")
	for count = 0, 3 do
		StarRow.new(stars, 40).set(count)
	end
	local animated = StarRow.new(stars, 40)
	animated.set(3)
	Button.new(stars, {
		variant = "Small",
		content = "gallery.replay",
		onActivated = function()
			animated.set(3, true)
		end,
	})

	local hints = section(modal.body, 5, "gallery.section.hints")
	KeyHint.new(hints, { key = Enum.KeyCode.E, button = Enum.KeyCode.ButtonA, touch = "gallery.act" })
	KeyHint.new(hints, { key = Enum.KeyCode.F, button = Enum.KeyCode.ButtonX, touch = "gallery.act" })
	KeyHint.new(hints, { key = Enum.KeyCode.LeftShift, button = Enum.KeyCode.ButtonB, touch = "gallery.act" })

	local icons = section(modal.body, 6, "gallery.section.icons")
	local names: { string } = {}
	for name in Icon.glyphs do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		Icon.new(icons, name :: Icon.Name, 36)
	end

	local text = section(modal.body, 7, "gallery.section.text")
	Text.new(text, "gallery.sample.shout", "Shout")
	Text.new(text, "gallery.sample.title", "Title")
	Text.new(text, "gallery.sample.number", "Number")
	Text.new(text, "gallery.sample.body", "Body")
	Text.new(text, "gallery.sample.small", "Small")
	Text.new(text, "gallery.sample.long", "Body", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local messages = section(modal.body, 8, "gallery.section.messages")
	local function message(key: string, onActivated: () -> ())
		Button.new(messages, { variant = "Small", content = key, onActivated = onActivated })
	end
	message("gallery.toast", function()
		Toast.show("gallery.toast.text", "Good")
	end)
	message("gallery.shout_warn", function()
		Shout.show("gallery.sample.shout", "Warn")
	end)
	message("gallery.shout_danger", function()
		Shout.show("gallery.sample.shout", "Danger", "bolt")
	end)
	message("gallery.modal", function()
		local window = Modal.open({ title = "gallery.modal.title", size = Vector2.new(560, 360) })
		Text.new(window.body, "gallery.sample.body", "Body")
	end)
end

return Gallery
