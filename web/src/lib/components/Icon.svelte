<script>
  // Tiny inline-SVG icon set (no external icon dependency).
  let { name, size = 16, stroke = 2 } = $props();
</script>

<svg
  class="icon"
  width={size}
  height={size}
  viewBox="0 0 24 24"
  fill="none"
  stroke="currentColor"
  stroke-width={stroke}
  stroke-linecap="round"
  stroke-linejoin="round"
  aria-hidden="true"
>
  {#if name === 'orbit'}
    <circle cx="12" cy="12" r="3.1" fill="currentColor" stroke="none" />
    <ellipse cx="12" cy="12" rx="9" ry="4.1" transform="rotate(-24 12 12)" />
  {:else if name === 'free'}
    <path d="M12 3v18M3 12h18M12 3l-2.3 2.6M12 3l2.3 2.6M12 21l-2.3-2.6M12 21l2.3-2.6M3 12l2.6-2.3M3 12l2.6 2.3M21 12l-2.6-2.3M21 12l-2.6 2.3" />
  {:else if name === 'recenter'}
    <circle cx="12" cy="12" r="3.4" />
    <path d="M12 2v3.2M12 18.8V22M2 12h3.2M18.8 12H22" />
  {:else if name === 'check'}
    <path d="M4.5 12.5l4.5 4.5L19.5 6.5" />
  {:else if name === 'close'}
    <path d="M6 6l12 12M18 6L6 18" />
  {:else if name === 'lock'}
    <rect x="5" y="11" width="14" height="9" rx="2" />
    <path d="M8 11V8a4 4 0 0 1 8 0v3" />
  {:else if name === 'fine'}
    <path d="M12 3v18" />
    <path d="M5 8h14M7 12h10M5 16h14" />
  {:else if name === 'distance'}
    <path d="M3 12h18M3 9v6M21 9v6" />
  {/if}
</svg>

<style>
  .icon { display: block; flex: 0 0 auto; }
</style>
