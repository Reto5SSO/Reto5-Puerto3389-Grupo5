# Evidencia complementaria — Reto 5

Capturas disponibles en el proyecto y organizadas para facilitar su revisión. Son registros puntuales del laboratorio; no certifican el estado actual de las máquinas ni demuestran por sí solas la efectividad de la segmentación.

| Archivo | Qué muestra | Alcance |
|---|---|---|
| DC01_roles.png | Panel de roles de servidor de DC01. | Estado visible del panel en la fecha de captura. |
| DC01_auditoria_firewall_1.png | Auditoría de perfiles de firewall, NLA, reglas RDP y puertos en escucha. | Muestra hallazgos que requieren contrastarse con la política esperada. |
| DC01_auditoria_firewall_2_recortada.png | Continuación de la auditoría: estado de Spooler y firma SMB. | Recortada para omitir la línea de cuenta de la consola. |
| Docker_redes_tabla_completa_sin_cuenta.png | Inventario de redes Docker. | La lista de redes no prueba aislamiento efectivo ni ejecución sin privilegios. |
| SRV-LNX01_snapshots_recortado.png | Árbol de snapshots de la VM. | No sustituye las verificaciones técnicas antes/después. |
| Checklist_pendientes_Reto5.png | Lista de objetivos aún por demostrar. | Es una lista de trabajo, no evidencia de que los controles estén cumplidos. |

No se incluyen contraseñas ni archivos de auditoría crudos con información adicional. Para concluir sobre segmentación, completar una matriz de flujos aprobada y probar cada flujo permitido y denegado desde su origen real, con un control positivo.
