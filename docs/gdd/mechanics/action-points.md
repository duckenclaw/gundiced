---
id: action-points
name: Action Points
type: mechanic
tags: [gdd/mechanic]
aliases: [AP]
category: core
params:
  action_cost: 1
  die_sides: 6
  bonus_ap: 2
  drain_ap: 1
  average_ap: 3.5
  best_ap: 8
  worst_ap: 0
source:
  action_cost: 'src/board/board.gd#/MUD_COST if _mud\.has\(c\) else (\d+)/'
  die_sides: 'src/match/match.gd#/_turn_base = _dice_rng\.randi_range\(1, (\d+)\)/'
  bonus_ap: src/match/match.gd#BONUS_AP
  drain_ap: src/match/match.gd#DRAIN_AP
  average_ap: '= (1 + die_sides) / 2.0'
  best_ap: '= die_sides + bonus_ap'
  worst_ap: '= 1 - drain_ap'
code: [src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Action Points

Action points (AP) are the only thing a player spends. The roll sets how many; where the last turn ended can change it.

## Rules
- AP = die + bonus − drain, never below zero.
- Only actions that **work** cost AP. Walking into a wall costs nothing.

| Action | Costs AP |
|---|---|
| [Move](movement-and-pushing.md), also when it pushes a crate or a door | yes; more onto [mud](../terrain/mud.md) |
| [Fire or throw](aiming-and-firing.md) | yes |
| Enter or leave aim, change direction | free |
| [Turn the shield](../weapons/shield.md) | free |
| Take a pickup by stepping on it | free, part of the move |
| End turn | free, the rest is lost |

- Ending a turn on a [bonus plate](../terrain/bonus-plate.md) adds AP to that player's next turn. Ending it on a [drain plate](../terrain/drain-plate.md) takes AP from the other player's next turn.
- Neither adds up over several turns: it is used on the very next roll.
- A roll of 1 with a drain is the only way to lose a whole turn.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `action_cost` | 1 | AP one action costs, except walking onto mud | [board.gd](../../../src/board/board.gd), literal in the code |
| `die_sides` | 6 | Most a roll can give | [match.gd](../../../src/match/match.gd), literal in the code |
| `bonus_ap` | 2 | AP a bonus plate adds | [match.gd](../../../src/match/match.gd) `BONUS_AP` |
| `drain_ap` | 1 | AP a drain plate takes | [match.gd](../../../src/match/match.gd) `DRAIN_AP` |
| `average_ap` | 3.5 | Average turn without plates | worked out: `(1 + die_sides) / 2.0` |
| `best_ap` | 8 | Most AP a turn can have | worked out: `die_sides + bonus_ap` |
| `worst_ap` | 0 | Fewest AP a turn can have | worked out: `1 - drain_ap` |

The [HUD](../feel/hud-and-menus.md#ap-row) shows bonus and drained points in their own colors.
