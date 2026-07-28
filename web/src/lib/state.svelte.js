// Single reactive mirror of the Lua State. The Lua side is the source of truth;
// this store is updated by incoming NUI messages (see nui.js) and read by every
// component. Components push changes back to Lua via nui.post().
//
// Two kinds of field live here, and the split matters:
//   * EDITABLE  (fov, sensitivity, radius, focusHeight, flySpeed, step, speed)
//     — bound to sliders/toggles. Lua reports the TARGET value for these, and
//       nui.js skips applying one while the user is dragging it (see `dirty`).
//   * TELEMETRY (coords, heading, distance, cam.*) — read-only read-outs,
//     applied unconditionally at the ~15 Hz mirror rate.

export const ui = $state({
  open: false,
  capturing: false, // RMB held on the Lua side -> dim the panel
  cinematic: false, // letterboxed: every panel hidden, bars + one hint line only
  position: 'bottom-right', // anchor for the control card (instructions are always top-left)

  // ── live (from 'state' / 'mode' / 'open') ──
  camMode: 'orbit', // 'orbit' | 'free'
  inputTarget: 'character', // 'character' (orbit) | 'camera' (free)
  locked: false,
  paused: false,
  coords: { x: 0, y: 0, z: 0 }, // offset from the start point (metres)
  heading: 0,
  distance: 0,
  distancePct: 0,
  atLimit: false,

  // read-only camera telemetry
  cam: {
    mode: 'orbit',
    fov: 50,
    radius: 2.8,
    liveRadius: 2.8,
    flySpeed: 8,
    pitch: 0,
    yaw: 0,
    camDist: 0,
    camDistPct: 0,
  },

  // ── settings (editable; from 'settings' / 'open') ──
  step: { move: 0.1, vertical: 0.1, rotate: 3 },
  stepIndex: 2,
  speed: 0.05,
  fov: 50,
  sensitivity: 8,
  invertY: false,
  radius: 2.8,
  focusHeight: 0.45,
  flySpeed: 8,

  // ── static config (ranges) ──
  config: {
    steps: [0.01, 0.05, 0.1, 0.25, 0.5, 1.0],
    stepRanges: {
      move: { min: 0.01, max: 1.0 },
      vertical: { min: 0.01, max: 1.0 },
      rotate: { min: 1.0, max: 45.0 },
      speed: { min: 0.01, max: 0.2 },
    },
    fov: { min: 20, max: 75 },
    sensitivity: { min: 1, max: 20 },
    radius: { min: 0.8, max: 8.0 },
    focusHeight: { min: 0.0, max: 1.6 },
    flySpeed: { min: 2.0, max: 30.0 },
    speed: { min: 0.01, max: 0.2 },
    rotate: { min: 1.0, max: 45.0 },
    maxDistance: 5.0,
    camDistMax: 30.0,
    boostMult: 3.0,
    slowMult: 0.25,
    accent: '#FFFFFF',
    cinematicBar: 0.12, // height of ONE letterbox bar, as a fraction of the screen
    binds: { recenter: 'F', cameraToggle: 'V', cinematic: 'C' },
  },

  keys: [], // bottom-bar keybind strip [{ keys:[], label }]
  uiColors: { confirm: '#3DDC84', cancel: '#FF5C5C', warn: '#F4B740' },
  toasts: [], // [{ id, kind, text }]
});
