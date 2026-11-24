#!/usr/bin/env bash
# Блядь Linux - construcción reproducible de ISOs con archiso.
# A: niri (Wayland) · B: i3 (X11)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILES="$ROOT_DIR/iso"
OUT_DIR="$ROOT_DIR/iso/out"
WORK_DIR="${WORK_DIR:-$ROOT_DIR/iso/work-blyad}"
CACHE_DIR="$ROOT_DIR/iso/pkg-cache"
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
El trabajo y la caché se guardan en iso/ (no en /tmp) para evitar
el límite de espacio de tmpfs.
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
  local profile="$1" name="$2"
  local src="$PROFILES/profile-$profile"
  local work="$WORK_DIR/$profile"
  local prepared="$WORK_DIR/profile-$profile-src"
  [[ -f "$src/profiledef.sh" ]] || die "Falta el perfil: $src"

  log "Preparando $name (perfil: $profile)"
  mkdir -p "$OUT_DIR" "$work" "$CACHE_DIR"
  rm -rf "$prepared"
  cp -a "$src" "$prepared"
  sed -i "s|__CACHE_DIR__|$CACHE_DIR|g" "$prepared/pacman.conf"

  log "Construyendo $name"
  mkarchiso -v -r -w "$work" -o "$OUT_DIR" "$prepared" 2>&1 | tee "$OUT_DIR/$name.log"
  rm -rf "$prepared"
  log "Generada: $OUT_DIR/${name}-*.iso"
}

case "$ONLY" in
  ""|both)
    build_iso niri "BlyadLinux-niri"
    build_iso i3   "BlyadLinux-i3"
    ;;
  niri) build_iso niri "BlyadLinux-niri" ;;
  i3)   build_iso i3   "BlyadLinux-i3" ;;
  *) die "Valor inválido para --only: $ONLY" ;;
esac

log "Proceso terminado. Revisa $OUT_DIR/"
