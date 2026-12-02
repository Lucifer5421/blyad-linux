# Investigación previa (pedida por el docente)

Base elegida: **Fedora 45**. Arquitectura: **x86_64**. Fecha: 25/11/2026.

## 1. Netinst

- Fedora publica `Fedora-Everything-netinst-x86_64-45-1.4.iso` (~1,2 GB):
  arranca Anaconda y descarga los paquetes desde los repos oficiales durante la
  instalación. Es el equivalente funcional al `netinst` de Debian.
- También se puede regenerar una imagen de arranque con lorax:
  ```bash
  sudo dnf -y install lorax
  lorax -p Fedora -v 45 -r 45 \
    -s https://dl.fedoraproject.org/pub/fedora/linux/releases/45/Everything/x86_64/os/ \
    -s https://dl.fedoraproject.org/pub/fedora/linux/updates/45/Everything/x86_64/ \
    ./results/
  # resultado: ./results/images/boot.iso
  ```
- En Fedora el equivalente al `preseed` de Debian es **kickstart**
  (`pykickstart`). Nuestro plan de contingencia entrega `dev-setup.sh` sobre el
  ISO netinst oficial si falla la construcción de la ISO Live.
- Verificación de integridad (ya aplicada al netinst de la VM):
  ```bash
  gpgv --keyring fedora.gpg Fedora-Everything-45-1.4-x86_64-CHECKSUM
  grep netinst Fedora-Everything-45-1.4-x86_64-CHECKSUM \
    | sed 's/SHA256 (\([^)]*\)) = \([0-9a-f]*\)/\2  \1/' | sha256sum -c -
  ```
  El archivo `CHECKSUM` de Fedora usa formato BSD (`SHA256 (nombre) = hash`),
  así que `sha256sum -c CHECKSUM` directo no funciona; hay que convertir la línea.

## 2. Window Manager

Paquetes confirmados con `dnf repoquery` en Fedora 45:

| WM | Paquete | Versión | Sesión |
| --- | --- | --- | --- |
| niri (Versión A) | `niri` | 26.04-2.fc45 | Wayland, scrollable tiling |
| i3 (Versión B) | `i3` | 4.25.1-2.fc45 | X11, mosaico clásico |

Complementos: `waybar`, `fuzzel`, `kitty`, `xdg-desktop-portal-wlr` (niri);
`i3status`, `dmenu`, `picom`, `xorg-x11-xinit` (i3). Se descartan GNOME, KDE y
XFCE por ser DE completos, no WM.

**Nota:** en Fedora 45 no están disponibles `yazi`, `vscodium` ni `docker` en
los repos oficiales. Se usan `ranger`/`micro`, VSCodium desde su fuente oficial
(opcional) y `podman` (compatible con la sintaxis de Docker). `yazi` y
`VBoxLinuxAdditions.run` quedan fuera del alcance de esta migración.

## 3. Live ISO

- Herramienta oficial: `livemedia-creator` (paquete `lorax`) + kickstart.
  Comando mínimo:
  ```bash
  sudo livemedia-creator --make-iso \
    --iso=/ruta/Fedora-Everything-netinst-x86_64-45-1.4.iso \
    --ks=iso/kickstart/niri.ks
  ```
- Requisitos del kickstart para ISO Live:
  `dracut-config-generic`, `dracut-live`, `-dracut-config-rescue`,
  `grub2-efi-x64`, `syslinux`, `part / --size=...`, `network --bootproto=dhcp
  --activate` y `rootpw`. Sin `autopart` (lmc crea primero la imagen de disco)
  y sin `shutdown`/`reboot`/`halt` en el kickstart fuente: `build.sh` añade
  `shutdown` automáticamente solo en modo KVM (obligatorio para
  `livemedia-creator`); con `--no-virt` se omite porque Anaconda corre en la
  VM anfitriona y apagaría la máquina de trabajo.
- Personalización en `%post`: se inyectan `dev-setup.sh` y los dotfiles desde
  `build.sh` codificados en base64, se crea el usuario `blyad`, se habilita
  autologin y se configura phpMyAdmin con nginx + php-fpm.
- Modo sin virtualización: `--no-virt` (usa Anaconda directo; requiere
  `anaconda-tui`). Con `/dev/kvm` disponible se usa qemu, que es lo recomendado.
- SELinux: las versiones actuales de lorax soportan `enforcing`; si aparecen
  denegaciones, se puede ejecutar la compilación en `permissive` temporalmente.
- Resultado: `iso/out/BlyadLinux-niri.iso` e `iso/out/BlyadLinux-i3.iso`.

### Notas de construcción en este entorno (Semana 3)

