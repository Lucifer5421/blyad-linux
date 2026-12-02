#!/usr/bin/env bash
# Блядь Linux - catálogo interactivo de aplicaciones para desarrollo web.
# No instala nada por defecto: primero muestra todo y solo ejecuta dnf con lo
# que el usuario marque. Pensado para la Versión A (niri), pero funciona en
# cualquier Fedora con sudo.
#
# Uso:
#   blyad-webapps                 menú interactivo
#   blyad-webapps --list          catálogo completo, sin instalar
#   blyad-webapps --install ID... instala por ID (ej: pnpm,uv,gh)
#   blyad-webapps --all           marca todas las opcionales
#   blyad-webapps --dry-run       muestra los comandos sin ejecutarlos
#   blyad-webapps --yes           no pide confirmación
set -euo pipefail

DRY_RUN=0
ASSUME_YES=0
MODE="interactive"
INSTALL_IDS=""
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/blyad"
LOG="$LOG_DIR/blyad-webapps.log"

# Formato: id|categoría|nombre|paquetes o fuente|descripción|estado
# estado: base (ya incluida) | optional (repo Fedora) | external (instrucciones)
CATALOG=(
  "git|Base incluida|Git|git|Control de versiones|base"
  "nginx|Base incluida|Nginx|nginx|Servidor web y proxy inverso|base"
  "php|Base incluida|PHP 8.x + FPM|php php-fpm php-mysqlnd php-pgsql|Backend PHP y conexión a MySQL/PostgreSQL|base"
  "mariadb|Base incluida|MariaDB|mariadb-server|Base de datos MySQL compatible|base"
  "postgresql|Base incluida|PostgreSQL|postgresql-server|Base de datos relacional|base"
  "nodejs|Base incluida|Node.js + npm|nodejs nodejs-npm|JavaScript en servidor y tooling|base"
  "composer|Base incluida|Composer|composer|Dependencias de PHP|base"
  "hugo|Base incluida|Hugo|hugo|Generador de sitios estáticos|base"
  "neovim|Base incluida|Neovim|neovim|Editor en terminal|base"
  "vim|Base incluida|Vim|vim-enhanced|Editor clásico|base"
  "micro|Base incluida|Micro|micro|Editor sencillo en terminal|base"
  "lazygit|Base incluida|Lazygit|lazygit|Interfaz TUI para Git|base"
  "btop|Base incluida|btop|btop|Monitor de recursos|base"
  "ranger|Base incluida|Ranger|ranger|Gestor de archivos en terminal|base"
  "podman|Base incluida|Podman|podman|Contenedores sin demonio|base"

  "helix|Editores y terminal|Helix|helix|Editor modal con LSP integrado|optional"
  "zsh|Editores y terminal|Zsh|zsh|Shell alternativo|optional"
  "tmux|Editores y terminal|tmux|tmux|Multiplexor de terminal|optional"
  "ripgrep|Editores y terminal|ripgrep|ripgrep|Búsqueda rápida en archivos|optional"
  "fd|Editores y terminal|fd|fd-find|Búsqueda de archivos rápida|optional"
  "fzf|Editores y terminal|fzf|fzf|Búsqueda difusa interactiva|optional"
  "jq|Editores y terminal|jq|jq|Procesar JSON en la terminal|optional"
  "bat|Editores y terminal|bat|bat|cat con resaltado y números de línea|optional"
  "tree|Editores y terminal|tree|tree|Árbol de directorios|optional"
  "shellcheck|Editores y terminal|ShellCheck|shellcheck|Linter de scripts de shell|optional"
  "delta|Editores y terminal|git-delta|git-delta|Diffs legibles en Git|optional"
  "just|Editores y terminal|just|just|Ejecutor de tareas tipo Makefile|optional"
  "direnv|Editores y terminal|direnv|direnv|Variables de entorno por directorio|optional"
  "nushell|Editores y terminal|Nushell|nushell|Shell con datos estructurados|optional"

  "pnpm|Frontend|pnpm|pnpm|Gestor de paquetes eficiente|optional"
  "yarn|Frontend|Yarn|yarnpkg|Gestor de paquetes de Node|optional"
  "typescript|Frontend|TypeScript|typescript|Compilador de TypeScript|optional"
  "vite|Frontend|Vite|pnpm dlx create-vite@latest|Servidor de desarrollo y build|external"
  "playwright|Frontend|Playwright|npm i -D @playwright/test|Tests E2E en navegadores reales|external"
  "cypress|Frontend|Cypress|npm i -D cypress|Tests E2E con interfaz gráfica|external"
  "bun|Frontend|Bun|curl -fsSL https://bun.sh/install -o /tmp/bun.sh; sh /tmp/bun.sh|Runtime y gestor alternativo|external"
  "deno|Frontend|Deno|curl -fsSL https://deno.land/install.sh -o /tmp/deno.sh; sh /tmp/deno.sh|Runtime seguro con TypeScript nativo|external"

  "python-dev|Backend Python|Cabeceras Python|python3-devel|Compilar extensiones nativas|optional"
  "pip|Backend Python|pip|python3-pip|Instalar paquetes de Python|optional"
  "venv|Backend Python|venv|python3-virtualenv|Entornos virtuales aislados|optional"
  "uv|Backend Python|uv|uv|Instalador y gestor de proyectos ultrarrápido|optional"
  "pipx|Backend Python|pipx|pipx|Aplicaciones Python aisladas|optional"
  "poetry|Backend Python|Poetry|poetry|Dependencias y empaquetado|optional"
  "hatch|Backend Python|Hatch|hatch|Entornos y publicación de paquetes|optional"
  "ruff|Backend Python|Ruff|ruff|Linter y formateador rápido|optional"
  "mypy|Backend Python|mypy|mypy|Comprobación de tipos|optional"
  "pytest|Backend Python|pytest|pytest|Tests unitarios|optional"
  "flake8|Backend Python|Flake8|flake8|Estilo y errores comunes|optional"
  "django|Backend Python|Django|python3-django|Framework web completo|optional"
  "flask|Backend Python|Flask|python3-flask|Microframework web|optional"
  "fastapi|Backend Python|FastAPI|python3-fastapi|APIs asíncronas con tipos|optional"

  "ruby|Backend otros|Ruby + RubyGems|ruby rubygems|Backend Ruby (Rails, Sinatra)|optional"
  "golang|Backend otros|Go|golang|Servicios y CLIs compilados|optional"
  "rust|Backend otros|Rust + Cargo|rust|Backend y tooling de alto rendimiento|optional"
  "java|Backend otros|OpenJDK 25|java-25-openjdk-devel|Backend Java (Spring, Quarkus)|optional"
  "maven|Backend otros|Maven|maven|Build de proyectos Java|optional"
  "dotnet|Backend otros|.NET SDK 10|dotnet-sdk-10.0|Backend C#/ASP.NET|optional"

  "sqlite|Datos|SQLite|sqlite sqlite-devel|Base de datos embebida y cabeceras|optional"
  "valkey|Datos|Valkey|valkey|Caché y colas compatible con Redis|optional"

  "httpd|Servidores y contenedores|Apache httpd|httpd|Servidor web alternativo|optional"
  "caddy|Servidores y contenedores|Caddy|caddy|Servidor con HTTPS automático|optional"
  "podman-compose|Servidores y contenedores|podman-compose|podman-compose|docker compose con Podman|optional"
  "podman-docker|Servidores y contenedores|podman-docker|podman-docker|Alias docker sobre Podman|optional"
  "buildah|Servidores y contenedores|Buildah|buildah|Construir imágenes OCI|optional"
  "skopeo|Servidores y contenedores|Skopeo|skopeo|Copiar e inspeccionar imágenes|optional"
  "toolbox|Servidores y contenedores|Toolbox|toolbox|Entornos de desarrollo en contenedor|optional"
  "distrobox|Servidores y contenedores|Distrobox|distrobox|Otras distros dentro de contenedores|optional"

  "chromium|Calidad y navegadores|Chromium|chromium|Navegador para probar y depurar|optional"
  "firefox|Calidad y navegadores|Firefox|firefox|Navegador con DevTools|optional"
  "mkcert|Calidad y navegadores|mkcert|mkcert|Certificados HTTPS locales de confianza|optional"
  "httpie|Calidad y navegadores|HTTPie|httpie|Cliente HTTP legible para APIs|optional"

  "gh|Infraestructura|GitHub CLI|gh|Repos, PRs e issues desde la terminal|optional"
  "ansible|Infraestructura|Ansible|ansible|Automatización y despliegue|optional"
  "helm|Infraestructura|Helm|helm|Paquetes de Kubernetes|optional"
  "kubectl|Infraestructura|kubectl|kubernetes1.37-client|Cliente de Kubernetes|optional"
  "opentofu|Infraestructura|OpenTofu|opentofu|Infraestructura como código|optional"
  "k9s|Infraestructura|k9s|k9s|TUI para Kubernetes|optional"
  "hyperfine|Infraestructura|hyperfine|hyperfine|Benchmarks de comandos|optional"

  "pandoc|Documentación y medios|Pandoc|pandoc-cli|Convertir Markdown/LaTeX/HTML|optional"
  "imagemagick|Documentación y medios|ImageMagick|ImageMagick|Procesar imágenes|optional"
  "mkdocs|Documentación y medios|MkDocs|mkdocs|Documentación estática desde Markdown|optional"
  "ffmpeg|Documentación y medios|FFmpeg|ffmpeg-free|Audio y vídeo (build libre de Fedora)|optional"

  "vscodium|Externas|VSCodium|https://vscodium.com|Editor con repositorio oficial|external"
  "opencode|Externas|OpenCode|curl -fsSL https://opencode.ai/install -o /tmp/opencode.sh; sh /tmp/opencode.sh|Agente de código en terminal|external"
  "dbeaver|Externas|DBeaver|https://dbeaver.io/download/|Cliente gráfico de bases de datos|external"
  "postman|Externas|Postman|https://www.postman.com/downloads/|Cliente gráfico de APIs|external"
)

