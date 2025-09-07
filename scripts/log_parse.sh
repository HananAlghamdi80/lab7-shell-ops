#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

usage(){ echo "Usage: $(basename "$0") --file FILE --type {nginx,syslog} --out DIR"; }

FILE=""; TYPE=""; OUT=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --file) FILE=$2; shift 2;;
    --type) TYPE=$2; shift 2;;
    --out) OUT=$2; shift 2;;
    -h|--help) usage; exit 0;;
    *) die "Unknown option: $1";;
  esac
done

[[ -z "$FILE" || -z "$TYPE" || -z "$OUT" ]] && die "Missing required arguments"
[[ ! -f "$FILE" ]] && die "File not found: $FILE"

mkdir -p "$OUT"

if [[ "$TYPE" == "nginx" ]]; then
  awk '{print $1}' "$FILE" | sort | uniq -c | sort -nr | head -10 > "$OUT/top-ips.txt"
  grep "404" "$FILE" | awk '{print $7}' | sort | uniq -c | sort -nr | head -10 > "$OUT/top-404.txt"
  awk -F\" '{print $6}' "$FILE" | sort | uniq -c | sort -nr | head -10 > "$OUT/user-agents.txt"
elif [[ "$TYPE" == "syslog" ]]; then
  awk '{print $5}' "$FILE" | cut -d':' -f1 | sort | uniq -c | sort -nr | head -10 > "$OUT/top-programs.txt"
  grep -i "error" "$FILE" | awk '{print $1,$2,$3}' | sort | uniq -c | sort -nr | head -10 > "$OUT/top-error-times.txt"
else
  die "Unsupported log type: $TYPE"
fi

log "Log parsing complete for $FILE ($TYPE)"