- El host tiene poca memoria y zram lleno; una VM constructora de 6 GiB era
  eliminada por el OOM killer (`VBoxHeadless`). Se redujo a 3 GiB, se añadió un
  swapfile de 6 GiB vía loop y se fijó `oom_score_adj=-900` al proceso de la VM.
- Con `--no-virt`, Anaconda espera ENTER al terminar. En la VM headless se envía
  `VBoxManage controlvm ... keyboardputscancode 1c 9c` periódicamente; así la
  instalación llega a `Complete!` sin `shutdown` (que apagaría la anfitriona).
- `livemedia-creator` ejecuta `fallocate --dig-holes` sobre la imagen de disco;
  **vboxsf no soporta esa operación**. Por eso `BUILD_DIR` debe estar en el
  filesystem nativo de la VM (`/var/tmp/blyad-build`), como hace
  `iso/build/week1/run-build-novirt.sh`. La ISO final se copia a `iso/out/`
  (que sí admite escritura normal).
- `phpMyAdmin` no se incluye en `%packages`: Anaconda resuelve dependencias
  antes de crear `/bin/sh` y la transacción falla. Se instala en `%post` con
  `dnf`, junto con los ajustes verificados en la Semana 2.
- No reintentar el ensamblado con `--disk-image`: esa ruta usa `kpartx` y espera
  una imagen **particionada**, mientras Anaconda `--no-virt` produce un filesystem
  ext4 simple (`lmc-disk-*.img`). Con `--no-virt` sin `--disk-image`, lorax monta
  esa imagen en loop directamente; por eso hay que repetir la build con
  `BUILD_DIR` nativo cuando falla el empaquetado final.
- Fedora Live usa **kmscon** en `tty1`, no `agetty`: el shell de autologin es
  `pts/0` y tiene `XDG_SESSION_TYPE=tty`, por lo que la comprobación
  `tty = /dev/tty1` del `.bash_profile` nunca arrancaba el WM. La corrección
  definitiva comprueba `loginctl show-session "$XDG_SESSION_ID" -p Seat
  --value = seat0` y ejecuta el WM de la variante (`__WM__` se sustituye por
  `niri` o `i3`). Un servicio `blyad-wm.service` con `TTYPath=/dev/tty1` no
  sirve: `niri` recibe SIGHUP y libseat no puede abrir la sesión (se requiere
  una sesión real de logind con `seat0`).
- La ISO aún mostraba `localhost-live login:`: la tarea exige **arranque directo
  al WM**. Fedora 45 usa `kmsconvt@tty1.service` (`kmscon --vt=tty1
  --no-switchvt`), cuyo `login` por defecto es `/bin/login -p`. Se añade
  `/usr/local/bin/blyad-autologin` (`exec /bin/login -f blyad`) y
  `/etc/kmscon/kmscon.conf` con `login=/usr/local/bin/blyad-autologin` para que
  la sesión de consola se abra sola y el `.bash_profile` entre al WM.

### Verificación visual de niri y credenciales (corrección final)

- Comprobar solo los procesos por SSH no basta: `niri` estaba activo con
  socket Wayland pero **`niri msg outputs` devolvía `{}`** y la captura de
  pantalla era negra. Causa: `kmscon` es cliente de libseat y conserva el master
  de DRM (`kmscon ... Display pci-0000:00:02.0[Virtual-1] ... [drm2d]`), además
  de que `niri` se lanzaba sin `--session` (modo "no main compositor").
- Corrección en la Versión A: enmascarar `kmsconvt@tty1.service`, usar
  `agetty --autologin blyad` y ejecutar `dbus-run-session -- niri --session`
  con `NO_AT_BRIDGE=1` (evita los avisos de `org.a11y.Bus`). En VirtualBox hay
  que activar **VMSVGA + Aceleración 3D**: con 3D off, `niri` 26.04 rechaza el
  renderizador software (`software EGL renderers are skipped`) y no crea
  salidas. Con 3D on se verificó `Virtual-1 1280x800` y se abrió una ventana
  `kitty` (`niri msg --json windows` → `app_id: kitty`) visible en la captura.
- Los avisos restantes (`no EDID property`, `vblank throttle`) son artefactos
  del monitor virtual y no afectan al funcionamiento.
- Credenciales: como en las Live de Fedora, `blyad`/`blyad` es una contraseña
  **temporal de la sesión Live**, asignada en RAM por un `ExecStartPost` de
  `livesys-late.service`. La imagen guarda la cuenta bloqueada (`passwd -l`).
  `blyad-firstboot.service` elimina esa cuenta (si sigue bloqueada) y desactiva
  `sshd` en el primer arranque del sistema instalado, donde Anaconda pide al
  usuario crear la suya. Así el sistema instalado no trae credenciales por
  defecto.

