<script>
  import { markDirty, clearDirty } from '../nui.js';
  let {
    value = 0,
    min = 0,
    max = 1,
    step = 0.01,
    dkey = null,
    oninput = () => {},
  } = $props();

  let pct = $derived(
    max > min ? Math.min(100, Math.max(0, ((Number(value) - min) / (max - min)) * 100)) : 0
  );

  function handle(e) {
    oninput(parseFloat(e.currentTarget.value));
  }
  function down() { if (dkey) markDirty(dkey); }
  function up() { if (dkey) clearDirty(dkey); }
</script>

<div class="slider" style="--pct:{pct}%">
  <div class="track"><div class="fill"></div></div>
  <input
    type="range"
    {min}
    {max}
    {step}
    value={value}
    oninput={handle}
    onpointerdown={down}
    onpointerup={up}
    onpointercancel={up}
    onpointerleave={up}
  />
</div>

<style>
  .slider {
    position: relative;
    height: 26px;
    display: flex;
    align-items: center;
  }
  .track {
    position: absolute;
    left: 0;
    right: 0;
    height: 5px;
    border-radius: 999px;
    background: var(--bg-0);
    border: 1px solid var(--line);
    overflow: hidden;
  }
  .fill {
    height: 100%;
    width: var(--pct);
    background: var(--accent);
  }
  input[type='range'] {
    position: relative;
    z-index: 1;
    width: 100%;
    margin: 0;
    height: 26px;
    background: transparent;
    -webkit-appearance: none;
    appearance: none;
    cursor: pointer;
  }
  input[type='range']::-webkit-slider-thumb {
    -webkit-appearance: none;
    appearance: none;
    width: 18px;
    height: 18px;
    border-radius: 50%;
    background: #fff;
    border: 3px solid var(--accent);
    box-shadow: 0 0 0 3px var(--accent-soft), 0 2px 6px rgba(0, 0, 0, 0.5);
    transition: transform 120ms ease;
  }
  input[type='range']:active::-webkit-slider-thumb { transform: scale(1.12); }
</style>