COUNT=${#CATALOG[@]}
declare -A SELECTED=()

if [[ -t 1 ]]; then
  C=$'\033[1;33m'; D=$'\033[1;34m'; G=$'\033[0;32m'; R=$'\033[0m'; B=$'\033[1m'
else
  C=''; D=''; G=''; R=''; B=''
fi

log() { printf '%s[блядь]%s %s\n' "$C" "$R" "$*"; }
die() { printf '%s[блядь] ERROR:%s %s\n' "$C" "$R" "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: blyad-webapps [opciones]

Sin opciones abre el catálogo interactivo. No se instala nada hasta que
selecciones aplicaciones y confirmes.

  --list              Muestra todas las aplicaciones y su estado.
  --install ID...     Instala por ID (separados por comas o espacios).
  --all               Marca todas las aplicaciones opcionales.
  --dry-run           Muestra los comandos dnf sin ejecutarlos.
  --yes               No pide confirmación final.
  -h, --help          Muestra esta ayuda.

Ejemplos:
  blyad-webapps --list
  blyad-webapps --install pnpm,uv,gh --yes
  blyad-webapps --all --dry-run

La base de la distro (nginx, PHP, MariaDB, PostgreSQL, Node, Git, etc.) ya
viene incluida. Las aplicaciones externas solo muestran instrucciones.
EOF
}

split_record() {
  local rec="${CATALOG[$1]}"
  IFS='|' read -r R_ID R_CAT R_NAME R_PKGS R_DESC R_STATE <<< "$rec"
}

pkg_installed() {
  local p
  for p in $1; do
    rpm -q "$p" >/dev/null 2>&1 || return 1
  done
  return 0
}

status_label() {
  case "$R_STATE" in
    base)     printf 'incluida' ;;
    external) printf 'externa' ;;
    optional)
      if pkg_installed "$R_PKGS"; then printf 'instalada'; else printf 'opcional'; fi
      ;;
  esac
}

