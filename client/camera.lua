-- client/camera.lua
-- Scripted camera for positioning mode. ONE camera ('DEFAULT_SCRIPTED_CAMERA')
-- serves both an ORBIT mode (circles a focus point — usually the character) and a
-- FREE-FLY mode (flown through the world with WASD + mouse). The two modes are just
-- two ways of computing the same camera's transform, so switching never cuts.
--
-- The module owns ONLY the camera. It never moves the ped or the anchor — it reads
-- the focus point through a callback and reads the player's heading for re-centering.
-- All rotations use rotation order 2 and all angles are degrees unless noted.

Camera = {}

local CFG  = Config.Camera
local cos, sin, rad, deg, sqrt = math.cos, math.sin, math.rad, math.deg, math.sqrt
local atan, floor = math.atan, math.floor

-- Bounds read once, with fallbacks so an older hand-edited config.lua that
-- predates these keys still loads instead of erroring on a nil compare.
local SENS_MIN = CFG.sensitivityMin or 1.0
local SENS_MAX = CFG.sensitivityMax or 20.0
local FH_MIN   = CFG.focusHeightMin or 0.0
local FH_MAX   = CFG.focusHeightMax or 1.6

-- ── small math helpers ─────────────────────────────────────────────────────
local function clamp(v, lo, hi) return v < lo and lo or (v > hi and hi or v) end
local function lerp(a, b, t) return a + (b - a) * t end

-- Wrap an angle delta into [-180, 180] so smoothing always takes the short way round.
local function shortestAngle(from, to)
    local d = (to - from + 180.0) % 360.0 - 180.0
    return d
end

-- exp smoothing factor for this frame (framerate-independent).
local function expAlpha(dt) return 1.0 - math.exp(-CFG.smoothing * dt) end

-- ── module state ───────────────────────────────────────────────────────────
local S = {
    cam        = nil,
    mode       = CFG.defaultMode, -- 'orbit' | 'free'
    getFocus   = nil,             -- () -> vector3 (anchor coords)
    origin     = nil,             -- where the session started (fly-cam tether)

    fov  = CFG.fov,  tFov  = CFG.fov,
    sens = CFG.sensitivity,
    invertY = CFG.invertY,

    -- orbit (current + target)
    az = 0.0,  tAz = 0.0,
    el = 15.0, tEl = 15.0,
    radius = CFG.orbit.radius, tRadius = CFG.orbit.radius,
    focus  = vector3(0.0, 0.0, 0.0),
    focusHeight = CFG.focusHeight, -- live-tunable orbit target height

    -- free-fly
    flyPos   = vector3(0.0, 0.0, 0.0),
    flyYaw   = 0.0,
    flyPitch = 0.0,
    flySpeed = CFG.free.speed,
}

-- ── lifecycle ──────────────────────────────────────────────────────────────

-- Seed everything from the live gameplay camera so the very first scripted frame
-- sits exactly where the player was already looking, then ease the blend in.
function Camera.start(getFocusFn, origin)
    S.getFocus = getFocusFn
    S.origin   = origin or getFocusFn()

    local pos = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local fov = GetGameplayCamFov()

    S.cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA',
        pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, fov, true, 2)

    S.fov  = fov;  S.tFov = CFG.fov
    S.mode = CFG.defaultMode

    -- orbit seed from the current view direction
    S.az = rot.z;  S.tAz = rot.z
    S.el = clamp(rot.x, CFG.orbit.pitchMin, CFG.orbit.pitchMax)
    S.tEl = S.el
    S.radius = CFG.orbit.radius;  S.tRadius = CFG.orbit.radius
    S.focusHeight = CFG.focusHeight
    S.focus = getFocusFn() + vector3(0.0, 0.0, S.focusHeight)

    -- free-fly seed
    S.flyPos   = pos
    S.flyYaw   = rot.z
    S.flyPitch = rot.x
    S.flySpeed = CFG.free.speed

    RenderScriptCams(true, true, 600, true, false)
end

function Camera.stop()
    if not S.cam then return end
    local cam = S.cam
    S.cam = nil
    RenderScriptCams(false, true, 400, true, false)
    SetTimeout(450, function()
        if DoesCamExist(cam) then DestroyCam(cam, false) end
    end)
end

function Camera.active() return S.cam ~= nil end

-- ── per-frame update ───────────────────────────────────────────────────────
-- allowLook = the mouse is captured this frame (RMB held) and we are not typing.

local function readScroll()
    -- Works whether the OS cursor is on (241/242) or off (14/15).
    local upv   = GetDisabledControlNormal(0, 241) + GetDisabledControlNormal(0, 15)
    local downv = GetDisabledControlNormal(0, 242) + GetDisabledControlNormal(0, 14)
    return upv - downv
