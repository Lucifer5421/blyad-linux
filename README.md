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
| ISOs A y B | ✅ perfiles listos para compilar · ⬜ ejecutar `mkarchiso` |
| Blog Hugo local + `.io` | ⚠️ estructura inicial |
| README.tex / video | ⚠️ borrador |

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
├── blog/                    # sitio Hugo
└── scripts/                 # asistente de primer arranque
```

## Modelo de trabajo

`opencode/big-pickle` (gratuito), configurado en `~/.config/opencode/opencode.json`.