## Fuentes

- Documentación oficial de lorax / livemedia-creator:
  https://github.com/rhinstaller/lorax/blob/master/docs/livemedia-creator.rst
- Wiki de pruebas de Fedora (lorax netinst):
  https://fedoraproject.org/wiki/QA:Testcase_lorax_netinst
- Catálogo de paquetes de Fedora 45:
  https://packages.fedoraproject.org/
- Repositorios oficiales Fedora 45 Everything / updates (URLs usadas en los
  kickstarts).

## 4. Verificación de la Semana 1 (base funcional)

Estado: **completado** el 26/11/2026 en la VM `BlyadLinux-Test` de VirtualBox.

1. Entorno de compilación: `lorax-45.4-1`, `pykickstart-3.77-1`,
   `anaconda-tui-45.30-1` y `qemu-kvm-11.1.3-1` instalados en Fedora 45.
2. ISO de arranque generada con `lorax` desde los repos oficiales:
   `iso/out/BlyadLinux-netinst.iso` (1,2 GB, etiqueta `BlyadLinux-45-x86_64`).
   La URL de `updates` correcta incluye `Everything`:
   `https://dl.fedoraproject.org/pub/fedora/linux/updates/45/Everything/x86_64/`.
3. El ISO generado arrancó en **consola** y mostró el instalador Anaconda
   (`INSTALACIÓN DE BLYADLINUX 45`).
4. Para automatizar la instalación base se copió el ISO y se modificó su
   `grub.cfg` (en `iso/build/week1/`) con
   `inst.ks=cdrom:/ks.cfg`; el kickstart usa `autopart --type=plain` porque en
   Fedora 45 los únicos tipos válidos son `lvm`, `btrfs` y `plain`.
5. Anaconda instaló 416 paquetes del grupo `@core`, reinició y el sistema
   arrancó **desde disco** con `fedora login:`. Se verificó sesión de `blyad`:
   `uid=1000(blyad)`, grupo `wheel`, kernel `7.3.4-300.fc45.x86_64`.
6. Dominio confirmado por el estudiante: **`otradistromas.io`**. Se usa como
   `baseURL` canónico de Hugo en `blog/hugo.toml` y en `HOME_URL` del
   `/etc/os-release` inyectado por el kickstart (`common.ks`). El despliegue DNS
   se hará en la Semana 4; si falla, se permite el subdominio del proveedor.

## 5. Verificación de la Semana 2 (entorno sobre la base instalada)

Estado: **completado** el 26/11/2026 en `BlyadLinux-Test` (SSH NAT
`127.0.0.1:2222 → :22`).

1. Rice: `dev-setup.sh --group full --wm i3` y luego `--wm niri`. Los dotfiles
   quedan en `~/.config/i3/config` y `~/.config/niri/config.kdl`.
   Validación: `i3 -C` → `I3_OK`; `niri validate` → `config is valid`.
2. Stack web activo: `nginx`, `php-fpm`, `mariadb`, `postgresql`, `sshd` y
   `vsftpd` en `active`. Versiones: PHP 8.5.13, Node 22.23.1, npm 10.9.8,
   MariaDB 12.3.2, PostgreSQL 18.3.
3. Blog local: Hugo 0.170.0 generó 11 páginas en
   `/usr/share/nginx/html/blog` con `--baseURL http://localhost/blog/`;
   `curl http://127.0.0.1/blog/` devuelve 200 y el título `Блядь Linux`.
4. `http://127.0.0.1/phpmyadmin/` devuelve 200 y
   `http://127.0.0.1/dbtest.php` muestra `MariaDB: 12.3.2-MariaDB` y
   `PostgreSQL: PostgreSQL 18.3`.
5. Tres correos aplicados y ya integrados en `dev-setup.sh`:
   `setsebool -P httpd_can_network_connect_db on`, `fastcgi_pass` vía
   `/run/php-fpm/www.sock` (no `127.0.0.1:9000`) y `pg_hba.conf` con
   `scram-sha-256` en lugar de `ident` para TCP. El script además crea el
   usuario/base `blyad` en ambos gestores e instala `web/dbtest.php`.
6. **Re-verificación (26/11/2026, diagnóstico previo a la Semana 3):**
   `systemctl is-active` devuelve `active` para los seis servicios; las cuatro
   rutas `/`, `/blog/`, `/phpmyadmin/` y `/dbtest.php` devuelven HTTP 200;
   `dbtest.php` muestra MariaDB 12.3.2 y PostgreSQL 18.3; `getenforce` →
   `Enforcing` con `httpd_can_network_connect_db --> on`; `pg_hba.conf` usa
   `scram-sha-256`; `i3 -C` y `niri validate` terminan con código 0; el blog
   tiene 11 archivos y `dev-setup.sh --group full --wm i3 --dry-run` termina
   con código 0. Semana 2 queda confirmada como **funcional**.

