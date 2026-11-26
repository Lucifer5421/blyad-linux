#!/usr/bin/env bash
# Arranca 'BlyadLinux-Test' desde una ISO generada por build.sh.
# Uso: ./tools/boot-test-iso.sh [iso/out/BlyadLinux-niri-*.iso]
set -euo pipefail

VM="BlyadLinux-Test"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISO="${1:-$(find "$ROOT/iso/out" -maxdepth 1 -name '*.iso' -print -quit 2>/dev/null || true)}"

command -v VBoxManage >/dev/null || { echo "Falta VBoxManage" >&2; exit 1; }
[[ -n "$ISO" && -f "$ISO" ]] || { echo "No hay ISO. Pasa la ruta explícitamente." >&2; exit 1; }

# Si la VM está encendida, solo cambia el medio (se aplica tras reiniciar).
if VBoxManage showvminfo "$VM" --machinereadable | grep -q '^VMState="running"'; then
  echo "La VM está encendida: apágala antes de cambiar el ISO." >&2
  exit 1
fi

echo "Probando en VirtualBox: $ISO"
VBoxManage storageattach "$VM" --storagectl IDE --port 1 --device 0 \
  --type dvddrive --medium "$ISO"
VBoxManage startvm "$VM" --type gui
