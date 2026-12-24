#!/usr/bin/env bash
# Construye un AppImage de Verificador de copias (Linux x86_64).
# Requiere: cmake, g++, Qt 6 (Core/Gui/Qml/Quick/QuickControls2/Concurrent),
# curl y FUSE (o APPIMAGE_EXTRACT_AND_RUN=1).
set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n 's/^project(.* VERSION \([0-9][0-9.]*\).*/\1/p' "$RAIZ/CMakeLists.txt" | head -n1)"
VERSION="${VERSION:-2.0.0}"
TRABAJO="$RAIZ/build-appimage"
APPDIR="$TRABAJO/AppDir"
DIST_DIR="$RAIZ/dist"
SALIDA="$DIST_DIR/VerificadorCopias-$VERSION-x86_64.AppImage"

mkdir -p "$TRABAJO"

echo "==> 1/5 Configurando y compilando"
cmake -S "$RAIZ" -B "$TRABAJO/build" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr
cmake --build "$TRABAJO/build" -j"$(nproc)"

echo "==> 2/5 Preparando AppDir"
rm -rf "$APPDIR"
DESTDIR="$APPDIR" cmake --install "$TRABAJO/build"

install -Dm644 "$RAIZ/packaging/VerificadorCopias.desktop" \
    "$APPDIR/usr/share/applications/verificadorcopias.desktop"
install -Dm644 "$RAIZ/packaging/icon.png" \
    "$APPDIR/usr/share/icons/hicolor/256x256/apps/verificadorcopias.png"

echo "==> 3/5 Descargando herramientas (si falta alguna)"
descargar() {
    local destino="$1" url="$2"
    if [[ ! -x "$destino" ]]; then
        echo "    descargando $(basename "$destino")…"
        curl -fL --retry 3 -o "$destino" "$url"
        chmod +x "$destino"
    fi
}

export APPIMAGE_EXTRACT_AND_RUN=1   # funciona también sin FUSE
descargar "$TRABAJO/linuxdeploy" \
    "https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage"
descargar "$TRABAJO/linuxdeploy-plugin-qt.AppImage" \
    "https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-x86_64.AppImage"
rm -f "$TRABAJO/linuxdeploy-plugin-qt"
descargar "$TRABAJO/appimagetool" \
    "https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage"

echo "==> 4/6 Parcheando el plugin de Qt"
# El plugin trae un 'strip' antiguo que no entiende los ELF recientes
# (sección .relr.dyn de binutils nuevos). Se sustituye por el del sistema.
rm -rf "$TRABAJO/squashfs-root"
(
    cd "$TRABAJO"
    APPIMAGE_EXTRACT_AND_RUN=1 ./linuxdeploy-plugin-qt.AppImage --appimage-extract >/dev/null
)
cat > "$TRABAJO/squashfs-root/usr/bin/strip" <<'WRAPPER'
#!/bin/sh
exec /usr/bin/strip "$@"
WRAPPER
chmod +x "$TRABAJO/squashfs-root/usr/bin/strip"

echo "==> 5/6 Empaquetando bibliotecas y recursos de Qt"
# Se ejecuta linuxdeploy primero (para que haya bibliotecas Qt en el AppDir),
# después el plugin Qt de forma directa y, por último, linuxdeploy otra vez
# para actualizar AppRun y las rutas relativas.
"$TRABAJO/linuxdeploy" --appdir "$APPDIR"

export PATH="$TRABAJO/squashfs-root/usr/bin:$PATH"
export LD_LIBRARY_PATH="$TRABAJO/squashfs-root/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export EXTRA_PLATFORM_PLUGINS="libqoffscreen.so;libqminimal.so"
"$TRABAJO/squashfs-root/usr/bin/linuxdeploy-plugin-qt" --appdir "$APPDIR"

# La interfaz está dentro del ejecutable (qrc), por lo que el plugin no detecta
# los módulos QML que importa. Se copian los necesarios para que funcione.
mkdir -p "$APPDIR/usr/qml"
for modulo in QtQuick QtQml QtCore QML Qt; do
    cp -a "$(qmake -query QT_INSTALL_QML)/$modulo" "$APPDIR/usr/qml/"
done

# Los selectores de carpeta usan QtQuick.Dialogs.quickimpl, que carga estas
# bibliotecas al vuelo desde QML. Al no ser dependencias del ejecutable,
# linuxdeploy no las copia: hay que incluirlas para que el AppImage sea
# autónomo y el selector funcione en cualquier equipo.
for lib in libQt6QuickDialogs2 libQt6QuickDialogs2QuickImpl libQt6QuickDialogs2Utils; do
    cp -a "$(qmake -query QT_INSTALL_LIBS)/$lib".so.6* "$APPDIR/usr/lib/"
done

"$TRABAJO/linuxdeploy" --appdir "$APPDIR"

echo "==> 6/6 Generando AppImage"
mkdir -p "$DIST_DIR"
"$TRABAJO/appimagetool" "$APPDIR" "$SALIDA"
chmod +x "$SALIDA"

echo
echo "Listo: $SALIDA"
echo "Prueba: $SALIDA --verificar /ruta/origen /ruta/destino"
