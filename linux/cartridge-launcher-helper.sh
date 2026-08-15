#!/bin/bash

set -e

DEVICE="$1"

echo "==== Helper de sistema de cartuchos lanzado: $(date) ===="

echo " [INFO] Se detecta cartucho $DEVICE"


# Wait for desktop automounter
MOUNT_POINT=""

for i in {1..60}; do

    MOUNT_POINT=$(findmnt -n -o TARGET "/dev/$DEVICE" 2>/dev/null || true)

    if [ -n "$MOUNT_POINT" ]; then
        break
    fi

    sleep 0.5

done


if [ -z "$MOUNT_POINT" ]; then
    echo "  [ERROR] No se encontró punto de montaje para /dev/$DEVICE"
    exit 0
fi


echo "  [INFO] Montado en: $MOUNT_POINT"


SCRIPT="$MOUNT_POINT/launch.sh"


if [ ! -f "$SCRIPT" ]; then
    echo "  [ERROR] No se encontró launch.sh en el cartucho"
    exit 0
fi

echo "  [INFO] Se encontró launch.sh"


echo "  [INFO] Lanzando cartucho..."

chmod +x "$SCRIPT"
bash "$SCRIPT"

