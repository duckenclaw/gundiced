---
id: project-settings
name: Project Settings
type: tech
tags: [gdd/tech]
aliases: [project.godot]
category: engine
params:
  viewport_width: 1280
  viewport_height: 720
source:
  viewport_width: project.godot#display/window/size/viewport_width
  viewport_height: project.godot#display/window/size/viewport_height
status: prototype
updated: 2026-12-26
---

# Project Settings

What's set in `project.godot` and why.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `viewport_width` | 1280 | Width the interface is designed for (px) | [project.godot](../../../project.godot) `display/window/size/viewport_width` |
| `viewport_height` | 720 | Height the interface is designed for (px) | [project.godot](../../../project.godot) `display/window/size/viewport_height` |

| Setting | Value | Why |
|---|---|---|
| `run/main_scene` | `src/ui/main_menu.tscn` | Start in the menu |
| `window/stretch/mode`, `aspect` | `canvas_items`, `expand` | Sharp at any size; the camera fits the board itself |
| `default_texture_filter` | Linear with mipmaps | Pixel art is shown smaller than drawn; see [Art pipeline](art-pipeline.md) |
| `rendering_method` | `gl_compatibility`, also on mobile | Needed for web |
| `[input]` | Ten actions | See [Input map](input-map.md) |
| `[autoload]` | Seven | See [Architecture](architecture.md#autoloads) |

Needs Godot 4.8 or newer.
