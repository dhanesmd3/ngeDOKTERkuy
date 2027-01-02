--!strict
local ClinicCamera = require(script.ClinicCamera)
local Hands = require(script.Hands)
local Hud = require(script.Hud)
local Models = require(script.Models)
local RoomView = require(script.RoomView)

ClinicCamera.start()
Hands.start()
task.spawn(Hud.start)
Models.load({
	"Item_PotionBlue", "Item_PotionYellow", "Item_PotionPink",
	"Item_DollBrave", "Item_DollBunny", "Item_DollCool", "Item_DollGrumpy", "Item_DollLaugh", "Item_DollSleepy",
})
RoomView.start()
print("[Clinic] client ready")
