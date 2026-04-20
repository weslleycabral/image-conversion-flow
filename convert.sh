#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

INPUT="${1:-}"

if [ -z "$INPUT" ] || [ ! -f "$INPUT" ]; then
  echo "Uso: $0 /caminho/para/imagem"
  exit 1
fi

if ! command -v avifenc >/dev/null 2>&1; then
  echo "Dependencia ausente: avifenc"
  exit 1
fi

FILENAME="$(basename "$INPUT")"
NAME="${FILENAME%.*}"
EXT="${FILENAME##*.}"
EXT_LOWER="$(echo "$EXT" | tr '[:upper:]' '[:lower:]')"

AVIF_DIR="$SCRIPT_DIR/avif"
mkdir -p "$AVIF_DIR"

OUTPUT="$AVIF_DIR/$NAME.avif"
ENCODE_INPUT="$INPUT"
TEMP_INPUT=""

cleanup() {
  if [ -n "$TEMP_INPUT" ] && [ -f "$TEMP_INPUT" ]; then
    rm -f "$TEMP_INPUT"
  fi
}

trap cleanup EXIT

SIZE_KB="$(du -k "$INPUT" | cut -f1)"

QCOLOR=88
QALPHA=100
YUV="444"
SPEED=0
LOSSLESS=0
EXTRA_ARGS=()

if [ "$EXT_LOWER" = "png" ]; then
  if [ "$SIZE_KB" -le 500 ]; then
    LOSSLESS=1
    YUV="444"
    SPEED=0
  else
    if command -v sips >/dev/null 2>&1; then
      TEMP_INPUT="$(mktemp /tmp/"${NAME}".XXXXXX.png)"
      cp "$INPUT" "$TEMP_INPUT"
      sips -Z 1920 "$TEMP_INPUT" >/dev/null
      ENCODE_INPUT="$TEMP_INPUT"
    fi

    QCOLOR=92
    YUV="444"
    SPEED=0
  fi
elif [ "$EXT_LOWER" = "jpg" ] || [ "$EXT_LOWER" = "jpeg" ]; then
  if [ "$SIZE_KB" -le 350 ]; then
    QCOLOR=95
    YUV="444"
    SPEED=0
  elif [ "$SIZE_KB" -le 1500 ]; then
    QCOLOR=88
    YUV="444"
    SPEED=0
  else
    QCOLOR=82
    YUV="420"
    SPEED=1
    EXTRA_ARGS+=(--sharpyuv)
  fi
else
  echo "Formato nao suportado: $EXT_LOWER"
  exit 1
fi

if [ "$LOSSLESS" -eq 1 ]; then
  avifenc \
    --lossless \
    --ignore-exif \
    --ignore-xmp \
    --ignore-icc \
    --yuv "$YUV" \
    --speed "$SPEED" \
    "$ENCODE_INPUT" "$OUTPUT"
else
  AVIF_CMD=(
    avifenc
    --qcolor "$QCOLOR"
    --qalpha "$QALPHA"
    --ignore-exif
    --ignore-xmp
    --ignore-icc
    --yuv "$YUV"
    --speed "$SPEED"
  )

  if [ "${#EXTRA_ARGS[@]}" -gt 0 ]; then
    AVIF_CMD+=("${EXTRA_ARGS[@]}")
  fi

  AVIF_CMD+=("$ENCODE_INPUT" "$OUTPUT")

  "${AVIF_CMD[@]}"
fi
