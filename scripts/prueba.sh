#!/usr/bin/env bash
set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${1:-$RAIZ/build/VerificadorCopias}"
TMP="$(mktemp -d /tmp/verificador-prueba.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/origen/subcarpeta" "$TMP/destino/subcarpeta"
printf 'contenido comun'  > "$TMP/origen/a.txt"
printf 'contenido comun'  > "$TMP/destino/a.txt"
printf '1234567890'       > "$TMP/origen/b.pdf"
printf 'ABCDEFGHIJKL'     > "$TMP/destino/b.pdf"     # tamaño distinto
printf 'abc'              > "$TMP/origen/subcarpeta/c.txt"
printf 'abc'              > "$TMP/destino/subcarpeta/c.txt"
: > "$TMP/origen/vacio.txt"                          # 0 bytes
: > "$TMP/destino/vacio.txt"
printf 'solo en origen'   > "$TMP/origen/falta.bin"  # falta en destino
printf 'xxxx'             > "$TMP/origen/mismo.bin"
printf 'yyyy'             > "$TMP/destino/mismo.bin" # mismo tamaño, distinto contenido
printf 'sobra'            > "$TMP/destino/extra.txt" # solo en destino

echo "Directorio de prueba: $TMP"
echo
echo "=== Verificación normal ==="
"$BIN" --verificar "$TMP/origen" "$TMP/destino" || true

echo
echo "=== Verificación con SHA-256 ==="
"$BIN" --verificar "$TMP/origen" "$TMP/destino" --hash || true

echo
echo "=== Carpetas idénticas (debe dar 0 incidencias) ==="
"$BIN" --verificar "$TMP/origen" "$TMP/origen" --hash || true
