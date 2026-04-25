#!/bin/bash

# ───────────────────────────────
#  Rig Installer
#  Usage: curl -fsSL https://raw.githubusercontent.com/harsh7z/rig/main/scripts/install.sh | bash
# ───────────────────────────────

set -e

REPO="https://github.com/harsh7z/rig"
BASE="https://raw.githubusercontent.com/harsh7z/rig/main"

# Download to temp dir
TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

echo "Downloading dotfiles..."
mkdir -p "$TMP"/{vscode,ghostty,zsh}
curl -fsSL "$BASE/vscode/settings.json" -o "$TMP/vscode/settings.json"
curl -fsSL "$BASE/vscode/keybindings.json" -o "$TMP/vscode/keybindings.json"
curl -fsSL "$BASE/vscode/extensions.txt" -o "$TMP/vscode/extensions.txt"
curl -fsSL "$BASE/ghostty/config" -o "$TMP/ghostty/config"
curl -fsSL "$BASE/zsh/.zshrc" -o "$TMP/zsh/.zshrc"
curl -fsSL "$BASE/zsh/.p10k.zsh" -o "$TMP/zsh/.p10k.zsh"
echo "  ✓ Downloaded"

# ───────────────────────────────
#  VS Code
# ───────────────────────────────
echo ""
echo "→ VS Code settings..."
VSCODE_DIR="$HOME/Library/Application Support/Code/User"
mkdir -p "$VSCODE_DIR"
cp "$TMP/vscode/settings.json" "$VSCODE_DIR/settings.json"
cp "$TMP/vscode/keybindings.json" "$VSCODE_DIR/keybindings.json"
echo "  ✓ settings.json"
echo "  ✓ keybindings.json"

echo ""
echo "→ VS Code extensions..."
while IFS= read -r ext; do
  code --install-extension "$ext" --force 2>/dev/null && echo "  ✓ $ext" || echo "  ✗ $ext (failed)"
done < "$TMP/vscode/extensions.txt"

# ───────────────────────────────
#  Ghostty
# ───────────────────────────────
echo ""
echo "→ Ghostty config..."
mkdir -p "$HOME/.config/ghostty"
cp "$TMP/ghostty/config" "$HOME/.config/ghostty/config"
echo "  ✓ ghostty/config"

# ───────────────────────────────
#  Zsh + P10k
# ───────────────────────────────
echo ""
echo "→ Zsh config..."
cp "$TMP/zsh/.zshrc" "$HOME/.zshrc"
cp "$TMP/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
echo "  ✓ .zshrc"
echo "  ✓ .p10k.zsh"

# ───────────────────────────────
#  macOS defaults
# ───────────────────────────────
echo ""
echo "→ macOS settings..."
defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
echo "  ✓ Disabled press-and-hold for VS Code (enables key repeat for Vim)"

# ───────────────────────────────
#  Done
# ───────────────────────────────
echo ""
echo "Done! Restart VS Code, Ghostty, and your terminal."
