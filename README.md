# rig

My dev environment setup — minimal, dark, focused.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/harsh7z/rig/main/scripts/install.sh | bash
```

Works on a fresh Mac: installs Homebrew, everything in the `Brewfile` (CLI tools, Node, Bun, Python, VS Code, Docker Desktop, fonts), Rex, Oh My Zsh, Powerlevel10k, the Zsh plugins and Claude Code, then copies the configs below. Safe to re-run.

To add a tool to every machine, add a line to `Brewfile`.

## What's included

| Config | Location |
|---|---|
| VS Code settings | `vscode/settings.json` |
| VS Code keybindings | `vscode/keybindings.json` |
| VS Code extensions | `vscode/extensions.txt` |
| Vim cheat sheet | `vscode/vim-cheatsheet.md` |
| Tools and apps | `Brewfile` |
| Rex theme + font | `rex/appearance.plist` |
| macOS keyboard shortcuts | `macos/symbolichotkeys.plist` |
| Zsh config | `zsh/.zshrc` |
| Powerlevel10k | `zsh/.p10k.zsh` |

## Stack

- **Editor:** VS Code + Vim keybindings
- **Theme:** Vitesse Black (pure OLED black)
- **Font:** JetBrains Mono NL
- **Terminal:** Rex + Fruity Punch theme
- **Shell:** Zsh + Oh My Zsh + Powerlevel10k
- **Icons:** Hypernym Icons

## VS Code

- Minimal UI — no tabs, no activity bar, no breadcrumbs
- Sidebar on the right
- Relative line numbers (Vim)
- Smooth cursor animation
- GitHub-style git diff colors
- Minimap with git change indicators (toggle: `Cmd + M`)
- Format on save with Prettier

## Rex

- Fruity Punch color scheme on pitch black
- JetBrains Mono font
- Settings are applied only where Rex has never been set up

## macOS

- System keyboard shortcuts: window tiling, Spaces, desktop switching
- Tiled windows without gaps, F1-F12 as standard function keys
- Corsair keyboard: Option and Command swapped
- The Mac's previous shortcuts are saved in `~/.rig-backup` before being replaced

## Zsh

- Powerlevel10k lean prompt
- Plugins: git, autosuggestions, syntax-highlighting, interactive-cd

## Keybindings

| Shortcut | Action |
|---|---|
| `Cmd + M` | Toggle minimap |
| `Cmd + G` | Go to line |
| `Cmd + Shift + G` | Open Source Control |
| `Cmd + Shift + H` | GitHub PR focus |

## Backup

```bash
./scripts/backup.sh
```
