# Parte común de Блядь Linux. build.sh concatena este bloque después de
# niri.ks / i3.ks y sustituye los marcadores __*_B64__ por el contenido
# real de dev-setup.sh y de las configuraciones de los WM.
%post --interpreter=/bin/bash
set -x
exec > /var/log/blyad-setup.log 2>&1

# 1) Herramientas del proyecto dentro de la ISO
install -d -m 0755 /usr/local/share/blyad-linux/config/niri
install -d -m 0755 /usr/local/share/blyad-linux/config/i3
install -d -m 0755 /usr/local/share/blyad-linux/web
echo '__DEV_SETUP_B64__' | base64 -d > /usr/local/bin/dev-setup.sh
echo '__NIRI_CONFIG_B64__' | base64 -d > /usr/local/share/blyad-linux/config/niri/config.kdl
echo '__I3_CONFIG_B64__' | base64 -d > /usr/local/share/blyad-linux/config/i3/config
echo '__DBTEST_B64__' | base64 -d > /usr/local/share/blyad-linux/web/dbtest.php
echo '__WELCOME_B64__' | base64 -d > /usr/local/bin/blyad-welcome
echo '__WEBAPPS_CLI_B64__' | base64 -d > /usr/local/bin/blyad-webapps-cli
echo '__WEBAPPS_GUI_B64__' | base64 -d > /usr/local/bin/blyad-webapps-gui
echo '__WEBAPPS_WRAPPER_B64__' | base64 -d > /usr/local/bin/blyad-webapps
echo '__PERSIST_B64__' | base64 -d > /usr/local/bin/blyad-persist
echo '__SETTINGS_B64__' | base64 -d > /usr/local/bin/blyad-settings
chmod 0755 /usr/local/bin/dev-setup.sh
chmod 0755 /usr/local/bin/blyad-welcome
chmod 0755 /usr/local/bin/blyad-webapps-cli
chmod 0755 /usr/local/bin/blyad-webapps-gui
chmod 0755 /usr/local/bin/blyad-webapps
chmod 0755 /usr/local/bin/blyad-persist
chmod 0755 /usr/local/bin/blyad-settings
chmod 0644 /usr/local/share/blyad-linux/config/niri/config.kdl
chmod 0644 /usr/local/share/blyad-linux/config/i3/config
chmod 0644 /usr/local/share/blyad-linux/web/dbtest.php

# 2) Identidad de la distro
cat > /etc/os-release <<'EOF'
NAME="Блядь Linux"
ID=blyad
ID_LIKE=fedora
PRETTY_NAME="Блядь Linux (base Fedora 45)"
VERSION_ID=1.0
HOME_URL="https://otradistromas.io"
DOCUMENTATION_URL="https://otradistromas.io/blog"
EOF

# 3) Usuario de la Live (SIN contraseña en la imagen) y sudo.
# La contraseña temporal sólo se asigna al arrancar la Live (livesys-late).
# En el sistema instalado, Anaconda crea el usuario y la contraseña del que
# descarga la ISO; la cuenta live se elimina en el primer arranque.
useradd -m -u 1000 -G wheel -s /bin/bash blyad 2>/dev/null || true
passwd -l blyad
cat > /usr/local/bin/blyad-live-password.sh <<'EOF'
#!/bin/sh
# Ejecutado por livesys-late.service: ÚNICAMENTE en sesiones Live.
echo 'blyad:blyad' | chpasswd
EOF
chmod 0755 /usr/local/bin/blyad-live-password.sh
mkdir -p /etc/systemd/system/livesys-late.service.d
cat > /etc/systemd/system/livesys-late.service.d/10-blyad-live-password.conf <<'EOF'
[Service]
ExecStartPost=/usr/local/bin/blyad-live-password.sh
EOF
cat > /usr/local/bin/blyad-firstboot.sh <<'EOF'
#!/bin/sh
# Limpieza del sistema instalado: no dejar usuario ni sshd por defecto.
grep -qw 'rd.live.image' /proc/cmdline && exit 0   # estamos en la Live
if passwd -S blyad 2>/dev/null | grep -q ' L '; then
  userdel -r blyad 2>/dev/null || userdel blyad 2>/dev/null || true
fi
systemctl disable --now sshd.service 2>/dev/null || true
systemctl disable blyad-firstboot.service 2>/dev/null || true
EOF
chmod 0755 /usr/local/bin/blyad-firstboot.sh
cat > /etc/systemd/system/blyad-firstboot.service <<'EOF'
[Unit]
Description=Quitar el usuario live por defecto en el sistema instalado
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/blyad-firstboot.sh

[Install]
WantedBy=multi-user.target
EOF
systemctl enable blyad-firstboot.service
cat > /etc/sudoers.d/10-blyad <<'EOF'
%wheel ALL=(ALL) ALL
EOF
chmod 0440 /etc/sudoers.d/10-blyad

