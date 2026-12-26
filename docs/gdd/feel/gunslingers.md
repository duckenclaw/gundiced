---
id: gunslingers
name: Gunslingers
type: feel
tags: [gdd/feel]
aliases: [Players, Robots]
category: visual
params:
  player_1_color: "#ED8C33"
  player_2_color: "#38B8CC"
  body_height: 80
  step_time: 0.13
  hop: 10
  tilt: 10
  held_size: 32
  aimed_size: 42
source:
  player_1_color: src/match/match.gd#PLAYERS.0.color
  player_2_color: src/match/match.gd#PLAYERS.1.color
  body_height: src/entities/player.gd#BODY_PX
  step_time: src/entities/player.gd#MOVE_TIME
  hop: 'src/entities/player.gd#/BODY_Y - ([\d.]+), MOVE_TIME/'
  tilt: 'src/entities/player.gd#/rotation_degrees", ([\d.]+) \* _tilt/'
  held_size: 'src/entities/player.gd#/State\.AIMING else ([\d.]+)\) / longest/'
  aimed_size: 'src/entities/player.gd#/\(([\d.]+) if state == State\.AIMING/'
code: [src/entities/player.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Gunslingers

Two robots, told apart by color and side. No idle or walk animation: moves are drawn by hopping and tilting one picture.

## Behavior

| When | What it looks like |
|---|---|
| Their turn | Soft ring of light in their color |
| Step | Small hop, tilting left and right in turn |
| Blocked | Short bump toward the obstacle |
| Aiming | The gun grows and points along the shot |
| Firing | Body and gun kick back |
| Death | White flash, debris in their color, falls over and turns gray |

The pictures have empty hands. The held weapon is a separate picture placed at `hand` (`PLAYERS` in [match.gd](../../../src/match/match.gd)), so every weapon fits both. See [Art pipeline](../tech/art-pipeline.md).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `player_1_color` | #ED8C33 | Orange, player 1 | [match.gd](../../../src/match/match.gd) `PLAYERS.0.color` |
| `player_2_color` | #38B8CC | Teal, player 2 | [match.gd](../../../src/match/match.gd) `PLAYERS.1.color` |
| `body_height` | 80 | Height on screen (px) | [player.gd](../../../src/entities/player.gd) `BODY_PX` |
| `step_time` | 0.13 | Time a step takes (s) | [player.gd](../../../src/entities/player.gd) `MOVE_TIME` |
| `hop` | 10 | Height of the hop (px) | [player.gd](../../../src/entities/player.gd), literal in the code |
| `tilt` | 10 | Tilt during a step (°) | [player.gd](../../../src/entities/player.gd), literal in the code |
| `held_size` | 32 | Gun length when held (px) | [player.gd](../../../src/entities/player.gd), literal in the code |
| `aimed_size` | 42 | Gun length when aiming (px) | [player.gd](../../../src/entities/player.gd), literal in the code |
