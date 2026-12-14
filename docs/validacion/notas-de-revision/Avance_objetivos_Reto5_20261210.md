# Avance de objetivos específicos — Reto 5

## Alcance de esta revisión

Revisión de archivos ya presentes en `Proyecto Final SSO` y de capturas preexistentes. No se inició sesión en ninguna VM, no se ejecutaron auditorías de red y no se cambió la arquitectura ni la configuración del laboratorio. Los scripts adjuntos se entregan para uso posterior; no se han ejecutado.

## Objetivo: auditoría y comparación antes/después

**Avance alto en datos, parcial en presentación.** Hay escaneos Nmap antes/después para DC01 y Ubuntu, auditorías SSH antes/después, comparativas visuales y archivos de revisión. La auditoría SSH posterior almacenada reporta 0 FAIL y 0 WARN. Conviene unificar nombres, asociar cada resultado con fecha, equipo, herramienta y parámetros, y redactar interpretación en el informe de Entregable 2.

## Objetivo: segmentación de red

**Pendiente de demostración.** El inventario y algunas capturas muestran interfaces/redes y existe una captura de un intento desde Kali que no logró enrutar al destino. Ese fallo no demuestra por sí solo que una regla de segmentación esté bloqueando el tráfico. No encontré una matriz aprobada de flujos ni pruebas emparejadas de flujo permitido y denegado, ni diagrama final VMnet suficientemente completo.

Se dejó una matriz CSV vacía para rellenar con la política real y un script de prueba que por defecto no envía tráfico. Solo ejecuta un intento TCP por fila si se especifica `-EjecutarPruebas`; no escanea rangos.

## Objetivo: firewall de Windows y Linux

**Evidencia parcial.** Hay exportaciones GPO, reglas y perfiles de Windows, Nmap y una nueva captura de la auditoría de solo lectura de DC01. La captura identifica puertos de administración en escucha y marca reglas RDP de grupo no encontradas; requiere explicación y contraste con la configuración pretendida. En Ubuntu hay configuración/evidencia previa de UFW, pero la revisión del material no establece un paquete final de exportación posterior de UFW/nftables.

## Objetivo: SSH endurecido

**Avance fuerte en evidencia textual.** Existe configuración endurecida (`PermitRootLogin no`, autenticación por clave habilitada y autenticación por contraseña deshabilitada), además de auditorías antes/después. Falta completar el informe y agregar evidencia final reproducible de la configuración efectiva en la VM, si se requiere formato de captura de pantalla.

## Objetivo: Docker y aislamiento

**Parcial.** Hay composición anterior, estado de contenedores, redes Docker (`reto5_backend`, `reto5_frontend`, entre otras) e inspecciones guardadas. El estado actual registrado muestra PostgreSQL sin puerto host publicado y el proxy expuesto en 80. Esto no basta para confirmar que los contenedores no privilegiados ni que el tráfico entre redes esté aislado. Faltan validar usuario efectivo de cada proceso y pruebas positivas/negativas entre redes.

## Archivos añadidos para continuar

- `Entregable_1_Segmentacion/01_Archivos/matriz_flujos.csv`: plantilla vacía; el responsable debe completar únicamente flujos aprobados.
- `Entregable_4_Scripts/01_Archivos/Test-Segmentacion.ps1`: pruebas TCP a destinos explícitos de la matriz; modo predeterminado sin tráfico.
- `Entregable_4_Scripts/01_Archivos/check-exposure.sh`: recolector local de estado de Linux, firewall, SSH y Docker; no cambia configuración.

## Limitaciones que deben declararse en el informe

1. No se tuvo acceso operativo a las VMs durante esta revisión.
2. Los hallazgos reflejan archivos y capturas existentes, no el estado actual garantizado.
3. Una conexión fallida puede deberse a ruta, host apagado, firewall o servicio; se debe corroborar desde ambos extremos y con registros.
4. Una lista de redes Docker y puertos publicados no demuestra por sí sola aislamiento efectivo ni ejecución sin privilegios.
5. Los scripts nuevos están sin ejecutar; los resultados deben generarse en el laboratorio y guardarse con fecha, origen y configuración de la matriz.
