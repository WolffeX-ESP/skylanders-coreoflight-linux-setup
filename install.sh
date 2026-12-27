#!/usr/bin/env bash
set -euo pipefail

# Instalador reproducible de Skylanders: Core of Light para Linux (x86-64).
# Descarga solo el lanzador oficial desde GitHub (no incluye juegos ni BIOS).
# Por defecto instala en este directorio; puedes sobrescribirlo con GAME_DIR.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="${GAME_DIR:-${SCRIPT_DIR}}"
INSTALL_DESKTOP=0

for arg in "$@"; do
    case "${arg}" in
        --install-desktop) INSTALL_DESKTOP=1 ;;
        -h|--help)
            printf "Uso: %s [--install-desktop]\n" "$0"
            printf "Variables opcionales: GAME_DIR=/ruta/de/instalacion\n"
            exit 0
            ;;
        *)
            printf "[install][error] Opcion desconocida: %s\n" "${arg}" >&2
            exit 1
            ;;
    esac
done

APP_DIR="${GAME_DIR}/app"
ISOS_DIR="${GAME_DIR}/isos"
UPDATES_DIR="${GAME_DIR}/updates"
THREE_DS_DIR="${GAME_DIR}/3ds"
LOGS_DIR="${GAME_DIR}/logs"
API_URL="https://api.github.com/repos/tsapZ/SkylandersCoreOfLight/releases?per_page=15"

EXTRACT_TMP=""
DOWNLOAD_TMP=""
cleanup() {
    if [[ -n "${EXTRACT_TMP}" && -d "${EXTRACT_TMP}" ]]; then
        rm -rf -- "${EXTRACT_TMP}"
    fi
    if [[ -n "${DOWNLOAD_TMP}" && -f "${DOWNLOAD_TMP}" ]]; then
        rm -f -- "${DOWNLOAD_TMP}"
    fi
}
trap cleanup EXIT

log() { printf "[install] %s\n" "$*"; }
err() { printf "[install][error] %s\n" "$*" >&2; }

for cmd in curl tar python3 sha256sum ldd file; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        err "Falta el comando requerido: ${cmd} (instalalo con tu gestor de paquetes; este script no usa sudo)."
        exit 1
    fi
done

mkdir -p -- "${APP_DIR}" "${ISOS_DIR}" "${UPDATES_DIR}" "${THREE_DS_DIR}" "${LOGS_DIR}"

RELEASES_JSON="${LOGS_DIR}/releases.json"
log "Consultando releases oficiales (incluyendo pre-releases)..."
curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    -H "User-Agent: skylanders-coreoflight-linux-setup" \
    "${API_URL}" -o "${RELEASES_JSON}"

META_RAW="$(python3 - "${RELEASES_JSON}" << "PYEOF"
import json
import sys

with open(sys.argv[1], "r", encoding="utf-8") as fh:
    releases = json.load(fh)

preferred = "CoreOfLight-linux-amd64.tar.gz"
chosen = None
fallback = None

for rel in releases:
    if rel.get("draft"):
        continue
    for asset in rel.get("assets", []):
        name = asset.get("name", "")
        if name == preferred:
            chosen = (rel, asset)
            break
        low = name.lower()
        if fallback is None and low.endswith(".tar.gz") and "linux" in low and ("amd64" in low or "x86_64" in low):
            fallback = (rel, asset)
    if chosen:
        break

pair = chosen or fallback
if not pair:
    sys.exit("No se encontro un tarball Linux x86_64 en las ultimas 15 releases.")

rel, asset = pair
digest = asset.get("digest") or "none"
print(rel.get("tag_name", ""))
print(rel.get("published_at", ""))
print(str(rel.get("prerelease", False)).lower())
print(asset.get("name", ""))
print(str(asset.get("size", 0)))
print(asset.get("browser_download_url", ""))
print(digest)
PYEOF
)"
mapfile -t META <<< "${META_RAW}"

