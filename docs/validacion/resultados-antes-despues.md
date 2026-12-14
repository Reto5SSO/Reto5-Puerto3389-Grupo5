# Resultados antes / después

Todas las cifras proceden de las salidas originales y de las capturas conservadas en [`evidencias/`](../../evidencias/).

## Resumen

| Control | Antes | Después | Fuente |
| --- | --- | --- | --- |
| SRV-LNX01 · puertos TCP abiertos (Nmap) | 3: 22, 80, 5432 | 2: 22, 80 | [Nmap](#nmap) |
| SRV-LNX01 · ssh-audit (FAIL / WARN / INFO) | 6 / 9 / 39 | 0 / 0 / 25 | [ssh-audit](#ssh-audit) |
| SRV-LNX01 · Lynis 3.0.9 | sin medición inicial | Hardening index 63 (266 pruebas) | [Lynis](#lynis) |
| DC01 · puertos TCP abiertos (Nmap) | 26 (firewall apagado) | 17 | [Nmap](#nmap) |
| DC01 · TCP/3389 y WinRM (Nmap) | 3389 abierto | `filtered` | [Nmap](#nmap) |
| DC01 · Spooler | estado inicial no documentado | deshabilitado | [matriz](matriz-de-flujos.md) (FL-07) |
| Docker · PostgreSQL | publicado en 5432 | sin puerto publicado | [04-docker](../implementacion/04-docker.md) |
| SSH · configuración | contraseña permitida, root con llave | solo llaves, root deshabilitado, `AllowGroups` | [03-ssh](../implementacion/03-ssh-endurecido.md) |

## Nmap

Salidas originales (comando y conteo tomados de cada archivo):

| Archivo (en `evidencias/nmap/`) | Comando | Abiertos | Resumen «Not shown» |
| --- | --- | ---: | --- |
| [`antes/UbuntuServer_Nmap_ANTES.txt`](../../evidencias/nmap/antes/UbuntuServer_Nmap_ANTES.txt) | `nmap -sV -sC -p- -oN <salida> 10.10.3.20` | 3 | 65532 closed tcp ports (reset) |
| [`antes/WindowsServer2022_Nmap_ANTES_Escenario_Inseguro.txt`](../../evidencias/nmap/antes/WindowsServer2022_Nmap_ANTES_Escenario_Inseguro.txt) | `nmap -sV -sC -p- -oN <salida> 10.10.3.10` | 26 | 65509 closed tcp ports (reset) |
| [`antes/WindowsServer2022_Nmap_ANTES_Verificacion_RDP.txt`](../../evidencias/nmap/antes/WindowsServer2022_Nmap_ANTES_Verificacion_RDP.txt) | `nmap -sV -p 3389 --script rdp-enum-encryption -oN <salida> 10.10.3.10` | 1 |  |
| [`antes/WindowsServer2022_Nmap_ANTES_reporte_compuesto_26_puertos_mas_RDP.txt`](../../evidencias/nmap/antes/WindowsServer2022_Nmap_ANTES_reporte_compuesto_26_puertos_mas_RDP.txt) | `nmap -sV -sC -p- -oN <salida> 10.10.3.10` | 27 (suma dos ejecuciones) | 65509 closed tcp ports (reset) |
| [`antes/WindowsServer2022_Nmap_REFERENCIA_Firewall_Predeterminado.txt`](../../evidencias/nmap/antes/WindowsServer2022_Nmap_REFERENCIA_Firewall_Predeterminado.txt) | `nmap -sV -sC -p- -oN <salida> 10.10.3.10` | 19 | 65516 filtered tcp ports (no-response) |
| [`despues/UbuntuServer_Nmap_DESPUES.txt`](../../evidencias/nmap/despues/UbuntuServer_Nmap_DESPUES.txt) | `nmap -sV -Pn -p- -oN <salida> 10.10.3.20` | 2 | 65533 closed tcp ports (reset) |
| [`despues/WindowsServer2022_Nmap_DESPUES_HARDENING.txt`](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_HARDENING.txt) | `nmap -sV -sC -p- -oN <salida> 10.10.3.10` | 17 | 65518 filtered tcp ports (no-response) |
| [`despues/WindowsServer2022_Nmap_DESPUES_Intermedio.txt`](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_Intermedio.txt) | `nmap -sV -sC -p- -oN <salida> 10.10.3.10` | 19 | 65516 filtered tcp ports (no-response) |
| [`despues/WindowsServer2022_Nmap_DESPUES_Verificacion_RDP.txt`](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_Verificacion_RDP.txt) | `nmap -sV -p 3389 -oN <salida> 10.10.3.10` | 0 |  |
| [`despues/WindowsServer2022_Nmap_DESPUES_Verificacion_WinRM_RDP.txt`](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_Verificacion_WinRM_RDP.txt) | `nmap -p 5985,47001,3389 -oN <salida> 10.10.3.10` | 0 |  |

### DC01: 26 → 17

| Escenario | Archivo | Abiertos | Observación |
| --- | --- | ---: | --- |
| Antes · inseguro (firewall apagado) | [`ANTES_Escenario_Inseguro`](../../evidencias/nmap/antes/WindowsServer2022_Nmap_ANTES_Escenario_Inseguro.txt) | 26 | 65 509 `closed` (respuestas `reset`) |
| Referencia · firewall predeterminado | [`REFERENCIA_Firewall_Predeterminado`](../../evidencias/nmap/antes/WindowsServer2022_Nmap_REFERENCIA_Firewall_Predeterminado.txt) | 19 | 65 516 `filtered`; referencia independiente |
| Intermedio | [`DESPUES_Intermedio`](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_Intermedio.txt) | 19 | 65 516 `filtered` |
| Después · endurecido | [`DESPUES_HARDENING`](../../evidencias/nmap/despues/WindowsServer2022_Nmap_DESPUES_HARDENING.txt) | **17** | 65 518 `filtered` |

- La comparación del proyecto es **26 → 17** (escenario inseguro frente a endurecido); el 19 es la referencia del firewall predeterminado de Windows.
- El archivo «reporte compuesto 26 puertos más RDP» **suma dos ejecuciones** (el barrido de 26 y la comprobación independiente de RDP); por eso cuenta 27 y no es un único escaneo.
- `filtered` indica que no hubo respuesta a Nmap. No prueba que RDP esté deshabilitado ni identifica qué regla filtra. Nmap solo cubrió TCP.
- RDP: `3389/tcp open` antes y `filtered` después. WinRM/RDP: `5985`, `47001` y `3389` `filtered`.

### Desde la red de usuarios (con control positivo)

Escaneo desde ATK01 en VMnet2 el 10-dic-2026 ([Fig. 15](../../evidencias/capturas/informe/Fig15_Nmap-desde-red-de-usuarios.png)): en SRV-LNX01 solo responde el puerto **80** (abierto; es el control positivo) y `22`, `5432` aparecen `filtered`; en DC01 se ven abiertos `53`, `88`, `389` y `445`, y `22`, `80`, `3389`, `5432` y `5985` `filtered`. Desde la red NAT, el ping responde y los puertos probados aparecen `filtered` ([Fig. 20](../../evidencias/capturas/informe/Fig20_desde-red-NAT-puertos-filtrados.png)).

### SRV-LNX01: orden de los escaneos

El barrido «antes» usa `-sV -sC -p-` y el «después» `-sV -Pn -p-`; ambos registran `closed` el resto de puertos. Las dos mediciones se tomaron sobre las instantáneas de VMware (**Línea base insegura** para el «antes» y **Reto5-Estado-Endurecido** para el «después»), por lo que el orden de ejecución no sigue el orden lógico antes/después.

## ssh-audit

Conteos de etiquetas `[fail]`, `[warn]` e `[info]` recontados en los originales:

| Archivo | FAIL | WARN | INFO |
| --- | ---: | ---: | ---: |
| [`audit-antes`](../../evidencias/ssh/audit-antes/UbuntuServer_SSH_Audit_ANTES.txt) | 6 | 9 | 39 |
| [`audit-intermedio` (10-dic)](../../evidencias/ssh/audit-intermedio/UbuntuServer_SSH_Audit_intermedio_2026-12-10.txt) | 6 | 9 | 39 |
| [`audit-despues`](../../evidencias/ssh/audit-despues/UbuntuServer_SSH_Audit_DESPUES.txt) | 0 | 0 | 25 |

La salida posterior conserva un diagnóstico INFO sobre limitación de conexiones (DHEat). Las etiquetas INFO incluyen recomendaciones y diagnósticos.

## Lynis

Lynis 3.0.9 en SRV-LNX01: **Hardening index 63, 266 pruebas**, 1 plugin habilitado ([Fig. 8](../../evidencias/capturas/informe/Fig08_Lynis-indice-63.png)). La matriz y el informe citan además 2 advertencias y 47 sugerencias. No hay medición inicial, por lo que no puede calcularse una mejora. El reporte completo (`/var/log/lynis-report.dat`) no está en el repositorio.

## fail2ban

Jaula `sshd` activa ([Fig. 7](../../evidencias/capturas/informe/Fig07_UFW-y-fail2ban-estado.png)). Tras intentos repetidos desde JUMP01 quedó bloqueada la IP `10.10.4.129` ([Fig. 19](../../evidencias/capturas/informe/Fig19_fail2ban-IP-bloqueada.png)).

## Windows (DC01)

Perfiles de firewall activos con entrada bloqueada por GPO, RDP restringido a `10.10.4.0/24` y NLA exigida: ver [`05-dc01-gpo-rdp.md`](../implementacion/05-dc01-gpo-rdp.md). Exportaciones del 11-dic-2026: [`evidencias/firewall-windows/exportacion-final-2026-12-11/`](../../evidencias/firewall-windows/exportacion-final-2026-12-11/).

## Comparativas visuales

![Comparativa de hardening de DC01](../../evidencias/comparativas/Comparativa_hardening_DC01.jpeg)

![Comparativa de hardening de SRV-LNX01](../../evidencias/comparativas/Comparativa_hardening_SRV-LNX01.jpeg)

![Comparativa de algoritmos SSH](../../evidencias/comparativas/Comparativa_algoritmos_SSH.jpeg)

Resumen textual del equipo: [`resumen_comparacion.txt`](../../evidencias/comparativas/resumen_comparacion.txt).
