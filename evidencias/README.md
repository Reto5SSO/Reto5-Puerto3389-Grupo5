# Evidencias

Salidas originales, exportaciones y capturas del laboratorio, conservadas como se generaron. Para interpretarlas, vea [`docs/validacion/`](../docs/validacion/).

| Carpeta | Contenido |
| --- | --- |
| [`diagramas/`](diagramas/) | Diagramas de arquitectura del equipo |
| [`nmap/`](nmap/) | Escaneos Nmap `antes/` y `despues/` de DC01 y SRV-LNX01, más notas de comandos |
| [`ssh/`](ssh/) | ssh-audit (antes, intermedio, después) y configuraciones SSH (`configuracion/`) |
| [`comparativas/`](comparativas/) | Tres comparativas visuales y un resumen textual |
| [`firewall-linux/`](firewall-linux/) | UFW previo y la exportación final del 11-dic-2026 (UFW, nftables, iptables, rutas, puertos, SSH efectivo, reporte) |
| [`firewall-windows/`](firewall-windows/) | Exportación final del 11-dic, exports de DC01 y salidas relacionadas con la GPO |
| [`docker/`](docker/) | Estado previo y final de Docker |
| [`capturas/`](capturas/) | Capturas de pantalla |

## Capturas del informe (Anexo D y figuras)

Carpeta [`capturas/informe/`](capturas/informe/). El número de figura coincide con el del informe en [`ENTREGABLES/`](../ENTREGABLES/Informe_Reto5_Puerto3389_Corregido.docx).

| Figura | Qué muestra |
| --- | --- |
| [Fig. 1](capturas/informe/Fig01_zonas-de-red-VMware.png) | Zonas de red y subredes en VMware (dibuja a ATK01 en VMnet4; su ubicación habitual es VMnet2) |
| [Fig. 7](capturas/informe/Fig07_UFW-y-fail2ban-estado.png) | UFW numerado y jaula `sshd` de fail2ban activa |
| [Fig. 8](capturas/informe/Fig08_Lynis-indice-63.png) | Lynis 3.0.9: índice 63, 266 pruebas |
| [Fig. 9](capturas/informe/Fig09_JUMP01-conexion-TCP-a-DC01-3389.png) | JUMP01: conexión TCP a DC01:3389 |
| [Fig. 10](capturas/informe/Fig10_SSH-con-llave-JUMP01-a-SRV-LNX01.png) | Llave ed25519 en JUMP01 y acceso SSH a SRV-LNX01 |
| [Fig. 11](capturas/informe/Fig11_GPO-perfil-de-dominio.png), [Fig. 12](capturas/informe/Fig12_GPO-perfil-privado.png) | GPO: perfiles de dominio y privado con entrada bloqueada |
| [Fig. 13](capturas/informe/Fig13_UFW-y-DOCKER-USER.png) | UFW y reglas de la cadena `DOCKER-USER` |
| [Fig. 14](capturas/informe/Fig14_puertos-en-escucha-y-contenedores.png) | Puertos en escucha y contenedores (`reto5-proxy-1`, `reto5-app-1`, `reto5-db-1`) |
| [Fig. 15](capturas/informe/Fig15_Nmap-desde-red-de-usuarios.png) | Nmap desde la red de usuarios (ATK01 en VMnet2) |
| [Fig. 16](capturas/informe/Fig16_SSH-con-salto-por-JUMP01.png) | SSH con salto por JUMP01 desde la PC administradora |
| [Fig. 17](capturas/informe/Fig17_SSH-contrasena-y-root-rechazados.png) | SSH: contraseña y `root` rechazados |
| [Fig. 18](capturas/informe/Fig18_intentos-repetidos-SSH.png), [Fig. 19](capturas/informe/Fig19_fail2ban-IP-bloqueada.png) | Intentos repetidos y bloqueo de `10.10.4.129` por fail2ban |
| [Fig. 20](capturas/informe/Fig20_desde-red-NAT-puertos-filtrados.png) | Desde la red NAT: ping responde y los puertos probados aparecen filtrados |
| [Fig. 21](capturas/informe/Fig21_RDP-DC01-via-tunel-SSH.png) | Sesión RDP en DC01 con origen `10.10.4.129` mediante túnel SSH |

