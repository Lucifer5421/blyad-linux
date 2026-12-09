#!/bin/sh
# Pantalla de bienvenida de Блядь Linux para sesiones de terminal.
# Se instala como /usr/local/bin/blyad-welcome desde iso/kickstart/common.ks.
#
# Modos:
#   blyad-welcome            muestra la pantalla completa
#   blyad-welcome --brief    muestra un resumen y espera 5 s antes del WM
#   blyad-welcome --no-pause idem sin espera (útil en CI/SSH)

brief=0
pause=1
case "${1:-}" in
  --brief) brief=1 ;;
  --no-pause) pause=0 ;;
esac

# En shells interactivos se muestra una sola vez por sesión.
if [ "$brief" -eq 0 ] && [ -n "${BLYAD_WELCOME_SHOWN:-}" ]; then
  exit 0
fi
if [ "$brief" -eq 0 ]; then
  BLYAD_WELCOME_SHOWN=1
  export BLYAD_WELCOME_SHOWN
fi

if [ -t 1 ]; then
  C=$(printf '\033[1;33m'); D=$(printf '\033[1;34m'); G=$(printf '\033[0;32m')
  R=$(printf '\033[0m'); B=$(printf '\033[1m')
else
  C=''; D=''; G=''; R=''; B=''
fi

name="Блядь Linux"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  name="${PRETTY_NAME:-$name}"
fi

printf '\n'
printf '%s' "$C"
cat <<'EOF'
  ____  ___  ___  ____  _
 |  _ \|_ _|/ _ \|  _ \| |
 | |_) || || | | | |_) | |
 |  _ < | || |_| |  _ <| |___
 |_| \_\___|\___/|_| \_\_____|
EOF
printf '%s%s%s\n' "$B" "$name" "$R"
printf '%s%s%s\n' "$D" 'Tu entorno, igual en todas partes.' "$R"
printf '\n'

printf '%sSistema%s : %s %s\n' "$D" "$R" "$(uname -s)" "$(uname -r)"
printf '%sUsuario%s : %s@%s  %s\n' "$D" "$R" "$(id -un)" "$(hostname -s 2>/dev/null || echo localhost)" "$(tty 2>/dev/null || echo sin-tty)"
_ip=$(hostname -I 2>/dev/null | awk '{print $1}')
[ -n "$_ip" ] && printf '%sRed%s    : %s\n' "$D" "$R" "$_ip"
printf '\n'

if [ "$brief" -eq 1 ]; then
  printf '%sIniciando el Window Manager...%s\n' "$G" "$R"
  if [ "$pause" -eq 1 ] && [ -t 0 ] && [ -t 1 ]; then
    i=5
    while [ "$i" -gt 0 ]; do
      printf '\rIniciando en %s s...' "$i"
      sleep 1
      i=$((i - 1))
    done
    printf '\r                      \r'
  fi
  exit 0
fi

cat <<EOF
${B}Atajos de teclado${R} (Super = tecla Windows)

${G}niri${R} (Versión A, Wayland):
  Super+T          Terminal (kitty)
  Super+D          Lanzador (fuzzel)
  Super+A          Catálogo de apps web (blyad-webapps)
  Super+,          Ajustes (Wi-Fi, Bluetooth, sonido...)
  Super+I          Instalar en el disco (Anaconda)
  Super+Shift+/    Mostrar todos los atajos
  Super+Q          Cerrar ventana
  Super+F          Maximizar columna
  Super+Shift+F    Pantalla completa
  Super+V          Ventana flotante
  Super+1/2/3      Ir al workspace 1/2/3
  Super+←/→/↑/↓    Navegar columnas/ventanas
  Print            Captura de pantalla
  Super+Shift+E    Salir de niri

${G}i3${R} (Versión B, X11):
  Super+Return     Terminal (kitty)
  Super+D          Menú dmenu
  Super+Q          Cerrar ventana
  Super+F          Pantalla completa
  Super+1/2/3      Ir al workspace 1/2/3
  Super+←/→/↑/↓    Navegar ventanas
  Super+Shift+R    Reiniciar i3
  Super+Shift+E    Salir de i3

Escribe ${B}blyad-welcome${R} para volver a ver esta pantalla.
Aplicaciones web: ${B}blyad-webapps${R} (nada se instala sin marcarlo; ${B}--list${R} para ver el catálogo)
Servicios web: ${B}http://localhost/${R}, ${B}/blog${R}, ${B}/phpmyadmin${R}, ${B}/dbtest.php${R}

EOF

if grep -qw 'rd.live.image' /proc/cmdline 2>/dev/null; then
  printf 'Sesión %sLive%s: contraseña temporal %sblyad%s. Instalar en disco: %ssudo liveinst%s\n' \
    "$G" "$R" "$B" "$R" "$B" "$R"
fi
