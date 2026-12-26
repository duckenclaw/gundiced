---
id: art-pipeline
name: Art Pipeline
type: tech
tags: [gdd/tech]
aliases: [Assets, Sprites]
category: art
status: prototype
updated: 2026-12-26
---

# Art Pipeline

## Sprites
1. Characters, weapons and some sounds come from the original *dice-gunmen* prototype. Tiles and props were made with an image generator in the same style.
2. [pixelsnap.py](../../../tools/pixelsnap.py) finds the true pixel grid of a picture and redraws it with even, sharp pixels.
3. Sprites are drawn smaller than they are, so they are imported with mipmaps and the project filters textures smoothly.

- Characters have **empty hands**. The gun is drawn on top.
- Player 2 is drawn facing left (`faces_left` in `PLAYERS`, [match.gd](../../../src/match/match.gd)).
- Floor and wall pictures cover several cells; see [Board look](../feel/board-look.md#tuning).

## Stand-ins
[placeholder_art.py](../../../tools/placeholder_art.py) draws simple pictures for new pieces, so they can be tried in a level first. To replace one, save the real picture in `assets/` under the same name, remove it from the script, and run [make_palette.gd](../../../tools/make_palette.gd).

Still stand-ins: shotgun, lasso, mud, rail, explosive barrel, buttons and gates.

## Sounds
[synth_sfx.py](../../../tools/synth_sfx.py) writes most of the [sounds](../feel/audio.md). It always gives the same result.

```bash
python3 tools/pixelsnap.py in.png out.png [--key] [--scale 2]
python3 tools/synth_sfx.py
```
