#!/usr/bin/env bash
# Блядь Linux - construcción reproducible de ISOs Live sobre Fedora.
# Usa livemedia-creator (lorax) + kickstart; NO usa archiso/mkarchiso.
# Versión A: niri (Wayland) · Versión B: i3 (X11)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KS_DIR="$ROOT_DIR/iso/kickstart"
BUILD_DIR="${BUILD_DIR:-$ROOT_DIR/iso/build}"
OUT_DIR="$ROOT_DIR/iso/out"
BOOT_ISO="${BOOT_ISO:-}"
NO_VIRT="${NO_VIRT:-0}"
VALIDATE=0
ONLY=""

log() { printf '\033[1;32m[build]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[build] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./build.sh [--only niri|i3] [--no-virt] [--help]

  --only niri   Construye solo la Versión A (Wayland)
  --only i3     Construye solo la Versión B (X11)
  --no-virt     Usa Anaconda directo en lugar de qemu (si no hay /dev/kvm)
  --validate    Solo genera y valida los kickstarts (no construye ISOs)
  --help        Muestra esta ayuda

Variables de entorno:
  BOOT_ISO      Ruta al ISO de instalación de Anaconda (netinst/boot.iso).
                Se busca automáticamente en Descargas/Documentos.
  BUILD_DIR     Directorio de trabajo (por defecto iso/build).

Preparación en Fedora (una vez):
  sudo dnf -y install lorax pykickstart anaconda-tui qemu-kvm
  # Descargar Fedora-Everything-netinst-x86_64-45-1.4.iso

Resultado: iso/out/BlyadLinux-niri.iso y iso/out/BlyadLinux-i3.iso
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --only) ONLY="${2:-}"; shift 2 ;;
    --no-virt) NO_VIRT=1; shift ;;
    --validate) VALIDATE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opción desconocida: $1 (usa --help)" ;;
  esac
done

command -v ksflatten >/dev/null 2>&1 || die "Falta pykickstart: sudo dnf -y install pykickstart"
if (( ! VALIDATE )); then
  command -v livemedia-creator >/dev/null 2>&1 || die "Falta lorax: sudo dnf -y install lorax"
fi

for f in common.ks niri.ks i3.ks; do
  [[ -f "$KS_DIR/$f" ]] || die "Falta el kickstart: $KS_DIR/$f"
done
[[ -f "$ROOT_DIR/dev-setup.sh" ]] || die "Falta dev-setup.sh"
[[ -f "$ROOT_DIR/config/niri/config.kdl" ]] || die "Falta config/niri/config.kdl"
[[ -f "$ROOT_DIR/config/i3/config" ]] || die "Falta config/i3/config"
[[ -f "$ROOT_DIR/web/dbtest.php" ]] || die "Falta web/dbtest.php"
[[ -f "$ROOT_DIR/tools/blyad-welcome.sh" ]] || die "Falta tools/blyad-welcome.sh"
[[ -f "$ROOT_DIR/tools/blyad-webapps-cli.sh" ]] || die "Falta tools/blyad-webapps-cli.sh"
[[ -f "$ROOT_DIR/tools/blyad-webapps-gui.py" ]] || die "Falta tools/blyad-webapps-gui.py"
[[ -f "$ROOT_DIR/tools/blyad-webapps-wrapper.sh" ]] || die "Falta tools/blyad-webapps-wrapper.sh"
[[ -f "$ROOT_DIR/tools/blyad-persist.sh" ]] || die "Falta tools/blyad-persist.sh"
[[ -f "$ROOT_DIR/tools/blyad-settings.sh" ]] || die "Falta tools/blyad-settings.sh"
[[ -f "$ROOT_DIR/tools/patch-iso-persistence.py" ]] || die "Falta tools/patch-iso-persistence.py"
for f in .config/kitty/kitty.conf \
         .config/fastfetch/config.jsonc; do
  [[ -f "$ROOT_DIR/dotfiles/visual/$f" ]] || die "Falta dotfiles/visual/$f"
