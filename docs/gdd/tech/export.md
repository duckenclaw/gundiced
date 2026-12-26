---
id: export
name: Export
type: tech
tags: [gdd/tech]
aliases: [Build, Platforms]
category: engine
status: prototype
updated: 2026-12-26
---

# Export

| Preset | Output | State |
|---|---|---|
| **Web** | `builds/web/index.html` | The only target so far ([Q7](../decisions.md)) |

- Threads are off, so any static host works without special headers.
- Online play is left out of the web build; browsers can't open or reach a port.
- In a browser, the Quit button in the menu only stops the game; the page stays open.
- `docs/` and `tools/` have a `.gdignore`, and `.obsidian/` is hidden from Godot, so none of the GDD is exported.

```bash
godot --headless --path . --export-release Web builds/web/index.html
```
