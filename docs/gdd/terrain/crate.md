---
id: crate
name: Crate
type: terrain
tags: [gdd/terrain]
category: cover
stats:
  hp: 1
  size: 60
  slide_time: 0.12
source:
  hp: 'src/entities/crate.gd#/health\.max_health = ([\d.]+)/'
  size: 'src/entities/crate.gd#/texture, ([\d.]+)\)/'
  slide_time: 'src/entities/crate.gd#/Grid\.to_world\(c\), ([\d.]+)\)/'
code: [src/entities/crate.gd, src/board/board.gd]
status: prototype
updated: 2026-12-26
---

# Crate

Cover that moves. Push it in front, push it away, or shoot it open.

## Rules
- Pushed by walking into it; rows move together. See [Pushing crates](../mechanics/movement-and-pushing.md#pushing-crates).
- Breaks in one hit. The [sniper](../weapons/sniper.md) goes on through it.
- Can't be pushed across an edge a [door](door.md) lies on.
- Can't be pulled by hand. A [lasso](../weapons/lasso.md) can, and [rails](rail.md) carry it.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `hp` | 1 | Hits it takes | [crate.gd](../../../src/entities/crate.gd), literal in the code |
| `size` | 60 | Longest side on screen (px) | [crate.gd](../../../src/entities/crate.gd), literal in the code |
| `slide_time` | 0.12 | Time one push takes (s) | [crate.gd](../../../src/entities/crate.gd), literal in the code |

## Where it appears

<!-- gdd:where crate -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 12 | 2, 2 · 3, 2 · 16, 2 · 16, 3 · 9, 4 · 10, 4 · 9, 6 · 10, 6 · 3, 7 · 3, 8 · 16, 8 · 17, 8 |
| [Main Street](../levels/main-street.md) | 10 | 4, 2 · 11, 2 · 4, 3 · 16, 3 · 16, 4 · 3, 6 · 3, 7 · 15, 7 · 8, 8 · 15, 8 |
| [Saloon](../levels/saloon.md) | 8 | 3, 2 · 11, 2 · 3, 3 · 11, 3 · 8, 7 · 16, 7 · 8, 8 · 16, 8 |

<!-- /gdd -->