Las figuras 2 a 6 del informe corresponden a las capturas de la tabla siguiente (`DC01_roles`, `DC01_auditoria_firewall_1`, `DC01_auditoria_firewall_2_recortada`, `Docker_redes_tabla_completa_sin_cuenta` y `SRV-LNX01_snapshots_recortado`).

## Otras capturas

| Archivo | Qué muestra |
| --- | --- |
| [`windows-gpo/Captura_sesion_2026-12-10_220052.png`](capturas/windows-gpo/Captura_sesion_2026-12-10_220052.png) | GPO: perfil público de Firewall, activo; entrantes Bloquear, salientes Permitir |
| [`windows-gpo/Captura_sesion_2026-12-10_220147.png`](capturas/windows-gpo/Captura_sesion_2026-12-10_220147.png) | GPO: registro del perfil de dominio (16 384 KB; descartados y correctas: Sí) |
| [`windows-gpo/Captura_sesion_2026-12-10_220203.png`](capturas/windows-gpo/Captura_sesion_2026-12-10_220203.png) | GPO: registro del perfil privado |
| [`windows-gpo/Captura_sesion_2026-12-10_220221.png`](capturas/windows-gpo/Captura_sesion_2026-12-10_220221.png) | GPO: registro del perfil público |
| [`windows-dc01/Captura_sesion_2026-12-10_220810.png`](capturas/windows-dc01/Captura_sesion_2026-12-10_220810.png) | `gpresult` en DC01: GPO aplicadas (incluye `FW-RDP-Baseline`) |
| [`windows-dc01/DC01_auditoria_firewall_1.png`](capturas/windows-dc01/DC01_auditoria_firewall_1.png) | Auditoría de DC01: perfiles de firewall, NLA, reglas RDP, puertos en escucha (Fig. 3) |
| [`windows-dc01/DC01_auditoria_firewall_2_recortada.png`](capturas/windows-dc01/DC01_auditoria_firewall_2_recortada.png) | Auditoría de DC01: Spooler y firma SMB (Fig. 4; recortada para omitir una línea de cuenta) |
| [`windows-dc01/DC01_roles.png`](capturas/windows-dc01/DC01_roles.png) | Panel de roles del servidor DC01 (Fig. 2) |
| [`docker/Captura_sesion_2026-12-10_221933.png`](capturas/docker/Captura_sesion_2026-12-10_221933.png) | `docker top` e `inspect` de `reto5-app-1` (usuario `appuser`) |
| [`docker/Docker_redes_tabla_completa_sin_cuenta.png`](capturas/docker/Docker_redes_tabla_completa_sin_cuenta.png) | Inventario de redes Docker (Fig. 5) |
| [`docker/Docker_redes_tabla_completa_recortado.png`](capturas/docker/Docker_redes_tabla_completa_recortado.png), [`docker/Docker_redes_recortado.png`](capturas/docker/Docker_redes_recortado.png) | Versiones recortadas del inventario de redes (contenido distinto entre sí) |
| [`laboratorio/SRV-LNX01_snapshots_recortado.png`](capturas/laboratorio/SRV-LNX01_snapshots_recortado.png) | Instantáneas de SRV-LNX01 (Fig. 6) |
| [`laboratorio/Checklist_pendientes_Reto5.png`](capturas/laboratorio/Checklist_pendientes_Reto5.png) | Lista de trabajo del equipo (no es evidencia de cumplimiento) |

Reporte de comprobaciones Docker del 13-dic-2026: [`docker/final/reporte_comprobaciones_2026-12-13.txt`](docker/final/reporte_comprobaciones_2026-12-13.txt).

Notas previas sobre las capturas: [`capturas/notas-previas/`](capturas/notas-previas/).

## Qué cambió respecto a los archivos originales

- Se reorganizaron en carpetas por tema; **los nombres de archivo se conservaron**.
- [`docker/antes/antes_docker-compose.yml`](docker/antes/antes_docker-compose.yml): se **redactó** el valor de `POSTGRES_PASSWORD` (credencial débil del escenario inseguro).
- **No se incluyó** el respaldo `postgres_backup.sql.gz` (contiene hashes de credenciales de la base de datos).
- **No se incluyen** los respaldos ni reportes de la GPO ni la exportación completa del firewall de DC01 (contienen SID y GUID del dominio); su generación está explicada en [`05-dc01-gpo-rdp.md`](../docs/implementacion/05-dc01-gpo-rdp.md#cómo-obtener-los-archivos-de-la-gpo).
