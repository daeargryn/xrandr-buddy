#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
CONF_DIR="${HOME}/.config/mon"

if [[ "${1:-}" == "--uninstall" ]]; then
    echo "Uninstalling xrandr-buddy (mon & mon-gui)..."
    rm -f "${BIN_DIR}/mon" "${BIN_DIR}/mon-gui" "${APP_DIR}/mon-gui.desktop"
    echo "Removed binaries and desktop entry. Profiles in ${CONF_DIR} were kept."
    exit 0
fi

echo "Checking dependencies..."
MISSING_CORE=()
command -v xrandr >/dev/null 2>&1 || MISSING_CORE+=("x11-xserver-utils")
command -v python3 >/dev/null 2>&1 || MISSING_CORE+=("python3")

if [[ ${#MISSING_CORE[@]} -gt 0 ]]; then
    echo "Error: missing required dependencies: ${MISSING_CORE[*]}" >&2
    echo "Install them on Ubuntu/Debian with:" >&2
    echo "  sudo apt install ${MISSING_CORE[*]}" >&2
    exit 1
fi

if ! python3 -c 'import gi, cairo; gi.require_version("Gtk", "4.0"); gi.require_version("Gdk", "4.0"); from gi.repository import Gtk, Gdk' >/dev/null 2>&1; then
    echo "Warning: GTK 4 / PyGObject / Cairo not found — 'mon' (CLI) will work, but 'mon-gui' needs:"
    echo "  sudo apt install python3-gi gir1.2-gtk-4.0 python3-cairo"
else
    echo "All dependencies OK (CLI + GTK 4 GUI)."
fi

echo "Installing xrandr-buddy to ${BIN_DIR}..."
mkdir -p "${BIN_DIR}" "${APP_DIR}" "${CONF_DIR}"

install -m 755 "${SCRIPT_DIR}/mon" "${BIN_DIR}/mon"
install -m 755 "${SCRIPT_DIR}/mon-gui" "${BIN_DIR}/mon-gui"

# Install desktop entry with resolved Exec path
sed "s|^Exec=.*|Exec=${BIN_DIR}/mon-gui|" "${SCRIPT_DIR}/mon-gui.desktop" > "${APP_DIR}/mon-gui.desktop"

# Copy example profiles only if user doesn't have profiles.json yet
if [[ ! -f "${CONF_DIR}/profiles.json" && -f "${SCRIPT_DIR}/profiles.example.json" ]]; then
    cp "${SCRIPT_DIR}/profiles.example.json" "${CONF_DIR}/profiles.json"
    echo "Created default profiles at ${CONF_DIR}/profiles.json"
fi

echo "Done!"
if [[ ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
    echo "Note: ${BIN_DIR} is not in your PATH. Add this to ~/.bashrc or ~/.zshrc:"
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
echo "Run 'mon' (CLI wizard), 'mon laptop', 'mon <profile>', or 'mon gui' (GTK 4 GUI)."
