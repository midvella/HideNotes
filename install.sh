#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids"
CANONICAL_ID="com.midvella.hidenotes"

command -v kpackagetool6 >/dev/null || {
    echo "KDE Plasma 6 package tool (kpackagetool6) is required." >&2
    exit 1
}

install_package() {
    local id="$1" package="$2" action=--install
    if [[ -f "$PACKAGE_ROOT/$id/metadata.json" ]]; then
        action=--upgrade
    fi
    kpackagetool6 --type Plasma/Applet --packageroot "$PACKAGE_ROOT" "$action" "$package"
}

python3 "$SCRIPT_DIR/package.py"
mkdir -p "$PACKAGE_ROOT"
install_package "$CANONICAL_ID" "$SCRIPT_DIR/dist/hidenotes.plasmoid"

# Upgrade old package IDs in place so existing desktop widgets keep their configuration.
temporary_dir="$(mktemp -d)"
trap 'rm -r -- "$temporary_dir"' EXIT
for id in com.kawela.hidenotes com.kawela.notedeck; do
    [[ -f "$PACKAGE_ROOT/$id/metadata.json" && ! -L "$PACKAGE_ROOT/$id" ]] || continue
    package="$temporary_dir/$id.plasmoid"
    python3 "$SCRIPT_DIR/package.py" --compat-id "$id" --output "$package"
    install_package "$id" "$package"
done

echo "Hide Notes installed. Sign out and back in if the desktop is still using the previous version."
