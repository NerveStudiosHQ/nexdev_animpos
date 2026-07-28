lib.locale()

--[[ nexdev_animpos ────────────────────────────────────────────────────────────
     An advanced, free-positioning animation tool. The player's ped is parented
     to an invisible, collision-less anchor prop so it can be slid anywhere with
     no collision snapping, while a scripted ORBIT / FREE-FLY camera and a
     full-screen, mouse-driven editor UI give precise control.

       /animpos   toggle positioning mode
       G          confirm   — lock the spot, drop back to the gameplay camera
       X          cancel    — leave and return to the starting spot

     Design notes:
       • Lua State is the single source of truth; the UI is a live mirror.
       • One shared Action.* path serves BOTH keyboard and NUI callbacks.
       • SetNuiFocusKeepInput(true) stays on for the whole session so keyboard
         movement keeps reaching the game; only hasCursor is toggled (off while
         holding RMB) so the mouse can drive the camera.
       • Every exit funnels through teardown(); cancel always returns to origin.
──────────────────────────────────────────────────────────────────────────]]

local MODEL    = `prop_ld_can_01` -- compile-time hash, no runtime GetHashKey
local MAXDIST  = Config.MaxDistance
local CONTROLS = Config.Controls

local function clamp(v, lo, hi) return v < lo and lo or (v > hi and hi or v) end

-- Single source of truth for the whole feature.
local State = {
    active    = false,                       -- in positioning mode
    locked    = false,                       -- position confirmed (cam dropped, UI hidden)
    paused    = false,                       -- temporarily disabled by another resource
    capturing = false,                       -- RMB held -> mouse drives the camera
    cursor    = false,                       -- last hasCursor passed to SetNuiFocus
    cinematic = false,                       -- letterboxed, editor hidden
    typing    = false,                       -- a numeric field is focused -> suspend movement
    dead      = false,                       -- ped died this session (skip origin restore)
    object    = nil,                         -- the anchor prop the ped is parented to
    origin    = nil,                         -- where the ped started (clamp anchor + restore)
    camMode   = Config.Camera.defaultMode,   -- mirrors Camera mode
    inputTarget = 'character',               -- 'character' (orbit) | 'camera' (free)
    step      = { move = 0.0, vertical = 0.0, rotate = 0.0 },
    speed     = Config.MovementSpeed,
    stepIndex = Config.StepIndex,
    lastSync  = 0,
}

local Action = {}
local Anim   = {}
local renderLoop

-- ── Anchor helpers ────────────────────────────────────────────────────────

