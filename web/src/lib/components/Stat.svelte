<script>
  // Read-only key/value tile. Used for the position read-outs and for the
  // camera telemetry grid, so both stay on the same rhythm.
  let { k, v, tone = 'normal' } = $props(); // tone: 'normal' | 'accent' | 'warn'
</script>

<div class="stat" class:accent={tone === 'accent'} class:warn={tone === 'warn'}>
  <span class="k">{k}</span>
  <span class="v tnum">{v}</span>
</div>

<style>
  .stat {
    display: flex;
    align-items: center;
    gap: 0.8rem;
    height: 3.6rem;
    padding: 0 1.2rem;
    border-radius: 0.9rem;
    background: var(--bg-0);
    border: 1px solid var(--line);
  }
  .k {
    font-size: var(--fs-cap);
    font-weight: 600;
    line-height: 1;
    color: var(--text-mute);
    white-space: nowrap;
  }
  .v {
    margin-left: auto;
    font-size: var(--fs-base);
    font-weight: 600;
    line-height: 1;
    color: var(--text);
    white-space: nowrap;
  }
  .stat.accent .v { color: var(--accent); }
  .stat.warn { border-color: var(--line-strong); }
  .stat.warn .v { color: var(--accent); }
</style>
