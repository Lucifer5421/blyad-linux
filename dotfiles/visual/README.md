# Perfil visual de la Versión A (niri)

Contenido adaptado de `niri-dotfiles-main.zip`, descargado por el autor del
proyecto. Se instalan **sólo los archivos visuales** en `/home/blyad/.config`
del usuario Live:

- `kitty/`: tema, pestañas powerline y fuente Nerd `Cascadia Code NF`.
- `nvim/`: configuración NvChad (sin el plugin de Flutter, ajeno al perfil visual).
- `fastfetch/`: panel de información del sistema.
- `cava/`: visualizador de audio y sus shaders.

**No se instalan** el `config.kdl` del ZIP (fija monitores `eDP-1`/`HDMI-A-1` y
depende de DankMaterialShell), ni su `.zshrc` (depende de Oh My Zsh y
Powerlevel10k). La configuración de niri de la distro y los atajos
`Super+A`/`Super+I` no se modifican.

Los plugins de NvChad se sincronizan durante la construcción de la ISO cuando
hay red; si falla, `lazy.nvim` los descarga en el primer arranque de `nvim`.

El ZIP original no incluye archivo `LICENSE`; estos archivos se conservan como
configuración de ejemplo durante la fase de desarrollo y deben sustituirse o
documentarse con su autoría antes de una publicación definitiva.
