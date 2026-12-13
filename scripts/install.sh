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
#  Prerequisites (safe to re-run: skips what is already installed)
# ───────────────────────────────
echo ""
echo "→ Prerequisites..."

# Homebrew
if ! command -v brew >/dev/null 2>&1 && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
if ! command -v brew >/dev/null 2>&1; then
  echo "  Installing Homebrew (needs your password)..."
  sudo -v </dev/tty
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
if ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi
echo "  ✓ Homebrew"

# Apps
[ -d "/Applications/Visual Studio Code.app" ] || brew install --cask visual-studio-code || echo "  ✗ VS Code (failed)"
[ -d "/Applications/Ghostty.app" ] || brew install --cask ghostty || echo "  ✗ Ghostty (failed)"
echo "  ✓ VS Code + Ghostty"

# Fonts: JetBrains Mono NL (editor + terminal), Hack Nerd Font (prompt icons)
ls "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -q "JetBrainsMonoNL" || brew install --cask font-jetbrains-mono || echo "  ✗ JetBrains Mono (failed)"
ls "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -q "HackNerdFont" || brew install --cask font-hack-nerd-font || echo "  ✗ Hack Nerd Font (failed)"
echo "  ✓ Fonts"

# Oh My Zsh + Powerlevel10k + plugins used in .zshrc
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
ZSH_CUSTOM_DIR="$HOME/.oh-my-zsh/custom"
clone_if_missing() {
  [ -d "$2" ] || git clone --depth=1 "$1" "$2" >/dev/null 2>&1 || echo "  ✗ $1 (failed)"
}
clone_if_missing https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM_DIR/themes/powerlevel10k"
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"
clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
echo "  ✓ Oh My Zsh + Powerlevel10k + plugins"

# VS Code command line tool (not on PATH on a fresh install)
CODE="code"
command -v code >/dev/null 2>&1 || CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"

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
  [ -n "$ext" ] || continue
  "$CODE" --install-extension "$ext" --force </dev/null >/dev/null 2>&1 && echo "  ✓ $ext" || echo "  ✗ $ext (failed)"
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
