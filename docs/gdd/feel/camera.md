---
id: camera
name: Camera
type: feel
tags: [gdd/feel]
aliases: [Screen shake]
category: camera
params:
  hud_top: 110
  hud_bottom: 50
  side_margin: 40
  shake_limit: 24
  shake_fade: 10
  death: 16
  explosion: 14
  debris: 6
source:
  hud_top: src/match/match.gd#HUD_TOP
  hud_bottom: src/match/match.gd#HUD_BOTTOM
  side_margin: 'src/match/match.gd#/view\.x - ([\d.]+)/'
  shake_limit: 'src/match/match.gd#/_trauma \+ amount, ([\d.]+)\)/'
  shake_fade: 'src/match/match.gd#/delta \* ([\d.]+), 1\.0/'
  death: 'src/entities/player.gd#/func _die.*?Fx\.shake\(self, ([\d.]+)\)/'
  explosion: 'src/board/board.gd#/Fx\.shake\(self, ([\d.]+)\)/'
  debris: 'src/fx/fx.gd#/func debris.*?shake\(parent, ([\d.]+)\)/'
code: [src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Camera

Never moves during a duel: both players see the whole board at all times.

## Framing
The board is centered and zoomed to fit between the HUD on top and the hint line below, at any window size.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `hud_top` | 110 | Room kept free on top (px) | [match.gd](../../../src/match/match.gd) `HUD_TOP` |
| `hud_bottom` | 50 | Room kept free below (px) | [match.gd](../../../src/match/match.gd) `HUD_BOTTOM` |
| `side_margin` | 40 | Room kept free, both sides together (px) | [match.gd](../../../src/match/match.gd), literal in the code |

## Shake
Shakes add up, up to a limit, and fade fast.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `shake_limit` | 24 | Strongest shake (px) | [match.gd](../../../src/match/match.gd), literal in the code |
| `shake_fade` | 10 | How fast it fades; higher is faster | [match.gd](../../../src/match/match.gd), literal in the code |
| `death` | 16 | A player dies | [player.gd](../../../src/entities/player.gd), literal in the code |
| `explosion` | 14 | An explosion | [board.gd](../../../src/board/board.gd), literal in the code |
| `debris` | 6 | Something breaks | [fx.gd](../../../src/fx/fx.gd), literal in the code |

Shots have their own: [Revolver](../weapons/revolver.md), [Sniper](../weapons/sniper.md), [Molotov](../weapons/molotov.md).
