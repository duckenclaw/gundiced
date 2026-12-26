---
id: rail
name: Mine-Cart Rail
type: terrain
tags: [gdd/terrain]
aliases: [Rails, Conveyor]
category: ground
stats:
  ride_time: 0.3
source:
  ride_time: 'src/match/match.gd#/run_rails\(\):.*?create_timer\(([\d.]+)\)/'
code: [src/board/board.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Mine-Cart Rail

The board moves by itself. Standing still is no longer safe.

## Rules
- At the start of **every** turn, either player's, each rail moves what stands on it one cell the way its arrow points. That happens after grenades go off and before the roll.
- It carries players, crates and explosive barrels. Pickups stay.
- A row of riders moves together. Nothing moves into something solid, across a [door](door.md) or off the floor.
- If two rails lead to the same cell, the upper one goes first, then the one to the left. A closed ring that is full stands still.
- A carried player takes pickups and burns, as if they had walked there. It costs no AP.

The picture is a stand-in ([art pipeline](../tech/art-pipeline.md#stand-ins)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ride_time` | 0.3 | Wait while things ride, before the roll (s) | [match.gd](../../../src/match/match.gd), literal in the code |

## Where it appears

<!-- gdd:where rail -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
