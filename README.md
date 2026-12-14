# rk322x-servidor

TV Box RockChip RK322x transformada em servidor headless (sem monitor e teclado) com Armbian, rodando o **Home Assistant** para controlar as luzes inteligentes da casa, com atalhos de teclado no PC via AutoHotkey.

## Hardware e sistema

| Item | Detalhe |
|---|---|
| Placa | TV Box RockChip RK322x |
| Sistema | Armbian (base Debian Trixie) na memória interna eMMC (`mmcblk2`, ~7,3 GiB) |
| Armazenamento extra | MicroSD 128 GB (`mmcblk0p1`, ~125 GiB, ext4) em `/mnt/dados` |
| Rede | Ethernet `end0` ligada ao PC Windows (compartilhamento de internet), IP fixo `192.168.137.2` |
| Acesso | SSH (`ssh root@192.168.137.2`) |
| Automação | Home Assistant em `http://192.168.137.2:8123` |

## O que foi feito

1. **Troca do sistema**: Android original substituído pelo Armbian e boot passado do MicroSD para a eMMC, liberando o cartão para dados.
2. **MicroSD de 128 GB**: assinaturas antigas apagadas, nova tabela MBR com uma partição única e formatação em ext4. Ver [`docs/cartao-sd.md`](docs/cartao-sd.md).
3. **Rede fixa**: perfil `Servidor` no NetworkManager para a `end0`, subindo no boot pelo crontab. Ver [`config/rede.sh`](config/rede.sh) e [`config/crontab-root.txt`](config/crontab-root.txt).
4. **SSH**: login do root liberado em `/etc/ssh/sshd_config`. Ver [`config/sshd_config.trecho`](config/sshd_config.trecho).

## Atalhos de teclado (AutoHotkey)

O script [`autohotkey/luz.ahk`](autohotkey/luz.ahk) roda no PC Windows e chama a API do Home Assistant.

| Atalho | Ação |
|---|---|
| `Ctrl + Alt + L` | Alterna a lâmpada |
| `Ctrl + Alt + T` | Alterna a tomada |
| `Ctrl + Alt + 1` / `2` | Liga / desliga a lâmpada |
| `Ctrl + Alt + 3` / `4` / `5` | Brilho 10% / 50% / 100% |

Para usar:

1. Instale o [AutoHotkey v2](https://www.autohotkey.com/).
2. No Home Assistant, vá em **Perfil → Segurança → Tokens de acesso de longa duração** e crie um token.
3. Salve o token em um arquivo `token.txt` na mesma pasta do script. Esse arquivo está no `.gitignore` e nunca deve ir para o repositório.
4. Ajuste `LUZ` e `TOMADA` com os IDs das suas entidades e rode o `luz.ahk`.

## Problemas e soluções

| Sintoma | Causa | Solução |
|---|---|---|
| Wi-Fi não funciona (`ssv6200: Failed to initialize mac`) | Driver do chip SSV6006C0 instável no kernel do Armbian | Wi-Fi desativado (`wlan0` DOWN); uso só da Ethernet `end0` |
| Erro ao montar o SD (`wrong fs type`, `JBD2: no valid journal superblock found`) | Restos da partição antiga (`armbi_root`) e tabela em cache no kernel | `wipefs -a`, partição recriada no `fdisk`, `mkfs.ext4 -F` e reboot |
| Aviso `your fstab has been modified, but systemd still uses the old version` | Cache do systemd dessincronizado | Conferência do `/etc/fstab` e reboot (ou `systemctl daemon-reload`) |
| SSH recusando o root (`Permission denied`) | Armbian bloqueia login direto do root | `PermitRootLogin yes` e reinício do SSH |
| Erro ao salvar rede no `nmtui` (`org.freedesktop.PolicyKit1 was not provided`) | Imagem mínima sem `polkitd` | Alterar a rede como root (`sudo su`) |
| Rede não conecta sozinha no boot | Bug do `autoconnect` do NetworkManager nessa versão | Crontab do root espera 10 s e sobe o perfil à força |
| Perfis `end0` duplicados a cada boot | `nmcli device connect end0` sem perfil gerava perfis novos | Perfil fixo `Servidor` e crontab com `nmcli connection up "Servidor"` |

## Comandos do dia a dia

```bash
armbianmonitor -m   # temperatura e uso da CPU
df -h               # espaço em disco
poweroff            # desligar com segurança
```

## Pendências

- [ ] Registrar o MicroSD no `/etc/fstab` com UUID e `nofail` (modelo em [`config/fstab.exemplo`](config/fstab.exemplo)).
