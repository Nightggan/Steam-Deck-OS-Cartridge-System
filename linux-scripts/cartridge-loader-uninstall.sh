#!/bin/bash

set -e
echo "                                                  "
echo "=================================================="
echo "         INICIANDO DESINSTALACIÓN AUTOMÁTICA      "
echo "               SISTEMA DE CARTUCHOS               "
echo "=================================================="
echo "                                                  "
echo "1. Desbloqueando sistema de archivos de SteamOS..."
sudo steamos-readonly disable

########################################
# Detect user
########################################

if [ -n "$SUDO_USER" ]; then
    USERNAME="$SUDO_USER"
else
    USERNAME="$USER"
fi

USER_HOME=$(eval echo "~$USERNAME")

########################################
# Stop running services
########################################

echo "2. Deteniendo servicios de cartuchos..."

systemctl stop game-cartridge-scan.timer game-cartridge-scan.service 2>/dev/null || true
systemctl stop 'game-cartridge*' 2>/dev/null || true


########################################
# Remove launcher helper
########################################

echo "3. Eliminando el helper del lanzador y el script de escaneo..."

rm -f /usr/local/bin/cartridge-launcher-helper
rm -f /usr/local/bin/pc-cartridge-system-helper
rm -f "$USER_HOME/.local/bin/cartridge-launcher-helper"
rm -f "$USER_HOME/.local/bin/game-cartridge-scan"
rm -f "$USER_HOME/.local/bin/create-cartridge"


########################################
# Remove systemd service and timer
########################################

echo "4. Eliminando el servicio y el timer systemd..."

systemctl stop game-cartridge-scan.timer 2>/dev/null || true
systemctl disable game-cartridge-scan.timer 2>/dev/null || true

rm -f /etc/systemd/system/game-cartridge-scan.service
rm -f /etc/systemd/system/game-cartridge-scan.timer

# Limpieza de unidades antiguas basadas en udev, si existieran.
rm -f /etc/systemd/system/game-cartridge.service
rm -f /etc/systemd/system/game-cartridge@.service


########################################
# Remove udev rule
########################################

echo "5. Eliminando la regla udev..."

rm -f /etc/udev/rules.d/99-steam-game-cartridge.rules
rm -f /etc/udev/rules.d/99-game-cartridge.rules


########################################
# Reload services
########################################

echo "6. Recargando servicios del sistema..."

systemctl daemon-reload
systemctl reset-failed

udevadm control --reload-rules


########################################
# Done
########################################
echo "                                                  "
echo "7. Bloqueando sistema de archivos de SteamOS..."
sudo steamos-readonly enable

echo " "
echo "============================================================"
echo " Sistema de Cartuchos de SteamOS desinstalado correctamente "
echo "============================================================"
echo " "