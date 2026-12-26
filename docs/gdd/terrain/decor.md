---
id: decor
name: Decor
type: terrain
tags: [gdd/terrain]
aliases: [Obstacle, Barrel, Cactus, Rock, Hay, Trough]
category: cover
stats:
  size: 58
source:
  size: 'src/entities/obstacle.gd#/texture, ([\d.]+)\)/'
code: [src/entities/obstacle.gd]
status: prototype
updated: 2026-12-26
---

# Decor

Barrels, cacti, rocks, hay bales and troughs. Different pictures, same rules.

## Rules
- Blocks movement, crates, shots and throws.
- Never breaks. Shots only make sparks.
- An RPG that hits it explodes on its cell.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `size` | 58 | Longest side on screen (px) | [obstacle.gd](../../../src/entities/obstacle.gd), literal in the code |

## Where it appears

**Barrel**

<!-- gdd:where barrel -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 2 | 7, 3 · 12, 7 |
| [Saloon](../levels/saloon.md) | 2 | 14, 1 · 5, 9 |

<!-- /gdd -->

**Cactus**

<!-- gdd:where cactus -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 2 | 17, 1 · 2, 9 |
| [Main Street](../levels/main-street.md) | 4 | 8, 1 · 1, 4 · 18, 6 · 11, 9 |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->

**Rock**

<!-- gdd:where rock -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 4 | 14, 2 · 5, 5 · 14, 5 · 5, 8 |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->

**Hay**

<!-- gdd:where hay -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 2 | 13, 4 · 6, 6 |
| [Saloon](../levels/saloon.md) | 2 | 4, 5 · 15, 5 |

<!-- /gdd -->

**Trough**

<!-- gdd:where trough -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 2 | 18, 1 · 1, 9 |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
