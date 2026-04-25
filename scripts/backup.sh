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
code --list-extensions > "$DOTFILES_DIR/vscode/extensions.txt"
echo "✓ VS Code"

# Ghostty
cp "$HOME/.config/ghostty/config" "$DOTFILES_DIR/ghostty/config"
echo "✓ Ghostty"

# Zsh
cp "$HOME/.zshrc" "$DOTFILES_DIR/zsh/.zshrc"
cp "$HOME/.p10k.zsh" "$DOTFILES_DIR/zsh/.p10k.zsh"
echo "✓ Zsh + P10k"

echo ""
echo "Done! Now commit and push."
