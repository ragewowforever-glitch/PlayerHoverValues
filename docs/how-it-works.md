# How it works

Everything is in `PlayerHoverValues.lua`. There are no libraries, settings or saved variables.

## Updating the text

At login the addon hooks `UpdateTextStringWithValues` on the player's health and resource bars. Blizzard calls it
whenever the bar text changes. The addon then writes its own text into the existing center text and hides the left and
right texts, so it works with any value of the game's Status Text setting.

When `bar.isZero` is set, the addon leaves Blizzard's own text alone.

## Secret values

In combat, health and power can be "secret": an addon may format and display them, but comparing or calculating with
them is an error. So the addon never computes `value / max`. It uses:

- `UnitHealthPercent` and `UnitPowerPercent` with `CurveConstants.ScaleTo100` for percentages
- `BreakUpLargeNumbers` and `SetFormattedText` for exact numbers

Keep this in mind when changing the code: do not add checks such as `if value == maxValue`.

## Hover detection

The bars sit on top of the player frame and take its mouse events, so `OnEnter` and `OnLeave` would flicker. The addon
checks `PlayerFrame:IsMouseOver()` every 0.05 seconds instead, and rewrites the text only when the result changes.

## Limits

- Only the main health and resource bars are covered, not an additional mana bar such as a druid's.
- The hover area is the player frame's full rectangle, which can be slightly larger than its visible art.

## Test

From the repository root:

```
luajit tests/run.lua
```

It prints `ok`. The test uses a mocked player frame and does not simulate secret values, so check changes in the game too,
including in combat.
