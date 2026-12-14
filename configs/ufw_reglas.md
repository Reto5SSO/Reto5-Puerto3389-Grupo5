# Reglas UFW de SRV-LNX01

Estado exportado el 11-dic-2026 (`ufw status verbose`):

```text
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)

To                         Action      From
--                         ------      ----
10.10.3.20 22/tcp on ens33 ALLOW IN    10.10.4.0/24
10.10.3.20 80/tcp on ens33 ALLOW IN    10.10.4.0/24
10.10.3.20 80/tcp on ens33 ALLOW IN    10.10.2.0/24

Anywhere on ens37          ALLOW FWD   10.10.3.10 on ens33
```

## Comandos equivalentes

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed

sudo ufw allow in on ens33 to 10.10.3.20 port 22 proto tcp from 10.10.4.0/24
sudo ufw allow in on ens33 to 10.10.3.20 port 80 proto tcp from 10.10.4.0/24
sudo ufw allow in on ens33 to 10.10.3.20 port 80 proto tcp from 10.10.2.0/24
sudo ufw route allow in on ens33 out on ens37 from 10.10.3.10

sudo ufw enable
```

## Qué hace cada regla

| Regla | Efecto |
| --- | --- |
| `deny incoming` | Todo lo entrante se descarta salvo lo permitido abajo |
| `deny routed` | No se reenvía tráfico entre interfaces salvo lo permitido |
| 22/tcp desde `10.10.4.0/24` | SSH solo desde la red de Administración |
| 80/tcp desde `10.10.4.0/24` y `10.10.2.0/24` | HTTP (Nginx) desde Administración y Usuarios |
| `route allow ... from 10.10.3.10` | DC01 puede salir a Internet por `ens37` |

## NAT (iptables)

```bash
sudo iptables -t nat -A POSTROUTING -s 10.10.3.10/32 -o ens37 -j MASQUERADE
sudo sysctl net.ipv4.ip_forward   # debe valer 1
```

## Cadena DOCKER-USER (Docker + iptables)

Reglas observadas junto con UFW (ver [`04-docker.md`](../docs/implementacion/04-docker.md#cadena-docker-user)):

```text
-N DOCKER-USER
-A DOCKER-USER -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A DOCKER-USER -s 10.10.4.0/24 -p tcp -m conntrack --ctstate NEW --ctorigdstport 80 -j ACCEPT
-A DOCKER-USER -s 10.10.2.0/24 -p tcp -m conntrack --ctstate NEW --ctorigdstport 80 -j ACCEPT
-A DOCKER-USER -p tcp -m conntrack --ctstate NEW --ctorigdstport 80 -j DROP
-A DOCKER-USER -j RETURN
```
