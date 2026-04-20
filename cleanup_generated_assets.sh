#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TRASH_DIR="${TRASH_DIR:-${HOME}/.Trash}"
MAX_AGE_HOURS="${MAX_AGE_HOURS:-24}"
TARGET_DIRS_OVERRIDE="${TARGET_DIRS_OVERRIDE:-}"
ALLOW_UNSAFE_OVERRIDE="${ALLOW_UNSAFE_OVERRIDE:-0}"
DRY_RUN="${DRY_RUN:-0}"

if [ -n "$TARGET_DIRS_OVERRIDE" ]; then
  if [ "$ALLOW_UNSAFE_OVERRIDE" != "1" ]; then
    echo "TARGET_DIRS_OVERRIDE exige ALLOW_UNSAFE_OVERRIDE=1."
    exit 1
  fi
  IFS=':' read -r -a TARGET_DIRS <<< "$TARGET_DIRS_OVERRIDE"
else
  TARGET_DIRS=(
    "$SCRIPT_DIR/avif"
    "$SCRIPT_DIR/webp"
    "$SCRIPT_DIR/svg"
    "$SCRIPT_DIR/svg-raw"
  )
fi

if [ ! -d "$TRASH_DIR" ]; then
  echo "Lixeira nao encontrada em: $TRASH_DIR"
  exit 1
fi

if ! [[ "$MAX_AGE_HOURS" =~ ^[0-9]+$ ]]; then
  echo "MAX_AGE_HOURS deve ser um numero inteiro de horas."
  exit 1
fi

if [ "$DRY_RUN" != "0" ] && [ "$DRY_RUN" != "1" ]; then
  echo "DRY_RUN deve ser 0 ou 1."
  exit 1
fi

for target_dir in "${TARGET_DIRS[@]}"; do
  case "$target_dir" in
    "$SCRIPT_DIR"/*) ;;
    *)
      if [ "$ALLOW_UNSAFE_OVERRIDE" != "1" ]; then
        echo "Diretorio fora do workspace nao permitido: $target_dir"
        exit 1
      fi
      ;;
  esac
done

move_to_trash() {
  local source_file="$1"
  local base_name
  local destination
  local stem
  local ext
  local timestamp

  base_name="$(basename "$source_file")"
  destination="$TRASH_DIR/$base_name"

  if [ ! -e "$destination" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] mover para lixeira: $source_file"
      return
    fi

    mv "$source_file" "$destination"
    echo "Movido para lixeira: $source_file"
    return
  fi

  timestamp="$(date '+%Y%m%d-%H%M%S')"
  stem="${base_name%.*}"
  ext=""

  if [ "$stem" != "$base_name" ]; then
    ext=".${base_name##*.}"
  fi

  destination="$TRASH_DIR/${stem}-${timestamp}${ext}"

  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] mover para lixeira: $source_file -> $destination"
    return
  fi

  mv "$source_file" "$destination"
  echo "Movido para lixeira: $source_file -> $destination"
}

should_trash_file() {
  local source_file="$1"
  local modified_at
  local now
  local age_seconds
  local max_age_seconds

  modified_at="$(stat -f '%m' "$source_file")"
  now="$(date '+%s')"
  age_seconds=$((now - modified_at))
  max_age_seconds=$((MAX_AGE_HOURS * 3600))

  [ "$age_seconds" -ge "$max_age_seconds" ]
}

for target_dir in "${TARGET_DIRS[@]}"; do
  [ -d "$target_dir" ] || continue

  while IFS= read -r file; do
    [ -n "$file" ] || continue
    if should_trash_file "$file"; then
      move_to_trash "$file"
    fi
  done < <(find "$target_dir" -type f)
done
