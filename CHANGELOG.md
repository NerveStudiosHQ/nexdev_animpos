# Changelog

All notable changes to **nexdev_animpos** are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/) and this project
adheres to [Semantic Versioning](https://semver.org/).

> How releases work: bump `version` in `fxmanifest.lua`, add a matching
> `## vX.Y.Z` section at the top of this file, then push to `main`. The release
> workflow tags the version, pulls these notes straight from this file, and posts
> them to Discord.
>
> Use `### Added`, `### Changed`, `### Fixed`, `### Removed` and `### Notes`
> subheadings — those map to the sections of the Discord announcement. Anything
> written outside them still gets posted, it just lands under Notes.

## v1.1.0 — 2026-07-28

### Added
- Cinematic mode. Letterboxes the view and hides the whole interface so you can
  line up a shot with nothing in the way. The camera and every control keep
  working, and the bottom bar tells you which key brings the editor back. Toggle
  it from the menu or with the key. The game HUD and minimap go too.
- The camera panel is split into sub-menus, so there is a lot more to tune
  without it becoming a wall of sliders. Every row shows its current values, so
  you can read them without opening anything.
- Orbit rig: orbit distance, focus height, a recenter button, and live pitch,
  angle and distance read-outs.
- Free-fly rig: fly speed, the boost and crawl multipliers, and a meter showing
  how far the camera has drifted from where you started.
- View and optics: field of view, look sensitivity, and invert vertical look.
- Movement: move step, rotate step and a movement speed multiplier.
- Escape closes the editor.

### Changed
- Redesigned the panel. New typeface, layered surfaces and consistent sizing
  throughout.
- `Config.UI.scale` now scales the whole panel. It previously had no effect.
- Zooming or changing fly speed with the mouse wheel now moves the matching
  slider in the panel.

### Fixed
- Escape opened the pause menu over the editor instead of closing it.
- Recenter, invert vertical look, movement speed and rotate step could not be
  reached from anywhere in the interface.
- Sliders could snap back to their previous value if the cursor drifted off them
  mid-drag, or in the moment after letting go.
- Arrow keys were swallowed by a slider once it had been clicked, instead of
  turning the character.
- Values could flicker while a nearby setting was being dragged.

### Notes
- New `Config.Cinematic` block for the bar height and whether the game HUD is
  hidden, plus a rebindable cinematic key in `Config.Keybinds`.
- New limits in `Config.Camera` for focus height and look sensitivity.

## v1.0.0 — 2026-07-26

### Notes
- Baseline entry. Changes from this version onward are tracked here.
