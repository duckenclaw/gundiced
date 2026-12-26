---
id: saloon
name: Saloon
type: level
tags: [gdd/level]
category: level
scene: src/levels/saloon.tscn
stats:
  width: 20
  height: 11
  floor: 138
  spawn_distance: 25
  crates: 8
  doors: 6
  decor: 4
  pickups: 4
  plates: 2
source:
  width: src/levels/saloon.tscn#level:width
  height: src/levels/saloon.tscn#level:height
  floor: src/levels/saloon.tscn#level:floor
  spawn_distance: src/levels/saloon.tscn#level:spawn_distance
  crates: src/levels/saloon.tscn#level:crates
  doors: src/levels/saloon.tscn#level:doors
  decor: src/levels/saloon.tscn#level:decor
  pickups: src/levels/saloon.tscn#level:pickups
  plates: src/levels/saloon.tscn#level:plates
status: prototype
updated: 2026-12-26
---

# Saloon

Plank rooms joined by doors and gaps. Lines of sight are short, so doors and corners decide the duel.

## Map

The letters are explained in [Levels](README.md#pieces).

<!-- gdd:map saloon -->

```text
####################
#1.....#..S...b....#
#..B...|...B.......#
#..B...#...B..##_###
#+.....###_###...D.#
#...h..........h...#
#.D...###.###.....+#
###.##..B_..#...B..#
#.._....B....|..B..#
#....b...S..#.....2#
####################
```

<!-- /gdd -->

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 20 | Columns, with the outer wall | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `height` | 11 | Rows, with the outer wall | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `floor` | 138 | Cells that aren’t wall | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `spawn_distance` | 25 | Columns plus rows between the spawns | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `crates` | 8 | Crates | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `doors` | 6 | Doors | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `decor` | 4 | Pieces of decor | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `pickups` | 4 | Pickups | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |
| `plates` | 2 | Plates | [saloon.tscn](../../../src/levels/saloon.tscn), counted in the painted level |

## What’s in it

<!-- gdd:contents saloon -->

| What | Count | Cells (column, row) |
|---|---|---|
| Crate | 8 | 3, 2 · 11, 2 · 3, 3 · 11, 3 · 8, 7 · 16, 7 · 8, 8 · 16, 8 |
| Barrel | 2 | 14, 1 · 5, 9 |
| Hay | 2 | 4, 5 · 15, 5 |
| Sniper | 2 | 10, 1 · 9, 9 |
| Shield | 2 | 17, 4 · 2, 6 |
| Bonus Plate | 2 | 1, 4 · 18, 6 |
| Door | 6 | 7, 2 · 16, 3 · 10, 4 · 9, 7 · 3, 8 · 13, 8 |

<!-- /gdd -->

Cells count from 0 in the top left corner.
