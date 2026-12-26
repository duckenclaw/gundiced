---
type: task
status: todo
priority: 3
area: code
updated: 2026-12-26
---

# Test plates and skipped turns

The [rule tests](../gdd/tech/tests.md) never end a turn on a [bonus](../gdd/terrain/bonus-plate.md) or [drain plate](../gdd/terrain/drain-plate.md), so the AP rules around them are untested.

## Done when
- [ ] bonus and drain change the right player's next turn, once
- [ ] a roll of 1 with a drain skips the turn
