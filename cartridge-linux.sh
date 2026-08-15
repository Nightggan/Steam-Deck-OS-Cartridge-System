#!/bin/bash

SCRIPT_DIR="$(dirname "$0")"
# Colors
GREEN="\033[1;32m"
CYAN="\033[1;36m"
YELLOW="\033[1;33m"
RESET="\033[0m"

find_cartridge_roots() {
    lsblk -nrpo RM,TYPE,MOUNTPOINT | awk '
        $2 == "part" && $3 != "" && $3 != "-" && ($1 == 1 || $3 ~ /^\/(run\/media|media|mnt)\//) { print $3 }
    '
}

read_acf_value() {
    local key="$1"
    local manifest="$2"

    sed -n -E "s/^[[:space:]]+\"${key}\"[[:space:]]+\"([^\"]*)\".*/\1/p" "$manifest" | head -n 1
}

create_cartridge() {
    local roots=()
    local root
    local steamapps_dir
    local manifests=()
    local manifest
    local game_name
    local game_id
    local choice
    local selected_manifest
    local output_script
    local temporary_script

    while IFS= read -r root; do
        [ -d "$root" ] || continue
        if [ -d "$root/steamapps" ]; then
            roots+=("$root")
        fi
    done < <(find_cartridge_roots)

    if [ "${#roots[@]}" -eq 0 ]; then
        echo "  [ERROR] No se encontró un dispositivo removible montado con la carpeta steamapps."
        return 1
    fi

    if [ "${#roots[@]}" -gt 1 ]; then
        echo "  [INFO] Se encontraron varios dispositivos con la estructura correcta:"
        for index in "${!roots[@]}"; do
            printf "    %d) %s\n" "$((index + 1))" "${roots[$index]}"
        done
        read -rp "  Selecciona un dispositivo: " choice
        if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#roots[@]}" ]; then
            echo "  [ERROR] Selección de dispositivo inválida."
            return 1
        fi
        root="${roots[$((choice - 1))]}"
    else
        root="${roots[0]}"
    fi

    steamapps_dir="$root/steamapps"
    while IFS= read -r -d '' manifest; do
        manifests+=("$manifest")
    done < <(find "$steamapps_dir" -maxdepth 1 -type f -name 'appmanifest_*.acf' -print0)

    if [ "${#manifests[@]}" -eq 0 ]; then
        echo "  [ERROR] No se encontraron archivos appmanifest dentro de $steamapps_dir."
        return 1
    fi

    if [ "${#manifests[@]}" -gt 1 ]; then
        echo "  [INFO] Selecciona el juego para este cartucho:"
        for index in "${!manifests[@]}"; do
            game_name=$(read_acf_value "name" "${manifests[$index]}")
            game_id=$(read_acf_value "appid" "${manifests[$index]}")
            printf "    %d) %s (AppID: %s)\n" "$((index + 1))" "${game_name:-Nombre desconocido}" "${game_id:-desconocido}"
        done
        read -rp "  Selecciona un juego: " choice
        if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#manifests[@]}" ]; then
            echo "  [ERROR] Selección de juego inválida."
            return 1
        fi
        selected_manifest="${manifests[$((choice - 1))]}"
    else
        selected_manifest="${manifests[0]}"
    fi

    game_id=$(read_acf_value "appid" "$selected_manifest")
    if ! [[ "$game_id" =~ ^[0-9]+$ ]]; then
        echo "  [ERROR] No se pudo leer un appid válido del manifiesto seleccionado."
        return 1
    fi

    output_script="$root/launch.sh"
    temporary_script=$(mktemp)
    sed -E "s/^GAME_ID=\"\"$/GAME_ID=\"$game_id\"/" "$SCRIPT_DIR/linux/launch.sh" > "$temporary_script"
    install -m 755 "$temporary_script" "$output_script"
    rm -f "$temporary_script"

    echo "  [OK] launch.sh creado en $root con el AppID $game_id."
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
        sudo bash "$SCRIPT_DIR/linux/install.sh"
        ;;

    2)
        clear 2>/dev/null || printf "\033c"
        echo "  [INFO] Iniciando Desinstalación..."
        sudo bash "$SCRIPT_DIR/linux/uninstall.sh"
        ;;

    3)
        clear 2>/dev/null || printf "\033c"
        echo "  [INFO] Creando script para el cartucho..."
        create_cartridge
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

