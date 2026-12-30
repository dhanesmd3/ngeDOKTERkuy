--!strict
-- Every shared data type. Docs: docs/03-Teknis/Kontrak-Data.md. Change both together.
-- Ids come from docs/00-Dasar/Kontrak-Inti.md and never change once saved data uses them.

-- Ids ------------------------------------------------------------------------

export type LevelId =
	"L01" | "L02" | "L03" | "L04" | "L05"
	| "L06" | "L07" | "L08" | "L09" | "L10"
	| "L11" | "L12" | "L13" | "L14" | "L15"

export type MachineId =
	"Bed"
	| "PotionCabinet"
	| "ExitDoor"
	| "PotionMachine"
	| "MopStation"
	| "CastStation"
	| "XRay"
	| "Anesthesia"
	| "OpTable"
	| "KitRack"
	| "Sink"
	| "Defib"
	| "FuseBox"
	| "OrganFridge"
	| "BoosterBlaster"
	| "Mixer"
	| "MRI"

export type TaskId =
	"Checkup"
	| "PotionRecipe"
	| "CastWrap"
	| "XRayScan"
	| "GasDial"
	| "Surgery"
	| "AirPump"
	| "ScrubKit"
	| "Shock"
	| "WireMatch"
	| "MixShake"
	| "MagnetHold"

export type IllnessId =
	"Tummy"
	| "Flu"
	| "BrokenBone"
	| "Mystery"
	| "Swallowed"
	| "Appendix"
	| "HeartSwap"
	| "Sleepwalk"
	| "Combo"
	| "Magnetitis"

export type StepId = "Checkup" | "Potion" | "Cast" | "XRay" | "Anesthesia" | "Surgery" | "Booster" | "MRI"

export type EventId =
	"RunawayPatient"
	| "Sneeze"
	| "RunawayTrolley"
	| "Ambulance"
	| "Conveyor"
	| "WakeUp"
	| "DirtyKits"
	| "CardiacArrest"
	| "Blackout"
	| "ShipTilt"
	| "Sleepwalk"
	| "Storm"
	| "MagnetPull"
	| "BigOutbreak"

export type TraitId =
	"Ticklish" | "Chatty" | "Heavy" | "Bouncy" | "GasShy" | "LightSleeper" | "Twins" | "Celebrity"

export type PotionColor = "Blue" | "Yellow" | "Pink" | "Green" | "Purple" | "Orange"

export type ItemKind = "Potion" | "MixedPotion" | "Kit" | "DirtyKit" | "DonorHeart" | "Mop" | "Paddles"

export type PingKind = "Help" | "ThrowToMe" | "Need" | "OnIt"

-- Level data ----------------------------------------------------------------------
-- Same shape as docs/Templates/Template-Level.md. One file per level: src/hospital/shared/Levels/<Lxx>.luau

export type TutorialEvent =
	"NearTarget"
	| "TaskStarted"
	| "TaskCompleted"
	| "ItemTaken"
	| "ItemPlaced"
	| "PatientTaken"
	| "PatientPlaced"
	| "PatientDischarged"
	| "PatientRevived"
	| "PotionGiven"
	| "PuddleCleaned"
	| "BoosterHit"

export type LevelMachine = {
	id: MachineId,
	count: number, -- must match the anchors in the map
	cabinetStock: number?, -- PotionCabinet only: bottles per color, nil = endless
	sterileForever: boolean?, -- OpTable only
}

export type LevelChaos = {
	id: EventId,
	at: { number }, -- round seconds, not scaled by crew. {} = always on or caused by players
	illnesses: { IllnessId }?, -- patients this event brings, every time it runs
	strength: number?, -- multiplier for the numbers in Tuning, nil = 1
}

export type Wave = {
	at: number, -- seconds for 2 players, scaled by Tuning.waveTime
	illness: IllnessId,
	count: number,
	startAt: MachineId?, -- tutorial only: earlier steps are already done
	potion: PotionColor?, -- nil = random
	xrayResult: ("Cast" | "Potion")?, -- nil = random
}

export type TutorialStep = {
	key: string,
	target: MachineId,
	text: string,
	advance: TutorialEvent,
	event: EventId?, -- started when this step begins, free of schedule and budget
}

