#!/usr/bin/env sh
set -eu

repo=$(cd "$(dirname "$0")" && pwd)
case $(uname -s) in
  MINGW* | MSYS*) exec powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$repo/install.ps1")" "$@" ;;
esac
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
- Before working with a tool or library, check the table in the `gotchas` skill and read the matching file.
- When you hit a non-obvious pitfall, or I state a fixed convention, add it to the `gotchas` skill (not to auto-memory) and tell me.
<!-- gotchas:end -->
BLOCK
)

write_block() {
  mkdir -p "$(dirname "$1")"
  touch "$1"
  if grep -q '<!-- gotchas:start -->' "$1" && ! sed -n '/<!-- gotchas:start -->/,$p' "$1" | grep -q '<!-- gotchas:end -->'; then
    echo "$1 has <!-- gotchas:start --> without <!-- gotchas:end --> after it; fix it by hand and rerun" >&2
    exit 1
  fi
  if grep -q '<!-- gotchas:start -->' "$1"; then
    tmp=$(mktemp)
    block=$block awk '
      /<!-- gotchas:start -->/ { print ENVIRON["block"]; skip = 1; next }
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

link "$repo" "$HOME/.agents/skills/gotchas"

for agent in $agents; do
  case $agent in
    claude)
      link "$repo" "$HOME/.claude/skills/gotchas"
      write_block "$HOME/.claude/CLAUDE.md"
      ;;
    codex) write_block "$HOME/.codex/AGENTS.md" ;;
    pi) write_block "$HOME/.pi/agent/AGENTS.md" ;;
    *) echo "unknown agent: $agent (use claude, codex, pi)" >&2; exit 1 ;;
  esac
done
