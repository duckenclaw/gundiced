---
id: door
name: Door
type: terrain
tags: [gdd/terrain]
aliases: [Swinging door]
category: cover
stats:
  hp: 1
  thickness: 14
  swing_time: 0.25
source:
  hp: 'src/entities/door.gd#/health\.max_health = ([\d.]+)/'
  thickness: src/entities/door.gd#THICKNESS
  swing_time: 'src/entities/door.gd#/0\.0, 1\.0, ([\d.]+)\)/'
code: [src/entities/door.gd, src/board/board.gd]
status: prototype
updated: 2026-12-26
---

# Door

A plank that lies on the edge between two cells and swings when walked through. Opening one path closes another.

## Rules
- A door hangs on a grid corner and always lies on exactly **one** cell edge. It blocks that edge for movement, crates, shots and throws. Throws ignore it while it is open.
- Walking across its edge swings it a quarter turn, away from the walker. It ends up on the hinge-side edge of the cell they entered.
- From open, it can only be pushed back closed. A push that would take it farther is refused and costs nothing.
- Breaks in one hit, also from an explosion on either side of it.

```text
closed        after walking right
+---+---+     +---+===+   === door
| P |   |     |   | P |   P   player
+---+---+     +---+---+   + corner above the door is the hinge
    ^ door is this edge
```

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `hp` | 1 | Hits it takes | [door.gd](../../../src/entities/door.gd), literal in the code |
| `thickness` | 14 | How thick it is drawn (px) | [door.gd](../../../src/entities/door.gd) `THICKNESS` |
| `swing_time` | 0.25 | Time a swing takes (s) | [door.gd](../../../src/entities/door.gd), literal in the code |

## Where it appears

<!-- gdd:where door -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 8 | 6, 2 · 13, 2 · 1, 4 · 18, 4 · 1, 7 · 18, 7 · 7, 8 · 14, 8 |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 6 | 7, 2 · 16, 3 · 10, 4 · 9, 7 · 3, 8 · 13, 8 |

<!-- /gdd -->

A listed cell is the one to the right of the door, or below it.