end

local function updateOrbit(dt, allowLook)
    if allowLook then
        local s = S.invertY and -1.0 or 1.0
        S.tAz = S.tAz - GetDisabledControlNormal(0, 1) * S.sens
        S.tEl = clamp(S.tEl - GetDisabledControlNormal(0, 2) * S.sens * s,
            CFG.orbit.pitchMin, CFG.orbit.pitchMax)
    end

    local sc = readScroll()
    if sc ~= 0.0 then
        S.tRadius = clamp(S.tRadius - sc * CFG.orbit.zoomStep,
            CFG.orbit.radiusMin, CFG.orbit.radiusMax)
    end

    local a = expAlpha(dt)
    S.az     = S.az + shortestAngle(S.az, S.tAz) * a
    S.el     = lerp(S.el, S.tEl, a)
    S.radius = lerp(S.radius, S.tRadius, a)
    S.fov    = lerp(S.fov, S.tFov, a)

    local want = S.getFocus() + vector3(0.0, 0.0, S.focusHeight)
    S.focus = vector3(lerp(S.focus.x, want.x, a), lerp(S.focus.y, want.y, a), lerp(S.focus.z, want.z, a))

    local pr, yr = rad(S.el), rad(S.az)
    local hyp = S.radius * cos(pr)
    SetCamCoord(S.cam,
        S.focus.x + sin(yr) * hyp,
        S.focus.y - cos(yr) * hyp,
        S.focus.z - sin(pr) * S.radius)
    SetCamRot(S.cam, S.el, 0.0, S.az, 2)
    SetCamFov(S.cam, S.fov)
end

local function updateFree(dt, allowLook, allowMove)
    if allowLook then
        local s = S.invertY and -1.0 or 1.0
        S.flyYaw   = S.flyYaw - GetDisabledControlNormal(0, 1) * S.sens
        S.flyPitch = clamp(S.flyPitch - GetDisabledControlNormal(0, 2) * S.sens * s, -89.0, 89.0)
    end

    -- Scroll adjusts fly-speed; it is mouse input, so it stays live even while typing.
    local sc = readScroll()
    if sc ~= 0.0 then
        S.flySpeed = clamp(S.flySpeed + sc * CFG.free.zoomStep, CFG.free.speedMin, CFG.free.speedMax)
    end

    -- Keyboard flight is gated by allowMove (suspended while a numeric field is focused).
    if allowMove then
        local py, yw = rad(S.flyPitch), rad(S.flyYaw)
        local fwd = vector3(-sin(yw) * cos(py), cos(yw) * cos(py), sin(py))
        local rgt = vector3(cos(yw), sin(yw), 0.0)
        local up  = vector3(0.0, 0.0, 1.0)

        local C = Config.Controls
        local move = vector3(0.0, 0.0, 0.0)
        if IsDisabledControlPressed(0, C.goForward)  then move = move + fwd end
        if IsDisabledControlPressed(0, C.goBackward) then move = move - fwd end
        if IsDisabledControlPressed(0, C.goRight)    then move = move + rgt end
        if IsDisabledControlPressed(0, C.goLeft)     then move = move - rgt end
        if IsDisabledControlPressed(0, C.goUp)       then move = move + up  end
        if IsDisabledControlPressed(0, C.goDown)     then move = move - up  end

        local mult = 1.0
        if IsDisabledControlPressed(0, C.boost) then mult = CFG.free.boostMult
        elseif IsDisabledControlPressed(0, C.slow) then mult = CFG.free.slowMult end

        local len = #move
        if len > 0.0 then
            local step = (S.flySpeed * mult * dt) / len
            local nextPos = S.flyPos + move * step
            if #(nextPos - S.origin) <= CFG.free.maxDistance then
                S.flyPos = nextPos
            end
        end
    end

    local a = expAlpha(dt)
    S.fov = lerp(S.fov, S.tFov, a)

    SetCamCoord(S.cam, S.flyPos.x, S.flyPos.y, S.flyPos.z)
    SetCamRot(S.cam, S.flyPitch, 0.0, S.flyYaw, 2)
    SetCamFov(S.cam, S.fov)
end

-- allowLook  = mouse may drive the view (RMB held and not typing)
-- allowMove  = keyboard may drive movement (not typing)
function Camera.update(dt, allowLook, allowMove)
    if not S.cam then return end
    if S.mode == 'orbit' then
        updateOrbit(dt, allowLook)
    else
        updateFree(dt, allowLook, allowMove)
    end
end

