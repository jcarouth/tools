#!/usr/bin/env bash
# Link each tool's entry point (tools/<name>/<name>) into a bin directory on PATH.
# Usage: ./install.sh [bin-dir]   (default: $TOOLS_BIN or ~/.local/bin)
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
bin="${1:-${TOOLS_BIN:-$HOME/.local/bin}}"
mkdir -p "$bin"
for dir in "$root"/*/; do
  name="$(basename "$dir")"
  entry="$dir$name"
  [[ -f "$entry" && -x "$entry" ]] || continue
  target="$bin/$name"
  if [[ -e "$target" && ! -L "$target" ]]; then
    echo "skip $name: $target exists and is not a symlink" >&2
    continue
  fi
  ln -sfn "$entry" "$target"
  echo "linked $target -> $entry"
done
case ":$PATH:" in *":$bin:"*) ;; *) echo "note: $bin is not on PATH" >&2 ;; esac
