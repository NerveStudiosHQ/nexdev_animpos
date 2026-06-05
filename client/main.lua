lib.locale()

--[[ nex_animpos ────────────────────────────────────────────────────────────
     Free-positions the player around an invisible, collision-less anchor prop
     so animations can be lined up without any collision snapping.

       /animpos   toggle positioning mode
       confirm    lock the position in place (HUD hides, prop goes networked)
       cancel     leave and return to the starting spot
──────────────────────────────────────────────────────────────────────────]]

local MODEL        = `prop_ld_can_01` -- compile-time hash, no runtime GetHashKey
local MAX_DISTANCE = 5.0              -- how far the anchor may stray from origin
local SPEED        = Config.MovementSpeed
local OFFSETS      = Config.Offsets
local CONTROLS     = Config.Controls

-- Single source of truth for the whole feature.
local State = {
    active  = false, -- in positioning mode
    locked  = false, -- position confirmed (movement frozen, HUD hidden)
    paused  = false, -- temporarily disabled by another resource
    object  = nil,   -- the anchor prop the ped is parented to
    origin  = nil,   -- where the ped started (max-distance anchor + restore point)
}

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

-- Restore the ped to a normal, unfrozen state and (optionally) its origin.
local function teardown(restore)
    UI.hide()
    destroyAnchor()

    local ped = cache.ped
    FreezeEntityPosition(ped, false)
    SetEntityInvincible(ped, false)
    SetVehicleRadioEnabled(ped, true)

    if restore and State.origin then
        SetEntityCoords(ped, State.origin.x, State.origin.y, State.origin.z - 1.0)
    end

    State.active = false
    State.locked = false
    State.paused = false
end

-- ── Mode control ──────────────────────────────────────────────────────────

local Anim = {}

local function renderLoop()
    UI.show()

    while State.active do
        Wait(0)

        local obj = State.object

        -- Confirmed: the spot is placed & networked. Stop steering the ped so the
        -- player (and their emote) isn't fought every frame; just wait for them to
        -- press cancel (X) or get in a vehicle, then release them.
        if State.locked then
            if IsDisabledControlJustPressed(0, CONTROLS.exitMoveMode) or cache.vehicle then
                Anim.stop()
                break
            end
        else
            UI.disableControls()

            local x, y, z = 0.0, 0.0, 0.0

            if obj and not State.paused then
                FreezeEntityPosition(obj, false)

                if IsDisabledControlPressed(0, CONTROLS.goForward)  then y =  OFFSETS.y end
                if IsDisabledControlPressed(0, CONTROLS.goBackward) then y = -OFFSETS.y end
                if IsDisabledControlPressed(0, CONTROLS.goLeft)     then x = -OFFSETS.x end
                if IsDisabledControlPressed(0, CONTROLS.goRight)    then x =  OFFSETS.x end
                if IsDisabledControlPressed(0, CONTROLS.goUp)       then z =  OFFSETS.z end
                if IsDisabledControlPressed(0, CONTROLS.goDown)     then z = -OFFSETS.z end

                if IsDisabledControlPressed(0, CONTROLS.turnLeft)  then rotateAnchor(obj,  OFFSETS.h) end
                if IsDisabledControlPressed(0, CONTROLS.turnRight) then rotateAnchor(obj, -OFFSETS.h) end

                if IsDisabledControlPressed(0, CONTROLS.blockCommands) then
                    State.locked = true
                    NetworkRegisterEntityAsNetworked(obj)
                    UI.hide()
                end

                if IsDisabledControlPressed(0, CONTROLS.exitMoveMode) then
                    Anim.stop()
                    break
                end
            end

            if obj then
                local target = GetOffsetFromEntityInWorldCoords(obj, x * SPEED, y * SPEED, z * SPEED)
                SetEntityVelocity(obj, 0.0, 0.0, 0.0)

                if #(target - State.origin) < MAX_DISTANCE then
                    SetEntityCoordsNoOffset(obj, target.x, target.y, target.z, false, false, false)
                end
                if not IsEntityAttachedToEntity(obj, cache.ped) then
                    attachPed(obj)
                end
                FreezeEntityPosition(obj, true)
            end

            if cache.vehicle then
                Anim.stop()
                break
            end
        end
    end
end

-- Enter positioning mode from a normal state.
function Anim.start()
    local ped = cache.ped
    State.origin = GetEntityCoords(ped)
    State.active = true
    State.locked = false

    SetEntityInvincible(ped, true)
    SetVehicleRadioEnabled(ped, false)

    State.object = spawnAnchor(State.origin, GetEntityHeading(ped))
    CreateThread(renderLoop)
end

-- Unlock a confirmed position and respawn the anchor where the ped now stands.
function Anim.resume()
    local ped = cache.ped
    if State.object then
        FreezeEntityPosition(ped, false)
        local heading = GetEntityHeading(State.object)
        local pos     = GetEntityCoords(ped)
        destroyAnchor()
        State.object = spawnAnchor(pos, heading)
    end

    State.locked = false
    if not State.paused then
        UI.show()
    end
end

function Anim.stop()
    -- Always drop the ped back onto its starting spot (solid, known-good ground).
    -- Releasing at the placed position is unsafe: it was positioned without
    -- collision, so the ped can fall straight through the map.
    teardown(true)
end

-- ── Entry points ──────────────────────────────────────────────────────────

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
        UI.hide()
    elseif State.active and not State.locked then
        UI.show()
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and State.active then
        teardown(true)
    end
end)
