---
id: board-look
name: Board Look
type: feel
tags: [gdd/feel]
category: visual
params:
  tile_span: 4
  dash: 14
  dash_speed: 60
source:
  tile_span: src/board/board.gd#ATLAS_SPAN
  dash: 'src/board/aim_overlay.gd#/var dash := ([\d.]+)/'
  dash_speed: 'src/board/aim_overlay.gd#/_t \* ([\d.]+), dash/'
code: [src/board/board.gd, src/board/aim_overlay.gd]
status: prototype
updated: 2026-12-26
---

# Board Look

A small western set in warm pixel art, readable first.

## Layers
From back to front: floor, wall shadows, grid lines, plates, pickups and hazards, turn replay, walls, crates, decor, players and doors, aim preview.

Crates, decor, players and doors are sorted by height on screen, so things lower down stand in front.

## Aim preview

| Mark | Meaning |
|---|---|
| Moving dashes in the player's color | Path of the shot or throw |
| Pulsing frame | Cell that will be hit |
| Pulsing red area | Blast or fire |
| Thick pulsing bar | Side the shield faces |

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `tile_span` | 4 | Cells a floor or wall picture covers each way before it repeats | [board.gd](../../../src/board/board.gd) `ATLAS_SPAN` |
| `dash` | 14 | Length of an aim dash (px) | [aim_overlay.gd](../../../src/board/aim_overlay.gd), literal in the code |
| `dash_speed` | 60 | How fast the dashes move (px/s) | [aim_overlay.gd](../../../src/board/aim_overlay.gd), literal in the code |
