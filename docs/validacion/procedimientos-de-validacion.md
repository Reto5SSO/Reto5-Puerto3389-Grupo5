# Procedimientos de validación

Comandos usados o equivalentes para repetir las comprobaciones. Los resultados obtenidos en el laboratorio están en [`resultados-antes-despues.md`](resultados-antes-despues.md).

## Escaneo de puertos (desde ATK01)

Comandos registrados en los encabezados de las salidas originales:

```bash
# SRV-LNX01
nmap -sV -sC -p- 10.10.3.20          # antes
nmap -sV -Pn -p- 10.10.3.20          # después

# DC01
nmap -sV -sC -p- 10.10.3.10
nmap -sV -p 3389 --script rdp-enum-encryption 10.10.3.10   # verificación RDP (antes)
nmap -sV -p 3389 10.10.3.10                                 # verificación RDP (después)
nmap -p 5985,47001,3389 10.10.3.10                          # WinRM y RDP
```

Compare solo escaneos con mismo origen, destino, puertos y opciones.

## SRV-LNX01

```bash
sudo ufw status verbose
sudo iptables -t nat -S POSTROUTING
sysctl net.ipv4.ip_forward
ip route
sudo sshd -T | grep -E "permitrootlogin|passwordauthentication|kbdinteractiveauthentication|maxauthtries|logingracetime|allowgroups"
sudo fail2ban-client status sshd
ss -lntup
ssh-audit 10.10.3.20          # desde un cliente
sudo lynis audit system
```

## Docker

```bash
docker compose ps
docker network inspect reto5_backend           # Internal: true, contenedores app y db
docker top reto5-app-1 -eo user,pid,comm
docker inspect -f 'Usuario configurado: {{.Config.User}}' reto5-app-1
curl -i http://10.10.3.20/health               # endpoint de salud de la aplicación
ss -tlnp | grep -E ':(80|5000|5432)\b'         # solo debe aparecer el puerto 80 del proxy
```

## DC01

```powershell
gpupdate /force
gpresult /scope computer /r
Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction,DefaultOutboundAction
Get-NetFirewallRule -PolicyStore ActiveStore -DisplayName "RDP solo desde Admin*"
Get-Service Spooler,TermService,WinRM | Select-Object Name,Status,StartType
```

Prueba funcional de RDP: abra una sesión desde JUMP01 hacia `10.10.3.10:3389` y ejecute `whoami /user`.

## fail2ban y rechazo de SSH

```bash
# Desde JUMP01: intentos repetidos con un usuario inexistente
for i in $(seq 1 8); do ssh -o BatchMode=yes -o ConnectTimeout=5 falso@10.10.3.20; done
# En SRV-LNX01
sudo fail2ban-client status sshd

# Contraseña y root deben ser rechazados (Permission denied (publickey))
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password tecnico@10.10.3.20
ssh root@10.10.3.20
```

## RDP a DC01 mediante JUMP01 (ejemplo)

En el laboratorio el cliente RDP se conectó a `127.0.0.2:13389` a través de un túnel SSH por JUMP01. Un comando equivalente:

```bash
ssh -N -L 127.0.0.2:13389:10.10.3.10:3389 <usuario>@10.10.4.129
```

Luego abra un cliente RDP hacia `127.0.0.2:13389` y, en DC01, compruebe el origen:

```powershell
Get-NetTCPConnection -LocalPort 3389 -State Established | Select-Object LocalAddress,RemoteAddress
```

## Scripts de recolección

Ver [`scripts/LEEME_scripts.md`](../../scripts/LEEME_scripts.md).

## Buenas prácticas de la validación

- Pruebe cada flujo permitido y cada flujo denegado desde su **origen real**, y registre fecha, interfaz y servicio.
- Acompañe cada denegación con un **control positivo** (el mismo origen alcanza un destino/puerto permitido), para distinguir un bloqueo de política de una caída de red.
- Guarde la salida original sin editar.
