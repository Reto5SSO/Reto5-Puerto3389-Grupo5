# Revisión actualizada — Reto 5

**Revisión de paquete:** 10 de diciembre de 2026  
**Paquete:** `Proyecto Final SSO v2.zip` (contenido extraído para esta revisión)  
**Alcance:** análisis de archivos existentes. No se inició sesión en las máquinas virtuales, no se ejecutaron auditorías ni pruebas de tráfico y no se modificó la configuración del laboratorio.

## Hallazgos confirmados

### DC01: discrepancia 19, 26 y 27

Hay más de una salida “antes”; no representan el mismo estado del laboratorio:

- **Línea base comparable: 19 abiertos.** `evidencias/Kali/antes_dc01.txt` registra Nmap 7.99 el 1 de diciembre de 2026 a las 01:29:48, con `-sV -sC -p-`, objetivo `10.10.3.10`. Informa 65,516 puertos TCP filtrados y lista 19 abiertos.
- **Después intermedio: 19 abiertos.** `evidencias/Kali/despues_dc01.txt`, 1 de diciembre a las 01:44:01, misma versión, opciones y objetivo; también 65,516 filtrados y 19 abiertos. Esta pareja respalda que el conteo total observado se mantuvo en 19; la composición de puertos no es idéntica. La evidencia no permite atribuir por sí sola causalidad al hardening.
- **Escenario inseguro alternativo: 26 abiertos.** `evidencias/Kali/antes_dc01_inseguro.txt`, 1 de diciembre a las 01:34:40, con `-sV -sC -p-` contra el mismo objetivo, informa 65,509 cerrados y lista 26 abiertos. No es la salida de las 01:29:48 y no debe reemplazar silenciosamente esa línea base.
- El archivo `WindowsServer2022_Nmap_ANTES_Escaneo_Ampliado_27_Puertos.txt` concatena el reporte amplio de las 01:34:40 **y** una verificación RDP independiente de las 01:38:56 (`-sV -p 3389 --script rdp-enum-encryption`). Contar las filas `open` de todo el archivo da 27 porque suma 26 puertos de la primera ejecución y el puerto 3389 de la segunda. El nombre “27 Puertos” no describe el resultado de una única ejecución amplia.
- `Resultados_Nmap.csv` asigna 19 a la línea base y, en su fila alternativa, 27 al archivo combinado. Por tanto, el valor 19 de la línea base sí coincide con la salida original seleccionada; lo que debe corregirse es la descripción/conteo de la evidencia alternativa y dejar explícita la separación de ejecuciones.
- El escaneo amplio posterior `evidencias/Kali/despues_dc01_final.txt` (2 de diciembre 06:08:18, mismas opciones y objetivo) muestra 17 abiertos y 65,518 filtrados. Es una fecha/estado posterior diferente. No sustituye la pareja comparable del 1 de diciembre ni demuestra, sin contexto de laboratorio adicional, una reducción de “19 a 17” atribuible a un único cambio.

### Lynis y alcance del Reto 5

No hay archivo con nombre Lynis ni reporte `.log`, `.dat` o `.txt` de Lynis en el ZIP. Según la revisión previa del documento de requisitos del reto (páginas 15–17, citada en el chat referenciado), los entregables específicos mencionados son matriz/diagrama de segmentación, salidas Nmap y SSH-audit antes/después, exportaciones de firewall/configuración SSH y scripts indicados; Lynis no aparece como entregable explícito en esa lista. **Conclusión acotada:** con la evidencia documental disponible en esta revisión, Lynis no está confirmado como requisito específico del Reto 5. Si el docente o una rúbrica adicional lo exige, la auditoría y su reporte siguen pendientes. El PDF de requisitos no forma parte del ZIP revisado.

### Segmentación

`Entregable_1_Segmentacion/01_Archivos/matriz_flujos.csv` tiene solo encabezados y ninguna fila de flujo. El plan de pruebas indica que la matriz debe completarse con flujos aprobados antes de ejecutar. No se encontró aprobación de una matriz ni resultados emparejados para tráfico permitido y denegado con control positivo. La captura de un intento que no logró enrutar no basta para demostrar un bloqueo de política. El script `Test-Segmentacion.ps1` está preparado, pero la evidencia revisada dice que no se ejecutó.

**Estado:** pendiente de matriz aprobada y de pruebas verificables, una por flujo, con origen/destino, fecha/hora, red/interfaz, servicio escuchando, control positivo para denegaciones y evidencia asociada.

### RDP en DC01

La comprobación enfocada del 1 de diciembre a la 01:38:56 informa `3389/tcp open`; la verificación a la 01:47:21 informa `3389/tcp filtered`. Otra ejecución a la 01:50:20 informa `3389`, `5985` y `47001` como `filtered`. `filtered` indica que Nmap no recibió respuesta que permitiera distinguir abierto de cerrado, normalmente por filtrado o pérdida de respuesta. **No demuestra que el servicio RDP esté deshabilitado ni identifica por sí sola el dispositivo/regla que filtra.** La conclusión admisible es que RDP no fue alcanzable/resuelto por ese escaneo desde ese origen y momento.

## Tabla de datos

La tabla trazable en CSV se entrega como `Reto5_tabla_verificada.csv`. Incluye archivo fuente, hora/comando que aparece en la salida, conteo recontado desde el reporte, alcance y límites de interpretación.

## Registro y límites de evidencia

Las fechas y horas consignadas arriba son las de inicio que aparecen dentro de los reportes Nmap; la herramienta es Nmap 7.99, el objetivo es `10.10.3.10` y los comandos se transcriben de los encabezados. Las salidas están bajo `evidencias/Kali`, pero los reportes no registran una IP del escáner ni una interfaz/red; esos campos quedan como **no consignados**. La fecha del sistema de archivos del ZIP no se trata como fecha de ejecución.

Los resultados describen archivos históricos, no el estado actual garantizado de DC01. No se inventaron aprobaciones, pruebas de segmentación ni hallazgos Lynis. El CSV de evidencia mantiene las limitaciones por registro.

## Acciones necesarias para cerrar los vacíos

1. Conservar como comparación principal la pareja del 1 de diciembre 01:29:48 y 01:44:01 (19/19), anotando que son conteos totales y que cambian puertos individuales.
2. Renombrar/rotular el archivo combinado para indicar que contiene dos reportes; si se reutiliza, separar los reportes generales y RDP en archivos individuales sin alterar los originales fuente.
3. Obtener y aprobar la política de flujos real; completar la matriz y el diagrama final de VMnet.
4. Ejecutar las pruebas permitidas/denegadas desde las VM correspondientes y guardar resultados con contexto y controles positivos.
5. Si Lynis es exigido por la rúbrica aplicable, ejecutarlo en el host previsto y guardar el reporte original con fecha, equipo y parámetros.
6. Anexar las evidencias y sus metadatos al informe final; confirmar la configuración efectiva en las VMs cuando estén disponibles.
