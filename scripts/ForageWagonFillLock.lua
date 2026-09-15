-- FS25 Forage Wagon Fill Lock
-- v0.1.0.5
--
-- Once a supported grass/hay type is already loaded, that exact fill type is
-- locked. The wagon may collect more of the same type, but ignores every other
-- supported fresh or dry grass, clover, or alfalfa windrow type.
--
-- Supported hay types:
--   DRYGRASS_WINDROW
--   DRYCLOVER_WINDROW (when registered by a mod map)
--   DRYALFALFA_WINDROW (when registered by a mod map)

ForageWagonFillLock = {}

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
    local protectedTypes = {}

    addIfValid(protectedTypes, FillType.GRASS_WINDROW)
    addIfValid(protectedTypes, FillType.DRYGRASS_WINDROW)
    addIfValid(protectedTypes, getFillTypeIndexByName("CLOVER_WINDROW"))
    addIfValid(protectedTypes, getFillTypeIndexByName("DRYCLOVER_WINDROW"))
    addIfValid(protectedTypes, getFillTypeIndexByName("ALFALFA_WINDROW"))
    addIfValid(protectedTypes, getFillTypeIndexByName("DRYALFALFA_WINDROW"))

    return protectedTypes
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
        local protectedTypes = buildProtectedTypes()

        if isInList(currentFillType, protectedTypes) then
            local sx, _, sz = getWorldTranslation(workArea.start)
            local wx, _, wz = getWorldTranslation(workArea.width)
            local hx, _, hz = getWorldTranslation(workArea.height)

            -- Block every different protected type; allow more of the current type.
            for _, candidateFillType in ipairs(protectedTypes) do
                if candidateFillType ~= currentFillType
                    and areaContainsFillType(candidateFillType, sx, sz, wx, wz, hx, hz) then

                    workArea.lastPickUpLiters = 0
                    workArea.pickupParticlesActive = false
                    return 0, 0
                end
            end
        end
    end

    -- Empty wagon, unsupported contents, or the same fill type: vanilla behaviour.
    return superFunc(self, workArea)
end
