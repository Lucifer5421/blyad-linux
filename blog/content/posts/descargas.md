---
title: "Descargas"
date: 2026-11-26
draft: false
description: "ISOs Live de Блядь Linux: versión A (niri) y B (i3), con hashes SHA-256."
---

# Descargas

Блядь Linux es una distribución **no independiente** basada en Fedora 45.
Ambas ediciones arrancan directo al Window Manager, sin pantalla de login.

## ⬇️ Descargar la ISO

### BlyadLinux-niri.iso — versión A (niri / Wayland)

- **Tamaño:** ~3.4 GB
- **SHA-256:** `f94c3216df8bdc1e3a161a23440140940d0b09f43e54554c7629a075d138754c`
- **Descarga:** [BlyadLinux-niri.iso (3.4 GB)](/downloads/BlyadLinux-niri.iso)

### BlyadLinux-i3.iso — versión B (i3 / X11)

- **Tamaño:** ~2.1 GB
- **SHA-256:** `fdad444822fd1116132dc503e40f2f54936d2a716e8e4767bfb5bcc68f46cfaa`
- **Descarga:** [BlyadLinux-i3.iso en el Release v1.1](https://github.com/Lucifer5421/blyad-linux/releases/tag/v1.1)

| Edición | Window Manager | ISO | Partes |
| --- | --- | --- | --- |
| A | niri (Wayland) | `BlyadLinux-niri.iso` | `BlyadLinux-niri.iso.part00`, `.part01` |
| B | i3 (X11) | `BlyadLinux-i3.iso` | `BlyadLinux-i3.iso.part00`, `.part01` |

Descarga las partes desde los
[assets del Release v1.1](https://github.com/Lucifer5421/blyad-linux/releases/tag/v1.1).
El código fuente está en
[GitHub](https://github.com/Lucifer5421/blyad-linux).

> GitHub limita cada asset de un Release a 2 GiB. Las ISOs superan ese límite
> por poco, por eso se publican divididas en dos partes.

## Reconstruir la ISO

En Linux, con las dos partes en el mismo directorio:

```sh
cat BlyadLinux-niri.iso.part0* > BlyadLinux-niri.iso
cat BlyadLinux-i3.iso.part0* > BlyadLinux-i3.iso
```

También puedes usar el script del repo:

```sh
./tools/reassemble-iso.sh BlyadLinux-niri.iso .
```

## Verificación

El repo incluye `iso/out/SHA256SUMS` (ISOs completas) e
`iso/out/SHA256SUMS.parts` (partes descargadas). Verifica antes de usar:

```sh
sha256sum -c SHA256SUMS.parts
sha256sum -c SHA256SUMS    # sobre la ISO ya reensamblada
```

| ISO completa | SHA-256 |
| --- | --- |
| `BlyadLinux-niri.iso` | `f94c3216df8bdc1e3a161a23440140940d0b09f43e54554c7629a075d138754c` |
| `BlyadLinux-i3.iso` | `fdad444822fd1116132dc503e40f2f54936d2a716e8e4767bfb5bcc68f46cfaa` |

## Catálogo de aplicaciones y perfil visual

La edición A (niri) incluye `blyad-webapps`, un catálogo que muestra todas las
herramientas para desarrollo web y **no instala nada opcional por su cuenta**:
marca lo que quieras y confirma. Ábrelo con `Super+A`, desde fuzzel
(**Aplicaciones web**) o con `blyad-webapps` en una terminal.

También se precargan las configuraciones visuales de kitty, NvChad, fastfetch
y cava, junto con la fuente Nerd **Cascadia Code NF**. La configuración de niri
y los atajos `Super+A` / `Super+I` son los de la distro; el perfil del ZIP
original no reemplaza los monitores ni el shell.

## Prueba rápida

```sh
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-niri.iso -boot d
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-i3.iso -boot d
```

Tras 5 segundos de pantalla de bienvenida aparece directamente niri o i3, sin
login. En cualquier terminal escribe `blyad-welcome` para ver el logo, los datos
del sistema y los atajos de teclado de ambos Window Managers.

### Usuario y contraseña

`blyad` / `blyad` es una contraseña **temporal de la sesión Live** (se crea en
RAM al arrancar para permitir la verificación por SSH). La imagen no guarda esa
contraseña: la cuenta va bloqueada. Al instalar, Anaconda te pide crear tu
usuario y tu contraseña; en el primer arranque del sistema instalado se elimina
la cuenta live y se desactiva `sshd`. **No hay credenciales por defecto en el
sistema instalado.**

## Requisitos mínimos

x86_64, 2 núcleos, 2 GB de RAM (4 GB recomendados), 1024×768, 8 GB para la ISO
y 20 GB para el sistema instalado. En VirtualBox usa VMSVGA con 128 MB de VRAM:
para la versión A (niri) **activa la aceleración 3D**; sin ella no hay salidas
DRM y la pantalla queda negra. La versión B (i3) funciona con 3D desactivado.
