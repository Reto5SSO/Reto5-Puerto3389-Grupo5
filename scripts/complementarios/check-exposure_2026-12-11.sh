
#!/bin/bash

# ============================================================
# check-exposure.sh
# Auditoria de exposicion - SRV-LNX01
# Solo lectura: no modifica configuraciones.
# ============================================================

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT_DIR="$HOME/Auditoria_Linux_$TIMESTAMP"

mkdir -p "$OUTPUT_DIR"

REPORT="$OUTPUT_DIR/Reporte_Auditoria_Linux.txt"

exec > >(tee "$REPORT") 2>&1

echo "=================================================="
echo " AUDITORIA DE EXPOSICION - SRV-LNX01"
echo " Fecha: $(date)"
echo "=================================================="

echo
echo "[1] Informacion del sistema"
hostnamectl

echo
echo "[2] Direcciones IP e interfaces"
ip -br addr

echo
echo "[3] Tabla de rutas"
ip route

echo
echo "[4] Puertos TCP y UDP en escucha"
ss -tulpen

echo
echo "[5] Estado de UFW"
if command -v ufw >/dev/null 2>&1; then
    ufw status verbose
    echo
    echo "Reglas raw de UFW:"
    ufw show raw
else
    echo "UFW no esta instalado."
fi

echo
echo "[6] Reglas activas de nftables"
if command -v nft >/dev/null 2>&1; then
    nft list ruleset
else
    echo "nftables no esta disponible."
fi

echo
echo "[7] Reglas de iptables"
if command -v iptables-save >/dev/null 2>&1; then
    iptables-save
else
    echo "iptables-save no esta disponible."
fi

echo
echo "[8] Configuracion de enrutamiento"
sysctl net.ipv4.ip_forward

echo
echo "[9] Configuracion efectiva de SSH"
if command -v sshd >/dev/null 2>&1; then
    sshd -T
else
    echo "sshd no esta instalado."
fi

echo
echo "[10] Validacion de sintaxis SSH"
if command -v sshd >/dev/null 2>&1; then
    if sshd -t; then
        echo "OK: configuracion SSH valida."
    else
        echo "ERROR: revisar configuracion SSH."
    fi
fi

echo
echo "=================================================="
echo " AUDITORIA FINALIZADA"
echo " Resultados: $OUTPUT_DIR"
echo "=================================================="

# Archivos individuales

ss -tulpen > "$OUTPUT_DIR/Puertos_Escucha.txt"
ip -br addr > "$OUTPUT_DIR/Interfaces_IP.txt"
ip route > "$OUTPUT_DIR/Rutas.txt"

if command -v nft >/dev/null 2>&1; then
    nft list ruleset > "$OUTPUT_DIR/nftables.txt"
fi

if command -v iptables-save >/dev/null 2>&1; then
    iptables-save > "$OUTPUT_DIR/iptables.txt"
fi

if command -v ufw >/dev/null 2>&1; then
    ufw status verbose > "$OUTPUT_DIR/ufw.txt"
fi

if command -v sshd >/dev/null 2>&1; then
    sshd -T > "$OUTPUT_DIR/SSH_Efectivo.txt"
fi

echo
echo "Archivos individuales generados correctamente."
