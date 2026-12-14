#!/bin/sh
# Perfil de rede fixo da TV Box (rodar como root).
nmcli connection add type ethernet ifname end0 con-name "Servidor" \
  ipv4.method manual \
  ipv4.addresses 192.168.137.2/24 \
  ipv4.gateway 192.168.137.1 \
  ipv4.dns 8.8.8.8
nmcli connection up "Servidor"