local function attachPed(obj)
    local ped = cache.ped
    AttachEntityToEntity(ped, obj, ped, 0.0, 0.0, -0.07, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
end

-- Create the invisible, frozen, collision-less prop and parent the ped to it.
local function spawnAnchor(pos, heading)
    local ped = cache.ped
    lib.requestModel(MODEL)

    local obj = CreateObject(MODEL, pos.x, pos.y, pos.z, false, false, false)
    while not DoesEntityExist(obj) do Wait(0) end
    SetModelAsNoLongerNeeded(MODEL)

    FreezeEntityPosition(obj, true)
    FreezeEntityPosition(ped, true)
    SetEntityCollision(obj, false, false)
    SetEntityAlpha(obj, 0, false)
    SetEntityVisible(obj, false, 0)
    SetEntityRotation(obj, 0.0, 0.0, heading, 2, false)
    SetEntityHeading(obj, heading)

    attachPed(obj)
    SetEntityHeading(ped, heading)
    return obj
end

local function destroyAnchor()
    local obj = State.object
    if not obj then return end

    if IsEntityAttachedToEntity(obj, cache.ped) then
        DetachEntity(cache.ped, true, true)
    end
    DeleteEntity(obj)
    State.object = nil
end

local function rotateAnchor(obj, delta)
    local rot = GetEntityRotation(obj)
    SetEntityRotation(obj, rot.x, rot.y, GetEntityHeading(obj) + delta, 2, false)
end

-- Push the anchor to a new world position while keeping it frozen + parented.
local function applyAnchorPos(target)
    local obj = State.object
    if not obj then return end
    FreezeEntityPosition(obj, false)
    SetEntityVelocity(obj, 0.0, 0.0, 0.0)
    SetEntityCoordsNoOffset(obj, target.x, target.y, target.z, false, false, false)
    if not IsEntityAttachedToEntity(obj, cache.ped) then attachPed(obj) end
    FreezeEntityPosition(obj, true)
end

-- Keep a target within MAXDIST of origin. Returns (clampedTarget, withinRing).
local function clampToRing(target)
    local off = target - State.origin
    local d = #off
    if d < MAXDIST then return target, true end
    if d == 0.0 then return State.origin, false end
    return State.origin + off * ((MAXDIST - 0.001) / d), false
end

-- Returns a 0-BASED index (the JS slider is 0-based; keep both sides aligned).
local function nearestStepIndex(value)
    local steps, best, bestd = Config.Steps, 0, math.huge
    for i = 1, #steps do
        local diff = math.abs(steps[i] - value)
        if diff < bestd then best, bestd = i - 1, diff end
    end
    return best
end

-- ── Payload builders (Lua -> JS) ────────────────────────────────────────────

local function liveState()
    local obj = State.object
    local pos = (obj and GetEntityCoords(obj)) or State.origin or vector3(0.0, 0.0, 0.0)
    local off = pos - (State.origin or pos)
    local dist = #off
    local cam = Camera.getState()
    return {
        coords      = { x = off.x, y = off.y, z = off.z },
        heading     = (obj and GetEntityHeading(obj)) or 0.0,
        distance    = dist,
        distancePct = MAXDIST > 0.0 and (dist / MAXDIST) or 0.0,
        atLimit     = dist >= (MAXDIST - 0.05),
        cam         = {
            mode       = cam.mode,
            fov        = cam.fov,
            radius     = cam.radius,
            liveRadius = cam.liveRadius,
            flySpeed   = cam.flySpeed,
            pitch      = cam.pitch,
            yaw        = cam.yaw,
            camDist    = cam.camDist,
            camDistPct = cam.camDistMax > 0.0 and (cam.camDist / cam.camDistMax) or 0.0,
        },
        inputTarget = State.inputTarget,
    }
end

local function buildSettings()
    local cam = Camera.getState()
    return {
        step        = { move = State.step.move, vertical = State.step.vertical, rotate = State.step.rotate },
        stepIndex   = State.stepIndex,
        speed       = State.speed,
        fov         = cam.fov,
        sensitivity = cam.sens,
        invertY     = cam.invertY,
        radius      = cam.radius,
        focusHeight = cam.focusHeight,
        flySpeed    = cam.flySpeed,
    }
end

local function buildOpen()
    local cam = Camera.getState()
    local sr  = Config.StepRanges
    local s   = liveState()
    s.locked    = State.locked
    s.paused    = State.paused
    s.cinematic = State.cinematic
    s.step   = { move = State.step.move, vertical = State.step.vertical, rotate = State.step.rotate }

    local C = Config.Camera
    return {
        config = {
            steps       = Config.Steps,
            stepIndex   = State.stepIndex,
            stepRanges  = sr,
            speed       = { value = State.speed,  min = sr.speed.min, max = sr.speed.max },
            rotate      = { value = State.step.rotate, min = sr.rotate.min, max = sr.rotate.max },
            fov         = { value = cam.fov,      min = C.fovMin, max = C.fovMax },
            sensitivity = { value = cam.sens,     min = C.sensitivityMin or 1.0, max = C.sensitivityMax or 20.0 },
            invertY     = cam.invertY,
            radius      = { value = cam.radius,   min = C.orbit.radiusMin, max = C.orbit.radiusMax },
            focusHeight = { value = cam.focusHeight, min = C.focusHeightMin or 0.0, max = C.focusHeightMax or 1.6 },
            flySpeed    = { value = cam.flySpeed, min = C.free.speedMin, max = C.free.speedMax },
            camDistMax  = C.free.maxDistance,
            boostMult   = C.free.boostMult,
            slowMult    = C.free.slowMult,
            maxDistance = MAXDIST,
            uiPosition  = Config.UIPosition,
            accent      = Config.Accent,
            -- Height of ONE letterbox bar, as a fraction of screen height.
            cinematicBar = Config.Cinematic.barHeight,
            -- Default keys, so the editor can print the right letter on the
            -- Recenter row instead of hard-coding 'F' the way the old panel did.
            binds       = {
                recenter     = Config.Keybinds.recenter,
                cameraToggle = Config.Keybinds.cameraToggle,
                cinematic    = Config.Keybinds.cinematic,
            },
        },
        state = s,
        keys  = UI.buildKeymap(),
        ui    = Config.UI,
    }
end

-- ── Action: the single mutation path (keys + NUI callbacks both call these) ──

function Action.nudge(axis, dir, fine)
    if not State.object then return end
    dir = (dir or 0) >= 0 and 1.0 or -1.0
    local scale = fine and 0.5 or 1.0

    if axis == 'h' then
        rotateAnchor(State.object, State.step.rotate * scale * dir)
        return
    end

    local mag = ((axis == 'z') and State.step.vertical or State.step.move) * scale
    local d = vector3(
        axis == 'x' and dir * mag or 0.0,
        axis == 'y' and dir * mag or 0.0,
        axis == 'z' and dir * mag or 0.0)

    local target, ok = clampToRing(GetEntityCoords(State.object) + d)
    applyAnchorPos(target)
    if not ok then UI.notify('warn', locale('at_limit')) end
end

function Action.setCoord(axis, value)
    if not State.object then return end
    value = tonumber(value) or 0.0
    local off = GetEntityCoords(State.object) - State.origin
    local nx, ny, nz = off.x, off.y, off.z
    if axis == 'x' then nx = value elseif axis == 'y' then ny = value elseif axis == 'z' then nz = value end

    local target, ok = clampToRing(State.origin + vector3(nx, ny, nz))
    applyAnchorPos(target)
    if not ok then UI.notify('warn', locale('at_limit')) end
end

function Action.setHeading(value)
    if not State.object then return end
    value = (tonumber(value) or 0.0) % 360.0
    SetEntityRotation(State.object, 0.0, 0.0, value, 2, false)
    SetEntityHeading(State.object, value)
end

-- `link` mirrors the horizontal step onto the vertical one. The editor drives
-- both from a single "Move step" slider, and doing it here keeps that a single
-- round-trip (one callback, one settings echo) instead of two per drag frame.
function Action.setStep(kind, value, link)
    value = tonumber(value) or 0.0
    local sr = Config.StepRanges
    if kind == 'move' then
        State.step.move = clamp(value, sr.move.min, sr.move.max)
        State.stepIndex = nearestStepIndex(State.step.move)
        if link then
            State.step.vertical = clamp(value, sr.vertical.min, sr.vertical.max)
        end
    elseif kind == 'vertical' then
        State.step.vertical = clamp(value, sr.vertical.min, sr.vertical.max)
    elseif kind == 'rotate' then
        State.step.rotate = clamp(value, sr.rotate.min, sr.rotate.max)
    end
    UI.settings(buildSettings())
end

function Action.setSpeed(value)
    local sr = Config.StepRanges.speed
    State.speed = clamp(tonumber(value) or State.speed, sr.min, sr.max)
    UI.settings(buildSettings())
end

function Action.setCamMode(mode)
    Camera.setMode(mode)
    State.camMode = Camera.getMode()
    State.inputTarget = State.camMode == 'orbit' and 'character' or 'camera'
    UI.mode(State.camMode, State.inputTarget)
end

-- Letterbox the view and hide the editor. Nothing about the session changes —
-- the camera, the anchor and every key still work — so this is purely a
-- presentation flag shared with the UI. The cursor follows in the render loop.
function Action.setCinematic(on)
    on = on and true or false
    if State.cinematic == on then return end
    State.cinematic = on
    UI.cinematic(on)
end

-- Recenter can flip the camera back to orbit, so it must resync State the same
-- way setCamMode does — otherwise WASD ownership desyncs (movement deadlock).
function Action.recenter()
    Camera.recenter()
    State.camMode = Camera.getMode()
    State.inputTarget = State.camMode == 'orbit' and 'character' or 'camera'
    UI.mode(State.camMode, State.inputTarget)
end

-- ── Render loop ─────────────────────────────────────────────────────────────

renderLoop = function()
    while State.active do
        Wait(0)
        local dt  = GetFrameTime()
        local obj = State.object

        if State.locked then
            -- Confirmed: scripted cam dropped, UI hidden. Just wait for the player
            -- to cancel (X), enter a vehicle, or die, then release them.
            if IsEntityDead(cache.ped) then
                State.dead = true
                Anim.stop()
                break
            end
            if IsDisabledControlJustPressed(0, CONTROLS.exitMoveMode) or cache.vehicle then
                Anim.stop()
                break
            end
        elseif not State.paused then
            UI.disableControls()

            if State.cinematic and Config.Cinematic.hideHud then
                HideHudAndRadarThisFrame()
            end

            -- RMB capture edge. The cursor is tracked separately from the capture
            -- flag because two things now hide it: holding RMB to look around, and
            -- cinematic mode. Both still keep NUI focus (keepInput stays true), and
            -- SetNuiFocus is only touched on a real change, never per frame.
            local capture = IsDisabledControlPressed(0, CONTROLS.lookCapture)
            if capture ~= State.capturing then
                State.capturing = capture
                UI.focus(capture)
            end

            local wantCursor = not State.capturing and not State.cinematic
            if wantCursor ~= State.cursor then
                State.cursor = wantCursor
                SetNuiFocus(true, wantCursor)
            end

            -- Escape leaves the editor. Checked before anything else and outside
            -- the `typing` guard so it always works, and so it can never fall
            -- through to the pause menu (199/200 are suppressed above).
            if IsDisabledControlJustPressed(0, CONTROLS.exitAlternate) then
                Anim.stop()
                break
            end

            -- Safety net: if the pause menu ever does slip through — another
            -- resource, or a frame that landed before suppression — close it
            -- rather than leave it stacked on top of the scripted camera.
            if IsPauseMenuActive() then
                SetFrontendActive(false)
            end

            Camera.update(dt, State.capturing and not State.typing, not State.typing)

            if obj and not State.typing then
                if State.camMode == 'orbit' then
                    -- Character moves relative to the camera's flattened facing.
                    local rgt, fwd = Camera.getGroundBasis()
                    local dir = vector3(0.0, 0.0, 0.0)
                    local zc, moving = 0.0, false
                    if IsDisabledControlPressed(0, CONTROLS.goForward)  then dir = dir + fwd; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.goBackward) then dir = dir - fwd; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.goRight)    then dir = dir + rgt; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.goLeft)     then dir = dir - rgt; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.goUp)       then zc = zc + 1.0;   moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.goDown)     then zc = zc - 1.0;   moving = true end

                    if moving then
                        local k = State.speed * dt * 60.0
                        local delta = dir * (State.step.move * k) + vector3(0.0, 0.0, zc * State.step.vertical * k)
                        local target = clampToRing(GetEntityCoords(obj) + delta)
                        applyAnchorPos(target)
                    end

                    if IsDisabledControlPressed(0, CONTROLS.rotateLeft)  then rotateAnchor(obj,  State.step.rotate * 15.0 * dt) end
                    if IsDisabledControlPressed(0, CONTROLS.rotateRight) then rotateAnchor(obj, -State.step.rotate * 15.0 * dt) end
                else
                    -- Free-fly: WASD flies the camera (in Camera.update); the arrow
                    -- keys nudge the character, relative to the camera's flat facing.
                    local rgt, fwd = Camera.getGroundBasis()
                    local dir = vector3(0.0, 0.0, 0.0)
                    local moving = false
                    if IsDisabledControlPressed(0, CONTROLS.arrowUp)     then dir = dir + fwd; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.arrowDown)   then dir = dir - fwd; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.rotateRight) then dir = dir + rgt; moving = true end
                    if IsDisabledControlPressed(0, CONTROLS.rotateLeft)  then dir = dir - rgt; moving = true end

                    if moving then
                        local k = State.speed * dt * 60.0
                        local target = clampToRing(GetEntityCoords(obj) + dir * (State.step.move * k))
                        applyAnchorPos(target)
                    end
                end

                if IsDisabledControlJustPressed(0, CONTROLS.blockCommands) then
                    -- Confirm: flip into the locked state and KEEP the loop alive
                    -- (the locked branch above now watches for cancel / vehicle).
                    Anim.confirm()
                elseif IsDisabledControlJustPressed(0, CONTROLS.exitMoveMode) then
                    Anim.stop()
                    break
                end
            end

            if IsEntityDead(cache.ped) then
                State.dead = true
                Anim.stop()
                break
            end
            if cache.vehicle then
                Anim.stop()
                break
            end

            -- Throttled live mirror (~15 Hz). Cheap; the UI's dirty-field rule
            -- prevents it fighting a control the user is actively dragging.
            if (GetGameTimer() - State.lastSync) > 66 then
                UI.state(liveState())
                State.lastSync = GetGameTimer()
            end
        end
    end
