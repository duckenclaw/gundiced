---
id: shotgun
name: Shotgun
type: weapon
tags: [gdd/weapon]
aliases: [Scattergun]
category: shot
stats:
  ammo: 2
  range: 2
  shake: 9
source:
  ammo: src/entities/weapons.gd#DATA.SHOTGUN.ammo
  range: src/entities/weapons.gd#DATA.SHOTGUN.range
  shake: 'src/entities/player.gd#/Kind\.SHOTGUN:\s+var stops.*?Fx\.shake\(self, ([\d.]+)\)/'
code: [src/entities/weapons.gd, src/entities/player.gd]
status: prototype
updated: 2026-12-26
---

# Shotgun

Hard to miss with, up close.

## Effect
- Shoots three lines side by side: straight ahead, and one on either side of the shooter.
- Each line stops at the first thing it meets, so a crate protects whoever is behind it.
- The two side lines start next to the shooter, even if there is a wall there. That reaches around a corner.
- A [shield](shield.md) facing the shooter blocks it, on the side lines too.

The picture is a stand-in ([art pipeline](../tech/art-pipeline.md#stand-ins)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | 2 | Shots | [weapons.gd](../../../src/entities/weapons.gd) `DATA.SHOTGUN.ammo` |
| `range` | 2 | Cells it reaches | [weapons.gd](../../../src/entities/weapons.gd) `DATA.SHOTGUN.range` |
| `shake` | 9 | Camera shake | [player.gd](../../../src/entities/player.gd), literal in the code |

## Where it appears

<!-- gdd:where shotgun -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
