#!/bin/bash

# Put this script on your SSD at root level and name it "launch.sh" (without quotes). 

#### This script will automatically detects the game on this storage device and launch it via Steam. ####
# Meant for single game cartridges.


set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$ROOT/launch.log"

# Set this value when the cartridge was created for a specific game.
GAME_ID=""

# Log all stdout and stderr to a log file for debugging purposes
exec > >(tee "$LOG_FILE") 2>&1

# ------------------------------------------
# Find Game ID
# ------------------------------------------

if [ -n "$GAME_ID" ]; then
    echo "  [INFO] ID del juego configurado: $GAME_ID"
else
    # Find steamapps directory first
    STEAMAPPS_DIR=$(find "$ROOT" -type d -name "steamapps" -print -quit)

    if [ -z "$STEAMAPPS_DIR" ]; then
        echo "  [ERROR] No se encontró el directorio steamapps en el cartucho. Asegúrese de que la estructura del cartucho sea correcta."
        exit 1
    fi

    echo "  [INFO] Directorio steamapps: $STEAMAPPS_DIR"

    # Find appmanifest file
    GAME=$(find "$STEAMAPPS_DIR" \
        -maxdepth 1 \
        -type f \
        -name "appmanifest_*.acf")

    GAME_COUNT=$(printf '%s\n' "$GAME" | grep -c "appmanifest_" || true)

    if [ "$GAME_COUNT" -eq 0 ]; then
        echo "  [ERROR] No se encontraron archivos appmanifest dentro de steamapps"
        exit 1
    fi

    if [ "$GAME_COUNT" -gt 1 ]; then
        echo "  [ERROR] Se encontraron más de un juego dentro de steamapps. Use otros scripts en su lugar."
        exit 1
    fi

    # Extract Game ID from filename
    GAME_ID=$(basename "$GAME" | sed -E 's/appmanifest_([0-9]+)\.acf/\1/')
fi

echo "  [INFO] ID del juego: $GAME_ID"

# Launch the game
echo "  [INFO] Iniciando el juego..."
steam steam://launch/$GAME_ID/dialog
# This might ask you to install the game if Steam doesn't detect the storage drive automatically. 
# If that happens, just cancel the installation and go to Settings -> Storage -> Add Drive.

# For other Steam URL Protocol commands check the documentation:
# https://developer.valvesoftware.com/wiki/Steam_browser_protocol

