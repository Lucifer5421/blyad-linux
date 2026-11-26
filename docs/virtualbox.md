# VirtualBox en el host Arch (Apunte rápido)

## Instalación (host)

```bash
pkexec pacman -Syu --noconfirm --needed virtualbox virtualbox-host-dkms virtualbox-guest-iso
pkexec usermod -aG vboxusers luis
pkexec modprobe vboxdrv vboxnetflt vboxnetadp
# cerrar sesión y volver a entrar para que el grupo vboxusers surta efecto
```

Sin `sudo` sin contraseña se puede usar `pkexec` (polkit lo autoriza en este equipo).

Extension Pack (ya instalado; para repetirlo):

```bash
VER="$(VBoxManage --version | cut -d'r' -f1)"
NAME="Oracle_VirtualBox_Extension_Pack-$VER.vbox-extpack"
curl -fL -o "/tmp/$NAME" "https://download.virtualbox.org/virtualbox/$VER/$NAME"
# /usr/bin/VBoxManage es un symlink a /usr/bin/VBox; pkexec cambia argv[0],
# por eso hay que invocarlo con 'exec -a VBoxManage'.
pkexec /bin/sh -c "exec -a VBoxManage /usr/bin/VBoxManage extpack install --replace /tmp/$NAME"
# o en modo no interactivo:
pkexec /bin/sh -c "exec -a VBoxManage /usr/bin/VBoxManage extpack install --replace --accept-license=eb31505e56e9b4d0fbca139104da41ac6f6b98f8e78968bdf01b1f3da3c4f9ae /tmp/$NAME"
```

### Nota sobre el cambio de kernel

La actualización dejó el módulo `vboxhost` compilado para el kernel nuevo (7.3.6) pero el equipo seguía corriendo el 7.3.4. Se instalaron los headers del 7.3.4 desde `archive.archlinux.org` (sin reemplazar el paquete `linux-headers`) y se recompiló con `pkexec dkms install vboxhost/<versión> -k $(uname -r)` + `pkexec depmod -a $(uname -r)`. Tras reiniciar se usará el 7.3.6, que ya tiene su módulo compilado.

### ISO de Fedora corrupta (encontrada al probar)

El arranque se quedaba en `checkisomd5` con `The media check is complete, the result is: FAIL` y aviso de parada en 12 horas. La ISO tenía el tamaño correcto pero distinto SHA256 del oficial:

```text
local:     d11ca39e00545346bbec85901d2aa4ecb61b70f92eacda49d2f1fb0447d73275
oficial:   79703d9f3b21a4f7873f2874ec129d6511cb00a08532d8f9b36daacaa96e97a5
```

Se descarga de nuevo desde `https://dl.fedoraproject.org/pub/fedora/linux/releases/45/KDE/x86_64/iso/` y se verifica con la firma:

```bash
gpgv --keyring ./fedora.gpg --output - Fedora-KDE-45-1.4-x86_64-CHECKSUM \
  | sha256sum -c --ignore-missing
```

`tools/verify-and-swap-fedora-iso.sh` hace la comprobación, conserva la copia mala como `*.iso.corrupta`, monta la buena y arranca la VM.

Los mensajes `vmwgfx ... unsupported hypervisor / This configuration is likely broken` son avisos del driver gráfico del kernel dentro de VirtualBox (VMSVGA); **no** son la causa del fallo y se pueden ignorar.

## VMs creadas

| VM | RAM | CPU | Disco | Uso |
|---|---|---|---|---|
| `Fedora-KDE-Trabajo` | 6144 MB | 4 | 80 GB VDI dinámico | Instalar Fedora desde `~/Documentos/Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso` |
| `BlyadLinux-Test` | 4096 MB | 2 | 40 GB VDI dinámico | Arrancar las ISOs de `iso/out/` |

Ambas: EFI (Secure Boot apagado), VMSVGA con **aceleración 3D desactivada**, NAT, portapapeles y arrastrar/soltar bidireccionales, carpeta compartida `blyad-linux` → `~/Documentos/blyad-linux`. En la VM de Fedora hay un redireccionamiento `127.0.0.1:8080 → guest:80` para ver el blog Hugo.

