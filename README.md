# Блядь Linux

Distribución Linux **no independiente** basada en **Arch Linux**, diseñada para
desarrollo web reproducible: el mismo stack en modo Live, tras la instalación y
en la VM del docente.

- **Versión A:** niri (Wayland, scrollable tiling)
- **Versión B:** i3 (X11, `i3-wm`)
- **Instalador:** `archinstall` (aceptado por la tarea para base Arch)
- **Construcción:** `archiso` / `mkarchiso`
- **Documentación:** `README.tex` + `docs/identidad.tex` (XeLaTeX, soporte cirílico)
- **Blog:** Hugo (local `http://localhost/blog` y público en `.io`)

> Nota: el nombre «Блядь» es una palabra vulgar en ruso. Se mantiene por decisión
> explícita del autor del proyecto; ten en cuenta el contexto académico al entregarlo.

## Estado actual

| Entregable | Estado |
| --- | --- |
| Identidad / marca | ✅ borrador (Arch + niri) |
| `dev-setup.sh` modular | ✅ borrador (pacman, grupos) |
| Configs niri / i3 | ✅ mínimas |
| `build.sh` | ✅ funcional (`archiso`, requiere el paquete instalado) |
| ISO A (niri) | 🔨 compilándose con `mkarchiso` |
| ISO B (i3) | ⬜ perfil listo, pendiente de compilar |
| Blog Hugo local + `.io` | ✅ tema propio y build local verificados · ⚠️ dominio pendiente |
| README.tex / video | ✅ toolchain local instalada · ⚠️ PDF y video pendientes |

## Estructura

```
.
├── README.md, README.tex    # índice y documentación técnica (XeLaTeX)
├── dev-setup.sh             # instalación modular por grupos (pacman)
├── build.sh                 # construcción reproducible con mkarchiso
├── docs/                    # diseño conceptual y guías
├── brand/                   # logo.svg + arte ASCII
├── config/niri/config.kdl   # Versión A (Wayland)
├── config/i3/config         # Versión B (X11)
├── iso/                     # perfiles archiso por versión
├── blog/                    # sitio Hugo (tema propio, sin dependencias externas)
├── scripts/                 # asistente de primer arranque
└── tools/install-dev-tools.sh  # instala Hugo + motor XeTeX (pacman o ~/.local/bin)
```

## Herramientas de documentación

Si no tienes sudo sin contraseña, el script instala Hugo y Tectonic (motor XeTeX)
en `~/.local/bin` sin tocar el sistema:

```sh
./tools/install-dev-tools.sh
export PATH="$HOME/.local/bin:$PATH"
cd blog && hugo --minify                       # sitio público en blog/public
tectonic -X compile --outdir docs/out README.tex
```

> En un equipo con sudo, el mismo script instala los paquetes oficiales de Arch:
> `hugo texlive-xetex texlive-lang-cyrillic texlive-latexextra`.

## Modelo de trabajo

`opencode/big-pickle` (gratuito), configurado en `~/.config/opencode/opencode.json`.
