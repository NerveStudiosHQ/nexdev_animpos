<script>
  import { ui } from '../../state.svelte.js';
  import { post } from '../../nui.js';
  import Segmented from '../Segmented.svelte';
  import NavRow from '../NavRow.svelte';
  import Stat from '../Stat.svelte';
  import Meter from '../Meter.svelte';
  import Toggle from '../Toggle.svelte';
  import { f1, f2, signed2 } from '../../format.js';

  let { go = () => {} } = $props();

  const camOptions = [
    { value: 'orbit', label: 'Orbit', icon: 'orbit' },
    { value: 'free', label: 'Free-Fly', icon: 'free' },
  ];

  const isFree = $derived(ui.camMode === 'free');

  // Each nav row carries a live summary so drilling down is never required
  // just to read the current value.
  const rigSummary = $derived(
    isFree
      ? `${f1(ui.flySpeed)} m/s · ${f1(ui.cam.camDist)} m out`
      : `${f2(ui.radius)} m · focus ${f2(ui.focusHeight)} m`
  );
  const viewSummary = $derived(
    `${Math.round(ui.fov)}° FOV · sens ${f1(ui.sensitivity)}${ui.invertY ? ' · inverted' : ''}`
  );
  const moveSummary = $derived(
    `${f2(ui.step.move)} m · ${f1(ui.step.rotate)}° · ×${f2(ui.speed)}`
  );

  const readouts = $derived([
    { k: 'X', v: signed2(ui.coords.x) },
    { k: 'Y', v: signed2(ui.coords.y) },
    { k: 'Z', v: signed2(ui.coords.z) },
    { k: 'H', v: `${f1(ui.heading)}°` },
  ]);
</script>

<section class="group">
  <span class="eyebrow">Camera mode</span>
  <Segmented
    options={camOptions}
    value={ui.camMode}
    onchange={(m) => post('setCamMode', { mode: m })}
  />
  <!-- Kept to two clauses so it holds one line inside the group's gutter; the
       full key list already lives in the top-left controls panel. -->
  <p class="hint">
    {#if isFree}
      <b>WASD</b> flies the camera · <b>Arrows</b> move your character
    {:else}
      <b>WASD</b> moves your character · <b>Wheel</b> zooms
    {/if}
  </p>
</section>

<section class="group">
  <span class="eyebrow">Camera detail</span>
  <div class="rows">
    <NavRow
      icon={isFree ? 'free' : 'orbit'}
      title={isFree ? 'Free-fly rig' : 'Orbit rig'}
      summary={rigSummary}
      onclick={() => go('rig')}
    />
    <NavRow icon="eye" title="View & optics" summary={viewSummary} onclick={() => go('view')} />
    <NavRow icon="steps" title="Movement" summary={moveSummary} onclick={() => go('move')} />
  </div>
</section>

<section class="group">
  <Toggle
    label="Cinematic mode"
    sub={`Hides the editor · ${ui.config.binds.cinematic} brings it back`}
    checked={ui.cinematic}
    onchange={(v) => post('setCinematic', { value: v })}
  />
</section>

<section class="group">
  <span class="eyebrow">Position <em>· from start</em></span>
  <div class="readouts">
    {#each readouts as r (r.k)}
      <Stat k={r.k} v={r.v} />
    {/each}
  </div>
  <Meter
    label="Distance"
    pct={ui.distancePct}
    display={`${f2(ui.distance)} / ${f1(ui.config.maxDistance)} m`}
    warn={ui.atLimit}
  />
</section>

<style>
  .hint {
    margin: -0.2rem 0 0;
    font-size: var(--fs-cap);
    font-weight: 500;
    line-height: 1.45;
    color: var(--text-faint);
  }
  .hint b { font-weight: 700; color: var(--text-mute); }

  .rows { display: flex; flex-direction: column; gap: 0.8rem; }
  .readouts { display: grid; grid-template-columns: 1fr 1fr; gap: 0.8rem; }
</style>
