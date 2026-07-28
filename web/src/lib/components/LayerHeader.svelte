<script>
  import Icon from './Icon.svelte';

  // Sub-layer title bar. The whole bar is the back target, not just the arrow —
  // a 15px chevron is a poor hit box with the mouse under camera control.
  let { title, badge = '', onback = () => {} } = $props();
</script>

<div class="head">
  <button class="back" type="button" onclick={onback}>
    <span class="chev"><Icon name="chevron-left" size={15} /></span>
    <span class="t">{title}</span>
  </button>
  {#if badge}<span class="badge tnum">{badge}</span>{/if}
</div>

<style>
  .head { display: flex; align-items: center; gap: 1rem; }

  /* The whole title stays clickable — a 15px chevron is a poor hit box with the
     mouse also driving the camera — but the button itself never paints. Giving
     the <button> a hover background washed a highlight bar across the entire
     heading, which reads as selected text, not as a control. Only the chevron
     responds. */
  .back {
    display: inline-flex;
    align-items: center;
    gap: 1rem;
    flex: 1 1 auto;
    min-width: 0;
    padding: 0;
    border: 0;
    background: transparent;
    color: var(--text);
    cursor: pointer;
  }
  .chev {
    display: grid;
    place-items: center;
    width: 2.8rem;
    height: 2.8rem;
    flex: 0 0 auto;
    border-radius: 0.8rem;
    background: var(--bg-3);
    border: 1px solid var(--line);
    color: var(--accent);
    transition: background 130ms ease, border-color 130ms ease, transform 130ms ease;
  }
  .back:hover .chev {
    background: var(--bg-4);
    border-color: var(--line-strong);
    transform: translateX(-2px);
  }
  .back:active .chev { transform: translateX(-2px) scale(0.94); }
  .t {
    font-size: var(--fs-md);
    font-weight: 600;
    line-height: 1;
    letter-spacing: var(--track-tight);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .badge {
    flex: 0 0 auto;
    padding: 0.35rem 0.7rem;
    border-radius: var(--r-pill);
    background: var(--bg-0);
    border: 1px solid var(--line);
    font-size: var(--fs-cap);
    font-weight: 600;
    color: var(--text-mute);
    line-height: 1.3;
  }
</style>
