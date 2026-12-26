---
id: drain-plate
name: Drain Plate
type: terrain
tags: [gdd/terrain]
aliases: [Minus plate]
category: plate
stats:
  drain_ap: 1
source:
  drain_ap: src/match/match.gd#DRAIN_AP
code: [src/entities/special_cell.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Drain Plate

A red `−`. Stop here and the opponent's next turn is smaller.

## Rules
- Ending a turn on it takes [AP](../mechanics/action-points.md) from the next player.
- If they roll a 1, they lose the turn.
- Built and working, but **no level uses it yet** ([Q1](../decisions.md)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `drain_ap` | 1 | AP taken | [match.gd](../../../src/match/match.gd) `DRAIN_AP` |

## Where it appears

<!-- gdd:where drain-plate -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
