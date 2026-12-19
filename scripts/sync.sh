#!/usr/bin/env bash
# Install all skills into Claude Code, rebuild the README index, commit and push.
# Usage: scripts/sync.sh ["commit message"]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$ROOT/skills"
TARGET="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
README="$ROOT/README.md"
SOURCES="$ROOT/sources.tsv"
MSG="${1:-Sync skills collection}"

mkdir -p "$TARGET"

# 1. Install: symlink every skill folder that has a SKILL.md
installed=0
for dir in "$SKILLS_DIR"/*/; do
  [ -f "$dir/SKILL.md" ] || continue
  name="$(basename "$dir")"
  link="$TARGET/$name"
  if [ -L "$link" ] || [ ! -e "$link" ]; then
    ln -sfn "${dir%/}" "$link"
    installed=$((installed+1))
  else
    echo "SKIP $name: $link exists and is not a symlink (remove it to let the collection manage it)"
  fi
done

# Remove dangling links that point into this collection
for link in "$TARGET"/*; do
  [ -L "$link" ] || continue
  dest="$(readlink "$link")"
  case "$dest" in "$SKILLS_DIR"/*) [ -e "$dest" ] || { rm "$link"; echo "Removed stale link $(basename "$link")"; } ;; esac
done

# 2. Rebuild the index between the markers in README.md
frontmatter() { # $1=file $2=key ; prints value, joins folded/multiline values
  awk -v key="$2" '
    NR==1 && $0!="---" {exit}
    NR>1 && $0=="---" {exit}
    NR>1 {
      if (grab) { if ($0 ~ /^[ \t]+/) { sub(/^[ \t]+/,""); val=val" "$0; next } else grab=0 }
      if (index($0, key":")==1) {
        v=substr($0, length(key)+2); sub(/^[ \t]+/,"",v)
        if (v ~ /^[>|][-+]?$/) { val=""; grab=1 } else { val=v }
      }
    }
    END { gsub(/^["\x27]|["\x27]$/,"",val); sub(/^ /,"",val); print val }' "$1"
}

lookup() { # $1=name $2=column (2=source 3=added 4=notes)
  [ -f "$SOURCES" ] && awk -F'\t' -v n="$1" -v c="$2" 'NR>1 && $1==n {print $c; exit}' "$SOURCES"
}

TABLE="$(mktemp)"
{
  echo "| Skill | What it does | Source | Added | Notes |"
  echo "|---|---|---|---|---|"
  for dir in "$SKILLS_DIR"/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    name="$(basename "$dir")"
    desc="$(frontmatter "$dir/SKILL.md" description | tr '|' '/' )"
    src="$(lookup "$name" 2)"; added="$(lookup "$name" 3)"; notes="$(lookup "$name" 4)"
    [ -n "$src" ] && src="[link]($src)"
    echo "| [\`$name\`](skills/$name/SKILL.md) | $desc | $src | $added | $notes |"
  done
} > "$TABLE"
COUNT=$(( $(wc -l < "$TABLE") - 2 ))

awk -v table="$TABLE" -v count="$COUNT" '
  /<!-- INDEX:START -->/ { print; print ""; print "**" count (count == 1 ? " skill" : " skills") "** in the collection."; print ""; while ((getline l < table) > 0) print l; print ""; skip=1; next }
  /<!-- INDEX:END -->/ { skip=0 }
  !skip { print }' "$README" > "$README.tmp" && mv "$README.tmp" "$README"
rm -f "$TABLE"

echo "Installed/linked: $installed skill(s) into $TARGET"
echo "Index rebuilt: $COUNT skill(s)"

# 3. Commit and push
cd "$ROOT"
git add -A
if git diff --cached --quiet; then
  echo "Nothing to commit."
else
  git commit -q -m "$MSG"
  echo "Committed: $MSG"
fi
git push -q origin HEAD && echo "Pushed to $(git remote get-url origin)"
