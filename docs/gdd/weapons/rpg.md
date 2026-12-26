---
id: rpg
name: RPG
type: weapon
tags: [gdd/weapon]
aliases: [Rocket launcher]
category: shot
stats:
  ammo: 1
  rocket_speed: 1400
source:
  ammo: src/entities/weapons.gd#DATA.RPG.ammo
  rocket_speed: 'src/entities/player.gd#/Fx\.ROCKET.*?, [\d.]+, ([\d.]+)\)/'
code: [src/entities/weapons.gd, src/entities/player.gd, src/board/board.gd]
status: prototype
updated: 2026-12-26
---

# RPG

Hits around corners by exploding next to the target.

## Effect
- Flies like a revolver shot, then [explodes](../mechanics/explosions-and-fire.md#explosions) in a `+`.
- It explodes **on** the cell of a player, crate or decor it hits, and **in front of** a wall or door.
- Fired at a wall or door right next to the shooter, it explodes on the shooter's own cell.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | 1 | Shots; -1 means endless | [weapons.gd](../../../src/entities/weapons.gd) `DATA.RPG.ammo` |
| `rocket_speed` | 1400 | Speed of the rocket; looks only (px/s) | [player.gd](../../../src/entities/player.gd), literal in the code |

## Where it appears

<!-- gdd:where rpg -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 2 | 4, 5 · 15, 5 |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
