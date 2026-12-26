---
id: turn-replay
name: Turn Replay
type: feel
tags: [gdd/feel]
aliases: [Ghost, Turn log]
category: visual
params:
  step_time: 0.15
  shortest: 0.4
  longest: 1.4
  fade: 0.5
source:
  step_time: 'src/board/turn_ghost.gd#/clampf\(([\d.]+) \*/'
  shortest: 'src/board/turn_ghost.gd#/_shots\.size\(\)\), ([\d.]+),/'
  longest: 'src/board/turn_ghost.gd#/_shots\.size\(\)\), [\d.]+, ([\d.]+)\)/'
  fade: 'src/board/turn_ghost.gd#/modulate:a", 0\.0, ([\d.]+)\)/'
code: [src/board/turn_ghost.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Turn Replay

On a shared screen it is easy to look away. The board shows what the other player did while the next one rolls.

## Behavior
- Draws the previous turn in that player's color: footprints with arrows along the path, then lines for the shots. Moves always come before shots, even if they happened the other way around.
- Appears step by step, stays during the roll and fades on the next player's first action or when they end the turn.
- A turn without moves or shots shows nothing. Turning the shield isn't shown.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `step_time` | 0.15 | Time per step or shot (s) | [turn_ghost.gd](../../../src/board/turn_ghost.gd), literal in the code |
| `shortest` | 0.4 | Shortest replay (s) | [turn_ghost.gd](../../../src/board/turn_ghost.gd), literal in the code |
| `longest` | 1.4 | Longest replay (s) | [turn_ghost.gd](../../../src/board/turn_ghost.gd), literal in the code |
| `fade` | 0.5 | Fade out (s) | [turn_ghost.gd](../../../src/board/turn_ghost.gd), literal in the code |
