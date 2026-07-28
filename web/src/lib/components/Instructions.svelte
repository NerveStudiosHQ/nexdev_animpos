<script>
  import { ui } from '../state.svelte.js';
  // Top-left informational text (no background, white text + shadow):
  //  1. an "about" block — title + paragraph
  //  2. a separate controls/keybinds block, sourced from ui.keys
</script>

<aside class="instr">
  <section class="about">
    <h1 class="title">Animation Positioning</h1>
    <p class="para">
      Freely place your character anywhere with no collision snapping — ideal for
      screenshots, posing and lining up animations. Move the camera to frame your
      shot, then <b>Confirm</b> to lock the pose in place, or <b>Cancel</b> to
      return to where you started.
    </p>
  </section>

  <section class="ctrls">
    <h2 class="cap">Controls</h2>
    <dl class="list">
      {#each ui.keys as k, i (i)}
        <div class="row">
          <dt class="keys">{#each k.keys as key (key)}<span class="key">{key}</span>{/each}</dt>
          <dd class="lbl">{k.label}</dd>
        </div>
      {/each}
    </dl>
  </section>
</aside>

<style>
  .instr {
    position: fixed;
    top: 2.6rem;
    left: 3rem;
    max-width: 30rem;
    pointer-events: none;
    text-shadow: var(--shadow-text);
    display: flex;
    flex-direction: column;
    gap: 2rem;
  }

  /* about */
  .title {
    margin: 0;
    font-size: var(--fs-lg);
    font-weight: 700;
    letter-spacing: var(--track-tight);
    color: var(--text);
    line-height: 1.15;
  }
  .para {
    margin: 0.8rem 0 0;
    max-width: 29rem;
    font-size: var(--fs-sm);
    font-weight: 500;
    line-height: 1.55;
    color: var(--text-dim);
  }
  .para b { color: var(--text); font-weight: 600; }

  /* controls */
  .cap {
    margin: 0 0 1.1rem;
    font-size: var(--fs-sm);
    font-weight: 600;
    color: var(--accent);
  }
  .list {
    margin: 0;
    display: grid;
    grid-template-columns: max-content 1fr;
    column-gap: 1.4rem;
    row-gap: 0.9rem;
    align-items: baseline;
  }
  .row { display: contents; }
  .keys { justify-self: end; display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 0.6rem; }
  .key { font-size: var(--fs-sm); font-weight: 700; color: var(--text); line-height: 1.25; }
  .lbl { margin: 0; font-size: var(--fs-sm); font-weight: 500; color: var(--text-dim); line-height: 1.25; }
</style>
