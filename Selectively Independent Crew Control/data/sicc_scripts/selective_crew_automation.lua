local vter = mods.multiverse.vter
local lwl = mods.lightweight_lua
local lwk = mods.lightweight_keybinds
local lwsb = mods.lightweight_statboosts

--If large swaths of people don't notice how important something is until it's gone, we are probably doing a bad job of conveying why that thing is important.
--Persistant list:
--Which members are currently on automation status from this mod.  If they're not on this list and not controllable, DNI.


--static final vars
local KEY_CREW_AUTO = "selective_crew_automation"
local REUP_PERIOD = 100 --ms.  Changing this number breaks things in unclear ways.
local KEY_AUTOMATION_STATE = "automationState"
local KEY_BOOST_ID = "boostId"
local PREEMPT = true

--todo lwl getSelectedCrew()
--crewmem.extend.selfId does what I need
local automationBoost = Hyperspace.StatBoostDefinition()
--todo check this is the right value/name
automationBoost.stat = Hyperspace.CrewStat.CONTROLLABLE
automationBoost.value = false
automationBoost.boostType = Hyperspace.StatBoostDefinition.BoostType.SET
automationBoost.boostSource = Hyperspace.StatBoostDefinition.BoostSource.AUGMENT
automationBoost.shipTarget = Hyperspace.StatBoostDefinition.ShipTarget.ALL
automationBoost.crewTarget = Hyperspace.StatBoostDefinition.CrewTarget.ALL
automationBoost.duration = 2 --seconds, I think
automationBoost.priority = 9998
automationBoost.realBoostId = Hyperspace.StatBoostDefinition.statBoostDefs:size()
Hyperspace.StatBoostDefinition.statBoostDefs:push_back(automationBoost) --init requirement

--selfId, boostId
local mAutomatedCrew = {}
local mAllCrewList = {}
--Also nothing persists but it never did, and I think that's fine for this.

local function generateCrewFilterFunction(crewmem)
    return function (crew)
        return crew.extend.selfId == crewmem.extend.selfId
    end
end

--Because this only applies a boost, it will never make uncontrollable crew controllable.
local function setAutomationState(crewmem, state, toggleList)
    print("Set automation", crewmem.blueprint:GetNameShort(), state)

    if state and toggleList[crewmem.extend.selfId] == nil then
        local boostId = lwsb.addStatBoost(Hyperspace.CrewStat.CONTROLLABLE, lwsb.TYPE_BOOLEAN, lwsb.ACTION_SET, false, generateCrewFilterFunction(crewmem))
        toggleList[crewmem.extend.selfId] = boostId
    elseif (not state) and toggleList[crewmem.extend.selfId] ~= nil then
        lwsb.removeStatBoost(toggleList[crewmem.extend.selfId])
        toggleList[crewmem.extend.selfId] = nil
    end
end

--1 is yes, 2 is no, 0 is unset.
local function toggleAutomation(crewMembers)
    for k, crewmem in ipairs(crewMembers) do
        --todo this doesn't actually persist anything, add stat boost persistance in my library.
        local savedState = mAutomatedCrew[crewmem.extend.selfId] ~= nil
        print(savedState)
        setAutomationState(crewmem, not savedState, mAutomatedCrew)
    end
    return #crewMembers --this is incorrect but doesn't matter.
end


local function toggleAutomationCallback(operatorKey)
    local selectedCrew = lwl.getSelectedCrew(lwl.SELECTED())
    if (#selectedCrew == 0) then --Only try to apply to hovered ones if nothing is selected otherwise.
        selectedCrew = lwl.getSelectedCrew(lwl.SELECTED_HOVER())
    end
    toggleAutomation(selectedCrew)
    return PREEMPT
end
lwk.registerKeyFunctionCombo(Defines.SDL_KEY_i, {lwk.CTRL}, toggleAutomationCallback)

local mAllCrewToggled = false
local function toggleAllCrew(operatorKey)
    mAllCrewToggled = not mAllCrewToggled
    for _,crewmem in ipairs(lwl.getAllMemberCrewFromFactory(lwl.filterOwnshipTrueCrew)) do
        setAutomationState(crewmem, mAllCrewToggled, mAllCrewList)
    end
    return PREEMPT
end
lwk.registerKeyFunctionCombo(Defines.SDL_KEY_i, {lwk.CTRL, lwk.SHIFT}, toggleAllCrew)