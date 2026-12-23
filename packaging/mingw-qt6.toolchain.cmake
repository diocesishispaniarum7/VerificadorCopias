# Toolchain para compilar VerificadorCopias para Windows 11 x86_64 desde Linux
# con el paquete mingw64-qt6-qtbase / mingw64-qt6-qtdeclarative de Fedora.
# (El wrapper x86_64-w64-mingw32-qt6-cmake de Fedora apunta a un archivo
# qt.toolchain.cmake que no viene incluido en el paquete.)

set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR AMD64)

set(CMAKE_C_COMPILER   x86_64-w64-mingw32-gcc)
set(CMAKE_CXX_COMPILER x86_64-w64-mingw32-g++)
set(CMAKE_RC_COMPILER  x86_64-w64-mingw32-windres)

set(MINGW_PREFIX /usr/x86_64-w64-mingw32/sys-root/mingw)
list(PREPEND CMAKE_PREFIX_PATH "${MINGW_PREFIX}/lib/cmake")
list(PREPEND CMAKE_FIND_ROOT_PATH "${MINGW_PREFIX}")

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(QT_HOST_PATH "/usr")
