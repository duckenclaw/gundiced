---
id: aiming-and-firing
name: Aiming & Firing
type: mechanic
tags: [gdd/mechanic]
aliases: [Shooting, Throwing, Aim]
category: action
params:
  shot_range: 40
source:
  shot_range: 'src/board/board.gd#/max_cells := (\d+)/'
code: [src/entities/player.gd, src/board/board.gd, src/board/aim_overlay.gd]
status: prototype
updated: 2026-12-26
---

# Aiming & Firing

Aiming is free and shows exactly what will happen. The die brings the luck; the shot has none.

## Rules
- **Shoot** enters aim, **Shoot** again fires. Cancel or the shield key leaves aim at no cost.
- Movement keys turn the aim. Turning also turns the gunslinger, and that stays after canceling.
- The preview marks the line, the cell that will be hit and any blast area. The AP pip the shot would spend blinks.
- Shots fly along one row or column until something stops them. The [shotgun](../weapons/shotgun.md) and [lasso](../weapons/lasso.md) only reach a few cells.

## What stops a shot

| In the way | Revolver, RPG, shotgun | Sniper |
|---|---|---|
| Wall or hole in the floor | stops | stops |
| Decor, closed gate | stops | stops |
| Player | hits, stops | hits, stops |
| Crate, explosive barrel | hits, stops | breaks it, goes on |
| Door on the edge being crossed | hits, stops | breaks it, goes on |

A door only counts on the edge it lies on. An open door leaves the doorway free but blocks its new edge.

## Throwing
[Molotov](../weapons/molotov.md) and [grenade](../weapons/grenade.md) are aimed at a cell, not in a direction.

- Aim starts one cell ahead. The same direction again moves the target one cell farther; another direction starts over next to the player.
- There is no range limit. The target can't be a wall, crate, closed gate or decor, and can't go past one, or past a closed door.
- Players don't block a throw, and neither do open doors.
- If the first cell ahead is blocked, the target is the thrower's **own cell** until another direction is chosen.

## Ammo
Special weapons run out and leave the [revolver](../weapons/revolver.md). See [shared rules](../weapons/README.md#shared-rules).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `shot_range` | 40 | Cells a shot can cross; more than any level has | [board.gd](../../../src/board/board.gd), literal in the code |
