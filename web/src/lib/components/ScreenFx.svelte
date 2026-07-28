<script>
  import { ui } from '../state.svelte.js';
  // Full-screen ambience while positioning. CEF-safe: only gradients + transform/
  // opacity animations (no filter / backdrop-filter). Sits behind the panels and
  // never takes input. The vignette also darkens behind the top-left text so the
  // background-less instructions stay legible.
</script>

<!-- The vignette survives cinematic mode — it is photography, not interface.
     The viewfinder brackets and the top scrim do not: they exist to frame and
     seat the panels that cinematic mode just took away. -->
<div class="fx" class:cinematic={ui.cinematic}>
  <div class="vignette"></div>
  <div class="vignette strong" class:on={ui.capturing}></div>
  <div class="scrim"></div>
  <span class="bracket tl"></span>
  <span class="bracket tr"></span>
  <span class="bracket bl"></span>
  <span class="bracket br"></span>
  <div class="scan"></div>
</div>

<style>
  .fx {
    position: fixed;
    inset: 0;
    pointer-events: none;
    overflow: hidden;
    animation: fx-in 450ms ease-out both;
  }

  /* Cinematic vignette — transparent center, darkened edges. */
  .vignette {
    position: absolute;
    inset: 0;
    background: radial-gradient(135% 115% at 50% 45%, rgba(0, 0, 0, 0) 52%, rgba(0, 0, 0, 0.55) 100%);
  }
  /* Deepens while the mouse is captured for camera look (frames the subject). */
  .vignette.strong {
    background: radial-gradient(120% 100% at 50% 45%, rgba(0, 0, 0, 0) 36%, rgba(0, 0, 0, 0.62) 100%);
    opacity: 0;
    transition: opacity 240ms ease;
  }
  .vignette.strong.on { opacity: 1; }

  /* Subtle top scrim to seat the instructions/title over bright scenery. */
  .scrim {
    position: absolute;
    inset: 0;
    background: linear-gradient(180deg, rgba(0, 0, 0, 0.3) 0%, rgba(0, 0, 0, 0) 15%);
  }

  /* Viewfinder corner brackets (accent, subtle) — "mode active" framing. */
  .bracket {
    position: absolute;
    width: 22px;
    height: 22px;
    border: 2px solid var(--accent);
    opacity: 0.4;
    animation: bracket-in 500ms ease-out 120ms both;
  }
  .bracket.tl { top: 16px; left: 16px; border-right: 0; border-bottom: 0; border-radius: 6px 0 0 0; }
  .bracket.tr { top: 16px; right: 16px; border-left: 0; border-bottom: 0; border-radius: 0 6px 0 0; }
  .bracket.bl { bottom: 16px; left: 16px; border-right: 0; border-top: 0; border-radius: 0 0 0 6px; }
  .bracket.br { bottom: 16px; right: 16px; border-left: 0; border-top: 0; border-radius: 0 0 6px 0; }

  /* One-shot scan sweep on open. */
  .scan {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: 180px;
    background: linear-gradient(
      180deg,
      rgba(255, 255, 255, 0) 0%,
      rgba(255, 255, 255, 0.06) 68%,
      rgba(255, 255, 255, 0.22) 94%,
      rgba(255, 255, 255, 0.5) 100%
    );
    transform: translateY(-200px);
    animation: scan-sweep 1250ms cubic-bezier(0.33, 0, 0.2, 1) 150ms 1 both;
  }

  .fx.cinematic .bracket,
  .fx.cinematic .scrim { opacity: 0; }
  .fx.cinematic .bracket { transition: opacity 220ms ease; }

  @keyframes fx-in { from { opacity: 0; } to { opacity: 1; } }
  @keyframes bracket-in { from { opacity: 0; transform: scale(0.7); } to { opacity: 0.4; transform: scale(1); } }
  @keyframes scan-sweep {
    0% { transform: translateY(-200px); opacity: 0; }
    12% { opacity: 1; }
    85% { opacity: 1; }
    100% { transform: translateY(105vh); opacity: 0; }
  }
</style>
