---
id: damage-and-winning
name: Damage & Winning
type: mechanic
tags: [gdd/mechanic]
aliases: [Health, Win condition]
category: core
params:
  player_hp: 1
  crate_hp: 1
  door_hp: 1
  hit_damage: 1
source:
  player_hp: 'src/entities/player.gd#/health\.max_health = ([\d.]+)/'
  crate_hp: 'src/entities/crate.gd#/health\.max_health = ([\d.]+)/'
  door_hp: 'src/entities/door.gd#/health\.max_health = ([\d.]+)/'
  hit_damage: 'src/entities/player.gd#/health\.take_damage\(([\d.]+), null\)/'
code: [src/entities/player.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Damage & Winning

Everything breaks in one hit, players included. The tension is in getting the line, not in wearing someone down.

## Who takes a hit

| Target | On a hit |
|---|---|
| Player | Dies, unless a [shield](../weapons/shield.md) faces the hit |
| [Crate](../terrain/crate.md), [door](../terrain/door.md) | Breaks |
| [Decor](../terrain/decor.md) | Sparks, never breaks |
| [Wall](../terrain/floor-and-walls.md) | Nothing |

## Direction
Every hit travels in a direction, and only a shield facing straight into it helps.

| Hit | Direction |
|---|---|
| Shot | The way it was fired |
| Explosion, on the arms of the `+` | Away from the center |
| Rocket, on the center cell | The way it was fired |
| Grenade, on the center cell | None: can't be blocked |
| Fire | None: can't be blocked |

## Winning
- The last player alive wins. If one explosion takes both, it is a draw.
- Players can kill themselves, with splash, fire or their own grenade.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `player_hp` | 1 | Health of a player | [player.gd](../../../src/entities/player.gd), literal in the code |
| `crate_hp` | 1 | Health of a crate | [crate.gd](../../../src/entities/crate.gd), literal in the code |
| `door_hp` | 1 | Health of a door | [door.gd](../../../src/entities/door.gd), literal in the code |
| `hit_damage` | 1 | Damage of any hit on a player | [player.gd](../../../src/entities/player.gd), literal in the code |
