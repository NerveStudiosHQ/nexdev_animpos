--========================================================================--
--  nex_animpos - Configuration
--  Tweak the values below, then restart the resource for changes to apply.
--========================================================================--

Config = {}

--------------------------------------------------------------------------
-- CONTROLS
--   Each value is a FiveM control ID:
--     https://docs.fivem.net/docs/game-references/controls/
--   The comment shows the matching key on a default keyboard layout.
--------------------------------------------------------------------------
Config.Controls = {
    goForward     = 32, -- W            -> push the character forward
    goBackward    = 33, -- S            -> pull the character backward
    goLeft        = 34, -- A            -> slide left
    goRight       = 35, -- D            -> slide right
    goUp          = 85, -- Q            -> raise up
    goDown        = 48, -- Z            -> lower down
    turnLeft      = 14, -- Scroll Down  -> rotate left
    turnRight     = 15, -- Scroll Up    -> rotate right
    blockCommands = 47, -- G            -> CONFIRM: lock the position in place
    exitMoveMode  = 73, -- X            -> CANCEL: exit & return to start (the only exit key)
}

--------------------------------------------------------------------------
-- MOVEMENT
--------------------------------------------------------------------------

-- How far the character shifts per key press on each axis, plus how many
-- degrees it turns per rotate step. Bigger numbers = larger jumps per press.
Config.Offsets = {
    x = 0.2, -- left / right step
    y = 0.2, -- forward / backward step
    z = 0.2, -- up / down step
    h = 3,   -- rotation step (in degrees)
}

-- Overall movement speed multiplier. Higher = faster sliding. (lower = finer control.)
Config.MovementSpeed = 0.05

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

-- Where the on-screen control panel sits. Pick exactly one:
--   "top-left"      "top-center"      "top-right"
--   "center-left"   "center"          "center-right"
--   "bottom-left"   "bottom-center"   "bottom-right"
Config.UIPosition = "center-right"