print_table() {
  local i last_cat="" num=0
  printf '\n%sCatálogo de desarrollo web — Блядь Linux%s\n' "$B" "$R"
  printf 'La base ya está incluida. Nada opcional se instala sin marcarlo.\n'
  for ((i = 0; i < COUNT; i++)); do
    split_record "$i"
    if [[ "$R_CAT" != "$last_cat" ]]; then
      printf '\n%s== %s ==%s\n' "$D" "$R_CAT" "$R"
      printf '%-4s %-17s %-24s %-10s %s\n' "#" "ID" "APLICACIÓN" "ESTADO" "PAQUETE / FUENTE"
      last_cat="$R_CAT"
    fi
    num=$((num + 1))
    printf '%-4s %-17s %-24s %-10s %s\n' \
      "$num" "$R_ID" "$R_NAME" "$(status_label)" "$R_PKGS"
  done
  printf '\n'
}

show_catalog_paged() {
  if [[ -t 1 ]] && command -v less >/dev/null 2>&1; then
    {
      printf '%sCatálogo completo%s — recorre con las flechas/rueda; q para volver a la selección.\n' "$B" "$R"
      print_table
    } | less -R
  else
    print_table
  fi
}

select_by_number() {
  local n="$1" idx
  [[ "$n" =~ ^[0-9]+$ ]] || { log "Número inválido: $n"; return 1; }
  idx=$((n - 1))
  if (( idx < 0 || idx >= COUNT )); then
    log "Número fuera de rango: $n"
    return 1
  fi
  split_record "$idx"
  if [[ "$R_STATE" == "external" ]]; then
    log "$R_NAME es externa: se mostrarán instrucciones, no se instalará con dnf."
  fi
  SELECTED[$idx]=1
}

