#!/usr/bin/env bash
set -euo pipefail
if command -v brave-browser-stable >/dev/null 2>&1; then exec brave-browser-stable "$@"; fi
if command -v brave-browser >/dev/null 2>&1; then exec brave-browser "$@"; fi
if command -v flatpak >/dev/null 2>&1 && flatpak info com.brave.Browser >/dev/null 2>&1; then exec flatpak run com.brave.Browser "$@"; fi
exec kitty -e bash -lc "echo \"Brave no esta instalado en esta sesion Live.\"; echo; echo \"En la ISO nueva quedara incluido (si hay espacio en la imagen).\"; echo \"Para instalarlo ahora (requiere espacio/libre en overlay):\"; echo \"  sudo rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc\"; echo \"  sudo dnf config-manager addrepo --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo\"; echo \"  sudo dnf install -y brave-browser\"; echo; read -rp 'Enter para cerrar...'"
