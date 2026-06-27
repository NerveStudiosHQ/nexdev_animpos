<script>
  import Icon from './Icon.svelte';
  let { options = [], value, onchange = () => {} } = $props();
  let activeIndex = $derived(Math.max(0, options.findIndex((o) => o.value === value)));
</script>

<div class="seg" style="--n:{options.length}">
  <div class="seg-ind" style="transform: translateX({activeIndex * 100}%)"></div>
  {#each options as o (o.value)}
    <button class="seg-btn" class:active={o.value === value} onclick={() => onchange(o.value)}>
      {#if o.icon}<Icon name={o.icon} size={15} />{/if}
      <span>{o.label}</span>
    </button>
  {/each}
</div>

<style>
  .seg {
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--n), 1fr);
    padding: 4px;
    gap: 0;
    background: var(--bg-0);
    border: 1px solid var(--line);
    border-radius: var(--r-control);
  }
  .seg-ind {
    position: absolute;
    top: 4px;
    left: 4px;
    width: calc((100% - 8px) / var(--n));
    bottom: 4px;
    border-radius: 7px;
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
    gap: 8px;
    height: 34px;
    padding: 0 16px;
    border: 0;
    background: transparent;
    color: var(--text-dim);
    font-size: 13px;
    font-weight: 600;
    letter-spacing: 0.01em;
    cursor: pointer;
    transition: color 140ms ease;
  }
  .seg-btn:hover { color: var(--text); }
  .seg-btn.active { color: var(--accent-ink); }
</style>