parse_selection() {
  local answer="$1" tok a b n
  answer="${answer//,/ }"
  for tok in $answer; do
    case "$tok" in
      a|A|all|todo|todas)
        for ((n = 0; n < COUNT; n++)); do
          split_record "$n"
          [[ "$R_STATE" != "base" ]] && SELECTED[$n]=1
        done
        ;;
      n|N|none|ninguna) SELECTED=() ;;
      q|Q|salir) exit 0 ;;
      *-*)
        a="${tok%-*}"; b="${tok#*-}"
        if [[ "$a" =~ ^[0-9]+$ && "$b" =~ ^[0-9]+$ ]]; then
          for ((n = a; n <= b; n++)); do select_by_number "$n" || true; done
        else
          log "Rango inválido: $tok"
        fi
        ;;
      *) select_by_number "$tok" || true ;;
    esac
  done
}

select_by_id() {
  local wanted="$1" i found=0
  for ((i = 0; i < COUNT; i++)); do
    split_record "$i"
    if [[ "$R_ID" == "$wanted" ]]; then
      SELECTED[$i]=1
      found=1
      break
    fi
  done
  (( found )) || die "ID desconocido: $wanted (usa --list)"
}

selected_indices() {
  local i
  for ((i = 0; i < COUNT; i++)); do
    [[ -n "${SELECTED[$i]:-}" ]] && echo "$i"
  done
}

print_summary() {
  local i any=0
  printf '\n%sSelección%s\n' "$B" "$R"
  for i in $(selected_indices); do
    split_record "$i"
    printf '  - %-24s [%s]\n' "$R_NAME" "$(status_label)"
    any=1
  done
  (( any )) || printf '  (ninguna aplicación)\n'
  printf '\n'
}

confirm() {
  (( ASSUME_YES )) && return 0
  local ok
  read -rp "¿Instalar la selección? [s/N] " ok
  [[ "$ok" =~ ^[sSyY]$ ]]
}

as_root() {
  if (( EUID == 0 )); then "$@"; else sudo "$@"; fi
}

