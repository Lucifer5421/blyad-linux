#!/usr/bin/env bash
# Prepara dos VMs en VirtualBox para el proyecto Блядь Linux:
#   1) Fedora-KDE-Trabajo  -> entorno de trabajo desde el Live ISO
#   2) BlyadLinux-Test     -> prueba de las ISOs generadas con livemedia-creator
# Uso: ./tools/setup-virtualbox.sh
set -euo pipefail

VMS="$HOME/VirtualBox VMs"
ISO_FEDORA="$HOME/Documentos/Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso"
PROJECT="$HOME/Documentos/blyad-linux"

command -v VBoxManage >/dev/null || { echo "Falta VBoxManage" >&2; exit 1; }
[[ -f "$ISO_FEDORA" ]] || { echo "No existe el ISO de Fedora: $ISO_FEDORA" >&2; exit 1; }
mkdir -p "$VMS"

make_vm() {
  local name="$1" ostype="$2" ram="$3" cpus="$4" disk_mb="$5" shared="$6"

  if VBoxManage showvminfo "$name" >/dev/null 2>&1; then
    echo "La VM '$name' ya existe; se omite."
    return 0
  fi

  echo "Creando '$name' ($ram MB RAM, $cpus CPU, $disk_mb MB disco)…"
  VBoxManage createvm --name "$name" --ostype "$ostype" --register --basefolder "$VMS" >/dev/null
  VBoxManage modifyvm "$name" \
    --memory "$ram" --cpus "$cpus" --vram 128 \
    --graphicscontroller vmsvga --accelerate-3d off \
    --apic on --x86-pae on --hwvirtex on --nested-paging on \
    --firmware efi \
    --audio-driver pulse --audio-in on --audio-out on \
    --clipboard-mode bidirectional --drag-and-drop bidirectional \
    --nic1 nat --boot1 dvd --boot2 disk --boot3 none --boot4 none

  VBoxManage storagectl "$name" --name IDE  --add ide  --controller PIIX4 >/dev/null
  VBoxManage storagectl "$name" --name SATA --add sata --controller IntelAhci >/dev/null
  local vdi="$VMS/$name/$name.vdi"
  VBoxManage createhd --filename "$vdi" --size "$disk_mb" --variant Standard >/dev/null
  VBoxManage storageattach "$name" --storagectl SATA --port 0 --device 0 --type hdd --medium "$vdi"
  VBoxManage storageattach "$name" --storagectl IDE  --port 1 --device 0 --type dvddrive --medium emptydrive

  if [[ "$shared" == "yes" ]]; then
    VBoxManage sharedfolder add "$name" --name blyad-linux --hostpath "$PROJECT" --automount
  fi
}

# Tipo de sistema para la VM de prueba (según versión de VirtualBox).
OSTYPE_ARCH=ArchLinux_64
VBoxManage list ostypes | grep -q '^ID: ArchLinux_64$' || OSTYPE_ARCH=Linux_64

make_vm "Fedora-KDE-Trabajo" "RedHat_64"  6144 4 81920 yes
make_vm "BlyadLinux-Test"    "$OSTYPE_ARCH" 4096 2 40960 yes

# Redirección de puerto para ver el blog Hugo desde el host: http://localhost:8080
VBoxManage modifyvm "Fedora-KDE-Trabajo" \
  --nat-pf1 delete=hugo >/dev/null 2>&1 || true
VBoxManage modifyvm "Fedora-KDE-Trabajo" \
  --nat-pf1 "hugo,tcp,127.0.0.1,8080,,80"

# Montar el ISO de Fedora en la unidad óptica de la VM de trabajo.
VBoxManage storageattach "Fedora-KDE-Trabajo" --storagectl IDE \
  --port 1 --device 0 --type dvddrive --medium "$ISO_FEDORA"

echo
echo "VMs listas:"
VBoxManage list vms
