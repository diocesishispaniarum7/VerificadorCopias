#!/usr/bin/env python3
"""Copia los archivos de Qt y MinGW necesarios junto al ejecutable de Windows.

Calcula la closures de DLLs a partir de los imports PE (objdump -p) del
ejecutable, de los plugins y de los módulos QML, para no arrastrar bibliotecas
innecesarias ni depender de windeployqt (que no está en el paquete MinGW de Fedora).
"""

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

OBJDUMP = "x86_64-w64-mingw32-objdump"
SKIP = {
    "kernel32.dll", "user32.dll", "gdi32.dll", "shell32.dll", "advapi32.dll",
    "msvcrt.dll", "ole32.dll", "oleaut32.dll", "comdlg32.dll", "winmm.dll",
    "ws2_32.dll", "wsock32.dll", "netapi32.dll", "rpcrt4.dll", "shlwapi.dll",
    "imm32.dll", "opengl32.dll", "glu32.dll", "crypt32.dll", "secur32.dll",
    "userenv.dll", "version.dll", "wininet.dll", "dnsapi.dll", "iphlpapi.dll",
    "setupapi.dll", "cfgmgr32.dll", "ntdll.dll", "ucrtbase.dll", "api-ms-win-*",
}


def imports(pe: Path) -> list[str]:
    out = subprocess.check_output([OBJDUMP, "-p", str(pe)], text=True, errors="replace")
    return [line.split("DLL Name:", 1)[1].strip()
            for line in out.splitlines() if "DLL Name:" in line]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--exe", required=True, type=Path)
    ap.add_argument("--mingw-bin", required=True, type=Path)
    ap.add_argument("--mingw-qml", required=True, type=Path)
    ap.add_argument("--mingw-plugins", required=True, type=Path)
    ap.add_argument("--dest", required=True, type=Path)
    args = ap.parse_args()

    dest = args.dest
    dest.mkdir(parents=True, exist_ok=True)
    shutil.copy2(args.exe, dest / args.exe.name)

    # Módulos QML y plugins que necesita la interfaz (Basic + diálogos integrados).
    shutil.copytree(args.mingw_qml, dest / "qml", dirs_exist_ok=True)
    for nombre in ("platforms", "imageformats", "iconengines", "styles", "tls"):
        src = args.mingw_plugins / nombre
        if src.is_dir():
            shutil.copytree(src, dest / "plugins" / nombre, dirs_exist_ok=True)

    (dest / "qt.conf").write_text(
        "[Paths]\nPrefix = .\nPlugins = plugins\nQml2Imports = qml\n",
        encoding="utf-8",
    )

    # Recorre las dependencias PE empezando por el ejecutable y todos los .dll
    # copiados (plugins y módulos QML incluidos).
    pendientes = [dest / args.exe.name]
    for ruta in sorted(dest.rglob("*.dll")):
        pendientes.append(ruta)
    copiadas: set[str] = set()

    while pendientes:
        pe = pendientes.pop()
        if not pe.exists():
            continue
        for nombre in imports(pe):
            bajo = nombre.lower()
            if bajo in copiadas or bajo in SKIP or bajo.startswith("api-ms-win-"):
                continue
            origen = args.mingw_bin / nombre
            if not origen.is_file():
                continue
            copiadas.add(bajo)
            destino = dest / nombre
            if not destino.exists():
                shutil.copy2(origen, destino)
                pendientes.append(destino)

    print(f"DLLs de Qt/MinGW copiadas: {len(copiadas)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
