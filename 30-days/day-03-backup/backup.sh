#!/usr/bin/env bash
# backup.sh - create a timestamped .tar.gz backup and delete old ones
# Usage: ./backup.sh <source-dir> [backup-dir] [keep-days]
#   backup-dir default: ~/backups
#   keep-days  default: 7
set -euo pipefail

SOURCE="${1:-}"
DEST="${2:-$HOME/backups}"
KEEP_DAYS="${3:-7}"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

usage() {
  echo "Usage: $0 <source-dir> [backup-dir] [keep-days]"
  exit 1
}

# --- Check the input ---
[[ -z "$SOURCE" ]] && usage
[[ -d "$SOURCE" ]] || { log "❌ Source '$SOURCE' is not a directory"; exit 1; }
[[ "$KEEP_DAYS" =~ ^[0-9]+$ ]] || usage

mkdir -p "$DEST"

NAME="$(basename "$(realpath "$SOURCE")")"
STAMP="$(date '+%Y%m%d-%H%M%S')"
ARCHIVE="$DEST/${NAME}-${STAMP}.tar.gz"
TMP="${ARCHIVE}.part"

# If the script fails or is stopped (Ctrl+C), remove the half-written file
trap 'rm -f "$TMP"' EXIT

# --- Create the backup ---
log "📦 Backing up $SOURCE -> $ARCHIVE"
tar -czf "$TMP" -C "$(dirname "$(realpath "$SOURCE")")" "$NAME"
mv "$TMP" "$ARCHIVE"
log "✅ Done ($(du -h "$ARCHIVE" | cut -f1))"

# --- Rotate: delete backups older than KEEP_DAYS ---
deleted=0
while IFS= read -r old; do
  log "🗑️  Removing old backup: $(basename "$old")"
  rm -f "$old"
  deleted=$((deleted + 1))
done < <(find "$DEST" -maxdepth 1 -name "${NAME}-*.tar.gz" -mtime +"$KEEP_DAYS")

log "Rotation finished: $deleted old backup(s) removed (keeping last ${KEEP_DAYS} days)"
