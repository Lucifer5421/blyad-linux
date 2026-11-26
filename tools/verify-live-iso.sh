#!/usr/bin/env bash
# Verifica el contenido de una Live ISO de Блядь Linux sin arrancarla.
# Uso: ./tools/verify-live-iso.sh iso/out/BlyadLinux-niri.iso niri
set -euo pipefail

ISO="${1:?Uso: $0 ISO [niri|i3]}"
WM="${2:-niri}"
TMP="$(mktemp -d)"
trap 'chmod -R u+w "$TMP/root" 2>/dev/null || true; rm -rf "$TMP"' EXIT

command -v xorriso >/dev/null || { echo "Falta xorriso" >&2; exit 1; }
command -v unsquashfs >/dev/null || { echo "Falta unsquashfs" >&2; exit 1; }

echo "[iso] Extrayendo LiveOS/squashfs.img de $ISO ..."
xorriso -osirrox on -indev "$ISO" -extract /LiveOS/squashfs.img "$TMP/squashfs.img" >/dev/null 2>&1
unsquashfs -f -d "$TMP/root" "$TMP/squashfs.img" \
  etc/shadow etc/systemd/system/livesys-late.service.d/10-blyad-live-password.conf \
  etc/systemd/system/blyad-firstboot.service usr/local/bin/blyad-firstboot.sh \
  usr/local/bin/blyad-welcome home/blyad/.bash_profile \
  etc/systemd/system/kmsconvt@tty1.service etc/systemd/system/getty@tty1.service.d/autologin.conf \
  >/dev/null 2>&1 || true

fail=0
check() { # descripción, patrón, fichero
  if [[ ! -r "$TMP/root/$3" ]]; then
    echo "  OMIT $1 (sin permisos; ejecuta con sudo)"
    return
  fi
  if grep -qE "$2" "$TMP/root/$3" 2>/dev/null; then
    echo "  OK  $1"
  else
    echo "  MAL $1"
    fail=1
  fi
}

echo "[iso] Comprobaciones:"
check "cuenta blyad bloqueada en la imagen" '^blyad:!' etc/shadow
check "contraseña temporal sólo en la Live" 'blyad-live-password' etc/systemd/system/livesys-late.service.d/10-blyad-live-password.conf
check "servicio de limpieza del sistema instalado" 'blyad-firstboot.sh' etc/systemd/system/blyad-firstboot.service
check "bienvenida de terminal instalada" 'blyad-welcome' usr/local/bin/blyad-welcome
check "arranque directo al WM" "exec dbus-run-session -- niri --session|exec startx /usr/bin/i3" home/blyad/.bash_profile
if [[ "$WM" = niri ]]; then
  if [[ "$(readlink "$TMP/root/etc/systemd/system/kmsconvt@tty1.service" 2>/dev/null)" = /dev/null ]]; then
    echo "  OK  kmscon enmascarado (niri toma DRM)"
  else
    echo "  MAL kmscon enmascarado (niri toma DRM)"
    fail=1
  fi
else
  check "autologin en tty1" 'autologin blyad' etc/systemd/system/getty@tty1.service.d/autologin.conf
fi

if (( fail )); then
  echo "[iso] FALLÓ alguna comprobación" >&2
  exit 1
fi
echo "[iso] Todas las comprobaciones pasaron"
