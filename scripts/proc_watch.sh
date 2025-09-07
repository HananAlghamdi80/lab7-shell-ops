#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

usage(){ echo "Usage: $(basename "$0") --name PATTERN [--interval SEC] [--cpu-limit PCT] [--mem-limit MB] [--action {log,kill}] [--samples N]"; }

PATTERN=""; INTERVAL=5; CPU_LIMIT=90; MEM_LIMIT=1024; ACTION=log; SAMPLES=12

while [[ $# -gt 0 ]]; do
  case $1 in
    --name) PATTERN=$2; shift 2;;
    --interval) INTERVAL=$2; shift 2;;
    --cpu-limit) CPU_LIMIT=$2; shift 2;;
    --mem-limit) MEM_LIMIT=$2; shift 2;;
    --action) ACTION=$2; shift 2;;
    --samples) SAMPLES=$2; shift 2;;
    -h|--help) usage; exit 0;;
    *) die "Unknown option: $1";;
  esac
done

[[ -z "$PATTERN" ]] && die "Missing --name"
require ps
require awk

for ((i=1; i<=SAMPLES; i++)); do
  PROCS=$(ps -eo pid,comm,%cpu,rss --no-headers | grep -E "$PATTERN" | grep -v grep || true)

  if [[ -n "$PROCS" ]]; then
    while read -r PID CMD CPU RSS; do
      RSS_MB=$((RSS/1024))
      log "PID=$PID CMD=$CMD CPU=$CPU% MEM=${RSS_MB}MB"

      if (( ${CPU%.*} > CPU_LIMIT || RSS_MB > MEM_LIMIT )); then
        if [[ "$ACTION" == "kill" ]]; then
          kill -9 "$PID"
          log "Killed $CMD (PID=$PID) for exceeding limits"
        else
          log "Threshold exceeded for $CMD (PID=$PID)"
        fi
      fi
    done <<< "$PROCS"
  else
    log "No process matching $PATTERN"
  fi
  sleep "$INTERVAL"
done
