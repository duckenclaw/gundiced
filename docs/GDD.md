---
class: gdd
genre:
  - turn-based
  - tactics
game-themes:
  - western
  - robots
platforms:
  - Web
game-engine: Godot
game-modes: Local multiplayer
graphics: 2D
player-perspective: Top-down
---

# Gundiced — Game Design Document

*Working draft · v0.1 · 2026-12-26*

This file is the hub. Details live in [`docs/gdd/`](gdd/): one file per [mechanic](gdd/mechanics/README.md), [weapon](gdd/weapons/README.md), [piece of terrain](gdd/terrain/README.md) and [level](gdd/levels/README.md), plus [look & feel](gdd/feel/README.md) and [technical](gdd/tech/README.md) pages. Each has YAML frontmatter with its numbers and where in the game they come from. Best viewed in Obsidian (open the repo root as a vault); see [Working on this GDD](gdd/_meta/README.md).

It describes the game **as it is built**. The hub has no tuning numbers, so they can't go stale here.

---

## 1. Pitch

**Gundiced** is a turn-based duel for two, on one keyboard, with gamepads or online. Two robot gunslingers face off on a small grid. A die decides how much each can do this turn; one clean hit ends it. Crates, swinging doors and a few borrowed weapons turn every roll into a small puzzle: get a line on the other player without leaving one on yourself.

**Genre:** Turn-based tactics / local versus
**Engine:** Godot 4 (GL Compatibility)
**Platforms:** Desktop, and web without online play
**Audience:** TBD
**References:** TBD
**Pillars** *(read from the current design; to be confirmed, [Q9](gdd/decisions.md))*
1. **Luck in the die, none in the shot.** The roll is random; everything after it is shown in advance.
2. **One hit.** Position is the only defense.
3. **The board is a weapon.** Pushing crates and swinging doors matters as much as shooting.

---

## 2. Theme

A toy western with robots: saloon, main street, corral. No story.

---

## 3. Core Loop

1. **Watch** what the other player just did.
2. **Roll** for action points.
3. **Move**, push and swing doors to open a line, or close theirs.
4. **Aim** for free, then shoot if it's worth it.
5. **End** somewhere safe, or on a plate that pays next turn. Then it is the other player's turn.

---

## 4. Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move / aim | WASD or arrows | D-pad or left stick |
| Shoot: aim, then fire | Space or Z | A |
| Turn the shield | Q or X | X |
| Cancel aim | E or Backspace | B |
| End turn | Enter or F | Y |
| Rematch, after a duel | R | Back |
| Menu | Esc | Start |

