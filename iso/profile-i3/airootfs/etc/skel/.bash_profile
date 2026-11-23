# Блядь Linux: arranque directo al WM en tty1 (Versión B / i3)
if [ -z "${DISPLAY:-}" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx
fi
