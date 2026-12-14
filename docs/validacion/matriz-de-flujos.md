# Matriz de flujos de red

La matriz oficial del equipo es el documento Word [ENTREGABLES/Matriz_Definitiva_Flujos_Reto5_Puerto3389_FINAL.docx](../../ENTREGABLES/Matriz_Definitiva_Flujos_Reto5_Puerto3389_FINAL.docx). Contiene 24 flujos con origen, destino, interfaz, justificación, control asociado y evidencia. Esta página resume sus identificadores para consulta rápida; no la sustituye. La topología de trabajo sitúa ATK01 en VMnet2 (red de usuarios), jump01 en VMnet4 (red de administración), y SRV-LNX01 y DC01 en VMnet3 (red de servidores). Los flujos administrativos documentados y validados utilizan SSH con llave hacia SRV-LNX01 y RDP hacia DC01 mediante jump01. El proxy alojado en SRV-LNX01 es una vía contemplada en el diseño y no debe confundirse con esos mecanismos ya validados.

## Leyenda de estados (según la matriz)

| Estado | Significado |
| --- | --- |
| IMPLEMENTADO | Configuración aplicada y documentada |
| VALIDADO | Comprobado con una prueba funcional directa (sesión RDP, SSH por llave, ICMP/DNS/HTTPS, aplicación) |
| OBSERVADO | Visto en la salida de una herramienta de auditoría (Nmap, ssh-audit, Lynis) |

## Resumen de los 24 flujos

| ID | Origen → destino | Protocolo / puerto | Acción | Implementación | Validación |
| --- | --- | --- | --- | --- | --- |
| FL-01 | JUMP01 → DC01 | TCP 3389 (RDP) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-02 | Cliente autorizado (llave) → SRV-LNX01 | TCP 22 (SSH) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-03 | tecnico@srvlnx01 → SRV-LNX01 | TCP 22 (SSH) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-04 | ATK01 (kali@kali) → SRV-LNX01 | TCP 22 (SSH) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-05 | ATK01 → DC01 | TCP 3389 (RDP) | DENY | IMPLEMENTADO | OBSERVADO |
| FL-06 | ATK01 → DC01 | TCP 5985/5986 (WinRM) | DENY | IMPLEMENTADO | OBSERVADO |
| FL-07 | ATK01 → DC01 | TCP 135/445/dinámicos (Spooler) | DENY | IMPLEMENTADO | VALIDADO |
| FL-08 | ATK01 → SRV-LNX01 | TCP 22 sin llave | DENY | IMPLEMENTADO | OBSERVADO |
| FL-09 | ATK01 → SRV-LNX01 | TCP 5432 (PostgreSQL) | DENY | IMPLEMENTADO | OBSERVADO |
| FL-10 | SRV-LNX01 → gateway NAT 192.168.52.2 | ICMP | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-11 | SRV-LNX01 → 8.8.8.8 | ICMP | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-12 | SRV-LNX01 → DNS externo | TCP/UDP 53 | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-13 | SRV-LNX01 → ubuntu.com | TCP 443 (HTTPS) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-14 | JUMP01 → DC01 (enrutado) | TCP 3389 | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-15 | Clientes → SRV-LNX01 (Nginx 1.27.5) | TCP 80 (HTTP) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-16 | Nginx → Flask (interno Docker) | TCP 5000 | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-17 | Flask → PostgreSQL (interno Docker) | TCP 5432 | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-18 | Clientes de dominio → DC01 | TCP/UDP 53 (DNS) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-19 | Clientes de dominio → DC01 | TCP/UDP 88 (Kerberos) | ALLOW | IMPLEMENTADO | VALIDADO |
| FL-20 | Clientes de dominio → DC01 | TCP/UDP 389 (LDAP) | ALLOW | IMPLEMENTADO | OBSERVADO |
| FL-21 | Clientes de dominio → DC01 | TCP 636 (LDAPS) | ALLOW | IMPLEMENTADO | OBSERVADO |
| FL-22 | Clientes de dominio → DC01 | TCP 3268/3269 (Catálogo Global) | ALLOW | IMPLEMENTADO | OBSERVADO |
| FL-23 | Clientes de dominio → DC01 | TCP 445 (SMB, SYSVOL/NETLOGON) | ALLOW | IMPLEMENTADO | OBSERVADO |
| FL-24 | Clientes de dominio → DC01 | TCP 135 + dinámicos (MS-RPC) | ALLOW | IMPLEMENTADO | OBSERVADO |

Totales según la matriz: 24 implementados · 15 validados (FL-01 a FL-04, FL-07, FL-10 a FL-19) · 9 observados.

## Pruebas de flujos realizadas (informe §6.1)

Pruebas manuales entre el 1 y el 11 de diciembre de 2026, desde el origen real de cada flujo:

| ID | Origen real | Destino : puerto | Esperado | Resultado | Evidencia |
| --- | --- | --- | --- | --- | --- |
| F1 | ATK01 en VMnet8 | DC01 : 3389 | Cerrado/filtrado | Cumple: filtrado | [Fig. 20](../../evidencias/capturas/informe/Fig20_desde-red-NAT-puertos-filtrados.png) |
| F2 | ATK01 en VMnet8 | SRV-LNX01 : 22 | Cerrado/filtrado | Cumple: filtrado | [Fig. 20](../../evidencias/capturas/informe/Fig20_desde-red-NAT-puertos-filtrados.png) |
| F3 | SRV-LNX01 | Internet : 443 | Permitido | Cumple: HTTPS a ubuntu.com con respuesta HTTP/2 200 | Matriz, FL-13 |
| F4 | Host de salto (VMnet4) | DC01 : 3389 con NLA | Permitido | Cumple: sesión RDP; DC01 registra origen `10.10.4.129` (túnel SSH por JUMP01) | [Fig. 21](../../evidencias/capturas/informe/Fig21_RDP-DC01-via-tunel-SSH.png), [Fig. 9](../../evidencias/capturas/informe/Fig09_JUMP01-conexion-TCP-a-DC01-3389.png) |
| F5 | Host de salto (VMnet4) | SRV-LNX01 : 22 con llave | Permitido | Cumple | [Fig. 10](../../evidencias/capturas/informe/Fig10_SSH-con-llave-JUMP01-a-SRV-LNX01.png), [Fig. 16](../../evidencias/capturas/informe/Fig16_SSH-con-salto-por-JUMP01.png) |
| F6 | ATK01 en VMnet2 | SRV-LNX01 : 80 | Permitido (control positivo) | Cumple: 80/tcp abierto | [Fig. 15](../../evidencias/capturas/informe/Fig15_Nmap-desde-red-de-usuarios.png) |
| F7 | ATK01 en VMnet2 | DC01 : 3389 · SRV-LNX01 : 22 · base de datos | Denegado | Cumple: 3389, 22 y 5432 filtrados | [Fig. 15](../../evidencias/capturas/informe/Fig15_Nmap-desde-red-de-usuarios.png) |
| F8 | ATK01 en VMnet2 y VMnet3 | DC01 : 5985 · 47001 | Denegado | Cumple: filtrados | [Nmap WinRM](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_Verificacion_WinRM_RDP.txt) |
| F9 | Host de salto | SRV-LNX01 : 22 con contraseña / como root | Rechazado | Cumple: `Permission denied (publickey)` | [Fig. 17](../../evidencias/capturas/informe/Fig17_SSH-contrasena-y-root-rechazados.png) |

## Puntos por reconciliar

Ver [`alcance-y-limitaciones.md`](alcance-y-limitaciones.md#puntos-reconciliados-y-pendientes).
