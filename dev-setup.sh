#!/usr/bin/env bash
# Блядь Linux - instalación modular del entorno (base Fedora Linux).
# Uso: ./dev-setup.sh --group web|editors|services|full [--wm niri|i3] [--dry-run]
set -euo pipefail

GROUP=""
WM=""
DRY_RUN=0
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '\033[1;34m[блядь]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[блядь] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

detect_base() {
  if [[ -f /etc/fedora-release ]]; then echo fedora
  elif [[ -f /etc/arch-release ]]; then echo arch
  else echo unknown; fi
}

require_root() { [[ $EUID -eq 0 ]] || die "Ejecuta con sudo/root para instalar paquetes."; }

install_pkgs() {
  if (( DRY_RUN )); then log "dry-run: dnf -y install $*"; return; fi
  dnf -y install "$@"
}

enable_services() {
  if (( DRY_RUN )); then log "dry-run: habilitar $*"; return; fi
  systemctl enable --now "$@" 2>/dev/null || true
}

config_dir() {
  local d
  for d in "$ROOT_DIR/config" "/usr/local/share/blyad-linux/config" "/opt/blyad-linux/config"; do
    [[ -d "$d" ]] && { echo "$d"; return; }
  done
  die "No encuentro los dotfiles (config/). Copia el repo o usa la versión instalada en /usr/local/share/blyad-linux/config."
}

web_dir() {
  local d
  for d in "$ROOT_DIR/web" "/usr/local/share/blyad-linux/web" "/opt/blyad-linux/web"; do
    [[ -d "$d" ]] && { echo "$d"; return; }
  done
  echo ""
}

php_myadmin_nginx() {
  if (( DRY_RUN )); then log "dry-run: configurar phpMyAdmin en nginx"; return; fi
  mkdir -p /etc/nginx/default.d
  cat > /etc/nginx/default.d/phpmyadmin.conf <<'EOF'
location /phpmyadmin {
    alias /usr/share/phpMyAdmin/;
    index index.php;
    location ~ \.php$ {
        fastcgi_pass unix:/run/php-fpm/www.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $request_filename;
        include /etc/nginx/fastcgi_params;
    }
}
EOF
  systemctl reload nginx 2>/dev/null || true
}

config_db_access() {
  # PHP-FPM necesita permiso SELinux para conectarse a los puertos de BD.
  command -v setsebool >/dev/null 2>&1 && setsebool -P httpd_can_network_connect_db on

  # Fedora inicializa pg_hba.conf con 'ident' en TCP; PHP usa contraseña.
  if [[ -f /var/lib/pgsql/data/pg_hba.conf ]]; then
    sed -i 's/^host\(.*\)ident$/host\1scram-sha-256/' /var/lib/pgsql/data/pg_hba.conf
    systemctl reload postgresql 2>/dev/null || true
  fi

  # Usuario/Base de datos de prueba para el stack (dbtest.php).
  mariadb -e "CREATE DATABASE IF NOT EXISTS blyad;" >/dev/null 2>&1 || true
  mariadb -e "CREATE USER IF NOT EXISTS 'blyad'@'localhost' IDENTIFIED BY 'blyad';" >/dev/null 2>&1 || true
  mariadb -e "GRANT ALL PRIVILEGES ON *.* TO 'blyad'@'localhost'; FLUSH PRIVILEGES;" >/dev/null 2>&1 || true
  if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='blyad'" 2>/dev/null | grep -q 1; then
    sudo -u postgres psql -c "CREATE USER blyad WITH PASSWORD 'blyad';" >/dev/null 2>&1 || true
  fi
  if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='blyad'" 2>/dev/null | grep -q 1; then
    sudo -u postgres createdb -O blyad blyad >/dev/null 2>&1 || true
  fi
}

group_web() {
  log "Grupo web: Nginx + PHP 8.x + MariaDB + PostgreSQL + phpMyAdmin"
  install_pkgs nginx php php-fpm php-mysqlnd php-pgsql phpMyAdmin \
    mariadb-server postgresql-server nodejs nodejs-npm composer
  if (( DRY_RUN )); then
    log "dry-run: mariadb-install-db / postgresql-setup --initdb (solo la primera vez)"
  else
    [[ -d /var/lib/mysql/mysql ]] || mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null
    [[ -f /var/lib/pgsql/data/PG_VERSION ]] || postgresql-setup --initdb >/dev/null
    php_myadmin_nginx
    config_db_access
    local WEBDIR
    WEBDIR="$(web_dir)"
    if [[ -n "$WEBDIR" && -f "$WEBDIR/dbtest.php" ]]; then
      install -m 0644 "$WEBDIR/dbtest.php" /usr/share/nginx/html/dbtest.php
    fi
  fi
  enable_services nginx php-fpm mariadb postgresql
  log "phpMyAdmin: http://localhost/phpmyadmin"
}

