<script>
  import { onMount } from 'svelte';
  import { ui } from '../state.svelte.js';
  import { post } from '../nui.js';
  import Icon from './Icon.svelte';
  import RootLayer from './layers/RootLayer.svelte';
  import RigLayer from './layers/RigLayer.svelte';
  import ViewLayer from './layers/ViewLayer.svelte';
  import MoveLayer from './layers/MoveLayer.svelte';

  // ── Layer stack ───────────────────────────────────────────────────────────
  // One level deep: root -> (rig | view | move). `nav` counts navigations and
  // keys the block, so each layer swap builds a fresh element that carries its
  // entry animation from birth. Toggling a class on a live element instead
  // would re-fire the animation whenever that class changed for any reason.
  let route = $state('root');
  let dir = $state(1); // 1 = pushed a sub-layer, -1 = popped back to root
  let nav = $state(0);

  function go(next) {
    if (next === route) return;
    dir = 1;
    route = next;
    nav += 1;
  }

  function back() {
    if (route === 'root') return;
    dir = -1;
    route = 'root';
    nav += 1;
  }

  // ── Stage height ──────────────────────────────────────────────────────────
  // The layers are absolutely positioned so two can overlap during a swap, which
  // means the stage needs an explicit height. It is measured from the live layer
  // and animated, so the card grows/shrinks smoothly between layers of different
  // length instead of snapping.
  let measureEl = $state(null);
  let h = $state(0);
  let ready = $state(false);

  // Runs after the DOM update and before paint, so a taller layer never shows a
  // clipped first frame. `h` is written but never read here — no self-dependency.
  $effect(() => {
    nav; // re-measure on every layer swap
    if (measureEl) h = Math.ceil(measureEl.getBoundingClientRect().height);
  });

  // Catches reflows that happen outside a navigation: the web font landing, the
  // rig layer swapping orbit <-> free content when V is pressed, a read-out
  // gaining a digit.
  $effect(() => {
    const el = measureEl;
    if (!el || typeof ResizeObserver === 'undefined') return;
    const ro = new ResizeObserver(() => {
      h = Math.ceil(el.getBoundingClientRect().height);
    });
    ro.observe(el);
    return () => ro.disconnect();
  });

  // Enable the height transition only after the first measured frame, so the
  // card does not animate up from zero as it opens.
  onMount(() => {
    const id = requestAnimationFrame(() => { ready = true; });
    return () => cancelAnimationFrame(id);
  });
</script>

<div class="card panel anim-card" class:looking={ui.capturing}>
  <div class="stage" class:ready style="height:{h}px">
    <div class="measure" bind:this={measureEl}>
      {#key nav}
        <div class="layer" class:anim={nav > 0} class:pop={dir < 0}>
          {#if route === 'rig'}
            <RigLayer {back} />
          {:else if route === 'view'}
            <ViewLayer {back} />
          {:else if route === 'move'}
            <MoveLayer {back} />
          {:else}
            <RootLayer {go} />
          {/if}
        </div>
      {/key}
    </div>
  </div>

  <!-- Confirm / Cancel stay outside the stage: they are the session's exits and
       must be reachable from every layer, not just the root. -->
  <div class="actions group">
    <button class="btn cancel" type="button" onclick={() => post('cancel')}>
      <Icon name="close" size={15} /><span>Cancel</span><kbd>X</kbd>
    </button>
    <button class="btn confirm" type="button" onclick={() => post('confirm')}>
      <Icon name="check" size={15} /><span>Confirm</span><kbd>G</kbd>
    </button>
  </div>
</div>

<style>
  .card {
    pointer-events: auto;
    width: 36.8rem;
    box-sizing: border-box;
    display: flex;
    flex-direction: column;
    padding: var(--pad-card);
    border-radius: var(--r-panel);
  }

  /* Bleeds out to the card's border edge, then puts the gutter back on the
     inner layer. The clip boundary that `overflow: hidden` needs for the slide
     lands on the card edge instead of tight against the content — otherwise it
     shaves the halo off a slider thumb parked at either end of its track. */
  .stage {
    position: relative;
    overflow: hidden;
    margin: 0 calc(var(--pad-card) * -1);
  }
  .stage.ready { transition: height 220ms cubic-bezier(0.2, 0.8, 0.2, 1); }

  /* Absolute so its height is content-driven and independent of the stage's
     animated height — without this the two would feed each other. */
  .measure {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    box-sizing: border-box;
    padding: 0 var(--pad-card);
  }

  /* The layer stacks its group surfaces; the gap between them is the only
     separation they need now that each one carries its own background. */
  .layer {
    display: flex;
    flex-direction: column;
    gap: var(--gap-sec);
  }
  .layer.anim { animation: push-in 200ms cubic-bezier(0.2, 0.8, 0.2, 1) both; }
  .layer.anim.pop { animation-name: pop-in; }

  .actions {
    margin-top: var(--gap-sec);
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1rem;
  }
  .btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 0.8rem;
    height: var(--h-btn);
    border-radius: var(--r-row);
    border: 1px solid var(--line);
    font-size: var(--fs-base);
    font-weight: 600;
    cursor: pointer;
    transition: box-shadow 120ms ease, background 120ms ease, border-color 120ms ease,
      transform 90ms ease;
  }
  .btn:active { transform: translateY(1px); }
  .btn kbd {
    font-size: var(--fs-micro);
    font-weight: 700;
    padding: 0.2rem 0.6rem;
    border-radius: 0.5rem;
    background: rgba(128, 128, 128, 0.22);
    color: currentColor;
    line-height: 1.3;
  }
  .btn.confirm { background: var(--accent); border-color: var(--accent); color: var(--accent-ink); }
  .btn.confirm:hover { box-shadow: inset 0 0 0 999px rgba(0, 0, 0, 0.12); }
  .btn.cancel { background: transparent; border-color: var(--line-strong); color: var(--text); }
  .btn.cancel:hover { background: rgba(255, 255, 255, 0.07); border-color: var(--text-dim); }
</style>
