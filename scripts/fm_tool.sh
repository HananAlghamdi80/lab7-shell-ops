#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

usage() {
  cat << USAGE
Usage: $(basename "$0") --dir DIR [--pattern PAT] [--older-than DAYS] [--archive] [--delete] [--dry-run] [--retention N]
USAGE
}

DIR=""; PATTERN="*"; OLDER_DAYS=0; DO_ARCHIVE=false; DO_DELETE=false; DRY=false; RETENTION=0

while [[ $# -gt 0 ]]; do
  case $1 in
    --dir) DIR="$2"; shift 2;;
    --pattern) PATTERN="$2"; shift 2;;
    --older-than) OLDER_DAYS="$2"; shift 2;;
    --archive) DO_ARCHIVE=true; shift;;
    --delete) DO_DELETE=true; shift;;
    --dry-run) DRY=true; shift;;
    --retention) RETENTION="$2"; shift 2;;
    -h|--help) usage; exit 0;;
    *) die "Unknown option: $1";;
  esac
done

[[ -z "$DIR" ]] && die "Missing --dir"
require find
require tar

# Debug log عشان نعرف إيش يدور
log "Searching in DIR=$DIR with PATTERN=$PATTERN and OLDER_THAN=$OLDER_DAYS"

mapfile -t FILES < <(find "$DIR" -type f -name "$PATTERN")


if [[ ${#FILES[@]} -gt 0 ]]; then
  log "Found files: ${FILES[*]}"
else
  log "No files found matching pattern $PATTERN"
  exit 0
fi

if $DO_ARCHIVE; then
  STAMP=$(date +%Y%m%d-%H%M%S)
  ARCHIVE="$LOG_DIR/archive-$STAMP.tgz"
  tar -czf "$ARCHIVE" "${FILES[@]}"
  log "Archived ${#FILES[@]} files to $ARCHIVE"

  if [[ $RETENTION -gt 0 ]]; then
    ls -1t "$LOG_DIR"/archive-*.tgz | tail -n +$((RETENTION+1)) | xargs -r rm --
    log "Applied retention: kept last $RETENTION archives"
  fi
fi

if $DO_DELETE; then
  if $DRY; then
    log "Dry-run: would delete ${FILES[*]}"
  else
    rm -f "${FILES[@]}"
    log "Deleted ${#FILES[@]} files"
  fi
fi

