<script>
  import Slider from './Slider.svelte';

  // Label + live value + slider. The one row shape every tuning control uses,
  // so labels, values and track spacing stay identical across all four layers.
  let {
    label,
    display = '',
    sub = '',
    value = 0,
    min = 0,
    max = 1,
    step = 0.01,
    dkey = null,
    oninput = () => {},
  } = $props();
</script>

<div class="field">
  <div class="cap">
    <span class="lbl">{label}</span>
    <span class="val tnum">{display}</span>
  </div>
  <Slider {value} {min} {max} {step} {dkey} {oninput} />
  {#if sub}<span class="sub">{sub}</span>{/if}
</div>

<style>
  .field { display: flex; flex-direction: column; gap: 0.6rem; }
  .cap { display: flex; align-items: baseline; justify-content: space-between; gap: 1rem; }
  .lbl {
    font-size: var(--fs-base);
    font-weight: 500;
    color: var(--text);
    line-height: 1;
  }
  .val {
    font-size: var(--fs-base);
    font-weight: 600;
    color: var(--accent);
    line-height: 1;
    white-space: nowrap;
  }
  .sub {
    margin-top: -0.2rem;
    font-size: var(--fs-cap);
    font-weight: 500;
    color: var(--text-faint);
    line-height: 1.35;
  }
</style>
