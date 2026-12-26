---
id: architecture
name: Architecture
type: tech
tags: [gdd/tech]
aliases: [Code structure, Folder layout]
category: code
status: prototype
updated: 2026-12-26
---

# Architecture

How the design maps onto the Godot project. Read this before adding a weapon, a level or something new on the board.

## Design → code map

```mermaid
flowchart LR
  MENU["MainMenu"] -- "level_path" --> MA["Match<br/>turns and AP"]
  MA -- "builds" --> BO["Board<br/>all grid rules"]
  MA -- "set_controllable" --> P["Player"]
  P -- "action_performed · end_turn_requested · died" --> MA
  P -- "moved · shot" --> MA
  P -- "asks: can I move, what do I hit" --> BO
  BO -- "take_hit" --> P
  MA -- "roll · dismiss" --> DI["DiceRoll"]
  MA -- "AP, banner, hint" --> HU["Hud"]
  P -- "changed" --> HU
  MA -- "last turn" --> GH["TurnGhost"]
  MA -- "on_turn_started" --> HZ["Hazard"]
```

| GDD page | Numbers | Behavior |
|---|---|---|
| [Turns](../mechanics/turn-loop.md), [AP](../mechanics/action-points.md) | [match.gd](../../../src/match/match.gd) | [match.gd](../../../src/match/match.gd) |
| [Movement](../mechanics/movement-and-pushing.md), [aiming](../mechanics/aiming-and-firing.md) | [player.gd](../../../src/entities/player.gd) | [player.gd](../../../src/entities/player.gd) asks, [board.gd](../../../src/board/board.gd) answers |
| [Weapons](../weapons/README.md) | `DATA` in [weapons.gd](../../../src/entities/weapons.gd) | `fire()` in [player.gd](../../../src/entities/player.gd) |
| [Fire and grenades](../mechanics/explosions-and-fire.md) | — | [hazard.gd](../../../src/entities/hazard.gd), `explode()` in [board.gd](../../../src/board/board.gd) |
| [Terrain](../terrain/README.md) | Each script | `src/entities/` |
| [Levels](../levels/README.md) | Painted in each scene | [pieces.gd](../../../src/board/pieces.gd), [board.gd](../../../src/board/board.gd) |
| [Look & feel](../feel/README.md) | Constants and literals | `src/fx/`, `src/ui/` |

**Where a number lives:** every page lists it under `source:`. The game is right, the GDD follows; `tools/gdd_check.gd` compares the two.

## Principles
- **Match owns AP, Player owns actions.** A player reports `action_performed` only when something worked. The match takes the point.
- **Board owns the rules.** Nothing else decides what is free, pushable or hit.
- **Every action goes through `Player.act()`.** Keyboard, gamepads and the other computer reach it through `Match`. The dice are the only luck, so the same calls and rolls always give the same duel.
- **Anything with `take_hit(dir)` can be shot.** `dir` is the way the hit travels; zero can't be blocked.
- **Scenes are thin.** Entities, HUD and dice build their nodes in code.

## Folders

| Path | Contents |
|---|---|
| `src/match/` | Turn loop, AP, camera |
| `src/board/` | Board, the table of pieces, grid math, aim preview, turn replay |
| `src/entities/` | Player, crate, door, decor, pickups, plates, hazards, weapon table |
| `src/levels/` | One scene per level |
| `src/ui/` | Menus, options, HUD, dice |
| `src/fx/` | Effects and sounds |
| `src/net/` | [Online play](../mechanics/online-play.md) |
| `src/globals/` | Settings autoload, who plays with what |
| `addons/` | Shared kits, as git submodules |
| `tests/` | [Rule tests](tests.md) |
| `docs/`, `tools/` | This GDD and tools (ignored by Godot) |

## Autoloads
All but `GameSettings` and `Online` come straight from the `core` kit.

| Name | Used for |
|---|---|
| `SceneManager` | Fades between menu and duel |
| `AudioManager` | Plays sounds |
| `GameSettings` | Saves volume, screen, keys and controls; says when a gamepad comes or goes |
| `Online` | Connects two games and passes on their actions |
| `EventBus` | Told about damage and deaths by the health component; nobody listens |
| `Debug` | Frame rate overlay, F3 |
| `SaveManager`, `Localization` | Not used by the game itself |

## Groups
`occupant` is everything solid that takes a cell (players, crates, decor). `player`, `crate`, `obstacle`, `door`, `pickup`, `special_cell` and `hazard` name each kind. `game_camera` is how effects find the camera to shake.

## Recipes
**New weapon:** add it to `Kind` and `DATA` in [weapons.gd](../../../src/entities/weapons.gd), a branch in `fire()` and, if its preview differs, in `_update_preview()` in [player.gd](../../../src/entities/player.gd). Then put it in the palette (below) and in `PICKUPS` in [pieces.gd](../../../src/board/pieces.gd), and in `TOTALS` in `tools/gdd_check.gd`. Then a page from the weapon template, and a test.

**New action:** do it in [player.gd](../../../src/entities/player.gd) and add it to `act()`, and emit `action_performed` with its cost when it worked.

**Anything random that matters:** roll it with `_dice_rng` in [match.gd](../../../src/match/match.gd), or online duels drift apart. New state goes into `fingerprint()` there.

**New thing on the board:** a script in `src/entities/` with a `cell`. Join `occupant` if it is solid, have `take_hit` if it can be shot. Put it in the palette (below) and build it in `_build_piece()` in [board.gd](../../../src/board/board.gd).

**New piece in the palette:** an entry in `DATA` in [pieces.gd](../../../src/board/pieces.gd) with a free tile, a layer and a letter. Then run [make_palette.gd](../../../tools/make_palette.gd), an import, and make_palette again.

**New level:** see [Levels](../levels/README.md#add-a-level).

## Commands

```bash
godot --path .                                                      # play
godot --headless --path . --import                                  # after adding a class_name
godot --headless --path . --script tests/test_gundiced.gd           # rule tests
godot --headless --path . --script tools/gdd_check.gd               # GDD vs game
godot --headless --path . --script tools/gdd_check.gd -- --write    # update the GDD's numbers and tables
```
