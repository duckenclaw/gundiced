---
id: effects
name: Effects
type: feel
tags: [gdd/feel]
aliases: [VFX, Particles]
category: visual
params:
  throw_speed: 900
  throw_min: 0.25
  throw_max: 0.6
  debris: 18
  sparks: 8
  popup_time: 0.8
source:
  throw_speed: 'src/fx/fx.gd#/distance_to\(to\) / ([\d.]+), 0/'
  throw_min: 'src/fx/fx.gd#/distance_to\(to\) / [\d.]+, ([\d.]+),/'
  throw_max: 'src/fx/fx.gd#/distance_to\(to\) / [\d.]+, [\d.]+, ([\d.]+)\)/'
  debris: 'src/fx/fx.gd#/func debris.*?color, (\d+),/'
  sparks: 'src/fx/fx.gd#/func sparks.*?color, (\d+),/'
  popup_time: 'src/fx/fx.gd#/position\.y - 36\.0, ([\d.]+)\)/'
code: [src/fx/fx.gd, src/entities/hazard.gd]
status: prototype
updated: 2026-12-26
---

# Effects

Short and loud. All of it is decoration: hits are decided on the grid, never by a picture touching something.

| Effect | When |
|---|---|
| Bullet or rocket with a light trail | A shot; the hit lands when it arrives |
| Spinning arc | A throw |
| Muzzle flash | Firing or throwing |
| Debris in the color of what broke | Crate, door, shield, player |
| Sparks | Shot on decor |
| Orange flash and sparks on each cell | Explosion |
| Flames and an orange floor | Fire |
| Blinking red frames | A waiting grenade's `+` |
| Rising text | Pickups, blocks, plates, passing, running out of ammo |

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `throw_speed` | 900 | Speed of a throw (px/s) | [fx.gd](../../../src/fx/fx.gd), literal in the code |
| `throw_min` | 0.25 | Shortest throw (s) | [fx.gd](../../../src/fx/fx.gd), literal in the code |
| `throw_max` | 0.6 | Longest throw (s) | [fx.gd](../../../src/fx/fx.gd), literal in the code |
| `debris` | 18 | Pieces when something breaks | [fx.gd](../../../src/fx/fx.gd), literal in the code |
| `sparks` | 8 | Sparks on decor | [fx.gd](../../../src/fx/fx.gd), literal in the code |
| `popup_time` | 0.8 | How long rising text lives (s) | [fx.gd](../../../src/fx/fx.gd), literal in the code |
