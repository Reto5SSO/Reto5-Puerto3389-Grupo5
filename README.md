# Reto 5 · Puerto 3389 — Firewalls de host y administración remota segura

![Windows Server](https://img.shields.io/badge/Windows%20Server-2022-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![Ubuntu Server](https://img.shields.io/badge/Ubuntu%20Server-24.04-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Kali Linux](https://img.shields.io/badge/Kali-Linux-557C94?style=for-the-badge&logo=kalilinux&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![VMware](https://img.shields.io/badge/VMware-Workstation%20Pro-607078?style=for-the-badge&logo=vmware&logoColor=white)

Proyecto final de **Seguridad de Sistemas Operativos** (ITSE) · Grupo 5 **Quantum Wolves** · Escenario: **ContactoPanamá BPO**, dominio `quantum.local`.

Este repositorio es un **manual técnico**: explica la arquitectura implementada, cómo reproducir su configuración, cómo usar los scripts y dónde revisar las evidencias y los resultados antes/después.

## 📑 Contenido

1. [Objetivo](#-objetivo)
2. [Video demostración](#-video-demostración)
3. [Arquitectura](#-arquitectura)
4. [Requisitos previos](#-requisitos-previos)
5. [Procedimiento de implementación](#-procedimiento-de-implementación)
6. [Pruebas de validación](#-pruebas-de-validación)
7. [Resultados antes/después](#-resultados-antesdespués)
8. [Estado: implementado y pendiente](#-estado-implementado-y-pendiente)
9. [Estructura del repositorio](#-estructura-del-repositorio)

## 🎯 Objetivo

- Segmentar la red en zonas de **Administración**, **Servidores** y **Usuarios**.
- Restringir **RDP (TCP/3389)** hacia el controlador de dominio a la red de administración y filtrar WinRM.
- Endurecer **SSH** en Linux y activar firewalls de host en Windows (GPO) y Linux (UFW).
- Aislar PostgreSQL dentro de una red interna de Docker y publicar solo el proxy Nginx.
- Documentar la evidencia **antes y después** (Nmap, ssh-audit, Lynis).

## 🎬 Video demostración

Video demostrativo del laboratorio funcionando y de la prueba que responde al reto (entregable de 8 a 10 minutos del proyecto).

▶️ **[Ver el video en YouTube](https://www.youtube.com/watch?v=Ka6NjzQlTuw)**

Guion: [`ENTREGABLES/Guion_Video_Demostrativo_Reto5_8-10_minutos.docx`](ENTREGABLES/Guion_Video_Demostrativo_Reto5_8-10_minutos.docx).

## 🗺️ Arquitectura

```mermaid
flowchart LR
  HOST["PC anfitrión<br/>direcciones .1 de cada VMnet<br/>enruta entre las redes"]
  ADM["VMnet4 · Administración<br/>10.10.4.0/24<br/>JUMP01 10.10.4.129"]
  SRV["VMnet3 · Servidores<br/>10.10.3.0/24<br/>DC01 10.10.3.10<br/>SRV-LNX01 10.10.3.20"]
  USR["VMnet2 · Usuarios<br/>ATK01 (Kali)"]
  NAT["VMnet8 · NAT<br/>192.168.52.0/24<br/>SRV-LNX01 192.168.52.132"]
  HOST --- ADM
  HOST --- SRV
  HOST --- USR
  SRV -->|"SRV-LNX01 ens37"| NAT
  USR -.->|"ATK01 temporal en VMnet3 (10.10.3.30) para los escaneos"| SRV
```

| Segmento | Red | Equipos |
| --- | --- | --- |
| Administración | VMnet4 · `10.10.4.0/24` | JUMP01 · `10.10.4.129` |
| Servidores | VMnet3 · `10.10.3.0/24` | DC01 · `10.10.3.10`; SRV-LNX01 · `10.10.3.20` |
| Usuarios / no autorizada | VMnet2 | ATK01 (se conectó temporalmente a VMnet3 con `10.10.3.30` para los escaneos) |
| NAT | VMnet8 · `192.168.52.0/24` | SRV-LNX01 · `192.168.52.132` |

SRV-LNX01 terminó con **dos interfaces** (VMnet3 y VMnet8) y es la salida NAT de DC01. El **tránsito entre redes lo realiza el host anfitrión**. El diseño objetivo —administración vía SRV-LNX01 con una tercera interfaz en VMnet4— quedó como mejora pendiente. Detalle y diagramas: [`docs/arquitectura/arquitectura-de-red.md`](docs/arquitectura/arquitectura-de-red.md).

## 🧰 Requisitos previos

VMware Workstation Pro; medios de Windows Server 2022, Ubuntu Server 24.04, Ubuntu (host de salto) y Kali; Docker Engine y Compose en SRV-LNX01; `nmap`, `ssh-audit` y `lynis` para verificar. Ver [`01-entorno-y-redes.md`](docs/implementacion/01-entorno-y-redes.md).

## 🔧 Procedimiento de implementación

| Paso | Qué se hace | Guía |
| --- | --- | --- |
| 1 | Crear las redes VMnet y asignar las VM | [`01-entorno-y-redes.md`](docs/implementacion/01-entorno-y-redes.md) |
| 2 | SRV-LNX01: salida NAT para DC01, UFW y fail2ban | [`02-srv-lnx01-red-nat-ufw.md`](docs/implementacion/02-srv-lnx01-red-nat-ufw.md) |
| 3 | SSH: solo llaves, sin root, acceso por grupo | [`03-ssh-endurecido.md`](docs/implementacion/03-ssh-endurecido.md) |
| 4 | Docker: Nginx → Flask → PostgreSQL aislado, `DOCKER-USER` | [`04-docker.md`](docs/implementacion/04-docker.md) |
| 5 | Windows Server: GPO de firewall, RDP restringido y NLA | [`05-dc01-gpo-rdp.md`](docs/implementacion/05-dc01-gpo-rdp.md) |

### Endurecimiento SSH (resumen)

Configuración final ([`configs/sshd_config_endurecido.conf`](configs/sshd_config_endurecido.conf)):

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
LoginGraceTime 30
MaxStartups 10:30:60
AllowGroups sshusers
ClientAliveInterval 300
```

Política de acceso: SSH desde las redes de servidores y, en administración, solo desde las IP autorizadas (el host de salto). La administración se hace con salto por JUMP01; el RDP hacia DC01 va por un túnel SSH a través de JUMP01.

### Firewall (resumen)

- **SRV-LNX01 (UFW + `DOCKER-USER`):** entrada y reenvío denegados, salida permitida. SSH y HTTP por `ens33` solo desde orígenes autorizados; DC01 sale por `ens37` (NAT). Reglas: [`configs/ufw_reglas.md`](configs/ufw_reglas.md).
- **DC01 (GPO `FW-RDP-Baseline`):** perfiles activos con entrada bloqueada; RDP permitido solo desde `10.10.4.0/24`; WinRM bloqueado fuera de administración; NLA exigida; inicio de sesión RDP limitado a un grupo de administradores. Guía general: [`05-dc01-gpo-rdp.md`](docs/implementacion/05-dc01-gpo-rdp.md).

### Docker (resumen)

Nginx 1.27.5 publica TCP/80 en `10.10.3.20`; Flask/Gunicorn escucha en TCP/5000 y PostgreSQL en TCP/5432 **solo dentro** de las redes Docker (`reto5_frontend` y `reto5_backend`, esta última interna); la aplicación expone `/health`; los datos viven en el volumen `reto5_pgdata`. El compose, la aplicación Flask, el Dockerfile y la configuración de Nginx son los **originales recuperados del servidor**: [`configs/docker/`](configs/docker/). Las credenciales (`app.env`, `db.env`) no se incluyen.

## ✅ Pruebas de validación

Comandos de Nmap, ssh-audit, Lynis, fail2ban, Docker y Windows: [`docs/validacion/procedimientos-de-validacion.md`](docs/validacion/procedimientos-de-validacion.md). Pruebas de flujos F1 a F9 con su evidencia: [`docs/validacion/matriz-de-flujos.md`](docs/validacion/matriz-de-flujos.md).

Scripts de auditoría de solo lectura (detalle en [`scripts/LEEME_scripts.md`](scripts/LEEME_scripts.md)):

```bash
bash check-exposure.sh             # Linux · SRV-LNX01 (red, UFW, SSH y Docker)
```

```powershell
.\Test-OpenPorts.ps1               # Windows · DC01 (puertos TCP/UDP y reglas de entrada; PowerShell como administrador)
.\auditoria_windows.ps1            # Windows · DC01 (firewall, RDP/NLA, SMB y GPO)
```

La versión del 11-dic-2026 de `check-exposure.sh`, que generó la exportación final de Linux, está en [`scripts/complementarios/`](scripts/complementarios/).

## 📊 Resultados antes/después

| Control | Antes | Después |
| --- | --- | --- |
| SRV-LNX01 · puertos TCP abiertos | 22, 80, 5432 | 22, 80 |
| SRV-LNX01 · ssh-audit (FAIL/WARN/INFO) | 6 / 9 / 39 | 0 / 0 / 25 |
| SRV-LNX01 · Lynis 3.0.9 | sin medición inicial | Hardening index 63 (266 pruebas) |
| DC01 · Nmap TCP completo | 26 abiertos (firewall apagado) | 17 abiertos |
| DC01 · RDP 3389 y WinRM (Nmap) | 3389 abierto | `filtered` |
| Docker · PostgreSQL | publicado en 5432 | sin puerto publicado |

`filtered` no prueba que RDP esté deshabilitado. Cifras, comandos y límites: [`docs/validacion/resultados-antes-despues.md`](docs/validacion/resultados-antes-despues.md).

## 🧭 Estado: implementado y pendiente

Implementado: todo lo descrito arriba. **Mejora pendiente (no implementada):** una tercera interfaz de SRV-LNX01 conectada a VMnet4 con reglas UFW por IP autorizada, planteada por el profesor. Otros puntos abiertos: [`docs/validacion/alcance-y-limitaciones.md`](docs/validacion/alcance-y-limitaciones.md).

## 📂 Estructura del repositorio

```text
.
├── README.md
├── .gitignore
├── ENTREGABLES/            # informes, matriz, presentación, guiones (docx, pptx)
│   └── referencias/
├── configs/                # SSH, UFW y Docker (compose, Flask, Dockerfile, Nginx)
├── scripts/                # recolectores Linux y Windows (+ complementarios/)
├── docs/
│   ├── arquitectura/       # topología y direccionamiento
│   ├── implementacion/     # guías paso a paso
│   └── validacion/         # resultados, matriz, procedimientos, límites, notas
└── evidencias/             # Nmap, ssh-audit, firewall, Docker, capturas, diagramas
```

Documentos oficiales: [`ENTREGABLES/`](ENTREGABLES/) · Evidencias: [`evidencias/`](evidencias/).

## 👥 Equipo
Eduardo Lopez,
Kristel Bennett,
Cristofher Medina.


**Quantum Wolves** · 
Grupo 5 · ITSE · Seguridad de Sistemas Operativos.
