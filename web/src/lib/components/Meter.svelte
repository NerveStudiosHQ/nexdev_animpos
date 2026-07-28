<script>
  // Horizontal progress read-out (character distance, fly-cam tether).
  // The fill is a scaleX, not a width: this updates ~15x/second and a width
  // animation would re-layout the whole card on every mirror tick.
  let { label, pct = 0, display = '', warn = false } = $props();

  let sx = $derived(Math.min(1, Math.max(0, Number(pct) || 0)));
</script>

<div class="meter">
  <span class="cap">{label}</span>
  <div class="bar"><div class="fill" class:warn style="transform:scaleX({sx})"></div></div>
  <span class="val tnum">{display}</span>
</div>

<style>
  .meter { display: flex; align-items: center; gap: 1rem; }
  .cap {
    font-size: var(--fs-cap);
    font-weight: 600;
    color: var(--text-dim);
    white-space: nowrap;
    line-height: 1;
  }
  .bar {
    flex: 1 1 auto;
    height: 0.6rem;
    border-radius: var(--r-pill);
    background: var(--bg-0);
    border: 1px solid var(--line);
    overflow: hidden;
  }
  .fill {
    height: 100%;
    width: 100%;
    background: var(--accent);
    transform-origin: left center;
    transition: transform 90ms linear, background 200ms ease;
  }
  /* At the limit the accent could be any colour, so signal with white + a pulse
     rather than a hue the theme may not have. */
  .fill.warn {
    background: var(--text);
    animation: meter-pulse 900ms ease-in-out infinite;
  }
  @keyframes meter-pulse {
    0%, 100% { opacity: 1; }
    50% { opacity: 0.55; }
  }
  .val {
    font-size: var(--fs-cap);
    font-weight: 600;
    color: var(--text-dim);
    white-space: nowrap;
    line-height: 1;
  }
</style>
