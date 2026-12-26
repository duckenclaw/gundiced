---
id: grid
name: Grid
type: tech
tags: [gdd/tech]
aliases: [Cell, Edge]
category: code
params:
  cell: 64
  directions: 4
  trace_limit: 40
source:
  cell: src/board/grid.gd#CELL
  directions: src/board/grid.gd#DIRS.size
  trace_limit: 'src/board/board.gd#/max_cells := (\d+)/'
code: [src/board/grid.gd, src/board/board.gd]
status: prototype
updated: 2026-12-26
---

# Grid

The whole game happens on one grid. There are no physics bodies, areas or collision layers.

- A **cell** is a column and a row. Things stand at its center.
- An **edge** is the border between two cells. Only doors live on edges.
- A **`+`** is a cell and its four neighbors, from `Grid.cross()`.
- Only four directions exist.

| Question | Asked with |
|---|---|
| Can something stand here? | `Board.is_floor()` |
| What solid thing is here? | `Board.occupant_at()` |
| Is there a door between these cells? | `Board.door_between()` |
| Can this crate be pushed? | `Board.can_push()` |
| What does a shot hit? | `Board.trace()` |

Movement and bullets on screen only catch up with a result that is already decided, so what you see can't change what happens.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `cell` | 64 | Size of a cell (px) | [grid.gd](../../../src/board/grid.gd) `CELL` |
| `directions` | 4 | Directions | [grid.gd](../../../src/board/grid.gd) `DIRS.size` |
| `trace_limit` | 40 | Cells a shot is followed | [board.gd](../../../src/board/board.gd), literal in the code |
