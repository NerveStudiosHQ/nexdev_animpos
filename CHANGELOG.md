# Changelog

All notable changes to **nex_animpos** are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/); the
`Added` / `Changed` / `Fixed` headings double as the Discord release log sections.

## [1.0.0] - 2026-06-27

Initial release.

### Added
- Standalone **animation positioning** — free-place your character anywhere with no collision snapping (ideal for screenshots, posing and lining up animations).
- Scripted positioning **camera** with two modes — **Orbit** (camera circles your character) and **Free-Fly** (fly the camera through the world), switchable with `V`; hold **right-mouse** to look, **mouse wheel** to zoom / change fly-speed, and `F` to recenter.
- **Camera-relative** character movement with live-tunable step size and glide speed; in free-fly the **arrow keys** move your character while WASD flies the camera.
- Full-screen, mouse-interactive **NUI** kept in live two-way sync with the game.
- **Top-left info panel** — title, a description paragraph and a separate controls/keybind list (plain text with a black text-shadow for legibility).
- **Bottom-right control menu** — camera-mode toggle, live X/Y/Z/heading and distance read-outs, and sliders for move step, field of view and look sensitivity, plus Confirm/Cancel.
- Cinematic **screen effect** while positioning — vignette (deepens while looking), corner brackets and a one-shot scan sweep on open.
- **Black & white theme** driven by a single configurable accent (`Config.Accent`); section labels follow the accent and text on the accent auto-contrasts. **Public Sans** font via CSS import. All styling is CEF-safe (no `backdrop-filter`, `filter`/blur or `color-mix()`).
- **Rebindable hotkeys** via ox_lib for the camera toggle (`V`) and recenter (`F`).
- Server-side **version-check** notifier against the `nexdevelopmentx/versions` manifest.
- Fully configurable in `shared/config.lua` — controls, camera, step sizes/ranges, max distance, movement speed, accent, UI scale, and a 9-position anchor for the control menu (`Config.UIPosition`).

### Notes
- Requires [ox_lib](https://github.com/overextended/ox_lib).
