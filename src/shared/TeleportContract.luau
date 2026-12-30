--!strict
-- Lobby -> Hospital TeleportData. Pure logic: builds it, validates it, picks the level to run.
-- TeleportData can be forged by a client, so it only counts as a request.

local LevelCatalog = require("./LevelCatalog")
local Types = require("./Types")

local VERSION = 1
local MAX_PARTY = 4

local TeleportContract = {}
TeleportContract.version = VERSION
TeleportContract.maxParty = MAX_PARTY

local function isUserId(value: unknown): boolean
	-- Studio test players have negative ids.
	return type(value) == "number" and value % 1 == 0 and value ~= 0
end

-- Returns clean data, or nil and the reason (for logs only).
function TeleportContract.validate(raw: unknown): (Types.TeleportData?, string?)
	if type(raw) ~= "table" then
		return nil, "missing"
	end
	local data = raw :: { [any]: any }
	if data.version ~= VERSION then
		return nil, "version"
	end
	if type(data.levelId) ~= "string" or not LevelCatalog.get(data.levelId) then
		return nil, "levelId"
	end
	if type(data.botEnabled) ~= "boolean" then
		return nil, "botEnabled"
	end
	if not isUserId(data.leaderUserId) then
		return nil, "leaderUserId"
	end
	if type(data.partyUserIds) ~= "table" then
		return nil, "partyUserIds"
	end

	local party: { number } = {}
	local seen: { [number]: boolean } = {}
	for _, userId in data.partyUserIds do
		if not isUserId(userId) or seen[userId] or #party >= MAX_PARTY then
			return nil, "partyUserIds"
		end
		seen[userId] = true
		table.insert(party, userId)
	end
	if not seen[data.leaderUserId] then
		return nil, "leaderNotInParty"
	end

	return {
		version = VERSION,
		levelId = data.levelId :: Types.LevelId,
		leaderUserId = data.leaderUserId,
		partyUserIds = party,
		botEnabled = data.botEnabled,
	}, nil
end

-- Lobby side. Errors on bad input because that is a bug in our own code.
function TeleportContract.build(
	levelId: Types.LevelId,
	leaderUserId: number,
	partyUserIds: { number },
	botEnabled: boolean
): Types.TeleportData
	local data, reason = TeleportContract.validate({
		version = VERSION,
		levelId = levelId,
		leaderUserId = leaderUserId,
		partyUserIds = partyUserIds,
		botEnabled = botEnabled,
	})
	assert(data, `invalid TeleportData: {reason}`)
	return data
end

-- Hospital side. `senderUserId` is the player whose join data carried `raw`; only the leader's copy counts.
-- `leaderStars` comes from the leader's saved profile, never from TeleportData.
function TeleportContract.resolveLevel(
	raw: unknown,
	senderUserId: number,
	leaderStars: LevelCatalog.StarsByLevel
): (Types.LevelId, string?)
	local data, reason = TeleportContract.validate(raw)
	if not data then
		return LevelCatalog.firstLevelId, reason
	end
	if data.leaderUserId ~= senderUserId then
		return LevelCatalog.firstLevelId, "notLeader"
	end
	if not LevelCatalog.canPlay(leaderStars, data.levelId) then
		return LevelCatalog.firstLevelId, "locked"
	end
	return data.levelId, nil
end

return TeleportContract
