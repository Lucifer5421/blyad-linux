#!/usr/bin/env python3
import gi, subprocess, shutil, threading, os, sys
gi.require_version('Gtk', '4.0')
gi.require_version('Adw', '1')
from gi.repository import Gtk, Adw, Gio, GLib, Pango

CATALOG = [
  ("git","Base incluida","Git","git","Control de versiones","base","git"),
  ("nginx","Base incluida","Nginx","nginx","Servidor web y proxy inverso","base","network-server"),
  ("php","Base incluida","PHP 8.x + FPM","php php-fpm php-mysqlnd php-pgsql","Backend PHP y conexión a MySQL/PostgreSQL","base","applications-development"),
  ("mariadb","Base incluida","MariaDB","mariadb-server","Base de datos MySQL compatible","base","server-database"),
  ("postgresql","Base incluida","PostgreSQL","postgresql-server","Base de datos relacional","base","server-database"),
  ("nodejs","Base incluida","Node.js + npm","nodejs nodejs-npm","JavaScript en servidor y tooling","base","nodejs"),
  ("composer","Base incluida","Composer","composer","Dependencias de PHP","base","applications-development"),
  ("hugo","Base incluida","Hugo","hugo","Generador de sitios estáticos","base","text-x-generic"),
  ("neovim","Base incluida","Neovim","neovim","Editor en terminal","base","nvim"),
  ("vim","Base incluida","Vim","vim-enhanced","Editor clásico","base","gvim"),
  ("micro","Base incluida","Micro","micro","Editor sencillo en terminal","base","text-editor"),
  ("lazygit","Base incluida","Lazygit","lazygit","Interfaz TUI para Git","base","git"),
  ("btop","Base incluida","btop","btop","Monitor de recursos","base","utilities-system-monitor"),
  ("ranger","Base incluida","Ranger","ranger","Gestor de archivos en terminal","base","system-file-manager"),
  ("podman","Base incluida","Podman","podman","Contenedores sin demonio","base","container"),

  ("helix","Editores y terminal","Helix","helix","Editor modal con LSP integrado","optional","text-editor"),
  ("zsh","Editores y terminal","Zsh","zsh","Shell alternativo","optional","utilities-terminal"),
  ("tmux","Editores y terminal","tmux","tmux","Multiplexor de terminal","optional","utilities-terminal"),
  ("ripgrep","Editores y terminal","ripgrep","ripgrep","Búsqueda rápida en archivos","optional","system-search"),
  ("fd","Editores y terminal","fd","fd-find","Búsqueda de archivos rápida","optional","system-search"),
  ("fzf","Editores y terminal","fzf","fzf","Búsqueda difusa interactiva","optional","system-search"),
  ("jq","Editores y terminal","jq","jq","Procesar JSON en la terminal","optional","text-x-script"),
  ("bat","Editores y terminal","bat","bat","cat con resaltado y números de línea","optional","text-x-generic"),
  ("tree","Editores y terminal","tree","tree","Árbol de directorios","optional","folder"),
  ("shellcheck","Editores y terminal","ShellCheck","shellcheck","Linter de scripts de shell","optional","text-x-script"),
  ("delta","Editores y terminal","git-delta","git-delta","Diffs legibles en Git","optional","git"),
  ("just","Editores y terminal","just","just","Ejecutor de tareas tipo Makefile","optional","system-run"),
  ("direnv","Editores y terminal","direnv","direnv","Variables de entorno por directorio","optional","folder"),
  ("nushell","Editores y terminal","Nushell","nushell","Shell con datos estructurados","optional","utilities-terminal"),

  ("pnpm","Frontend","pnpm","pnpm","Gestor de paquetes eficiente","optional","package-x-generic"),
  ("yarn","Frontend","Yarn","yarnpkg","Gestor de paquetes de Node","optional","package-x-generic"),
  ("typescript","Frontend","TypeScript","typescript","Compilador de TypeScript","optional","text-x-script"),
  ("vite","Frontend","Vite","pnpm dlx create-vite@latest","Servidor de desarrollo y build","external","applications-development"),
  ("playwright","Frontend","Playwright","npm i -D @playwright/test","Tests E2E en navegadores reales","external","applications-development"),
  ("cypress","Frontend","Cypress","npm i -D cypress","Tests E2E con interfaz gráfica","external","applications-development"),
  ("bun","Frontend","Bun","curl -fsSL https://bun.sh/install -o /tmp/bun.sh; sh /tmp/bun.sh","Runtime y gestor alternativo","external","applications-development"),
  ("deno","Frontend","Deno","curl -fsSL https://deno.land/install.sh -o /tmp/deno.sh; sh /tmp/deno.sh","Runtime seguro con TypeScript nativo","external","applications-development"),

  ("python-dev","Backend Python","Cabeceras Python","python3-devel","Compilar extensiones nativas","optional","applications-development"),
  ("pip","Backend Python","pip","python3-pip","Instalar paquetes de Python","optional","package-x-generic"),
  ("venv","Backend Python","venv","python3-virtualenv","Entornos virtuales aislados","optional","folder"),
  ("uv","Backend Python","uv","uv","Instalador y gestor de proyectos ultrarrápido","optional","package-x-generic"),
  ("pipx","Backend Python","pipx","pipx","Aplicaciones Python aisladas","optional","package-x-generic"),
  ("poetry","Backend Python","Poetry","poetry","Dependencias y empaquetado","optional","package-x-generic"),
  ("hatch","Backend Python","Hatch","hatch","Entornos y publicación de paquetes","optional","package-x-generic"),
  ("ruff","Backend Python","Ruff","ruff","Linter y formateador rápido","optional","text-x-script"),
  ("mypy","Backend Python","mypy","mypy","Comprobación de tipos","optional","text-x-script"),
  ("pytest","Backend Python","pytest","pytest","Tests unitarios","optional","applications-development"),
  ("flake8","Backend Python","Flake8","flake8","Estilo y errores comunes","optional","text-x-script"),
  ("django","Backend Python","Django","python3-django","Framework web completo","optional","applications-development"),
  ("flask","Backend Python","Flask","python3-flask","Microframework web","optional","applications-development"),
  ("fastapi","Backend Python","FastAPI","python3-fastapi","APIs asíncronas con tipos","optional","applications-development"),

  ("ruby","Backend otros","Ruby + RubyGems","ruby rubygems","Backend Ruby (Rails, Sinatra)","optional","applications-development"),
  ("golang","Backend otros","Go","golang","Servicios y CLIs compilados","optional","applications-development"),
  ("rust","Backend otros","Rust + Cargo","rust","Backend y tooling de alto rendimiento","optional","applications-development"),
  ("java","Backend otros","OpenJDK 25","java-25-openjdk-devel","Backend Java (Spring, Quarkus)","optional","applications-development"),
  ("maven","Backend otros","Maven","maven","Build de proyectos Java","optional","package-x-generic"),
  ("dotnet","Backend otros",".NET SDK 10","dotnet-sdk-10.0","Backend C#/ASP.NET","optional","applications-development"),

  ("sqlite","Datos","SQLite","sqlite sqlite-devel","Base de datos embebida y cabeceras","optional","server-database"),
  ("valkey","Datos","Valkey","valkey","Caché y colas compatible con Redis","optional","server-database"),
  ("httpd","Servidores y contenedores","Apache httpd","httpd","Servidor web alternativo","optional","network-server"),
  ("caddy","Servidores y contenedores","Caddy","caddy","Servidor con HTTPS automático","optional","network-server"),
  ("podman-compose","Servidores y contenedores","podman-compose","podman-compose","docker compose con Podman","optional","container"),
  ("podman-docker","Servidores y contenedores","podman-docker","podman-docker","Alias docker sobre Podman","optional","container"),
  ("buildah","Servidores y contenedores","Buildah","buildah","Construir imágenes OCI","optional","container"),
  ("skopeo","Servidores y contenedores","Skopeo","skopeo","Copiar e inspeccionar imágenes","optional","container"),
  ("toolbox","Servidores y contenedores","Toolbox","toolbox","Entornos de desarrollo en contenedor","optional","container"),
  ("distrobox","Servidores y contenedores","Distrobox","distrobox","Otras distros dentro de contenedores","optional","container"),

  ("chromium","Calidad y navegadores","Chromium","chromium","Navegador para probar y depurar","optional","web-browser"),
  ("firefox","Calidad y navegadores","Firefox","firefox","Navegador con DevTools","optional","firefox"),
  ("mkcert","Calidad y navegadores","mkcert","mkcert","Certificados HTTPS locales de confianza","optional","security-high"),
  ("httpie","Calidad y navegadores","HTTPie","httpie","Cliente HTTP legible para APIs","optional","network-transmit-receive"),

  ("gh","Infraestructura","GitHub CLI","gh","Repos, PRs e issues desde la terminal","optional","github"),
  ("ansible","Infraestructura","Ansible","ansible","Automatización y despliegue","optional","system-run"),
  ("helm","Infraestructura","Helm","helm","Paquetes de Kubernetes","optional","package-x-generic"),
  ("kubectl","Infraestructura","kubectl","kubernetes1.37-client","Cliente de Kubernetes","optional","applications-development"),
  ("opentofu","Infraestructura","OpenTofu","opentofu","Infraestructura como código","optional","applications-development"),
  ("k9s","Infraestructura","k9s","k9s","TUI para Kubernetes","optional","utilities-terminal"),
  ("hyperfine","Infraestructura","hyperfine","hyperfine","Benchmarks de comandos","optional","utilities-system-monitor"),

  ("pandoc","Documentación y medios","Pandoc","pandoc-cli","Convertir Markdown/LaTeX/HTML","optional","x-office-document"),
  ("imagemagick","Documentación y medios","ImageMagick","ImageMagick","Procesar imágenes","optional","image-x-generic"),
  ("mkdocs","Documentación y medios","MkDocs","mkdocs","Documentación estática desde Markdown","optional","x-office-document"),
  ("ffmpeg","Documentación y medios","FFmpeg","ffmpeg-free","Audio y vídeo (build libre de Fedora)","optional","video-x-generic"),

  ("vscodium","Externas","VSCodium","https://vscodium.com","Editor con repositorio oficial","external","text-editor"),
  ("opencode","Externas","OpenCode","curl -fsSL https://opencode.ai/install -o /tmp/opencode.sh; sh /tmp/opencode.sh","Agente de código en terminal","external","utilities-terminal"),
  ("dbeaver","Externas","DBeaver","https://dbeaver.io/download/","Cliente gráfico de bases de datos","external","server-database"),
  ("postman","Externas","Postman","https://www.postman.com/downloads/","Cliente gráfico de APIs","external","network-transmit-receive"),
]

