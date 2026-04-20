#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RAW_DIR="${1:-$SCRIPT_DIR/raw}"

if [ ! -d "$RAW_DIR" ]; then
  echo "Diretorio raw nao encontrado: $RAW_DIR"
  exit 1
fi

processed_any=0

for file in "$RAW_DIR"/*.png "$RAW_DIR"/*.jpg "$RAW_DIR"/*.jpeg; do
  [ -e "$file" ] || continue
  processed_any=1
  echo "Convertendo raster: $file"
  "$SCRIPT_DIR/convert.sh" "$file"
done

for file in "$RAW_DIR"/*.svg; do
  [ -e "$file" ] || continue
  processed_any=1
  echo "Convertendo SVG: $file"
  "$SCRIPT_DIR/svg_convert.sh" "$file"
done

if [ "$processed_any" -eq 0 ]; then
  echo "Nenhum arquivo suportado encontrado em: $RAW_DIR"
fi
