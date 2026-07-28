-- client/ui.lua
-- NUI bridge for the positioning editor. This layer is intentionally thin: it
-- forwards already-built payloads to the Svelte app via SendNUIMessage and
-- suppresses the vanilla controls every frame. All NUI *focus* natives live in
-- client/main.lua (it owns the session), the one exception being the per-frame
-- control suppression below.

UI = {}

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

-- ── Lua -> JS messages (see the sync contract) ─────────────────────────────
function UI.open(payload)        send('open', payload) end
function UI.close()              send('close') end
function UI.state(payload)       send('state', payload) end
function UI.mode(camMode, target) send('mode', { camMode = camMode, inputTarget = target }) end
function UI.focus(capturing)     send('focus', { capturing = capturing }) end
function UI.cinematic(on)        send('cinematic', { on = on }) end
function UI.settings(payload)    send('settings', payload) end
function UI.notify(kind, text)   send('notify', { kind = kind, text = text }) end

-- ── Control suppression ─────────────────────────────────────────────────────
-- Every control we read (movement, look, scroll, confirm/cancel) plus the
-- vanilla actions we never want firing while positioning. Built once from a base
-- set unioned with whatever the user has bound in Config.Controls, so custom
-- binds are always both suppressed and readable via IsDisabledControl*.
local DISABLED = {
    0,                       -- next camera (V)
    1, 2,                    -- look LR / UD  (read as mouse delta)
    14, 15, 241, 242,        -- weapon-wheel / cursor scroll  (read as zoom)
    22,                      -- jump
    23,                      -- enter vehicle
    24, 25,                  -- attack / aim
    30, 31,                  -- move axes
    37,                      -- weapon wheel
    44,                      -- cover
    75,                      -- exit vehicle
    140, 141, 142,           -- melee light / heavy / alt
    263, 264,                -- melee attack 1 / 2
    266, 267, 268, 269,      -- alt move
    157, 158, 159, 160, 161, -- weapon hotkeys 1-5
    199, 200,                -- pause menu (P / ESC). The editor is a modal state
                             -- with its own exits; letting the pause menu open on
                             -- top of it strands the scripted camera and NUI focus
                             -- behind a menu that knows nothing about either.
}

do
    -- Union the base set with the user's binds, de-duplicated: several binds
    -- (look capture, for one) already appear above, and every duplicate is
    -- another DisableControlAction call on every single frame.
    local seen, list = {}, {}
    local function add(id)
        if id and not seen[id] then
            seen[id] = true
            list[#list + 1] = id
        end
    end

    for i = 1, #DISABLED do add(DISABLED[i]) end
    for _, id in pairs(Config.Controls) do add(id) end
    DISABLED = list
end

-- Suppress the vanilla controls for the current frame.
function UI.disableControls()
    for i = 1, #DISABLED do
        DisableControlAction(0, DISABLED[i], true)
    end
end

-- Build the bottom-bar keybind strip from config + locale.
function UI.buildKeymap()
    local k = Config.Keybinds
    return {
        { keys = { 'W', 'A', 'S', 'D' }, label = locale('hint_move') },
        { keys = { 'Q', 'Z' },           label = locale('hint_updown') },
        { keys = { '↑', '↓', '←', '→' }, label = locale('hint_rotate') },
        { keys = { 'RMB' },              label = locale('hint_look') },
        { keys = { 'Wheel' },            label = locale('hint_zoom') },
        { keys = { k.cameraToggle },     label = locale('hint_camera') },
        { keys = { k.recenter },         label = locale('hint_recenter') },
        { keys = { k.cinematic },        label = locale('hint_cinematic') },
        { keys = { 'G' },                label = locale('hint_confirm') },
        { keys = { 'X', 'Esc' },         label = locale('hint_cancel') },
    }
end
