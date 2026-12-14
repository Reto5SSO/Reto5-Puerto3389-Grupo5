# Arquitectura de red

Escenario: **ContactoPanamá BPO** · dominio `quantum.local` · hipervisor VMware Workstation Pro. Este documento describe la topología tal como se implementó y evaluó, y el diseño objetivo al que apunta el equipo. Los pasos para construirla están en [`../implementacion/`](../implementacion/).

## Topología implementada

```mermaid
flowchart LR
  HOST["PC anfitrion (Windows)<br/>direcciones .1 de cada VMnet<br/>enruta entre las redes"]
  subgraph ADM["VMnet4 - Administracion 10.10.4.0/24"]
    JUMP["JUMP01<br/>10.10.4.129"]
  end
  subgraph SRV["VMnet3 - Servidores 10.10.3.0/24"]
    DC["DC01<br/>10.10.3.10"]
    LNX["SRV-LNX01<br/>ens33 10.10.3.20"]
  end
  subgraph USR["VMnet2 - Usuarios / red no autorizada"]
    ATK["ATK01 Kali<br/>10.10.2.128"]
  end
  NAT["VMnet8 - NAT 192.168.52.0/24<br/>gateway 192.168.52.2"]
  HOST --- ADM
  HOST --- SRV
  HOST --- USR
  DC -->|"salida a Internet"| LNX
  LNX -->|"ens37 192.168.52.132"| NAT
  ATK -.->|"temporal: VMnet3 (10.10.3.30) y VMnet8 para los escaneos"| SRV
```

## Direccionamiento

| Segmento | Red | Equipos |
| --- | --- | --- |
| Administración | VMnet4 · `10.10.4.0/24` | JUMP01 · `10.10.4.129` |
| Servidores | VMnet3 · `10.10.3.0/24` | DC01 · `10.10.3.10`; SRV-LNX01 · `10.10.3.20` (`ens33`) |
| Usuarios / red no autorizada | VMnet2 · `10.10.2.0/24` | ATK01 (Kali) · `10.10.2.128` |
| NAT | VMnet8 · `192.168.52.0/24` | SRV-LNX01 · `192.168.52.132` (`ens37`); gateway NAT `192.168.52.2` |

| Equipo | Sistema | Interfaces | Rol |
| --- | --- | --- | --- |
| DC01 | Windows Server 2022 | `10.10.3.10/24`, gateway `10.10.3.20` | Controlador de dominio (AD DS, DNS, Kerberos) |
| SRV-LNX01 | Ubuntu Server 24.04 | `ens33` `10.10.3.20/24` · `ens37` `192.168.52.132/24` | Salida NAT de DC01, firewall (UFW), host Docker |
| JUMP01 | Ubuntu / Linux | `10.10.4.129/24` | Host de salto administrativo |
| ATK01 | Kali Linux | VMnet2 (habitual) | Equipo de auditoría; escaneos Nmap |

### Notas importantes

- **ATK01** pertenece normalmente a **VMnet2** (en la captura de Nmap del 10-dic usa `10.10.2.128` por `eth1` vía `10.10.2.1`). Se conectó **temporalmente** a VMnet3 con la IP `10.10.3.30`, y a VMnet8 para las pruebas desde la red NAT, solo para los escaneos comparativos. No es un miembro permanente de VMnet3. El escaneo desde VMnet2 incluye un control positivo: el puerto 80 de SRV-LNX01 aparece abierto ([Fig. 15](../../evidencias/capturas/informe/Fig15_Nmap-desde-red-de-usuarios.png)).
- **SRV-LNX01** terminó con **dos** interfaces: VMnet3 (`ens33`) y VMnet8 (`ens37`).
- **El tránsito entre las redes lo hace el host anfitrión**, por las direcciones `.1` de cada red virtual, no SRV-LNX01. La tabla de rutas exportada de SRV-LNX01 lo refleja: `10.10.4.0/24 via 10.10.3.1 dev ens33` ([`Rutas.txt`](../../evidencias/firewall-linux/exportacion-final-2026-12-11/Rutas.txt)). SRV-LNX01 es la salida NAT de DC01 (`ens37`).
- **Acceso administrativo:** la conexión de administración desde la PC anfitriona se *porta* por JUMP01: SSH con salto (`ssh -J <usuario>@10.10.4.129 …`, [Fig. 16](../../evidencias/capturas/informe/Fig16_SSH-con-salto-por-JUMP01.png)) y, para RDP, un túnel SSH por JUMP01 (el cliente RDP se conecta a `127.0.0.2:13389`; DC01 registra el origen `10.10.4.129`, [Fig. 21](../../evidencias/capturas/informe/Fig21_RDP-DC01-via-tunel-SSH.png)).

