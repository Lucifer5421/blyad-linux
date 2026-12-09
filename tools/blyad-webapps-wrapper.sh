#!/usr/bin/env bash
set -euo pipefail
# Wrapper: keep CLI behavior, improve visual by launching GUI by default.
if [[ $# -gt 0 ]]; then
  exec /usr/local/bin/blyad-webapps-cli "$@"
fi
# no args: launch GUI (if display available) else fallback to CLI
if [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
  exec /usr/local/bin/blyad-webapps-gui
fi
exec /usr/local/bin/blyad-webapps-cli
