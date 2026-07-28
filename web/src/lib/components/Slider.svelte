<script>
  import { markDirty, clearDirty, settle } from '../nui.js';

  let {
    value = 0,
    min = 0,
    max = 1,
    step = 0.01,
    dkey = null,
    oninput = () => {},
  } = $props();

  // 0..1 — drives a scaleX on the fill instead of a width, so a drag stays on
  // the compositor and never re-layouts the panel.
  let sx = $derived(
    max > min ? Math.min(1, Math.max(0, (Number(value) - min) / (max - min))) : 0
  );

  let dragging = false;
  let dragId = 0;

  function handle(e) {
    oninput(parseFloat(e.currentTarget.value));
  }

  // The dirty flag is released on a window-level pointerup, not on the input's
  // own pointerleave: this control is ~24px tall, so an ordinary horizontal drag
  // slips off it vertically all the time. Releasing on leave would un-dirty the
  // field mid-drag and let the ~15 Hz mirror snap the thumb back under the cursor.
  function down() {
    if (!dkey || dragging) return;
    dragging = true;
    dragId += 1;
    markDirty(dkey);
    window.addEventListener('pointerup', up);
    window.addEventListener('pointercancel', up);
  }

  async function up() {
    if (!dragging) return;
    dragging = false;
    window.removeEventListener('pointerup', up);
    window.removeEventListener('pointercancel', up);

    // Hold the field dirty until Lua has acknowledged the final value.
    const id = dragId;
    await settle(dkey);
    // A new drag may have started while that was in flight — it owns the flag now.
    if (dragId === id) clearDirty(dkey);
  }

  $effect(() => () => up()); // release if the layer unmounts mid-drag
</script>

<div class="slider" style="--sx:{sx}">
  <div class="track"><div class="fill"></div></div>
  <!-- tabindex -1: NUI focus keeps input flowing to the game, and the arrow keys
       are bound to character rotation. A focusable range would eat them. -->
  <input
    type="range"
    tabindex="-1"
    {min}
    {max}
    {step}
    {value}
    oninput={handle}
    onpointerdown={down}
  />
</div>

<style>
  .slider {
    position: relative;
    height: var(--h-slider);
    display: flex;
    align-items: center;
  }
  .track {
    position: absolute;
    left: 0;
    right: 0;
    height: 0.5rem;
    border-radius: var(--r-pill);
    background: var(--bg-0);
    border: 1px solid var(--line);
    overflow: hidden;
  }
  .fill {
    height: 100%;
    width: 100%;
    background: var(--accent);
    transform: scaleX(var(--sx));
    transform-origin: left center;
  }
  input[type='range'] {
    position: relative;
    z-index: 1;
    width: 100%;
    margin: 0;
    height: var(--h-slider);
    background: transparent;
    -webkit-appearance: none;
    appearance: none;
    cursor: pointer;
  }
  input[type='range']::-webkit-slider-thumb {
    -webkit-appearance: none;
    appearance: none;
    width: 1.6rem;
    height: 1.6rem;
    border-radius: 50%;
    background: #fff;
    border: 0.3rem solid var(--accent);
    box-shadow: 0 0 0 0.3rem var(--accent-soft), 0 2px 6px rgba(0, 0, 0, 0.5);
    transition: transform 120ms ease;
  }
  input[type='range']:active::-webkit-slider-thumb { transform: scale(1.12); }
</style>
