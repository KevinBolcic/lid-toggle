#!/bin/bash
# Installer for lid-toggle: script + sudoers rule + optional SwiftBar menu bar icon.
set -e

echo "== lid-toggle installer =="

# 1. Install the toggle script
mkdir -p "$HOME/bin"
cp "$(dirname "$0")/lidtoggle" "$HOME/bin/lidtoggle"
chmod +x "$HOME/bin/lidtoggle"
echo "✓ Installed ~/bin/lidtoggle"

# 2. Sudoers rule so pmset needs no password (required for the toggle to work
#    from widgets/menu bar). Written via a temp file + visudo check for safety.
SUDOERS_FILE="/etc/sudoers.d/pmset"
RULE="$USER ALL=(root) NOPASSWD: /usr/bin/pmset"
if sudo grep -qsF "$RULE" "$SUDOERS_FILE" 2>/dev/null; then
  echo "✓ Sudoers rule already present"
else
  echo "This needs your password once, to allow pmset to run without a password prompt:"
  TMP=$(mktemp)
  echo "$RULE" > "$TMP"
  if visudo -cf "$TMP" >/dev/null; then
    sudo install -m 0440 -o root -g wheel "$TMP" "$SUDOERS_FILE"
    echo "✓ Wrote $SUDOERS_FILE"
  else
    echo "✗ Generated sudoers rule failed validation, aborting" >&2
    rm -f "$TMP"; exit 1
  fi
  rm -f "$TMP"
fi

# 3. Optional: SwiftBar menu bar indicator
if [ -d "/Applications/SwiftBar.app" ]; then
  HAVE_SWIFTBAR=1
elif command -v brew >/dev/null 2>&1; then
  read -r -p "Install SwiftBar for a menu bar indicator? [Y/n] " ans
  if [ "$ans" != "n" ] && [ "$ans" != "N" ]; then
    brew install --cask swiftbar
    HAVE_SWIFTBAR=1
  fi
else
  echo "ℹ SwiftBar not found and Homebrew unavailable — skipping menu bar icon."
  echo "  Install SwiftBar from https://swiftbar.app and re-run this script."
fi

if [ "$HAVE_SWIFTBAR" = "1" ]; then
  PLUGIN_DIR=$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)
  if [ -z "$PLUGIN_DIR" ]; then
    PLUGIN_DIR="$HOME/bin/swiftbar-plugins"
    mkdir -p "$PLUGIN_DIR"
    defaults write com.ameba.SwiftBar PluginDirectory "$PLUGIN_DIR"
  fi
  cp "$(dirname "$0")/lid.1m.sh" "$PLUGIN_DIR/lid.1m.sh"
  chmod +x "$PLUGIN_DIR/lid.1m.sh"
  osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/SwiftBar.app", hidden:true}' >/dev/null 2>&1 || true
  killall SwiftBar 2>/dev/null || true
  sleep 1
  open -a SwiftBar
  echo "✓ Menu bar indicator installed (☕ ON / 💤 OFF)"
fi

echo ""
echo "Done. Toggle with: ~/bin/lidtoggle  (or click the menu bar icon)"
