#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$SCRIPT_DIR/dist"
PACKAGE_PATH="$DIST_DIR/hidenotes.plasmoid"
APPLET_ID="com.midvella.hidenotes"

mkdir -p "$DIST_DIR"
rm -f "$PACKAGE_PATH" "$SCRIPT_DIR/hidenotes.zip" "$DIST_DIR/notedeck.plasmoid" "$SCRIPT_DIR/notedeck.zip"

(
    cd "$SCRIPT_DIR"
    zip -rq "$PACKAGE_PATH" metadata.json contents
    zip -rq "$SCRIPT_DIR/hidenotes.zip" metadata.json contents docs install.sh README.md LICENSE tests .gitignore
)

if kpackagetool6 --type Plasma/Applet --show "$APPLET_ID" >/dev/null 2>&1; then
    kpackagetool6 --type Plasma/Applet --upgrade "$PACKAGE_PATH"
else
    kpackagetool6 --type Plasma/Applet --install "$PACKAGE_PATH"
fi

# Ensure existing desktop containment applet referencing com.kawela.notedeck continues to work
NOTEDECK_DIR="$HOME/.local/share/plasma/plasmoids/com.kawela.notedeck"
if [ -d "$NOTEDECK_DIR" ] && [ ! -L "$NOTEDECK_DIR" ]; then
    rm -rf "$NOTEDECK_DIR"
fi
ln -sfn "$HOME/.local/share/plasma/plasmoids/$APPLET_ID" "$NOTEDECK_DIR"

echo "Hide Notes ($APPLET_ID) installed successfully."
