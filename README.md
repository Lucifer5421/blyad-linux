# Блядь Linux

Distribución Linux **no independiente** basada en **Fedora 45**, diseñada para
desarrollo web reproducible: el mismo stack en modo Live, tras la instalación y
en la VM del docente.

- **Versión A:** niri (Wayland, scrollable tiling)
- **Versión B:** i3 (X11)
- **Instalador:** Anaconda (incluido en la Live ISO)
- **Construcción:** `lorax` / `livemedia-creator` + kickstart
- **Documentación:** `README.tex` + `docs/identidad.tex` + `docs/investigacion.md` (XeLaTeX, soporte cirílico)
- **Blog:** Hugo (local `http://localhost/blog` y público en `.io`)

> Nota: el nombre «Блядь» es una palabra vulgar en ruso. Se mantiene por decisión
> explícita del autor del proyecto; ten en cuenta el contexto académico al entregarlo.

**Base elegida: Fedora 45.** El docente pidió indicar la distribución base. Se
descarta Arch porque está prohibido para esta práctica; Fedora tiene `dnf`,
`lorax`/`livemedia-creator`, kickstart y Anaconda en repos oficiales, y la VM de
trabajo ya está instalada y verificada. Detalles en `docs/investigacion.md`.

## Requisitos mínimos

| Concepto | Mínimo | Recomendado |
| --- | --- | --- |
| Arquitectura | x86_64 (BIOS o UEFI) | x86_64 con UEFI |
| CPU | 2 núcleos | 2–4 núcleos |
| RAM | 2 GB | 4 GB (el build usa 3 GB en la VM constructora) |
| Gráficos | 1024×768, VESA/VMSVGA | 1280×800 o más; 3D **desactivado** en VirtualBox |
| Almacenamiento | 8 GB para la ISO / USB · 20 GB para el sistema instalado | 32 GB o más |
| Red | Solo para construir/descargar (~1,4 GB de RPMs por ISO) | Conexión estable |
| VirtualBox | VMSVGA, 128 MB de VRAM, `accelerate3d=off` | 4096 MB RAM, 2 vCPU, IDE DVD |

Notas:

- La versión **A (niri/Wayland)** necesita un controlador DRM funcional; en
  VirtualBox se usa VMSVGA sin 3D acelerado (con `accelerate3d=on` la pantalla
  se congeló durante las pruebas).
- La versión **B (i3/X11)** funciona incluso con VESA básico: `Xorg.wrap` se
  ejecuta con derechos de root dentro del Live y `picom` usa el backend
  `xrender`, sin depender de GPU.
- Para **compilar** las ISOs se necesita además `/var/tmp` con al menos 10 GB
  libres, `lorax`, `pykickstart` y el ISO netinst de Fedora 45.

## Estado actual

| Entregable | Estado |
| --- | --- |
| Decisión de base + investigación | ✅ Fedora 45 (`docs/investigacion.md`) |
| Semana 1 — base funcional | ✅ ISO netinst arrancó en consola, instaló y reinició desde disco |
| Semana 2 — entorno | ✅ rice niri/i3, stack web y blog local probados en la VM instalada |
| Identidad / marca | ✅ 6 ejes en `docs/identidad.tex` + logo SVG/ASCII |
| `dev-setup.sh` modular | ✅ `dnf` (grupos `web`, `editors`, `services`, `full`); corrige SELinux, FastCGI y `pg_hba` |
| Configs niri / i3 | ✅ validadas con `niri validate` e `i3 -C`; se inyectan en la ISO |
| `build.sh` | ✅ migrado a `livemedia-creator`; `--validate` pasa sin errores |
| ISO A (niri) | ✅ Live ISO generada y verificada: arranca directo a niri sin login (Semana 3) |
| ISO B (i3) | ✅ Live ISO generada y verificada: arranca directo a i3 sin login (Semana 3) |
| Blog Hugo local + `.io` | ✅ local en `http://localhost/blog` · dominio confirmado: `otradistromas.io` (despliegue en Semana 4) |
| README.tex / identidad | ✅ PDFs regenerados en `docs/out/` |
| Video demo | ⚠️ pendiente de grabar |

## Estructura

