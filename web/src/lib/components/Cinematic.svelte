<script>
  import { ui } from '../state.svelte.js';

  // Letterbox bars. Everything else in the interface is unmounted while this is
  // on, so the single line in the bottom bar is the ONLY thing telling the
  // player how to get the editor back — it must never be conditional.
  const barVh = $derived((Number(ui.config.cinematicBar) || 0) * 100);
  const key = $derived(ui.config.binds.cinematic || 'C');
</script>

<div class="cine" style="--bar:{barVh}vh" aria-hidden="true">
  <div class="bar top"></div>
  <div class="bar bottom">
    <p class="hint">
      <span class="dot"></span>
      <span>Cinematic mode</span>
      <span class="sep">·</span>
      <span class="exit">Press <kbd>{key}</kbd> to bring the editor back</span>
    </p>
  </div>
</div>

<style>
  .cine {
    position: fixed;
    inset: 0;
    pointer-events: none; /* the cursor is released in cinematic mode anyway */
    z-index: 100;
  }

  .bar {
    position: absolute;
    left: 0;
    right: 0;
    height: var(--bar);
    background: #000;
    /* Slide in from off-screen: transform only, so the bars never re-layout. */
    animation: bar-in 420ms cubic-bezier(0.2, 0.8, 0.2, 1) both;
  }
  .bar.top { top: 0; --from: -100%; }
  .bar.bottom {
    bottom: 0;
    --from: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  @keyframes bar-in {
    from { transform: translate3d(0, var(--from), 0); }
    to { transform: none; }
  }

  /* Reads clearly on arrival, then settles to a whisper so it does not spoil a
     screenshot. Pure CSS with `both` fill — no timer to get out of sync. */
  .hint {
    margin: 0;
    display: flex;
    align-items: center;
    gap: 0.9rem;
    font-size: var(--fs-cap);
    font-weight: 500;
    color: rgba(255, 255, 255, 0.85);
    white-space: nowrap;
    animation: hint-settle 6s ease-out 500ms both;
  }
  @keyframes hint-settle {
    0%, 55% { opacity: 1; }
    100% { opacity: 0.32; }
  }

  .dot {
    width: 0.6rem;
    height: 0.6rem;
    border-radius: 50%;
    background: var(--accent);
    animation: dot-pulse 2.4s ease-in-out infinite;
  }
  @keyframes dot-pulse {
    0%, 100% { opacity: 1; }
    50% { opacity: 0.35; }
  }

  .sep { color: rgba(255, 255, 255, 0.35); }
  .exit { color: rgba(255, 255, 255, 0.62); }

  kbd {
    display: inline-block;
    padding: 0.2rem 0.6rem;
    margin: 0 0.15rem;
    border-radius: 0.5rem;
    background: rgba(255, 255, 255, 0.14);
    color: #fff;
    font-size: var(--fs-micro);
    font-weight: 700;
    line-height: 1.3;
  }
</style>
