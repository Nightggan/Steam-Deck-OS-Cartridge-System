#!/bin/bash

set -e

echo "==== Escaneo de cartuchos: $(date) ===="

STATE_DIR="${RUNTIME_DIRECTORY:-/tmp/game-cartridge-scan}"
mkdir -p "$STATE_DIR/launched"

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
HELPER="$SCRIPT_DIR/cartridge-launcher-helper"

CURRENT_DEVICES=()

while read -r NAME TYPE FSTYPE MOUNTPOINT; do

    [ -z "$MOUNTPOINT" ] && continue

    DEVICE="$(basename "$NAME")"
    CURRENT_DEVICES+=("$DEVICE")

    [ -f "$MOUNTPOINT/launch.sh" ] || continue

    if [ -f "$STATE_DIR/launched/$DEVICE" ]; then
        continue
    fi

    echo "  [INFO] Cartucho detectado en /dev/$DEVICE ($MOUNTPOINT)"

    # Marcar el dispositivo para no relanzarlo mientras siga montado
    touch "$STATE_DIR/launched/$DEVICE"

    bash "$HELPER" "$DEVICE" &

done < <(lsblk -rpno NAME,TYPE,FSTYPE,MOUNTPOINT | awk '$2=="part" && $3!=""')

# Limpiar marcas de cartuchos que ya no están conectados/montados
for state_file in "$STATE_DIR"/launched/*; do

    [ -e "$state_file" ] || continue

    DEVICE="$(basename "$state_file")"
    STILL_PRESENT=0

    for current in "${CURRENT_DEVICES[@]}"; do
        if [ "$current" = "$DEVICE" ]; then
            STILL_PRESENT=1
            break
        fi
    done

    if [ "$STILL_PRESENT" -eq 0 ]; then
        rm -f "$state_file"
    fi

done

# Salida explícita: evita que el código de salida del script dependa
# del resultado del último test evaluado en el bucle de limpieza.
exit 0
