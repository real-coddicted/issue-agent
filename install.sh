#!/usr/bin/env bash
# Links commands/issue-agent.md into Claude Code's user commands folder, so a
# `git pull` here updates every repo at once. Usage: ./install.sh [--uninstall]
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/commands"
src="$here/commands/issue-agent.md"
dest="$dir/issue-agent.md"

if [ "${1:-}" = "--uninstall" ]; then
  if [ -L "$dest" ]; then rm "$dest"; echo "Removed $dest"; else echo "Nothing to remove: $dest is not a link"; fi
  exit 0
fi

mkdir -p "$dir"
if [ -L "$dest" ]; then
  rm "$dest"
elif [ -e "$dest" ]; then
  mv "$dest" "$dest.bak"
  echo "Existing file kept as $dest.bak"
fi
ln -s "$src" "$dest"
echo "Linked $dest -> $src"
echo "Restart Claude Code, then run /issue-agent init in a repository."
