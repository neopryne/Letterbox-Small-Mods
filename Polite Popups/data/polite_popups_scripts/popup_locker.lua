local vter = mods.multiverse.vter
local lwl = mods.lightweight_lua
local lwst = mods.lightweight_stable_time

mods.polite_popups = {}
--todo remove userdata, just use metavars.

--static final vars
local METAVAR_NAME_POPUP_DELAY = "polite_popup_delay"
local EVENT_NAME_POPUP_MENU = "LWL_POPUP_TOGGLE_OPTIONS"
--static vars
local sDefaultLockoutFrames = 2
--member vars
local mPausedFrameBefore = false
local mLockoutTimer = 0
local mLockedOut = false

script.on_init(function()
    if Hyperspace.metaVariables[METAVAR_NAME_POPUP_DELAY] == nil then
        lwl.setMetavar(METAVAR_NAME_POPUP_DELAY, sDefaultLockoutFrames)
    end
    end)

local function showPopupDelay(locationEvent)
    locationEvent.text.data = locationEvent.text:GetText()..Hyperspace.metaVariables[METAVAR_NAME_POPUP_DELAY]
end

local function lock()
    mLockoutTimer = Hyperspace.metaVariables[METAVAR_NAME_POPUP_DELAY]
    mLockedOut = true
    print("locking for", mLockoutTimer)
end

local function unlock()
    mLockedOut = false
    print("unlocked")
end

script.on_internal_event(Defines.InternalEvents.PRE_CREATE_CHOICEBOX, function(locationEvent)
        if not mPausedFrameBefore then
            lock()
        end
        if locationEvent.eventName == EVENT_NAME_POPUP_MENU then
            showPopupDelay(locationEvent)
        end
    end)

--todo might want to consolidate this in some kind of central thing that you can query instead of everything needing to do per-frame checks
local function onTick()
    mPausedFrameBefore = lwl.isPaused()
    if mLockedOut then
        mLockoutTimer = mLockoutTimer - 1
        if mLockoutTimer <= 0 then
            unlock()
        end
    end
end
lwst.registerOnTick("polite_popup_pause_check", onTick, true)


script.on_internal_event(Defines.InternalEvents.ON_KEY_DOWN, function(key)
    if mLockedOut then
        if (key == Defines.SDL.KEY_0) or (key == Defines.SDL.KEY_1) or (key == Defines.SDL.KEY_2) or
            (key == Defines.SDL.KEY_3) or (key == Defines.SDL.KEY_4) or (key == Defines.SDL.KEY_5) or
            (key == Defines.SDL.KEY_6) or (key == Defines.SDL.KEY_7) or (key == Defines.SDL.KEY_8) or
            (key == Defines.SDL.KEY_9) then
                print("quashed keystroke", key)
                return Defines.Chain_PREEMPT
            end
        end
    end)