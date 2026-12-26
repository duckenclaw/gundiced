<!-- brand:top -->
![Gundiced: Roll for actions. One hit ends it.](.github/banner.png)

![Godot 4.8](https://img.shields.io/badge/Godot-4.8-009b4c?labelColor=2e2e2e&logo=godotengine&logoColor=white) ![language GDScript](https://img.shields.io/badge/language-GDScript-009b4c?labelColor=2e2e2e) ![license MIT](https://img.shields.io/badge/license-MIT-009b4c?labelColor=2e2e2e)

**[Play in the browser](https://sen.duckenclaw.eu/portfolio/gundiced)**
<!-- /brand:top -->

# Gundiced

A turn-based grid duel for two, made in **Godot 4**. Two robot gunslingers face off;
a D6 roll each turn decides how many actions you get. Walls, pushable crates, swinging
doors, rails and gates make every turn a small puzzle.

Built on the shared **[godot-game-kit](https://github.com/duckenclaw/godot-game-kit)**
addons (`core`, `settings_kit`, `components_kit`), starting from the
[top-down template](https://github.com/duckenclaw/topdown-godot-template) with all of
its 3D world stripped out: this is a pure 2D game.

## Install

The kits under `addons/` are git submodules:

```bash
git clone --recurse-submodules https://github.com/duckenclaw/gundiced
```

Open in Godot 4.8+ and press F5.

## Game rules

### Setup
- 2 players spawn at opposite ends of the level.
- Each player has 1 HP. One clean hit ends the duel.
- A contested D6 roll decides who acts first (re-rolled on a tie).

### Turn structure
1. **Roll**: the active player rolls a D6 for that many Action Points (AP). The
   die is drawn in the player's colour.
2. **Intermission**: a "PLAYER N TURN" banner, then the die flies into your AP bar.
3. **Active turn**: spend AP on actions until it reaches 0, or press **Enter** to
   pass early. While you aim, the AP pip the shot will spend blinks.
4. **Hand-off**: control passes to the next player. While they roll, the board
   replays your turn in your colour: footprints along your path and your shot lines.

### Actions

| Action | AP | Notes |
|---|---|---|
| Move (1 cell) | 1 | Cardinal directions only. Failed moves cost nothing. |
| Push a crate | 1 | Walking into a crate pushes it (and any chain behind it) one cell. |
| Push a door | 1 | Walking across the edge a door lies on swings it 90° around its hinge. |
| Enter aim mode | 0 | Shows the shot line, the cell it hits and any blast area. |
| Change aim direction | 0 | Movement keys rotate the aim (or move the throw target). |
| Fire | 1 | Damage lands on the first thing in line. |
| Turn your shield | 0 | Only if you carry one. |
| Pick up | 0 | Step onto a pickup to take it. |
| End turn | 0 | Forfeit the AP you have left. |

### Weapons

Everyone starts with an endless **revolver**. Pickups swap in a special weapon with
limited ammo; when it runs dry you fall back to the revolver.

| Weapon | Ammo | Effect |
|---|---|---|
| Revolver | ∞ | First thing in line takes 1 damage. |
| Sniper | 2 | Pierces crates and doors (damaging them) until it hits a player or wall. |
| RPG | 1 | Explodes in a `+` where it hits. The splash can catch you too. |
| Molotov | 1 | Thrown. Sets a `+` on fire; standing in it or walking in kills. Burns out at the start of your next turn. |
| Grenade | 1 | Thrown. Explodes in a `+` at the start of your next turn. |
| Shotgun | 2 | Three cells wide, two deep. Each line stops at the first thing it meets. |
| Lasso | 2 | Pulls the first player or crate within five cells up to you. |
| **Shield** | 1 save | Directional. Absorbs one shot or explosion coming from the side it faces, then breaks. Fire and a grenade on your own cell can't be blocked. Press **Q** to turn it (free). |

### Terrain
- **Floor**: the only cells you can stand on.
- **Walls** and **decor** (barrels, cacti, rocks, hay, troughs): block movement
  and shots. Indestructible.
- **Crates**: 1 HP cover that blocks shots and can be pushed in chains. A push fails
  (and you stay put) if the back of the chain hits a wall, decor, a player, a door
  or the edge of the floor.
- **Doors**: 1 HP, one cell long, hinged on a grid corner. A door always lies on
  exactly one cell edge and blocks only that edge, for movement and for shots.
  Closed, it sits between its two cells. Walking across it pushes it a quarter turn
  around the hinge in the direction you walk, so it ends up lying on the hinge-side
  edge of the cell you entered and the doorway is clear. Pushing it again from
  the far side swings it back closed; a push that would take it past ±90° from
  closed is refused (and costs nothing). Crates can't be pushed through a door.
- **Mud**: costs 2 AP to walk onto.
- **Mine-cart rails**: carry whatever stands on them one cell at the start of every turn.
- **Explosive barrels**: pushed like crates; blow up in a `+` when hit, and set each other off.
- **Buttons and gates**: a gate is open while something stands on a button of its color.
- **Plates**: end your turn on a gold `+` plate for +2 AP next turn, or on a red `−`
  plate to drain 1 AP from the next player.

### Win condition
Last gunslinger standing wins.

## Controls

| Keyboard | Gamepad | Action |
|---|---|---|
| `W` / `↑`, `S` / `↓`, `A` / `←`, `D` / `→` | D-pad / left stick | Move / aim |
| `Space` / `Z` | A | Shoot (enter aim, then fire) |
| `Q` / `X` | X | Turn shield |
| `E` / `Backspace` | B | Cancel aim |
| `Enter` / `F` | Y | End turn |
| `R` | Back | Rematch (after a win) |
| `Esc` | Start | Menu |

With two gamepads, or a gamepad and the keyboard, each player has their own controls.
Without a gamepad both share the keyboard, turn by turn. Every key and button can be
changed in the options, which use the Settings Kit's rebind rows.

## Online

One player picks **Play online → Host a duel**, the other types the address shown there.
In the same network that is all; over the internet the host's router has to forward UDP
port 24610. Both games run the same duel from one dice seed and only send actions,
each with a checksum of the board. The web build has local play only.

## Making levels

A level is a scene whose root uses [`src/board/board.gd`](src/board/board.gd). Levels
are painted in the editor: duplicate `src/levels/templates/blank.tscn`, select one of its layers
and pick pieces from the TileMap panel. **F6** plays a duel on the open level, and
`src/levels/templates/showcase.tscn` shows every piece.

![The palette: floors, spawns, cover, pickups, plates and doors](assets/tiles/palette.png)

Then add it to `Match.LEVELS` in [`src/match/match.gd`](src/match/match.gd).

## Project layout

- `src/board/`: `Board` (all grid rules), `Pieces` (what a level can be painted with), `Grid`, `AimOverlay`.
- `src/entities/`: `Player`, `Crate`, `Door`, `Obstacle`, `Pickup`, `SpecialCell`,
  `Hazard`, the `Weapons` table.
- `src/match/`: the turn loop, AP and camera.
- `src/net/`: online duels.
- `src/ui/`: menus, options, HUD and the dice roll animation.
- `src/fx/`: projectiles, particles, popups, screen shake, SFX routing.
- `tests/test_gundiced.gd`: headless rule tests, run in CI.
- `tests/test_online.gd`: two copies of the game playing each other, run in CI.
- `tools/make_palette.gd`: makes the level palette from the table in `src/board/pieces.gd`.
- `tools/placeholder_art.py`: draws stand-in pictures for pieces without final art.
- `tools/synth_sfx.py`: regenerates the synthesized sound effects (`python3 tools/synth_sfx.py`).
- `tools/pixelsnap.py`: snaps soft or AI-made pixel art onto its true pixel grid
  (`python3 tools/pixelsnap.py in.png out.png [--key] [--scale 2]`).

```bash
godot --headless --path . --import
godot --headless --path . --script tests/test_gundiced.gd
godot --headless --path . --script tests/test_online.gd
```

## Design document

The design lives in [`docs/GDD.md`](docs/GDD.md), an Obsidian vault with one page per mechanic, weapon,
piece of terrain and level. Every number on those pages names its source in the game; after changing
one, update the pages (CI checks them):

```bash
godot --headless --path . --script tools/gdd_check.gd -- --write
```

## Credits

Character, weapon art and the step/shot/pickup sounds come from the original
*dice-gunmen* prototype. The characters were edited with Higgsfield (GPT Image) to
empty their hands so the held weapon is drawn separately. Tiles and props were
generated with Higgsfield using the characters as a style reference, and all
sprites were snapped to their pixel grid with `tools/pixelsnap.py`. The other sound
effects are synthesized by `tools/synth_sfx.py`.

<!-- brand:end -->
---

<a href="https://sen.duckenclaw.eu"><img src=".github/duckclaw-icon.png" width="40" alt="DuckenClaw"></a>

Made by [DuckenClaw](https://sen.duckenclaw.eu), game developer and designer. More projects in my [portfolio](https://sen.duckenclaw.eu/portfolio).
<!-- /brand:end -->
