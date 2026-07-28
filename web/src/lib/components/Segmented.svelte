<script>
  import Icon from './Icon.svelte';
  let { options = [], value, onchange = () => {} } = $props();
  let activeIndex = $derived(Math.max(0, options.findIndex((o) => o.value === value)));
</script>

<div class="seg" style="--n:{options.length}">
  <div class="seg-ind" style="transform: translate3d({activeIndex * 100}%, 0, 0)"></div>
  {#each options as o (o.value)}
    <button
      class="seg-btn"
      class:active={o.value === value}
      type="button"
      onclick={() => onchange(o.value)}
    >
      {#if o.icon}<Icon name={o.icon} size={14} />{/if}
      <span>{o.label}</span>
    </button>
  {/each}
</div>

<style>
  .seg {
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--n), 1fr);
    padding: 0.4rem;
    gap: 0;
    background: var(--bg-0);
    border: 1px solid var(--line);
    border-radius: var(--r-control);
  }
  .seg-ind {
    position: absolute;
    top: 0.4rem;
    left: 0.4rem;
    width: calc((100% - 0.8rem) / var(--n));
    bottom: 0.4rem;
    border-radius: calc(var(--r-control) - 0.2rem);
    background: var(--accent);
    box-shadow: 0 0 0 1px var(--accent), 0 4px 12px var(--accent-soft);
    transition: transform 160ms cubic-bezier(0.2, 0.8, 0.2, 1);
    pointer-events: none;
  }
  .seg-btn {
    position: relative;
    z-index: 1;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 0.7rem;
    height: var(--h-seg);
    padding: 0 1.2rem;
    border: 0;
    background: transparent;
    color: var(--text-dim);
    font-size: var(--fs-base);
    font-weight: 600;
    cursor: pointer;
    transition: color 140ms ease;
  }
  .seg-btn:hover { color: var(--text); }
  .seg-btn.active { color: var(--accent-ink); }
</style>
