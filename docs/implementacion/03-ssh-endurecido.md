# 03 · SSH endurecido en SRV-LNX01

## Antes y después

| Parámetro | Antes ([`antes_sshd.txt`](../../evidencias/ssh/configuracion/antes_sshd.txt)) | Después ([`sshd_config_endurecido.conf`](../../configs/sshd_config_endurecido.conf)) |
| --- | --- | --- |
| `PermitRootLogin` | `without-password` | `no` |
| `PasswordAuthentication` | `yes` | `no` |
| `KbdInteractiveAuthentication` | — | `no` |
| `PubkeyAuthentication` | `yes` | `yes` |
| `MaxAuthTries` | 6 | 3 |
| `LoginGraceTime` | 120 | 30 |
| `MaxStartups` | `10:30:100` | `10:30:60` |
| `AllowGroups` | — | `sshusers` |
| `ClientAliveInterval` | 0 | 300 |

La configuración efectiva exportada el 11-dic-2026 ([`SSH_Efectivo.txt`](../../evidencias/firewall-linux/exportacion-final-2026-12-11/SSH_Efectivo.txt)) registra `PermitRootLogin no`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, `KbdInteractiveAuthentication no`, `AllowGroups sshusers`, `ClientAliveInterval 300` y `MaxAuthTries 3`.

## Procedimiento

1. Cree el grupo de acceso y agregue al usuario administrativo:

```bash
sudo groupadd sshusers
sudo usermod -aG sshusers tecnico
```

2. Genere un par de llaves ed25519 en cada cliente autorizado y copie la pública a `authorized_keys` del usuario:

```bash
ssh-keygen -t ed25519
ssh-copy-id usuario@10.10.3.20
```

3. Aplique la configuración endurecida (ver [`configs/sshd_config_endurecido.conf`](../../configs/sshd_config_endurecido.conf)). **Mantenga una sesión abierta** y valide antes de reiniciar:

```bash
sudo sshd -t && sudo systemctl restart ssh
sudo sshd -T | grep -E "permitrootlogin|passwordauthentication|kbdinteractiveauthentication|maxauthtries|logingracetime|allowgroups"
```

4. Compruebe el acceso por llave desde un cliente autorizado y audite con `ssh-audit` ([resultados](../validacion/resultados-antes-despues.md#ssh-audit)).

> No suba llaves privadas al repositorio.

## Política de acceso

- **Política objetivo (indicada por el equipo):** SSH permitido desde las redes de servidores y, dentro de administración, **solo desde las IP autorizadas**: el host de salto (JUMP01, `10.10.4.129`).
- **Implementado según el UFW exportado el 11-dic-2026:** `22/tcp` desde `10.10.4.0/24`. Para alinearlo con la política objetivo, restrinja el origen a `10.10.4.129` (y agregue la red de servidores `10.10.3.0/24` si se necesita SSH entre servidores).

## Evidencias de acceso

- Generación de la llave en JUMP01 y acceso a SRV-LNX01: [Fig. 10](../../evidencias/capturas/informe/Fig10_SSH-con-llave-JUMP01-a-SRV-LNX01.png).
- Acceso desde la PC administradora con salto por JUMP01: [Fig. 16](../../evidencias/capturas/informe/Fig16_SSH-con-salto-por-JUMP01.png).
- Contraseña y `root` rechazados (`Permission denied (publickey)`): [Fig. 17](../../evidencias/capturas/informe/Fig17_SSH-contrasena-y-root-rechazados.png).

## Nota sobre algoritmos

La exportación efectiva conserva la lista de cifrados, intercambios de clave y MAC por defecto del servidor. Esta documentación **no** afirma que se hayan restringido algoritmos.
