#!/usr/bin/env bash
# Download the community plugins listed in .obsidian/community-plugins.json
# (latest GitHub release: main.js, manifest.json, styles.css) into
# .obsidian/plugins/<id>/. Plugin code is gitignored; this restores it on a
# fresh clone. Re-run to update. Restart Obsidian afterwards.
# Usage: tools/obsidian/install_plugins.sh [plugin-id ...]
set -euo pipefail
cd "$(dirname "$0")/../.."
REGISTRY="https://raw.githubusercontent.com/obsidianmd/obsidian-releases/master/community-plugins.json"

if [ "$#" -gt 0 ]; then ids=("$@"); else
  ids=()
  while IFS= read -r id; do ids+=("$id"); done < <(python3 -c 'import json; print("\n".join(json.load(open(".obsidian/community-plugins.json"))))')
fi

registry="$(curl -fsSL "$REGISTRY")"
for id in "${ids[@]}"; do
  repo="$(printf '%s' "$registry" | python3 -c 'import json,sys; d={p["id"]: p["repo"] for p in json.load(sys.stdin)}; print(d.get(sys.argv[1], ""))' "$id")"
  if [ -z "$repo" ]; then echo "!! $id: not in the community registry"; continue; fi
  dir=".obsidian/plugins/$id"; mkdir -p "$dir"
  base="https://github.com/$repo/releases/latest/download"
  echo "== $id ($repo)"
  for f in main.js manifest.json; do curl -fsSL "$base/$f" -o "$dir/$f"; done
  curl -fsSL "$base/styles.css" -o "$dir/styles.css" 2>/dev/null || rm -f "$dir/styles.css"
done
echo "Done. Restart Obsidian and enable community plugins (Settings → Community plugins)."
