---
id: dice
name: Dice
type: feel
tags: [gdd/feel]
aliases: [Dice roll, D6]
category: visual
params:
  tumble_time: 0.85
  settle_time: 0.45
  fly_time: 0.35
  die_size: 96
  spacing: 170
source:
  tumble_time: src/ui/dice_roll.gd#TUMBLE_TIME
  settle_time: 'src/ui/dice_roll.gd#/dice_land"\)\s+await get_tree\(\)\.create_timer\(([\d.]+)\)/'
  fly_time: 'src/ui/dice_roll.gd#/targets\[i\], ([\d.]+)\)/'
  die_size: src/ui/dice_roll.gd#Die.SIZE
  spacing: src/ui/dice_roll.gd#SPACING
code: [src/ui/dice_roll.gd]
status: prototype
updated: 2026-12-26
---

# Dice

The roll is the drama of each turn, so it fills the screen for a moment.

## Behavior
- Dice tumble in from below in the player's color. The faces flicker fast, then slower, and settle with a pop.
- In the contest both dice roll side by side, labeled P1 and P2.
- On a normal turn the die then flies into that player's AP row.
- The result is known before the animation starts; the flicker is only for show.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `tumble_time` | 0.85 | Time until a die settles (s) | [dice_roll.gd](../../../src/ui/dice_roll.gd) `TUMBLE_TIME` |
| `settle_time` | 0.45 | Rest after landing (s) | [dice_roll.gd](../../../src/ui/dice_roll.gd), literal in the code |
| `fly_time` | 0.35 | Flight into the AP row (s) | [dice_roll.gd](../../../src/ui/dice_roll.gd), literal in the code |
| `die_size` | 96 | Edge of a die (px) | [dice_roll.gd](../../../src/ui/dice_roll.gd) `Die.SIZE` |
| `spacing` | 170 | Distance between two dice (px) | [dice_roll.gd](../../../src/ui/dice_roll.gd) `SPACING` |
