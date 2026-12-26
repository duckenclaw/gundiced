---
id: grenade
name: Grenade
type: weapon
tags: [gdd/weapon]
category: thrown
stats:
  ammo: 1
  explode_pause: 0.8
source:
  ammo: src/entities/weapons.gd#DATA.GRENADE.ammo
  explode_pause: 'src/match/match.gd#/if exploded:\s*await get_tree\(\)\.create_timer\(([\d.]+)\)/'
code: [src/entities/weapons.gd, src/entities/hazard.gd]
status: prototype
updated: 2026-12-26
---

# Grenade

A threat with a delay: the opponent sees it and has one turn to get away.

## Effect
- [Thrown](../mechanics/aiming-and-firing.md#throwing) at a cell. Lies there and marks its `+` in blinking red.
- [Explodes](../mechanics/explosions-and-fire.md#explosions) when the thrower's next turn starts, before they roll. Until then it is harmless.
- It doesn't block anyone, can't be moved and can't be shot.
- On its own cell it can't be blocked; on the arms a shield facing it works.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ammo` | 1 | Shots; -1 means endless | [weapons.gd](../../../src/entities/weapons.gd) `DATA.GRENADE.ammo` |
| `explode_pause` | 0.8 | Wait after the blast, before the roll (s) | [match.gd](../../../src/match/match.gd), literal in the code |

## Where it appears

<!-- gdd:where grenade -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 2 | 9, 2 · 10, 8 |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
