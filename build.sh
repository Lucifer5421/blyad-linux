#!/usr/bin/env bash
# Блядь Linux - construcción reproducible de ISOs con archiso.
# A: niri (Wayland) · B: i3 (X11)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILES="$ROOT_DIR/iso"
OUT_DIR="$ROOT_DIR/iso/out"
WORK_DIR="${WORK_DIR:-/tmp/blyad-archiso-work}"
ONLY=""

log() { printf '\033[1;32m[build]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[build] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./build.sh [--only niri|i3] [--help]

  --only niri   Construye solo la Versión A (Wayland)
  --only i3     Construye solo la Versión B (X11)
  --help        Muestra esta ayuda

Requiere: sudo pacman -S archiso
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --only) ONLY="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opción desconocida: $1 (usa --help)" ;;
  esac
done

command -v mkarchiso >/dev/null 2>&1 || die "Falta mkarchiso: sudo pacman -S archiso"

build_iso() {
  local profile="$1" wm="$2" name="$3"
  local profile_dir="$PROFILES/profile-$profile"
  [[ -f "$profile_dir/profiledef.sh" ]] || die "Falta el perfil: $profile_dir"

  log "Construyendo $name (WM: $wm)"
  mkdir -p "$OUT_DIR" "$WORK_DIR"
  mkarchiso -v -r -w "$WORK_DIR/$profile" -o "$OUT_DIR" "$profile_dir" 2>&1 | tee "$OUT_DIR/$name.log"
  log "Generada: $OUT_DIR/${name}-*.iso"
}

case "$ONLY" in
  ""|both) build_iso niri niri "BlyadLinux-niri"; build_iso i3 i3 "BlyadLinux-i3" ;;
  niri) build_iso niri niri "BlyadLinux-niri" ;;
  i3) build_iso i3 i3 "BlyadLinux-i3" ;;
  *) die "Valor inválido para --only: $ONLY" ;;
esac

log "Proceso terminado. Revisa $OUT_DIR/"
