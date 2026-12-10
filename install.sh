#!/usr/bin/env sh
set -eu

repo=$(cd "$(dirname "$0")" && pwd)
dir=$HOME/.gotchas
while getopts d: opt; do
  case $opt in
    d) dir=$OPTARG ;;
    *) echo "usage: install.sh [-d gotchas-dir] [claude] [codex] [pi]" >&2; exit 1 ;;
  esac
done
shift $((OPTIND - 1))
agents=${*:-claude codex pi}

link() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    echo "$2 exists and is not a symlink; move it away and rerun" >&2
    exit 1
  fi
  ln -sfn "$1" "$2"
  echo "linked $2 -> $1"
}

block=$(cat <<'BLOCK'
<!-- gotchas:start -->
## Gotchas
- When you hit a non-obvious pitfall, or I state a fixed convention, add it to the `gotchas` skill (not to auto-memory) and tell me.
<!-- gotchas:end -->
BLOCK
)

write_block() {
  mkdir -p "$(dirname "$1")"
  touch "$1"
  if grep -q '<!-- gotchas:start -->' "$1" && ! grep -q '<!-- gotchas:end -->' "$1"; then
    echo "$1 has <!-- gotchas:start --> without <!-- gotchas:end -->; fix it by hand and rerun" >&2
    exit 1
  fi
  if grep -q '<!-- gotchas:start -->' "$1"; then
    tmp=$(mktemp)
    awk -v block="$block" '
      /<!-- gotchas:start -->/ { print block; skip = 1; next }
      /<!-- gotchas:end -->/ { skip = 0; next }
      !skip
    ' "$1" > "$tmp"
    cat "$tmp" > "$1"
    rm "$tmp"
    echo "updated gotchas block in $1"
  else
    [ -s "$1" ] && printf '\n' >> "$1"
    printf '%s\n' "$block" >> "$1"
    echo "added gotchas block to $1"
  fi
}

mkdir -p "$dir"
dir=$(cd "$dir" && pwd)
if [ ! -e "$dir/SKILL.md" ]; then
  cp "$repo/core/skill-template.md" "$dir/SKILL.md"
  echo "created $dir/SKILL.md"
fi
link "$repo/core" "$dir/core"
grep -qx core "$dir/.gitignore" 2>/dev/null || { printf 'core\n' >> "$dir/.gitignore"; echo "ignored core in $dir/.gitignore"; }

link "$dir" "$HOME/.agents/skills/gotchas"

for agent in $agents; do
  case $agent in
    claude)
      link "$dir" "$HOME/.claude/skills/gotchas"
      write_block "$HOME/.claude/CLAUDE.md"
      ;;
    codex) write_block "$HOME/.codex/AGENTS.md" ;;
    pi) write_block "$HOME/.pi/agent/AGENTS.md" ;;
    *) echo "unknown agent: $agent (use claude, codex, pi)" >&2; exit 1 ;;
  esac
done
