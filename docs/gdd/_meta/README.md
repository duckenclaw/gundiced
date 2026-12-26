---
type: index
category: meta
tags: [gdd/index]
aliases: [Working on this GDD, GDD guide]
updated: 2026-12-26
---

# Working on this GDD

## Open it
Open the **repo root** as an Obsidian vault (it already has `.obsidian/`). Start at [Home](home.md) (bookmarked). Code folders (`src/`, `assets/`, `addons/`…) are excluded from search, graph and quick switcher.

The GDD is plain Markdown with standard `[text](path.md)` links, so it reads the same on GitHub. Keep it that way: Obsidian is set to write Markdown links with relative paths and to fix them when files move.

## Layout

| Path | What |
|---|---|
| `docs/GDD.md` | Hub: pitch, pillars, controls, state; links everything |
| `docs/gdd/<category>/` | One page per mechanic / weapon / piece of terrain / level / feel topic; `README.md` = category index (and folder note) |
| `docs/gdd/tech/` | How it's built in Godot |
| `docs/gdd/glossary.md`, `decisions.md` | Terms; decision log and open questions |
| `docs/gdd/_meta/` | This guide, [Home](home.md), `.base` views, `duel-map.canvas` |
| `docs/gdd/_templates/` | Page templates |
| `docs/gdd/_attachments/` | Images and sketches pasted into pages |
| `docs/tasks/`, `tasks.base` | One page per task, and the board |

## Frontmatter schema

| Key | Type | Notes |
|---|---|---|
| `id` | text | kebab-case, same as the file name |
| `name` | text | Display name |
| `type` | text | `mechanic`, `weapon`, `terrain`, `level`, `feel`, `tech`, `reference`, `index`, `task` |
| `tags` | list | `gdd/<type>`; add free tags if useful |
| `aliases` | list | Other names, so search finds the page |
| `category` | text | Groups pages in the views |
| `params` / `stats` | group | The numbers: `params` for mechanics, feel and tech, `stats` for weapons, terrain and levels |
| `source` | group | Where each number lives in the game, under the same name |
| `scene` / `code` | path | Repo-relative path of the matching `.tscn` / `.gd` |
| `status` | text | `idea` → `prototype` → `polished` → `final` |
| `updated` | date | `YYYY-MM-DD`; bump when the page changes |

## Numbers
**The game is right, the GDD follows.** Change a number in Godot, then refresh the pages:

```bash
godot --headless --path . --script tools/gdd_check.gd -- --write
```

Without `-- --write` it only reports differences, and exits with 1 if there are any. GitHub runs that check on every push. It covers the frontmatter, table rows that start with a `` `key` ``, and the tables between `<!-- gdd:… -->` markers, which are generated from the painted levels and the input map. Don't edit those by hand.

| Number lives in | Write the source as |
|---|---|
| A script constant | `src/match/match.gd#BONUS_AP` |
| An entry in a constant dictionary or array | `src/entities/weapons.gd#DATA.SNIPER.ammo` |
| A constant of an inner class | `src/ui/hud.gd#PlayerPanel.W` |
| The number of entries | `src/match/match.gd#LEVELS.size` |
| Something painted in a level | `src/levels/corral.tscn#level:crates` |
| Project settings | `project.godot#display/window/size/viewport_width` |
| Only a literal in the code | `'src/…/file.gd#/regex with one (group)/'` |
| Nowhere: it follows from others on the page | `'= die_sides + bonus_ap'` |

A source written as a regex is fragile. If the number matters, give it a name in the script instead.

Levels can measure `width`, `height`, `floor`, `spawn_distance`, `crates`, `doors`, `decor`, `pickups` and `plates`.

## Add a page
1. Create the file in the right folder, named `<id>.md`.
2. Templater inserts the folder's template automatically. To insert one by hand: command palette → **Templater: Open insert template modal**.
3. List the numbers with `0` as value and fill in `source`. Run the update command; it writes the real values.
4. Add a row to the category `README.md` table and, if it matters to the overview, to `docs/GDD.md`.

## Theme
**Pixeloid** (`.obsidian/themes/Pixeloid/`): dark `#2e2e2e`, accent `#009b4c`. Needs the *Pixeloid Mono* font installed; it is not committed.

## Plugins

Core plugins in use: **Bases**, **Properties**, **Templates**, **Canvas**, **Bookmarks**, **Outline**, **Backlinks**, **Page preview**, **Graph**.

Community plugins (listed in `.obsidian/community-plugins.json`; code isn't committed). Install them once with:
```bash
tools/obsidian/install_plugins.sh
```
or through Settings → Community plugins → Browse. Then restart Obsidian and turn on community plugins.

| Plugin | Use here | Suggested settings |
|---|---|---|
| **Advanced Tables** | Tab/Enter to navigate and auto-format the many tables | defaults |
| **Linter** | Tidy YAML and tables on save | YAML: *Format tags in YAML* (array), *YAML timestamp* → modified key `updated`, format `YYYY-MM-DD`; *Insert YAML attributes* off |
| **Folder notes** | Clicking a folder opens its `README.md` | Folder note name `README`; hide folder note in explorer |
| **Iconize** | Icons on folders and pages by path | Rules are committed in `data.json`: Lucide icons in the accent colour |
| **Meta Bind** | Inline sliders for frontmatter numbers while tuning, e.g. `` `INPUT[slider(minValue(0), maxValue(1), stepSize(0.01)):params.move_time]` `` | defaults |
| **Excalidraw** | Level sketches in `_attachments/` | Folder `docs/gdd/_attachments` |
| **Kanban** | Optional task board | — |
| **Git** | Pull/commit from inside Obsidian | Auto-backup off (commit by hand); per-user settings aren't committed |

Mermaid diagrams (` ```mermaid `) and GDScript highlighting (` ```gdscript `) work without plugins.

## Godot ↔ Obsidian
- `docs/` has a `.gdignore`, so Godot never imports the GDD; the vault's `.obsidian/` is hidden from Godot because it starts with a dot.
- Link code from pages with repo-relative Markdown links, e.g. `[player.gd](../../../src/player/player.gd)`. Obsidian opens non-Markdown files in the default app.
