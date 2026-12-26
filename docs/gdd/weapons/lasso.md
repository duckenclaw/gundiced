---
id: lasso
name: Lasso
type: weapon
tags: [gdd/weapon]
aliases: [Rope]
category: gear
stats:
  ammo: 2
  range: 5
source:
  ammo: src/entities/weapons.gd#DATA.LASSO.ammo
  range: src/entities/weapons.gd#DATA.LASSO.range
code: [src/entities/weapons.gd, src/entities/player.gd]
status: prototype
updated: 2026-12-26
---

# Lasso

Doesn't hurt anyone. It puts them where something else will.

## Effect
- Pulls the first player, [crate](../terrain/crate.md) or [explosive barrel](../terrain/explosive-barrel.md) in line to the cell next to the thrower.
- A player pulled through [fire](../mechanics/explosions-and-fire.md) burns there. At the end of the pull they take a pickup on that cell.
- Decor, gates and doors stop the rope. A [shield](shield.md) doesn't.
- A throw that catches nothing is still used up, and costs its AP.

The picture is a stand-in ([art pipeline](../tech/art-pipeline.md#stand-ins)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | 2 | Throws | [weapons.gd](../../../src/entities/weapons.gd) `DATA.LASSO.ammo` |
| `range` | 5 | Cells it reaches | [weapons.gd](../../../src/entities/weapons.gd) `DATA.LASSO.range` |

## Where it appears

<!-- gdd:where lasso -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