end

-- ── Mode control ────────────────────────────────────────────────────────────

local function openSession()
    Camera.start(function() return GetEntityCoords(State.object) end, State.origin)
    SetNuiFocusKeepInput(true)
    SetNuiFocus(true, true)
    SetCursorLocation(0.5, 0.5)
    -- Clear interactive flags on every (re)entry so a pause/resume race mid-edit
    -- can't leave a stale 'typing' guard that deadlocks the keyboard, or a stale
    -- 'cinematic' flag that reopens the editor invisible with no cursor.
    State.capturing = false
    State.typing    = false
    State.cinematic = false
    State.cursor    = true
    UI.open(buildOpen())
end

-- Keep the pause menu suppressed after the editor is gone.
--
-- DisableControlAction lasts exactly one frame, and a key tap is physically
-- down for several. So the frame after the render loop breaks there is nothing
-- suppressing Escape any more, the game reads it as a fresh press, and the
-- pause menu opens right behind the editor that just closed. Hold the block
-- until the key comes back up, with a hard cap so a stuck key can never leave
-- the player unable to pause.
local function holdPauseSuppression()
    -- This frame is handled inline: CreateThread only queues the coroutine, so
    -- the thread's first pass is not guaranteed to land before the game reads
    -- input again, and that one gap is all the pause menu needs.
    DisableControlAction(0, 199, true)
    DisableControlAction(0, 200, true)

    CreateThread(function()
        local deadline = GetGameTimer() + 2000
        repeat
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            if IsPauseMenuActive() then SetFrontendActive(false) end
            Wait(0)
        until (not IsDisabledControlPressed(0, 199) and not IsDisabledControlPressed(0, 200))
            or GetGameTimer() > deadline
    end)
