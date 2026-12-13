# rig

My dev environment setup — minimal, dark, focused.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/harsh7z/rig/main/scripts/install.sh | bash
```

Works on a fresh Mac: installs Homebrew, VS Code, Ghostty, the fonts, Oh My Zsh, Powerlevel10k and the Zsh plugins if they are missing, then copies the configs below. Safe to re-run.

## What's included

| Config | Location |
|---|---|
| VS Code settings | `vscode/settings.json` |
| VS Code keybindings | `vscode/keybindings.json` |
| VS Code extensions | `vscode/extensions.txt` |
| Vim cheat sheet | `vscode/vim-cheatsheet.md` |
| Ghostty terminal | `ghostty/config` |
| Zsh config | `zsh/.zshrc` |
| Powerlevel10k | `zsh/.p10k.zsh` |

## Stack

- **Editor:** VS Code + Vim keybindings
- **Theme:** Vitesse Black (pure OLED black)
- **Font:** JetBrains Mono NL
- **Terminal:** Ghostty + Fruity Punch theme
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

## Ghostty

- Fruity Punch color scheme on pitch black
- JetBrains Mono NL font
- Padding for clean look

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
