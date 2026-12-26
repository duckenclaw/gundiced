---
id: sniper
name: Sniper
type: weapon
tags: [gdd/weapon]
aliases: [Sniper rifle]
category: shot
stats:
  ammo: 2
  shake: 7
  bullet_speed: 3600
source:
  ammo: src/entities/weapons.gd#DATA.SNIPER.ammo
  shake: 'src/entities/player.gd#/Kind\.SNIPER:\s+var res.*?Fx\.shake\(self, ([\d.]+)\)/'
  bullet_speed: 'src/entities/player.gd#/dir, res\), [\d.]+, ([\d.]+)\)/'
code: [src/entities/weapons.gd, src/entities/player.gd]
status: prototype
updated: 2026-12-26
---

# Sniper

Makes cover worthless for two shots.

## Effect
- Goes through crates and doors, breaking each, until it hits a player, decor or a wall.
- A player stops it, also when a shield blocks it.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | 2 | Shots; -1 means endless | [weapons.gd](../../../src/entities/weapons.gd) `DATA.SNIPER.ammo` |
| `shake` | 7 | Camera shake | [player.gd](../../../src/entities/player.gd), literal in the code |
| `bullet_speed` | 3600 | Speed of the bullet; looks only (px/s) | [player.gd](../../../src/entities/player.gd), literal in the code |

## Where it appears

<!-- gdd:where sniper -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 2 | 10, 1 · 9, 9 |

<!-- /gdd -->