Each player has their own controls with a gamepad connected; otherwise they [share the keyboard](gdd/mechanics/turn-loop.md#controls). Details: [Input map](gdd/tech/input-map.md).

---

## 5. Turns

| Topic | Summary | File |
|---|---|---|
| Turn loop | Contest for the first turn, then roll, act, hand over | [turn-loop.md](gdd/mechanics/turn-loop.md) |
| Action points | One per move or shot; aiming is free | [action-points.md](gdd/mechanics/action-points.md) |
| Online | Host or join by address; same rules | [online-play.md](gdd/mechanics/online-play.md) |
| Winning | One hit kills; last one standing | [damage-and-winning.md](gdd/mechanics/damage-and-winning.md) |

---

## 6. Actions

| Action | In short | File |
|---|---|---|
| Move | One cell; pushes crates and doors | [movement-and-pushing.md](gdd/mechanics/movement-and-pushing.md) |
| Fire or throw | Exactly what the preview shows | [aiming-and-firing.md](gdd/mechanics/aiming-and-firing.md) |
| Blast and burn | A `+` of five cells | [explosions-and-fire.md](gdd/mechanics/explosions-and-fire.md) |

---

## 7. Weapons

| Weapon | Effect |
|---|---|
| [Revolver](gdd/weapons/revolver.md) | Endless; hits the first thing in line |
| [Sniper](gdd/weapons/sniper.md) | Goes through crates and doors |
| [RPG](gdd/weapons/rpg.md) | Explodes in a `+` |
| [Molotov](gdd/weapons/molotov.md) | Sets a `+` on fire until the thrower's next turn |
| [Grenade](gdd/weapons/grenade.md) | Explodes at the thrower's next turn |
| [Shotgun](gdd/weapons/shotgun.md) | Three cells wide, two deep |
| [Lasso](gdd/weapons/lasso.md) | Pulls a player or crate closer |
| [Shield](gdd/weapons/shield.md) | Blocks one hit from the side it faces |

---

## 8. Terrain

| Kind | Pieces |
|---|---|
| Ground | [Floor & walls](gdd/terrain/floor-and-walls.md), [Mud](gdd/terrain/mud.md), [Mine-cart rail](gdd/terrain/rail.md) |
| Cover | [Crate](gdd/terrain/crate.md), [Door](gdd/terrain/door.md), [Decor](gdd/terrain/decor.md), [Explosive barrel](gdd/terrain/explosive-barrel.md), [Button & gate](gdd/terrain/button-and-gate.md) |
| Plates | [Bonus](gdd/terrain/bonus-plate.md), [Drain](gdd/terrain/drain-plate.md) |

---

## 9. Levels

| Level | Summary |
|---|---|
| [Saloon](gdd/levels/saloon.md) | Rooms, doors and tight corners |
| [Main Street](gdd/levels/main-street.md) | Open ground, scattered cover |
| [Corral](gdd/levels/corral.md) | Four pens around a crate yard |

All are open from the start. Nothing is unlocked or saved between duels.

---

## 10. Look & Feel

| Topic | Summary | File |
|---|---|---|
| Board | Warm pixel art, clear previews | [board-look.md](gdd/feel/board-look.md) |
| Gunslingers | Orange and teal robots | [gunslingers.md](gdd/feel/gunslingers.md) |
| Effects | Trails, debris, flames | [effects.md](gdd/feel/effects.md) |
| Dice | Big, in the player's color | [dice.md](gdd/feel/dice.md) |
| Turn replay | The last turn, drawn on the board | [turn-replay.md](gdd/feel/turn-replay.md) |
| Camera | Whole board, always; shakes | [camera.md](gdd/feel/camera.md) |
| Audio | One short sound per event | [audio.md](gdd/feel/audio.md) |
| Interface | Panels, banners, hint line | [hud-and-menus.md](gdd/feel/hud-and-menus.md) |

---

## 11. Current State

**Playable:** everything on this page, from menu to rematch.

**Not there yet:** a level that uses the newest pieces or a drain plate, music, Steam invites.

**Decided, not built:** Steam invites for online play ([decisions](gdd/decisions.md)).

**Not planned:** computer opponent, story.

---

## 12. Future

Tracked in [tasks](tasks.base) and [open questions](gdd/decisions.md):

- [Test plates and skipped turns](tasks/test-plates-and-skips.md)

---

## 13. Technical

How the design maps to the Godot project: [Technical overview](gdd/tech/README.md).

| Topic | File |
|---|---|
| Design → code map, folders, signals, recipes | [architecture.md](gdd/tech/architecture.md) |
| Cells and edges, no physics | [grid.md](gdd/tech/grid.md) |
| Input actions | [input-map.md](gdd/tech/input-map.md) |
| Sprites and sounds | [art-pipeline.md](gdd/tech/art-pipeline.md) |
| `project.godot` choices | [project-settings.md](gdd/tech/project-settings.md) |
| Rule tests | [tests.md](gdd/tech/tests.md) |
| Web build | [export.md](gdd/tech/export.md) |

---

## 14. Reference

- [Glossary](gdd/glossary.md): AP, edge, hinge, plate and the rest.
- [Decisions & open questions](gdd/decisions.md)
- [Working on this GDD](gdd/_meta/README.md): Obsidian setup, frontmatter, templates, drift check.
