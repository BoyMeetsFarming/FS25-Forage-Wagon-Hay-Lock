-- FS25 Forage Wagon Fill Lock
-- Install directly on the base ForageWagon function so inherited/custom
-- forage-wagon vehicle types are covered as well.

local modDirectory = g_currentModDirectory
source(Utils.getFilename("scripts/ForageWagonFillLock.lua", modDirectory))

if ForageWagon ~= nil and ForageWagon.processForageWagonArea ~= nil then
    ForageWagon.processForageWagonArea = Utils.overwrittenFunction(
        ForageWagon.processForageWagonArea,
        ForageWagonFillLock.processForageWagonArea
    )
    Logging.info("Forage Wagon Fill Lock: global forage-wagon hook installed")
else
    Logging.error("Forage Wagon Fill Lock: unable to install global forage-wagon hook")
end
