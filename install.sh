#!/usr/bin/env bash
# Symlink dotfiles from this repo into the right places on a Mac.
# Backs up anything already there to <file>.backup-<timestamp>.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
      echo "ok   $dst (already linked)"
      return
    fi
    mv "$dst" "${dst}.backup-${TS}"
    echo "back ${dst}.backup-${TS}"
  fi
  ln -s "$src" "$dst"
  echo "link $dst -> $src"
}

# Ghostty
link "$REPO_DIR/ghostty/config"            "$HOME/.config/ghostty/config"
link "$REPO_DIR/ghostty/themes/superuser"  "$HOME/.config/ghostty/themes/superuser"

# Claude Code
link "$REPO_DIR/claude/statusline.py"          "$HOME/.claude/statusline.py"
link "$REPO_DIR/claude/statusline-command.sh"  "$HOME/.claude/statusline-command.sh"
link "$REPO_DIR/claude/settings.json"          "$HOME/.claude/settings.json"
chmod +x "$REPO_DIR/claude/statusline.py" "$REPO_DIR/claude/statusline-command.sh"

# Shell
link "$REPO_DIR/shell/.zshrc"     "$HOME/.zshrc"
link "$REPO_DIR/shell/.zprofile"  "$HOME/.zprofile"

echo
echo "Done. Restart your shell and Ghostty."
echo "If you use hermes-vault, put your real key in ~/.zshrc.local:"
echo '  export XAI_API_KEY="xai-..."'
