---
id: explosive-barrel
name: Explosive Barrel
type: terrain
tags: [gdd/terrain]
aliases: [TNT, Keg]
category: cover
stats:
  hp: 1
source:
  hp: 'src/entities/crate.gd#/health\.max_health = ([\d.]+)/'
code: [src/entities/explosive_barrel.gd, src/entities/crate.gd]
status: prototype
updated: 2026-12-26
---

# Explosive Barrel

Cover that nobody should hide behind.

## Rules
- Moves like a [crate](crate.md): it can be pushed, pulled and carried by rails.
- Anything that would break a crate sets it off: an [explosion](../mechanics/explosions-and-fire.md) on its `+`. Fire doesn't.
- One barrel sets off the next.
- The [sniper](../weapons/sniper.md) goes on through it.

The picture is a stand-in ([art pipeline](../tech/art-pipeline.md#stand-ins)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `hp` | 1 | Hits it takes | [crate.gd](../../../src/entities/crate.gd), literal in the code |

## Where it appears

<!-- gdd:where explosive-barrel -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