export type LevelDef = {
	id: LevelId,
	chapter: number,
	order: number,
	name: string,
	durationSeconds: number,
	mapAsset: string, -- file name in assets/maps
	newMachine: { MachineId },
	machines: { LevelMachine },
	chaos: { LevelChaos },
	waves: { Wave }, -- waves[1] is the tutorial patient
	starCoins: { [number]: { number } }, -- [players] = coins for 1, 2 and 3 stars
	tutorial: { TutorialStep },
}

-- Round state (server side) ----------------------------------------------------

export type PatientPlace = "Arriving" | "Placed" | "Held" | "Flying" | "Floor" | "Running" | "Wandering" | "Gone"
export type GoneReason = "Discharged" | "RanAway" | "Transferred"

export type Patient = {
	id: string,
	model: Model,
	illness: IllnessId, -- server only until Checkup is done
	steps: { StepId },
	stepIndex: number,
	place: PatientPlace,
	machine: Machine?, -- set while Placed
	holder: Doctor?, -- set while Held
	goneReason: GoneReason?,
	patience: number,
	sleep: number?,
	arrestLeft: number?,
	infected: boolean,
	calmed: boolean,
	surgeryPhase: number,
	potion: PotionColor,
	trait: TraitId?,
	workedBy: Doctor?,
}

export type Item = {
	id: string,
	kind: ItemKind,
	color: PotionColor?, -- Potion and MixedPotion only
	model: Model,
	holder: Doctor?,
}

-- One doctor is a player or the Intern. `player` is nil for the Intern.
export type Doctor = {
	id: string,
	player: Player?,
	character: Model,
	item: Item?,
	patient: Patient?,
	session: TaskSession?,
	knockedUntil: number,
}

-- One placed machine. A level can have several of the same `id`.
export type Machine = {
	key: string, -- unique in the map, e.g. "Bed2"
	id: MachineId,
	model: Model,
	patient: Patient?,
	operator: Doctor?,
	helper: Doctor?,
	state: { [string]: any }, -- owned by the machine module, nobody else writes it
}

export type TaskSession = {
	id: number,
	taskId: TaskId,
	moduleId: MachineId, -- module that owns the task; differs from machine.id only for `treats`
	doctor: Doctor,
	machine: Machine, -- where it happens
	patient: Patient?,
	openedAt: number, -- os.clock()
	params: { [string]: any }, -- sent to the client
	secret: { [string]: any }, -- never sent
	mistakes: number,
}

-- Module contracts ---------------------------------------------------------------

-- What the Hospital core offers to machine and event modules. Modules never require core files.
export type RoundContext = {
	level: LevelDef,
	random: Random,
	machines: { Machine },
	patients: { [string]: Patient },
	doctors: { Doctor },
	now: () -> number, -- seconds since the round started
	crewPower: () -> number,
	isPowered: () -> boolean,
	setPowered: (on: boolean) -> (),
	giveItem: (doctor: Doctor, kind: ItemKind, color: PotionColor?) -> Item?,
	removeItem: (item: Item) -> (),
	completeStep: (patient: Patient, step: StepId) -> (),
	addPatience: (patient: Patient, amount: number) -> (),
	setSleep: (patient: Patient, seconds: number?) -> (),
	discharge: (patient: Patient) -> (),
	runAway: (patient: Patient, cause: "Woke" | "Angry") -> (),
	spawnPatients: (count: number, illness: IllnessId?) -> (),
	addPuddle: (position: Vector3, kind: "Snot" | "Jelly") -> (),
	addCoins: (amount: number, position: Vector3) -> (),
	knock: (doctor: Doctor, cause: string, seconds: number, velocity: Vector3) -> (),
	push: (position: Vector3, size: Vector3, velocity: Vector3) -> (), -- one simulation step
	closeTask: (machine: Machine, reason: string) -> (),
	notice: (doctor: Doctor?, key: string, tone: "Info" | "Good" | "Bad") -> (), -- nil = everyone
}

