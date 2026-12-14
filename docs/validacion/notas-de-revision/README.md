# Notas de revisión del equipo

Notas de trabajo escritas durante la preparación de la entrega. Se conservan **sin modificar** como registro. Algunas afirmaciones quedaron superadas por evidencias posteriores.

| Nota | Fecha | Comentario |
| --- | --- | --- |
| [`Revision_Reto5_2026-12-10.md`](Revision_Reto5_2026-12-10.md) | 10-dic | Análisis de los escaneos DC01 (19 / 26 / 27 / 17) |
| [`Validacion_Reto5.md`](Validacion_Reto5.md) | 10-dic | Tabla validada; compara 26 → 17 para DC01 |
| [`Tabla_Reto5_verificada_2026-12-10.csv`](Tabla_Reto5_verificada_2026-12-10.csv) | 10-dic | Conteos recontados desde las salidas |
| [`Catalogo_Evidencias_Reto5_20261210.md`](Catalogo_Evidencias_Reto5_20261210.md) | 10-dic | Catálogo de evidencias E-01 a E-09 |
| [`Avance_objetivos_Reto5_20261210.md`](Avance_objetivos_Reto5_20261210.md) | 10-dic | Avance por objetivo |
| [`Estado_Revision_Reto5_2026-12-11.md`](Estado_Revision_Reto5_2026-12-11.md) | 11-dic | Actualiza lo anterior con las exportaciones nuevas |

Las notas mencionan el script `Test-Segmentacion.ps1` y una plantilla de matriz CSV; ya no forman parte del repositorio.

## Qué quedó superado

- *No hay exportación final de UFW/nftables* (catálogo E-05): ya existe en [`evidencias/firewall-linux/exportacion-final-2026-12-11/`](../../../evidencias/firewall-linux/exportacion-final-2026-12-11/).
- *Los scripts están sin ejecutar*: las exportaciones del 11-dic-2026 las generaron los scripts del repositorio. Esa frase no debe tomarse como estado actual.
- *No hay evidencia de fail2ban ni de Lynis* (estado del 11-dic): el informe incluye capturas ([fail2ban](../../../evidencias/capturas/informe/Fig07_UFW-y-fail2ban-estado.png), [Lynis](../../../evidencias/capturas/informe/Fig08_Lynis-indice-63.png)).
- *Falta el usuario efectivo de los procesos Docker* (catálogo E-06 y avance de objetivos): existe una captura posterior ([`Captura_sesion_2026-12-10_221933.png`](../../../evidencias/capturas/docker/Captura_sesion_2026-12-10_221933.png)) que muestra el usuario configurado `appuser` en `reto5-app-1`. Solo cubre ese contenedor.

## Lectura adoptada para DC01

`Validacion_Reto5.md` compara los escaneos de DC01 como **26 → 17** y `Revision_Reto5_2026-12-10.md` propone 19 → 19. El equipo adoptó **26 → 17** (escenario inseguro frente a endurecido), con el 19 como referencia del firewall predeterminado. Datos crudos: [`resultados-antes-despues.md`](../resultados-antes-despues.md#dc01-26--17).
