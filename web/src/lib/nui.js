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

// ── apply incoming updates ──
function applyState(s) {
  if (!s) return;
  if (s.coords) {
    if (!dirty.has('coords.x')) ui.coords.x = s.coords.x;
    if (!dirty.has('coords.y')) ui.coords.y = s.coords.y;
    if (!dirty.has('coords.z')) ui.coords.z = s.coords.z;
  }
  if (s.heading !== undefined && !dirty.has('heading')) ui.heading = s.heading;
  if (s.distance !== undefined) ui.distance = s.distance;
  if (s.distancePct !== undefined) ui.distancePct = s.distancePct;
  if (s.atLimit !== undefined) ui.atLimit = s.atLimit;
  if (s.inputTarget) ui.inputTarget = s.inputTarget;
  if (s.cam) {
    ui.cam = s.cam;
    ui.camMode = s.cam.mode;
  }
}

function applySettings(s) {
  if (!s) return;
  if (s.step) {
    if (!dirty.has('step.move')) ui.step.move = s.step.move;
    if (!dirty.has('step.vertical')) ui.step.vertical = s.step.vertical;
    if (!dirty.has('step.rotate')) ui.step.rotate = s.step.rotate;
  }
  if (s.stepIndex !== undefined && !dirty.has('step.move')) ui.stepIndex = s.stepIndex;
  if (s.speed !== undefined && !dirty.has('speed')) ui.speed = s.speed;
  if (s.fov !== undefined && !dirty.has('fov')) ui.fov = s.fov;
  if (s.sensitivity !== undefined && !dirty.has('sensitivity')) ui.sensitivity = s.sensitivity;
  if (s.invertY !== undefined) ui.invertY = s.invertY;
}

function applyOpen(msg) {
  const c = msg.config || {};
  ui.config = {
    steps: c.steps ?? ui.config.steps,
    stepRanges: c.stepRanges ?? ui.config.stepRanges,
    fov: c.fov ? { min: c.fov.min, max: c.fov.max } : ui.config.fov,
    sensitivity: c.sensitivity ? { min: c.sensitivity.min, max: c.sensitivity.max } : ui.config.sensitivity,
    radius: c.radius ? { min: c.radius.min, max: c.radius.max } : ui.config.radius,
    maxDistance: c.maxDistance ?? ui.config.maxDistance,
    accent: c.accent ?? ui.config.accent,
  };
  ui.stepIndex = c.stepIndex ?? ui.stepIndex;
  if (c.uiPosition) ui.position = c.uiPosition;
  if (c.speed) ui.speed = c.speed.value;
  if (c.fov) ui.fov = c.fov.value;
  if (c.sensitivity) ui.sensitivity = c.sensitivity.value;
  if (c.invertY !== undefined) ui.invertY = c.invertY;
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
  if (msg.ui && msg.ui.scale) {
    document.documentElement.style.fontSize = `${16 * msg.ui.scale}px`;
  }

  if (msg.state) {
    applyState(msg.state);
    ui.step = msg.state.step ?? ui.step;
    ui.locked = !!msg.state.locked;
    ui.paused = !!msg.state.paused;
  }
  dirty.clear();
  ui.open = true;
}

let toastSeq = 0;
function pushToast(kind, text) {
  const id = ++toastSeq;
  ui.toasts = [...ui.toasts, { id, kind: kind || 'info', text: text || '' }];
  setTimeout(() => {
    ui.toasts = ui.toasts.filter((t) => t.id !== id);
  }, 2600);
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
    case 'notify': pushToast(msg.kind, msg.text); break;
    case 'close':
      ui.open = false;
      ui.capturing = false;
      dirty.clear();
      break;
  }
}

export function initNui() {
  window.addEventListener('message', onMessage);
  post('ready');
  return () => window.removeEventListener('message', onMessage);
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
        fov: { value: 50, min: 20, max: 75 },
        sensitivity: { value: 8, min: 1, max: 20 },
        invertY: false,
        radius: { value: 2.8, min: 0.8, max: 8.0 },
        maxDistance: 5.0,
        accent: '#FFFFFF',
        uiPosition: 'bottom-right',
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
        cam: { mode: 'orbit', fov: 50, radius: 2.8, flySpeed: 8 },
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
