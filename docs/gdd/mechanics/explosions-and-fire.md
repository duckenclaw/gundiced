---
id: explosions-and-fire
name: Explosions & Fire
type: mechanic
tags: [gdd/mechanic]
aliases: [Hazards, Splash, Plus]
category: hazard
params:
  directions: 4
  cells: 5
  blast_shake: 14
source:
  directions: src/board/grid.gd#DIRS.size
  cells: '= 1 + directions'
  blast_shake: 'src/board/board.gd#/Fx\.shake\(self, ([\d.]+)\)/'
code: [src/board/board.gd, src/entities/hazard.gd]
status: prototype
updated: 2026-12-26
---

# Explosions & Fire

Both cover a `+`: one cell and its four neighbors. An explosion is over at once; fire stays and closes cells.

## Explosions
From an [RPG](../weapons/rpg.md) or an [explosive barrel](../terrain/explosive-barrel.md) at once, or from a [grenade](../weapons/grenade.md) a turn later.

- Hits everything on the `+`: players, crates and doors on any edge of those cells.
- Walls and doors don't shield what is behind them within the `+`.
- Splash comes from the center, so a [shield](../weapons/shield.md) facing the center blocks it.

## Fire
From a [molotov](../weapons/molotov.md).

- Kills anyone standing in it when it lands, and anyone who walks in.
- Doesn't harm crates, doors or pickups.
- Burns out when the thrower's next turn starts. It therefore covers the rest of the thrower's turn and the whole of the opponent's.
- The thrower is not safe from it.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `directions` | 4 | Neighbors that are hit | [grid.gd](../../../src/board/grid.gd) `DIRS.size` |
| `cells` | 5 | Cells in the `+` | worked out: `1 + directions` |
| `blast_shake` | 14 | [Camera shake](../feel/camera.md) of an explosion | [board.gd](../../../src/board/board.gd), literal in the code |
