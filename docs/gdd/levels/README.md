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

## Pieces
Levels are painted in the Godot editor. Each kind of piece has its own layer, so a door can share a cell with a crate.

<!-- gdd:pieces all -->

| Layer | Pieces, with their letter on the maps |
|---|---|
| Floor | planks `.`, sand `,`, wall `#` |
| Marks | bonus-plate `+`, drain-plate `-`, mud `m`, rail-right `>`, rail-down `v`, rail-left `<`, rail-up `^`, button-red `x`, button-green `y`, button-purple `z` |
| Things | spawn-1 `1`, spawn-2 `2`, crate `B`, barrel `b`, cactus `c`, rock `r`, hay `h`, trough `t`, explosive-barrel `K`, sniper `S`, rpg `R`, molotov `M`, grenade `G`, shield `D`, shotgun `F`, lasso `L`, gate-red `X`, gate-green `Y`, gate-purple `Z` |
| Doors | door-left-top `\|`, door-left-bottom `!`, door-top-left `_`, door-top-right `~` |

<!-- /gdd -->

A door is named after the edge of the cell it lies on and the end it hangs from. Doors, crates, plates, pickups and spawns need floor under them. An empty cell is void.

A button opens the gates of its color. Everything at once is in `src/levels/templates/showcase.tscn`, which is for trying pieces out and not in the menu.

## Add a level
1. Duplicate `src/levels/templates/blank.tscn` into `src/levels/`, rename it and set `level_name`.
2. Open it, select a layer (`Floor`, `Marks`, `Things` or `Doors`) and pick a piece in the **TileMap** panel at the bottom. Left mouse paints, right mouse erases. The yellow triangle in the scene tree warns about missing spawns and things without floor.
3. Press **F6** to play a duel on the open level.
4. When it is good, add it to `LEVELS` in [match.gd](../../../src/match/match.gd). The menu makes a button for it.
5. It needs both spawns and at least two pickups; the [tests](../tech/tests.md) check that for every level in the list.
6. Make a page from the level template and run the [update command](../_meta/README.md#numbers). Maps and tables fill themselves in.

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Levels (Obsidian Bases)](../_meta/levels.base)
