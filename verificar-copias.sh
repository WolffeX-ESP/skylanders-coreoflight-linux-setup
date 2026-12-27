#!/usr/bin/env bash
set -euo pipefail

# Inspecciona en modo solo lectura isos/, updates/ y 3ds/.
# Muestra nombre, extension, tamano y SHA-256 sin modificar nada ni usar red.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="${GAME_DIR:-${SCRIPT_DIR}}"

check_dir() {
    local label="$1"
    local dir="$2"
    local count=0

    printf "\n=== %s (%s) ===\n" "${label}" "${dir}"
    if [[ ! -d "${dir}" ]]; then
        printf "  [aviso] La carpeta no existe.\n"
        return 0
    fi

    while IFS= read -r -d "" filepath; do
        count=$((count + 1))
        local rel base ext size hash
        rel="${filepath#"${dir}/"}"
        base="$(basename -- "${filepath}")"
        if [[ "${base#.}" == *.* ]]; then
            ext=".${base##*.}"
        else
            ext="(sin extension)"
        fi
        size="$(du -h -- "${filepath}" | cut -f1)"
        hash="$(sha256sum -- "${filepath}" | cut -d " " -f1)"
        printf "  - %s | ext: %s | tamano: %s | sha256: %s\n" "${rel}" "${ext}" "${size}" "${hash}"
    done < <(find "${dir}" -type f -print0 | sort -z)

    if [[ "${count}" -eq 0 ]]; then
        printf "  [vacia] No hay archivos en %s/.\n" "${label}"
    else
        printf "  Total de archivos: %d\n" "${count}"
    fi
}

if [[ ! -d "${GAME_DIR}" ]]; then
    printf "[verificar][error] No existe %s (define GAME_DIR si esta en otra ruta).\n" "${GAME_DIR}" >&2
    exit 1
fi

check_dir "isos" "${GAME_DIR}/isos"
check_dir "updates" "${GAME_DIR}/updates"
check_dir "3ds" "${GAME_DIR}/3ds"
printf "\n[verificar] Revision finalizada (solo lectura, sin modificaciones ni red).\n"
