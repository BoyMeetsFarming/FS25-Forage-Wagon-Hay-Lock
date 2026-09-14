-- FS25 Forage Wagon Fill Lock
-- Universal specialization injection for standard GIANTS forage-wagon vehicle types.

local modName = g_currentModName
local modDirectory = g_currentModDirectory
local specializationName = "forageWagonFillLock"
local fullSpecializationName = modName .. "." .. specializationName

if g_specializationManager:getSpecializationByName(fullSpecializationName) == nil then
    g_specializationManager:addSpecialization(
        specializationName,
        "ForageWagonFillLock",
        Utils.getFilename("scripts/ForageWagonFillLock.lua", modDirectory),
        nil
    )
end

local function injectForageWagonFillLock(typeManager)
    if typeManager.typeName ~= "vehicle" then
        return
    end

    local count = 0

    for typeName, typeEntry in pairs(g_vehicleTypeManager.types) do
        if SpecializationUtil.hasSpecialization(ForageWagon, typeEntry.specializations) then
            if typeEntry.specializationsByName[fullSpecializationName] == nil then
                if g_vehicleTypeManager:addSpecialization(typeName, fullSpecializationName) then
                    count = count + 1
                end
            end
        end
    end

    Logging.info("Forage Wagon Fill Lock: installed on %d forage-wagon vehicle type(s)", count)
end

TypeManager.validateTypes = Utils.appendedFunction(TypeManager.validateTypes, injectForageWagonFillLock)
