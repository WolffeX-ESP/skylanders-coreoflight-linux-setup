#!/usr/bin/env bash
set -euo pipefail

# Instalador reproducible de Skylanders: Core of Light para Linux.
# Usa rutas dinámicas (SCRIPT_DIR). No contiene rutas personales fijas.
# VALIDAR SOLO: bash -n install.sh (no ejecutar en esta tarea).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GAME_DIR="${GAME_DIR:-${SCRIPT_DIR}/../Skylanders}"
DESKTOP_FILE="skylanders-core-of-light.desktop.example"
UDEV_RULES_SRC="${GAME_DIR}/app/70-portal-of-power.rules"

DESKTOP_TARGET_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/applications"
UDEV_RULES_DIR="/etc/udev/rules.d"

log() { printf '[install] %s\n' "$*"; }
err() { printf '[install][error] %s\n' "$*" >&2; }

require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        err "Falta el comando requerido: $1"
        return 1
    fi
}

main() {
    log "Directorio del script: ${SCRIPT_DIR}"
    log "Directorio de juego detectado: ${GAME_DIR}"

    if [ ! -d "${GAME_DIR}" ]; then
        err "No se encontro el directorio del juego en ${GAME_DIR}. Defina GAME_DIR si esta en otro lugar."
        return 1
    fi

    require_command desktop-file-install || log "desktop-file-install no disponible; se omite la instalacion del .desktop"
    require_command udevadm || log "udevadm no disponible; se omite la instalacion de la regla udev"

    # Instalar archivo desktop (ejemplo) si existe la herramienta
    if [ -f "${SCRIPT_DIR}/${DESKTOP_FILE}" ] && command -v desktop-file-install >/dev/null 2>&1; then
        mkdir -p "${DESKTOP_TARGET_DIR}"
        desktop-file-install --dir="${DESKTOP_TARGET_DIR}" "${SCRIPT_DIR}/${DESKTOP_FILE}"
        log "Entrada de menu instalada en ${DESKTOP_TARGET_DIR}"
    fi

    # Instalar regla udev del Portal of Power (solo referencia, requiere root)
    if [ -f "${UDEV_RULES_SRC}" ] && command -v udevadm >/dev/null 2>&1; then
        log "Regla udev disponible en ${UDEV_RULES_SRC}"
        log "Instalala manualmente si usas un portal real: sudo cp ${UDEV_RULES_SRC} ${UDEV_RULES_DIR}/ && sudo udevadm control --reload-rules && sudo udevadm trigger"
    fi

    log "Instalacion lista. Ejecuta: ./launch-coreoflight.sh"
}

main "$@"