# 4) Autologin en tty1 y arranque directo al WM instalado
mkdir -p /etc/systemd/system/getty@tty1.service.d
cat > /etc/systemd/system/getty@tty1.service.d/autologin.conf <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin blyad --noclear %I $TERM
EOF
if [ "__WM__" = niri ]; then
  # kmscon es cliente de libseat y retiene el master de DRM: niri se quedaría
  # sin salidas (niri msg outputs vacío, pantalla negra). La Versión A usa la
  # VT real de agetty y niri --session para tomar seat0 y el render node.
  systemctl mask kmsconvt@tty1.service
  systemctl enable getty@tty1.service
fi
cat > /etc/skel/.bash_profile <<'EOF'
# Блядь Linux: entrar directamente al WM en la sesión de consola.
# En B (i3) Fedora Live usa kmscon en tty1: el shell es pts/0, así que se
# comprueba seat0 en logind (no el nombre del tty). En A (niri) se usa agetty.
WM_VARIANT="__WM__"
if [ -z "$DISPLAY" ] && { [ -z "$XDG_SESSION_TYPE" ] || [ "$XDG_SESSION_TYPE" = tty ]; } && [ -z "$SSH_CONNECTION" ]; then
  seat="$(loginctl show-session "${XDG_SESSION_ID:-0}" -p Seat --value 2>/dev/null)"
  if [ "$seat" = "seat0" ]; then
    # Bienvenida de 5 s en la consola; no pide usuario ni contraseña.
    command -v blyad-welcome >/dev/null 2>&1 && blyad-welcome --brief
    if [ "$WM_VARIANT" = niri ] && command -v niri >/dev/null 2>&1; then
      export XDG_SESSION_TYPE=wayland
      export XDG_CURRENT_DESKTOP=niri
      export NO_AT_BRIDGE=1
      exec dbus-run-session -- niri --session
    elif [ "$WM_VARIANT" = i3 ] && command -v startx >/dev/null 2>&1 && command -v i3 >/dev/null 2>&1; then
      exec startx /usr/bin/i3 -- :0
    fi
  fi
fi
# Si no se ejecutó el WM (SSH u otra terminal), cargar .bashrc.
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
EOF
install -m 0644 -o blyad -g blyad /etc/skel/.bash_profile /home/blyad/.bash_profile

# Bienvenida también en shells interactivos que no lanzan WM (SSH, tty sin seat0).
cat >> /etc/skel/.bashrc <<'EOF'

# Блядь Linux: pantalla de bienvenida y atajos de teclado (una vez por sesión).
case $- in
  *i*)
    if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ -z "${BLYAD_WELCOME_SHOWN:-}" ]; then
      command -v blyad-welcome >/dev/null 2>&1 && blyad-welcome
    fi
    ;;
esac
EOF
install -m 0644 -o blyad -g blyad /etc/skel/.bashrc /home/blyad/.bashrc

# Mensaje del día para accesos por SSH/consola.
cat > /etc/motd <<'EOF'
Блядь Linux — Fedora 45. Escribe `blyad-welcome` para ver los atajos de teclado.
EOF

# Fedora 45 arranca kmscon (no agetty) en tty1; en la Versión A se enmascara
# para que niri pueda tomar la VT/DRM. Autologin para entrar directo al WM sin
# pedir usuario/contraseña; el .bash_profile detecta seat0 y lanza niri (A) o
# i3 (B).
cat > /usr/local/bin/blyad-autologin <<'EOF'
#!/bin/sh
exec /bin/login -f blyad
EOF
chmod 0755 /usr/local/bin/blyad-autologin
cat > /etc/kmscon/kmscon.conf <<'EOF'
login=/usr/local/bin/blyad-autologin
EOF

# La sesión kmscon (--no-switchvt) no recibe una VT propia, así que Xorg
# no puede abrir /dev/tty0 como usuario. En la Live se permite Xorg.wrap
# con derechos de root; es el comportamiento habitual de las imágenes Live.
mkdir -p /etc/X11
cat > /etc/X11/Xwrapper.config <<'EOF'
allowed_users=anybody
needs_root_rights=yes
EOF
chmod 4755 /usr/libexec/Xorg.wrap 2>/dev/null || true

# picom necesita backend explícito en Fedora 45 (xrender funciona sin GPU).
install -d -m 0755 -o blyad -g blyad /home/blyad/.config/picom
cat > /home/blyad/.config/picom/picom.conf <<'EOF'
backend = "xrender";
EOF
chown blyad:blyad /home/blyad/.config/picom/picom.conf

