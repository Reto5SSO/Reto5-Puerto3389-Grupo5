# 05 · Windows Server: firewall por GPO y RDP restringido

Guía general: cómo se configura y cómo debería quedar. Sirve para **cualquier dominio**; `<DOMINIO>` es el nombre de su dominio (en el laboratorio, `quantum.local`). Los respaldos y reportes de la GPO del laboratorio **no se publican** porque contienen identificadores del dominio (SID, GUID, nombre del controlador); la sección [«Cómo obtener los archivos»](#cómo-obtener-los-archivos-de-la-gpo) explica cómo generarlos.

## Qué se logra

- Firewall de Windows activo en los tres perfiles, con entrada **bloqueada** por defecto.
- **RDP (TCP/3389)** permitido solo desde la red de administración (`10.10.4.0/24`), con **NLA**.
- **WinRM (TCP/5985 y 47001)** bloqueado fuera de administración.
- Inicio de sesión por RDP limitado a un grupo de administradores.
- Servicio *Cola de impresión* deshabilitado.

DC01 es el controlador de dominio (AD DS, DNS, Kerberos) del laboratorio.

## Cómo se crea

1. En **Administración de directivas de grupo**, cree una GPO (en el laboratorio, `FW-RDP-Baseline`) y vincúlela al dominio o a la unidad organizativa de los controladores de dominio.
2. **Firewall de Windows con seguridad avanzada** (en la GPO): para los perfiles de dominio, privado y público, estado **Activado**, conexiones entrantes **Bloquear**, salientes **Permitir**, y registro de paquetes descartados (archivo `%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log`, 16 384 KB). Capturas: [dominio](../../evidencias/capturas/informe/Fig11_GPO-perfil-de-dominio.png), [privado](../../evidencias/capturas/informe/Fig12_GPO-perfil-privado.png), [público](../../evidencias/capturas/windows-gpo/Captura_sesion_2026-12-10_220052.png).
3. Cree las dos reglas de entrada de la tabla siguiente.
4. **Plantillas administrativas → Servicios de Escritorio remoto**: permitir las conexiones remotas y **requerir autenticación a nivel de red (NLA)**.
5. **Asignación de derechos de usuario**: *Permitir inicio de sesión a través de Servicios de Escritorio remoto* solo para el grupo de administradores de RDP y Administradores.

### Equivalente en PowerShell

El laboratorio configuró los perfiles con la consola (capturas); estos comandos son su equivalente.

```powershell
Import-Module GroupPolicy
New-GPO -Name "FW-RDP-Baseline"
$store = "<DOMINIO>\FW-RDP-Baseline"

# Perfiles: activos, entrada bloqueada, salida permitida, registro de descartes
Set-NetFirewallProfile -PolicyStore $store -Profile Domain,Private,Public `
  -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow `
  -LogBlocked True -LogMaxSizeKilobytes 16384 `
  -LogFileName '%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log'

# RDP solo desde la red de administración
New-NetFirewallRule -PolicyStore $store -DisplayName "RDP solo desde Admin (10.10.4.0/24)" `
  -Direction Inbound -Protocol TCP -LocalPort 3389 -RemoteAddress 10.10.4.0/24 -Action Allow

# WinRM bloqueado fuera de la red de administración
New-NetFirewallRule -PolicyStore $store -DisplayName "Bloquear WinRM salvo Admin" `
  -Direction Inbound -Protocol TCP -LocalPort 5985,47001 `
  -RemoteAddress 0.0.0.0-10.10.3.255,10.10.5.0-255.255.255.255 -Action Block

# RDP habilitado y NLA obligatoria
$ts = "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services"
Set-GPRegistryValue -Name "FW-RDP-Baseline" -Key $ts -ValueName fDenyTSConnections -Type DWord -Value 0
Set-GPRegistryValue -Name "FW-RDP-Baseline" -Key $ts -ValueName UserAuthentication -Type DWord -Value 1

New-GPLink -Name "FW-RDP-Baseline" -Target "<DN-de-la-OU-o-del-dominio>"
```

## Cómo debería verse

**Perfiles** (dominio, privado y público):

| Opción | Valor |
| --- | --- |
| Estado del firewall | Activado |
| Conexiones entrantes | Bloquear |
| Conexiones salientes | Permitir |
| Registrar paquetes descartados | Sí |
| Archivo y tamaño del registro | `pfirewall.log` · 16 384 KB |

**Reglas de entrada:**

| Regla | Acción | Protocolo / puerto | Ámbito remoto |
| --- | --- | --- | --- |
| `RDP solo desde Admin (10.10.4.0/24)` | Permitir | TCP 3389 | `10.10.4.0/24` |
| `Bloquear WinRM salvo Admin` | Bloquear | TCP 5985, 47001 | todo excepto `10.10.4.0/24` (`0.0.0.0-10.10.3.255` y `10.10.5.0-255.255.255.255`) |

**Derecho de inicio de sesión por RDP** (fragmento de `GptTmpl.inf`, con marcadores en lugar de identificadores reales):

```ini
[Privilege Rights]
SeRemoteInteractiveLogonRight = *<SID-del-grupo-RDP-Admins>,*S-1-5-32-544
```

`S-1-5-32-544` es el grupo integrado *Administradores*. El grupo de RDP se llama `<DOMINIO>\RDP-Admins` en el laboratorio.

**Plantillas administrativas:** *Permitir que los usuarios se conecten de forma remota mediante Servicios de Escritorio remoto* = Habilitado; *Requerir autenticación de usuario … mediante autenticación a nivel de red* = Habilitado.

## Cómo obtener los archivos de la GPO

Estos comandos generan los reportes y respaldos que **no** se incluyen aquí. Revise y redacte SID, GUID del dominio y nombre del controlador antes de compartirlos.

```powershell
Get-GPOReport -Name "FW-RDP-Baseline" -ReportType Html -Path .\FW-RDP-Baseline.html   # informe legible
Backup-GPO    -Name "FW-RDP-Baseline" -Path .\respaldo-gpo                              # Backup.xml, registry.pol, GptTmpl.inf
Get-NetFirewallRule -PolicyStore "<DOMINIO>\FW-RDP-Baseline" | Format-List *             # reglas de la GPO
gpresult /scope computer /r                                                              # GPO aplicadas en el equipo
Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction,DefaultOutboundAction
```

Qué contiene cada uno y qué redactar:

| Archivo | Contiene | Redactar |
| --- | --- | --- |
| `gpreport` / informe HTML | Reglas, perfiles y plantillas de la GPO | Nombres de dominio y grupos |
| `Backup.xml`, `bkupInfo.xml`, `manifest.xml` | Copia de la GPO | SID, GUID del dominio, nombre del DC |
| `GptTmpl.inf` | Derechos de usuario | SID de los grupos |
| Exportación del firewall (`netsh advfirewall export`) | Todas las reglas del equipo | SID de usuarios y grupos |

## Evidencias incluidas

- Capturas de los perfiles de la GPO: [`windows-gpo/`](../../evidencias/capturas/windows-gpo/) y [`informe/`](../../evidencias/capturas/informe/).
- `gpresult` en DC01 con las GPO aplicadas: [captura](../../evidencias/capturas/windows-dc01/Captura_sesion_2026-12-10_220810.png).
- Regla RDP y reglas de la GPO exportadas: [`regla-rdp.txt`](../../evidencias/firewall-windows/gpo/regla-rdp.txt), [`reglas-gpo.txt`](../../evidencias/firewall-windows/gpo/reglas-gpo.txt).
- Exportación final del 11-dic-2026: [`exportacion-final-2026-12-11/`](../../evidencias/firewall-windows/exportacion-final-2026-12-11/).
- Auditoría de DC01: [Fig. 3](../../evidencias/capturas/windows-dc01/DC01_auditoria_firewall_1.png) y [Fig. 4](../../evidencias/capturas/windows-dc01/DC01_auditoria_firewall_2_recortada.png).
- Sesión RDP a DC01 desde JUMP01: [Fig. 21](../../evidencias/capturas/informe/Fig21_RDP-DC01-via-tunel-SSH.png).

## Puntos a tener en cuenta

- TCP/3389 sigue escuchando localmente en DC01. La protección es el firewall: `filtered` en Nmap no significa que el servicio esté deshabilitado.
- Las consultas locales muestran las acciones predeterminadas como `NotConfigured`; es el valor de la consulta local. La GPO fija la entrada en **Bloquear** (capturas de los perfiles).
- La auditoría de DC01 buscaba el grupo de reglas de Remote Desktop por su nombre en inglés y reportó «no encontradas» en un servidor en español; la regla `RDP solo desde Admin (10.10.4.0/24)` sí existe y está habilitada ([`regla-rdp.txt`](../../evidencias/firewall-windows/gpo/regla-rdp.txt)).
- El servicio *Cola de impresión* se deshabilitó ([Fig. 4](../../evidencias/capturas/windows-dc01/DC01_auditoria_firewall_2_recortada.png)).
