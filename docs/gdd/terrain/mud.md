---
id: mud
name: Mud
type: terrain
tags: [gdd/terrain]
aliases: [Swamp]
category: ground
stats:
  cost: 2
source:
  cost: src/board/board.gd#MUD_COST
code: [src/board/board.gd, src/entities/player.gd]
status: prototype
updated: 2026-12-26
---

# Mud

Slow ground. It makes a short way expensive.

## Rules
- Walking onto it costs more [AP](../mechanics/action-points.md). Walking off it costs the usual 1.
- With too few AP left the move fails and costs nothing.
- Only walking counts: shooting from it, being pulled over it and pushing crates across it cost nothing extra.

The picture is a stand-in ([art pipeline](../tech/art-pipeline.md#stand-ins)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `cost` | 2 | AP to walk onto it | [board.gd](../../../src/board/board.gd) `MUD_COST` |

## Where it appears

<!-- gdd:where mud -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
