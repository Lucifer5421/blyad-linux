#!/usr/bin/env bash
# Se ejecuta dentro de airootfs durante la construcción de la ISO.
set -euo pipefail
HASH='$6$D6t/N6DIlZmnFblQ$Tjp6O6CmaWNxuLMjaoPTxgMWJ1pzPR2Y/63ZogzF0lEhBNYqXiNL8mONacQSHKkmHh7voI1VbhVUiQHYfU9gm1'
if ! id -u blyad >/dev/null 2>&1; then
  useradd -m -u 1000 -G wheel,adm,uucp,seat -p "$HASH" -s /bin/bash blyad
fi
