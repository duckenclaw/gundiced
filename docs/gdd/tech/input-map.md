---
id: input-map
name: Input Map
type: tech
tags: [gdd/tech]
aliases: [Key bindings]
category: input
status: prototype
updated: 2026-12-26
---

# Input Map

The design view of the controls is in the [hub](../../GDD.md#4-controls). This page is the engine view, read from `project.godot`.

<!-- gdd:keys all -->

| Action | Keys and buttons |
|---|---|
| `move_up` | W, Up, D-Pad Up, L-Stick Up |
| `move_down` | S, Down, D-Pad Down, L-Stick Down |
| `move_left` | A, Left, D-Pad Left, L-Stick Left |
| `move_right` | D, Right, D-Pad Right, L-Stick Right |
| `shoot` | Space, Z, A |
| `shield` | Q, X, X |
| `cancel` | E, Backspace, B |
| `end_turn` | Enter, F, Y |
| `rematch` | R, Back |
| `menu` | Escape, Start |

<!-- /gdd -->

- Keys are **physical**, so they stay in the same place on any keyboard layout.
- Who plays with what is decided in [controls.gd](../../../src/globals/controls.gd); the rules are in [Turn loop](../mechanics/turn-loop.md#controls). Bindings are the same for both players.
- A stick counts as one step per push and has to come back to the middle first. A diagonal is one step.
- All actions react to the press only.
- While aiming, `move_*` turns the aim. `shield` and `cancel` both leave aim.
- [match.gd](../../../src/match/match.gd) reads all of them and passes the turn's player what they did, through `Player.act()`. `menu` and `rematch` work for both players.
- Everything but `menu` can be changed in the [options](../feel/hud-and-menus.md#options), once for the keyboard and once for gamepads. A key another action had is swapped.
- No touch ([Q7](../decisions.md)).
