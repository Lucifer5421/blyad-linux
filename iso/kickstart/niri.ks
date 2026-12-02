# Блядь Linux - Versión A (Wayland / niri)
# Kickstart para livemedia-creator. La parte común (%post) se añade en build.sh.
lang en_US.UTF-8
keyboard us
timezone America/La_Paz
xconfig --startxonboot
url --url="https://dl.fedoraproject.org/pub/fedora/linux/releases/45/Everything/x86_64/os/"
repo --name="fedora-updates" --baseurl="https://dl.fedoraproject.org/pub/fedora/linux/updates/45/Everything/x86_64/"
network --bootproto=dhcp --device=link --activate
selinux --enforcing
firewall --enabled --service=ssh,http,https
services --enabled="NetworkManager,livesys,livesys-late,sshd,nginx,php-fpm,mariadb,postgresql"
rootpw --plaintext blyad
bootloader --location=none
clearpart --all --initlabel
reqpart
part / --size=8192

%packages
@anaconda-tools
bash
filesystem
anaconda
anaconda-live
anaconda-install-env-deps
dracut-config-generic
dracut-live
-dracut-config-rescue
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64
syslinux
kernel
kernel-modules
kernel-modules-extra
glibc-all-langpacks
livesys-scripts
sudo

# Wayland / niri (Versión A)
niri
waybar
fuzzel
rofi
kitty
dbus-broker
xdg-desktop-portal
xdg-desktop-portal-gtk
xdg-desktop-portal-wlr
pipewire
wireplumber
google-noto-sans-fonts
dejavu-sans-fonts
papirus-icon-theme
pavucontrol

# Perfil visual (kitty, nvim, fastfetch, cava y rofi)
fastfetch
cava
cascadia-code-nf-fonts
ripgrep
fd-find
unzip

# Stack web (idéntico al grupo --group web de dev-setup.sh)
nginx
php
php-fpm
php-mysqlnd
php-pgsql
mariadb-server
postgresql-server
nodejs
nodejs-npm
composer

# Editores, servicios y productividad
vim-enhanced
neovim
lazygit
btop
ranger
micro
hugo
git
openssh-server
vsftpd
podman

-@dial-up
-@input-methods
-@standard
%end
