#!/bin/bash

# ───────────────────────────────
#  Rig Installer
#  Usage: curl -fsSL https://raw.githubusercontent.com/harsh7z/rig/main/scripts/install.sh | bash
#     or: ./scripts/install.sh from a clone
#  Safe to re-run: skips what is already installed.
# ───────────────────────────────

set -e

REPO_TARBALL="https://codeload.github.com/harsh7z/rig/tar.gz/refs/heads/main"
REX_FEED="https://blob.superlogical.com/public/rex-app/stable-arm64/appcast.xml"

# Temp dir for downloads
TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

# Config files: use the clone this script lives in, otherwise download the repo
SRC=""
if [ -n "${BASH_SOURCE[0]}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/../Brewfile" ]; then
  SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
else
  echo "Downloading rig..."
  mkdir -p "$TMP/rig"
  curl -fsSL "$REPO_TARBALL" | tar -xz -C "$TMP/rig" --strip-components=1
  SRC="$TMP/rig"
fi
echo "Installing from $SRC"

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
brew bundle --file="$SRC/Brewfile" </dev/null \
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
  defaults import com.superlogical.rex "$SRC/rex/appearance.plist" \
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

cp "$SRC/zsh/.zshrc" "$HOME/.zshrc"
cp "$SRC/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
echo "  ✓ .zshrc"
echo "  ✓ .p10k.zsh"

# ───────────────────────────────
#  VS Code
# ───────────────────────────────
echo ""
echo "→ VS Code settings..."
VSCODE_DIR="$HOME/Library/Application Support/Code/User"
mkdir -p "$VSCODE_DIR"
cp "$SRC/vscode/settings.json" "$VSCODE_DIR/settings.json"
cp "$SRC/vscode/keybindings.json" "$VSCODE_DIR/keybindings.json"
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
done < "$SRC/vscode/extensions.txt"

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

# System keyboard shortcuts (window tiling, Spaces, desktops, ...).
# The Mac's current shortcuts are saved first so they can be restored.
mkdir -p "$HOME/.rig-backup"
defaults export com.apple.symbolichotkeys "$HOME/.rig-backup/symbolichotkeys-$(date +%Y%m%d-%H%M%S).plist" 2>/dev/null || true
defaults import com.apple.symbolichotkeys "$SRC/macos/symbolichotkeys.plist" \
  && echo "  ✓ Keyboard shortcuts (previous ones saved in ~/.rig-backup)" \
  || echo "  ✗ Keyboard shortcuts (failed)"

# Window tiling behaviour: no gaps between tiled windows, no click-desktop-to-hide
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
echo "  ✓ Window tiling settings"

# F1-F12 act as standard function keys
defaults write -g com.apple.keyboard.fnState -bool true
echo "  ✓ Function keys"

# Corsair keyboard (USB 6940:7076): swap Option and Command
defaults -currentHost write -g com.apple.keyboard.modifiermapping.6940-7076-0 -array \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771298</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771299</integer></dict>' \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771302</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771303</integer></dict>' \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771303</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771302</integer></dict>' \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771299</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771298</integer></dict>'
echo "  ✓ Corsair keyboard: Option and Command swapped"

# Apply without logging out where macOS allows it
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
echo "  If a shortcut is not active yet, log out and back in once."

# ───────────────────────────────
#  Done
# ───────────────────────────────
echo ""
echo "Done! Open Rex and VS Code. Start Docker Desktop once to finish its setup."
