#!/usr/bin/env bash
# Verifica la ISO nueva de Fedora con la firma oficial y la monta en la VM.
set -euo pipefail

DIR="$HOME/Documentos"
ISO="$DIR/Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso"
NEW="$ISO.new"
SUM="/tmp/opencode/Fedora-KDE-45-1.4-x86_64-CHECKSUM"
GPG="/tmp/opencode/fedora.gpg"
VM="Fedora-KDE-Trabajo"

[[ -f "$NEW" ]] || { echo "Falta $NEW" >&2; exit 1; }
[[ -f "$SUM" && -f "$GPG" ]] || { echo "Faltan CHECKSUM o fedora.gpg" >&2; exit 1; }

# Verificar que el CHECKSUM esté firmado por Fedora y extraer el hash.
gpgv --keyring "$GPG" --output - "$SUM" > /tmp/opencode/CHECKSUM.verificado
EXPECTED="$(awk '/^SHA256 \(Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso\)/{print $NF}' /tmp/opencode/CHECKSUM.verificado)"
[[ -n "$EXPECTED" ]] || { echo "No se pudo leer el hash esperado" >&2; exit 1; }

ACTUAL="$(sha256sum "$NEW" | awk '{print $1}')"
echo "Esperado: $EXPECTED"
echo "Descargado: $ACTUAL"
[[ "$ACTUAL" == "$EXPECTED" ]] || { echo "FALLO: la ISO descargada no coincide" >&2; exit 1; }
echo "OK: firma y SHA256 correctos."

# Conservar la copia dañada por si acaso.
[[ -f "$ISO" ]] && mv -f "$ISO" "$ISO.corrupta"
mv -f "$NEW" "$ISO"
chmod 644 "$ISO"

# Sustituir el medio óptico en la VM (debe estar apagada).
VBoxManage storageattach "$VM" --storagectl IDE --port 1 --device 0 \
  --type dvddrive --medium emptydrive
VBoxManage storageattach "$VM" --storagectl IDE --port 1 --device 0 \
  --type dvddrive --medium "$ISO"

echo "ISO montada. Arrancando $VM…"
VBoxManage startvm "$VM" --type gui