# icon name overrides by id
ICON_OVERRIDES = {
  "nodejs":"nodejs","neovim":"nvim","vim":"gvim","firefox":"firefox","chromium":"chromium-browser",
  "git":"git","github":"github","gh":"github","vscode":"code","vscodium":"vscodium",
  "python-dev":"python","pip":"python","venv":"python","poetry":"python","django":"python","flask":"python","fastapi":"python","pytest":"python","mypy":"python","ruff":"python","flake8":"python",
  "golang":"go","rust":"rust","ruby":"ruby","java":"java","dotnet":"dotnet","maven":"applications-development",
  "postgresql":"postgresql","mariadb":"mariadb","sqlite":"sqlite","valkey":"redis",
  "docker":"docker","podman":"podman","podman-compose":"podman","podman-docker":"podman","buildah":"podman","skopeo":"podman",
  "nginx":"nginx","httpd":"apache","caddy":"caddy",
  "ffmpeg":"multimedia-video-player","imagemagick":"imagemagick",
}

def is_installed(pkgs, state):
    if state == "base":
        return True
    for p in pkgs.split():
        r = subprocess.run(["rpm","-q",p], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if r.returncode == 0:
            return True
    return False

class AppRow(Adw.ActionRow):
    def __init__(self, item, win):
        super().__init__()
        self.item = item
        self.win = win
        rid, cat, name, pkgs, desc, state, icon = item
        self.set_title(name)
        self.set_subtitle(f"{cat}  •  {desc}")
        self.set_activatable(False)
        icon_name = ICON_OVERRIDES.get(rid, icon)
        img = Gtk.Image.new_from_icon_name(icon_name)
        img.set_pixel_size(32)
        img.add_css_class("app-icon")
        self.add_prefix(img)

        self.status = Gtk.Label()
        self.status.add_css_class("dim-label")
        self.add_suffix(self.status)

        self.btn = Gtk.Button(valign=Gtk.Align.CENTER)
        self.btn.add_css_class("pill")
        self.btn.connect("clicked", self.on_action)
        self.add_suffix(self.btn)
        self.refresh()

    def refresh(self):
        rid, cat, name, pkgs, desc, state, icon = self.item
        inst = is_installed(pkgs, state)
        if state == "external":
            self.status.set_text("Externa")
            self.btn.set_label("Info")
            self.btn.set_sensitive(True)
            self.btn.remove_css_class("suggested-action")
            self.btn.remove_css_class("destructive-action")
        elif state == "base" or inst:
            self.status.set_text("Instalada" if state!="base" else "Incluida")
            self.btn.set_label("Desinstalar" if state!="base" else "Base")
            self.btn.set_sensitive(state!="base")
            self.btn.add_css_class("destructive-action")
            self.btn.remove_css_class("suggested-action")
        else:
            self.status.set_text("No instalada")
            self.btn.set_label("Instalar")
            self.btn.set_sensitive(True)
            self.btn.add_css_class("suggested-action")
            self.btn.remove_css_class("destructive-action")

    def on_action(self, _):
        rid, cat, name, pkgs, desc, state, icon = self.item
        if state == "external":
            self.win.show_external(name, pkgs)
            return
        if state == "base":
            return
        inst = is_installed(pkgs, state)
        if inst:
            self.win.confirm_uninstall(self)
        else:
            self.win.run_dnf(["install","-y"] + pkgs.split(), f"Instalando {name}", self)

class MainWindow(Adw.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app)
        self.set_title("Aplicaciones Web - Blyad Linux")
        self.set_default_size(980, 700)
        self.busy = False

        tv = Adw.ToolbarView()
        self.set_content(tv)
        hb = Adw.HeaderBar()
        tv.add_top_bar(hb)

        self.search_entry = Gtk.SearchEntry(placeholder_text="Buscar app, paquete o categoría...")
        self.search_entry.set_hexpand(True)
        self.search_entry.connect("search-changed", lambda *_: self.rebuild())
        hb.set_title_widget(self.search_entry)

        self.filter_dd = Gtk.DropDown.new_from_strings(["Todas","Instaladas","No instaladas","Base","Externas"])
        self.filter_dd.connect("notify::selected", lambda *_: self.rebuild())
        hb.pack_end(self.filter_dd)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        tv.set_content(box)

        self.toast_overlay = Adw.ToastOverlay()
        box.append(self.toast_overlay)

        self.progress = Gtk.ProgressBar(show_text=True)
        self.progress.set_visible(False)
        self.progress.add_css_class("osd")
        box.append(self.progress)

        sc = Gtk.ScrolledWindow(vexpand=True)
        self.toast_overlay.set_child(sc)
        self.listbox = Gtk.ListBox(selection_mode=Gtk.SelectionMode.NONE)
        self.listbox.add_css_class("boxed-list")
        self.listbox.set_margin_top(12); self.listbox.set_margin_bottom(12)
        self.listbox.set_margin_start(12); self.listbox.set_margin_end(12)
        sc.set_child(self.listbox)

        self.rows = []
        self.rebuild()
        self.apply_css()

    def apply_css(self):
        css = b"""
        window { background: rgba(30,30,46,0.96); }
        .app-icon { margin: 6px; }
        """
        prov = Gtk.CssProvider()
        prov.load_from_data(css)
        Gtk.StyleContext.add_provider_for_display(self.get_display(), prov, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

    def rebuild(self):
        while True:
            child = self.listbox.get_first_child()
            if not child: break
            self.listbox.remove(child)
        self.rows = []
        q = self.search_entry.get_text().strip().lower()
        filt = self.filter_dd.get_selected()
        cur_cat = None
        for item in CATALOG:
            rid, cat, name, pkgs, desc, state, icon = item
            inst = is_installed(pkgs, state)
            if q and q not in " ".join([rid,cat,name,pkgs,desc,state]).lower():
                continue
            if filt == 1 and not (inst or state=="base"): continue
            if filt == 2 and (inst or state=="base" or state=="external"): continue
            if filt == 3 and state!="base": continue
            if filt == 4 and state!="external": continue
            if cat != cur_cat:
                cur_cat = cat
                hdr = Gtk.Label(label=cat, xalign=0)
                hdr.add_css_class("heading")
                hdr.set_margin_top(16); hdr.set_margin_start(18); hdr.set_margin_bottom(4)
                self.listbox.append(hdr)
            row = AppRow(item, self)
            self.rows.append(row)
            self.listbox.append(row)

    def toast(self, msg):
        self.toast_overlay.add_toast(Adw.Toast.new(msg, 3))

    def show_external(self, name, info):
        dlg = Adw.MessageDialog(transient_for=self, heading=name, body=f"Instalación externa/manual:\n\n{info}")
        dlg.add_response("ok","Cerrar")
        dlg.set_default_response("ok")
        dlg.present()

    def confirm_uninstall(self, row):
        rid, cat, name, pkgs, desc, state, icon = row.item
        dlg = Adw.MessageDialog(transient_for=self, heading=f"Desinstalar {name}?", body=f"Se ejecutará: sudo dnf5 remove -y {pkgs}")
        dlg.add_response("cancel","Cancelar")
        dlg.add_response("remove","Desinstalar")
        dlg.set_response_appearance("remove", Adw.ResponseAppearance.DESTRUCTIVE)
        dlg.set_default_response("cancel")
        dlg.connect("response", self.on_uninstall_response, row)
        dlg.present()

    def on_uninstall_response(self, dlg, resp, row):
        if resp != "remove": return
        rid, cat, name, pkgs, desc, state, icon = row.item
        self.run_dnf(["remove","-y"] + pkgs.split(), f"Desinstalando {name}", row)

    def run_dnf(self, args, label, row):
        if self.busy:
            self.toast("Ya hay una operación en curso")
            return
        self.busy = True
        self.progress.set_visible(True)
        self.progress.set_text(label+"...")
        self.progress.pulse()
        self.toast(label+"...")
        def work():
            cmd = ["sudo","-A","dnf5"] + args
            env = os.environ.copy()
            env["SUDO_ASKPASS"] = "/tmp/.blyad_askpass"
            # ensure askpass exists
            ap = "/tmp/.blyad_askpass"
            try:
                with open(ap,"w") as f: f.write("#!/bin/sh\necho blyad\n")
                os.chmod(ap,0o700)
            except: pass
            p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=env)
            GLib.idle_add(self.on_done, p.returncode, p.stdout[-4000:], row, label)
        threading.Thread(target=work, daemon=True).start()
        # pulse while busy
        def pulse():
            if not self.busy: return False
            self.progress.pulse()
            return True
        GLib.timeout_add(150, pulse)

    def on_done(self, rc, out, row, label):
        self.busy = False
        self.progress.set_visible(False)
        if rc == 0:
            self.toast(label+" completado")
        else:
            self.toast(f"Error ({rc})")
            dlg = Adw.MessageDialog(transient_for=self, heading=f"Error en: {label}", body=out or "Sin salida")
            dlg.add_response("ok","Cerrar")
            dlg.present()
        for r in self.rows: r.refresh()

class App(Adw.Application):
    def __init__(self):
        super().__init__(application_id="org.blyad.webapps", flags=Gio.ApplicationFlags.FLAGS_NONE)
    def do_activate(self):
        win = self.props.active_window or MainWindow(self)
        win.present()

if __name__ == "__main__":
    app = App()
    app.run(sys.argv)
