---@meta _
-- globals we define are private to our plugin!
---@diagnostic disable: lowercase-global

-- Challenge encounters (PerfectClear, EliteChallenge, TimeChallenge) normally belong to a
-- challenge switch obstacle placed in the room (encounter.Switch). When activated from the
-- menu there is no switch, so guard the functions that assume one exists.

modutil.mod.Path.Wrap("ChallengeEncounterStartPresentation", function(base, eventSource, ...)
	if eventSource and eventSource.Switch == nil then
		eventSource.Switch = { ObjectId = CurrentRun.Hero.ObjectId, IsActivateEncounterStub = true }
	end
	return base(eventSource, ...)
end)

modutil.mod.Path.Wrap("EndChallengeEncounter", function(base, challengeEncounter, ...)
	if challengeEncounter and (challengeEncounter.Switch == nil or challengeEncounter.Switch.IsActivateEncounterStub) then
		-- No real switch: do only the parts that don't need one.
		if challengeEncounter.EndedEarly then
			return
		end
		thread(MarkObjectiveComplete, challengeEncounter.EncounterType)
		ChallengeEncounterEndPresentation(challengeEncounter)
		return
	end
	return base(challengeEncounter, ...)
end)
