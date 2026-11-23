#!/usr/bin/env bash
# Extra: asistente de primer arranque de Блядь Linux.
set -euo pipefail

echo "╔══════════════════════════════════════════════╗"
echo "║   Bienvenido a Блядь Linux                  ║"
echo "║   Tu entorno, igual en todas partes         ║"
echo "╚══════════════════════════════════════════════╝"
echo
echo "1) Instalar stack web (recomendado)"
echo "2) Instalar editores y TUI"
echo "3) Instalar todo"
echo "4) Solo abrir el manual de supervivencia"
read -r -p "Elige una opción [1-4]: " option

case "$option" in
  1) sudo /usr/local/bin/dev-setup.sh --group web ;;
  2) sudo /usr/local/bin/dev-setup.sh --group editors ;;
  3) sudo /usr/local/bin/dev-setup.sh --group full ;;
  4)
    cat <<'EOF'
Atajos niri: Mod+T terminal | Mod+D lanzador | Mod+Q cerrar | Mod+F maximizar
Atajos i3:   Mod+Enter terminal | Mod+d menú | Mod+q cerrar | Mod+f fullscreen
Web: http://localhost | phpMyAdmin: /phpmyadmin | Blog: /blog
Comandos: dev-setup.sh --help | build.sh | systemctl status nginx
EOF
    ;;
  *) echo "Opción no válida." ;;
esac
