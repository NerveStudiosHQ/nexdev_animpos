<script>
  import { ui } from '../state.svelte.js';
</script>

<div class="toasts">
  {#each ui.toasts as t (t.id)}
    <div class="toast anim-toast {t.kind}">{t.text}</div>
  {/each}
</div>

<style>
  .toasts {
    position: fixed;
    top: 7rem;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    flex-direction: column;
    gap: 0.8rem;
    align-items: center;
    pointer-events: none;
    z-index: 50;
  }
  .toast {
    padding: 0.8rem 1.6rem;
    border-radius: var(--r-row);
    background: var(--bg-1);
    border: 1px solid var(--line-strong);
    box-shadow: var(--shadow-panel);
    color: var(--text);
    font-size: var(--fs-sm);
    font-weight: 600;
    border-left: 3px solid var(--accent);
  }
  .toast.warn,
  .toast.success,
  .toast.info { border-left-color: var(--accent); }
</style>
