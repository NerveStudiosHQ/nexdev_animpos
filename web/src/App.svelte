<script>
  import { onMount } from 'svelte';
  import { ui } from './lib/state.svelte.js';
  import { initNui, inGame, mockOpen } from './lib/nui.js';
  import ScreenFx from './lib/components/ScreenFx.svelte';
  import Instructions from './lib/components/Instructions.svelte';
  import Panel from './lib/components/Panel.svelte';
  import Toasts from './lib/components/Toasts.svelte';
  import Cinematic from './lib/components/Cinematic.svelte';

  // The instructions list is fixed top-left; the control card is anchored by
  // Config.UIPosition (default top-right) so it can still be moved.
  const MAP = {
    'top-left': { jc: 'flex-start', ai: 'flex-start' },
    'top-center': { jc: 'center', ai: 'flex-start' },
    'top-right': { jc: 'flex-end', ai: 'flex-start' },
    'center-left': { jc: 'flex-start', ai: 'center' },
    'center': { jc: 'center', ai: 'center' },
    'center-right': { jc: 'flex-end', ai: 'center' },
    'bottom-left': { jc: 'flex-start', ai: 'flex-end' },
    'bottom-center': { jc: 'center', ai: 'flex-end' },
    'bottom-right': { jc: 'flex-end', ai: 'flex-end' },
  };
  const pos = $derived(MAP[ui.position] ?? MAP['bottom-right']);

  onMount(() => {
    const cleanup = initNui();
    if (!inGame && import.meta.env.DEV) mockOpen();
    return cleanup;
  });
</script>

{#if ui.open}
  <ScreenFx />

  <!-- Cinematic mode unmounts the whole interface rather than hiding it, so
       nothing can bleed through a bar or catch a click. The camera, the anchor
       and every keybind carry on untouched on the Lua side. -->
  {#if ui.cinematic}
    <Cinematic />
  {:else}
    <Instructions />
    <div class="screen" style="justify-content:{pos.jc}; align-items:{pos.ai}">
      <Panel />
    </div>
    <Toasts />
  {/if}
{/if}

<style>
  .screen {
    position: fixed;
    inset: 0;
    display: flex;
    padding: 2.4rem 2.8rem;
    pointer-events: none;
  }
</style>
