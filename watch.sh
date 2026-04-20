#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WATCH_DIR="${WATCH_DIR:-$SCRIPT_DIR/raw}"
LOG_FILE="${LOG_FILE:-$SCRIPT_DIR/watch.log}"
ENABLE_WATCH_LOG="${ENABLE_WATCH_LOG:-0}"

if ! command -v fswatch >/dev/null 2>&1; then
  echo "Dependencia ausente: fswatch"
  exit 1
fi

fswatch -0 "$WATCH_DIR" | while IFS= read -r -d "" file
do
  if [ "$ENABLE_WATCH_LOG" = "1" ]; then
    printf '%s\t%s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$(basename "$file")" >> "$LOG_FILE"
  fi

  case "$file" in
    *.png|*.jpg|*.jpeg)
      echo "Processando raster: $file"
      if ! "$SCRIPT_DIR/convert.sh" "$file"; then
        echo "Falha ao converter raster: $file" >&2
      fi
      ;;
    *.svg)
      echo "Processando SVG: $file"
      if ! "$SCRIPT_DIR/svg_convert.sh" "$file"; then
        echo "Falha ao converter SVG: $file" >&2
      fi
      ;;
  esac
done
