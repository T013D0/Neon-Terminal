#!/usr/bin/env bash
# Compila Neon e instálalo para tu usuario en Linux (sin sudo).
#
#   ./scripts/install-linux.sh            instala / actualiza
#   ./scripts/install-linux.sh --quitar   lo desinstala
#
# Queda en ~/.local/bin/neon, con su ícono y su entrada en el menú de apps.
set -euo pipefail

cd "$(dirname "$0")/.."
BIN="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor"

if [[ "${1:-}" == "--quitar" ]]; then
    rm -f "$BIN/neon" "$APPS/neon.desktop" "$ICONS/256x256/apps/neon.png" "$ICONS/scalable/apps/neon.svg"
    command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" || true
    echo "Neon desinstalado (tus ajustes e historial quedan en ~/.local/share/neon)."
    exit 0
fi

if ! command -v cargo >/dev/null; then
    echo "Falta Rust. Instálalo con:"
    echo "  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    exit 1
fi
if ! command -v cc >/dev/null; then
    echo "Falta un compilador de C (lo usa el historial)."
    echo "  Debian/Ubuntu: sudo apt install build-essential"
    echo "  Fedora:        sudo dnf install gcc"
    echo "  Arch:          sudo pacman -S base-devel"
    exit 1
fi

echo "Compilando Neon (la primera vez tarda unos minutos)…"
cargo build --release -p neon

mkdir -p "$BIN" "$APPS" "$ICONS/256x256/apps" "$ICONS/scalable/apps"
install -m 755 target/release/neon "$BIN/neon"
install -m 644 assets/icon-256.png "$ICONS/256x256/apps/neon.png"
install -m 644 assets/icon.svg "$ICONS/scalable/apps/neon.svg"

cat > "$APPS/neon.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Neon
GenericName=Terminal
Comment=Terminal liviana pensada para trabajar con Claude Code
Exec=$BIN/neon
Icon=neon
Terminal=false
Categories=System;TerminalEmulator;
Keywords=terminal;shell;consola;claude;
StartupWMClass=neon
EOF

command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q "$ICONS" 2>/dev/null || true

echo
echo "Listo: Neon está en el menú de aplicaciones y se abre con «neon»."
case ":$PATH:" in
    *":$BIN:"*) ;;
    *) echo "Ojo: $BIN no está en tu PATH; agrégalo en ~/.bashrc para abrirlo escribiendo «neon»." ;;
esac
