# Player Hover Values

**Centered percent on health and resource bars, current and maximum values when you hover a unit frame. For World of Warcraft: Forever.**

> **New.** The logic is tested offline, but the addon has not been confirmed in the live game yet. Please open an issue
> if something looks wrong.

Game version: WoW Forever 1.60.x (Interface 16001).

## What it shows

| | Normal | Mouse over the frame |
|---|---|---|
| **Health** | `75%` | `1,500 / 2,000` |
| **Resource** (mana, rage, energy) | `45%` | `45 / 100` |

Covers the player, target, focus, pet and default party frames. Only the frame under your mouse switches, and hovering
works anywhere on it, including the portrait and both bars. Large numbers are shortened on every frame except your own.

## Install

1. Download the code as a ZIP and extract it.
2. Rename the folder to `PlayerHoverValues` and put it in `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart the game and check that **Player Hover Values** is enabled in the AddOns list.

There is nothing to configure. To turn it off, disable the addon.

## Compatibility

- Works on its own with the default Blizzard unit frames.
- Written to work alongside BetterBlizzFrames, which is optional.
- Does not work with addons that replace the unit frames entirely.
- Target of target, raid frames, raid-style party frames and nameplates are not changed.

## More

- [How it works](docs/how-it-works.md), including how to run the test
- [License](LICENSE)
