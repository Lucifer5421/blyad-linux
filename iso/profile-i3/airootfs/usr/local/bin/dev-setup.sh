#!/usr/bin/env bash
# Блядь Linux - instalación modular del entorno (base Arch Linux).
# Uso: ./dev-setup.sh --group web|editors|services|full [--wm niri|i3] [--dry-run]
set -euo pipefail

GROUP=""
WM=""
DRY_RUN=0
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '\033[1;34m[блядь]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[блядь] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

detect_base() {
  if [[ -f /etc/arch-release ]]; then echo arch
  elif [[ -f /etc/debian_version ]]; then echo debian
  elif [[ -f /etc/fedora-release ]]; then echo fedora
  else echo unknown; fi
}

require_root() { [[ $EUID -eq 0 ]] || die "Ejecuta con sudo/root para instalar paquetes."; }

install_pkgs() {
  if (( DRY_RUN )); then log "dry-run: pacman -S --needed $*"; return; fi
  pacman -Syu --noconfirm --needed "$@"
}

enable_services() {
  if (( DRY_RUN )); then log "dry-run: habilitar $*"; return; fi
  systemctl enable --now "$@" 2>/dev/null || true
}

group_web() {
  log "Grupo web: Nginx + PHP 8.x + MariaDB + PostgreSQL + phpMyAdmin"
  install_pkgs nginx php php-fpm php-apache phpmyadmin mariadb postgresql nodejs npm composer
  if (( DRY_RUN )); then
    log "dry-run: mariadb-install-db / initdb (solo la primera vez)"
  else
    [[ -d /var/lib/mysql/mysql ]] || mariadb-install-db --user=mysql --basedir=/usr --datadir=/var/lib/mysql >/dev/null
    [[ -d /var/lib/postgres/data/PG_VERSION ]] || \
      su - postgres -c 'initdb -D /var/lib/postgres/data --locale=en_US.UTF-8' >/dev/null
  fi
  enable_services nginx php-fpm mariadb postgresql
  log "phpMyAdmin: http://localhost/phpmyadmin"
}

group_editors() {
  log "Grupo editors: Vim, Neovim, VSCodium, TUI y agente CLI"
  install_pkgs vim neovim lazygit btop yazi
  if (( DRY_RUN )); then
    log "dry-run: npm install -g pnpm; instalar VSCodium y OpenCode desde fuentes oficiales"
  else
    npm install -g pnpm >/dev/null 2>&1 || true
    # VSCodium: paquete vscodium desde AUR o repo oficial; OpenCode: ver docs del proyecto.
  fi
}

group_services() {
  log "Grupo services: SSH, FTP, Git, Docker"
  install_pkgs git openssh vsftpd docker
  enable_services sshd.service vsftpd.service docker.service
}

setup_wm() {
  case "$WM" in
    niri)
      log "Configurando niri (Wayland, Versión A)"
      install_pkgs niri waybar fuzzel kitty
      mkdir -p "$HOME/.config/niri"
      cp "$ROOT_DIR/config/niri/config.kdl" "$HOME/.config/niri/config.kdl"
      ;;
    i3)
      log "Configurando i3 (X11, Versión B)"
      install_pkgs i3-wm i3status dmenu picom kitty
      mkdir -p "$HOME/.config/i3"
      cp "$ROOT_DIR/config/i3/config" "$HOME/.config/i3/config"
      ;;
    "") log "Sin WM seleccionado (usa --wm niri|i3)" ;;
    *) die "WM desconocido: $WM" ;;
  esac
}

usage() {
  cat <<'EOF'
Uso: ./dev-setup.sh [opciones]

  --group web       Stack web y bases de datos
  --group editors   Editores, herramientas TUI y agente CLI
  --group services  SSH, FTP, Git, Docker
  --group full      Todos los grupos anteriores
  --wm niri|i3      Configura el Window Manager (A: niri, B: i3)
  --dry-run         Muestra qué haría sin instalar nada
  --help            Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --group) GROUP="${2:-}"; shift 2 ;;
    --wm) WM="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opción desconocida: $1 (usa --help)" ;;
  esac
done

BASE="$(detect_base)"
[[ "$BASE" == "arch" ]] || die "Esta versión del script está diseñada para Arch Linux (detectado: $BASE)."
log "Base: $BASE | grupo: ${GROUP:-ninguno} | WM: ${WM:-ninguno}"

if (( ! DRY_RUN )); then require_root; fi

case "$GROUP" in
  web)      group_web ;;
  editors)  group_editors ;;
  services) group_services ;;
  full)     group_web; group_editors; group_services ;;
  "")       log "Sin grupo: solo se configurará el WM si se indicó" ;;
  *) die "Grupo desconocido: $GROUP" ;;
esac

setup_wm
log "Listo. Reinicia la sesión gráfica para aplicar los cambios."