> La aceleración 3D se desactivó porque con Fedora 45 + VMSVGA el driver `vmwgfx` avisaba de «unsupported hypervisor» y terminaba en un `BUG: kernel NULL pointer dereference` durante el arranque (`checkisomd5` se quedaba al 84%). Con `--accelerate-3d off` el arranque llega normalmente al *Welcome Center*. La comprobación del medio tarda ~2 minutos; eso es normal.

### Notas de la Semana 1/2 en `BlyadLinux-Test`

- Se cambió a **BIOS** (`--firmware bios`) para que el grub.cfg del ISO netinst
  generado por lorax arranque sin EFI; después de la instalación se volvió a
  `--boot1 disk`.
- El ISO de prueba lleva un `ks.cfg` embebido y su grub.cfg apunta a
  `inst.ks=cdrom:/ks.cfg` (artefactos en `iso/build/week1/`, ignorados por Git).
- Para trabajar por SSH se añadió
  `--nat-pf1=ssh,tcp,127.0.0.1,2222,,22`. El script
  `iso/build/week1/ssh-vm.sh` usa `SSH_ASKPASS` con la contraseña `blyad`,
  porque `sshpass` no está instalado en el host.
- `guestcontrol` falla en esta VM mínima con `VERR_ACCESS_DENIED` aunque
  `vboxservice` esté activo; por eso se usa SSH para la Semana 2.
- Para construir las ISOs se activó `VBoxManage modifyvm Fedora-KDE-Trabajo
  --nested-hw-virt on`; así la VM tiene `/dev/kvm` y `livemedia-creator` usa
  QEMU en vez de `--no-virt` (que había apagado la VM por el `shutdown` del
  kickstart). El wrapper `iso/build/week1/run-build.sh` ya no fuerza `NO_VIRT`.

Crear/recrear: `./tools/setup-virtualbox.sh`
Probar una ISO: `./tools/boot-test-iso.sh iso/out/BlyadLinux-niri-*.iso`

## Guest Additions en la VM de Fedora (ya aplicado)

**No** hace falta montar `/dev/sr0` ni ejecutar `VBoxLinuxAdditions.run`: Fedora incluye el paquete `virtualbox-guest-additions` (se actualizó a 7.2.22).

```bash
sudo dnf update -y virtualbox-guest-additions
sudo usermod -aG vboxsf luis
sudo systemctl enable --now vboxservice.service
```

La carpeta compartida aparece en `/media/sf_blyad-linux` (escribible). No instalar `kernel-devel`: el disponible en los repos es 7.3.4 y el kernel de la VM es 7.2.11, así que no serviría.

### SELinux y `guestcontrol`

Con SELinux en `enforcing`, `VBoxService` no podía pasar al dominio del usuario y `VBoxManage guestcontrol` fallaba con *"The specified user was not able to logon on guest"*. Arreglo aplicado dentro del huésped:

1. Módulo local `vboxcontrol` (instalado con `semodule -i`) que permite:
   - `unconfined_service_t → unconfined_t:process transition`
   - `unconfined_t → chkpwd_exec_t:file entrypoint`
2. En `/etc/pam.d/login`, `pam_loginuid.so` cambiado de `required` a `optional` (VBoxService no puede escribir `/proc/self/loginuid`).

Ojo: si se modifica el VDI desde el host con `qemu-nbd` + `chroot`, los archivos tocados quedan como `unlabeled_t` y se rompe `polkitd` (pantalla negra). Para repararlo: arrancar con `SELINUX=permissive` y crear `/.autorelabel`, reiniciar y volver a `enforcing`. Siempre editar archivos **en caliente desde el huésped** o respetar los xattrs `security.selinux` si se edita desde el host.

## Aviso importante sobre niri (Wayland)

VirtualBox no ofrece un GPU virtio/GBM completo; las sesiones wlroots (niri) pueden fallar o ir sin aceleración. Para la **Versión A** usa el script ya existente, que sí funciona con KVM:

```bash
./tools/test-iso.sh iso/out/BlyadLinux-niri-*.iso
```

Reserva VirtualBox para Fedora, i3 (X11) y trabajo general.
