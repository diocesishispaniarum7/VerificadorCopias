#!/usr/bin/env bash
# Compila VerificadorCopias para Windows 11 (x86_64) desde Linux y genera
# el instalador NSIS:
#   - instala en C:\Program Files\Verificador de Copias
#   - acceso directo en el escritorio
#   - acceso en Inicio -> PRODUCTIVIDAD -> Verificador de Copias
#
# Uso:
#   ./packaging/build-windows.sh
#
# Requiere: mingw64-qt6-qtbase, mingw64-qt6-qtdeclarative, cmake, python3,
# y NSIS (makensis) o dnf para descargarlo sin permisos de root.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n 's/^project(.* VERSION \([0-9][0-9.]*\).*/\1/p' "${ROOT}/CMakeLists.txt" | head -n1)"
VERSION="${VERSION:-1.0.0}"

BUILD_DIR="${ROOT}/build-windows"
DIST_DIR="${ROOT}/dist/VerificadorCopias-${VERSION}-win64"
MINGW_ROOT="/usr/x86_64-w64-mingw32/sys-root/mingw"

log() { printf '\n==> %s\n' "$*"; }

log "Compilando para Windows x86_64 (versión ${VERSION})"
cmake -S "${ROOT}" -B "${BUILD_DIR}" \
    -DCMAKE_TOOLCHAIN_FILE="${ROOT}/packaging/mingw-qt6.toolchain.cmake" \
    -DCMAKE_BUILD_TYPE=Release
cmake --build "${BUILD_DIR}" -j4

log "Desplegando ejecutable, DLLs, plugins y módulos QML en ${DIST_DIR}"
rm -rf "${DIST_DIR}"
python3 "${ROOT}/packaging/deploy-windows.py" \
    --exe "${BUILD_DIR}/VerificadorCopias.exe" \
    --mingw-bin "${MINGW_ROOT}/bin" \
    --mingw-qml "${MINGW_ROOT}/lib/qt6/qml" \
    --mingw-plugins "${MINGW_ROOT}/lib/qt6/plugins" \
    --dest "${DIST_DIR}"
cp "${ROOT}/packaging/icon.ico" "${DIST_DIR}/icon.ico"

log "Preparando NSIS"
if command -v makensis >/dev/null 2>&1; then
    MAKENSIS="$(command -v makensis)"
    unset NSISDIR
else
    TOOLS="${BUILD_DIR}/nsis-tools"
    if [[ ! -x "${TOOLS}/usr/bin/makensis" ]]; then
        mkdir -p "${TOOLS}"
        (cd "${TOOLS}" && dnf download --destdir . mingw-nsis-base mingw64-nsis)
        (cd "${TOOLS}" && for rpm in ./*.rpm; do rpm2cpio "${rpm}" | cpio -idm; done)
        # El paquete Fedora solo trae stubs/plugins amd64-unicode; se enlazan
        # a los nombres x86-unicode que makensis busca por defecto.
        ln -sfn zlib-amd64-unicode "${TOOLS}/usr/share/nsis/Stubs/zlib-x86-unicode"
        ln -sfn lzma_solid-amd64-unicode "${TOOLS}/usr/share/nsis/Stubs/lzma_solid-x86-unicode"
        ln -sfn amd64-unicode "${TOOLS}/usr/share/nsis/Plugins/x86-unicode"
    fi
    MAKENSIS="${TOOLS}/usr/bin/makensis"
    export NSISDIR="${TOOLS}/usr/share/nsis"
fi

log "Generando instalador con NSIS"
"${MAKENSIS}" \
    -DAPP_VERSION="${VERSION}" \
    -DSOURCE_DIR="${DIST_DIR}" \
    "${ROOT}/installer/verificadorcopias.nsi" | tail -8

OUTPUT="${ROOT}/dist/VerificadorCopias-${VERSION}-win64-setup.exe"
ls -lh "${OUTPUT}"
printf '\nListo: %s\n' "${OUTPUT}"
