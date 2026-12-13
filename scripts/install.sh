#!/bin/bash

# ───────────────────────────────
#  Rig Installer
#  Usage: curl -fsSL https://raw.githubusercontent.com/harsh7z/rig/main/scripts/install.sh | bash
#  Safe to re-run: skips what is already installed.
# ───────────────────────────────

set -e

BASE="https://raw.githubusercontent.com/harsh7z/rig/main"
REX_FEED="https://blob.superlogical.com/public/rex-app/stable-arm64/appcast.xml"

# Download to temp dir
TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

echo "Downloading dotfiles..."
mkdir -p "$TMP"/{vscode,rex,zsh}
curl -fsSL "$BASE/Brewfile" -o "$TMP/Brewfile"
curl -fsSL "$BASE/vscode/settings.json" -o "$TMP/vscode/settings.json"
curl -fsSL "$BASE/vscode/keybindings.json" -o "$TMP/vscode/keybindings.json"
curl -fsSL "$BASE/vscode/extensions.txt" -o "$TMP/vscode/extensions.txt"
curl -fsSL "$BASE/rex/appearance.plist" -o "$TMP/rex/appearance.plist"
curl -fsSL "$BASE/zsh/.zshrc" -o "$TMP/zsh/.zshrc"
curl -fsSL "$BASE/zsh/.p10k.zsh" -o "$TMP/zsh/.p10k.zsh"
echo "  ✓ Downloaded"

# ───────────────────────────────
#  Homebrew
# ───────────────────────────────
echo ""
echo "→ Homebrew..."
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

# ───────────────────────────────
#  Tools, apps and fonts (see Brewfile)
# ───────────────────────────────
echo ""
echo "→ Tools, apps and fonts from Brewfile..."
brew bundle --file="$TMP/Brewfile" </dev/null \
  && echo "  ✓ Brewfile" \
  || echo "  ✗ Some Brewfile items failed (see above); continuing"

# ───────────────────────────────
#  Rex terminal (not in Homebrew: fetched from its update feed)
# ───────────────────────────────
echo ""
echo "→ Rex..."
if [ -d "/Applications/Rex.app" ]; then
  echo "  ✓ Rex already installed"
else
  REX_DMG_URL=$(curl -fsSL "$REX_FEED" | grep -o 'https://[^"]*\.dmg' | head -1)
  REX_MNT="$TMP/rex-mount"
  if [ -n "$REX_DMG_URL" ] \
    && curl -fsSL "$REX_DMG_URL" -o "$TMP/Rex.dmg" \
    && mkdir -p "$REX_MNT" \
    && hdiutil attach "$TMP/Rex.dmg" -nobrowse -quiet -mountpoint "$REX_MNT" \
    && cp -R "$REX_MNT/Rex.app" /Applications/; then
    echo "  ✓ Rex installed"
  else
    echo "  ✗ Rex (failed) — install it by hand"
  fi
  hdiutil detach "$REX_MNT" -quiet 2>/dev/null || true
fi

# Theme, font and cursor. Only on a Mac where Rex has never been set up,
# so existing Rex settings are never overwritten.
if defaults read com.superlogical.rex >/dev/null 2>&1; then
  echo "  - Rex settings already exist, left as they are"
else
  defaults import com.superlogical.rex "$TMP/rex/appearance.plist" \
    && echo "  ✓ Rex theme + font" \
    || echo "  ✗ Rex theme + font (failed)"
fi

# ───────────────────────────────
#  Oh My Zsh + Powerlevel10k + plugins used in .zshrc
# ───────────────────────────────
echo ""
echo "→ Zsh..."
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

cp "$TMP/zsh/.zshrc" "$HOME/.zshrc"
cp "$TMP/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
echo "  ✓ .zshrc"
echo "  ✓ .p10k.zsh"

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
# The `code` command is not on PATH on a fresh install
CODE="code"
command -v code >/dev/null 2>&1 || CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
while IFS= read -r ext; do
  [ -n "$ext" ] || continue
  "$CODE" --install-extension "$ext" --force </dev/null >/dev/null 2>&1 && echo "  ✓ $ext" || echo "  ✗ $ext (failed)"
done < "$TMP/vscode/extensions.txt"

# ───────────────────────────────
#  Claude Code
# ───────────────────────────────
echo ""
echo "→ Claude Code..."
if command -v claude >/dev/null 2>&1 || [ -x "$HOME/.local/bin/claude" ]; then
  echo "  ✓ Claude Code already installed"
else
  curl -fsSL https://claude.ai/install.sh | bash >/dev/null 2>&1 \
    && echo "  ✓ Claude Code" \
    || echo "  ✗ Claude Code (failed)"
fi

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
echo "Done! Open Rex and VS Code. Start Docker Desktop once to finish its setup."
