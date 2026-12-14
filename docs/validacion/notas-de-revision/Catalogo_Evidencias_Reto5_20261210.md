# Catálogo de evidencia revisada — Reto 5

Fecha de revisión: 10 de diciembre de 2026. Este catálogo se elaboró a partir del inventario local y de los archivos encontrados en el proyecto. No certifica el estado actual de las VMs.

| ID | Ubicación y evidencia | Objetivo | Qué sustenta | Límite / trabajo pendiente |
|---|---|---|---|---|
| E-01 | `Entregable_2_Auditorias/02_Evidencias/Nmap_Antes` y `Nmap_Despues`; `evidencias/Kali` | Auditoría y comparación | Hay salidas de Nmap previas y posteriores de Windows y Ubuntu; incluye verificaciones enfocadas de servicios Windows. | Comparar solo pares con mismo origen, destino, puertos y opciones. Nmap `filtered` no identifica por sí solo qué regla/dispositivo bloquea; TCP no cubre UDP. |
| E-02 | `Entregable_2_Auditorias/02_Evidencias/SSH_Audit_Antes` y `SSH_Audit_Despues`; `evidencias/Ubuntu_Server/SSH` | Hardening SSH | Hay auditoría SSH anterior/posterior y archivos de configuración anterior/endurecida; el informe posterior local reporta 0 FAIL y 0 WARN. | El archivo de configuración no prueba qué configuración está activa en este momento. Falta capturar en la VM el estado efectivo final y documentar las diferencias interpretadas. |
| E-03 | `Entregable_2_Auditorias/03_Comparacion` | Antes/después | Tres comparativas visuales: DC01, SRV-LNX01 y algoritmos SSH. | Acompañar cada comparativa con resultados crudos, fechas y explicación de qué cambió. |
| E-04 | `evidencias/Windows_Server` (exportaciones GPO, perfiles/reglas de firewall, puertos abiertos); `Entregable_3_Firewalls_SSH/02_Evidencias/DC01_auditoria_firewall_1.png` y `_2_recortada.png` | Firewall Windows | Hay artefactos GPO/firewall y auditoría visual de perfiles habilitados, NLA, reglas relacionadas con RDP, puertos administrativos, Print Spooler y firma SMB. | La exportación GPO no demuestra que se aplicó en el host. La captura marca algunos puertos escuchando y una política entrante como no configurada; revisar esos hallazgos frente a la política objetivo. |
| E-05 | `evidencias/Ubuntu_Server/Firewall/antes_ufw.txt` y `antes_ufw_raw.txt` | Firewall Linux | Hay evidencia de estado previo de UFW. | En la carpeta revisada no encontré un export posterior equivalente de UFW/nftables. Añadir export final cuando se pueda acceder a SRV-LNX01. |
| E-06 | `evidencias/Ubuntu_Server/Docker/Estado_Final` y `Docker/Backups`; `Entregable_3_Firewalls_SSH/02_Evidencias/Docker_redes_tabla_completa_sin_cuenta.png` | Docker | Hay archivos de estado de contenedores, publicación de puertos, red backend y configuración anterior, más captura de redes Docker presentes. El estado registrado indica publicación web en el proxy y PostgreSQL sin puerto host publicado. | La lista de redes no demuestra aislamiento efectivo. Faltan prueba de conectividad entre redes, verificación de `network_mode`/membresía y evidencia del usuario efectivo del proceso. |
| E-07 | `Evidencia_Nueva_20261210/SRV-LNX01_snapshots_recortado.png` | Antes/después | El Administrador de instantáneas presenta una línea base insegura y un estado endurecido. | Un snapshot no sustituye las verificaciones técnicas antes/después. |
| E-08 | `Evidencia_Nueva_20261210/Checklist_pendientes_Reto5.png` | Organización de objetivos | Lista matriz de flujos, diagrama VMnet, exportaciones de firewall, configuración SSH, scripts, evidencia de ejecución, Docker sin root y aislamiento Docker como pendientes. | Es una lista de trabajo, no evidencia de que los controles estén cumplidos. |
| E-09 | `Entregable_4_Scripts/01_Archivos` (añadido en esta revisión) | Preparación de pruebas | Incluye recolector Windows y Linux/Docker, verificador TCP basado en matriz, plantilla CSV vacía y guía de uso. | Los scripts están sin ejecutar; no se adjuntan resultados de ejecución. |

## Priorización de pendientes

1. Completar y aprobar la matriz de flujos y el diagrama VMnet con la arquitectura real.
2. Volver a encender/acceder a las VMs y ejecutar pruebas TCP permitidas y denegadas desde sus orígenes reales, incluyendo un control positivo para cada denegación.
3. Exportar el firewall final de Ubuntu y el estado efectivo del firewall de Windows.
4. Confirmar SSH efectivo en el host y registrar contexto de `Match` si la configuración lo usa.
5. Verificar aislamiento entre redes Docker, puertos publicados y usuario efectivo del proceso de cada servicio.
6. Preparar informes de Entregables 2 y 3 y capturas fechadas de ejecución de scripts.

## Conclusión que la evidencia permite

Se documentan cambios y configuraciones de hardening con evidencia textual y comparativa. La efectividad de la segmentación de red y del aislamiento Docker queda pendiente de pruebas directas en el laboratorio.
