#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

usage(){ echo "Usage: $(basename "$0") --source DIR --dest DIR [--name NAME] [--exclude PATTERN] [--retention N]"; }

SRC=""; DEST=""; NAME="backup"; EXCLUDE=""; RET=7

while [[ $# -gt 0 ]]; do
  case $1 in
    --source) SRC=$2; shift 2;;
    --dest) DEST=$2; shift 2;;
    --name) NAME=$2; shift 2;;
    --exclude) EXCLUDE=$2; shift 2;;
    --retention) RET=$2; shift 2;;
    -h|--help) usage; exit 0;;
    *) die "Unknown option: $1";;
  esac
done

[[ -z "$SRC" || -z "$DEST" ]] && die "Missing --source or --dest"
mkdir -p "$DEST"

STAMP=$(date +%Y%m%d-%H%M%S)
ARCHIVE="$DEST/${NAME}-${STAMP}.tgz"

if [[ -n "$EXCLUDE" ]]; then
  tar --exclude="$EXCLUDE" -czf "$ARCHIVE" -C "$SRC" .
else
  tar -czf "$ARCHIVE" -C "$SRC" .
fi

tar -tzf "$ARCHIVE" >/dev/null || die "Archive verification failed"
log "Backup created: $ARCHIVE"

ls -1t "$DEST"/${NAME}-*.tgz | tail -n +$((RET+1)) | xargs -r rm --
log "Applied retention: kept last $RET archives"
