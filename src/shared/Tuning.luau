--!strict
-- Every gameplay number that is not owned by one level. Starting values, not playtested.
-- Units: studs, seconds, studs per second. Source: docs/00-Dasar/Kontrak-Inti.md §5 and docs/01-Desain/.
-- Pure data: no Roblox types, so it also loads outside Studio.

local Tuning = {
	Room = { width = 64, depth = 40 },

	Doctor = {
		walkSpeed = 18,
		carryPatientSpeed = 15,
		dashSpeed = 33,
		dashSeconds = 0.16,
		dashCooldown = 0.6,
		knockImmunity = 1.5,
		idleSeconds = 45, -- stops counting toward crew power
	},

	HighFive = { reach = 6.6, raiseSeconds = 0.9, speedMultiplier = 1.3, boostSeconds = 8, cooldown = 14 },

	-- Act target search, used by server and client.
	Reach = {
		frontRay = 4.5,
		patient = 5.8,
		item = 3,
		itemAhead = 1.6,
		machine = 3.5,
		serverMachine = 8.5, -- server-side limit, includes network delay
		serverPickup = 10,
	},

	Throw = {
		minRange = 4.5,
		maxRange = 28,
		aimAssistDegrees = 24,
		friendBiasDegrees = 4,
		calledAimAssistDegrees = 32, -- after the "Throw it to me!" ping
		calledSeconds = 4,
		gravity = 46,
		-- Items: one of these two, picked at random when the item is taken. `windup`: from the button until it
		-- leaves the hands. `range`: how far without a target. `ahead` and `height`: where it leaves the hands.
		-- `flips`: turns on the way to a friend, backward is positive. `spin`: radians per second otherwise.
		styles = {
			Under = { windup = 0.3, recover = 0.42, speed = 20, minSeconds = 0.5, maxSeconds = 1, range = 14, ahead = 1.9, height = 3.6, flips = 1, spin = 6 },
			Over = { windup = 0.27, recover = 0.43, speed = 36, minSeconds = 0.3, maxSeconds = 0.8, range = 18, ahead = 1.6, height = 5.6, flips = -2, spin = -11 },
		},
		releaseHeight = 3.5, -- patients
		item = { speed = 31, lift = 13, toMachineSeconds = 0.6, toFriendSeconds = 0.55 }, -- old, until `styles` is used everywhere
		patient = { speed = 28, lift = 15, toMachineSeconds = 0.77, toFriendSeconds = 0.77 },
		catchRadius = 2.8,
		catchHeight = 7,
		maxLead = 6, -- how far ahead of a running friend the throw is aimed
		-- After the flight: bouncing, tumbling, sliding. Shares are 0 to 1, losses are per second.
		fall = {
			bounce = 0.5,
			softBounce = 0.35, -- mattress
			keep = 0.8, -- of its sideways speed and spin, at each bounce
			softKeep = 0.08, -- the same on a mattress
			friction = 0.8,
			stickSpeed = 2.2, -- slower than this it does not bounce
			spinLoss = 2.6,
			slideLoss = 1.6,
			softLoss = 14,
			maxSeconds = 4.5,
		},
	},

	-- Throwing corner in the Lobby. Docs: docs/01-Desain/Lobby.md §6.
	Practice = {
		dollIdleSeconds = 20, -- an untouched doll goes back to the rack
		bedRestSeconds = 1.6, -- a doll lies on the bed this long before it goes back
		bedTravel = 4.5, -- the moving bed goes this far each way
		bedSeconds = 7, -- there and back
	},

	Items = { maxOnFloor = 24, floorLifetime = 45 }, -- lifetime: potions and donor hearts only

	Patient = {
		patience = 125,
		patienceWarnRatio = 0.2,
		calmedPatience = 25,
		floorDropPenalty = 5,
		rightPotionBonus = 15,
		wrongPotionPenalty = 15,
		reviveBonus = 25,
		sleepSeconds = 50,
		sleepWarnSeconds = 15,
		sleepAlarmSeconds = 7,
		wokenSpeed = 14,
		angrySpeed = 10,
		sleepwalkSpeed = 8,
		runWaypoints = 4,
		baseInRoom = 5, -- plus one per player
		noArrivalsBeforeEnd = 20,
	},

	-- Round coins for a discharged patient: (base + patienceBonus * patience left ratio) * streak.
	Pay = {
		base = {
			Tummy = 30,
			Flu = 35,
			BrokenBone = 45,
			Mystery = 50,
			Swallowed = 60,
			Appendix = 50,
			HeartSwap = 85,
			Sleepwalk = 45,
			Combo = 60,
			Magnetitis = 65,
		},
		patienceBonus = 20,
		streakStep = 0.1,
		streakMaxSteps = 5,
		lostPenalty = 20,
	},

	Arrest = { seconds = 24, rateDuringShock = 0.3, shockRadius = 5.6, shockKnockSeconds = 1.3 },

	Sneeze = {
		everySeconds = { 7, 10 },
		cloudRadius = 4.6,
		cloudSeconds = 5,
		infectRadius = 9,
		infectChance = 0.4,
		puddleChance = 0.5,
		doctorExposure = 1.1,
		doctorKnockSeconds = 0.6,
	},

	Puddle = {
		max = 12,
		snotSeconds = 34,
		jellySeconds = 26,
		mopRadius = 3,
		mopCoins = 2,
		slipSpeed = 6.6,
		slipSeconds = 0.8,
	},

	Kits = { perRoom = 3, sinkCapacity = 3 },

	Blackout = { sleepRate = 1.6 },

	-- target = what we design for, min = the server rejects anything faster.
	Tasks = {
		Checkup = { target = 4, min = 1.5, wrongPatience = 10 },
		PotionRecipe = { target = 4, min = 0.8, arrowsByChapter = { 4, 5, 6 } },
		CastWrap = { target = 5, min = 1.8, wrongPatience = 5, turns = 3, turnsWithHelper = 2 },
		XRayScan = { target = 4, min = 1.2, holdSeconds = 1, findRadius = 0.074 },
		GasDial = { target = 4, min = 1.2, wrongPatience = 4, hits = 3 },
		Surgery = { target = 9, min = 3, wrongPatience = 6, wrongSleep = 4 },
		AirPump = { target = 1.33, min = 1, sleepPerPump = 4 },
		ScrubKit = { target = 5, min = 1.5 },
		Shock = { target = 3, min = 0.8, hits = 2 },
		WireMatch = { target = 6, min = 1.5 },
		MixShake = { target = 5, min = 1.5 },
		MagnetHold = { target = 6, min = 3, wrongPatience = 5, holds = 2 },
	},

	-- Index = crew size 1 to 4.
	Chaos = {
		heatLimit = { 4, 5, 6, 7 },
		majorAtOnce = { 1, 1, 2, 2 },
		gapSeconds = { 25, 18, 15, 12 },
		gapSecondsWithIntern = 22,
		budgetByLevel = { 0, 0, 0, 4, 8, 3, 3, 4, 9, 12, 7, 7, 10, 9, 18 }, -- index = level order
		budgetMultiplier = { 0.75, 1, 1.15, 1.3 },
		quietStartRatio = 0.15,
		quietEndSeconds = 15,
	},

	-- heat: how much of Chaos.heatLimit it uses. cost: chaos budget, scheduled events only.
	Events = {
		RunawayPatient = { heat = 2, cost = 0, warnSeconds = 0 },
		Sneeze = { heat = 1, cost = 0, warnSeconds = 1 },
		RunawayTrolley = { heat = 1, cost = 1, warnSeconds = 2 },
		Ambulance = { heat = 3, cost = 3, warnSeconds = 5 },
		Conveyor = { heat = 0, cost = 0, warnSeconds = 0 },
		WakeUp = { heat = 2, cost = 0, warnSeconds = 0 },
		DirtyKits = { heat = 1, cost = 0, warnSeconds = 0 },
		CardiacArrest = { heat = 3, cost = 3, warnSeconds = 2 },
		Blackout = { heat = 3, cost = 3, warnSeconds = 3 },
		ShipTilt = { heat = 0, cost = 0, warnSeconds = 1 },
		Sleepwalk = { heat = 1, cost = 0, warnSeconds = 0 },
		Storm = { heat = 2, cost = 2, warnSeconds = 2 },
		MagnetPull = { heat = 1, cost = 0, warnSeconds = 0.5 },
		BigOutbreak = { heat = 3, cost = 4, warnSeconds = 4 },
	},

	Round = { secondsByChapter = { 180, 210, 240 }, internPower = 0.6, internJoinDelay = 10 },

	-- Saved Coins after a round. Docs: docs/05-Bisnis/Monetisasi.md §3.
	Coins = { roundBase = 30, roundPerStar = 25, chapterMultiplier = { 1, 1.2, 1.4 }, newStar = 75, daily = 100 },

	-- Party pads in the Lobby. Docs: docs/01-Desain/Lobby.md §3. Party size: TeleportContract.maxParty.
	Party = {
		joinSeconds = 0.5, -- standing on the pad this long joins the party
		countdownSeconds = 10,
		readySeconds = 3, -- countdown when everyone is ready, and nobody may join below it
		removedSeconds = 60, -- how long a removed player is kept out
		idleWarnSeconds = 45,
		idleSeconds = 60, -- the leader is moved off the pad
	},

	-- Lobby -> Hospital. Docs: docs/01-Desain/Lobby.md §5.
	Travel = {
		retrySeconds = { 1, 2, 4 }, -- wait before each new try for the whole party
		floodedSeconds = 15, -- Roblox asks for a longer wait
		backSeconds = 30, -- the waiting screen offers a way back
		giveUpSeconds = 60, -- the server stops waiting
		partyAgainSeconds = 60, -- "Party up again" after coming back
	},

	Server = { simulationHz = 20, positionTolerance = 1.35 },
}

-- Crew power: each player counts 1, the Intern counts 0.6.
function Tuning.crewPower(players: number, hasIntern: boolean): number
	return players + (if hasIntern then Tuning.Round.internPower else 0)
end

-- Level waves are written for 2 players. Returns when that wave arrives for this crew.
function Tuning.waveTime(at: number, crewPower: number): number
	return at * 1.5 / (0.5 + 0.5 * crewPower)
end

return Tuning
