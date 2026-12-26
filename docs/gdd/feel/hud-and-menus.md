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
code: [src/ui/hud.gd, src/ui/main_menu.gd, src/ui/options_panel.gd, src/ui/duel_menu.gd, src/ui/online_panel.gd]
status: prototype
updated: 2026-12-26
---

# HUD & Menus

Dark rounded panels and cream text with thick outlines. All of it is built in code.

## During a duel

| Element | Where | Shows |
|---|---|---|
| Player panel | Top corners | Portrait, weapon, shots left, shield, and what they play with if it is their own. The border lights up on their turn |
| Level name | Top center | |
| Notice | Under the level name | Who plays with what, at the start and when a gamepad comes or goes |
| Banner | Above the center | Who goes first, whose turn, ties, skipped turns |
| Hint line | Bottom | Keys that work right now, or buttons for a player with a gamepad |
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
Title, one button per [level](../levels/README.md), Options and keys, Play online, Quit, who plays with what, and every key of the devices in use, with both robots floating at the sides. Screens change with a fade.

In a duel, Menu opens Continue, Options and keys, and Leave the duel. Nothing can happen to a player while it is open.

## Play online
Host or join, wait for the other player, then the host picks a level. During the duel the panel of the player at this computer says "you". Rules: [Online play](../mechanics/online-play.md).

## Options
- Volume and fullscreen.
- **Always share the controls:** ignore that there are gamepads enough for both.
- **Swap the players' controls:** the other one gets the gamepad, or the first gamepad.
- Every key and button, to change by selecting it and pressing the new one. Reset puts all of them back.
- Changes count at once and are saved.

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