group_editors() {
  log "Grupo editors: Vim, Neovim, TUI y agente CLI"
  install_pkgs vim-enhanced neovim lazygit btop ranger micro
  if (( DRY_RUN )); then
    log "dry-run: npm install -g pnpm; VSCodium/OpenCode según fuente oficial"
  else
    npm install -g pnpm >/dev/null 2>&1 || true
    log "VSCodium no está en los repos de Fedora: instalar desde https://vscodium.com si se desea."
    log "OpenCode: instalar desde https://opencode.ai (script oficial) si se desea."
  fi
}

group_services() {
  log "Grupo services: SSH, FTP, Git y contenedores (Podman)"
  install_pkgs git openssh-server vsftpd podman
  enable_services sshd vsftpd
  log "Fedora usa Podman en lugar de Docker; 'podman' es compatible con la sintaxis de docker."
}

setup_wm() {
  local CFG
  case "$WM" in
    niri)
      log "Configurando niri (Wayland, Versión A)"
      install_pkgs niri waybar fuzzel kitty dbus-broker \
        xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr \
        pipewire wireplumber google-noto-sans-fonts dejavu-sans-fonts
      (( DRY_RUN )) && return
      CFG="$(config_dir)"
      install -d -m 0755 "$HOME/.config/niri"
      install -m 0644 "$CFG/niri/config.kdl" "$HOME/.config/niri/config.kdl"
      ;;
    i3)
      log "Configurando i3 (X11, Versión B)"
      install_pkgs i3 i3status dmenu picom kitty xorg-x11-xinit \
        pipewire wireplumber google-noto-sans-fonts dejavu-sans-fonts
      (( DRY_RUN )) && return
      CFG="$(config_dir)"
      install -d -m 0755 "$HOME/.config/i3"
      install -m 0644 "$CFG/i3/config" "$HOME/.config/i3/config"
      ;;
    "") log "Sin WM seleccionado (usa --wm niri|i3)" ;;
    *) die "WM desconocido: $WM" ;;
  esac
}

setup_welcome() {
  if (( DRY_RUN )); then
    log "dry-run: instalar pantalla de bienvenida (blyad-welcome)"
    return
  fi

  local src="" d target_home
  for d in "$ROOT_DIR/tools" "/usr/local/share/blyad-linux/tools" "/opt/blyad-linux/tools"; do
    [[ -f "$d/blyad-welcome.sh" ]] && { src="$d/blyad-welcome.sh"; break; }
  done
  if [[ -n "$src" ]]; then
    install -m 0755 "$src" /usr/local/bin/blyad-welcome
  elif [[ ! -x /usr/local/bin/blyad-welcome ]]; then
    log "No encontré blyad-welcome.sh; se omite la bienvenida"
    return
  fi

  local hook='
# Блядь Linux: bienvenida y atajos de teclado (una vez por sesión de terminal).
case $- in
  *i*)
    if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ -z "${BLYAD_WELCOME_SHOWN:-}" ]; then
      command -v blyad-welcome >/dev/null 2>&1 && blyad-welcome
    fi
    ;;
esac
'
  touch /etc/skel/.bashrc
  grep -q 'blyad-welcome' /etc/skel/.bashrc 2>/dev/null || printf '%s\n' "$hook" >> /etc/skel/.bashrc

  target_home="${SUDO_USER:+$(getent passwd "$SUDO_USER" | cut -d: -f6)}"
  [[ -n "$target_home" && -d "$target_home" ]] || target_home="$HOME"
  if [[ -d "$target_home" ]]; then
    touch "$target_home/.bashrc"
    grep -q 'blyad-welcome' "$target_home/.bashrc" 2>/dev/null || printf '%s\n' "$hook" >> "$target_home/.bashrc"
  fi

  cat > /etc/motd <<'EOF'
Блядь Linux — Fedora 45. Escribe `blyad-welcome` para ver los atajos de teclado.
EOF
  log "Bienvenida de terminal instalada (blyad-welcome)"
}

usage() {
  cat <<'EOF'
Uso: ./dev-setup.sh [opciones]

  --group web       Stack web y bases de datos (dnf)
  --group editors   Editores, herramientas TUI y agente CLI
  --group services  SSH, FTP, Git, Podman
  --group full      Todos los grupos anteriores
  --wm niri|i3      Configura el Window Manager (A: niri, B: i3)
  --dry-run         Muestra qué haría sin instalar nada
  --help            Muestra esta ayuda

Requiere Fedora 45. Paquetes verificados en los repos oficiales de Fedora 45.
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
[[ "$BASE" == "fedora" ]] || die "Esta versión usa dnf y es solo para Fedora (detectado: $BASE). La versión para Arch quedó en el historial de git."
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
setup_welcome
log "Listo. Reinicia la sesión gráfica para aplicar los cambios."