```
.
├── README.md, README.tex        # índice y documentación técnica (XeLaTeX)
├── dev-setup.sh                 # instalación modular por grupos (dnf)
├── build.sh                     # construcción reproducible con livemedia-creator
├── docs/
│   ├── identidad.tex            # diseño conceptual (6 ejes)
│   ├── investigacion.md         # netinst, WM y live ISO (pedido por el docente)
│   └── virtualbox.md            # apunte del host Arch y la VM Fedora
├── brand/                       # logo.svg + arte ASCII
├── config/niri/config.kdl       # Versión A (Wayland), se inyecta en la ISO
├── config/i3/config             # Versión B (X11), se inyecta en la ISO
├── iso/
│   ├── kickstart/               # niri.ks, i3.ks y common.ks (Fedora)
│   └── out/                     # ISOs terminadas, logs y SHA256SUMS
├── blog/                        # sitio Hugo (tema propio)
├── scripts/first-boot.sh        # asistente de primer arranque
└── tools/install-dev-tools.sh   # instala Hugo + motor XeTeX (dnf o ~/.local/bin)
```

## Construcción (dentro de la VM Fedora 45)

```bash
sudo dnf -y install lorax pykickstart anaconda-tui qemu-kvm
# Descargar Fedora-Everything-netinst-x86_64-45-1.4.iso en ~/Descargas
./build.sh                 # ambas versiones
./build.sh --only niri     # solo Versión A
./build.sh --only i3       # solo Versión B
```

El resultado queda en `iso/out/BlyadLinux-niri.iso` e
`iso/out/BlyadLinux-i3.iso`. Si no hay `/dev/kvm`: `NO_VIRT=1 ./build.sh`.

`build.sh` inyecta `dev-setup.sh` y los dotfiles dentro del kickstart (codificados
en base64) para que la ISO sea autocontenida y reproducible.

## Descargas y verificación

Las ISOs terminadas son demasiado grandes para Git y cada una supera el límite
de 2 GiB por asset de GitHub Releases, por lo que se publican **divididas en dos
partes** como assets del Release `v1.0` y se listan en el blog
(`https://otradistromas.io/posts/descargas/`):

| Versión | Partes | SHA-256 de la ISO completa |
| --- | --- | --- |
| A (niri / Wayland) | `BlyadLinux-niri.iso.part00`, `.part01` | `83ecc145524c70fb6ca0d42e6fdc5512ef013cf759404347fd41eb2e8ce3c266` |
| B (i3 / X11) | `BlyadLinux-i3.iso.part00`, `.part01` | `66c5e535a47e5b18ae0a8ee966eac068cf29a21100285af3ac3acc5a34ae2ddb` |

Reconstrucción y verificación:

```bash
cat BlyadLinux-niri.iso.part0* > BlyadLinux-niri.iso   # o tools/reassemble-iso.sh
sha256sum -c SHA256SUMS.parts                         # partes descargadas
sha256sum -c SHA256SUMS                               # ISO reensamblada
```

Los ficheros `iso/out/SHA256SUMS` e `iso/out/SHA256SUMS.parts` están versionados.
Para probarlas sin grabar:

```bash
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-niri.iso -boot d
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-i3.iso -boot d
```

En ambas, el arranque entra directo al WM sin pedir login. La verificación se
hizo en VirtualBox headless consultando los procesos por SSH (`niri` + socket
Wayland en A; `Xorg` + `i3` + `picom` en B).

## Uso del script modular

Dentro del sistema Live o ya instalado:

```bash
sudo /usr/local/bin/dev-setup.sh --group full --wm niri
sudo /usr/local/bin/dev-setup.sh --group web --dry-run
```

Grupos: `web`, `editors`, `services`, `full`. Diferencias respecto a la versión
Arch: `dnf` en vez de `pacman`, `mariadb-server`/`postgresql-server`,
`php-mysqlnd`/`php-pgsql`, `nodejs-npm`, `vim-enhanced`, `ranger` en vez de
`yazi` (no está en Fedora 45) y **Podman** en vez de Docker.

## Bienvenida en terminal

Al arrancar en consola se muestra durante 5 segundos una pantalla de bienvenida
y luego entra el WM (sin pedir login). En una terminal ya iniciada —también por
SSH— se muestra una vez por sesión con los atajos de niri e i3. Para volver a
verla:

```bash
blyad-welcome
```

El script se instala en `/usr/local/bin/blyad-welcome` desde
`tools/blyad-welcome.sh`; `dev-setup.sh` también lo instala y añade el gancho a
`.bashrc`, `/etc/skel/.bashrc` y `/etc/motd`.

## Herramientas de documentación

```sh
./tools/install-dev-tools.sh
export PATH="$HOME/.local/bin:$PATH"
cd blog && hugo --minify
tectonic -X compile --outdir docs/out README.tex
```

Con `sudo` disponible, instala los paquetes oficiales de Fedora:
`hugo texlive-xetex texlive-collection-langcyrillic texlive-collection-latexextra`.

## Modelo de trabajo

`opencode/big-pickle` (gratuito), configurado en `~/.config/opencode/opencode.json`.