# Carpetas de usuario por defecto (Descargas, Documentos, Música, Imágenes, Vídeos...)
# para que la Live y el sistema instalado (vía /etc/skel) las traigan como cualquier distro.
install -d -m 0755 /etc/skel/.config
cat > /etc/skel/.config/user-dirs.dirs <<'EOF'
XDG_DESKTOP_DIR="$HOME/Desktop"
XDG_DOWNLOAD_DIR="$HOME/Downloads"
XDG_TEMPLATES_DIR="$HOME/Templates"
XDG_PUBLICSHARE_DIR="$HOME/Public"
XDG_DOCUMENTS_DIR="$HOME/Documents"
XDG_MUSIC_DIR="$HOME/Music"
XDG_PICTURES_DIR="$HOME/Pictures"
XDG_VIDEOS_DIR="$HOME/Videos"
EOF
cat > /etc/skel/.config/user-dirs.locale <<'EOF'
en_US
EOF
for d in Desktop Downloads Templates Public Documents Music Pictures Videos; do
  install -d -m 0755 "/etc/skel/$d"
  install -d -m 0755 -o blyad -g blyad "/home/blyad/$d"
done
install -d -m 0755 -o blyad -g blyad /home/blyad/.config
install -m 0644 -o blyad -g blyad /etc/skel/.config/user-dirs.dirs /home/blyad/.config/user-dirs.dirs
install -m 0644 -o blyad -g blyad /etc/skel/.config/user-dirs.locale /home/blyad/.config/user-dirs.locale

install -d -m 0755 -o blyad -g blyad /home/blyad/.config/niri /home/blyad/.config/i3
install -m 0644 -o blyad -g blyad /usr/local/share/blyad-linux/config/niri/config.kdl /home/blyad/.config/niri/config.kdl
install -m 0644 -o blyad -g blyad /usr/local/share/blyad-linux/config/i3/config /home/blyad/.config/i3/config

# Perfil visual completo ML4W adaptado (solo Versión A): se extrae en /home/blyad.
# No se pisa la config de niri propia de Блядь Linux ni la configuración de zsh;
# los atajos propios se mantienen en config/niri/config.kdl.
if [ "__WM__" = niri ]; then
  echo '__VISUAL_B64__' | base64 -d | tar -xz -C /home/blyad
  # Restaurar config niri de la distro (por si el zip trae hypr/ml4w)
  install -d -m 0755 -o blyad -g blyad /home/blyad/.config/niri
  install -m 0644 -o blyad -g blyad /usr/local/share/blyad-linux/config/niri/config.kdl /home/blyad/.config/niri/config.kdl
  # Fondos de pantalla incluidos en dotfiles/visual/Pictures/Wallpapers
  install -d -m 0755 -o blyad -g blyad /home/blyad/Pictures/Wallpapers
  chown -R blyad:blyad /home/blyad/Pictures 2>/dev/null || true
  # skwd-wall: daemon de wallpaper (reemplaza swaybg). Habilitado para el usuario blyad.
  install -d -m 0755 /home/blyad/.config/systemd/user/default.target.wants
  ln -sfn /usr/lib/systemd/user/skwd-walld.service \
    /home/blyad/.config/systemd/user/default.target.wants/skwd-walld.service
  chown -R blyad:blyad /home/blyad/.config /home/blyad/.bashrc /home/blyad/.gtkrc-2.0 /home/blyad/.Xresources 2>/dev/null || true
  chown -R blyad:blyad /home/blyad/.config/kitty /home/blyad/.config/nvim \
    /home/blyad/.config/fastfetch /home/blyad/.config/cava /home/blyad/.config/rofi \
    /home/blyad/.config/waybar /home/blyad/.config/systemd 2>/dev/null || true
  # Pre-sincroniza NvChad si hay red; si falla, lazy.nvim lo hará al abrir nvim.
  runuser -u blyad -- env HOME=/home/blyad TERM=xterm-256color \
    timeout 300 nvim --headless '+Lazy! sync' +qa! >/dev/null 2>&1 || true
fi
# Propagar el perfil visual/base al sistema instalado (el usuario real se crea
# desde /etc/skel al instalar; el usuario live 'blyad' se elimina en firstboot).
if [ "__WM__" = niri ]; then
  install -d -m 0755 /etc/skel/.config
  cp -a /home/blyad/.config/. /etc/skel/.config/ 2>/dev/null || true
  cp -a /home/blyad/.bashrc /home/blyad/.bash_profile /home/blyad/.gtkrc-2.0 /home/blyad/.Xresources /etc/skel/ 2>/dev/null || true
  cp -a /home/blyad/.zshrc /etc/skel/ 2>/dev/null || true
  # Fondos y carpetas de usuario en el skel (sin sobreescribir configs ya copiadas)
  for d in Desktop Downloads Templates Public Documents Music Pictures Videos; do
    install -d -m 0755 "/etc/skel/$d"
  done
  cp -a /home/blyad/Pictures/Wallpapers/. /etc/skel/Pictures/Wallpapers/ 2>/dev/null || true
  # El tar visual puede sobrescribir .bashrc; asegurar bloque de bienvenida.
  for rc in /home/blyad/.bashrc /etc/skel/.bashrc; do
    if [ -f "$rc" ] && ! grep -q 'BLYAD_WELCOME_SHOWN' "$rc" 2>/dev/null; then
      cat >> "$rc" <<'BLYADEOF'

