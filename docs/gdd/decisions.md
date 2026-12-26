---
id: decisions
name: Decisions & Open Questions
type: reference
tags: [gdd/reference]
aliases: [Decision log, Open questions]
updated: 2026-12-26
---

# Decisions & Open Questions

Newest first. When a question is settled, move it to *Decisions* with the date and the reason.

## Open questions

| # | Question | Notes |
|---|---|---|
| Q1 | Where should the drain plate appear? | It works, but no level has one. See [Drain plate](terrain/drain-plate.md). |
| Q2 | Is camping on a bonus plate fine? | It pays every turn, even when the turn is ended at once. See [Bonus plate](terrain/bonus-plate.md). |
| Q4 | Should a throw be able to land on the thrower by default? | With a blocked cell ahead, aim starts on the own cell, and a molotov there kills. See [Throwing](mechanics/aiming-and-firing.md#throwing). |
| Q5 | Music? | The mixer has a Music channel, nothing plays on it. See [Audio](feel/audio.md). |
| Q7 | Touch controls? | Desktop and gamepads are decided. See [Export](tech/export.md). |
| Q8 | More than two players? | The turn code allows more, but there are two characters and every level has two spawns. |
| Q9 | Audience, references and pillars | The pillars in the [hub](../GDD.md#1-pitch) were read from the design, not chosen by the author. |
| Q10 | Mud with 1 AP left: refuse the move, as now, or let the player in for what they have? | See [Mud](terrain/mud.md). |
| Q11 | Rails run at the start of every turn, so twice a round. Too fast? | See [Mine-cart rail](terrain/rail.md). |
| Q12 | Should a shield stop the lasso? | It doesn't now, since nothing is damaged. See [Lasso](weapons/lasso.md). |
| Q13 | Should fire set off explosive barrels? | It doesn't now, as it doesn't harm crates. See [Explosive barrel](terrain/explosive-barrel.md). |
| Q14 | Numbers of the shotgun and lasso | First guesses, not tried by two people yet. |
| Q15 | With one gamepad, who gets it? | Player 2 for now; the options can swap. See [Turn loop](mechanics/turn-loop.md#controls). |
| Q16 | A time limit for turns online? | None now: a player who walks away stops the duel. See [Online play](mechanics/online-play.md). |

## Decisions

Older entries come from the commit history; reasons are only given where they are written down there.

| Date | Decision | Why |
|---|---|---|
| 2026-12-26 | Options screen, for sound, screen, controls and keys (was Q3) | Came with gamepads |
| 2026-12-26 | Menu asks before leaving a duel (was Q6) | It holds the options now, and a gamepad's Start is easy to hit |
| 2026-12-26 | Levels are painted in the Godot editor instead of typed as text | Easier to design by hand, and room for many more pieces. See [Levels](levels/README.md#pieces) |
| 2026-12-26 | Always two people; no computer opponent | The game is a duel between people |
| 2026-12-26 | Same turns in every mode. With two gamepads, or a keyboard and a gamepad, each player has their own controls; otherwise they share the keyboard and the game says so | One set of rules to design levels for |
| 2026-12-26 | Online: one player hosts, the other joins by Steam invite or by address. Address is built, Steam not yet | No server to run. Neither works in a browser, so the web build stays local |
| 2026-12-26 | First new pieces: shotgun, lasso, mud, mine-cart rails, explosive barrel, button and gate | Each one changes how a level is designed |
| 2026-12-26 | More weapons, ground and obstacles, as a kit for designing levels | The author designs the levels |
| 2026-12-26 | GDD split into one file per mechanic, weapon, piece of terrain and level; every number names its source | Easier to edit and query; `tools/gdd_check.gd` catches drift |
| 2026-11-14 | Web export | |
| 2026-11-08 | Doors hang on a corner and block only the edge they lie on | See [Door](terrain/door.md) |
| 2026-11-08 | Turns can be ended early; the next one opens with a replay | See [Turn replay](feel/turn-replay.md) |
| 2026-11-08 | Characters without guns, weapon drawn in the hand | See [Gunslingers](feel/gunslingers.md) |
| 2026-11-08 | Rebuilt from the *dice-gunmen* prototype as a pure 2D game on one grid | See [Grid](tech/grid.md) |
