--!strict
-- Rules of a party pad (docs/01-Desain/Lobby.md §3). Same rules as SharedSpec: modules are passed in.

return function(PartyRules: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end

	-- Player 1 is new, 2 has a star in L01, 3 has stars in L01 and L02.
	local stars: { [number]: { [string]: number } } = { {}, { L01 = 1 }, { L01 = 3, L02 = 2 }, {}, {} }
	local function starsOf(userId: number): { [string]: number }
		return stars[userId]
	end
	local function partyOf(...: number): any
		local party = PartyRules.new()
		for _, userId in { ... } do
			PartyRules.join(party, userId, 0, starsOf)
		end
		return party
	end

	check(PartyRules.bestLevel({}) == "L01", "a new player starts at L01")
	check(PartyRules.bestLevel(stars[3]) == "L03", "the furthest open level")
	check(PartyRules.bestLevel({ L01 = 3, L02 = 3, L03 = 3 }) == "L03", "unreleased levels are never picked")

	-- Joining and leading
	local party = partyOf(1)
	check(party.state == "Choosing" and PartyRules.leader(party) == 1, "the first player leads")
	check(party.levelId == "L01" and PartyRules.hasIntern(party), "level and Intern are ready for one player")
	PartyRules.join(party, 2, 0, starsOf)
	check(PartyRules.leader(party) == 1 and not PartyRules.hasIntern(party), "no Intern with two players")
	check(party.levelId == "L01", "members do not change the level")

	-- Only the leader decides
	check(not PartyRules.start(party, 2, 1), "a member cannot start")
	check(not PartyRules.setFriendsOnly(party, 2, true, 1), "a member cannot close the pad")
	check(not PartyRules.remove(party, 2, 1, 1, starsOf), "a member cannot remove the leader")
	check(not PartyRules.select(partyOf(3, 2), 2, "L01", 1, starsOf), "a member cannot pick the level")
	check(not PartyRules.setIntern(party, 1, true, 1), "no Intern choice with two players")

	-- Levels follow the leader's stars
	party = partyOf(2)
	check(not PartyRules.select(party, 2, "L03", 1, starsOf), "a locked level is refused")
	check(not PartyRules.select(party, 2, "L99", 1, starsOf), "an unknown level is refused")
	check(PartyRules.select(party, 2, "L01", 1, starsOf) and party.levelId == "L01", "an open level is picked")
	PartyRules.fixLevel(party, starsOf)
	check(party.levelId == "L01", "a picked level stays")

	-- Full pad and friends only
	party = partyOf(1, 2, 3, 4)
	check(PartyRules.refusal(party, 5, 1, true) == "party.refused.full", "the fifth player is refused")
	party = partyOf(1)
	PartyRules.setFriendsOnly(party, 1, true, 1)
	check(PartyRules.refusal(party, 2, 1, false) == "party.refused.friends", "strangers are refused")
	check(PartyRules.refusal(party, 2, 1, true) == nil, "friends are welcome")

	-- Countdown
	party = partyOf(1, 2)
	check(PartyRules.start(party, 1, 100) and party.endsAt == 110, "ten seconds")
	check(not PartyRules.select(party, 1, "L01", 101, starsOf), "no level change during the countdown")
	check(PartyRules.refusal(party, 3, 106, true) == nil, "joining is fine while there is time")
	check(PartyRules.refusal(party, 3, 107, true) == "party.refused.leaving", "nobody joins in the last 3 seconds")
	check(PartyRules.step(party, 109.9) == nil, "not yet")
	check(PartyRules.step(party, 110) == "Depart" and party.state == "Teleporting", "departs at zero")
	check(PartyRules.step(party, 111) == nil, "departs once")
	check(PartyRules.refusal(party, 3, 111, true) == "party.refused.leaving", "a leaving party is closed")
	PartyRules.failed(party, 112, starsOf)
	check(party.state == "Choosing" and #party.members == 2, "a failed ride keeps the party")

	party = partyOf(1, 2)
	PartyRules.start(party, 1, 100)
	check(not PartyRules.cancel(party, 2, 101), "a member cannot cancel")
	check(PartyRules.cancel(party, 1, 101) and party.state == "Choosing" and party.endsAt == nil, "the leader can")

	-- Ready
	party = partyOf(1, 2)
	PartyRules.setReady(party, 2, true, 99)
	PartyRules.start(party, 1, 100)
	check(party.endsAt == 110, "one of two is ready")
	PartyRules.setReady(party, 1, true, 101)
	check(party.endsAt == 104, "everyone ready: 3 seconds")
	PartyRules.setReady(party, 1, false, 102)
	check(party.endsAt == 104, "taking it back does not add time")
	party = partyOf(1, 2)
	PartyRules.start(party, 1, 100)
	PartyRules.setReady(party, 1, true, 108)
	PartyRules.setReady(party, 2, true, 109)
	check(party.endsAt == 110, "ready never makes it longer")

	-- Leaving
	party = partyOf(1, 2, 3)
	PartyRules.start(party, 1, 100)
	PartyRules.leave(party, 2, 108, starsOf)
	check(party.state == "Countdown" and party.endsAt == 110, "a member leaving does not stop the countdown")
	PartyRules.leave(party, 1, 109, starsOf)
	check(party.state == "Choosing" and PartyRules.leader(party) == 3, "the leader leaving stops it")
	check(PartyRules.step(party, 110) == nil, "nobody is sent")
	party = partyOf(3, 1)
	check(party.levelId == "L03", "the leader's furthest level")
	PartyRules.leave(party, 3, 1, starsOf)
	check(party.levelId == "L01" and not PartyRules.start(party, 3, 2), "a new leader falls back to an open level")
	party = partyOf(2, 3)
	PartyRules.select(party, 2, "L01", 1, starsOf)
	PartyRules.leave(party, 2, 2, starsOf)
	check(party.levelId == "L01", "a new leader keeps a level they can play")
	PartyRules.leave(party, 3, 3, starsOf)
	check(party.state == "Empty" and PartyRules.leader(party) == nil, "an empty pad is reset")

	-- Removing
	party = partyOf(1, 2)
	check(not PartyRules.remove(party, 1, 1, 10, starsOf), "the leader cannot remove themselves")
	check(PartyRules.remove(party, 1, 2, 10, starsOf) and #party.members == 1, "the leader removes a member")
	check(PartyRules.refusal(party, 2, 69, true) == "party.refused.removed", "kept out for a minute")
	check(PartyRules.refusal(party, 2, 70, true) == nil, "then welcome again")

	-- A leader who does nothing
	party = partyOf(1, 2)
	check(PartyRules.step(party, 44) == nil, "44 seconds is fine")
	check(PartyRules.step(party, 45) == "Warn" and PartyRules.step(party, 46) == nil, "one warning at 45")
	check(PartyRules.step(party, 60) == "Idle", "moved at 60")
	PartyRules.setReady(party, 1, true, 59)
	check(PartyRules.step(party, 61) == nil, "any action resets the clock")

	return passed
end
