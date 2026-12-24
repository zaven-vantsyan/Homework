#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/notifier.sh"

PID="$1"

sleep "$TIMEOUT"

if kill -0 "$PID" 2>/dev/null
then
    notify \
    "Backup failed" \
    "Backup process $PID timeout"

    kill "$PID"
fi