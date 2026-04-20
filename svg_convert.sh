#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

INPUT="${1:-}"

if [ -z "$INPUT" ] || [ ! -f "$INPUT" ]; then
  echo "Uso: $0 /caminho/para/arquivo.svg"
  exit 1
fi

if ! command -v npx >/dev/null 2>&1; then
  echo "Dependencia ausente: npx"
  exit 1
fi

EXT_LOWER="$(echo "${INPUT##*.}" | tr '[:upper:]' '[:lower:]')"
if [ "$EXT_LOWER" != "svg" ]; then
  echo "Formato nao suportado: $EXT_LOWER"
  exit 1
fi

FILENAME="$(basename "$INPUT")"
NAME="${FILENAME%.*}"

SVG_RAW_DIR="$SCRIPT_DIR/svg-raw"
SVG_DIR="$SCRIPT_DIR/svg"
mkdir -p "$SVG_RAW_DIR" "$SVG_DIR"

RAW_OUTPUT="$SVG_RAW_DIR/$NAME.svg"
SAFE_OUTPUT="$SVG_DIR/$NAME.svg"

npx --yes svgo --config "$SCRIPT_DIR/svgo.max.config.mjs" -i "$INPUT" -o "$RAW_OUTPUT"
npx --yes svgo --config "$SCRIPT_DIR/svgo.safe.config.mjs" -i "$INPUT" -o "$SAFE_OUTPUT"
