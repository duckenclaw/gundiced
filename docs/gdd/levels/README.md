---
type: index
tags: [gdd/index]
category: levels
updated: 2026-12-26
---

# Levels

The player picks one in the [menu](../feel/hud-and-menus.md#menu). All have the same size and two spawns in opposite corners.

| Level | In short |
|---|---|
| [Saloon](saloon.md) | Rooms, doors and tight corners |
| [Main Street](main-street.md) | Open ground, scattered cover |
| [Corral](corral.md) | Four pens around a crate yard |

## Layout characters
A level is one text field, `layout`, on a [Board](../tech/architecture.md). The editor shows the result live.

| Character | Meaning |
|---|---|
| `#` | [Wall](../terrain/floor-and-walls.md) |
| `.` `,` | Plank floor, sand floor |
| space | Void |
| `1` `2` | Spawns |
| `B` | [Crate](../terrain/crate.md) |
| `b` `c` `r` `h` `t` | [Decor](../terrain/decor.md): barrel, cactus, rock, hay, trough |
| `+` `-` | [Bonus plate](../terrain/bonus-plate.md), [drain plate](../terrain/drain-plate.md) |
| `S` `R` `M` `G` `D` | [Pickups](../weapons/README.md#pickups): sniper, RPG, molotov, grenade, shield |
| `\|` `!` | [Door](../terrain/door.md) on the cell's left edge, hinge at the top / bottom |
| `_` `~` | Door on the cell's top edge, hinge at the left / right |

Things stand on the level's `default_floor`.

## Add a level
1. Duplicate a scene in `src/levels/`, rename it and set `level_name`, `default_floor` and `layout`.
2. Add it to `LEVELS` in [match.gd](../../../src/match/match.gd). The menu makes a button for it.
3. Give it two spawns on floor and at least two pickups; the [tests](../tech/tests.md) check that for every level in the list.
4. Make a page from the level template and run the [update command](../_meta/README.md#numbers). Maps and tables fill themselves in.

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Levels (Obsidian Bases)](../_meta/levels.base)
