# Блядь Linux: arranque directo al WM en tty1 (Versión A / niri)
if [ -z "${DISPLAY:-}" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec niri
fi