## 6. Semana 3 — ISOs Live A/B con arranque directo al WM

Estado: **completado** el 26/11/2026. Las ISOs se construyeron dentro de la VM
constructora con `livemedia-creator --make-iso --no-virt` y los kickstarts
`niri.ks`, `i3.ks` y `common.ks` de `iso/kickstart/`.

1. **CONSTRUCCIÓN.** `build.sh --validate` termina sin errores para ambas
   variantes. Con `--no-virt` el build necesita `BUILD_DIR=/var/tmp/blyad-build`
   (vboxsf no soporta `fallocate --dig-holes`) y un bucle de ENTER para que
   Anaconda confirme el final de la instalación; está en
   `tools/enter-loop.sh`. Copiar el resultado con `cp` desde `/var/tmp` a vboxsf
   falla con `EXDEV`, por lo que `build.sh` usa `cat` (`commit 94d8681`).
2. **A — niri (Wayland).** `BlyadLinux-niri.iso` arranca sin login: sesión
   `seat0` de `blyad`, `dbus-run-session -- niri` y socket
   `/run/user/1000/wayland-1`. Verificado por SSH en la ISO terminada.
3. **B — i3 (X11).** `BlyadLinux-i3.iso` arranca sin login: `kmsconvt@tty1`
   activo, sesión `seat0`, `startx /usr/bin/i3 -- :0`, `Xorg`, `i3`, `picom`,
   `i3bar` e `i3status`. Verificado por SSH en la ISO terminada.
4. **DIAGNÓSTICO DE B.** El primer arranque directo fallaba porque la sesión
   kmscon usa `--no-switchvt` y no recibe una VT propia: Xorg no podía abrir
   `/dev/tty0` y el shell salía, por lo que kmscon reintentaba el login cinco
   veces y se apagaba. Solución: `/etc/X11/Xwrapper.config` con
   `allowed_users=anybody` y `needs_root_rights=yes` (Xorg.wrap queda con
   setuid). Además `picom` necesita `backend = "xrender"` en Fedora 45.
   Ambos ajustes están en el `%post` de `common.ks`.
5. **AUTENTICIDAD Y PUBLICACIÓN.** `iso/out/SHA256SUMS` contiene los hashes de
   las dos ISOs terminadas y `iso/out/SHA256SUMS.parts` los de las partes
   publicadas. Cada ISO supera el límite de 2 GiB por asset de GitHub Releases,
   así que se divide en dos partes con `split -b 1500M` y se reensambla con
   `tools/reassemble-iso.sh` (o `cat ...part0* > ...iso`). Las ISOs no se
   versionan en Git por su tamaño; se publican como assets del Release `v1.0` y
   se enlazan desde el blog en `otradistromas.io`.

## 7. Catálogo web y perfil visual (Versión A / niri)

Estado: **en verificación** el 02/12/2026. Se añadió el catálogo interactivo
`blyad-webapps` (Bash puro, sin `dialog`/`whiptail`), documentado en
`docs/aplicaciones-web.md`. Muestra las herramientas por categorías, marca las
incluidas y deja todas las opcionales desmarcadas; sólo ejecuta `dnf` con la
selección confirmada. Los paquetes se validaron contra los repos de Fedora 45
con `dnf repoquery` y las aplicaciones externas (VSCodium, OpenCode, Bun, Deno,
DBeaver, Postman) únicamente muestran instrucciones. En la Live se comprobó una
instalación real pequeña (`blyad-webapps --install just --yes`), que instaló
`just` y `fzf` sin tocar el resto.

También se incorporó el perfil visual de `niri-dotfiles-main.zip`: kitty,
NvChad, fastfetch y cava en `/home/blyad/.config`, más la fuente Nerd
`Cascadia Code NF`. Se descartó el `config.kdl` del ZIP porque fijaba monitores
`eDP-1`/`HDMI-A-1` y dependía de DankMaterialShell, y su `.zshrc` por exigir
Oh My Zsh y Powerlevel10k. La configuración de niri, los atajos `Super+A` /
`Super+I` y las credenciales Live no cambian. Antes de recompilar se corrigió
que los colores de `blyad-welcome` y `blyad-webapps` se imprimían como
`\033[...]` literales; ahora usan secuencias ANSI reales y el catálogo se pagina
con `less`.
