---
id: shield
name: Shield
type: weapon
tags: [gdd/weapon]
category: gear
stats:
  size: 44
source:
  size: 'src/entities/player.gd#/var sk := ([\d.]+) //'
code: [src/entities/player.gd]
status: prototype
updated: 2026-12-26
---

# Shield

One mistake forgiven, if it faces the right way.

## Effect
- Absorbs one shot or explosion that comes straight at the side it faces, then breaks.
- Doesn't help from the side or from behind, against [fire](../mechanics/explosions-and-fire.md#fire), or on a grenade's own cell. See [Direction](../mechanics/damage-and-winning.md#direction).
- When taken, it faces the way the player walked. After that it only turns when the player turns it, not when they walk.
- Turning is free: press the shield key, choose a direction, press it again. Only during one's own turn.
- It is carried next to a weapon and doesn't stop its owner from shooting.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `size` | 44 | Height on screen (px) | [player.gd](../../../src/entities/player.gd), literal in the code |

## Where it appears

<!-- gdd:where shield -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 2 | 18, 4 · 1, 6 |
| [Saloon](../levels/saloon.md) | 2 | 17, 4 · 2, 6 |

<!-- /gdd -->
