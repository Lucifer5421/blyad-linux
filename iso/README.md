# Perfiles archiso

Cada perfil es una receta completa de `mkarchiso`:

- `profile-niri/`: **Versión A** (Wayland, niri, arranque directo al WM).
- `profile-i3/`: **Versión B** (X11, i3-wm, arranque directo al WM).

## Contenido de cada perfil

- `profiledef.sh`: nombre, etiqueta, `bootmodes` (Syslinux + systemd-boot), versión fija.
- `packages.x86_64`: base + WM + stack web + Hugo.
- `pacman.conf` y `syslinux/`, `grub/`, `efiboot/`: arranque BIOS y UEFI.
- `airootfs/etc/skel/`: dotfiles del usuario `blyad` (niri o i3).
- `airootfs/etc/systemd/`: autologin en tty1 y servicios (NetworkManager, SSH, seatd en A).
- `airootfs/etc/pacman.d/hooks/`: creación del usuario `blyad` (UID 1000, password `blyad`).
- `airootfs/usr/local/bin/`: `dev-setup.sh` y asistente de primer arranque.

## Construcción

En una máquina Arch:

```sh
sudo pacman -S archiso
cd ..
./build.sh              # ambas ISOs
./build.sh --only niri  # solo Versión A
```

Salida: `iso/out/BlyadLinux-niri-*.iso` e `iso/out/BlyadLinux-i3-*.iso`.

> El usuario del Live es `blyad`, contraseña `blyad`, con `sudo` sin contraseña.
> Cambia la contraseña antes de una entrega pública si lo consideras necesario.

## Prueba

```sh
run_archiso -i iso/out/BlyadLinux-niri-*.iso
```

Si el host no tiene `run_archiso`:

```sh
qemu-system-x86_64 -m 4096 -cdrom iso/out/BlyadLinux-niri-*.iso -boot d
```
