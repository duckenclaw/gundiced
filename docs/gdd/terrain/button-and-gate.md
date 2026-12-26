---
id: button-and-gate
name: Button & Gate
type: terrain
tags: [gdd/terrain]
aliases: [Button, Gate, Switch]
category: cover
stats:
  size: 58
source:
  size: 'src/entities/obstacle.gd#/texture, ([\d.]+)\)/'
code: [src/entities/gate.gd, src/board/board.gd]
status: prototype
updated: 2026-12-26
---

# Button & Gate

A wall that somebody, or something, can hold open.

## Rules
- A closed gate blocks its cell like [decor](decor.md) and never breaks.
- It is open while anything solid stands on a button of its color: a player, a crate or an explosive barrel.
- There are three colors. One button opens every gate of its color, and any one of several buttons is enough.
- A gate never closes on someone. It waits until its cell is empty.
- An open gate lets shots, throws and crates through.

The picture is a stand-in ([art pipeline](../tech/art-pipeline.md#stand-ins)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `size` | 58 | Longest side of a gate on screen (px) | [obstacle.gd](../../../src/entities/obstacle.gd), literal in the code |

## Where it appears

<!-- gdd:where button-and-gate -->

| Level | Count | Cells (column, row) |
|---|---|---|
| [Corral](../levels/corral.md) | 0 | — |
| [Main Street](../levels/main-street.md) | 0 | — |
| [Saloon](../levels/saloon.md) | 0 | — |

<!-- /gdd -->
