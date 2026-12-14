#!/usr/bin/env bash
# Recolector de exposición de solo lectura para Ubuntu/Debian con Docker opcional.
# Uso: bash check-exposure.sh [directorio-base-de-salida]
set -u
umask 077
BASE="${1:-./evidencia_exposure}"
STAMP="$(date +%Y%m%d_%H%M%S)"
HOST="$(hostname 2>/dev/null || printf 'host-desconocido')"
OUTDIR="${BASE%/}/${HOST}-${STAMP}"
if ! mkdir -p -- "$OUTDIR"; then echo "No se pudo crear la carpeta de salida" >&2; exit 1; fi
capture() {
  local file="$1"; shift
  {
    printf 'Fecha: '; date -Is 2>/dev/null || date
    printf 'Comando: '; printf '%q ' "$@"; printf '\n\n'
    if command -v "$1" >/dev/null 2>&1; then "$@"; else printf 'No disponible: %s\n' "$1"; fi
  } >"$OUTDIR/$file" 2>&1 || true
}
capture 01_sistema.txt uname -a
capture 02_interfaces.txt ip -brief address
capture 03_rutas.txt ip route show
capture 04_puertos_escucha.txt ss -lntup
capture 05_ufw.txt sudo -n ufw status verbose
capture 06_nftables.txt sudo -n nft list ruleset
{
  printf 'Fecha: '; date -Is 2>/dev/null || date
  printf '\nParámetros sshd efectivos seleccionados (puede requerir privilegios para algunos sistemas):\n'
  if command -v sshd >/dev/null 2>&1; then
    sshd -T 2>&1 | awk '$1 ~ /^(permitrootlogin|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|maxauthtries|logingracetime|allowgroups|allowusers)$/ {print}'
  else echo 'sshd no disponible'; fi
} >"$OUTDIR/07_sshd_efectivo.txt" 2>&1 || true
capture 08_docker_redes.txt docker network ls --no-trunc
capture 09_docker_contenedores.txt docker ps --no-trunc --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
{
  printf 'Inspección de contenedores en ejecución; Config.User vacío suele significar usuario predeterminado de la imagen (a menudo root), verificarlo en el entorno.\n'
  if command -v docker >/dev/null 2>&1; then
    ids="$(docker ps -q 2>/dev/null || true)"
    if [[ -z "$ids" ]]; then echo 'No hay contenedores en ejecución o el usuario no puede consultar Docker.'
    else while IFS= read -r id; do [[ -z "$id" ]] && continue; docker inspect --format '{{.Name}} user={{.Config.User}} networkmode={{.HostConfig.NetworkMode}} ports={{json .HostConfig.PortBindings}} networks={{json .NetworkSettings.Networks}}' "$id" 2>&1 || true; done <<< "$ids"; fi
  else echo 'Docker no disponible'; fi
} >"$OUTDIR/10_docker_inspect.txt" 2>&1
cat >"$OUTDIR/LEEME.txt" <<'EOF'
Recolección local de solo lectura. El script no cambia servicios, reglas de firewall,
redes ni contenedores. Los comandos sudo usan modo no interactivo y no solicitan
contraseña; si faltan permisos, el archivo correspondiente mostrará el error.
La existencia de redes Docker no demuestra aislamiento efectivo: se requieren pruebas
controladas entre contenedores/redes y revisión de publicación de puertos.
EOF
printf 'Evidencia guardada en: %s\n' "$OUTDIR"
