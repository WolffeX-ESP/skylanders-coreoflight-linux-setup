#!/usr/bin/env bash
set -euo pipefail

# Verifica que las copias necesarias (discos/ISOs, dumps de 3DS, saves) esten presentes.
# Rutas dinamicas basadas en SCRIPT_DIR. Sin rutas personales fijas.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GAME_DIR="${GAME_DIR:-${SCRIPT_DIR}/../Skylanders}"
ISOS_DIR="${GAME_DIR}/isos"
UPDATES_DIR="${GAME_DIR}/updates"
THREE_DS_DIR="${GAME_DIR}/3ds"
LOGS_DIR="${GAME_DIR}/logs"

log() { printf '[verificar] %s\n' "$*"; }
err() { printf '[verificar][error] %s\n' "$*" >&2; }
ok() { printf '[verificar][ok] %s\n' "$*"; }

main() {
    local errores=0

    if [ -d "${GAME_DIR}" ]; then
        ok "Directorio del juego: ${GAME_DIR}"
    else
        err "No se encontro el directorio del juego: ${GAME_DIR}"
        errores=$((errores + 1))
    fi

    for d in "${ISOS_DIR}" "${UPDATES_DIR}" "${THREE_DS_DIR}" "${LOGS_DIR}"; do
        if [ -d "${d}" ]; then
            ok "Carpeta presente: ${d}"
        else
            err "Falta la carpeta: ${d}"
            errores=$((errores + 1))
        fi
    done

    if [ -n "$(ls -A "${ISOS_DIR}" 2>/dev/null || true)" ]; then
        ok "Hay archivos en isos/"
    else
        err "isos/ esta vacia: aporta tus propios discos de Xbox 360 (ISO o carpeta extraída)."
        errores=$((errores + 1))
    fi

    if [ "${errores}" -eq 0 ]; then
        ok "Todas las copias necesarias estan presentes."
        return 0
    else
        err "Se encontraron ${errores} problema(s). Revisa los mensajes anteriores."
        return 1
    fi
}

main "$@"
