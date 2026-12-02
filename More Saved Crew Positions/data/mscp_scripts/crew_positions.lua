local vter = mods.multiverse.vter
local lwl = mods.lightweight_lua
local userdata_table = mods.multiverse.userdata_table

mods.more_crew_positions = {}
local mscp = mods.more_crew_positions
--todo remove userdata, just use playervars.

--[[
So the issue is 0=uninitialized, so I need to 1-index everything.
]]

--static final vars
local PLEYERVAR_NAME_CREW_POS = "saved_crew_positions"
--static vars
local sSavedPositionsKeys = {"mods.crew_positions.first", "mods.crew_positions.second"}
local sReturnMessages = {"Return to Secondary Stations!", "Return to Tertiary Stations!"}
local sSaveMessages = {"Secondary Stations saved.", "Tertiary Stations saved."}
local sShowReturnMessageTimer = 0


local function getVarKey(crewmem, index, type)
    return index..PLEYERVAR_NAME_CREW_POS..crewmem.extend.selfId..type
end

function mscp.moveToSavedPosition(crewmem, index)
    if (Hyperspace.playerVariables[getVarKey(crewmem, index, "roomId")] > 0) then
        crewmem:MoveToRoom(
            Hyperspace.playerVariables[getVarKey(crewmem, index, "roomId")] - 1,
            Hyperspace.playerVariables[getVarKey(crewmem, index, "slotId")] - 1, false)
        return true
    end
    return false
end


--Saves the positions of your crew (if they're on your ship)
local function savePositions(index)
    local shipManager = Hyperspace.ships(0)
    for crewmem in vter(shipManager.vCrewList) do
        if (crewmem.iShipId == 0) then
            Hyperspace.playerVariables[index..PLEYERVAR_NAME_CREW_POS..crewmem.extend.selfId.."roomId"] = crewmem.currentSlot.roomId + 1
            Hyperspace.playerVariables[index..PLEYERVAR_NAME_CREW_POS..crewmem.extend.selfId.."slotId"] = crewmem.currentSlot.slotId + 1
        end
    end
    print(sSaveMessages[index])
end

--Returns all crew on your ship to their saved positions.
--todo test and push an update for this, this bug is bad.  --what bug?
local function returnToPositions(index)
    local shipManager = Hyperspace.ships(0)
    for crewmem in vter(shipManager.vCrewList) do
        if (crewmem.iShipId == 0) then
            mscp.moveToSavedPosition(crewmem, index)
        end
    end
    print(sReturnMessages[index])
end

script.on_internal_event(Defines.InternalEvents.ON_KEY_DOWN, function(key)
        if (key == Defines.SDL.KEY_PERIOD) then
            savePositions(1)
        elseif (key == Defines.SDL.KEY_COMMA) then
            savePositions(2)
        elseif (key == Defines.SDL.KEY_QUOTE) then
            returnToPositions(1)
        elseif (key == Defines.SDL.KEY_SEMICOLON) then
            returnToPositions(2)
        end
    end)