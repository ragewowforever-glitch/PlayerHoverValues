# How it works

Everything is in `PlayerHoverValues.lua`. There are no libraries, settings or saved variables.

## Updating the text

At login the addon hooks `UpdateTextStringWithValues` on the health and resource bars of the player, target,
focus, pet and default party frames. Blizzard calls it
whenever the bar text changes. The addon then writes its own text into the existing center text and hides the left and
right texts, so it does not depend on which Status Text format is
selected, apart from the secret case below.

When `bar.isZero` is set, or a unit other than the player is dead, the addon leaves Blizzard's own health text alone.

Units without a resource get no resource text. If the maximum is secret and can't be checked, the addon follows
whether Blizzard chose to show a text on that bar. For units other than the player, that depends on the game's Status
Text setting.

## Secret values

In combat, health and power can be "secret": an addon may format and display them, but comparing or calculating with
them is an error. So the addon never computes `value / max`. It uses:

- `UnitHealthPercent` and `UnitPowerPercent` with `CurveConstants.ScaleTo100` for percentages
- `BreakUpLargeNumbers` (player) or `AbbreviateLargeNumbers` (other frames) with `SetFormattedText` for values

Keep this in mind when changing the code: do not add checks such as `if value == maxValue`
unless `issecretvalue` has ruled out a secret value first.

## Hover detection

The bars sit on top of the unit frames and take their mouse events, so `OnEnter` and `OnLeave` would flicker. The addon
checks `IsMouseOver()` on each frame every 0.05 seconds instead, and rewrites the text only when the result changes.

## Limits

- Only the main health and resource bars are covered, not an additional mana bar such as a druid's.
- The hover area is each frame's full rectangle, which can be slightly larger than its visible art.

## Test

From the repository root:

```
luajit tests/run.lua
```

It prints `ok`. The test uses a mocked unit frames and only imitates secret values, so check changes in the game too,
including in combat.
