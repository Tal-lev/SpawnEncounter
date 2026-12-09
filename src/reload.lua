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
	currentRoom.Encounter = encounter

	if RecordEncounter then
		RecordEncounter(CurrentRun, encounter)
	end

	StartEncounter(CurrentRun, currentRoom, encounter)
end
