# Estado revisado del Reto 5 — 11 de diciembre de 2026

Esta nota actualiza revisiones anteriores tras encontrar exportaciones nuevas de Linux y Windows del 11 de diciembre. Describe archivos fechados; no garantiza el estado actual de las VMs.

## Evidencia nueva
- Linux: ufw.txt indica UFW activo, entrada predeterminada denegada y reenvío predeterminado denegado. Permite SSH desde 10.10.4.0/24 y HTTP desde 10.10.4.0/24 y 10.10.2.0/24 por ens33; también registra reenvío hacia NAT.
- Linux: SSH_Efectivo.txt registra PermitRootLogin no, PasswordAuthentication no, PubkeyAuthentication yes, KbdInteractiveAuthentication no, AllowGroups sshusers, ClientAliveInterval 300 y MaxAuthTries 3. Puertos_Escucha.txt registra TCP/22 y TCP/80.
- Windows DC01: la transcripción del 11 de diciembre registra habilitados los tres perfiles del firewall, aunque las acciones predeterminadas aparecen NotConfigured. TCP/3389 escucha localmente; no afirmar que RDP esté deshabilitado.
- Nmap: la pareja comparable del 1 de diciembre muestra 19 puertos abiertos antes y 19 en la captura intermedia con iguales parámetros. El archivo que combina 26 puertos con una comprobación RDP no es una única ejecución de 27 puertos. El resultado final de 17 es de otro momento.

## Pendientes para la demostración
1. La matriz descargada describe 24 flujos y afirma que todos están implementados. Cotejar y aprobar contra VMware.
2. Ejecutar pruebas permitidas y denegadas por flujo, con control positivo, origen, destino, fecha, interfaz y servicio.
3. En Windows, aclarar las acciones NotConfigured, revisar reglas efectivas y probar RDP desde origen autorizado y no autorizado.
4. Relacionar UFW y SSH efectivo con pruebas remotas emparejadas e integrarlas al informe.
5. No se encontró en la exportación nueva evidencia de fail2ban activo; verificarlo. Docker: faltan pruebas de aislamiento entre redes y usuario efectivo de cada proceso.
6. Completar informe técnico, resumen ejecutivo, validación cruzada de otro grupo y defensa oral.

Las exportaciones describen estados fechados, no el estado actual garantizado. La matriz y el diagrama se incluyen como archivos del equipo pendientes de reconciliar con evidencia operativa.