enable_service() {
  local svc="$1"
  as_root systemctl enable --now "$svc" >/dev/null 2>&1 || \
    log "Aviso: no se pudo habilitar $svc (puede necesitar configuración manual)."
}

post_install() {
  local i
  for i in $(selected_indices); do
    split_record "$i"
    [[ "$R_STATE" == "external" ]] && continue
    case "$R_ID" in
      mariadb)
        [[ -d /var/lib/mysql/mysql ]] || \
          as_root mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null 2>&1 || true
        enable_service mariadb
        ;;
      postgresql)
        [[ -f /var/lib/pgsql/data/PG_VERSION ]] || \
          as_root postgresql-setup --initdb >/dev/null 2>&1 || true
        enable_service postgresql
        ;;
      nginx|php|httpd|caddy|valkey)
        case "$R_ID" in
          php) enable_service php-fpm ;;
          *) enable_service "$R_ID" ;;
        esac
        ;;
    esac
  done
}

do_install() {
  local i p
  local -A pkgset=()
  local -a pkgs=()

  for i in $(selected_indices); do
    split_record "$i"
    [[ "$R_STATE" == "external" ]] && continue
    for p in $R_PKGS; do pkgset[$p]=1; done
  done

  if (( ${#pkgset[@]} )); then
    for p in "${!pkgset[@]}"; do pkgs+=("$p"); done
    if (( DRY_RUN )); then
      log "dry-run: dnf -y install ${pkgs[*]}"
    else
      mkdir -p "$LOG_DIR"
      log "Instalando ${#pkgs[@]} paquete(s). Registro: $LOG"
      printf '\n=== %s ===\n' "$(date -Is)" >> "$LOG"
      as_root dnf -y install "${pkgs[@]}" 2>&1 | tee -a "$LOG"
      post_install
    fi
  else
    log "No hay paquetes de Fedora en la selección; nada que instalar con dnf."
  fi

  local shown=0
  for i in $(selected_indices); do
    split_record "$i"
    [[ "$R_STATE" == "external" ]] || continue
    if (( shown == 0 )); then
      printf '\n%sAplicaciones externas (instalación manual)%s\n' "$B" "$R"
      shown=1
    fi
    printf '  %-22s %s\n' "$R_NAME" "$R_PKGS"
  done
  (( shown )) && printf '\n'

  log "Listo. Abre una terminal nueva si cambiaste de shell."
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list) MODE="list"; shift ;;
    --install)
      shift
      MODE="install"
      while [[ $# -gt 0 && "$1" != --* ]]; do
        INSTALL_IDS+="$1 "
        shift
      done
      [[ -n "$INSTALL_IDS" ]] || die "--install necesita al menos un ID"
      ;;
    --all) MODE="all"; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --yes) ASSUME_YES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opción desconocida: $1 (usa --help)" ;;
  esac
done

case "$MODE" in
  list)
    print_table
    exit 0
    ;;
  install)
    INSTALL_IDS="${INSTALL_IDS//,/ }"
    for id in $INSTALL_IDS; do select_by_id "$id"; done
    print_summary
    confirm || { log "Cancelado."; exit 0; }
    do_install
    ;;
  all)
    for ((i = 0; i < COUNT; i++)); do
      split_record "$i"
      [[ "$R_STATE" != "base" ]] && SELECTED[$i]=1
    done
    print_summary
    confirm || { log "Cancelado."; exit 0; }
    do_install
    ;;
  interactive)
    show_catalog_paged
    while :; do
      printf '\nEscribe números separados por espacios o comas (ej: 16 18 20-24).\n'
      printf '  l = ver el catálogo completo | a = todas las opcionales | n = ninguna | q = salir\n'
      read -rp "Selección: " answer || exit 0
      case "$answer" in
        l|L) show_catalog_paged; continue ;;
        "") continue ;;
        *) break ;;
      esac
    done
    parse_selection "$answer"
    print_summary
    confirm || { log "Cancelado."; exit 0; }
    do_install
    ;;
esac
