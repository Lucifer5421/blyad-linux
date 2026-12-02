# Catálogo de aplicaciones para desarrollo web

Блядь Linux incluye una base mínima para desarrollo web y ofrece el resto como
**opcional**. Nada del catálogo opcional se instala por defecto: la ISO solo
trae el instalador `blyad-webapps`, y tú decides qué marcar.

```sh
blyad-webapps            # menú interactivo (Versión A / niri)
blyad-webapps --list     # ver el catálogo completo sin instalar nada
blyad-webapps --dry-run  # ver qué comandos se ejecutarían
```

También está disponible con `Super+A` en niri y desde fuzzel («Aplicaciones
web»). Todo lo marcado se instala con `dnf` desde los repos oficiales de Fedora
45; las aplicaciones externas solo muestran instrucciones y nunca se ejecutan
solas.

## Estados

| Estado | Significado |
| --- | --- |
| **Incluida** | Ya viene en la ISO (base verificada de la distro). |
| **Opcional** | Está en los repos de Fedora 45 y se instala solo si la marcas. |
| **Externa** | No está en los repos de Fedora; el catálogo muestra cómo instalarla. |

## Base incluida

| Aplicación | Paquete(s) | Para qué |
| --- | --- | --- |
| Git | `git` | Control de versiones. |
| Nginx | `nginx` | Servidor web y proxy inverso. |
| PHP 8.x + FPM | `php php-fpm php-mysqlnd php-pgsql` | Backend PHP y conexión a MySQL/PostgreSQL. |
| MariaDB | `mariadb-server` | Base de datos MySQL compatible. |
| PostgreSQL | `postgresql-server` | Base de datos relacional. |
| Node.js + npm | `nodejs nodejs-npm` | JavaScript en servidor y tooling de frontend. |
| Composer | `composer` | Dependencias de PHP. |
| Hugo | `hugo` | Generador de sitios estáticos (blog de la distro). |
| Neovim | `neovim` | Editor en terminal. |
| Vim | `vim-enhanced` | Editor clásico. |
| Micro | `micro` | Editor sencillo en terminal. |
| Lazygit | `lazygit` | Interfaz TUI para Git. |
| btop | `btop` | Monitor de recursos. |
| Ranger | `ranger` | Gestor de archivos en terminal. |
| Podman | `podman` | Contenedores sin demonio. |

Estos paquetes ya están en la ISO; si los marcas, `dnf` confirma que están
instalados y no descarga nada nuevo.

## Editores y terminal

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `helix` | Helix | `helix` | Editor modal moderno con LSP integrado. |
| `zsh` | Zsh | `zsh` | Shell alternativo. |
| `tmux` | tmux | `tmux` | Multiplexor de terminal. |
| `ripgrep` | ripgrep | `ripgrep` | Búsqueda rápida en archivos. |
| `fd` | fd | `fd-find` | Búsqueda de archivos rápida. |
| `fzf` | fzf | `fzf` | Búsqueda difusa interactiva. |
| `jq` | jq | `jq` | Procesar JSON en la terminal. |
| `bat` | bat | `bat` | `cat` con resaltado y números de línea. |
| `tree` | tree | `tree` | Árbol de directorios. |
| `shellcheck` | ShellCheck | `shellcheck` | Linter de scripts de shell. |
| `delta` | git-delta | `git-delta` | Diffs legibles en Git. |
| `just` | just | `just` | Ejecutor de tareas tipo Makefile. |
| `direnv` | direnv | `direnv` | Variables de entorno por directorio. |
| `nushell` | Nushell | `nushell` | Shell con datos estructurados. |

## Frontend

| ID | Aplicación | Fuente | Para qué |
| --- | --- | --- | --- |
| `pnpm` | pnpm | `pnpm` | Gestor de paquetes eficiente. |
| `yarn` | Yarn | `yarnpkg` | Gestor de paquetes de Node. |
| `typescript` | TypeScript | `typescript` | Compilador de TypeScript. |
| `vite` | Vite | `pnpm dlx create-vite` | Servidor de desarrollo y build. |
| `playwright` | Playwright | `npm i -D @playwright/test` | Tests E2E en navegadores reales. |
| `cypress` | Cypress | `npm i -D cypress` | Tests E2E con interfaz gráfica. |
| `bun` | Bun | <https://bun.sh> | Runtime y gestor de paquetes alternativo. |
| `deno` | Deno | <https://deno.com> | Runtime seguro con TypeScript nativo. |

`vite`, `playwright` y `cypress` se instalan **por proyecto** (no globalmente)
para que cada repositorio fije su versión.

