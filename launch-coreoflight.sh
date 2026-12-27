#!/usr/bin/env bash
set -euo pipefail

# Lanza Skylanders: Core of Light usando el Vulkan/RADV del sistema.
# Por defecto usa este mismo directorio; puedes sobrescribirlo con GAME_DIR.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="${GAME_DIR:-${SCRIPT_DIR}}"
APP_DIR="${GAME_DIR}/app"
LAUNCHER_EXE="${APP_DIR}/coreoflight"

log() { printf "[launch] %s\n" "$*"; }
err() { printf "[launch][error] %s\n" "$*" >&2; }

# Evita heredar drivers Vulkan o caches personalizados (p. ej. PengVIn / mesa-inst).
if [[ "${VK_DRIVER_FILES:-}" == *PengVIn* || "${VK_DRIVER_FILES:-}" == *mesa-inst* ]]; then
    unset VK_DRIVER_FILES
fi
if [[ "${VK_ICD_FILENAMES:-}" == *PengVIn* || "${VK_ICD_FILENAMES:-}" == *mesa-inst* ]]; then
    unset VK_ICD_FILENAMES
fi
if [[ "${MESA_SHADER_CACHE_DIR:-}" == *PengVIn* ]]; then
    unset MESA_SHADER_CACHE_DIR
fi

if [[ ! -d "${APP_DIR}" ]]; then
    err "No existe ${APP_DIR}. Ejecuta primero ./install.sh (o define GAME_DIR)."
    exit 1
fi

if [[ ! -x "${LAUNCHER_EXE}" ]]; then
    found="$(find "${APP_DIR}" -maxdepth 3 -type f -executable -name "*coreoflight*" 2>/dev/null | head -n 1 || true)"
    if [[ -n "${found}" ]]; then
        LAUNCHER_EXE="${found}"
    fi
fi

if [[ ! -x "${LAUNCHER_EXE}" ]]; then
    err "No se encontro el ejecutable de Core of Light en ${APP_DIR}. Ejecuta ./install.sh."
    exit 1
fi

cd -- "$(dirname -- "${LAUNCHER_EXE}")"
log "Lanzando: ${LAUNCHER_EXE}"
exec "${LAUNCHER_EXE}" "$@"
