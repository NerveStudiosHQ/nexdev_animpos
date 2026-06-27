<script>
  import { ui } from '../state.svelte.js';
  import { post } from '../nui.js';
  import Segmented from './Segmented.svelte';
  import Slider from './Slider.svelte';
  import Icon from './Icon.svelte';
  import { f1, f2, signed2 } from '../format.js';

  const camOptions = [
    { value: 'orbit', label: 'Orbit', icon: 'orbit' },
    { value: 'free', label: 'Free-Fly', icon: 'free' },
  ];

  const distColor = $derived(ui.atLimit ? 'var(--text)' : 'var(--accent)');

  // One "Step" slider drives both the horizontal and vertical move steps.
  function setStep(i) {
    i = Math.round(i);
    const v = ui.config.steps[i] ?? ui.step.move;
    ui.stepIndex = i;
    ui.step.move = v;
    ui.step.vertical = v;
    post('setStep', { kind: 'move', value: v });
    post('setStep', { kind: 'vertical', value: v });
  }
  function setFov(v) { ui.fov = v; post('setFov', { value: v }); }
  function setSens(v) { ui.sensitivity = v; post('setSensitivity', { value: v }); }

  const readouts = $derived([
    { k: 'X', v: signed2(ui.coords.x) },
    { k: 'Y', v: signed2(ui.coords.y) },
    { k: 'Z', v: signed2(ui.coords.z) },
    { k: 'H', v: `${f1(ui.heading)}°` },
  ]);
</script>

<div class="card panel anim-card" class:looking={ui.capturing}>
  <section class="sec">
    <span class="eyebrow">Camera mode</span>
    <Segmented options={camOptions} value={ui.camMode} onchange={(m) => post('setCamMode', { mode: m })} />
  </section>

  <section class="sec">
    <span class="eyebrow">Position <em>· from start</em></span>
    <div class="readouts tnum">
      {#each readouts as r (r.k)}
        <div class="ro"><span class="k">{r.k}</span><span class="v">{r.v}</span></div>
      {/each}
    </div>
    <div class="dist">
      <span class="dcap">Distance</span>
      <div class="bar"><div class="fill" style="width:{ui.distancePct * 100}%; background:{distColor}"></div></div>
      <span class="dval tnum">{f2(ui.distance)} / {f1(ui.config.maxDistance)}m</span>
    </div>
  </section>

  <section class="sec">
    <span class="eyebrow">Adjust</span>
    <div class="srow">
      <div class="scap"><span class="slbl">Move step</span><span class="sval tnum">{f2(ui.step.move)} m</span></div>
      <Slider value={ui.stepIndex} min={0} max={ui.config.steps.length - 1} step={1} dkey="step.move" oninput={setStep} />
    </div>
    <div class="srow">
      <div class="scap"><span class="slbl">Field of view</span><span class="sval tnum">{Math.round(ui.fov)}°</span></div>
      <Slider value={ui.fov} min={ui.config.fov.min} max={ui.config.fov.max} step={1} dkey="fov" oninput={setFov} />
    </div>
    <div class="srow">
      <div class="scap"><span class="slbl">Look sensitivity</span><span class="sval tnum">{f1(ui.sensitivity)}</span></div>
      <Slider value={ui.sensitivity} min={ui.config.sensitivity.min} max={ui.config.sensitivity.max} step={0.5} dkey="sensitivity" oninput={setSens} />
    </div>
  </section>

  <div class="actions">
    <button class="btn cancel" onclick={() => post('cancel')}>
      <Icon name="close" size={16} /><span>Cancel</span><kbd>X</kbd>
    </button>
    <button class="btn confirm" onclick={() => post('confirm')}>
      <Icon name="check" size={16} /><span>Confirm</span><kbd>G</kbd>
    </button>
  </div>
</div>

<style>
  .card {
    pointer-events: auto;
    width: 344px;
    box-sizing: border-box;
    display: flex;
    flex-direction: column;
    gap: 16px;
    padding: 20px;
    border-radius: 14px;
  }

  .sec { display: flex; flex-direction: column; gap: 11px; }
  .sec + .sec,
  .actions { border-top: 1px solid var(--line); padding-top: 16px; }
  .eyebrow {
    font-size: 13px;
    font-weight: 700;
    letter-spacing: 0.01em;
    color: var(--accent);
  }
  .eyebrow em { font-style: normal; font-weight: 500; letter-spacing: 0.01em; color: var(--text-mute); }

  /* readouts */
  .readouts { display: grid; grid-template-columns: 1fr 1fr; gap: 9px; }
  .ro {
    display: flex;
    align-items: center;
    height: 38px;
    padding: 0 13px;
    border-radius: 9px;
    background: var(--bg-0);
    border: 1px solid var(--line);
  }
  .ro .k { font-size: 12px; font-weight: 800; line-height: 1; color: var(--text-dim); }
  .ro .v { margin-left: auto; font-size: 15px; font-weight: 600; color: var(--text); line-height: 1; }

  /* distance */
  .dist { display: flex; align-items: center; gap: 11px; }
  .dcap { font-size: 12px; font-weight: 600; letter-spacing: 0.01em; color: var(--accent); white-space: nowrap; }
  .bar { flex: 1 1 auto; height: 7px; border-radius: 999px; background: var(--bg-0); border: 1px solid var(--line); overflow: hidden; }
  .fill { height: 100%; transition: width 80ms linear, background 200ms ease; }
  .dval { font-size: 12px; color: var(--text-dim); white-space: nowrap; }

  /* sliders */
  .srow { display: flex; flex-direction: column; gap: 8px; }
  .scap { display: flex; align-items: baseline; justify-content: space-between; }
  .slbl { font-size: 13px; font-weight: 600; color: var(--text); line-height: 1; }
  .sval { font-size: 13px; font-weight: 600; color: var(--text); line-height: 1; white-space: nowrap; }

  /* actions */
  .actions { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
  .btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    height: 44px;
    border-radius: 10px;
    border: 1px solid var(--line);
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
    transition: box-shadow 120ms ease, transform 90ms ease;
  }
  .btn:active { transform: translateY(1px); }
  .btn kbd {
    font-family: inherit;
    font-size: 11px;
    font-weight: 700;
    padding: 2px 6px;
    border-radius: 5px;
    background: rgba(128, 128, 128, 0.22);
    color: currentColor;
    line-height: 1.3;
  }
  .btn.confirm { background: var(--accent); border-color: var(--accent); color: var(--accent-ink); }
  .btn.confirm:hover { box-shadow: inset 0 0 0 999px rgba(0, 0, 0, 0.12); }
  .btn.cancel { background: transparent; border-color: var(--line-strong); color: var(--text); }
  .btn.cancel:hover { background: rgba(255, 255, 255, 0.07); border-color: var(--text-dim); }
</style>
