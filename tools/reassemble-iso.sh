#!/bin/bash
# Reconstruye una ISO publicada en partes (GitHub Releases limita cada asset a 2 GiB).
# Uso: ./tools/reassemble-iso.sh BlyadLinux-niri.iso [directorio_de_partes]
set -euo pipefail

name="${1:?Uso: $0 BlyadLinux-niri.iso [directorio]}"
dir="${2:-.}"

shopt -s nullglob
parts=("$dir/$name".part*)
if (( ${#parts[@]} == 0 )); then
  echo "No encontré partes de $name en $dir" >&2
  exit 1
fi

# Orden natural por número de parte.
IFS=$'\n' parts=($(printf '%s\n' "${parts[@]}" | sort -V))
unset IFS

out="$dir/$name.reensamblada"
echo "Reconstruyendo $name desde ${#parts[@]} partes..."
cat "${parts[@]}" > "$out"

if [[ -f "$dir/SHA256SUMS" ]]; then
  (cd "$dir" && sha256sum -c SHA256SUMS --ignore-missing 2>/dev/null | grep -F "$name" || true)
fi
echo "Listo: $out"
echo "Compara su hash con iso/out/SHA256SUMS del repositorio antes de usarla."
