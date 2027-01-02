--!strict
-- Looks down at the machine wall: the whole room with a keyboard or gamepad, following the doctor on touch screens.
-- Docs: docs/01-Desain/Kontrol-dan-Kamera.md §4.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Layout = require(ReplicatedStorage.Clinic.Layout)
local Ward = require(ReplicatedStorage.Clinic.Ward)

local FOV = 35
local DOWN = math.rad(58)
local HALF = math.tan(math.rad(FOV / 2))
local BACK = Vector3.new(0, math.sin(DOWN), math.cos(DOWN))
local EDGE = 3
local PHONE_WIDTH = 42
local NARROW = 1.3 -- width by height: below this the whole room gets too small
local AHEAD, TO_WALL = 4, 4
local UNDER_HUD = 7 -- looks this much past the back wall, so the clock and coins do not cover the beds
local FOLLOW_SECONDS = 0.18
local STILL = 1.5
local PERSPECTIVE = 10 -- the front of the room is closer to the camera than its middle

local ClinicCamera = {}

function ClinicCamera.start()
	local me = Players.LocalPlayer
	local focus = Vector3.zero
	RunService:BindToRenderStep("ClinicCamera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local camera = workspace.CurrentCamera
		local aspect = camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FOV
		local distance: number, target: Vector3
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch or aspect < NARROW then
			distance = PHONE_WIDTH / (2 * HALF * aspect)
			local root = Ward.rootOf(me)
			if root then
				local sideways = math.max(0, Layout.width / 2 + EDGE + 2 - PHONE_WIDTH / 2)
				local deep = math.max(0, Layout.depth / 2 + EDGE - distance * HALF / math.sin(DOWN))
				local wanted = root.Position + root.CFrame.LookVector * AHEAD - Vector3.new(0, 0, TO_WALL)
				wanted = Vector3.new(math.clamp(wanted.X, -sideways, sideways), 0, math.clamp(wanted.Z, -deep - UNDER_HUD, deep))
				if (wanted - focus).Magnitude > STILL then
					focus = focus:Lerp(wanted, 1 - math.exp(-dt / FOLLOW_SECONDS))
				end
			end
			target = focus
		else
			local forWidth = (Layout.width + 2 * EDGE) / (2 * HALF * aspect)
			local forDepth = ((Layout.depth + 2 * EDGE) * math.sin(DOWN) + 4) / (2 * HALF)
			distance = math.max(forWidth, forDepth) + PERSPECTIVE
			target = Vector3.new(0, 0, -0.6)
		end
		camera.CFrame = CFrame.lookAt(target + BACK * distance, target)
		camera.Focus = CFrame.new(target)
	end)
end

return ClinicCamera
