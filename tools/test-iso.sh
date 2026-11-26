#!/usr/bin/env bash
# Prueba rápida de una ISO en QEMU/KVM (Live → instalar → reiniciar).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/iso/out"
ISO="${1:-}"

usage() {
  cat <<'EOF'
Uso: ./tools/test-iso.sh [ruta-a-la-iso]

Si no se indica ruta, usa la primera ISO disponible en iso/out/.
Requiere: qemu-system-x86_64 (paquete qemu-desktop / qemu-kvm en Fedora).
EOF
}

if [[ -z "$ISO" ]]; then
  ISO="$(find "$OUT_DIR" -maxdepth 1 -name '*.iso' -print -quit 2>/dev/null || true)"
  [[ -n "$ISO" ]] || { echo "No hay ISOs en $OUT_DIR"; usage; exit 1; }
fi
[[ -f "$ISO" ]] || { echo "No existe: $ISO"; exit 1; }
command -v qemu-system-x86_64 >/dev/null 2>&1 || { echo "Falta qemu-system-x86_64"; exit 1; }

echo "Probando: $ISO"
echo "Usuario Live: blyad / blyad (contraseña temporal de la sesión Live)"
echo "Cierra la VM para terminar esta prueba."
exec qemu-system-x86_64 \
  -enable-kvm \
  -m 4096 \
  -smp 4 \
  -cdrom "$ISO" \
  -boot d \
  -netdev user,id=n1 \
  -device virtio-net-pci,netdev=n1 \
  -vga virtio