end

-- Restore the ped to a normal, unfrozen state and (optionally) its origin.
local function teardown(restore)
    holdPauseSuppression()
    UI.close()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    Camera.stop()
    destroyAnchor()

    local ped = cache.ped
    FreezeEntityPosition(ped, false)
    SetEntityInvincible(ped, false)
    SetVehicleRadioEnabled(ped, true)

    -- Cancel-to-origin safety: the placed spot was set without collision, so
    -- releasing the ped there risks falling through the map. Always drop back to
    -- the known-good starting spot — except after death (respawn owns position).
    if restore and State.origin and not State.dead then
        SetEntityCoords(ped, State.origin.x, State.origin.y, State.origin.z - 1.0)
    end

    State.active    = false
    State.locked    = false
    State.paused    = false
    State.capturing = false
    State.cursor    = false
    State.cinematic = false
    State.typing    = false
    State.dead      = false
end

-- Enter positioning mode from a normal state.
function Anim.start()
    local ped = cache.ped
    State.origin      = GetEntityCoords(ped)
    State.active      = true
    State.locked      = false
    State.paused      = false
    State.dead        = false
    State.typing      = false
    State.cinematic   = false
    State.camMode     = Config.Camera.defaultMode
    State.inputTarget = State.camMode == 'orbit' and 'character' or 'camera'
    State.step        = { move = Config.Offsets.x, vertical = Config.Offsets.z, rotate = Config.Offsets.h }
    State.speed       = Config.MovementSpeed
    State.stepIndex   = nearestStepIndex(State.step.move) -- derive so value & index can't disagree
    State.lastSync    = 0

    SetEntityInvincible(ped, true)
    SetVehicleRadioEnabled(ped, false)

    State.object = spawnAnchor(State.origin, GetEntityHeading(ped))
    openSession()
    CreateThread(renderLoop)
