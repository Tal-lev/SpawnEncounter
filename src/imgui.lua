local previousConfig = {
    biome = nil,
    type = nil,
    encounter = nil,
}

rom.gui.add_imgui(function()
    if rom.ImGui.Begin("ActivateEncounter") then
        DrawMenu()
        rom.ImGui.End()
    end
end)

rom.gui.add_to_menu_bar(function()
    if rom.ImGui.BeginMenu("ActivateEncounter") then
        DrawMenu()
        rom.ImGui.EndMenu()
    end
end)

function DrawMenu()
    config.biome = config.biome or "Erebus"
    config.type = config.type or "regular"

    rom.ImGui.Text("Select Biome")
    if rom.ImGui.BeginCombo("###biome", config.biome) then
        for _, BiomeName in ipairs(mod.BiomeDisplayOrder) do
            if rom.ImGui.Selectable(BiomeName, (BiomeName == config.biome)) then
                if BiomeName ~= previousConfig.biome then
                    config.biome = BiomeName
                    previousConfig.biome = BiomeName
                    local list = (mod.EncounterDisplayOrder[config.biome] and mod.EncounterDisplayOrder[config.biome][config.type]) or {}
                    if list[1] ~= nil then
                        config.encounter = list[1]
                    end
                end
                rom.ImGui.SetItemDefaultFocus()
            end
        end
        rom.ImGui.EndCombo()
    end

    rom.ImGui.Text("Select Type")
    if rom.ImGui.BeginCombo("###type", config.type) then
        for _, TypeName in ipairs(mod.TypeDisplayOrder) do
            if rom.ImGui.Selectable(TypeName, (TypeName == config.type)) then
                if TypeName ~= previousConfig.type then
                    config.type = TypeName
                    previousConfig.type = TypeName
                    local list = (mod.EncounterDisplayOrder[config.biome] and mod.EncounterDisplayOrder[config.biome][config.type]) or {}
                    if list[1] ~= nil then
                        config.encounter = list[1]
                    end
                end
                rom.ImGui.SetItemDefaultFocus()
            end
        end
        rom.ImGui.EndCombo()
    end

    local encounters = (mod.EncounterDisplayOrder[config.biome] and mod.EncounterDisplayOrder[config.biome][config.type]) or {}
    rom.ImGui.Text("Select Encounter")
    if rom.ImGui.BeginCombo("###encounter", config.encounter or "") then
        for _, EncounterName in ipairs(encounters) do
            if rom.ImGui.Selectable(EncounterName, (EncounterName == config.encounter)) then
                if EncounterName ~= previousConfig.encounter then
                    config.encounter = EncounterName
                    previousConfig.encounter = EncounterName
                end
                rom.ImGui.SetItemDefaultFocus()
            end
        end
        rom.ImGui.EndCombo()
    end

    local clicked = rom.ImGui.Button("Activate")
    if clicked then
        thread(mod.ActivateEncounter, {
            encounter = config.encounter,
            biome = config.biome,
            type = config.type,
        })
    end

    rom.ImGui.Text("Control Time")

    clicked = rom.ImGui.Button("Stop")
    if clicked then
        thread(GameplaySetElapsedTimeMultiplier, {
            ElapsedTimeMultiplier = 0.01,
            Force = true,
        })
    end

    rom.ImGui.SameLine()
    clicked = rom.ImGui.Button("Go")
    if clicked then
        GameplaySetElapsedTimeMultiplier({
            ClearAll = true,
        })
    end
end
