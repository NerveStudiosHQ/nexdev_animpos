# nex_animpos — Animation Positioning

A lightweight, standalone resource that lets a player freely position their character anywhere — without any collision snapping. Perfect for clean screenshots, posing, and lining up animations.

Clean custom black & white interface, optimized, and fully configurable.

## Requirements

- [ox_lib](https://github.com/overextended/ox_lib)

## Installation

1. Install [ox_lib](https://github.com/overextended/ox_lib) if you don't have it already.
2. Drop `nex_animpos` into your `resources` folder.
3. Add it to your `server.cfg`, making sure `ox_lib` starts **before** it:

   ```cfg
   ensure ox_lib
   ensure nex_animpos
   ```

## Usage

Run the command in-game to enter positioning mode:

```
/animpos
```

An on-screen panel shows the active controls while positioning.

### Default controls

| Action               | Default                  |
| -------------------- | ------------------------ |
| Forward / Backward   | `W` / `S`                |
| Move left / right    | `A` / `D`                |
| Move up / down       | `Q` / `Z`                |
| Rotate left / right  | Scroll wheel down / up   |
| Confirm position     | `G`                      |
| Cancel position      | `X`                      |

## Configuration

Everything is configurable in `config.lua`:

- `Config.Controls` — the key for each action.
- `Config.Offsets` — how far the character moves per step (`x`, `y`, `z`) and how much it rotates (`h`).
- `Config.MovementSpeed` — movement speed; higher is faster.
- `Config.Command` — the command name (default `animpos`).
- `Config.CommandSuggestion` — the chat suggestion text.
- `Config.UIPosition` — where the control panel appears on screen. One of: `top-left`, `top-center`, `top-right`, `center-left`, `center`, `center-right`, `bottom-left`, `bottom-center`, `bottom-right`.

## Language

Text is translatable. The active language follows the `ox:locale` convar (default `en`):

```cfg
setr ox:locale "en"
```

## Exports

```lua
-- Returns true while the player is in positioning mode.
local active = exports.nex_animpos:CheckSit()

-- Temporarily enable/disable the controls (e.g. while another menu is open).
exports.nex_animpos:DisableCommands(true)  -- disable
exports.nex_animpos:DisableCommands(false) -- re-enable
```

## Credits

NEX Development | Donk
