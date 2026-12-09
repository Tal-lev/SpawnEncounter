---@meta _
-- globals we define are private to our plugin!
---@diagnostic disable: lowercase-global

-- this file will be reloaded if it changes during gameplay,
-- 	so only assign to values or define things here.

function mod.LoadBiomePackages(biome)
	if biome == "Erebus" then
		LoadPackages({ Name = "BiomeF", IgnoreAssert = true })
	elseif biome == "Oceanus" then
		LoadPackages({ Name = "BiomeG", IgnoreAssert = true })
	elseif biome == "Mourning_Fields" then
		LoadPackages({ Name = "BiomeH", IgnoreAssert = true })
	elseif biome == "Tartarus" then
		LoadPackages({ Name = "BiomeI", IgnoreAssert = true })
		LoadPackages({ Name = "BiomeIHouse", IgnoreAssert = true })
		LoadPackages({ Name = "Chronos", IgnoreAssert = true })
		LoadPackages({ Name = "BiomeC", IgnoreAssert = true })
	elseif biome == "Ephyra" then
		LoadPackages({ Name = "BiomeN", IgnoreAssert = true })
	elseif biome == "Sea" then
		LoadPackages({ Name = "BiomeO", IgnoreAssert = true })
	elseif biome == "Mount_Olympus" then
		LoadPackages({ Name = "BiomeP", IgnoreAssert = true })
	elseif biome == "Summit" then
		LoadPackages({ Name = "BiomeQ", IgnoreAssert = true })
		LoadPackages({ Name = "BiomeQEnding", IgnoreAssert = true })
	elseif biome == "Asphodel" then
		LoadPackages({ Name = "BiomeB", IgnoreAssert = true })
	elseif biome == "Tartarus_H1" or biome == "Asphodel_H1" or biome == "Elysium" or biome == "Styx" then
		LoadPackages({ Name = "RoomManagerModsNikkelMHadesBiomes", IgnoreAssert = true })
		LoadPackages({ Name = "NikkelM-HadesBiomesFxOriginal", IgnoreAssert = true })
		LoadPackages({ Name = "NikkelM-HadesBiomesFxModded", IgnoreAssert = true })
		LoadPackages({ Name = "TartarusModsNikkelMHadesBiomes", IgnoreAssert = true })
		LoadPackages({ Name = "AsphodelModsNikkelMHadesBiomes", IgnoreAssert = true })
		LoadPackages({ Name = "ElysiumModsNikkelMHadesBiomes", IgnoreAssert = true })
		LoadPackages({ Name = "StyxModsNikkelMHadesBiomes", IgnoreAssert = true })
		LoadPackages({ Name = "BiomeB", IgnoreAssert = true })
	elseif biome == "Wirral" then
		LoadPackages({ Name = "JarlUlsfark-SWORNConstructs_BiomeWirralForest", IgnoreAssert = true })
	elseif biome == "Cornwall" then
		LoadPackages({ Name = "JarlUlsfark-SWORNConstructs_BiomeCornwallTownship", IgnoreAssert = true })
	elseif biome == "DeepHarbor" then
		LoadPackages({ Name = "JarlUlsfark-SWORNConstructs_BiomeDeepHarbor", IgnoreAssert = true })
	elseif biome == "Camelot" then
		LoadPackages({ Name = "JarlUlsfark-SWORNConstructs_BiomeCamelot", IgnoreAssert = true })
	end
end

