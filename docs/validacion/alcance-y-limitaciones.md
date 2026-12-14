# Alcance, estado y limitaciones

## Qué se implementó

- Segmentación VMnet2 / VMnet3 / VMnet4 / VMnet8 y host de salto JUMP01 ([arquitectura](../arquitectura/arquitectura-de-red.md)).
- Firewall de host en Windows (GPO `FW-RDP-Baseline`) y en Linux (UFW + `DOCKER-USER`), RDP restringido a la red de administración, WinRM filtrado.
- SSH endurecido en SRV-LNX01, fail2ban, y salida NAT para DC01.
- Docker con Nginx, Flask/Gunicorn y PostgreSQL en una red interna.
- Auditorías Nmap, ssh-audit y Lynis, y exportaciones finales del 11-dic-2026.

## Mejora pendiente

Una **tercera interfaz de SRV-LNX01 conectada a VMnet4**, con reglas UFW por IP autorizada, fue planteada por el profesor como mejora. **No llegó a implementarse.** Es el diseño objetivo que muestran el diagrama y la matriz.

## Limitaciones de las evidencias

- Las exportaciones y capturas describen estados fechados (1 al 11 de diciembre de 2026), no el estado actual de las máquinas.
- Nmap `filtered` no identifica qué regla o dispositivo bloquea; Nmap cubrió TCP, no UDP.
- Un archivo de configuración no prueba la configuración activa; el estado efectivo de SSH y UFW se exportó el 11-dic-2026.
- La lista de redes Docker no demuestra por sí sola el aislamiento; este se apoya además en `Internal: true`, la ausencia de puertos publicados, la cadena `DOCKER-USER` y el escaneo externo.
- La validación cruzada con otro grupo no está documentada.

## Puntos reconciliados y pendientes

| # | Tema | Estado | Detalle |
| --- | --- | --- | --- |
| 1 | Quién enruta administración ↔ servidores | Reconciliado | Lo hace el host anfitrión (direcciones `.1`), según el informe y `Rutas.txt`. La matriz se corrigió; el diagrama representa el diseño objetivo |
| 2 | Ubicación de ATK01 | Reconciliado | VMnet2 habitual; temporalmente VMnet3 (`10.10.3.30`) y VMnet8. Informe, matriz y demás documentos coinciden; la Figura 1 del informe (imagen) lo dibuja en VMnet4 y así se aclara en el texto de la figura |
| 3 | SSH: política frente a UFW | **Pendiente de alinear** | Política objetivo: redes de servidores y, en administración, solo el host de salto. UFW implementado: `22/tcp` desde `10.10.4.0/24` |
| 4 | fail2ban | Resuelto | Evidencia en Fig. 7, 18 y 19 |
| 5 | Lynis | Resuelto con captura | Fig. 8; el reporte `.dat` no está en el repositorio |
| 6 | DC01: 26 → 17 | Decidido | Ver [resultados](resultados-antes-despues.md#dc01-26--17) |
| 7 | Orden de los escaneos de SRV-LNX01 | Aclarado | Se tomaron sobre las instantáneas de VMware |
| 8 | Acciones predeterminadas del firewall de Windows | Aclarado | `NotConfigured` es el valor de la consulta local; la GPO fija Bloquear |
| 9 | HTTP desde JUMP01 a `10.10.3.20:80` | **No validado** | La comprobación más reciente presentó *timeout*. Las pruebas internas del 13-dic (Nginx → Flask) son satisfactorias, pero no demuestran conectividad desde la red de administración. Ver [`04-docker.md`](../implementacion/04-docker.md#comprobaciones-y-alcance) |
