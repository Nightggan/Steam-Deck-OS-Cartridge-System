#!/bin/bash

set -e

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
    "linux/cartridge-launcher-helper.sh" \
    "linux/game-cartridge@.service" \
    "linux/99-game-cartridge.rules"
do
    if [ ! -f "$FILE" ]; then
        echo "  [ERROR] Archivo faltante: $FILE"
        exit 1
    fi
done
echo "  [OK] Todos los archivos de servicio están presentes."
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

install -m 755 linux/cartridge-launcher-helper.sh /usr/local/bin/pc-cartridge-system-helper


########################################
# Install systemd template
########################################
echo "                                                  "
echo "5. Instalando el servicio systemd..."

sed "s/__USERNAME__/$USERNAME/g" \
    "linux/game-cartridge@.service" \
    > /etc/systemd/system/game-cartridge@.service


########################################
# Install udev rule
########################################
echo "                                                  "
echo "6. Instalando la regla udev..."

install -m 644 linux/99-game-cartridge.rules /etc/udev/rules.d/99-game-cartridge.rules


########################################
# Reload services
########################################
echo "                                                  "
echo "7. Recargando servicios..."
systemctl daemon-reload
udevadm control --reload-rules
udevadm trigger
########################################
# Done
########################################
echo "                                                  "
echo "8. Restaurando sistema de archivos de sólo lectura de SteamOS..."
sudo steamos-readonly enable
echo "                                              "
echo "=============================================="
echo " Sistema de Cartuchos instalado correctamente "
echo "=============================================="
echo "                                              "