function mod.ActivateEncounter(functionArgs, triggerArgs)
	if not CurrentRun or not CurrentRun.CurrentRoom then
		return
	end

	local encounterName = functionArgs.encounter
	local biome = functionArgs.biome
	if not encounterName then
		return
	end

	local encounterData = EncounterData[encounterName]
	if not encounterData then
		return
	end

	mod.LoadBiomePackages(biome)

	local currentRoom = CurrentRun.CurrentRoom
	currentRoom.SpawnThreads = currentRoom.SpawnThreads or {}
	currentRoom.SpawnPoints = currentRoom.SpawnPoints or {}
	currentRoom.ActiveEncounters = currentRoom.ActiveEncounters or {}
	currentRoom.EncountersOccurredCache = currentRoom.EncountersOccurredCache or {}
	CurrentRun.EncountersOccurredCache = CurrentRun.EncountersOccurredCache or {}
	CurrentRun.EncountersCompletedCache = CurrentRun.EncountersCompletedCache or {}
	GameState.EncountersCompletedCache = GameState.EncountersCompletedCache or {}

	if MapState and IsEmpty(MapState.SpawnPoints) and CurrentRun.Hero then
		local offset = CalcOffset(math.rad(GetAngle({ Id = CurrentRun.Hero.ObjectId })), 500)
		local fallbackSpawnPoint = SpawnObstacle({
			Name = "InvisibleTarget",
			DestinationId = CurrentRun.Hero.ObjectId,
			OffsetX = offset.X,
			OffsetY = offset.Y,
			ForceToValidLocation = true,
		})
		if fallbackSpawnPoint then
			MapState.SpawnPoints = { fallbackSpawnPoint }
		end
	end

	local encounter = SetupEncounter(encounterData, currentRoom)
	encounter.Completed = false

	local challengeSwitch = nil
	if mod.GetChallengeSwitchName(encounter) then
		-- Challenge encounters are tied to a challenge switch object in the room.
		challengeSwitch = mod.EnsureChallengeSwitch(encounter, currentRoom)
	else
		currentRoom.Encounter = encounter
		if RecordEncounter then
			RecordEncounter(CurrentRun, encounter)
		end
	end

	-- StartEncounter does not run room-start events (RoomLogic.lua StartRoom), which
	-- spawn encounter NPCs (Nemesis, Heracles, ...) that the encounter events rely on.
	local startData = EncounterData[encounter.Name] or encounter
	-- Some encounters (e.g. NemesisCombatH, the Fields variant) already spawn their NPC
	-- inside UnthreadedEvents, so skip those functions here to avoid duplicates.
	local alreadyHandled = {}
	for _, ev in ipairs(startData.UnthreadedEvents or {}) do
		if ev.FunctionName then
			alreadyHandled[ev.FunctionName] = true
		end
	end
	local threaded = {}
	for _, ev in ipairs(DeepCopyTable(startData.StartRoomThreadedEvents) or {}) do
		if not alreadyHandled[ev.FunctionName] then
			if ev.FunctionName == "HandleNemesisCombatSpawn" then
				ev.Args = ev.Args or {}
				ev.Args.SpawnNearPlayer = true
			end
			table.insert(threaded, ev)
		end
	end
	if #threaded > 0 then
		RunThreadedEvents(threaded, encounter)
	end
	RunEventsGeneric(startData.StartRoomUnthreadedEvents, encounter)

	if challengeSwitch then
		-- Runs the switch animations, records the encounter and calls StartEncounter.
		encounter.DifficultyRating = encounter.DifficultyRating or 0
		StartChallengeEncounter(challengeSwitch)
	else
		StartEncounter(CurrentRun, currentRoom, encounter)
	end
end

-- Returns the ObstacleData switch name matching a challenge encounter, or nil.
function mod.GetChallengeSwitchName(encounter)
	local encounterType = encounter.EncounterType
	local name = encounter.Name or ""
	if encounterType == "PerfectClear" then
		return "PerfectClearChallengeSwitch_Pom"
	elseif encounterType == "EliteChallenge" then
		return "EliteChallengeSwitch_Talent"
	elseif encounterType == "TimeChallenge" or string.find(name, "^TimeChallenge") then
		return "TimeChallengeSwitch_Money"
	end
	return nil
end