## Backend: Python

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `python-dev` | Cabeceras Python | `python3-devel` | Compilar extensiones nativas. |
| `pip` | pip | `python3-pip` | Instalar paquetes de Python. |
| `venv` | venv | `python3-virtualenv` | Entornos virtuales aislados. |
| `uv` | uv | `uv` | Instalador y gestor de proyectos ultrarrápido. |
| `pipx` | pipx | `pipx` | Instalar aplicaciones Python aisladas. |
| `poetry` | Poetry | `poetry` | Gestión de dependencias y empaquetado. |
| `hatch` | Hatch | `hatch` | Entornos y publicación de paquetes. |
| `ruff` | Ruff | `ruff` | Linter y formateador rápido. |
| `mypy` | mypy | `mypy` | Comprobación de tipos. |
| `pytest` | pytest | `pytest` | Tests unitarios. |
| `flake8` | Flake8 | `flake8` | Estilo y errores comunes. |
| `django` | Django | `python3-django` | Framework web completo. |
| `flask` | Flask | `python3-flask` | Microframework web. |
| `fastapi` | FastAPI | `python3-fastapi` | APIs asíncronas con tipos. |

## Backend: otros lenguajes

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `ruby` | Ruby + RubyGems | `ruby rubygems` | Backend Ruby (Rails, Sinatra). |
| `golang` | Go | `golang` | Servicios y CLIs compilados. |
| `rust` | Rust + Cargo | `rust` | Backend y tooling de alto rendimiento. |
| `java` | OpenJDK 25 | `java-25-openjdk-devel` | Backend Java (Spring, Quarkus). |
| `maven` | Maven | `maven` | Build de proyectos Java. |
| `dotnet` | .NET SDK 10 | `dotnet-sdk-10.0` | Backend C#/ASP.NET. |

## Datos

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `sqlite` | SQLite | `sqlite sqlite-devel` | Base de datos embebida y cabeceras. |
| `valkey` | Valkey | `valkey` | Caché y colas compatible con Redis. |

## Servidores y contenedores

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `httpd` | Apache httpd | `httpd` | Servidor web alternativo. |
| `caddy` | Caddy | `caddy` | Servidor con HTTPS automático. |
| `podman-compose` | podman-compose | `podman-compose` | `docker compose` con Podman. |
| `podman-docker` | podman-docker | `podman-docker` | Alias `docker` sobre Podman. |
| `buildah` | Buildah | `buildah` | Construir imágenes OCI. |
| `skopeo` | Skopeo | `skopeo` | Copiar/inspeccionar imágenes. |
| `toolbox` | Toolbox | `toolbox` | Entornos de desarrollo en contenedor. |
| `distrobox` | Distrobox | `distrobox` | Otras distros dentro de contenedores. |

## Calidad y navegadores

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `chromium` | Chromium | `chromium` | Navegador para probar y depurar. |
| `firefox` | Firefox | `firefox` | Navegador con DevTools. |
| `mkcert` | mkcert | `mkcert` | Certificados HTTPS locales de confianza. |
| `httpie` | HTTPie | `httpie` | Cliente HTTP legible para APIs. |

## Infraestructura y DevOps

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `gh` | GitHub CLI | `gh` | Repos, PRs e issues desde la terminal. |
| `ansible` | Ansible | `ansible` | Automatización y despliegue. |
| `helm` | Helm | `helm` | Paquetes de Kubernetes. |
| `kubectl` | kubectl | `kubernetes1.37-client` | Cliente de Kubernetes. |
| `opentofu` | OpenTofu | `opentofu` | Infraestructura como código. |
| `k9s` | k9s | `k9s` | TUI para Kubernetes. |
| `hyperfine` | hyperfine | `hyperfine` | Benchmarks de comandos. |

## Documentación y medios

| ID | Aplicación | Paquete | Para qué |
| --- | --- | --- | --- |
| `pandoc` | Pandoc | `pandoc-cli` | Convertir Markdown/LaTeX/HTML. |
| `imagemagick` | ImageMagick | `ImageMagick` | Procesar imágenes. |
| `mkdocs` | MkDocs | `mkdocs` | Documentación estática desde Markdown. |
| `ffmpeg` | FFmpeg | `ffmpeg-free` | Audio y vídeo (build libre de Fedora). |

## Externas (solo instrucciones)

| ID | Aplicación | Cómo se instala |
| --- | --- | --- |
| `vscodium` | VSCodium | Repositorio oficial: <https://vscodium.com> |
| `opencode` | OpenCode | `curl -fsSL https://opencode.ai/install \| bash` |
| `bun` | Bun | `curl -fsSL https://bun.sh/install \| bash` |
| `deno` | Deno | `curl -fsSL https://deno.land/install.sh \| sh` |
| `dbeaver` | DBeaver | <https://dbeaver.io/download/> |
| `postman` | Postman | <https://www.postman.com/downloads/> |

## Verificación

Todos los paquetes de las tablas «Opcional» fueron comprobados con
`dnf repoquery --available` en **Fedora 45 (x86_64)** el 2026-12-02. Los que no
existen en Fedora se movieron a «Externas» (por ejemplo `wget`, `pandoc`,
`redis`, `deno`, `bun`, `esbuild`, `gradle`) o se sustituyeron por su nombre
actual (`wget2-wget`, `pandoc-cli`, `valkey`, `java-25-openjdk-devel`,
`kubernetes1.37-client`).

El catálogo se puede actualizar sin recompilar la ISO: edita
`tools/blyad-webapps.sh` y vuelve a construir, o ejecuta el script desde el
repo en un sistema instalado.
