#!/bin/bash
# Envía ENTER periódico a la VM constructora: con --no-virt, Anaconda espera
# confirmación al terminar la instalación. Se usa con VBoxManage headless.
VM="${1:-BlyadLinux-Builder}"
for i in $(seq 1 1500); do
  VBoxManage controlvm "$VM" keyboardputscancode 1c 9c >/dev/null 2>&1
  sleep 5
done
