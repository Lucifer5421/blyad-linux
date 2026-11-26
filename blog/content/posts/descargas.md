---
title: "Descargas"
date: 2026-11-26
draft: false
description: "ISOs Live de Блядь Linux: versión A (niri) y B (i3), con hashes SHA-256."
---

# Descargas

Блядь Linux es una distribución **no independiente** basada en Fedora 45.
Ambas ediciones arrancan directo al Window Manager, sin pantalla de login.

| Edición | Window Manager | Archivo | Tamaño |
| --- | --- | --- | --- |
| A | niri (Wayland) | `BlyadLinux-niri.iso` | 2,2 GB |
| B | i3 (X11) | `BlyadLinux-i3.iso` | 2,1 GB |

Descárgalas desde los
[assets del Release v1.0](https://github.com/Lucifer5421/blyad-linux/releases/tag/v1.0).
El código fuente está en
[GitHub](https://github.com/Lucifer5421/blyad-linux).

## Verificación

```sh
sha256sum -c SHA256SUMS
```

| Archivo | SHA-256 |
| --- | --- |
| `BlyadLinux-niri.iso` | `25ece1a7072513501edd653cccd45e88ba7ee8b6d97ef4ffaf0b59dd98ae9cf0` |
| `BlyadLinux-i3.iso` | `51765f5a2c86e8a8ff465bcbd310d905eb3bb0e4bcbe331976c2c8dde1ee546b` |

## Prueba rápida

```sh
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-niri.iso -boot d
qemu-system-x86_64 -m 4096 -cdrom BlyadLinux-i3.iso -boot d
```

El usuario del Live es `blyad` / `blyad` (sudo pide contraseña). `root` no tiene
contraseña, como en las Live oficiales de Fedora. Tras el arranque aparece
directamente niri o i3.
