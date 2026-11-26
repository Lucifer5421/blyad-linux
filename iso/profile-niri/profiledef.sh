#!/usr/bin/env bash
# Perfil archiso - Versión A (niri / Wayland) de Блядь Linux
# shellcheck disable=SC2034

iso_name="blyadlinux-niri"
iso_label="BLYAD_NIRI"
iso_publisher="Blyad Linux <https://otradistromas.io>"
iso_application="Blyad Linux Live/Installer (niri)"
iso_version="1.0.0"
install_dir="arch"
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')

file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/usr/local/bin/dev-setup.sh"]="0:0:755"
  ["/usr/local/bin/first-boot.sh"]="0:0:755"
  ["/usr/local/bin/create-live-user.sh"]="0:0:755"
  ["/etc/sudoers.d/10-blyad"]="0:0:440"
)
