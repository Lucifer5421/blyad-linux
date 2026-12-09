#!/usr/bin/env bash
# Habilita persistencia en un USB de BlyadLinux (Live).
# Crea una partición overlay etiquetada BLYAD-OVRLY para que los cambios,
# archivos, apps y configuraciones se guarden entre reinicios.
set -euo pipefail

LABEL="BLYAD-OVRLY"
MINSZ_MB=512

die() { printf '\033[1;31m[blyad-persist] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }
log() { printf '\033[1;32m[blyad-persist]\033[0m %s\n' "$*"; }

need() { command -v "$1" >/dev/null 2>&1 || die "Falta comando requerido: $1"; }

[[ ${EUID:-$(id -u)} -eq 0 ]] || die "Ejecuta como root: sudo blyad-persist"

need lsblk
need findmnt
need sfdisk
need parted
need mkfs.ext4
need blkid

is_live=0
grep -qw 'rd.live.image' /proc/cmdline 2>/dev/null && is_live=1

boot_src=""
for cand in /run/initramfs/livedev /run/initramfs/live; do
  if [[ -e "$cand" ]]; then
    boot_src="$(findmnt -n -o SOURCE "$cand" 2>/dev/null || true)"
    [[ -n "$boot_src" ]] && break
  fi
done
if [[ -z "$boot_src" ]]; then
  boot_src="$(findmnt -n -o SOURCE /run/initramfs/live 2>/dev/null || true)"
fi
[[ -n "$boot_src" ]] || die "No pude detectar el dispositivo de arranque Live. ¿Estás ejecutando esto desde la Live de BlyadLinux?"

parent="$(lsblk -no PKNAME "$boot_src" 2>/dev/null | head -n1 || true)"
[[ -n "$parent" ]] || die "No pude determinar el disco padre de $boot_src"
disk="/dev/$parent"

[[ -b "$disk" ]] || die "Disco no válido: $disk"

# Ya existe?
existing="$(blkid -L "$LABEL" 2>/dev/null || true)"
if [[ -n "$existing" ]]; then
  log "Ya existe una partición de persistencia: $existing (LABEL=$LABEL)"
  log "Reinicia y elige 'BlyadLinux (con persistencia)' en el menú de arranque."
  exit 0
fi

ptype="$(lsblk -no PTTYPE "$disk" 2>/dev/null | head -n1 || true)"
frees="$(parted -ms "$disk" unit MiB print free 2>/dev/null | awk -F: '/free;/{gsub(/MiB/,"",$2); gsub(/MiB/,"",$3); print $2, $3}' | tail -n1 || true)"
free_start="$(awk '{print $1}' <<<"$frees")"
free_end="$(awk '{print $2}' <<<"$frees")"
if [[ -z "$free_start" || -z "$free_end" ]]; then
  die "No encontré espacio libre en $disk para crear la partición de persistencia. Usa un USB con espacio libre (o re-graba dejando espacio)."
fi
free_mb=$(awk "BEGIN{printf \"%.0f\", ($free_end-$free_start)}")
(( free_mb >= MINSZ_MB )) || die "Espacio libre insuficiente en $disk (${free_mb}MiB). Se necesitan al menos ${MINSZ_MB}MiB."

last_part="$(lsblk -nrpo NAME "$disk" | tail -n1)"
log "Disco detectado: $disk (tabla: ${ptype:-desconocida})"
log "Origen de arranque: $boot_src"
log "Espacio libre: ${free_mb}MiB (desde ${free_start}MiB hasta ${free_end}MiB)"
log "Se creará una partición ext4 etiquetada '$LABEL' usando TODO el espacio libre."
echo
echo "  IMPORTANTE:"
echo "  - Esto MODIFICA la tabla de particiones de $disk."
echo "  - Los datos existentes de la ISO/Live no se borran."
echo "  - Después de esto, al reiniciar elige 'BlyadLinux (con persistencia)'."
echo "  - Si no estás seguro de que $disk es tu USB, CANCELA."
echo
read -r -p "¿Continuar y crear la partición de persistencia en $disk? [escribe SI]: " ans
[[ "$ans" == "SI" ]] || die "Cancelado."

# Asegurar que haya tabla GPT/MBR usable; parted puede crear partición en espacio libre
parted -s -a optimal "$disk" mkpart primary ext4 "${free_start}MiB" "${free_end}MiB"
partprobe "$disk" >/dev/null 2>&1 || true
udevadm settle >/dev/null 2>&1 || sleep 2

new_part="$(lsblk -nrpo NAME "$disk" | tail -n1)"
[[ "$new_part" != "$last_part" ]] || {
  # fallback: try to compute partition number
  new_part=""
  for p in "${disk}p"* "${disk}"[0-9]*; do [[ -b "$p" ]] && new_part="$p"; done
}
[[ -b "$new_part" ]] || die "No pude detectar la partición nueva en $disk."
[[ "$new_part" != "$boot_src" ]] || die "Seguridad: la partición nueva coincide con el origen de arranque."

log "Formateando $new_part como ext4 con etiqueta $LABEL ..."
mkfs.ext4 -F -L "$LABEL" "$new_part" >/dev/null

log "Listo. Persistencia habilitada en $new_part (LABEL=$LABEL)."
echo
log "Siguiente paso: reinicia y selecciona en el menú:"
log "  'BlyadLinux (con persistencia)'"
log "Desde entonces tus archivos, apps y configuraciones se guardarán automáticamente."
