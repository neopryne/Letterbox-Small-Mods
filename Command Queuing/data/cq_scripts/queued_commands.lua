local lwl = mods.lightweight_lua
local lwk = mods.lightweight_keybinds

mods.queued_commands = {}
--todo remove userdata, just use playervars.

--[[
So the issue is 0=uninitialized, so I need to 1-index everything.
]]
local mCommandQueues = {}


--[[
Need an onTick for each crew with queued actions.
Actions only queue if they would be a valid location (room/)
When queue pops, try to move to each tile of a room until free. pop left
]]

local function queueCommand(crewmem, room)
    if mCommandQueues[crewmem.extend.selfId] == nil then
        mCommandQueues[crewmem.extend.selfId] = lwl.deque.new()
    end
    mCommandQueues[crewmem.extend.selfId]:push_right(room)
end

local function queueCommandCommunal()
    local mousePos = Hyperspace.Mouse.position
    local room = lwl.getRoomAtLocation(mousePos)
    if not room then return false end
    local selectedCrew = lwl.getSelectedCrew(lwl.SELECTED())
    if not (#selectedCrew > 0) then return false end

    for _,crewmem in ipairs(selectedCrew) do
        queueCommand(crewmem, room)
    end
    return true
end

local function clearCommands(crewmem)
    mCommandQueues[crewmem.extend.selfId] = nil
end

local function clearCommandsCommunal()
    local selectedCrew = lwl.getSelectedCrew(lwl.SELECTED())
    
    for _,crewmem in ipairs(selectedCrew) do
        clearCommands(crewmem)
    end
end

lwl.safe_script.on_internal_event("queuedCommands_click", Defines.InternalEvents.ON_MOUSE_R_BUTTON_DOWN, function(x,y)
    if lwk.shiftPressed() then
        if queueCommandCommunal() then
            return Defines.Chain.PREEMPT
        end
    else
        clearCommandsCommunal()
    end
    return Defines.Chain.CONTINUE
end)

lwl.safe_script.on_internal_event("queuedCommands_onTick", Defines.InternalEvents.ON_TICK, function()
    if not Hyperspace.ships(0) then return end

    for crewId,queue in pairs(mCommandQueues) do
        local crewmem = lwl.getCrewById(crewId)

        if not crewmem:IsBusy() then
            local room = queue:pop_left()
            crewmem:MoveToRoom(room, 0, false)
            if queue:is_empty() then
                mCommandQueues[crewId] = nil
            end
        end
    end
end)