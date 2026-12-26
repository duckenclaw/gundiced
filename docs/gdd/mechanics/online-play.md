---
id: online-play
name: Online Play
type: mechanic
tags: [gdd/mechanic]
aliases: [Online, Host, Join, Multiplayer]
category: core
params:
  port: 24610
  join_timeout: 8
  silence: 10000
source:
  port: src/net/online.gd#PORT
  join_timeout: src/net/online.gd#JOIN_TIMEOUT
  silence: src/net/online.gd#SILENCE
code: [src/net/online.gd, src/ui/online_panel.gd, src/match/match.gd]
status: prototype
updated: 2026-12-26
---

# Online Play

The same duel, with the other player at another computer. The [turns](turn-loop.md) and rules don't change.

## Rules
- One player hosts and is player 1. The other joins by typing the host's address and is player 2.
- The host picks the level, and can pick another one later without losing the other player.
- Each plays with whatever they have: keyboard or any gamepad. Out of turn it does nothing.
- A rematch starts when both have asked for it.
- If a player leaves or the connection is lost, the duel stops with no winner.
- Opening the menu doesn't stop the other player.
- There is no time limit for a turn ([Q16](../decisions.md)).

## Reaching each other
- In the same network, the address the host sees is enough.
- Over the internet, the joining player needs the host's public address, and the host's router has to pass the port on. Steam invites will avoid that ([decisions](../decisions.md)).
- Browsers can't do either, so the web build has no online play.

## How it works
- Both games run the whole duel. The host sends the level and the seed of the dice; after that only [actions](../tech/architecture.md#principles) travel.
- Every action carries a check of the sender's board. If the boards differ, both games stop the duel and say so.
- A game with other levels, weapons or numbers is refused when it joins.
- [online.gd](../../../src/net/online.gd) knows addresses only in `host()` and `join()`. Another kind of connection fits in there.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `port` | 24610 | UDP port the host listens on | [online.gd](../../../src/net/online.gd) `PORT` |
| `join_timeout` | 8 | How long joining tries (s) | [online.gd](../../../src/net/online.gd) `JOIN_TIMEOUT` |
| `silence` | 10000 | Longest silence before a player counts as gone; about (ms) | [online.gd](../../../src/net/online.gd) `SILENCE` |
