#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_CREATE_CARTRIDGE="$SCRIPT_DIR/linux-scripts/create-cartridge"

if [ -n "$SUDO_USER" ]; then
    USER_HOME="$(eval echo "~$SUDO_USER")"
else
    USER_HOME="$HOME"
fi

INSTALLED_CREATE_CARTRIDGE="$USER_HOME/.local/bin/create-cartridge"

# Colors
GREEN="\033[1;32m"
CYAN="\033[1;36m"
YELLOW="\033[1;33m"
RESET="\033[0m"

run_create_cartridge() {
    if [ -x "$INSTALLED_CREATE_CARTRIDGE" ]; then
        "$INSTALLED_CREATE_CARTRIDGE"
        return $?
    fi

    if [ -f "$LOCAL_CREATE_CARTRIDGE" ]; then
        echo "  [INFO] El comando aún no está instalado; usando script local del proyecto."
        bash "$LOCAL_CREATE_CARTRIDGE"
        return $?
    fi

    echo "  [ERROR] No se encontró create-cartridge ni instalado ni en $LOCAL_CREATE_CARTRIDGE"
    return 1
}

clear

echo -e "${CYAN}"
cat <<'EOF'
   ██████╗ █████╗ ██████╗ ████████╗██████╗ ██╗██████╗  ██████╗ ███████╗███████╗
  ██╔════╝██╔══██╗██╔══██╗╚══██╔══╝██╔══██╗██║██╔══██╗██╔════╝ ██╔════╝██╔════╝
  ██║     ███████║██████╔╝   ██║   ██████╔╝██║██║  ██║██║  ███╗█████╗  ███████╗
  ██║     ██╔══██║██╔══██╗   ██║   ██╔══██╗██║██║  ██║██║   ██║██╔══╝  ╚════██║
  ╚██████╗██║  ██║██║  ██║   ██║   ██║  ██║██║██████╔╝╚██████╔╝███████╗███████║
   ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═════╝  ╚═════╝ ╚══════╝╚══════╝
EOF
echo -e "${RESET}"


echo "        ╭─────────────────────────────────────────╮"
echo "        │      Menu                               │"
echo "        ├─────────────────────────────────────────┤"
echo "        │   1) Instalar                            │"
echo "        │   2) Desinstalar                         │"
echo "        │   3) Crear cartucho                      │"
echo "        │   4) Salir                               │"
echo "        ╰─────────────────────────────────────────╯"
echo ""

read -rp "     Selecciona una opción: " OPTION

case "$OPTION" in

    1)
        clear 2>/dev/null || printf "\033c"
        echo "  [INFO] Iniciando Instalación..."
        sudo bash "$SCRIPT_DIR/linux-scripts/cartridge-loader-install.sh"
        ;;

    2)
        clear 2>/dev/null || printf "\033c"
        echo "  [INFO] Iniciando Desinstalación..."
        sudo bash "$SCRIPT_DIR/linux-scripts/cartridge-loader-uninstall.sh"
        ;;

    3)
        clear 2>/dev/null || printf "\033c"
        echo "  [INFO] Creando script para el cartucho..."
        run_create_cartridge
        ;;

    4)
        echo "  [INFO] Saliendo..."
        sleep 1
        clear 2>/dev/null || printf "\033c"
        exit 0
        ;;

    *)
        echo "  [ERROR] Opción inválida."
        exit 1
        ;;

esac

