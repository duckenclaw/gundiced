---
id: movement-and-pushing
name: Movement & Pushing
type: mechanic
tags: [gdd/mechanic]
aliases: [Move, Push]
category: action
params:
  move_time: 0.13
  crate_slide: 0.12
source:
  move_time: src/entities/player.gd#MOVE_TIME
  crate_slide: 'src/entities/crate.gd#/Grid\.to_world\(c\), ([\d.]+)\)/'
code: [src/entities/player.gd, src/board/board.gd]
status: prototype
updated: 2026-12-26
---

# Movement & Pushing

One press, one cell, one point. The same move pushes crates and swings doors, so walking is also how the board changes.

## Rules
A move goes up, down, left or right. It works if all of this is true:

1. The target cell is floor.
2. A [door](../terrain/door.md) on the edge between the cells, if any, can swing that way.
3. The target cell is empty, or holds a [crate](../terrain/crate.md) or [explosive barrel](../terrain/explosive-barrel.md) that can be pushed on.
4. There are enough AP left. [Mud](../terrain/mud.md) costs more.

[Decor](../terrain/decor.md), closed [gates](../terrain/button-and-gate.md) and other players always block. If the move fails, the gunslinger bumps, stays put and keeps the AP.

After the step, in this order: take a [pickup](../weapons/README.md#pickups) on the cell, then burn if the cell is on [fire](explosions-and-fire.md).

## Pushing crates
- A row of crates moves together, however long.
- It fails if the far end meets a wall, decor, a player, a door on the edge or a hole in the floor.
- Crates can be pushed onto plates, pickups and fire. They cover them, and fire doesn't harm them.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `move_time` | 0.13 | Time a step takes (s) | [player.gd](../../../src/entities/player.gd) `MOVE_TIME` |
| `crate_slide` | 0.12 | Time a pushed crate takes (s) | [crate.gd](../../../src/entities/crate.gd), literal in the code |