end

-- Confirm: lock the spot, network the prop, drop back to the gameplay camera.
function Anim.confirm()
    if not State.object then return end
    State.locked    = true
    State.cinematic = false -- the bars belong to the editor, and it is closing
    NetworkRegisterEntityAsNetworked(State.object)
    Camera.stop()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    UI.close()
end

-- Unlock a confirmed position and respawn the anchor where the ped now stands.
function Anim.resume()
    if State.object then
        FreezeEntityPosition(cache.ped, false)
        local heading = GetEntityHeading(State.object)
        local pos     = GetEntityCoords(cache.ped)
        destroyAnchor()
        State.object = spawnAnchor(pos, heading)
    end

    State.locked = false
    if not State.paused then
        openSession()
    end
end

-- Exit and return to the starting spot. Guarded because several paths can race
-- to it — the Escape key, the NUI Cancel button and the JS Escape handler can
-- all land in the same frame, and teardown restores the ped's position.
function Anim.stop()
    if not State.active then return end
    teardown(true)
end

Action.confirm = Anim.confirm
Action.cancel  = Anim.stop

-- ── Rebindable hotkeys (fire under keepInput) ───────────────────────────────

lib.addKeybind({
    name        = 'animpos_camtoggle',
    description = 'Anim Pos — toggle Orbit / Free-Fly camera',
    defaultKey  = Config.Keybinds.cameraToggle,
    onPressed   = function()
        if State.active and not State.locked and not State.typing then
            Action.setCamMode(State.camMode == 'orbit' and 'free' or 'orbit')
        end
    end,
})

