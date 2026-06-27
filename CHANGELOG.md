# Changelog

All notable changes to **nex_animpos** are documented here. This project is still
in active development — entries live under *Unreleased* until a version is cut.

The format follows [Keep a Changelog](https://keepachangelog.com/); the
`Added` / `Changed` / `Fixed` headings double as the Discord release log sections.

## [Unreleased]

### Added
- Scripted positioning camera with two modes — **Orbit** (camera circles your character) and **Free-Fly** (fly the camera through the world), switchable with `V`.
- Hold **right-mouse** to look around, **mouse wheel** to zoom (orbit) or change fly-speed (free-fly), and `F` to recenter the camera on your character.
- **Free-fly arrow movement** — in free-fly the arrow keys move your character while WASD flies the camera.
- Full-screen, mouse-interactive **NUI editor** (Svelte) kept in live two-way sync with the game.
- **Top-left info panel** — title, a description paragraph, and a separate controls/keybind list (plain text, no background, with a black text-shadow for legibility).
- **Bottom-right control menu** — camera-mode toggle, live X/Y/Z/heading and distance read-outs, and sliders for move step, field of view and look sensitivity, plus Confirm/Cancel.
- **Screen effect** while positioning — cinematic vignette (deepens while looking), corner brackets and a one-shot scan sweep on open.
- **Black & white theme** driven by a single configurable accent (`Config.Accent`); section labels follow the accent, text on the accent auto-contrasts.
- **Rebindable hotkeys** via ox_lib for the camera toggle (`V`) and recenter (`F`).
- New config: `Config.Camera`, `Config.Keybinds`, `Config.Steps`, `Config.StepRanges`, `Config.MaxDistance`, `Config.Accent`, `Config.UI`, and a 9-position `Config.UIPosition` for the control menu.

### Changed
- UI font is now **Public Sans**, loaded via a CSS `@import` (no bundled font files).
- Character movement is **camera-relative**, with live-tunable step size and glide speed.
- Section labels use normal capitalization and the accent colour (no more all-caps).
- The control menu placement is configurable (`Config.UIPosition`, default bottom-right); the instructions are always top-left.
- All UI styling is CEF-safe — no `backdrop-filter`, `filter`/blur or `color-mix()`.

### Fixed
- Free-fly camera movement now respects the "typing" guard (won't drift while editing a value).
- Recentering from free-fly re-syncs the camera mode so movement can no longer dead-lock.
- The typing guard is cleared on session re-entry, preventing a stuck keyboard after a pause/resume.
- Death while a pose is confirmed now tears down safely (no frozen/attached ped on respawn).
- The move-step index is aligned 0-based between Lua and the UI so the slider can't desync.
- Press-and-hold nudge timers are cleared on unmount (no leaked intervals).

### Notes
- Still in development — no version bump yet.
