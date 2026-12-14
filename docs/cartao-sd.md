# Preparação do MicroSD de 128 GB

> Atenção: estes comandos apagam tudo o que estiver no cartão.

```bash
mkdir -p /mnt/dados
wipefs -a /dev/mmcblk0          # apaga assinaturas antigas
fdisk /dev/mmcblk0              # o (nova tabela MBR), n (partição primária única), w (gravar)
mkfs.ext4 -F /dev/mmcblk0p1     # formata em ext4
reboot                          # limpa a tabela em cache no kernel
```

Depois do reboot:

```bash
mount /dev/mmcblk0p1 /mnt/dados
df -h | grep mmcblk0
```
