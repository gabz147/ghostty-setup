# ghostty-setup

My Ghostty + Claude Code + zsh setup on macOS. Green-on-navy terminal theme, custom Claude Code statusline with colored pills (model / cost / ctx / 5h / 7d), and a minimal zsh.

## Install

```bash
git clone https://github.com/<you>/ghostty-setup.git ~/Developer/ghostty-setup
cd ~/Developer/ghostty-setup
./install.sh
```

The script symlinks files into place and backs up anything it would replace.

## What's in here

```
ghostty/
  config              — Ghostty settings (padding, cursor, shell integration, theme)
  themes/superuser    — Custom theme: navy bg (#262a33), mint cursor (#43ffaf)
claude/
  statusline.py       — Active Claude Code statusline (true-color pills + braille bars)
  statusline-command.sh  — Shell-only fallback statusline
  settings.json       — Wires statusline.py into Claude Code, model=opus
shell/
  .zshrc              — PATH + hermes-vault helper (sources ~/.zshrc.local for secrets)
  .zprofile           — Homebrew shellenv
install.sh            — Symlink installer
```

## Theme: superuser

| Slot       | Hex      |
|------------|----------|
| background | `#262a33` |
| foreground | `#e5f7ef` |
| cursor     | `#43ffaf` |
| accent red | `#ff5f5f` |
| accent grn | `#43ffaf` |

## Secrets

`shell/.zshrc` reads `$XAI_API_KEY` from `~/.zshrc.local` (gitignored). Put your real key there:

```bash
echo 'export XAI_API_KEY="xai-..."' >> ~/.zshrc.local
```
