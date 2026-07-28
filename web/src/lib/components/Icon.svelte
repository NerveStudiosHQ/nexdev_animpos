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
  {:else if name === 'chevron-right'}
    <path d="M9.5 5l7 7-7 7" />
  {:else if name === 'chevron-left'}
    <path d="M14.5 5l-7 7 7 7" />
  {:else if name === 'eye'}
    <path d="M2.2 12S5.8 5.4 12 5.4 21.8 12 21.8 12 18.2 18.6 12 18.6 2.2 12 2.2 12z" />
    <circle cx="12" cy="12" r="2.9" />
  {:else if name === 'steps'}
    <!-- Span-with-end-arrows. Deliberately unlike the free-fly star: at 15px a
         second many-armed cross is indistinguishable from it in the nav list. -->
    <path d="M3 12h18" />
    <path d="M6.6 8.4L3 12l3.6 3.6" />
    <path d="M17.4 8.4L21 12l-3.6 3.6" />
  {/if}
</svg>

<style>
  .icon { display: block; flex: 0 0 auto; }
</style>
