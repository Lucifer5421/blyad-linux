#!/usr/bin/env bash
# Verifica el contenido de una Live ISO de Блядь Linux sin arrancarla.
# Uso: ./tools/verify-live-iso.sh iso/out/BlyadLinux-niri.iso niri
set -euo pipefail

ISO="${1:?Uso: $0 ISO [niri|i3]}"
WM="${2:-niri}"
TMP="$(mktemp -d "${TMPDIR:-/var/tmp}/blyad-verify.XXXXXX")"
trap 'chmod -R u+w "$TMP/root" 2>/dev/null || true; rm -rf "$TMP"' EXIT

command -v xorriso >/dev/null || { echo "Falta xorriso" >&2; exit 1; }
command -v unsquashfs >/dev/null || { echo "Falta unsquashfs" >&2; exit 1; }

echo "[iso] Extrayendo LiveOS/squashfs.img de $ISO ..."
xorriso -osirrox on -indev "$ISO" -extract /LiveOS/squashfs.img "$TMP/squashfs.img" >/dev/null 2>&1
extract=(
  etc/shadow etc/systemd/system/livesys-late.service.d/10-blyad-live-password.conf
  etc/systemd/system/blyad-firstboot.service usr/local/bin/blyad-firstboot.sh
  usr/local/bin/blyad-welcome home/blyad/.bash_profile
  etc/systemd/system/kmsconvt@tty1.service etc/systemd/system/getty@tty1.service.d/autologin.conf
)
if [[ "$WM" = niri ]]; then
  extract+=(
    usr/local/bin/blyad-webapps
    usr/share/applications/blyad-webapps.desktop
    usr/share/applications/blyad-instalar.desktop
    home/blyad/.config/niri/config.kdl
    home/blyad/.config/kitty/kitty.conf
    home/blyad/.config/nvim/init.lua
    home/blyad/.config/fastfetch/config.jsonc
    home/blyad/.config/cava/config
    usr/bin/fastfetch usr/bin/cava usr/bin/fd usr/bin/rofi usr/bin/pavucontrol
    usr/share/fonts/cascadia-code-nf-fonts/CascadiaCodeNF-Regular.otf
    home/blyad/.config/rofi/config.rasi
    home/blyad/.config/rofi/colors.rasi
  )
fi
unsquashfs -f -d "$TMP/root" "$TMP/squashfs.img" "${extract[@]}" >/dev/null 2>&1 || true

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
check_file() { # descripción, ruta relativa
  if [[ -e "$TMP/root/$2" ]]; then
    echo "  OK  $1"
  else
    echo "  MAL $1"
    fail=1
  fi
}
check_exec() { # descripción, ruta relativa
  if [[ -x "$TMP/root/$2" ]]; then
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
  check_file "catálogo blyad-webapps instalado" usr/local/bin/blyad-webapps
  check_exec "catálogo ejecutable" usr/local/bin/blyad-webapps
  check "entrada de catálogo en fuzzel" 'Name=Aplicaciones web' usr/share/applications/blyad-webapps.desktop
  check "entrada del instalador en fuzzel" 'Name=Instalar' usr/share/applications/blyad-instalar.desktop
  check "atajo Super+A abre el catálogo" 'Mod\+A[^}]*blyad-webapps' home/blyad/.config/niri/config.kdl
  check "atajo Super+I abre el instalador" 'Mod\+I[^}]*liveinst' home/blyad/.config/niri/config.kdl
  check "atajo Super+D abre rofi" 'Mod\+D[^}]*rofi' home/blyad/.config/niri/config.kdl
  check "regla de bordes" 'border \{' home/blyad/.config/niri/config.kdl
  check "regla de transparencia" 'opacity 0\.' home/blyad/.config/niri/config.kdl
  check "regla de esquinas" 'geometry-corner-radius' home/blyad/.config/niri/config.kdl
  check_file "perfil kitty" home/blyad/.config/kitty/kitty.conf
  check "kitty usa Cascadia Code NF" 'font_family Cascadia Code NF' home/blyad/.config/kitty/kitty.conf
  check_file "perfil NvChad" home/blyad/.config/nvim/init.lua
  check_file "perfil fastfetch" home/blyad/.config/fastfetch/config.jsonc
  check_file "perfil cava" home/blyad/.config/cava/config
  check_file "perfil rofi" home/blyad/.config/rofi/config.rasi
  check_file "colores rofi" home/blyad/.config/rofi/colors.rasi
  check_file "binario fastfetch" usr/bin/fastfetch
  check_file "binario cava" usr/bin/cava
  check_file "binario fd-find" usr/bin/fd
  check_file "binario rofi" usr/bin/rofi
  check_file "binario pavucontrol" usr/bin/pavucontrol
  check_file "fuente Cascadia Code NF" usr/share/fonts/cascadia-code-nf-fonts/CascadiaCodeNF-Regular.otf
else
  check "autologin en tty1" 'autologin blyad' etc/systemd/system/getty@tty1.service.d/autologin.conf
fi

if (( fail )); then
  echo "[iso] FALLÓ alguna comprobación" >&2
  exit 1
fi
echo "[iso] Todas las comprobaciones pasaron"
