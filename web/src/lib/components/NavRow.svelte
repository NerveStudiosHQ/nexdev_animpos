<script>
  import Icon from './Icon.svelte';

  // A row on the root layer that pushes a sub-layer. Carries a live summary of
  // what is inside, so the drill-down never hides the current values.
  let { icon, title, summary = '', onclick = () => {} } = $props();
</script>

<button class="nav" type="button" {onclick}>
  <span class="ico"><Icon name={icon} size={15} /></span>
  <span class="txt">
    <span class="t">{title}</span>
    {#if summary}<span class="s tnum">{summary}</span>{/if}
  </span>
  <span class="chev"><Icon name="chevron-right" size={15} /></span>
</button>

<style>
  .nav {
    display: flex;
    align-items: center;
    gap: 1.1rem;
    width: 100%;
    min-height: var(--h-row);
    padding: 0.7rem 1.1rem 0.7rem 1rem;
    border: 1px solid var(--line);
    border-radius: var(--r-row);
    background: var(--bg-3);
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background 130ms ease, border-color 130ms ease, transform 90ms ease;
  }
  .nav:hover { background: var(--bg-4); border-color: var(--line-strong); }
  .nav:active { transform: translateY(1px); }

  .ico {
    display: grid;
    place-items: center;
    width: 2.8rem;
    height: 2.8rem;
    flex: 0 0 auto;
    border-radius: 0.7rem;
    background: var(--bg-0);
    border: 1px solid var(--line);
    color: var(--accent);
  }

  .txt { display: flex; flex-direction: column; gap: 0.3rem; min-width: 0; flex: 1 1 auto; }
  .t {
    font-size: var(--fs-base);
    font-weight: 600;
    line-height: 1.15;
    color: var(--text);
  }
  .s {
    font-size: var(--fs-cap);
    font-weight: 500;
    line-height: 1.15;
    color: var(--text-mute);
    /* Summaries are live values — never let one wrap and jog the row height. */
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .chev { color: var(--text-faint); flex: 0 0 auto; transition: color 130ms ease, transform 130ms ease; }
  .nav:hover .chev { color: var(--text); transform: translateX(2px); }
</style>
