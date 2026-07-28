<script>
  import { ui } from '../../state.svelte.js';
  import { post, postLive } from '../../nui.js';
  import LayerHeader from '../LayerHeader.svelte';
  import Field from '../Field.svelte';
  import Toggle from '../Toggle.svelte';
  import { f1 } from '../../format.js';

  let { back = () => {} } = $props();

  function setFov(v) {
    ui.fov = v;
    postLive('fov', 'setFov', { value: v });
  }
  function setSens(v) {
    ui.sensitivity = v;
    postLive('sensitivity', 'setSensitivity', { value: v });
  }
  function setInvertY(v) {
    ui.invertY = v;
    post('setInvertY', { value: v });
  }

  // Rough 16:9 horizontal equivalent of the vertical FOV the game takes, so the
  // number means something to anyone used to thinking in hFOV.
  const hfov = $derived(
    Math.round((2 * Math.atan(Math.tan((ui.fov * Math.PI) / 360) * (16 / 9)) * 180) / Math.PI)
  );
</script>

<LayerHeader title="View & optics" badge="Both rigs" onback={back} />

<section class="group">
  <Field
    label="Field of view"
    display={`${Math.round(ui.fov)}°`}
    sub={`≈ ${hfov}° horizontal on 16:9 · lower is tighter and flatter`}
    value={ui.fov}
    min={ui.config.fov.min}
    max={ui.config.fov.max}
    step={1}
    dkey="fov"
    oninput={setFov}
  />
</section>

<section class="group">
  <Field
    label="Look sensitivity"
    display={f1(ui.sensitivity)}
    sub="Applies while the right mouse button is held."
    value={ui.sensitivity}
    min={ui.config.sensitivity.min}
    max={ui.config.sensitivity.max}
    step={0.5}
    dkey="sensitivity"
    oninput={setSens}
  />
  <Toggle
    label="Invert vertical look"
    sub="Push the mouse forward to look up."
    checked={ui.invertY}
    onchange={setInvertY}
  />
</section>
