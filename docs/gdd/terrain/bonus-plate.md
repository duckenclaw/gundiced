---
id: bonus-plate
name: Bonus Plate
type: terrain
tags: [gdd/terrain]
aliases: [Plus plate]
category: plate
stats:
  bonus_ap: 2
source:
  bonus_ap: src/match/match.gd#BONUS_AP
code: [src/entities/special_cell.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Bonus Plate

A gold `+`. Stop here and the next turn is bigger.

## Rules
- Ending a turn on it adds [AP](../mechanics/action-points.md) to that player's next turn.
- Works every time and is never used up. Staying on it, even by ending turns at once, pays each turn.
- The other player can see it coming, and knows where you are.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `bonus_ap` | 2 | AP added | [match.gd](../../../src/match/match.gd) `BONUS_AP` |

## Where it appears

<!-- gdd:where bonus-plate -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 2 | 2, 5 · 17, 5 |
| [Saloon](../levels/saloon.md) | 2 | 1, 4 · 18, 6 |

<!-- /gdd -->
