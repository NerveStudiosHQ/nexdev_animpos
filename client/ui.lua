-- client/ui.lua
-- NUI control-hint panel shown while positioning (replaces the GTA scaleform).
-- The panel is a passive overlay — it never takes focus, so the game keeps all input.

UI = {}

-- Vanilla controls suppressed every frame so movement/attacks don't bleed through.
local DISABLED_CONTROLS = {
    30, 31, 32, 33, 34, 35,   -- move/look axes
    266, 267, 268, 269,       -- secondary move variants
    44, 20, 73,               -- cover, multiplayer info, duck (X = cancel)
}

-- Hint rows: a locale key for the caption and the key glyph(s) to display.
local HINTS = {
    { label = 'fwrd_bwrd', keys = { 'W', 'S' } },
    { label = 'move_lr',   keys = { 'A', 'D' } },
    { label = 'move_up',   keys = { 'Q' } },
    { label = 'move_down', keys = { 'Z' } },
    { label = 'rotate',    keys = { 'Scroll' } },
    { label = 'confirm',   keys = { 'G' } },
    { label = 'cancel',    keys = { 'X' } },
}

local shown = false

function UI.show()
    if shown then return end
    shown = true

    local hints = {}
    for i = 1, #HINTS do
        hints[i] = { label = locale(HINTS[i].label), keys = HINTS[i].keys }
    end

    SendNUIMessage({ action = 'show', hints = hints, position = Config.UIPosition })
end

function UI.hide()
    if not shown then return end
    shown = false
    SendNUIMessage({ action = 'hide' })
end

-- Suppress vanilla controls for the current frame.
function UI.disableControls()
    for i = 1, #DISABLED_CONTROLS do
        DisableControlAction(0, DISABLED_CONTROLS[i], true)
    end
end
