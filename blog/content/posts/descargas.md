---
title: "Descargas"
date: 2026-11-26
draft: false
description: "ISOs Live de Блядь Linux: versión A (niri) y B (i3), con hashes SHA-256."
---

# Descargas

Блядь Linux es una distribución **no independiente** basada en Fedora 45.
Ambas ediciones arrancan directo al Window Manager, sin pantalla de login.

| Edición | Window Manager | ISO | Partes |
| --- | --- | --- | --- |
| A | niri (Wayland) | `BlyadLinux-niri.iso` | `BlyadLinux-niri.iso.part00`, `.part01` |
| B | i3 (X11) | `BlyadLinux-i3.iso` | `BlyadLinux-i3.iso.part00`, `.part01` |

Descarga las partes desde los
[assets del Release v1.0](https://github.com/Lucifer5421/blyad-linux/releases/tag/v1.0).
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
| `BlyadLinux-niri.iso` | `83ecc145524c70fb6ca0d42e6fdc5512ef013cf759404347fd41eb2e8ce3c266` |
| `BlyadLinux-i3.iso` | `66c5e535a47e5b18ae0a8ee966eac068cf29a21100285af3ac3acc5a34ae2ddb` |

## Prueba rápida

```sh
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-niri.iso -boot d
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-i3.iso -boot d
```

El usuario del Live es `blyad` / `blyad` (sudo pide contraseña). `root` no tiene
contraseña, como en las Live oficiales de Fedora. Tras 5 segundos de pantalla de
bienvenida aparece directamente niri o i3, sin login.

En cualquier terminal escribe `blyad-welcome` para ver el logo, los datos del
sistema y los atajos de teclado de ambos Window Managers.

## Requisitos mínimos

x86_64, 2 núcleos, 2 GB de RAM (4 GB recomendados), 1024×768, 8 GB para la ISO
y 20 GB para el sistema instalado. En VirtualBox usa VMSVGA con 128 MB de VRAM
y **3D desactivado**; la versión B también funciona con VESA básico.
