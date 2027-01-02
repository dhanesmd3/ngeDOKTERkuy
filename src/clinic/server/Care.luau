--!strict
-- Patients: in through the door, onto a bed, checked, given a bottle, carried to the Exit. And what Act does.
-- Clients see on a patient: Bed, Stage, Potion (after the check), Patience (0 to 1), Walk ("In" or "Out") with WalkAt,
-- and CheckAt while somebody checks. Docs: docs/02-Level/L01-First-Day.md.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Carry = require(script.Parent.Carry)
local ClinicRules = require(ReplicatedStorage.Clinic.ClinicRules)
local Layout = require(ReplicatedStorage.Clinic.Layout)
local Net = require(ReplicatedStorage.Shared.Net)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Ward = require(ReplicatedStorage.Clinic.Ward)

type Stage = "Walk" | "New" | "Needs" | "Cured" | "Leave"
type Patient = {
	thing: Carry.Thing,
	bed: number?,
	stage: Stage,
	potion: ClinicRules.Potion,
	patience: number,
	calm: boolean, -- the first patient: patience stands still
	walkEnds: number,
	check: { player: Player, endsAt: number }?,
}

local FACES = { "Brave", "Bunny", "Cool", "Grumpy", "Laugh", "Sleepy" }
local CHECK_LEAVE = 11 -- farther from the patient than this stops the check; more than Reach.serverPickup, or it stops at once
local LONG_ENOUGH = 0.2

local Care = {}

Care.on = {
	discharged = function(_patience: number, _position: Vector3) end,
	lost = function(_position: Vector3) end,
}

local patients: { Patient } = {}
local isOpen = false
local face = 0

