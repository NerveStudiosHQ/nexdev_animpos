<script>
  // Full-width switch row.
  let { label, sub = '', checked = false, onchange = () => {} } = $props();
</script>

<button
  class="tg"
  class:on={checked}
  type="button"
  aria-pressed={checked}
  onclick={() => onchange(!checked)}
>
  <span class="txt">
    <span class="t">{label}</span>
    {#if sub}<span class="s">{sub}</span>{/if}
  </span>
  <span class="sw"><span class="knob"></span></span>
</button>

<style>
  .tg {
    display: flex;
    align-items: center;
    gap: 1.2rem;
    width: 100%;
    min-height: var(--h-row);
    padding: 0.7rem 1.1rem;
    border: 1px solid var(--line);
    border-radius: var(--r-row);
    background: var(--bg-3);
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background 130ms ease, border-color 130ms ease;
  }
  .tg:hover { background: var(--bg-4); border-color: var(--line-strong); }

  .txt { display: flex; flex-direction: column; gap: 0.3rem; flex: 1 1 auto; min-width: 0; }
  .t { font-size: var(--fs-base); font-weight: 600; line-height: 1.15; }
  .s { font-size: var(--fs-cap); font-weight: 500; line-height: 1.2; color: var(--text-mute); }

  .sw {
    position: relative;
    flex: 0 0 auto;
    width: 3.8rem;
    height: 2.2rem;
    border-radius: var(--r-pill);
    background: var(--bg-0);
    border: 1px solid var(--line-strong);
    transition: background 160ms ease, border-color 160ms ease;
  }
  .knob {
    position: absolute;
    top: 0.3rem;
    left: 0.3rem;
    width: 1.4rem;
    height: 1.4rem;
    border-radius: 50%;
    background: var(--text-mute);
    transition: transform 160ms cubic-bezier(0.2, 0.8, 0.2, 1), background 160ms ease;
  }
  .tg.on .sw { background: var(--accent); border-color: var(--accent); }
  .tg.on .knob { background: var(--accent-ink); transform: translateX(1.6rem); }
</style>
