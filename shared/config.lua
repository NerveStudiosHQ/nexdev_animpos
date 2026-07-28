--========================================================================--
--  nexdev_animpos - Configuration
--  Tweak the values below, then restart the resource for changes to apply.
--========================================================================--

Config = {}

--------------------------------------------------------------------------
-- CONTROLS
--   Each value is a FiveM control ID:
--     https://docs.fivem.net/docs/game-references/controls/
--   The comment shows the matching key on a default keyboard layout.
--
--   While positioning, WASD/QZ move whatever the active camera owns:
--     * Orbit mode    -> moves the CHARACTER, relative to the camera.
--     * Free-fly mode -> flies the CAMERA through the world.
--   The mouse wheel zooms (orbit) or changes fly-speed (free-fly).
--   Hold RIGHT MOUSE to grab the view and look around with the mouse.
--------------------------------------------------------------------------
Config.Controls = {
    goForward     = 32,  -- W            -> forward
    goBackward    = 33,  -- S            -> backward
    goLeft        = 34,  -- A            -> left
    goRight       = 35,  -- D            -> right
    goUp          = 85,  -- Q            -> up
    goDown        = 48,  -- Z            -> down
    rotateLeft    = 174, -- Arrow Left   -> orbit: rotate left  | free-fly: move character left
    rotateRight   = 175, -- Arrow Right  -> orbit: rotate right | free-fly: move character right
    arrowUp       = 172, -- Arrow Up     -> free-fly: move the character forward
    arrowDown     = 173, -- Arrow Down   -> free-fly: move the character backward
    boost         = 21,  -- Left Shift   -> free-fly: move fast
    slow          = 36,  -- Left Ctrl    -> free-fly: move slow / fine
    lookCapture   = 25,  -- Right Mouse  -> HOLD to capture the mouse and look around
    blockCommands = 47,  -- G            -> CONFIRM: lock the position in place
    exitMoveMode  = 73,  -- X            -> CANCEL: exit & return to start
    exitAlternate = 200, -- Escape       -> CANCEL as well. Suppressed while positioning
                         --                 so it can't open the GTA pause menu instead.
}

--------------------------------------------------------------------------
-- REBINDABLE HOTKEYS (registered through ox_lib, remappable in the
-- FiveM "Key Bindings" settings page under the FiveM category).
--------------------------------------------------------------------------
Config.Keybinds = {
    cameraToggle = 'V', -- swap between Orbit and Free-Fly camera
    recenter     = 'F', -- re-center the camera on the character
    cinematic    = 'C', -- letterbox the view and hide the editor (press again to return)
}

--------------------------------------------------------------------------
-- CINEMATIC MODE
--   Hides the whole editor behind letterbox bars for a clean screenshot.
--   Movement and the camera keep working; only the interface goes away.
--   The bottom bar keeps one line of text saying how to get it all back.
--------------------------------------------------------------------------
Config.Cinematic = {
    -- Height of EACH bar as a fraction of screen height. 0.12 lands close to a
    -- 2.35:1 frame on a 16:9 display; 0.0 would be no bars at all.
    barHeight = 0.12,

    -- Also hide the game's own HUD and minimap while cinematic mode is on.
    hideHud = true,
}

--------------------------------------------------------------------------
-- MOVEMENT (DEFAULTS)
--   These are the starting values; everything below can be tuned live from
--   the in-game inspector while positioning.
--------------------------------------------------------------------------

-- How far the character shifts per movement step on each axis, plus how many
-- degrees it turns per rotate step. Bigger numbers = larger jumps.
Config.Offsets = {
    x = 0.1, -- left / right step    (horizontal move step default — must be a Config.Steps stop)
    y = 0.1, -- forward / back step  (horizontal move step default)
    z = 0.1, -- up / down step       (vertical move step default)
    h = 3,   -- rotation step in degrees
}

-- Overall movement speed multiplier. Higher = faster sliding. (lower = finer.)
Config.MovementSpeed = 0.05

-- Editor step "stops" the move-step slider snaps to (metres).
Config.Steps     = { 0.01, 0.05, 0.1, 0.25, 0.5, 1.0 }
Config.StepIndex = 2 -- 0-BASED default index into Config.Steps (-> 0.1)

-- Min/max ranges the inspector sliders/fields clamp to.
Config.StepRanges = {
    move     = { min = 0.01, max = 1.0 },
    vertical = { min = 0.01, max = 1.0 },
    rotate   = { min = 1.0,  max = 45.0 }, -- degrees
    speed    = { min = 0.01, max = 0.2 },
}

-- How far the anchor may stray from where you started (metres).
Config.MaxDistance = 5.0

--------------------------------------------------------------------------
-- CAMERA
--------------------------------------------------------------------------
Config.Camera = {
    defaultMode = 'orbit', -- 'orbit' | 'free'
    smoothing   = 14.0,    -- exponential smoothing rate; higher = snappier

    -- Orbit target height above the ped root (metres). Live-tunable from the
    -- editor's "Orbit rig" sub-menu; the min/max bound that slider.
    focusHeight    = 0.45,
    focusHeightMin = 0.0,
    focusHeightMax = 1.6,

    -- Multiplier on the normalized -1..1 mouse-look delta. The min/max bound
    -- both the "View & optics" slider and the clamp applied to incoming values.
    sensitivity    = 8.0,
    sensitivityMin = 1.0,
    sensitivityMax = 20.0,

    invertY = false, -- invert vertical look

    fov    = 50.0,
    fovMin = 20.0,
    fovMax = 75.0,

    orbit = {
        radius    = 2.8,
        radiusMin = 0.8,
        radiusMax = 8.0,
        pitchMin  = -80.0,
        pitchMax  = 80.0,
        zoomStep  = 0.3,
    },

    free = {
        speed       = 8.0,
        speedMin    = 2.0,
        speedMax    = 30.0,
        boostMult   = 3.0,
        slowMult    = 0.25,
        maxDistance = 30.0, -- how far the fly-cam may stray from the start point
        zoomStep    = 1.0,  -- wheel adjusts fly-speed by this much
    },
}

--------------------------------------------------------------------------
-- COMMAND
--------------------------------------------------------------------------

-- Chat command that toggles positioning mode (e.g. /animpos).
Config.Command = "animpos"

-- Hint text shown beside the command in the chat suggestion list.
Config.CommandSuggestion = "Move your character"

--------------------------------------------------------------------------
-- INTERFACE
--------------------------------------------------------------------------

-- The UI is black & white; this single accent colour drives every highlight
-- (active toggle, sliders, Confirm button, logo, focus). Default white — change
-- it to tint the whole interface. Text on top of the accent is auto-contrasted.
Config.Accent = '#ffffff'

Config.UI = {
    scale = 1.0, -- root rem scale (bump for 1440p+, lower for 1080p)
}

-- Which corner/edge the control CARD sits in (the controls list is always
-- top-left). One of:
--   "top-left"     "top-center"    "top-right"
--   "center-left"  "center"        "center-right"
--   "bottom-left"  "bottom-center" "bottom-right"
Config.UIPosition = "center-right"
