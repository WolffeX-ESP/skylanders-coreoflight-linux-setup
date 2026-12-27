#!/usr/bin/env bash
set -euo pipefail

# Lanza Skylanders: Core of Light desde este repositorio.
# Rutas dinamicas basadas en SCRIPT_DIR. Sin rutas personales fijas.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GAME_DIR="${GAME_DIR:-${SCRIPT_DIR}/../Skylanders}"
LAUNCHER_EXE="${GAME_DIR}/app/coreoflight"

log() { printf '[launch] %s\n' "$*"; }
err() { printf '[launch][error] %s\n' "$*" >&2; }

main() {
    if [ ! -d "${GAME_DIR}" ]; then
        err "No se encontro el directorio del juego en ${GAME_DIR}. Defina GAME_DIR si esta en otro lugar."
        return 1
    fi

    if [ ! -f "${LAUNCHER_EXE}" ] && [ ! -x "${LAUNCHER_EXE}" ]; then
        # Intentar localizar el ejecutable del launcher con nombre generico
        LAUNCHER_EXE="$(find "${GAME_DIR}/app" -maxdepth 1 -type f -executable -name '*coreoflight*' 2>/dev/null | head -n 1 || true)"
    fi

    if [ -z "${LAUNCHER_EXE:-}" ] || [ ! -x "${LAUNCHER_EXE}" ]; then
        err "No se encontro el ejecutable del launcher en ${GAME_DIR}/app."
        return 1
    fi

    log "Lanzando: ${LAUNCHER_EXE}"
    exec "${LAUNCHER_EXE}" "$@"
}

main "$@"