-- ── mode / settings ────────────────────────────────────────────────────────

-- Switch modes by reseeding the destination from the current transform, so the
-- single shared camera flows from one mode into the other without a cut.
function Camera.setMode(m)
    if m ~= 'orbit' and m ~= 'free' then return S.mode end
    if m == S.mode then return S.mode end

    if m == 'free' then
        -- orbit -> free: keep looking from exactly where we are now.
        S.flyPos   = GetCamCoord(S.cam)
        S.flyYaw   = S.az
        S.flyPitch = S.el
    else
        -- free -> orbit: back-solve azimuth/elevation/radius toward the focus.
        local want = S.getFocus() + vector3(0.0, 0.0, S.focusHeight)
        local d = want - S.flyPos
        local flat = sqrt(d.x * d.x + d.y * d.y)
        S.tRadius = clamp(#d, CFG.orbit.radiusMin, CFG.orbit.radiusMax)
        S.tAz = deg(atan(-d.x, d.y))
        S.tEl = clamp(deg(atan(d.z, flat)), CFG.orbit.pitchMin, CFG.orbit.pitchMax)
        -- start the smooth from the current view so it eases instead of snapping
        S.az, S.el, S.radius = S.flyYaw, S.flyPitch, #d
        S.focus = want
    end

    S.mode = m
    return S.mode
end

function Camera.getMode() return S.mode end

function Camera.setFov(v)
    S.tFov = clamp(v + 0.0, CFG.fovMin, CFG.fovMax)
    return S.tFov
end

function Camera.setSensitivity(v)
    S.sens = clamp(v + 0.0, SENS_MIN, SENS_MAX)
    return S.sens
end

-- Orbit dolly distance. Drives the TARGET only, so the existing exponential
-- smoothing eases into the new radius exactly like a mouse-wheel zoom does.
function Camera.setRadius(v)
    S.tRadius = clamp(v + 0.0, CFG.orbit.radiusMin, CFG.orbit.radiusMax)
    return S.tRadius
end

-- Height of the orbit target above the ped root. Applied on the next frame's
-- focus lerp, so raising it pans the shot up smoothly instead of snapping.
function Camera.setFocusHeight(v)
    S.focusHeight = clamp(v + 0.0, FH_MIN, FH_MAX)
    return S.focusHeight
end

-- Free-fly travel speed (m/s before the boost/slow multipliers).
function Camera.setFlySpeed(v)
    S.flySpeed = clamp(v + 0.0, CFG.free.speedMin, CFG.free.speedMax)
    return S.flySpeed
end

function Camera.setInvertY(b)
    S.invertY = b and true or false
    return S.invertY
end

-- Re-frame the character: orbit behind the ped at default distance.
function Camera.recenter()
    if S.mode == 'free' then
        Camera.setMode('orbit')
    end
    local heading = GetEntityHeading(cache.ped)
    S.tAz     = heading + 180.0
    S.tEl     = 15.0
    S.tRadius = CFG.orbit.radius
end

-- Right/forward (flattened) basis for camera-relative CHARACTER movement.
-- Follows the orbit azimuth in orbit mode and the fly-cam yaw in free-fly.
function Camera.getGroundBasis()
    local yr = rad(S.mode == 'free' and S.flyYaw or S.az)
    return vector3(cos(yr), sin(yr), 0.0), vector3(-sin(yr), cos(yr), 0.0)
end

-- Snapshot for the UI status read-outs.
--
-- Editable values report the TARGET (tFov / tRadius), never the smoothed
-- current value. A slider bound to a mid-lerp number would jitter under the
-- ~15 Hz mirror and fight the drag; the target is stable between edits.
-- `liveRadius` / `pitch` / `yaw` / `camDist` are read-only telemetry.
function Camera.getState()
    local free = S.mode == 'free'

    -- True camera position works for both modes (in free-fly it equals flyPos).
    local camDist = 0.0
    if S.cam and S.origin and DoesCamExist(S.cam) then
        camDist = #(GetCamCoord(S.cam) - S.origin)
    end

    return {
        mode        = S.mode,
        fov         = floor(S.tFov + 0.5),
        radius      = S.tRadius,
        liveRadius  = S.radius,
        focusHeight = S.focusHeight,
        flySpeed    = S.flySpeed,
        sens        = S.sens,
        invertY     = S.invertY,

        -- telemetry
        pitch       = free and S.flyPitch or S.el,
        yaw         = (free and S.flyYaw or S.az) % 360.0,
        camDist     = camDist,
        camDistMax  = CFG.free.maxDistance,
        boostMult   = CFG.free.boostMult,
        slowMult    = CFG.free.slowMult,
    }
end
