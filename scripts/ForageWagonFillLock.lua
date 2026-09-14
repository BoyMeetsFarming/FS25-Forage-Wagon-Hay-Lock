-- FS25 Forage Wagon Hay Lock
-- v0.1.0.4
--
-- Once a supported hay type is already loaded, that hay type is locked.
-- The wagon may continue collecting the SAME hay type, but ignores:
--   * normal grass
--   * fresh clover
--   * fresh alfalfa
--   * any DIFFERENT supported hay type
--
-- Supported hay types:
--   DRYGRASS_WINDROW
--   DRYCLOVER_WINDROW (when registered by a mod map)
--   DRYALFALFA_WINDROW (when registered by a mod map)

ForageWagonFillLock = {}

function ForageWagonFillLock.prerequisitesPresent(specializations)
    return SpecializationUtil.hasSpecialization(ForageWagon, specializations)
end

function ForageWagonFillLock.registerOverwrittenFunctions(vehicleType)
    SpecializationUtil.registerOverwrittenFunction(
        vehicleType,
        "processForageWagonArea",
        ForageWagonFillLock.processForageWagonArea
    )
end

local function getFillTypeIndexByName(name)
    if g_fillTypeManager == nil or name == nil then
        return nil
    end

    if g_fillTypeManager.nameToIndex ~= nil then
        return g_fillTypeManager.nameToIndex[name]
    end

    if g_fillTypeManager.getFillTypeIndexByName ~= nil then
        return g_fillTypeManager:getFillTypeIndexByName(name)
    end

    return nil
end

local function addIfValid(list, fillType)
    if fillType ~= nil and fillType ~= FillType.UNKNOWN then
        table.insert(list, fillType)
    end
end

local function buildProtectedTypes()
    local hayTypes = {}
    local freshTypes = {}

    addIfValid(hayTypes, FillType.DRYGRASS_WINDROW)
    addIfValid(freshTypes, FillType.GRASS_WINDROW)

    addIfValid(hayTypes, getFillTypeIndexByName("DRYCLOVER_WINDROW"))
    addIfValid(freshTypes, getFillTypeIndexByName("CLOVER_WINDROW"))

    addIfValid(hayTypes, getFillTypeIndexByName("DRYALFALFA_WINDROW"))
    addIfValid(freshTypes, getFillTypeIndexByName("ALFALFA_WINDROW"))

    return hayTypes, freshTypes
end

local function isInList(value, list)
    for _, item in ipairs(list) do
        if value == item then
            return true
        end
    end
    return false
end

local function areaContainsFillType(fillType, sx, sz, wx, wz, hx, hz)
    if fillType == nil or fillType == FillType.UNKNOWN then
        return false
    end

    local liters = DensityMapHeightUtil.getFillLevelAtArea(
        fillType,
        sx, sz,
        wx, wz,
        hx, hz
    )

    return liters ~= nil and liters > 0.01
end

function ForageWagonFillLock.processForageWagonArea(self, superFunc, workArea)
    local spec = self.spec_forageWagon

    if spec == nil or spec.fillUnitIndex == nil then
        return superFunc(self, workArea)
    end

    local fillLevel = self:getFillUnitFillLevel(spec.fillUnitIndex)
    local currentFillType = self:getFillUnitFillType(spec.fillUnitIndex)

    if fillLevel > 0.01 then
        local hayTypes, freshTypes = buildProtectedTypes()

        -- Only activate the lock when the wagon currently contains a supported hay type.
        if isInList(currentFillType, hayTypes) then
            local sx, _, sz = getWorldTranslation(workArea.start)
            local wx, _, wz = getWorldTranslation(workArea.width)
            local hx, _, hz = getWorldTranslation(workArea.height)

            -- Block all fresh forage types while any supported hay is loaded.
            for _, freshFillType in ipairs(freshTypes) do
                if areaContainsFillType(freshFillType, sx, sz, wx, wz, hx, hz) then
                    workArea.lastPickUpLiters = 0
                    workArea.pickupParticlesActive = false
                    return 0, 0
                end
            end

            -- Block every OTHER hay type, but allow more of the same hay.
            for _, hayFillType in ipairs(hayTypes) do
                if hayFillType ~= currentFillType
                    and areaContainsFillType(hayFillType, sx, sz, wx, wz, hx, hz) then

                    workArea.lastPickUpLiters = 0
                    workArea.pickupParticlesActive = false
                    return 0, 0
                end
            end
        end
    end

    -- Empty wagon, non-hay contents, or same hay type: vanilla behaviour.
    return superFunc(self, workArea)
end
