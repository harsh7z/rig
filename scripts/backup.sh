#!/bin/bash

# ───────────────────────────────
#  Backup current configs to dotfiles repo
# ───────────────────────────────

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "Backing up configs to $DOTFILES_DIR"

# VS Code
cp "$HOME/Library/Application Support/Code/User/settings.json" "$DOTFILES_DIR/vscode/settings.json"
cp "$HOME/Library/Application Support/Code/User/keybindings.json" "$DOTFILES_DIR/vscode/keybindings.json"
echo "✓ VS Code settings + keybindings"

# Rex (theme, font, cursor only)
mkdir -p "$DOTFILES_DIR/rex"
defaults export com.superlogical.rex - | python3 "$DOTFILES_DIR/scripts/rex-export.py" "$DOTFILES_DIR/rex/appearance.plist"
echo "✓ Rex"

# macOS system keyboard shortcuts
mkdir -p "$DOTFILES_DIR/macos"
defaults export com.apple.symbolichotkeys "$DOTFILES_DIR/macos/symbolichotkeys.plist"
plutil -convert xml1 "$DOTFILES_DIR/macos/symbolichotkeys.plist"
echo "✓ macOS keyboard shortcuts"

# Zsh
cp "$HOME/.zshrc" "$DOTFILES_DIR/zsh/.zshrc"
cp "$HOME/.p10k.zsh" "$DOTFILES_DIR/zsh/.p10k.zsh"
echo "✓ Zsh + P10k"

# Hand-picked lists: not overwritten, only compared
echo ""
echo "Installed VS Code extensions missing from vscode/extensions.txt (add by hand if wanted):"
comm -13 <(sort "$DOTFILES_DIR/vscode/extensions.txt") <(code --list-extensions | sort) | sed 's/^/  /'
echo ""
echo "Brewfile is edited by hand: add a line for any new tool you want on every machine."

echo ""
echo "Done! Review with 'git diff', then commit and push."
