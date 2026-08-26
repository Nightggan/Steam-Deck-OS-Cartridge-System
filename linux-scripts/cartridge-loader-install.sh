#!/bin/bash

set -e

# Ruta absoluta de la carpeta donde vive este script.
ORIGEN="$(cd "$(dirname "$0")" && pwd)"

if [ "$EUID" -ne 0 ]; then
    echo "  [ERROR] Por favor, ejecute este script como root o con sudo."
    exit 1
fi

echo "                                                  "
echo "=================================================="
echo "          INICIANDO INSTALACIÓN AUTOMÁTICA        "
echo "               SISTEMA DE CARTUCHOS               "
echo "=================================================="
echo "                                                  "


echo "1. Comprobando archivos de servicio..."
# Check for important files

for FILE in \
    "$ORIGEN/cartridge-launcher-helper.sh" \
    "$ORIGEN/game-cartridge-scan.sh" \
    "$ORIGEN/game-cartridge-scan.service" \
    "$ORIGEN/game-cartridge-scan.timer"
do
    if [ ! -f "$FILE" ]; then
        echo "  [ERROR] Archivo faltante: $FILE"
        exit 1
    fi
done
echo "  [OK] Todos los archivos de servicio están presentes."

# Check script to create new cartridge
echo "                                                  "
echo "1. Comprobando archivo para creación de cartuchos..."
# Check for important files

for FILE in \
    "$ORIGEN/create-cartridge"
do
    if [ ! -f "$FILE" ]; then
        echo "  [ERROR] Archivo faltante: $FILE"
        exit 1
    fi
done
echo "  [OK] Archivos para creación de cartucho está presente."
########################################
# Detect user
########################################
echo "                                                  "
echo "2. Desbloqueando sistema de archivos de SteamOS..."
sudo steamos-readonly disable

if [ -n "$SUDO_USER" ]; then
    USERNAME="$SUDO_USER"
else
    USERNAME="$USER"
fi

USER_HOME=$(eval echo "~$USERNAME")
echo "                                                  "
echo "2. Detectando usuario y directorio home..."
echo "  [INFO] Instalando para el usuario: $USERNAME"
echo "  [INFO] Directorio home: $USER_HOME"


########################################
# Install launcher helper
########################################
echo "                                                  "
echo "4. Instalando el helper del lanzador..."

install -d -m 755 -o "$USERNAME" -g "$USERNAME" "$USER_HOME/.local/bin"
install -m 755 -o "$USERNAME" -g "$USERNAME" "$ORIGEN/cartridge-launcher-helper.sh" "$USER_HOME/.local/bin/cartridge-launcher-helper"


########################################
# Install scan script
########################################
echo "                                                  "
echo "5. Instalando el script de escaneo de cartuchos..."

install -m 755 -o "$USERNAME" -g "$USERNAME" "$ORIGEN/game-cartridge-scan.sh" "$USER_HOME/.local/bin/game-cartridge-scan"


########################################
# Install systemd service and timer
########################################
echo "                                                  "
echo "6. Instalando el servicio y el timer systemd..."

sed "s/__USERNAME__/$USERNAME/g" \
    "$ORIGEN/game-cartridge-scan.service" \
    > /etc/systemd/system/game-cartridge-scan.service

install -m 644 "$ORIGEN/game-cartridge-scan.timer" /etc/systemd/system/game-cartridge-scan.timer

# Limpieza de unidades y regla udev de versiones antiguas basadas en eventos.
rm -f /etc/systemd/system/game-cartridge.service
rm -f /etc/systemd/system/game-cartridge@.service
rm -f /etc/udev/rules.d/99-game-cartridge.rules

########################################
# Install cartridge creation script
########################################
echo "                                                  "
echo "7. Instalando script para creación de cartucho..."

install -m 755 -o "$USERNAME" -g "$USERNAME" "$ORIGEN/create-cartridge" "$USER_HOME/.local/bin/create-cartridge"



########################################
# Reload services
########################################
echo "                                                  "
echo "8. Recargando servicios y activando el timer..."
systemctl daemon-reload
udevadm control --reload-rules
systemctl enable --now game-cartridge-scan.timer
########################################
# Done
########################################
echo "                                                  "
echo "9. Restaurando sistema de archivos de sólo lectura de SteamOS..."
sudo steamos-readonly enable
echo "                                              "
echo "=============================================="
echo " Sistema de Cartuchos instalado correctamente "
echo "=============================================="
echo "                                              "