lib.addKeybind({
    name        = 'animpos_recenter',
    description = 'Anim Pos — recenter camera on character',
    defaultKey  = Config.Keybinds.recenter,
    onPressed   = function()
        if State.active and not State.locked and not State.typing then
            Action.recenter()
        end
    end,
})

-- The only way back out of cinematic mode, so it deliberately does NOT check
-- State.typing: the editor is hidden and no field can be focused anyway, and a
-- stale guard here would strand the player with no interface.
lib.addKeybind({
    name        = 'animpos_cinematic',
    description = 'Anim Pos — toggle cinematic mode',
    defaultKey  = Config.Keybinds.cinematic,
    onPressed   = function()
        if State.active and not State.locked and not State.paused then
            Action.setCinematic(not State.cinematic)
        end
    end,
})

-- ── NUI callbacks (JS -> Lua) ───────────────────────────────────────────────

local function reg(name, fn)
    RegisterNuiCallback(name, function(data, cb)
        local ok, err = pcall(fn, data or {})
        if not ok then print(('[nexdev_animpos] callback %s failed: %s'):format(name, err)) end
        cb('ok')
    end)
end

reg('ready',         function()      if State.active and not State.locked then UI.open(buildOpen()) end end)
reg('setCamMode',    function(d)     Action.setCamMode(d.mode) end)
reg('recenter',      function()      Action.recenter() end)
reg('setCinematic',  function(d)     Action.setCinematic(d.value) end)
reg('setFov',        function(d)     Camera.setFov(tonumber(d.value) or 0);     UI.settings(buildSettings()) end)
reg('setSensitivity',function(d)     Camera.setSensitivity(tonumber(d.value) or 0); UI.settings(buildSettings()) end)
reg('setInvertY',    function(d)     Camera.setInvertY(d.value and true or false);   UI.settings(buildSettings()) end)
reg('setRadius',     function(d)     Camera.setRadius(tonumber(d.value) or 0);      UI.settings(buildSettings()) end)
reg('setFocusHeight',function(d)     Camera.setFocusHeight(tonumber(d.value) or 0); UI.settings(buildSettings()) end)
reg('setFlySpeed',   function(d)     Camera.setFlySpeed(tonumber(d.value) or 0);    UI.settings(buildSettings()) end)
reg('nudge',         function(d)     Action.nudge(d.axis, tonumber(d.dir) or 0, d.fine and true or false) end)
reg('setCoord',      function(d)     Action.setCoord(d.axis, d.value) end)
reg('setHeading',    function(d)     Action.setHeading(d.value) end)
reg('setStep',       function(d)     Action.setStep(d.kind, d.value, d.link and true or false) end)
reg('setSpeed',      function(d)     Action.setSpeed(d.value) end)
reg('typing',        function(d)     State.typing = d.active and true or false end)
reg('confirm',       function()      Anim.confirm() end)
reg('cancel',        function()      Anim.stop() end)

-- ── Entry points ────────────────────────────────────────────────────────────

RegisterCommand(Config.Command, function()
    if cache.vehicle then return end

    if State.locked then
        Anim.resume()
    elseif State.active then
        Anim.stop()
    else
        Anim.start()
    end
end, false)

TriggerEvent('chat:addSuggestion', ('/%s'):format(Config.Command), Config.CommandSuggestion, {})

exports('CheckSit', function()
    return State.active
end)

exports('DisableCommands', function(disabled)
    State.paused = disabled
    if disabled then
        Camera.stop()
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
        UI.close()
    elseif State.active and not State.locked then
        openSession()
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and State.active then
        teardown(true)
    end
end)
