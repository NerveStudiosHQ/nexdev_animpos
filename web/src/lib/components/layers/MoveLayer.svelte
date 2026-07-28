<script>
  import { ui } from '../../state.svelte.js';
  import { postLive } from '../../nui.js';
  import LayerHeader from '../LayerHeader.svelte';
  import Field from '../Field.svelte';
  import { f1, f2 } from '../../format.js';

  let { back = () => {} } = $props();

  const isFree = $derived(ui.camMode === 'free');

  // The move-step slider walks the Config.Steps stops by index rather than
  // sweeping a continuous range, so every position is a round number.
  function setStep(i) {
    const steps = ui.config.steps;
    const idx = Math.min(steps.length - 1, Math.max(0, Math.round(i)));
    const v = steps[idx];
    if (v === undefined) return;
    ui.stepIndex = idx;
    ui.step.move = v;
    ui.step.vertical = v; // one control drives both; Lua mirrors it via `link`
    // The throttle key must match the slider's dkey so Slider.settle() can wait
    // on this exact post before releasing the dirty flag.
    postLive('step.move', 'setStep', { kind: 'move', value: v, link: true });
  }

  function setRotate(v) {
    ui.step.rotate = v;
    postLive('step.rotate', 'setStep', { kind: 'rotate', value: v });
  }

  function setSpeed(v) {
    ui.speed = v;
    postLive('speed', 'setSpeed', { value: v });
  }
</script>

<LayerHeader title="Movement" badge={isFree ? 'Arrows' : 'WASD'} onback={back} />

<section class="group">
  <Field
    label="Move step"
    display={`${f2(ui.step.move)} m`}
    sub={`Stop ${ui.stepIndex + 1} of ${ui.config.steps.length} · drives horizontal and vertical alike`}
    value={ui.stepIndex}
    min={0}
    max={ui.config.steps.length - 1}
    step={1}
    dkey="step.move"
    oninput={setStep}
  />
  <Field
    label="Rotate step"
    display={`${f1(ui.step.rotate)}°`}
    value={ui.step.rotate}
    min={ui.config.rotate.min}
    max={ui.config.rotate.max}
    step={1}
    dkey="step.rotate"
    oninput={setRotate}
  />
</section>

<section class="group">
  <Field
    label="Movement speed"
    display={`×${f2(ui.speed)}`}
    sub="Multiplier on how fast a held key slides the character."
    value={ui.speed}
    min={ui.config.speed.min}
    max={ui.config.speed.max}
    step={0.01}
    dkey="speed"
    oninput={setSpeed}
  />
</section>

<section class="group">
  <p class="note">
    {#if isFree}
      In <b>Free-Fly</b> the arrow keys slide your character while <b>WASD</b> flies the camera.
    {:else}
      In <b>Orbit</b> these settings drive your character with <b>WASD</b>, relative to where the
      camera is looking.
    {/if}
  </p>
</section>

<style>
  .note {
    margin: 0;
    font-size: var(--fs-cap);
    font-weight: 500;
    line-height: 1.5;
    color: var(--text-faint);
  }
  .note b { font-weight: 700; color: var(--text-mute); }
</style>
