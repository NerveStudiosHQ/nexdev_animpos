// Single reactive mirror of the Lua State. The Lua side is the source of truth;
// this store is updated by incoming NUI messages (see nui.js) and read by every
// component. Components push changes back to Lua via nui.post().

export const ui = $state({
  open: false,
  capturing: false, // RMB held on the Lua side -> dim the panel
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
  cam: { mode: 'orbit', fov: 50, radius: 2.8, flySpeed: 8 },

  // ── settings (editable; from 'settings' / 'open') ──
  step: { move: 0.1, vertical: 0.1, rotate: 3 },
  stepIndex: 2,
  speed: 0.05,
  fov: 50,
  sensitivity: 8,
  invertY: false,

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
    maxDistance: 5.0,
    accent: '#FFFFFF',
  },

  keys: [], // bottom-bar keybind strip [{ keys:[], label }]
  uiColors: { confirm: '#3DDC84', cancel: '#FF5C5C', warn: '#F4B740' },
  toasts: [], // [{ id, kind, text }]
});
