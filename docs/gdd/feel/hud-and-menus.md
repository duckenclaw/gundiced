---
id: hud-and-menus
name: HUD & Menus
type: feel
tags: [gdd/feel]
aliases: [UI, Menu, Interface]
category: ui
params:
  panel_width: 300
  panel_height: 92
  cream: "#FFF0D1"
  gold: "#FFD140"
  red: "#FF4D40"
  ink: "#140D0A"
  fade_time: 0.4
source:
  panel_width: src/ui/hud.gd#PlayerPanel.W
  panel_height: src/ui/hud.gd#PlayerPanel.H
  cream: src/ui/hud.gd#CREAM
  gold: src/ui/hud.gd#GOLD
  red: src/ui/hud.gd#RED
  ink: src/ui/hud.gd#INK
  fade_time: 'addons/core/scene_manager.gd#/fade_time: float = ([\d.]+)/'
code: [src/ui/hud.gd, src/ui/main_menu.gd]
status: prototype
updated: 2026-12-26
---

# HUD & Menus

Dark rounded panels and cream text with thick outlines. All of it is built in code.

## During a duel

| Element | Where | Shows |
|---|---|---|
| Player panel | Top corners | Portrait, weapon, shots left, shield. The border lights up on their turn |
| Level name | Top center | |
| Banner | Above the center | Who goes first, whose turn, ties, skipped turns |
| Hint line | Bottom | Keys that work right now |
| Result | Whole screen | Winner or draw, Rematch and Menu keys |

## AP row
Only the active player has one.

| Pip | Meaning |
|---|---|
| Player's color | Point left |
| Gold | Bonus point left; used last |
| Hollow | Spent |
| Red cross | Taken by a drain plate; stays all turn |
| Blinking with a ring | What the aimed shot will spend |

## Menu
Title, one button per [level](../levels/README.md), Quit, and a short list of keys, with both robots floating at the sides. The list leaves out End turn and Rematch ([task](../../tasks/menu-key-list.md)). Screens change with a fade.

There is no pause and no options screen ([Q3](../decisions.md)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `panel_width` | 300 | Player panel width (px) | [hud.gd](../../../src/ui/hud.gd) `PlayerPanel.W` |
| `panel_height` | 92 | Player panel height (px) | [hud.gd](../../../src/ui/hud.gd) `PlayerPanel.H` |
| `cream` | #FFF0D1 | Text | [hud.gd](../../../src/ui/hud.gd) `CREAM` |
| `gold` | #FFD140 | Bonus | [hud.gd](../../../src/ui/hud.gd) `GOLD` |
| `red` | #FF4D40 | Drain, skipped turn | [hud.gd](../../../src/ui/hud.gd) `RED` |
| `ink` | #140D0A | Outlines | [hud.gd](../../../src/ui/hud.gd) `INK` |
| `fade_time` | 0.4 | Fade out, and again in, between screens (s) | `addons/core/scene_manager.gd`, literal in the code |
