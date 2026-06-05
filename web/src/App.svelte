<script>
  import { onMount } from 'svelte'
  import { fade } from 'svelte/transition'

  // Literal class strings so Tailwind keeps every position in the build.
  // Plain flexbox alignment on a full-screen container — no transforms/fractions.
  const POSITIONS = {
    'top-left': 'justify-start items-start',
    'top-center': 'justify-center items-start',
    'top-right': 'justify-end items-start',
    'center-left': 'justify-start items-center',
    'center': 'justify-center items-center',
    'center-right': 'justify-end items-center',
    'bottom-left': 'justify-start items-end',
    'bottom-center': 'justify-center items-end',
    'bottom-right': 'justify-end items-end',
  }
  const DEFAULT_POSITION = 'bottom-center'

  let visible = $state(false)
  let hints = $state([])
  let position = $state(DEFAULT_POSITION)

  let posClass = $derived(POSITIONS[position] ?? POSITIONS[DEFAULT_POSITION])

  onMount(() => {
    function onMessage(event) {
      const msg = event.data
      if (!msg || typeof msg !== 'object') return

      if (msg.action === 'show') {
        hints = Array.isArray(msg.hints) ? msg.hints : []
        position = typeof msg.position === 'string' ? msg.position : DEFAULT_POSITION
        visible = true
      } else if (msg.action === 'hide') {
        visible = false
      }
    }

    window.addEventListener('message', onMessage)
    return () => window.removeEventListener('message', onMessage)
  })
</script>

{#if visible}
  <div
    transition:fade={{ duration: 180 }}
    class="pointer-events-none fixed left-0 top-0 flex h-full w-full p-10 font-inter {posClass}"
  >
    <div
      class="flex flex-col space-y-2.5 rounded-2xl border border-white/10 bg-black/80 px-7 py-5 shadow-2xl"
    >
      <div class="mb-1 text-sm font-semibold text-white">
        Animation Positioning
      </div>

      {#each hints as hint}
        <div class="flex items-center space-x-3.5">
          <div class="flex shrink-0 items-center space-x-1.5">
            {#each hint.keys as key}
              <span
                class="inline-flex h-7 min-w-[28px] items-center justify-center rounded-md border border-white/25 bg-white/[0.06] px-2 text-[11px] font-semibold tracking-wide text-white"
              >
                {key}
              </span>
            {/each}
          </div>
          <span class="text-[13px] font-medium text-white/75">{hint.label}</span>
        </div>
      {/each}
    </div>
  </div>
{/if}