if [[ "${#META[@]}" -lt 7 ]]; then
    err "No se pudo interpretar la respuesta de la API de GitHub."
    exit 1
fi

TAG_NAME="${META[0]}"
PUBLISHED_AT="${META[1]}"
PRERELEASE="${META[2]}"
ASSET_NAME="$(basename -- "${META[3]}")"
ASSET_SIZE="${META[4]}"
DOWNLOAD_URL="${META[5]}"
ASSET_DIGEST="${META[6]}"

log "Release seleccionada: ${TAG_NAME} (published_at=${PUBLISHED_AT}, prerelease=${PRERELEASE})"
log "Asset: ${ASSET_NAME} (${ASSET_SIZE} bytes)"
log "URL: ${DOWNLOAD_URL}"
log "Digest API: ${ASSET_DIGEST}"

if [[ ! "${ASSET_SIZE}" =~ ^[0-9]+$ || "${ASSET_SIZE}" -eq 0 ]]; then
    err "Tamano de asset invalido devuelto por la API: ${ASSET_SIZE}"
    exit 1
fi

ARCHIVE_PATH="${LOGS_DIR}/${ASSET_NAME}"
DOWNLOAD_TMP="${ARCHIVE_PATH}.part"
curl -fSL "${DOWNLOAD_URL}" -o "${DOWNLOAD_TMP}"

REAL_SIZE="$(stat -c%s -- "${DOWNLOAD_TMP}")"
if [[ "${REAL_SIZE}" != "${ASSET_SIZE}" ]]; then
    err "Tamano incorrecto: esperado ${ASSET_SIZE} bytes, obtenido ${REAL_SIZE} bytes."
    exit 1
fi

CALC_SHA="$(sha256sum -- "${DOWNLOAD_TMP}" | cut -d " " -f1)"
CALC_SHA="${CALC_SHA,,}"
if [[ "${ASSET_DIGEST}" == sha256:* ]]; then
    EXPECTED_SHA="${ASSET_DIGEST#sha256:}"
    EXPECTED_SHA="${EXPECTED_SHA,,}"
    if [[ "${CALC_SHA}" != "${EXPECTED_SHA}" ]]; then
        err "SHA-256 no coincide: esperado ${EXPECTED_SHA}, calculado ${CALC_SHA}."
        exit 1
    fi
    log "SHA-256 verificado contra GitHub API: ${CALC_SHA}"
else
    err "La API de GitHub no devolvio un digest SHA-256 para este asset."
    if [[ -t 0 ]]; then
        read -r -p "SHA-256 calculado: ${CALC_SHA}. Continuar de todos modos? [s/N]: " ans
        if [[ "${ans}" != "s" && "${ans}" != "S" ]]; then
            exit 1
        fi
    else
        err "Abortando en modo no interactivo."
        exit 1
    fi
fi

mv -f -- "${DOWNLOAD_TMP}" "${ARCHIVE_PATH}"
DOWNLOAD_TMP=""

if [[ -n "$(ls -A "${APP_DIR}" 2>/dev/null || true)" ]]; then
    BACKUP_DIR="${LOGS_DIR}/app-backup-$(date +%Y%m%d-%H%M%S)"
    log "app/ ya contiene archivos; creando respaldo en ${BACKUP_DIR}"
    mv -- "${APP_DIR}" "${BACKUP_DIR}"
    mkdir -p -- "${APP_DIR}"
fi

