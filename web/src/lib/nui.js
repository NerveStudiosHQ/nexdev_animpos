// NUI bridge: fetch() helper to call Lua callbacks, the window 'message' router
// that applies Lua -> JS updates into the reactive store, and the 'dirty' rule
// that stops an incoming mirror from fighting a control the user is dragging.

import { ui } from './state.svelte.js';

const RES =
  typeof window !== 'undefined' && typeof window.GetParentResourceName === 'function'
    ? window.GetParentResourceName()
    : 'nexdev_animpos';

export const inGame =
  typeof window !== 'undefined' && typeof window.GetParentResourceName === 'function';

// Fields the user is actively editing/dragging — skipped when applying mirrors.
const dirty = new Set();
export function markDirty(key) { dirty.add(key); }
export function clearDirty(key) { dirty.delete(key); }

export async function post(name, body = {}) {
  if (!inGame) return null;
  try {
    const res = await fetch(`https://${RES}/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(body),
    });
    return await res.json().catch(() => null);
  } catch {
    return null;
  }
}

// ── Throttled posts for continuous controls ────────────────────────────────
// A dragged range input fires `input` on every mouse move — up to the display
// refresh rate. Posting each one means ~120 fetches/second into the NUI handler,
// and every one of those makes Lua rebuild and echo a settings payload back.
// Coalesce per key at ~30 Hz instead: send the leading edge immediately so the
// control feels instant, then the last queued value on the trailing edge.
const LIVE_MS = 33;
const ACK_TIMEOUT = 500;
const pending = new Map(); // key -> { name, body } queued for the next window
const inflight = new Map(); // key -> promise for the most recent post
let liveTimer = 0;

function send(key, name, body) {
  const p = post(name, body);
  inflight.set(key, p);
  p.finally(() => {
    if (inflight.get(key) === p) inflight.delete(key);
  });
  return p;
}

function drain() {
  if (!pending.size) return;
  for (const [key, { name, body }] of pending) send(key, name, body);
  pending.clear();
}

export function postLive(key, name, body) {
  pending.set(key, { name, body });
  if (liveTimer) return; // already inside a window — the trailing flush takes it
  drain();
  liveTimer = setTimeout(() => {
    liveTimer = 0;
    drain();
  }, LIVE_MS);
}

// Flush this key's queued value and resolve once Lua has acknowledged it.
//
// A slider holds its dirty flag until this resolves. Clearing on pointerup
// alone leaves a window where the final value is still in flight while the
// ~15 Hz mirror is still reporting the previous one — which lands as a visible
// snap-back the instant the user lets go. Waiting for the ack closes it.
// The race is a dead-man switch: if a callback never answers, the field
// un-sticks after ACK_TIMEOUT rather than freezing for the session.
export async function settle(key) {
  const queued = pending.get(key);
  if (queued) {
    pending.delete(key);
    send(key, queued.name, queued.body);
  }
  const p = inflight.get(key);
  if (!p) return;
  await Promise.race([p, new Promise((r) => setTimeout(r, ACK_TIMEOUT))]);
}

function resetLive() {
  if (liveTimer) clearTimeout(liveTimer);
  liveTimer = 0;
  pending.clear();
  inflight.clear();
}

// ── colour helpers (derive press/soft accent from the configured accent) ──
function hexToRgb(hex) {
  const h = String(hex || '').replace('#', '');
  const full = h.length === 3 ? h.split('').map((c) => c + c).join('') : h;
  const n = parseInt(full, 16);
  if (Number.isNaN(n)) return { r: 91, g: 140, b: 255 };
  return { r: (n >> 16) & 255, g: (n >> 8) & 255, b: n & 255 };
}
const darken = ({ r, g, b }, f) =>
  `rgb(${Math.round(r * (1 - f))}, ${Math.round(g * (1 - f))}, ${Math.round(b * (1 - f))})`;
const soften = ({ r, g, b }, a) => `rgba(${r}, ${g}, ${b}, ${a})`;

function setVar(name, val) {
  if (val) document.documentElement.style.setProperty(name, val);
}

// Write only on change. The live mirror lands ~15x/second and most of it is
// unchanged between ticks; skipping equal writes keeps Svelte from re-running
// derivations and touching the DOM for values that did not actually move.
function set(obj, key, val) {
  if (val !== undefined && val !== null && obj[key] !== val) obj[key] = val;
}

// { value, min, max } -> clamped range, falling back to the current one.
function range(src, fallback) {
  if (!src || typeof src !== 'object') return fallback;
  const min = Number(src.min);
  const max = Number(src.max);
  if (!isFinite(min) || !isFinite(max) || max <= min) return fallback;
  return { min, max };
}

// ── apply incoming updates ──
function applyState(s) {
  if (!s) return;
  if (s.coords) {
    if (!dirty.has('coords.x')) set(ui.coords, 'x', s.coords.x);
    if (!dirty.has('coords.y')) set(ui.coords, 'y', s.coords.y);
    if (!dirty.has('coords.z')) set(ui.coords, 'z', s.coords.z);
  }
  if (!dirty.has('heading')) set(ui, 'heading', s.heading);
  set(ui, 'distance', s.distance);
  set(ui, 'distancePct', s.distancePct);
  if (s.atLimit !== undefined) set(ui, 'atLimit', !!s.atLimit);
  set(ui, 'inputTarget', s.inputTarget);

  if (s.cam) {
    const c = s.cam;
    set(ui.cam, 'mode', c.mode);
    set(ui.cam, 'fov', c.fov);
    set(ui.cam, 'radius', c.radius);
    set(ui.cam, 'liveRadius', c.liveRadius);
    set(ui.cam, 'flySpeed', c.flySpeed);
    set(ui.cam, 'pitch', c.pitch);
    set(ui.cam, 'yaw', c.yaw);
    set(ui.cam, 'camDist', c.camDist);
    set(ui.cam, 'camDistPct', c.camDistPct);
    set(ui, 'camMode', c.mode);

    // The mouse wheel edits radius (orbit) and fly-speed (free-fly) in-game,
    // outside the UI. Mirror those onto the editable fields so the sliders
    // track a scroll live — unless that slider is the one being dragged.
    if (!dirty.has('radius')) set(ui, 'radius', c.radius);
    if (!dirty.has('flySpeed')) set(ui, 'flySpeed', c.flySpeed);
    if (!dirty.has('fov')) set(ui, 'fov', c.fov);
  }
}

function applySettings(s) {
  if (!s) return;
  if (s.step) {
    if (!dirty.has('step.move')) set(ui.step, 'move', s.step.move);
    if (!dirty.has('step.move')) set(ui.step, 'vertical', s.step.vertical);
    if (!dirty.has('step.rotate')) set(ui.step, 'rotate', s.step.rotate);
  }
  if (!dirty.has('step.move')) set(ui, 'stepIndex', s.stepIndex);
  if (!dirty.has('speed')) set(ui, 'speed', s.speed);
  if (!dirty.has('fov')) set(ui, 'fov', s.fov);
  if (!dirty.has('sensitivity')) set(ui, 'sensitivity', s.sensitivity);
  if (!dirty.has('radius')) set(ui, 'radius', s.radius);
  if (!dirty.has('focusHeight')) set(ui, 'focusHeight', s.focusHeight);
  if (!dirty.has('flySpeed')) set(ui, 'flySpeed', s.flySpeed);
  if (s.invertY !== undefined) set(ui, 'invertY', !!s.invertY);
}

function applyOpen(msg) {
  const c = msg.config || {};
  const cfg = ui.config;

  ui.config = {
    steps: Array.isArray(c.steps) && c.steps.length ? c.steps : cfg.steps,
    stepRanges: c.stepRanges ?? cfg.stepRanges,
    fov: range(c.fov, cfg.fov),
    sensitivity: range(c.sensitivity, cfg.sensitivity),
    radius: range(c.radius, cfg.radius),
    focusHeight: range(c.focusHeight, cfg.focusHeight),
    flySpeed: range(c.flySpeed, cfg.flySpeed),
    speed: range(c.speed, cfg.speed),
    rotate: range(c.rotate, cfg.rotate),
    maxDistance: c.maxDistance ?? cfg.maxDistance,
    camDistMax: c.camDistMax ?? cfg.camDistMax,
    boostMult: c.boostMult ?? cfg.boostMult,
    slowMult: c.slowMult ?? cfg.slowMult,
    accent: c.accent ?? cfg.accent,
    cinematicBar: Number.isFinite(Number(c.cinematicBar))
      ? Math.min(0.45, Math.max(0, Number(c.cinematicBar)))
      : cfg.cinematicBar,
    binds: { ...cfg.binds, ...(c.binds ?? {}) },
  };

  ui.stepIndex = c.stepIndex ?? ui.stepIndex;
  if (c.uiPosition) ui.position = c.uiPosition;
  if (c.speed) ui.speed = c.speed.value;
  if (c.fov) ui.fov = c.fov.value;
  if (c.sensitivity) ui.sensitivity = c.sensitivity.value;
  if (c.radius) ui.radius = c.radius.value;
  if (c.focusHeight) ui.focusHeight = c.focusHeight.value;
  if (c.flySpeed) ui.flySpeed = c.flySpeed.value;
  if (c.invertY !== undefined) ui.invertY = !!c.invertY;
  ui.keys = msg.keys ?? [];
  if (msg.ui) ui.uiColors = msg.ui;

  // theme vars — single accent drives everything; pick a contrasting ink for
  // text that sits on top of the accent (black on light accents, white on dark).
  const accent = c.accent || ui.config.accent;
  const rgb = hexToRgb(accent);
  const lum = (0.299 * rgb.r + 0.587 * rgb.g + 0.114 * rgb.b) / 255;
  setVar('--accent', accent);
  setVar('--accent-press', darken(rgb, 0.18));
  setVar('--accent-soft', soften(rgb, 0.16));
  setVar('--accent-ink', lum > 0.6 ? '#000000' : '#ffffff');

  // Config.UI.scale. The stylesheet is authored in rem against a 62.5% root
  // (1rem = 10px), so rescaling the root scales the entire card — type, control
  // heights, padding and radii together. Clamped so a bad value can't
  // shrink the UI to nothing or blow it off-screen.
  const scale = Math.min(2, Math.max(0.5, Number(msg.ui?.scale) || 1));
  document.documentElement.style.fontSize = `${62.5 * scale}%`;

  if (msg.state) {
    applyState(msg.state);
    if (msg.state.step) ui.step = msg.state.step;
    ui.locked = !!msg.state.locked;
    ui.paused = !!msg.state.paused;
    ui.cinematic = !!msg.state.cinematic;
  }
  dirty.clear();
  resetLive();
  ui.open = true;
}

let toastSeq = 0;
const toastTimers = new Map();
function pushToast(kind, text) {
  const id = ++toastSeq;
  ui.toasts = [...ui.toasts, { id, kind: kind || 'info', text: text || '' }];
  toastTimers.set(
    id,
    setTimeout(() => {
      toastTimers.delete(id);
      ui.toasts = ui.toasts.filter((t) => t.id !== id);
    }, 2600)
  );
}

function clearToasts() {
  for (const t of toastTimers.values()) clearTimeout(t);
  toastTimers.clear();
  if (ui.toasts.length) ui.toasts = [];
}

function onMessage(event) {
  const msg = event.data;
  if (!msg || typeof msg !== 'object') return;
  switch (msg.action) {
    case 'open': applyOpen(msg); break;
    case 'state': applyState(msg); break;
    case 'settings': applySettings(msg); break;
    case 'mode':
      if (msg.camMode) ui.camMode = msg.camMode;
      if (msg.inputTarget) ui.inputTarget = msg.inputTarget;
      break;
    case 'focus': ui.capturing = !!msg.capturing; break;
    case 'cinematic': ui.cinematic = !!msg.on; break;
    case 'notify': pushToast(msg.kind, msg.text); break;
    case 'close':
      ui.open = false;
      ui.capturing = false;
      ui.cinematic = false;
      dirty.clear();
      resetLive();
      clearToasts();
      break;
  }
}

// Escape leaves the editor outright — not just the current sub-layer.
//
// Lua already reads this off control 200 and suppresses the pause menu, but the
// page holds NUI focus while positioning, so this is the path that cannot be
// missed. Both firing is fine: Anim.stop() ignores the second call.
function onKeyDown(e) {
  if (!ui.open || e.key !== 'Escape') return;
  e.preventDefault();
  post('cancel');
}

export function initNui() {
  window.addEventListener('message', onMessage);
  window.addEventListener('keydown', onKeyDown);
  post('ready');
  return () => {
    window.removeEventListener('message', onMessage);
    window.removeEventListener('keydown', onKeyDown);
    resetLive();
    clearToasts();
  };
}

// Dev convenience: when running `vite dev` outside FiveM, render a populated UI.
export function mockOpen() {
  window.postMessage(
    {
      action: 'open',
      config: {
        steps: [0.01, 0.05, 0.1, 0.25, 0.5, 1.0],
        stepIndex: 2,
        stepRanges: {
          move: { min: 0.01, max: 1.0 },
          vertical: { min: 0.01, max: 1.0 },
          rotate: { min: 1.0, max: 45.0 },
          speed: { min: 0.01, max: 0.2 },
        },
        speed: { value: 0.05, min: 0.01, max: 0.2 },
        rotate: { value: 3, min: 1.0, max: 45.0 },
        fov: { value: 50, min: 20, max: 75 },
        sensitivity: { value: 8, min: 1, max: 20 },
        invertY: false,
        radius: { value: 2.8, min: 0.8, max: 8.0 },
        focusHeight: { value: 0.45, min: 0.0, max: 1.6 },
        flySpeed: { value: 8, min: 2, max: 30 },
        camDistMax: 30.0,
        boostMult: 3.0,
        slowMult: 0.25,
        maxDistance: 5.0,
        accent: '#FFFFFF',
        uiPosition: 'center-right',
        binds: { recenter: 'F', cameraToggle: 'V' },
      },
      state: {
        camMode: 'orbit',
        inputTarget: 'character',
        locked: false,
        paused: false,
        coords: { x: 0.42, y: -1.13, z: 0.2 },
        heading: 215.4,
        distance: 1.23,
        distancePct: 0.246,
        atLimit: false,
        cam: {
          mode: 'orbit',
          fov: 50,
          radius: 2.8,
          liveRadius: 2.8,
          flySpeed: 8,
          pitch: 15,
          yaw: 215.4,
          camDist: 2.41,
          camDistPct: 0.08,
        },
        step: { move: 0.1, vertical: 0.1, rotate: 3 },
      },
      keys: [
        { keys: ['W', 'A', 'S', 'D'], label: 'Move' },
        { keys: ['Q', 'Z'], label: 'Up / Down' },
        { keys: ['↑', '↓', '←', '→'], label: 'Rotate / Move' },
        { keys: ['RMB'], label: 'Look' },
        { keys: ['Wheel'], label: 'Zoom' },
        { keys: ['V'], label: 'Orbit / Free-Fly' },
        { keys: ['F'], label: 'Recenter' },
        { keys: ['G'], label: 'Confirm' },
        { keys: ['X'], label: 'Cancel' },
      ],
      ui: { scale: 1.0, confirm: '#3DDC84', cancel: '#FF5C5C', warn: '#F4B740' },
    },
    '*'
  );
}