-- src/hospital/server/Machines/<Id>.luau
export type MachineModule = {
	id: MachineId,
	powered: boolean, -- stops working during a blackout
	holdsPatient: boolean,
	step: StepId?, -- the patient step this machine completes
	taskId: TaskId?,
	helperTaskId: TaskId?,
	botPolicy: "Always" | "Emergency" | "Never", -- may the Intern work here
	setup: ((ctx: RoundContext, machine: Machine) -> ())?,
	-- Would this item be taken right now? No side effects: aim assist and highlights call it often.
	accepts: ((ctx: RoundContext, machine: Machine, item: Item) -> boolean)?,
	-- The item was put or thrown in after `accepts` said yes.
	receive: ((ctx: RoundContext, machine: Machine, item: Item, doctor: Doctor?) -> ())?,
	-- Empty-handed Act. Returns false plus a localization key when nothing happened.
	canUse: ((ctx: RoundContext, machine: Machine, doctor: Doctor) -> (boolean, string?))?,
	use: ((ctx: RoundContext, machine: Machine, doctor: Doctor) -> ())?, -- machines without a task
	-- Task opens by using this item on this patient, wherever the patient lies (Defib paddles).
	treats: ((ctx: RoundContext, item: Item, patient: Patient) -> boolean)?,
	openTask: ((ctx: RoundContext, session: TaskSession) -> ())?, -- fills params and secret
	stepTask: ((ctx: RoundContext, session: TaskSession, kind: string, value: number?) -> ())?,
	-- True = accepted. The core already checked owner, distance and minimum time.
	checkTask: ((ctx: RoundContext, session: TaskSession, answer: { [string]: any }) -> boolean)?,
	finishTask: ((ctx: RoundContext, session: TaskSession, answer: { [string]: any }) -> ())?,
}

-- src/hospital/server/Events/<Id>.luau
export type EventModule = {
	id: EventId,
	kind: "Scheduled" | "Consequence" | "Environment",
	major: boolean, -- counts toward Tuning.Chaos.majorAtOnce
	-- heat, cost and warnSeconds live in Tuning.Events[id]
	canStart: ((ctx: RoundContext) -> boolean)?,
	start: (ctx: RoundContext, params: { [string]: any }) -> (),
	step: ((ctx: RoundContext, dt: number) -> boolean)?, -- return true when the event is over
	stop: ((ctx: RoundContext) -> ())?, -- also called when the round ends
}

-- src/hospital/client/Tasks/<TaskId>.luau
export type TaskClient = {
	id: TaskId,
	-- Builds the task inside `panel` and returns the cleanup function.
	open: (panel: Frame, params: { [string]: any }, api: TaskApi) -> () -> (),
}
-- Input is already merged: mouse, touch and gamepad all move the same pointer.
export type TaskApi = {
	pointer: () -> Vector2, -- 0 to 1 inside the panel
	isPressed: () -> boolean,
	onPress: (callback: () -> ()) -> (),
	onRelease: (callback: () -> ()) -> (),
	onArrow: (callback: (direction: "U" | "D" | "L" | "R") -> ()) -> (),
	step: (kind: string, value: number?) -> (), -- TaskStep
	finish: (answer: { [string]: any }) -> (), -- TaskFinish
	cancel: () -> (),
}

-- src/hospital/client/Events/<Id>.luau
export type EventClient = {
	id: EventId,
	onPhase: (phase: EventPhase, data: { [string]: any }) -> (),
}
export type EventPhase = "Warn" | "Start" | "End"

-- Results and teleport -------------------------------------------------------------

export type RoundResult = {
	levelId: LevelId,
	roundCoins: number,
	stars: number, -- 0 to 3
	playerCount: number,
	discharged: number,
	lost: number,
	bestStreak: number,
	seed: number,
}

export type TeleportData = {
	version: number,
	levelId: LevelId,
	leaderUserId: number,
	partyUserIds: { number },
	botEnabled: boolean,
}

-- Saved player data -------------------------------------------------------------------

-- bestCoins: best round coins for 1, 2, 3 and 4 players.
export type LevelProgress = { stars: number, bestCoins: { number }, plays: number }

export type PlayerProfile = {
	version: number,
	coins: number,
	levels: { [string]: LevelProgress }, -- key: LevelId
	owned: { [string]: boolean }, -- key: cosmetic id
	equipped: { [string]: string }, -- slot -> cosmetic id
	skills: { [string]: number }, -- skill id -> rank 1 to 3
	activeSkills: { string },
	lessonTickets: number,
	teamTokens: number,
	vipClaims: { [string]: string }, -- "2027-03" -> cosmetic id
	lastDailyBonus: string, -- UTC date "2027-03-14", "" = never
	purchaseHistory: { [string]: number }, -- PurchaseId -> os.time()
	settings: { [string]: any },
	seen: { [string]: boolean }, -- tutorials and one-time messages
}

return {}
