local vter = mods.multiverse.vter
local lwl = mods.lightweight_lua
local lwst = mods.lightweight_stable_time

mods.polite_popups = {}
--todo remove userdata, just use metavars.

--static final vars
local TAG = "polite_popups"

local METAVAR_NAME_POPUP_DELAY = "polite_popup_delay"
local METAVAR_NAME_SETUP_COMPLETE = "polite_popup_setup"
local EVENT_NAME_POPUP_MENU = "LWL_POPUP_TOGGLE_OPTIONS"
--static vars
local sDefaultLockoutFrames = 2
--member vars
local mPausedFrameBefore = false
local mLockoutTimer = 0
local mLockedOut = false

lwl.safe_script.on_init("polite_popups_init", function()
    if Hyperspace.metaVariables[METAVAR_NAME_SETUP_COMPLETE] == 0 then
        lwl.setMetavar(METAVAR_NAME_POPUP_DELAY, sDefaultLockoutFrames)
        lwl.setMetavar(METAVAR_NAME_SETUP_COMPLETE, 1)
    end
    end)

local function showPopupDelay(locationEvent)
    locationEvent.text.data = locationEvent.text:GetText()..Hyperspace.metaVariables[METAVAR_NAME_POPUP_DELAY]
end

local function lock()
    mLockoutTimer = Hyperspace.metaVariables[METAVAR_NAME_POPUP_DELAY]
    mLockedOut = true
    lwl.logDebug(TAG, "locking for "..mLockoutTimer)
end

local function unlock()
    mLockedOut = false
    lwl.logDebug(TAG, "unlocked")
end

lwl.safe_script.on_internal_event("polite_popups_lock", Defines.InternalEvents.PRE_CREATE_CHOICEBOX, function(locationEvent)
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


lwl.safe_script.on_internal_event("polite_popups_quash", Defines.InternalEvents.ON_KEY_DOWN, function(key)
    if mLockedOut then
        if (key == Defines.SDL.KEY_0) or (key == Defines.SDL.KEY_1) or (key == Defines.SDL.KEY_2) or
            (key == Defines.SDL.KEY_3) or (key == Defines.SDL.KEY_4) or (key == Defines.SDL.KEY_5) or
            (key == Defines.SDL.KEY_6) or (key == Defines.SDL.KEY_7) or (key == Defines.SDL.KEY_8) or
            (key == Defines.SDL.KEY_9) then
                lwl.logDebug(TAG, "quashed keystroke "..key)
                return Defines.Chain_PREEMPT
            end
        end
    end)