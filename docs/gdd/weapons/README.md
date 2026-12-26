---
type: index
tags: [gdd/index]
category: weapons
updated: 2026-12-26
---

# Weapons

| Weapon | Category | In short |
|---|---|---|
| [Revolver](revolver.md) | Shot | Always there, never empty |
| [Sniper](sniper.md) | Shot | Goes through crates and doors |
| [RPG](rpg.md) | Shot | Explodes where it lands |
| [Molotov](molotov.md) | Thrown | Closes a `+` with fire for a turn |
| [Grenade](grenade.md) | Thrown | Explodes a turn later |
| [Shotgun](shotgun.md) | Shot | Three cells wide, close up |
| [Lasso](lasso.md) | Gear | Pulls a player or crate closer |
| [Shield](shield.md) | Gear | Blocks one hit from the front |

## Shared rules
- Every player starts with a revolver. A player holds **one** weapon, plus a shield.
- A special weapon has a few shots. When the last is used, the revolver is back.
- Taking a weapon replaces the one in hand, and its remaining shots are lost. Taking the same one refills it.
- Firing costs [AP](../mechanics/action-points.md); aiming is free. See [Aiming & firing](../mechanics/aiming-and-firing.md).

## Pickups
Everything but the revolver lies on the board at the start of a duel.

- Stepping on it takes it. Pickups never come back.
- A shield stays on the floor if the player already has one.
- Pickups don't block movement, shots or crates. A crate can cover one.
- They bob over a yellow glow, with a dark outline so thin guns stand out.

Code: [weapons.gd](../../../src/entities/weapons.gd), [pickup.gd](../../../src/entities/pickup.gd).

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Weapons (Obsidian Bases)](../_meta/weapons.base)