# Блядь Linux: pantalla de bienvenida y atajos de teclado (una vez por sesión).
case $- in
  *i*)
    if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ -z "${BLYAD_WELCOME_SHOWN:-}" ]; then
      command -v blyad-welcome >/dev/null 2>&1 && blyad-welcome
    fi
    ;;
esac
BLYADEOF
    fi
  done
  chown -R root:root /etc/skel
fi
chown -R blyad:blyad /home/blyad

# Entradas visibles en fuzzel (solo Versión A / niri): catálogo de apps web e
# instalador. liveinst.desktop viene con NoDisplay=true, por eso se crea una
# entrada propia que abre kitty para poder pedir sudo.
if [ "__WM__" = niri ]; then
  cat > /usr/share/applications/blyad-webapps.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Aplicaciones web
Comment=Catálogo de desarrollo web (no instala nada por defecto)
Exec=kitty -e blyad-webapps
Icon=applications-development
Terminal=false
Categories=Development;
EOF
  cat > /usr/share/applications/blyad-instalar.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Instalar Блядь Linux
Comment=Instalar la distro en el disco con Anaconda
Exec=kitty -e sudo liveinst
Icon=system-software-install
Terminal=false
Categories=System;
EOF
  cat > /usr/share/applications/blyad-persist.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Habilitar persistencia (USB)
Comment=Guarda tus archivos, apps y configuraciones entre reinicios en modo Live
Exec=kitty -e sudo blyad-persist
Icon=drive-harddisk
Terminal=false
Categories=System;
EOF
  cat > /usr/share/applications/blyad-settings.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Ajustes de Blyad Linux
Comment=Red, Wi-Fi, Bluetooth, sonido, fondo y pantalla
Exec=blyad-settings
Icon=preferences-system
Terminal=false
Categories=Settings;System;
EOF
  chmod 0644 /usr/share/applications/blyad-webapps.desktop /usr/share/applications/blyad-instalar.desktop /usr/share/applications/blyad-persist.desktop /usr/share/applications/blyad-settings.desktop

  # Repo Brave para actualizaciones post-instalación
  if [ ! -f /etc/yum.repos.d/brave-browser.repo ]; then
    cat > /etc/yum.repos.d/brave-browser.repo <<'BRAVEREPO'
[brave-browser]
name=Brave Browser
enabled=1
autorefresh=1
baseurl=https://brave-browser-rpm-release.s3.brave.com/$basearch/
gpgkey=https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
gpgcheck=1
BRAVEREPO
  fi
fi

# 5) Bases de datos y phpMyAdmin con nginx + php-fpm
# phpMyAdmin se instala aquí (no en %packages): Anaconda resuelve las
# dependencias antes de crear /bin/sh en el root de destino.
dnf -y install phpMyAdmin >/dev/null 2>&1 || true
mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null 2>&1 || true
postgresql-setup --initdb >/dev/null 2>&1 || true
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
cat > /etc/nginx/default.d/blog.conf <<'EOF'
location /blog {
    alias /usr/share/blyad-linux/blog/;
    index index.html;
}
EOF
install -d -m 0755 /usr/share/blyad-linux/blog
cat > /usr/share/blyad-linux/blog/index.html <<'EOF'
<!doctype html><html lang="es"><meta charset="utf-8">
<title>Блядь Linux — blog</title>
<h1>Блядь Linux</h1><p>Tu entorno, igual en todas partes.</p>
<p>Esta página se sustituye por el sitio Hugo en la fase del blog.</p>
EOF

# 6) Aplicar los ajustes verificados en la Semana 2 (SELinux, pg_hba, dbtest)
/usr/local/bin/dev-setup.sh --group web --wm __WM__ >/dev/null 2>&1 || true

# 7) Limpieza propia de una imagen Live
passwd -d root
rm -f /var/lib/systemd/random-seed
rm -f /boot/*-rescue*
rm -f /etc/machine-id
: > /etc/machine-id
: > /etc/fstab
echo 'vartmp /var/tmp tmpfs defaults 0 0' >> /etc/fstab
systemctl enable tmp.mount 2>/dev/null || true
releasever=$(rpm -q --qf '%{version}\n' --whatprovides system-release)
basearch=$(uname -i)
rpm --import "/etc/pki/rpm-gpg/RPM-GPG-KEY-fedora-$releasever-$basearch" 2>/dev/null || true
mandb >/dev/null 2>&1 || true
rm -f /var/lib/rpm/__db*
%end
