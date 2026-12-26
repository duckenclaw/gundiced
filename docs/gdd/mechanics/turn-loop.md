---
id: turn-loop
name: Turn Loop
type: mechanic
tags: [gdd/mechanic]
aliases: [Turns, Turn structure]
category: core
params:
  players: 2
  die_sides: 6
  tie_pause: 0.9
  grenade_pause: 0.8
  skip_pause: 1
  hand_over: 0.35
  result_delay: 0.9
source:
  players: src/match/match.gd#PLAYERS.size
  die_sides: 'src/match/match.gd#/_turn_base = _dice_rng\.randi_range\(1, (\d+)\)/'
  tie_pause: 'src/match/match.gd#/ROLL AGAIN.*?create_timer\(([\d.]+)\)/'
  grenade_pause: 'src/match/match.gd#/if exploded:\s*await get_tree\(\)\.create_timer\(([\d.]+)\)/'
  skip_pause: 'src/match/match.gd#/SKIPPED.*?create_timer\(([\d.]+)\)/'
  hand_over: 'src/match/match.gd#/phase = Phase\.ROLLING\s+await get_tree\(\)\.create_timer\(([\d.]+)\)/'
  result_delay: 'src/match/match.gd#/func _on_died.*?create_timer\(([\d.]+)\)/'
code: [src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Turn Loop

Two players take turns. A die decides how much each turn is worth, so every plan has to survive a bad roll.

```mermaid
stateDiagram-v2
  [*] --> Contest: match starts
  Contest --> Contest: tie
  Contest --> TurnStart: highest roll goes first
  TurnStart --> Over: own grenade ends the duel
  TurnStart --> Roll
  Roll --> Active: 1 AP or more
  Roll --> HandOver: 0 AP, turn skipped
  Active --> HandOver: AP spent, or End turn
  Active --> Over: someone dies
  HandOver --> TurnStart: next player
  Over --> Contest: Rematch
```

## Rules
1. **Contest.** Both players roll a die at once. The highest acts first; a tie is rolled again.
2. **Turn start.** The active player's [grenade](../weapons/grenade.md) goes off and their [fire](../weapons/molotov.md) burns out, then [rails](../terrain/rail.md) carry what stands on them, before they roll. The board [replays](../feel/turn-replay.md) what the other player just did.
3. **Roll.** One die, plus or minus any [plates](../terrain/README.md), becomes this turn's [action points](action-points.md). With none left, the turn is skipped.
4. **Active.** The player acts until the points run out or they press End turn. Unspent points are lost.
5. **Hand over.** If the player stands on a plate, it takes effect. Then the next player starts.

- End turn doesn't work while aiming or turning the shield; leave that first.
- A skipped turn still counts for hazards and for the plate underfoot.
- Rematch only works after the duel is decided. Menu works at any time, and asks before leaving.

## Controls
The turns are the same in every case; only who holds what differs. Keys: [hub](../../GDD.md#4-controls).

| Connected | Player 1 | Player 2 |
|---|---|---|
| No gamepad | keyboard, shared | keyboard, shared |
| One gamepad | keyboard | gamepad |
| Two or more | first gamepad | second gamepad |

- With their own controls, a player can only act in their own turn. Both can open the menu.
- When they share, the menu and the start of the duel say so.
- A gamepad that is connected or lost during a duel counts at once. Whoever has one keeps it.
- [Options](../feel/hud-and-menus.md#options) can swap the two, or make them share anyway.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `players` | 2 | Players in a duel | [match.gd](../../../src/match/match.gd) `PLAYERS.size` |
| `die_sides` | 6 | Sides of the die | [match.gd](../../../src/match/match.gd), literal in the code |
| `tie_pause` | 0.9 | Wait before a tie is rolled again (s) | [match.gd](../../../src/match/match.gd), literal in the code |
| `grenade_pause` | 0.8 | Wait after a grenade, before the roll (s) | [match.gd](../../../src/match/match.gd), literal in the code |
| `skip_pause` | 1 | How long a skipped turn is shown (s) | [match.gd](../../../src/match/match.gd), literal in the code |
| `hand_over` | 0.35 | Wait after the last action (s) | [match.gd](../../../src/match/match.gd), literal in the code |
| `result_delay` | 0.9 | Wait between a death and the result (s) | [match.gd](../../../src/match/match.gd), literal in the code |
