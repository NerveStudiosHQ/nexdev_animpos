# nexdev_animpos — Animation Positioning

A standalone resource that lets a player freely position their character anywhere — without any collision snapping. Perfect for clean screenshots, posing, and lining up animations.

It ships with a clean, **single control panel** and a scripted **orbit + free-fly camera**, kept in live two-way sync with the game. The panel is built for FiveM's CEF (no `backdrop-filter`/blur, self-hosted fonts) and stays out of your way in a corner: keyboard moves the character, the mouse drives the panel, and holding right-mouse grabs the view.

Optimized, fully configurable, and standalone (only `ox_lib`).

## Requirements

- [ox_lib](https://github.com/overextended/ox_lib)

## Installation

1. Install [ox_lib](https://github.com/overextended/ox_lib) if you don't have it already.
2. Drop `nexdev_animpos` into your `resources` folder.
3. Add it to your `server.cfg`, making sure `ox_lib` starts **before** it:

   ```cfg
   ensure ox_lib
   ensure nexdev_animpos
   ```

## Usage

Run the command in-game to enter positioning mode:

```
/animpos
```

The on-screen UI has two parts: a background-less **controls list in the top-left** (just text), and a **control card** (bottom-right by default) split into labelled sections — Camera mode (with a line explaining the active mode), Position (live X/Y/Z/heading + distance from start), and Adjust (sliders for step size / FOV / look-sensitivity, each with a short description) — plus Confirm/Cancel. The card is mouse-interactive **and** keyboard-driven, kept in sync with the game in real time. Move the card with `Config.UIPosition`; the controls list is always top-left.

### Camera

- **Orbit** — the camera circles your character; `WASD` move the **character** relative to the view.
- **Free-Fly** — the camera flies through the world with `WASD`; the character stays put.
- Toggle the two with `V`. Hold **right-mouse** to grab the view and look with the mouse; the **wheel** zooms (orbit) or changes fly-speed (free-fly). Press `F` to recenter on the character.

### Default controls

| Action                         | Default                |
| ------------------------------ | ---------------------- |
| Move (character or camera)     | `W` `A` `S` `D`        |
| Up / down                      | `Q` / `Z`              |
| Rotate character left / right  | `←` / `→`              |
| Look around                    | Hold **Right-Mouse**   |
| Zoom / fly-speed               | Mouse **wheel**        |
| Free-fly fast / slow           | `Left-Shift` / `Left-Ctrl` |
| Toggle Orbit / Free-Fly        | `V`                    |
| Recenter camera                | `F`                    |
| Confirm position               | `G`                    |
| Cancel position                | `X`                    |

`V` and `F` are rebindable in **Settings → Key Bindings** (FiveM category).

## Configuration

Everything is configurable in `config.lua`:

- `Config.Controls` — the control ID for each in-mode action (movement, look, rotate, boost/slow, confirm/cancel).
- `Config.Keybinds` — the rebindable hotkeys (`cameraToggle`, `recenter`).
- `Config.Offsets` — default per-step distances (`x`, `y`, `z`, must be one of `Config.Steps`) and rotate step (`h`).
- `Config.MovementSpeed` — glide speed for held movement; higher is faster.
- `Config.Steps` / `Config.StepIndex` — the move-step slider stops and the default (0-based) stop.
- `Config.StepRanges` — min/max for the move / vertical / rotate / speed sliders.
- `Config.MaxDistance` — how far the character may stray from the start point (metres).
- `Config.Camera` — camera defaults: `defaultMode`, `smoothing`, `focusHeight`, `sensitivity`, `invertY`, FOV range, and the `orbit` / `free` tuning tables.
- `Config.Accent` / `Config.UI` — the UI accent colour, root scale, and the confirm/cancel/warn colours.
- `Config.Command` / `Config.CommandSuggestion` — the command name and chat suggestion text.

> Editing the web UI? Source lives in `web/`. Run `npm install` then `npm run build` to regenerate `web/dist`.

## Language

Text is translatable. The active language follows the `ox:locale` convar (default `en`):

```cfg
setr ox:locale "en"
```

## Exports

```lua
-- Returns true while the player is in positioning mode.
local active = exports.nexdev_animpos:CheckSit()

-- Temporarily enable/disable the controls (e.g. while another menu is open).
exports.nexdev_animpos:DisableCommands(true)  -- disable
exports.nexdev_animpos:DisableCommands(false) -- re-enable
```

## Credits

NEX.dev | Donk
