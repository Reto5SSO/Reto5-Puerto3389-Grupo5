# Scripts

Scripts de **auditoría de solo lectura**: recolectan el estado del sistema y lo guardan en archivos. No aplican hardening ni modifican firewall, servicios, redes ni contenedores. `check-exposure.sh` y `Test-OpenPorts.ps1` son los scripts que pide el reto; `auditoria_windows.ps1` y la versión del 11-dic de `check-exposure.sh` aportan comprobaciones distintas que se complementan.

| Script | Sistema | Qué aporta |
| --- | --- | --- |
| [`check-exposure.sh`](check-exposure.sh) | Linux (SRV-LNX01) | Interfaces, rutas, puertos en escucha, UFW, nftables, parámetros efectivos de SSH y **Docker** (redes, contenedores, usuario de cada contenedor) |
| [`Test-OpenPorts.ps1`](Test-OpenPorts.ps1) | Windows Server (DC01) | Sistema, perfiles de firewall, puertos **TCP y UDP** en escucha, reglas de entrada Allow y transcripción. Genera la exportación final del 11-dic |
| [`auditoria_windows.ps1`](auditoria_windows.ps1) | Windows Server (DC01) | Perfiles y reglas activas del firewall, puertos TCP, **RDP y NLA**, servicios relevantes (incl. Spooler), **SMB**, **GPO aplicadas** (`gpresult`) y SHA-256 de la salida |
| [`complementarios/check-exposure_2026-12-11.sh`](complementarios/check-exposure_2026-12-11.sh) | Linux | `iptables-save` (regla NAT), `ip_forward`, `sshd -T` completo y `sshd -t`, `ufw show raw`. Genera la exportación final del 11-dic |

## `check-exposure.sh`

- **Parámetro:** directorio base de salida (opcional; por defecto `./evidencia_exposure`).
- **Ejecución** (`sudo -n` se usa solo para UFW y nftables; ejecútelo con permisos si necesita esos datos):

```bash
bash check-exposure.sh
# o con permisos administrativos
sudo bash check-exposure.sh
```

- **Salida:** carpeta `<base>/<host>-<fecha>/` con `01_sistema.txt`, `02_interfaces.txt`, `03_rutas.txt`, `04_puertos_escucha.txt`, `05_ufw.txt`, `06_nftables.txt`, `07_sshd_efectivo.txt`, `08_docker_redes.txt`, `09_docker_contenedores.txt`, `10_docker_inspect.txt` y `LEEME.txt`. Si Docker no está instalado, las secciones de Docker lo indican.

## `Test-OpenPorts.ps1`

- **Parámetros:** ninguno.
- **Requisito:** PowerShell **como administrador** (el script lo exige).
- **Ejecución:**

```powershell
.\Test-OpenPorts.ps1
# si PowerShell bloquea la ejecución de scripts:
powershell -ExecutionPolicy Bypass -File .\Test-OpenPorts.ps1
```

- **Salida:** carpeta `Auditoria_Windows_<fecha>\` junto al script, con `Reporte_Auditoria_Windows.txt` (transcripción) y los CSV `Firewall_Perfiles.csv`, `Puertos_TCP.csv`, `Puertos_UDP.csv` y `Firewall_Reglas_Entrada_ALLOW.csv`.

## `auditoria_windows.ps1`

- **Parámetros:** ninguno. Se recomienda PowerShell como administrador para obtener todos los datos.
- **Ejecución:**

```powershell
.\auditoria_windows.ps1
```

- **Salida:** carpeta `auditoria_windows_<EQUIPO>_<fecha>` junto al script, con `00_sistema.txt`, `01_firewall_perfiles.txt`, `02_reglas_activas.csv`, `03_tcp_escucha.csv`, `04_rdp_nla.txt`, `05_servicios_relevantes.txt`, `06_smb.txt`, `07_gpo_equipo.txt` y `SHA256SUMS.csv`.

## Complementario (versión del 11-dic-2026 de `check-exposure.sh`)

```bash
sudo bash complementarios/check-exposure_2026-12-11.sh
```

- **Salida:** `~/Auditoria_Linux_<fecha>/` con `Reporte_Auditoria_Linux.txt` y los archivos `Puertos_Escucha.txt`, `Interfaces_IP.txt`, `Rutas.txt`, `nftables.txt`, `iptables.txt`, `ufw.txt` y `SSH_Efectivo.txt`.

Resultados ya generados: [`evidencias/firewall-linux/exportacion-final-2026-12-11/`](../evidencias/firewall-linux/exportacion-final-2026-12-11/) y [`evidencias/firewall-windows/exportacion-final-2026-12-11/`](../evidencias/firewall-windows/exportacion-final-2026-12-11/).

## Antes de compartir los resultados

Las salidas contienen direcciones IP, nombres de equipo, reglas y rutas internas. Revíselas antes de copiarlas a [`evidencias/`](../evidencias/).
