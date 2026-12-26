---
id: floor-and-walls
name: Floor & Walls
type: terrain
tags: [gdd/terrain]
aliases: [Wall, Floor, Void]
category: ground
stats:
  cell: 64
source:
  cell: src/board/grid.gd#CELL
code: [src/board/board.gd, src/board/grid.gd]
status: prototype
updated: 2026-12-26
---

# Floor & Walls

Floor is where things can be; everything else is an edge.

## Rules
- Players and crates only stand on floor. Planks and sand differ in looks only.
- Walls stop movement, shots and throws, and can't be damaged.
- Empty cells ("void") act like walls. No level uses them yet.

## Look
Walls cast a short shadow on the floor below. Faint lines show the grid. See [Board look](../feel/board-look.md).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `cell` | 64 | Size of a cell (px) | [grid.gd](../../../src/board/grid.gd) `CELL` |
