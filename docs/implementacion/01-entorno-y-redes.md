# 01 · Entorno y redes virtuales

## Requisitos previos

- VMware Workstation Pro y recursos suficientes para cuatro máquinas virtuales.
- Medios de instalación: Windows Server 2022, Ubuntu Server 24.04, Ubuntu (Linux) para el host de salto y Kali Linux.
- En SRV-LNX01: Docker Engine y Docker Compose (v2).
- Herramientas de verificación: `nmap`, `ssh-audit` y `lynis` (ver [procedimientos de validación](../validacion/procedimientos-de-validacion.md)).

## Redes virtuales

Configuración final (ver [arquitectura](../arquitectura/arquitectura-de-red.md)):

| Red | Uso | Subred |
| --- | --- | --- |
| VMnet2 | Usuarios / red no autorizada | `10.10.2.0/24` |
| VMnet3 | Servidores | `10.10.3.0/24` |
| VMnet4 | Administración | `10.10.4.0/24` |
| VMnet8 | NAT de VMware (Internet) | `192.168.52.0/24`, gateway `192.168.52.2` |

## Asignación de máquinas

| VM | Redes | Dirección |
| --- | --- | --- |
| DC01 | VMnet3 | `10.10.3.10/24`, gateway `10.10.3.20` |
| SRV-LNX01 | VMnet3 (`ens33`), VMnet8 (`ens37`) | `10.10.3.20/24`, `192.168.52.132/24` |
| JUMP01 | VMnet4 | `10.10.4.129/24` |
| ATK01 | VMnet2 (habitual); temporalmente VMnet3 y VMnet8 para los escaneos | `10.10.2.128` en VMnet2; `10.10.3.30/24` mientras estuvo en VMnet3 |

## Enrutamiento entre administración y servidores

El tránsito entre las redes de usuarios, servidores y administración lo realiza el **host anfitrión**, por las direcciones `.1` de cada red virtual. En SRV-LNX01 existe la ruta estática `10.10.4.0/24 via 10.10.3.1 dev ens33`. SRV-LNX01 es la salida NAT de DC01. El diseño objetivo (administración vía SRV-LNX01 con una tercera interfaz en VMnet4) no se implementó; ver [arquitectura](../arquitectura/arquitectura-de-red.md#diseño-objetivo-no-implementado).

## Instantáneas

SRV-LNX01 tiene dos instantáneas: **Línea base insegura** y **Reto5-Estado-Endurecido** ([captura](../../evidencias/capturas/laboratorio/SRV-LNX01_snapshots_recortado.png)). Las mediciones «antes» se tomaron sobre la línea base y las «después» sobre el estado endurecido, de modo que el orden en que se ejecutaron no sigue el orden lógico antes/después. Una instantánea no sustituye las verificaciones técnicas.