local function flatDistance(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

local function effect(name: string, position: Vector3, value: any)
	Net.get("Effect"):FireAllClients({ name = name, position = position, value = value })
end

local function setStage(patient: Patient, stage: Stage)
	patient.stage = stage
	patient.thing.model:SetAttribute("Stage", stage)
end

local function setBed(patient: Patient, bed: number?)
	patient.bed = bed
	patient.thing.model:SetAttribute("Bed", bed)
end

local function patientOf(thing: Carry.Thing): Patient?
	for _, patient in patients do
		if patient.thing == thing then
			return patient
		end
	end
	return nil
end

local function patientIn(bed: number): Patient?
	for _, patient in patients do
		if patient.bed == bed then
			return patient
		end
	end
	return nil
end

local function forget(patient: Patient)
	table.remove(patients, table.find(patients, patient) :: number)
	Carry.remove(patient.thing)
end

local function annoy(patient: Patient, amount: number)
	if not patient.calm then
		patient.patience = math.clamp(patient.patience - amount, 0, Tuning.Patient.patience)
	end
end

function Care.count(): number
	return #patients
end

function Care.freeBed(): number?
	for bed = 1, #Layout.beds do
		if not patientIn(bed) then
			return bed
		end
	end
	return nil
end

function Care.admit(bed: number, potion: ClinicRules.Potion, calm: boolean)
	face = face % #FACES + 1
	local thing = Carry.add("Patient", "Item_Doll" .. FACES[face], Ward.patientScale, Ward.lying(bed))
	local now = workspace:GetServerTimeNow()
	local patient: Patient = {
		thing = thing,
		stage = "Walk",
		potion = potion,
		patience = Tuning.Patient.patience,
		calm = calm,
		walkEnds = now + Ward.walkSeconds(bed, false),
	}
	table.insert(patients, patient)
	setBed(patient, bed)
	setStage(patient, "Walk")
	thing.model:SetAttribute("Patience", 1)
	thing.model:SetAttribute("Walk", "In")
	thing.model:SetAttribute("WalkAt", now)
end

-- Returns true when the bottle is used up.
local function give(patient: Patient, bottle: Carry.Thing): boolean
	local position = patient.thing.body.Position
	if patient.stage ~= "Needs" then
		effect("CheckFirst", position, 0)
		return false
	end
	Carry.remove(bottle)
	if bottle.model:GetAttribute("Potion") == patient.potion then
		annoy(patient, -Tuning.Patient.rightPotionBonus)
		setStage(patient, "Cured")
		effect("Cured", position, 0)
	else
		annoy(patient, Tuning.Patient.wrongPotionPenalty)
		effect("Wrong", position, 0)
	end
	return true
end

local function actOnPatient(player: Player, root: BasePart, patient: Patient, held: Carry.Thing?)
	if held then
		if held.kind == "Potion" and not held.swing and patient.bed then
			give(patient, held)
		end
	elseif patient.stage == "New" and not patient.check then
		patient.check = { player = player, endsAt = workspace:GetServerTimeNow() + ClinicRules.checkSeconds }
		patient.thing.model:SetAttribute("CheckAt", workspace:GetServerTimeNow())
	elseif patient.stage == "Cured" and not patient.thing.holder then
		setBed(patient, nil)
		Carry.hold(patient.thing, player, root)
	end
end

local function onAct(player: Player, payload: any)
	local root = Ward.rootOf(player)
	if not isOpen or not root then
		return
	end
	local id, held = payload.targetId, Carry.heldBy(player)
	local shelf = Layout.shelves[id]
	if shelf then
		if not held and flatDistance(shelf, root.Position) <= Tuning.Reach.serverMachine then
			local bottle = Carry.add("Potion", "Item_Potion" .. id, 1, root.CFrame)
			bottle.model:SetAttribute("Potion", id)
			Carry.hold(bottle, player, root)
		end
		return
	end
	local thing = Carry.find(id)
	if not thing or flatDistance(Carry.positionOf(thing), root.Position) > Tuning.Reach.serverPickup then
		return
	end
	local patient = patientOf(thing)
	if patient then
		actOnPatient(player, root, patient, held)
	elseif not held and thing.model:GetAttribute("Free") then
		Carry.hold(thing, player, root)
	end
end

local function landed(thing: Carry.Thing, bed: number?, _thrower: Player): boolean
	local patient, inBed = patientOf(thing), if bed then patientIn(bed) else nil
	if patient then
		if bed and not inBed then
			Carry.place(thing, Ward.lying(bed), false)
			setBed(patient, bed)
			return true
		elseif not bed then
			annoy(patient, Tuning.Patient.floorDropPenalty)
			effect("Drop", thing.body.Position, 0)
		end
		return false
	end
	return inBed ~= nil and give(inBed, thing)
end

local function moved(thing: Carry.Thing, position: Vector3): boolean
	local patient = patientOf(thing)
	if patient and patient.stage == "Cured" and Ward.onExit(position) then
		local patience = patient.patience
		forget(patient)
		Care.on.discharged(patience, position)
		return true
	end
	return false
end

local function stepCheck(patient: Patient, now: number)
	local check = patient.check
	if not check then
		return
	end
	local root = Ward.rootOf(check.player)
	local isHere = root and flatDistance(root.Position, patient.thing.body.Position) <= CHECK_LEAVE
	if not isHere or check.player:GetAttribute("Holding") or now >= check.endsAt then
		patient.check = nil
		patient.thing.model:SetAttribute("CheckAt", nil)
		if isHere and now >= check.endsAt then
			patient.thing.model:SetAttribute("Potion", patient.potion)
			setStage(patient, "Needs")
			effect("Checked", patient.thing.body.Position, 0)
		end
	end
end

local function stepPatient(patient: Patient, now: number, dt: number)
	local thing = patient.thing
	if patient.stage == "Walk" or patient.stage == "Leave" then
		if now >= patient.walkEnds then
			thing.model:SetAttribute("WalkAt", nil)
			if patient.stage == "Leave" then
				forget(patient)
			else
				setStage(patient, "New")
			end
		end
		return
	end
	stepCheck(patient, now)
	annoy(patient, dt)
	local share = patient.patience / Tuning.Patient.patience
	if math.abs(share - thing.model:GetAttribute("Patience")) > LONG_ENOUGH / 20 then
		thing.model:SetAttribute("Patience", share)
	end
	if patient.patience <= 0 and not thing.holder and not thing.flight then
		local position = thing.body.Position
		local bed = patient.bed
		patient.check = nil
		thing.model:SetAttribute("CheckAt", nil)
		if bed then
			setStage(patient, "Leave")
			patient.walkEnds = now + Ward.walkSeconds(bed, true)
			thing.model:SetAttribute("Walk", "Out")
			thing.model:SetAttribute("WalkAt", now)
		else
			forget(patient)
		end
		Care.on.lost(position)
	end
end

function Care.step(now: number, dt: number)
	for _, patient in table.clone(patients) do
		stepPatient(patient, now, dt)
	end
	for _, model in Ward.things() do
		local thing = Carry.find(model.Name)
		local isLeft = thing and thing.kind == "Potion" and not thing.flight and model:GetAttribute("Free")
		if thing and isLeft and now - thing.restAt > Tuning.Items.floorLifetime then
			Carry.remove(thing)
		end
	end
end

function Care.open()
	isOpen = true
end

-- Ends the shift: everything out of the hands and out of the room.
function Care.close()
	isOpen = false
	patients = {}
	Carry.clear()
end

function Care.start()
	Carry.on.landed = landed
	Carry.on.moved = moved
	Carry.on.effect = effect
	Carry.start()
	Net.onServer("Act", onAct)
	Players.PlayerRemoving:Connect(function(player)
		for _, patient in patients do
			if patient.check and patient.check.player == player then
				patient.check = nil
				patient.thing.model:SetAttribute("CheckAt", nil)
			end
		end
	end)
end

return Care
