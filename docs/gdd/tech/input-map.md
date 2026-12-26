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

| Action | Keys |
|---|---|
| `move_up` | W, Up |
| `move_down` | S, Down |
| `move_left` | A, Left |
| `move_right` | D, Right |
| `shoot` | Space, Z |
| `shield` | Q, X |
| `cancel` | E, Backspace |
| `end_turn` | Enter, F |
| `rematch` | R |
| `menu` | Escape |

<!-- /gdd -->

- Keys are **physical**, so they stay in the same place on any keyboard layout.
- Both players use the same keys. Only the player whose turn it is reacts.
- All actions react to the press only.
- While aiming, `move_*` turns the aim. `shield` and `cancel` both leave aim.
- `menu` and `rematch` are read by [match.gd](../../../src/match/match.gd), the rest by [player.gd](../../../src/entities/player.gd).
- Everything but `menu` is listed as changeable in [game_settings.gd](../../../src/globals/game_settings.gd), but there is no screen for it yet ([Q3](../decisions.md)).
- No gamepad or touch.
