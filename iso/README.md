# Construcción de ISOs (Fedora 45)

## Kickstarts activos (`kickstart/`)

| Archivo | Función |
| --- | --- |
| `kickstart/niri.ks` | Versión A: paquetes Wayland/niri + stack web + Anaconda |
| `kickstart/i3.ks` | Versión B: paquetes X11/i3 + stack web + Anaconda |
| `kickstart/common.ks` | `%post` compartido: inyección de scripts/dotfiles, usuario `blyad`, autologin, bases de datos, blog y limpieza Live |

`build.sh` sustituye los marcadores `__DEV_SETUP_B64__`, `__NIRI_CONFIG_B64__` e
`__I3_CONFIG_B64__` por el contenido real codificado en base64, concatena el
kickstart de la variante con `common.ks`, lo aplana con `ksflatten` y llama a
`livemedia-creator --make-iso`.

## Construcción

Dentro de la VM Fedora 45:

```sh
sudo dnf -y install lorax pykickstart anaconda-tui qemu-kvm
# Descargar Fedora-Everything-netinst-x86_64-45-1.4.iso en ~/Descargas
cd ..
./build.sh              # ambas ISOs
./build.sh --only niri  # solo Versión A
NO_VIRT=1 ./build.sh    # si no hay /dev/kvm
```

Salida: `iso/out/BlyadLinux-niri.iso` e `iso/out/BlyadLinux-i3.iso`.

> Usuario del Live: `blyad`, contraseña `blyad`, miembro de `wheel` (sudo pide
> contraseña). `root` no tiene contraseña en la ISO, como en las Live oficiales.

## Prueba

```sh
qemu-system-x86_64 -m 4096 -cdrom iso/out/BlyadLinux-niri.iso -boot d
# o desde el host con VirtualBox: tools/boot-test-iso.sh
```

## Verificación de las ISOs terminadas (26/11/2026)

Ambas ISOs se probaron arrancándolas desde DVD virtual en VirtualBox **headless**
y entrando por SSH (el Live incluye `sshd` y el usuario `blyad`/`blyad`):

- **A — `BlyadLinux-niri.iso`:** sesión `seat0`, `dbus-run-session -- niri`,
  proceso `niri` y socket `/run/user/1000/wayland-1`. Sin prompt de login.
- **B — `BlyadLinux-i3.iso`:** sesión `seat0`, `kmsconvt@tty1.service` activo,
  `startx → Xorg → i3`, `picom`, `i3bar` e `i3status`. Sin prompt de login.

La variante B necesitó dos ajustes propios del Live: `/etc/X11/Xwrapper.config`
con `allowed_users=anybody` y `needs_root_rights=yes` (la sesión kmscon usa
`--no-switchvt` y no recibe una VT propia, así que Xorg no puede abrir
`/dev/tty0` como usuario) y un `picom.conf` con `backend = "xrender"` para que
el compositor no falle en Fedora 45. Ambos están en `common.ks`.

Los hashes publicados están en `out/SHA256SUMS`.

## Legado (no usado)

Los directorios `profile-niri/` y `profile-i3/` son los antiguos perfiles
`archiso`/`mkarchiso` de la primera versión del proyecto. Se conservan como
referencia histórica, pero **no intervienen en la compilación actual**: la base
es Fedora y el archivo de configuración son los kickstarts de arriba.