done
if [[ ! -f "$ROOT_DIR/dotfiles/visual/.config/nvim/init.lua" && ! -f "$ROOT_DIR/dotfiles/visual/.config/nvim/init.vim" ]]; then
  die "Falta dotfiles/visual/.config/nvim/init.lua o init.vim"
fi

find_boot_iso() {
  [[ -n "$BOOT_ISO" && -f "$BOOT_ISO" ]] && { echo "$BOOT_ISO"; return; }
  local candidate
  for candidate in \
    "$HOME/Descargas/Fedora-Everything-netinst-x86_64-45-1.4.iso" \
    "$HOME/Documentos/Fedora-Everything-netinst-x86_64-45-1.4.iso" \
    "$ROOT_DIR/iso/Fedora-Everything-netinst-x86_64-45-1.4.iso" \
    "$HOME/Descargas/Fedora-Everything-netinst-x86_64-45.iso" \
    "$HOME/Documentos/Fedora-Everything-netinst-x86_64-45.iso"; do
    [[ -f "$candidate" ]] && { echo "$candidate"; return; }
  done
  die "No encuentro el ISO netinst de Fedora 45. Pásalo con BOOT_ISO=/ruta/al/netinst.iso"
}
mkdir -p "$BUILD_DIR" "$OUT_DIR"

b64() { base64 -w0 "$1"; }

generate_kickstart() {
  local variant="$1" common_out="$BUILD_DIR/common-$variant.ks" full="$BUILD_DIR/$variant-full.ks" flat="$BUILD_DIR/$variant.ks"
  local visual_tar="$BUILD_DIR/visual-dotfiles.tar.gz"
  tar -C "$ROOT_DIR/dotfiles/visual" -czf "$visual_tar" .
  ROOT_DIR="$ROOT_DIR" VARIANT="$variant" VISUAL_TAR="$visual_tar" \
  python3 - "$KS_DIR/common.ks" "$common_out" <<'PY'
import base64
import os
import pathlib
import sys

src = pathlib.Path(sys.argv[1])
dst = pathlib.Path(sys.argv[2])
root = pathlib.Path(os.environ["ROOT_DIR"])
variant = os.environ["VARIANT"]
visual_tar = pathlib.Path(os.environ["VISUAL_TAR"])

replacements = {
    "__DEV_SETUP_B64__": root / "dev-setup.sh",
    "__NIRI_CONFIG_B64__": root / "config/niri/config.kdl",
    "__I3_CONFIG_B64__": root / "config/i3/config",
    "__DBTEST_B64__": root / "web/dbtest.php",
    "__WELCOME_B64__": root / "tools/blyad-welcome.sh",
    "__WEBAPPS_CLI_B64__": root / "tools/blyad-webapps-cli.sh",
    "__WEBAPPS_GUI_B64__": root / "tools/blyad-webapps-gui.py",
    "__WEBAPPS_WRAPPER_B64__": root / "tools/blyad-webapps-wrapper.sh",
    "__PERSIST_B64__": root / "tools/blyad-persist.sh",
    "__SETTINGS_B64__": root / "tools/blyad-settings.sh",
    "__VISUAL_B64__": visual_tar,
}

text = src.read_text(encoding="utf-8")
for marker, path in replacements.items():
    if marker not in text:
        raise SystemExit(f"Marcador no encontrado: {marker}")
    text = text.replace(marker, base64.b64encode(path.read_bytes()).decode("ascii"))
text = text.replace("__WM__", variant)
leftover = [m for m in ("__WM__", *replacements) if m in text]
if leftover:
    raise SystemExit(f"Marcadores sin sustituir: {leftover}")
dst.write_text(text, encoding="utf-8")
PY
  cat "$KS_DIR/$variant.ks" "$common_out" > "$full"
  ksflatten -c "$full" -o "$flat"
  if grep -qE '__[A-Za-z_]+__' "$flat"; then
    die "Quedaron marcadores sin sustituir en $flat"
  fi
  # livemedia-creator exige 'shutdown' en instalación con QEMU/KVM; con
  # --no-virt ese mismo comando apagaría la VM anfitriona, así que se omite.
  # ALLOW_SHUTDOWN=1 se usa en contenedores: el 'systemctl poweroff' de
  # Anaconda falla sin systemd y no detiene el contenedor, pero permite que
  # la instalación termina sin esperar ENTER en modo --no-virt.
  if (( ! NO_VIRT )) || [[ "${ALLOW_SHUTDOWN:-0}" == "1" ]]; then
    echo 'shutdown' >> "$flat"
  fi
  echo "$flat"
}

