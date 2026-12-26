---
type: index
tags: [gdd/index]
category: terrain
updated: 2026-12-26
---

# Terrain

What the board is made of.

| Thing | Category | Blocks movement | Blocks shots | Breaks |
|---|---|---|---|---|
| [Floor](floor-and-walls.md) | Ground | no | no | no |
| [Wall](floor-and-walls.md) | Ground | yes | yes | no |
| [Crate](crate.md) | Cover | no, it is pushed | yes | yes |
| [Door](door.md) | Cover | on one edge, unless it can swing | on one edge | yes |
| [Decor](decor.md) | Cover | yes | yes | no |
| [Bonus plate](bonus-plate.md) | Plate | no | no | no |
| [Drain plate](drain-plate.md) | Plate | no | no | no |
| [Mud](mud.md) | Ground | no, but costs more | no | no |
| [Mine-cart rail](rail.md) | Ground | no, it carries | no | no |
| [Explosive barrel](explosive-barrel.md) | Cover | no, it is pushed | yes | yes, with a bang |
| [Gate](button-and-gate.md) | Cover | while closed | while closed | no |
| [Button](button-and-gate.md) | Ground | no | no | no |

Pickups are in [Weapons](../weapons/README.md#pickups).

## Shared rules
- One grid for everything; see [Grid](../tech/grid.md). There are no in-between positions.
- One solid thing per cell: a crate, decor or a player. Doors lie on edges and don't take up a cell.
- Plates only count at the **end** of a turn. Crossing one does nothing.

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Terrain (Obsidian Bases)](../_meta/terrain.base)
