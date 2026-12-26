---
id: corral
name: Corral
type: level
tags: [gdd/level]
category: level
scene: src/levels/corral.tscn
stats:
  width: 20
  height: 11
  floor: 138
  spawn_distance: 25
  crates: 12
  doors: 8
  decor: 2
  pickups: 4
  plates: 0
source:
  width: src/levels/corral.tscn#level:width
  height: src/levels/corral.tscn#level:height
  floor: src/levels/corral.tscn#level:floor
  spawn_distance: src/levels/corral.tscn#level:spawn_distance
  crates: src/levels/corral.tscn#level:crates
  doors: src/levels/corral.tscn#level:doors
  decor: src/levels/corral.tscn#level:decor
  pickups: src/levels/corral.tscn#level:pickups
  plates: src/levels/corral.tscn#level:plates
status: prototype
updated: 2026-12-26
---

# Corral

A walled pen in each corner and a yard with crates in the middle. Doors lead from the pens into the yard.

## Map

The letters are explained in [Levels](README.md#pieces).

<!-- gdd:map corral -->

```text
####################
#1,,,,#,,,,,,#,,,c,#
#,BB,,|,,G,,,|,,B,,#
#,,,,,#,,,,,,#,,B,,#
#_####...BB...####_#
#,,,R,,,,,,,,,,R,,,#
#,####...BB...####,#
#_,B,,#,,,,,,#,,,,_#
#,,B,,,|,,G,,,|,BB,#
#,c,,,#,,,,,,#,,,,2#
####################
```

<!-- /gdd -->

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 20 | Columns, with the outer wall | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `height` | 11 | Rows, with the outer wall | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `floor` | 138 | Cells that aren’t wall | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `spawn_distance` | 25 | Columns plus rows between the spawns | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `crates` | 12 | Crates | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `doors` | 8 | Doors | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `decor` | 2 | Pieces of decor | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `pickups` | 4 | Pickups | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |
| `plates` | 0 | Plates | [corral.tscn](../../../src/levels/corral.tscn), counted in the painted level |

## What’s in it

<!-- gdd:contents corral -->

| What | Count | Cells (column, row) |
|---|---|---|
| Crate | 12 | 2, 2 · 3, 2 · 16, 2 · 16, 3 · 9, 4 · 10, 4 · 9, 6 · 10, 6 · 3, 7 · 3, 8 · 16, 8 · 17, 8 |
| Cactus | 2 | 17, 1 · 2, 9 |
| RPG | 2 | 4, 5 · 15, 5 |
| Grenade | 2 | 9, 2 · 10, 8 |
| Door | 8 | 6, 2 · 13, 2 · 1, 4 · 18, 4 · 1, 7 · 18, 7 · 7, 8 · 14, 8 |

<!-- /gdd -->

Cells count from 0 in the top left corner.
