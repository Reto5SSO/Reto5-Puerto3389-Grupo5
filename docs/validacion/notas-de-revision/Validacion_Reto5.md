# Validación de evidencias — Reto 5

## Criterio
Se priorizaron las salidas originales dentro de `Proyecto Final SSO v2.zip`. Nmap: se contaron líneas `open` y se conservaron los estados agregados `Not shown` del propio reporte. ssh-audit: conteo literal de etiquetas `[fail]`, `[warn]` y `[info]`, incluidas etiquetas de recomendaciones/diagnósticos que el formato marca como info. Los CSV consolidados se usaron como contraste, no como sustituto de las salidas originales.

## Tabla validada

| Equipo / prueba | Antes | Después | Comparabilidad y lectura | Fuentes del ZIP |
|---|---:|---:|---|---|
| DC01, barrido TCP 1–65535 (`-sV -sC -p-`) | 26 open; 65,509 closed; 0 filtered reportados | 17 open; 0 closed reportados; 65,518 filtered | Comparable por destino y método. Los reportes muestran respuestas distintas (`reset` antes, `no-response` después); no interpretar filtered como closed. Reducción observada: 9 puertos abiertos en esas capturas. | `Entregable_2_Auditorias/02_Evidencias/Nmap_Antes/WindowsServer2022_Nmap_ANTES_Escaneo_Ampliado_27_Puertos.txt`; `.../Nmap_Despues/WindowsServer2022_Nmap_DESPUES_HARDENING.txt` |
| DC01, TCP/3389 RDP | open | filtered | Par específico comparable en puerto/host; filtrado indica falta de respuesta desde el origen, no prueba que el servicio esté deshabilitado. | `.../Nmap_Antes/WindowsServer2022_Nmap_ANTES_Verificacion_RDP.txt`; `.../Nmap_Despues/WindowsServer2022_Nmap_DESPUES_Verificacion_RDP.txt` |
| SRV-LNX01, barrido TCP 1–65535 | 3 open (22, 80, 5432); 65,532 closed; 0 filtered reportados | 2 open (22, 80); 65,533 closed; 0 filtered reportados | Comparable por destino y cobertura. El comando posterior añade `-Pn`; el resultado registra PostgreSQL 5432 como no abierto en el escaneo posterior. | `.../Nmap_Antes/UbuntuServer_Nmap_ANTES.txt`; `.../Nmap_Despues/UbuntuServer_Nmap_DESPUES.txt` |
| SRV-LNX01, ssh-audit | 6 FAIL; 9 WARN; 39 INFO | 0 FAIL; 0 WARN; 25 INFO | Conteos literales comprobados en archivos originales. Las categorías son hallazgos/etiquetas de auditoría, no puertos. El resultado posterior aún contiene un diagnóstico INFO de limitación de conexiones (DHEat). | `.../SSH_Audit_Antes/UbuntuServer_SSH_Audit_ANTES.txt`; `.../SSH_Audit_Despues/UbuntuServer_SSH_Audit_DESPUES.txt` |
| Lynis | No disponible | No disponible | No se localizó reporte Lynis `.log`, `.dat` o `.txt` en el inventario de 181 entradas; no se validan score ni hallazgos. | Inventario completo del ZIP |

## Discrepancias de consolidados

`Revision_Entregable_2_20261202_085733/Resultados_Nmap.csv` atribuye al Nmap de Windows cifras de 19/17 puertos, mientras que el emparejamiento original homogéneo aquí seleccionado cuenta 26/17 líneas open. La cifra “27” en el nombre del archivo tampoco coincide con sus 26 líneas `open`. Para SRV-LNX01, el CSV registra 3/2 open, coincidente con los originales. `Resultados_SSH_Audit.csv` concuerda con los conteos originales (6/9/39 y 0/0/25). Se conserva esta discrepancia para corregir el informe fuente; no se promedian ni mezclan versiones.

## Archivos fuente relevantes

- DC01 antes: `Proyecto Final SSO/Entregable_2_Auditorias/02_Evidencias/Nmap_Antes/WindowsServer2022_Nmap_ANTES_Escaneo_Ampliado_27_Puertos.txt`
- DC01 después: `Proyecto Final SSO/Entregable_2_Auditorias/02_Evidencias/Nmap_Despues/WindowsServer2022_Nmap_DESPUES_HARDENING.txt`
- RDP antes/después: `WindowsServer2022_Nmap_ANTES_Verificacion_RDP.txt`; `WindowsServer2022_Nmap_DESPUES_Verificacion_RDP.txt` (en sus respectivas carpetas Nmap_Antes/Nmap_Despues).
- Ubuntu Nmap antes/después: `UbuntuServer_Nmap_ANTES.txt`; `UbuntuServer_Nmap_DESPUES.txt`.
- SSH-audit antes/después: `UbuntuServer_SSH_Audit_ANTES.txt`; `UbuntuServer_SSH_Audit_DESPUES.txt`.
- Contraste: `Proyecto Final SSO/Entregable_2_Auditorias/Revision_Entregable_2_20261202_085733/Resultados_Nmap.csv`; `Resultados_SSH_Audit.csv`.
