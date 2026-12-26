---
id: main-street
name: Main Street
type: level
tags: [gdd/level]
category: level
scene: src/levels/main_street.tscn
stats:
  width: 20
  height: 11
  floor: 162
  spawn_distance: 25
  crates: 10
  doors: 0
  decor: 14
  pickups: 4
  plates: 2
source:
  width: src/levels/main_street.tscn#level:width
  height: src/levels/main_street.tscn#level:height
  floor: src/levels/main_street.tscn#level:floor
  spawn_distance: src/levels/main_street.tscn#level:spawn_distance
  crates: src/levels/main_street.tscn#level:crates
  doors: src/levels/main_street.tscn#level:doors
  decor: src/levels/main_street.tscn#level:decor
  pickups: src/levels/main_street.tscn#level:pickups
  plates: src/levels/main_street.tscn#level:plates
status: prototype
updated: 2026-12-26
---

# Main Street

One open sandy street without inner walls or doors. Long lines everywhere; crates and decor are the only cover.

## Map

The letters are explained in [Levels](README.md#pieces).

<!-- gdd:map main_street -->

```text
####################
#1,,,,,,c,,,,,,,,,t#
#,,,B,,,,,,B,,r,,,,#
#,,,B,,b,,,,,,,,B,,#
#c,,,,,,,,M,,h,,B,D#
#,+,,r,,,,,,,,r,,+,#
#D,B,,h,,M,,,,,,,,c#
#,,B,,,,,,,,b,,B,,,#
#,,,,r,,B,,,,,,B,,,#
#t,,,,,,,,,c,,,,,,2#
####################
```

<!-- /gdd -->

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 20 | Columns, with the outer wall | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `height` | 11 | Rows, with the outer wall | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `floor` | 162 | Cells that aren’t wall | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `spawn_distance` | 25 | Columns plus rows between the spawns | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `crates` | 10 | Crates | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `doors` | 0 | Doors | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `decor` | 14 | Pieces of decor | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `pickups` | 4 | Pickups | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |
| `plates` | 2 | Plates | [main_street.tscn](../../../src/levels/main_street.tscn), counted in the painted level |

## What’s in it

<!-- gdd:contents main_street -->

| What | Count | Cells (column, row) |
|---|---|---|
| Crate | 10 | 4, 2 · 11, 2 · 4, 3 · 16, 3 · 16, 4 · 3, 6 · 3, 7 · 15, 7 · 8, 8 · 15, 8 |
| Barrel | 2 | 7, 3 · 12, 7 |
| Cactus | 4 | 8, 1 · 1, 4 · 18, 6 · 11, 9 |
| Rock | 4 | 14, 2 · 5, 5 · 14, 5 · 5, 8 |
| Hay | 2 | 13, 4 · 6, 6 |
| Trough | 2 | 18, 1 · 1, 9 |
| Molotov | 2 | 10, 4 · 9, 6 |
| Shield | 2 | 18, 4 · 1, 6 |
| Bonus Plate | 2 | 2, 5 · 17, 5 |

<!-- /gdd -->

Cells count from 0 in the top left corner.