EXTRACT_TMP="$(mktemp -d)"
tar -xzf "${ARCHIVE_PATH}" -C "${EXTRACT_TMP}"
shopt -s dotglob nullglob
ITEMS=("${EXTRACT_TMP}"/*)
if [[ "${#ITEMS[@]}" -eq 1 && -d "${ITEMS[0]}" ]]; then
    SUBITEMS=("${ITEMS[0]}"/*)
    if [[ "${#SUBITEMS[@]}" -eq 0 ]]; then
        err "La carpeta raiz dentro del tarball esta vacia."
        exit 1
    fi
    mv -- "${SUBITEMS[@]}" "${APP_DIR}/"
elif [[ "${#ITEMS[@]}" -gt 0 ]]; then
    mv -- "${ITEMS[@]}" "${APP_DIR}/"
else
    err "El tarball descargado esta vacio."
    exit 1
fi
shopt -u dotglob nullglob

LAUNCHER_EXE="${APP_DIR}/coreoflight"
if [[ ! -f "${LAUNCHER_EXE}" ]]; then
    LAUNCHER_EXE="$(find "${APP_DIR}" -maxdepth 3 -type f -name "coreoflight" | head -n 1 || true)"
fi
if [[ -z "${LAUNCHER_EXE}" || ! -f "${LAUNCHER_EXE}" ]]; then
    err "No se encontro el binario coreoflight en ${APP_DIR}."
    exit 1
fi

chmod +x -- "${LAUNCHER_EXE}"
log "Binario listo: ${LAUNCHER_EXE}"
log "Tipo: $(file -b -- "${LAUNCHER_EXE}")"

MISSING_LIBS="$( (cd -- "$(dirname -- "${LAUNCHER_EXE}")" && ldd -- "${LAUNCHER_EXE}") 2>&1 | grep "not found" || true )"
if [[ -n "${MISSING_LIBS}" ]]; then
    err "Faltan librerias del sistema para ejecutar ${LAUNCHER_EXE}:"
    printf "%s\n" "${MISSING_LIBS}" >&2
    err "Instala los paquetes faltantes con pacman (este script no usa sudo)."
    exit 1
fi
log "ldd OK: 0 librerias not found."

if [[ "${INSTALL_DESKTOP}" -eq 1 ]]; then
    DESKTOP_TEMPLATE="${SCRIPT_DIR}/skylanders-core-of-light.desktop.example"
    if [[ ! -f "${DESKTOP_TEMPLATE}" ]]; then
        err "No se encontro ${DESKTOP_TEMPLATE}."
        exit 1
    fi
    DESKTOP_TARGET_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/applications"
    DESKTOP_TARGET="${DESKTOP_TARGET_DIR}/skylanders-core-of-light.desktop"
    mkdir -p -- "${DESKTOP_TARGET_DIR}"
    if [[ "${GAME_DIR}" != "${SCRIPT_DIR}" ]]; then
        EXEC_LINE="env GAME_DIR=${GAME_DIR} ${SCRIPT_DIR}/launch-coreoflight.sh"
    else
        EXEC_LINE="${SCRIPT_DIR}/launch-coreoflight.sh"
    fi
    {
        while IFS= read -r line || [[ -n "${line}" ]]; do
            if [[ "${line}" == Exec=* ]]; then
                printf "Exec=%s\n" "${EXEC_LINE}"
            elif [[ "${line}" == Path=* ]]; then
                printf "Path=%s\n" "${GAME_DIR}"
            else
                printf "%s\n" "${line}"
            fi
        done < "${DESKTOP_TEMPLATE}"
    } > "${DESKTOP_TARGET}"
    if command -v desktop-file-validate >/dev/null 2>&1; then
        desktop-file-validate "${DESKTOP_TARGET}"
    fi
    log "Acceso directo instalado en ${DESKTOP_TARGET}"
else
    log "Para crear el acceso directo en el menu, ejecuta: ./install.sh --install-desktop"
fi

if [[ -f "${APP_DIR}/70-portal-of-power.rules" ]]; then
    log "Si usas un Portal USB fisico y no lo detecta, instala la regla udev manualmente:"
    log "  sudo cp \"${APP_DIR}/70-portal-of-power.rules\" /etc/udev/rules.d/ && sudo udevadm control --reload-rules && sudo udevadm trigger"
fi

log "Instalacion completada en ${GAME_DIR}."
log "Coloca tus propios volcados en isos/, updates/ o 3ds/, verifica con ./verificar-copias.sh y arranca con ./launch-coreoflight.sh."