if (( VALIDATE )); then
  for variant in niri i3; do
    ks="$(generate_kickstart "$variant")"
    log "Kickstart validado: $ks"
  done
  exit 0
fi

BOOT_ISO="$(find_boot_iso)"

# livemedia-creator necesita root. Si se llamó sin sudo, resolvemos el ISO
# mientras todavía somos el usuario y relanzamos con sudo conservando el entorno.
if (( EUID != 0 )); then
  exec sudo env BOOT_ISO="$BOOT_ISO" BUILD_DIR="$BUILD_DIR" NO_VIRT="$NO_VIRT" \
    /bin/bash "$0" "$@"
fi

# Sin /dev/kvm (VM de VirtualBox sin virtualización anidada) se usa Anaconda directo.
if [[ ! -e /dev/kvm ]] && (( ! NO_VIRT )); then
  log "No hay /dev/kvm: se activa automáticamente --no-virt"
  NO_VIRT=1
fi

log "ISO de instalación: $BOOT_ISO"

build_iso() {
  local variant="$1" ks result iso
  ks="$(generate_kickstart "$variant")"
  # Con --no-virt, un 'shutdown'/'reboot' del kickstart apaga la VM anfitriona.
  if (( NO_VIRT )) && [[ "${ALLOW_SHUTDOWN:-0}" != "1" ]] && \
     grep -qE '^[[:space:]]*(shutdown|reboot|halt)([[:space:]]|$)' "$ks"; then
    die "El kickstart de $variant contiene shutdown/reboot/halt; con --no-virt apagarían la VM anfitriona."
  fi
  local resultdir="$BUILD_DIR/$variant"
  # livemedia-creator exige que el directorio de resultados NO exista.
  rm -rf "$resultdir"
  log "Construyendo BlyadLinux-$variant (kickstart: $ks)"

  local -a args=(
    --make-iso
    --ks="$ks"
    --iso="$BOOT_ISO"
    --resultdir="$resultdir"
    --logfile="$BUILD_DIR/$variant-lmc.log"
    --iso-name="BlyadLinux-$variant.iso"
  )
  (( NO_VIRT )) && args+=(--no-virt)
  if ! livemedia-creator "${args[@]}"; then
    die "Falló livemedia-creator para $variant. Revisa $resultdir/*.log"
  fi

  result="$(find "$resultdir" -type f -name '*.iso' -print -quit)"
  [[ -n "$result" ]] || die "livemedia-creator no produjo ISO para $variant"
  # cp puede fallar con EXDEV al copiar desde /var/tmp a vboxsf; cat siempre funciona.
  cat "$result" > "$OUT_DIR/BlyadLinux-$variant.iso"
  # Post-proceso: añadir soporte de persistencia Live (overlay BLYAD-OVRLY).
  if command -v xorriso >/dev/null 2>&1 && command -v osirrox >/dev/null 2>&1; then
    python3 "$ROOT_DIR/tools/patch-iso-persistence.py" "$OUT_DIR/BlyadLinux-$variant.iso"
    log "Persistencia Live habilitada en la ISO (overlay BLYAD-OVRLY)"
  else
    log "AVISO: xorriso/osirrox no disponibles; no se aplicó parche de persistencia a la ISO"
  fi
  log "Generada: $OUT_DIR/BlyadLinux-$variant.iso"
}

case "$ONLY" in
  ""|both) build_iso niri; build_iso i3 ;;
  niri) build_iso niri ;;
  i3) build_iso i3 ;;
  *) die "Valor inválido para --only: $ONLY" ;;
esac

log "Proceso terminado. Revisa $OUT_DIR/"
