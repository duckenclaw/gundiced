---
id: revolver
name: Revolver
type: weapon
tags: [gdd/weapon]
category: shot
stats:
  ammo: -1
  shake: 4
  bullet_speed: 2200
source:
  ammo: src/entities/weapons.gd#DATA.REVOLVER.ammo
  shake: 'src/entities/player.gd#/Kind\.REVOLVER:\s+var res.*?Fx\.shake\(self, ([\d.]+)\)/'
  bullet_speed: 'src/fx/fx.gd#/speed := ([\d.]+)/'
code: [src/entities/weapons.gd, src/entities/player.gd]
status: prototype
updated: 2026-12-26
---

# Revolver

The default. It never runs out, so nobody is ever helpless.

## Effect
- The first thing in line takes a hit.
- Can clear crates and doors, one shot each.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | -1 | Shots; -1 means endless | [weapons.gd](../../../src/entities/weapons.gd) `DATA.REVOLVER.ammo` |
| `shake` | 4 | Camera shake | [player.gd](../../../src/entities/player.gd), literal in the code |
| `bullet_speed` | 2200 | Speed of the bullet; looks only (px/s) | [fx.gd](../../../src/fx/fx.gd), literal in the code |