## Diseño objetivo (no implementado)

El diagrama y la matriz del equipo describen, idealmente, la administración entre las redes de administración y de servidores **a través de SRV-LNX01 con un adaptador adicional**. Esa **tercera interfaz de SRV-LNX01 en VMnet4**, con reglas UFW por IP autorizada, fue planteada por el profesor como mejora y **no llegó a implementarse**.

```mermaid
flowchart LR
  JUMP["JUMP01<br/>10.10.4.129"] -.->|"objetivo"| LNX3["SRV-LNX01<br/>tercera interfaz en VMnet4<br/>UFW por IP autorizada"]
  LNX3 -.-> SRV["VMnet3 Servidores"]
```

## Implementado, mejora pendiente y propuestas anteriores

| Elemento | Estado | Detalle |
| --- | --- | --- |
| Segmentación VMnet2 / VMnet3 / VMnet4 / VMnet8 | Implementado | Tabla de direccionamiento |
| RDP a DC01 solo desde `10.10.4.0/24` (GPO `FW-RDP-Baseline`) | Implementado | [`05-dc01-gpo-rdp.md`](../implementacion/05-dc01-gpo-rdp.md) |
| UFW en SRV-LNX01 y salida NAT para DC01 | Implementado | [`02-srv-lnx01-red-nat-ufw.md`](../implementacion/02-srv-lnx01-red-nat-ufw.md) |
| SSH endurecido (solo llaves, grupo `sshusers`) y fail2ban | Implementado | [`03-ssh-endurecido.md`](../implementacion/03-ssh-endurecido.md) |
| Docker: Nginx → Flask/Gunicorn → PostgreSQL | Implementado y probado | [`04-docker.md`](../implementacion/04-docker.md) |
| **Tercera interfaz de SRV-LNX01 en VMnet4** con reglas UFW por IP autorizada | **Mejora pendiente; no implementada** | Objetivo futuro |
| Squid para la salida a Internet | Propuesta anterior | No es el proxy de Docker. El Nginx de Docker es un proxy **inverso** que publica la aplicación web |

## Diagramas del equipo

- [`Diagrama_Arquitectura_Final_Red.jpeg`](../../evidencias/diagramas/Diagrama_Arquitectura_Final_Red.jpeg): «Diagrama de arquitectura final de red». Representa el **diseño objetivo** (administración vía SRV-LNX01).
- [`Diagrama_Arquitectura_Reto5_Gemini.jpeg`](../../evidencias/diagramas/Diagrama_Arquitectura_Reto5_Gemini.jpeg): versión anterior incluida en el paquete de entrega.
- [`Fig01_zonas-de-red-VMware.png`](../../evidencias/capturas/informe/Fig01_zonas-de-red-VMware.png): zonas y subredes tal como aparecen en el informe. **La figura dibuja a ATK01 en VMnet4; su ubicación habitual es VMnet2** (conectado temporalmente a VMnet3 para las auditorías). No es una representación exacta de la topología final.

La matriz de flujos fue corregida para reflejar esta topología; ver [`../validacion/matriz-de-flujos.md`](../validacion/matriz-de-flujos.md).
