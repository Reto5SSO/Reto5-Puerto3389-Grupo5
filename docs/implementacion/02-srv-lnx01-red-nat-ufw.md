# 02 · SRV-LNX01: reenvío, NAT y firewall (UFW)

Origen de los datos: exportación del 11-dic-2026 en [`evidencias/firewall-linux/exportacion-final-2026-12-11/`](../../evidencias/firewall-linux/exportacion-final-2026-12-11/).

## Interfaces y rutas observadas

```text
ens33  10.10.3.20/24        (VMnet3)
ens37  192.168.52.132/24    (VMnet8, NAT)

default via 192.168.52.2 dev ens37
10.10.3.0/24 dev ens33
10.10.4.0/24 via 10.10.3.1 dev ens33
```

## Reenvío IP

La auditoría registra `net.ipv4.ip_forward = 1`.

```bash
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-forward.conf
sudo sysctl --system
```

## NAT para DC01

La exportación de `iptables` contiene esta regla, además de las reglas que Docker crea para sus propias redes:

```text
-A POSTROUTING -s 10.10.3.10/32 -o ens37 -j MASQUERADE
```

Equivalente:

```bash
sudo iptables -t nat -A POSTROUTING -s 10.10.3.10/32 -o ens37 -j MASQUERADE
```

> Los archivos no indican cómo se hizo persistente esta regla. Si se reproduce el laboratorio, defina el mecanismo de persistencia (por ejemplo `iptables-persistent`) y compruébelo tras reiniciar.

## UFW

Estado exportado (`ufw status verbose`):

```text
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)

10.10.3.20 22/tcp on ens33 ALLOW IN    10.10.4.0/24
10.10.3.20 80/tcp on ens33 ALLOW IN    10.10.4.0/24
10.10.3.20 80/tcp on ens33 ALLOW IN    10.10.2.0/24
Anywhere on ens37          ALLOW FWD   10.10.3.10 on ens33
```

Comandos equivalentes y explicación en [`configs/ufw_reglas.md`](../../configs/ufw_reglas.md). Captura de `ufw status numbered`: [Fig. 7](../../evidencias/capturas/informe/Fig07_UFW-y-fail2ban-estado.png).

Para los puertos publicados por Docker, UFW no basta: ver la cadena `DOCKER-USER` en [`04-docker.md`](04-docker.md#cadena-docker-user).

## Fail2ban

Jaula `sshd` activa ([Fig. 7](../../evidencias/capturas/informe/Fig07_UFW-y-fail2ban-estado.png)). Prueba: desde JUMP01 se repitieron intentos fallidos de SSH y fail2ban bloqueó `10.10.4.129` ([Fig. 18](../../evidencias/capturas/informe/Fig18_intentos-repetidos-SSH.png) y [Fig. 19](../../evidencias/capturas/informe/Fig19_fail2ban-IP-bloqueada.png)).

```bash
sudo fail2ban-client status sshd
```

Parámetros configurados: ver [`03-ssh-endurecido.md`](03-ssh-endurecido.md).

## Verificación

Ver [procedimientos de validación](../validacion/procedimientos-de-validacion.md#srv-lnx01).
