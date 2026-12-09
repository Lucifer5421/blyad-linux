#!/usr/bin/env bash
# Centro de ajustes de Blyad Linux (niri). Ligero, acorde al estilo del sistema.
set -euo pipefail

has() { command -v "$1" >/dev/null 2>&1; }
term() { if has kitty; then kitty -e bash -lc "$1"; else bash -lc "$1"; fi; }
notify() {
  if has notify-send; then
    notify-send "Blyad Linux" "$1" >/dev/null 2>&1 || true
  fi
}

menu() {
  local prompt="$1"
  if has fuzzel; then
    fuzzel --dmenu --prompt "$prompt  " --placeholder "Buscar ajuste..." --lines 12 --width 46
  elif has rofi; then
    rofi -dmenu -p "$prompt"
  else
    cat >/dev/null
  fi
}

wifi_status() {
  if has nmcli; then
    nmcli -t -f WIFI g 2>/dev/null || echo "unknown"
  else
    echo "unknown"
  fi
}

bt_status() {
  # returns: on, off, blocked, missing
  if ! has bluetoothctl; then echo "missing"; return; fi
  if has rfkill; then
    local soft
    soft=$(rfkill list bluetooth 2>/dev/null | awk -F': ' '/Soft blocked/{print $2; exit}')
    if [ "$soft" = "yes" ]; then echo "blocked"; return; fi
  fi
  local powered
  powered=$(bluetoothctl show 2>/dev/null | awk -F': ' '/Powered/{print $2; exit}')
  case "$powered" in
    yes) echo "on" ;;
    no) echo "off" ;;
    *) echo "off" ;;
  esac
}

wifi=$(wifi_status)
case "$wifi" in
  enabled)  wifi_label="📶  Wi-Fi: ENCENDIDO (tocar para apagar)" ;;
  disabled) wifi_label="📶  Wi-Fi: APAGADO (tocar para encender)" ;;
  *)        wifi_label="📶  Wi-Fi: alternar encendido/apagado" ;;
esac

bt=$(bt_status)
case "$bt" in
  on)      bt_label="  Bluetooth: ENCENDIDO (tocar para apagar)" ;;
  off)     bt_label="  Bluetooth: APAGADO (tocar para encender)" ;;
  blocked) bt_label="  Bluetooth: BLOQUEADO (tocar para desbloquear/encender)" ;;
  *)       bt_label="  Bluetooth: alternar encendido/apagado" ;;
esac

choice=$(printf '%s\n' \
  "$wifi_label" \
  "📶  Buscar / conectar redes Wi-Fi o cable" \
  "$bt_label" \
  "  Buscar / emparejar dispositivos Bluetooth" \
  "🔊  Sonido (entrada y salida)" \
  "🖼️  Fondo de pantalla" \
  "🖥️  Pantalla (ver salidas)" \
  "⌨️  Atajos de teclado" \
  "ℹ️  Acerca de Blyad Linux" \
  | menu "Ajustes")

case "${choice:-}" in
  *"Wi-Fi: ENCENDIDO"*)
    if has nmcli; then
      nmcli radio wifi off && notify "Wi-Fi apagado" || notify "No se pudo apagar el Wi-Fi"
    fi
    ;;
  *"Wi-Fi: APAGADO"*|*"Wi-Fi: alternar"*)
    if has nmcli; then
      nmcli radio wifi on && notify "Wi-Fi encendido" || notify "No se pudo encender el Wi-Fi"
    fi
    ;;
  *"Buscar / conectar redes Wi-Fi"*)
    if has nmcli; then
      nmcli device wifi rescan >/dev/null 2>&1 || true
    fi
    if has nm-connection-editor; then
      exec nm-connection-editor
    else
      exec term 'nmtui'
    fi
    ;;
  *"Bluetooth: ENCENDIDO"*)
    if has bluetoothctl; then
      bluetoothctl power off >/dev/null 2>&1 || true
    fi
    if has rfkill; then
      rfkill block bluetooth >/dev/null 2>&1 || true
    fi
    notify "Bluetooth apagado"
    ;;
  *"Bluetooth: APAGADO"*|*"Bluetooth: BLOQUEADO"*|*"Bluetooth: alternar"*)
    if has rfkill; then
      rfkill unblock bluetooth >/dev/null 2>&1 || true
    fi
    # intentar levantar el servicio si no corre (puede pedir auth en sistema instalado)
    if has systemctl; then
      if ! systemctl is-active --quiet bluetooth 2>/dev/null; then
        systemctl start bluetooth >/dev/null 2>&1 || true
      fi
    fi
    if has bluetoothctl; then
      bluetoothctl power on >/dev/null 2>&1 || true
    fi
    notify "Bluetooth encendido"
    # abrir el gestor para que el usuario vea/pueda buscar dispositivos
    if has blueman-manager; then
      exec blueman-manager
    fi
    ;;
  *"Buscar / emparejar dispositivos Bluetooth"*)
    if has rfkill; then
      rfkill unblock bluetooth >/dev/null 2>&1 || true
    fi
    if has systemctl; then
      if ! systemctl is-active --quiet bluetooth 2>/dev/null; then
        systemctl start bluetooth >/dev/null 2>&1 || true
      fi
    fi
    if has bluetoothctl; then
      bluetoothctl power on >/dev/null 2>&1 || true
    fi
    if has blueman-manager; then
      exec blueman-manager
    else
      exec term 'echo "Bluetooth: instala blueman (sudo dnf install blueman)."; read -p "Enter para cerrar"'
    fi
    ;;
  *"Sonido"*)
    if has pavucontrol; then
      exec pavucontrol
    else
      exec term 'wpctl status; echo; read -p "Enter para cerrar"'
    fi
    ;;
  *"Fondo de pantalla"*)
    exec sh -c 'pkill -x skwd-wall-v2 || exec skwd-wall-v2'
    ;;
  *"Pantalla"*)
    exec term 'echo "== Salidas detectadas (niri) =="; echo; niri msg outputs 2>/dev/null || echo "(niri no disponible)"; echo; echo "Configura pantallas en: ~/.config/niri/config.kdl"; echo "(sección output / layout)"; echo; read -p "Enter para cerrar"'
    ;;
  *"Atajos de teclado"*)
    if has niri; then
      niri msg action show-hotkey-overlay >/dev/null 2>&1 || true
    fi
    exec term 'blyad-welcome 2>/dev/null || true; echo; read -p "Enter para cerrar"'
    ;;
  *"Acerca de Blyad Linux"*)
    exec term 'fastfetch 2>/dev/null || uname -a; echo; echo "Blyad Linux (Fedora 45)"; read -p "Enter para cerrar"'
    ;;
  *) exit 0 ;;
esac
