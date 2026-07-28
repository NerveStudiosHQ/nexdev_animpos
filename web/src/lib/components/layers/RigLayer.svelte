<script>
  import { ui } from '../../state.svelte.js';
  import { post, postLive } from '../../nui.js';
  import LayerHeader from '../LayerHeader.svelte';
  import Field from '../Field.svelte';
  import Stat from '../Stat.svelte';
  import Meter from '../Meter.svelte';
  import Icon from '../Icon.svelte';
  import { f1, f2, signed1 } from '../../format.js';

  let { back = () => {} } = $props();

  // One layer, two rigs. Following ui.camMode instead of freezing the mode at
  // push time means toggling with V (or Recenter falling back to orbit) swaps
  // the contents in place — no stale page showing controls for the other rig.
  const isFree = $derived(ui.camMode === 'free');

  function setRadius(v) {
    ui.radius = v;
    postLive('radius', 'setRadius', { value: v });
  }
  function setFocusHeight(v) {
    ui.focusHeight = v;
    postLive('focusHeight', 'setFocusHeight', { value: v });
  }
  function setFlySpeed(v) {
    ui.flySpeed = v;
    postLive('flySpeed', 'setFlySpeed', { value: v });
  }
</script>

<LayerHeader
  title={isFree ? 'Free-fly rig' : 'Orbit rig'}
  badge={isFree ? 'Camera' : 'Character'}
  onback={back}
/>

{#if isFree}
  <section class="group">
    <Field
      label="Fly speed"
      display={`${f1(ui.flySpeed)} m/s`}
      sub={`Hold Shift to boost ×${f1(ui.config.boostMult)} · Ctrl to crawl ×${f2(ui.config.slowMult)}`}
      value={ui.flySpeed}
      min={ui.config.flySpeed.min}
      max={ui.config.flySpeed.max}
      step={0.5}
      dkey="flySpeed"
      oninput={setFlySpeed}
    />
  </section>

  <section class="group">
    <span class="eyebrow">Tether</span>
    <Meter
      label="From start"
      pct={ui.cam.camDistPct}
      display={`${f1(ui.cam.camDist)} / ${Math.round(ui.config.camDistMax)} m`}
      warn={ui.cam.camDistPct >= 0.98}
    />
    <p class="note">The fly-cam stops at the tether limit so you can always find your way back.</p>
  </section>
{:else}
  <section class="group">
    <Field
      label="Orbit distance"
      display={`${f2(ui.radius)} m`}
      value={ui.radius}
      min={ui.config.radius.min}
      max={ui.config.radius.max}
      step={0.05}
      dkey="radius"
      oninput={setRadius}
    />
    <Field
      label="Focus height"
      display={`${f2(ui.focusHeight)} m`}
      sub="Height of the orbit target above the character's feet."
      value={ui.focusHeight}
      min={ui.config.focusHeight.min}
      max={ui.config.focusHeight.max}
      step={0.05}
      dkey="focusHeight"
      oninput={setFocusHeight}
    />
  </section>
{/if}

<section class="group">
  <button class="act" type="button" onclick={() => post('recenter')}>
    <Icon name="recenter" size={15} />
    <span>{isFree ? 'Recenter (back to orbit)' : 'Recenter on character'}</span>
    <kbd>{ui.config.binds.recenter}</kbd>
  </button>
</section>

<section class="group">
  <span class="eyebrow">Telemetry</span>
  <div class="grid">
    <Stat k="Pitch" v={`${signed1(ui.cam.pitch)}°`} />
    <Stat k={isFree ? 'Heading' : 'Azimuth'} v={`${f1(ui.cam.yaw)}°`} />
    {#if isFree}
      <Stat k="Speed" v={`${f1(ui.cam.flySpeed)} m/s`} />
      <Stat k="Out" v={`${f1(ui.cam.camDist)} m`} />
    {:else}
      <Stat k="Live" v={`${f2(ui.cam.liveRadius)} m`} />
      <Stat k="Out" v={`${f1(ui.cam.camDist)} m`} />
    {/if}
  </div>
</section>

<style>
  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.8rem; }

  .note {
    margin: -0.2rem 0 0;
    font-size: var(--fs-cap);
    font-weight: 500;
    line-height: 1.45;
    color: var(--text-faint);
  }

  .act {
    display: inline-flex;
    align-items: center;
    gap: 0.9rem;
    width: 100%;
    height: var(--h-btn);
    padding: 0 1.2rem;
    border: 1px solid var(--line);
    border-radius: var(--r-row);
    background: var(--bg-3);
    color: var(--text);
    font-size: var(--fs-base);
    font-weight: 600;
    cursor: pointer;
    transition: background 130ms ease, border-color 130ms ease, transform 90ms ease;
  }
  .act:hover { background: var(--bg-4); border-color: var(--line-strong); }
  .act:active { transform: translateY(1px); }
  .act span { flex: 1 1 auto; text-align: left; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .act kbd {
    flex: 0 0 auto;
    font-size: var(--fs-micro);
    font-weight: 700;
    padding: 0.2rem 0.6rem;
    border-radius: 0.5rem;
    background: rgba(128, 128, 128, 0.22);
    line-height: 1.3;
  }
</style>
