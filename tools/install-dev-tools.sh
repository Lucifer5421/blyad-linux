#!/usr/bin/env bash
# Instala las herramientas de documentación que faltan en el host.
# Intenta dnf (Fedora); si no hay sudo, instala binarios en ~/.local/bin.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="${HOME}/.local/bin"
mkdir -p "$BIN_DIR" "${TMPDIR:-/tmp}/opencode/tools"

log() { printf '\033[1;35m[tools]\033[0m %s\n' "$*"; }

have() { command -v "$1" >/dev/null 2>&1; }

try_dnf() {
  if sudo -n true 2>/dev/null; then
    log "sudo disponible: instalando paquetes oficiales de Fedora..."
    sudo dnf -y install hugo texlive-xetex texlive-collection-langcyrillic \
      texlive-collection-latexextra texlive-collection-latexrecommended
    return 0
  fi
  log "sudo sin contraseña no disponible: se usará instalación local en $BIN_DIR"
  return 1
}

install_hugo_local() {
  have hugo || [[ -x "$BIN_DIR/hugo" ]] && { log "Hugo ya instalado"; return; }
  local url='https://github.com/gohugoio/hugo/releases/download/v0.170.1/hugo_extended_0.170.1_linux-amd64.tar.gz'
  log "Descargando Hugo extended 0.170.1..."
  curl -fsSL --max-time 180 "$url" -o "${TMPDIR:-/tmp}/opencode/tools/hugo.tar.gz"
  tar -xzf "${TMPDIR:-/tmp}/opencode/tools/hugo.tar.gz" -C "${TMPDIR:-/tmp}/opencode/tools" hugo
  install -Dm755 "${TMPDIR:-/tmp}/opencode/tools/hugo" "$BIN_DIR/hugo"
  log "Hugo → $BIN_DIR/hugo"
}

install_tectonic_local() {
  have tectonic || [[ -x "$BIN_DIR/tectonic" ]] && { log "Tectonic ya instalado"; return; }
  local url='https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%400.17.0/tectonic-0.17.0-x86_64-unknown-linux-musl.tar.gz'
  log "Descargando Tectonic 0.17.0 (motor XeTeX con descarga automática de paquetes)..."
  curl -fsSL --max-time 180 "$url" -o "${TMPDIR:-/tmp}/opencode/tools/tectonic.tar.gz"
  tar -xzf "${TMPDIR:-/tmp}/opencode/tools/tectonic.tar.gz" -C "${TMPDIR:-/tmp}/opencode/tools" tectonic
  install -Dm755 "${TMPDIR:-/tmp}/opencode/tools/tectonic" "$BIN_DIR/tectonic"
  log "Tectonic → $BIN_DIR/tectonic"
}

main() {
  if ! try_dnf; then
    install_hugo_local
    install_tectonic_local
  fi
  export PATH="$BIN_DIR:$PATH"
  log "Hugo:    $(hugo version | head -1)"
  log "Tectonic: $(tectonic --version)"
  log "Para compilar el blog:  cd '$ROOT_DIR/blog' && hugo --minify"
  log "Para compilar la doc:   tectonic -X compile --outdir docs/out '$ROOT_DIR/README.tex'"
}

main "$@"
