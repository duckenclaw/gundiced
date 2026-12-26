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
| Q3 | Options screen? | Volumes and keys can be saved, but nothing in the game changes them. The README says keys can be rebound. |
| Q4 | Should a throw be able to land on the thrower by default? | With a blocked cell ahead, aim starts on the own cell, and a molotov there kills. See [Throwing](mechanics/aiming-and-firing.md#throwing). |
| Q5 | Music? | The mixer has a Music channel, nothing plays on it. See [Audio](feel/audio.md). |
| Q6 | Should Menu ask first during a duel? | One press leaves and the duel is lost. See [Turn loop](mechanics/turn-loop.md). |
| Q7 | Platforms besides web? Gamepad or touch? | One web preset, keyboard only. See [Export](tech/export.md). |
| Q8 | More than two players? | The turn code and layouts allow up to four, but there are two characters and every level has two spawns. |
| Q9 | Audience, references and pillars | The pillars in the [hub](../GDD.md#1-pitch) were read from the design, not chosen by the author. |

## Decisions

Older entries come from the commit history; reasons are only given where they are written down there.

| Date | Decision | Why |
|---|---|---|
| 2026-12-26 | GDD split into one file per mechanic, weapon, piece of terrain and level; every number names its source | Easier to edit and query; `tools/gdd_check.gd` catches drift |
| 2026-11-14 | Web export | |
| 2026-11-08 | Doors hang on a corner and block only the edge they lie on | See [Door](terrain/door.md) |
| 2026-11-08 | Turns can be ended early; the next one opens with a replay | See [Turn replay](feel/turn-replay.md) |
| 2026-11-08 | Characters without guns, weapon drawn in the hand | See [Gunslingers](feel/gunslingers.md) |
| 2026-11-08 | Rebuilt from the *dice-gunmen* prototype as a pure 2D game on one grid | See [Grid](tech/grid.md) |
