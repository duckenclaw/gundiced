---
id: molotov
name: Molotov
type: weapon
tags: [gdd/weapon]
category: thrown
stats:
  ammo: 1
  shake: 6
source:
  ammo: src/entities/weapons.gd#DATA.MOLOTOV.ammo
  shake: 'src/entities/player.gd#/Hazard\.Type\.FIRE:\s+Fx\.shake\(self, ([\d.]+)\)/'
code: [src/entities/weapons.gd, src/entities/hazard.gd]
status: prototype
updated: 2026-12-26
---

# Molotov

Takes space away: the opponent has to go around, or wait.

## Effect
- [Thrown](../mechanics/aiming-and-firing.md#throwing) at a cell. Sets a `+` on [fire](../mechanics/explosions-and-fire.md#fire) at once.
- Kills anyone already standing there. No shield helps.
- Gone when the thrower's next turn starts.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | 1 | Shots; -1 means endless | [weapons.gd](../../../src/entities/weapons.gd) `DATA.MOLOTOV.ammo` |
| `shake` | 6 | Camera shake when it lands | [player.gd](../../../src/entities/player.gd), literal in the code |

## Where it appears

<!-- gdd:where molotov -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 2 | 10, 4 · 9, 6 |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