-- Finds an unused challenge switch base in the map (or spawns one next to the hero),
-- sets it up like RoomLogic does at room load and ties it to the encounter.
function mod.EnsureChallengeSwitch(encounter, currentRoom)
	local switchName = mod.GetChallengeSwitchName(encounter)
	local challengeSwitch = currentRoom.ChallengeSwitch

	if challengeSwitch == nil or challengeSwitch.ObjectId == nil then
		-- Look for an existing, unclaimed base object in the map.
		local used = {}
		for _, key in ipairs({ "SurfaceShop", "WellShop", "SellTraitShop", "MetaRewardStand", "ChallengeSwitch" }) do
			if currentRoom[key] and currentRoom[key].ObjectId then
				used[currentRoom[key].ObjectId] = true
			end
		end
		local baseId = nil
		local freeIds = {}
		for _, id in ipairs(GetIdsByType({ Name = "ChallengeSwitchBase" }) or {}) do
			if not used[id] then
				table.insert(freeIds, id)
			end
		end
		if not IsEmpty(freeIds) then
			baseId = GetClosest({ Id = CurrentRun.Hero.ObjectId, DestinationIds = freeIds })
			baseId = baseId or freeIds[1]
		end

		-- None in this room: spawn one near the hero.
		if baseId == nil then
			baseId = SpawnObstacle({
				Name = "ChallengeSwitchBase",
				Group = "Standing",
				DestinationId = CurrentRun.Hero.ObjectId,
				OffsetX = 350,
				OffsetY = -150,
				ForceToValidLocation = true,
			})
		end

		challengeSwitch = DeepCopyTable(ObstacleData[switchName])
		challengeSwitch.ObjectId = baseId
		currentRoom.ChallengeSwitch = challengeSwitch

		local offsetX = challengeSwitch.TextAnchorIdOffsetX or 0
		if IsHorizontallyFlipped({ Id = baseId }) then
			offsetX = offsetX * -1
		end
		challengeSwitch.TextAnchorId = SpawnObstacle({ Name = "BlankObstacle", Group = "Standing", DestinationId = baseId })
		Attach({ Id = challengeSwitch.TextAnchorId, DestinationId = baseId, OffsetX = offsetX, OffsetY = challengeSwitch.TextAnchorIdOffsetY, OffsetZ = challengeSwitch.TextAnchorIdOffsetZ })
		SetThingProperty({ Property = "SortMode", Value = "FromParent", DestinationId = challengeSwitch.TextAnchorId })

		local startingValue = nil
		if encounter.StartingValue ~= nil then
			local rewardMultiplier = challengeSwitch.RewardMultiplier or 1
			local valueDepthRamp = encounter.ValueDepthRamp or 0
			startingValue = rewardMultiplier * encounter.StartingValue * (1 + valueDepthRamp * GetRunDepth(CurrentRun)) * GetTotalHeroTraitValue("ChallengeRewardIncrease", { IsMultiplier = true })
			challengeSwitch.StartingValue = round(startingValue)
		end
		challengeSwitch.StartingValue = challengeSwitch.StartingValue or 0

		local valueText = challengeSwitch.ChallengeText
		offsetX = challengeSwitch.ValueTextAnchorOffsetX or 40
		if IsHorizontallyFlipped({ Id = baseId }) then
			offsetX = offsetX * -1
			if challengeSwitch.ChallengeTextFlipped ~= nil then
				valueText = challengeSwitch.ChallengeTextFlipped
			end
		end
		challengeSwitch.ValueTextAnchor = SpawnObstacle({ Name = "BlankObstacle", DestinationId = baseId })
		Attach({ Id = challengeSwitch.ValueTextAnchor, DestinationId = baseId, OffsetX = offsetX, OffsetY = challengeSwitch.ValueTextAnchorOffsetY or -220 })
		CreateTextBox({ Id = challengeSwitch.ValueTextAnchor, Text = valueText, LuaKey = "Amount", LuaValue = startingValue or 0, Font = challengeSwitch.OverheadTextFont, FontSize = 40, Color = Color.White, OutlineThickness = 1, OutlineColor = { 0.0, 0.0, 0.0, 1 }, TextSymbolScale = challengeSwitch.OverheadTextSymbolScale })
		ModifyTextBox({ Id = challengeSwitch.ValueTextAnchor, FadeTarget = 0, FadeDuration = 0 })

		if challengeSwitch.KeyCost == nil and challengeSwitch.KeyCostMin ~= nil and challengeSwitch.KeyCostMax ~= nil then
			challengeSwitch.KeyCost = RandomInt(challengeSwitch.KeyCostMin, challengeSwitch.KeyCostMax)
		end

		SetupObstacle(challengeSwitch)
		SetAnimation({ DestinationId = baseId, Name = challengeSwitch.LockedAnimationName })
		UseableOn({ Id = baseId })
	end

	-- Tie the switch and the encounter together
	encounter.Switch = challengeSwitch
	encounter.SpawnNearId = challengeSwitch.ObjectId
	currentRoom.ChallengeEncounter = encounter
	return challengeSwitch
end
