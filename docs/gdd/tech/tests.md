---
id: tests
name: Tests
type: tech
tags: [gdd/tech]
aliases: [CI]
category: code
code: [tests/test_gundiced.gd]
status: prototype
updated: 2026-12-26
---

# Tests

[test_gundiced.gd](../../../tests/test_gundiced.gd) plays small made-up boards without a window and checks the [mechanics](../mechanics/README.md). GitHub runs it on every push, together with the GDD check.

| Covered | Not covered |
|---|---|
| Every level: spawns, footprint, pickups | Plates |
| Moving, pushing, blocked moves cost nothing | Turning the shield by keyboard |
| Doors: both directions, both hinges, refusals | Ties, skipped turns, draws |
| Every weapon, shield blocks, fallback to the revolver | Menu, HUD and effects |
| Who plays with what, sticks, acting out of turn | Changing keys in the options |
| Mud, rails, explosive barrels, buttons and gates | |
| A real turn: roll, one move, end turn, replay | |

```bash
godot --headless --path . --script tests/test_gundiced.gd
```
