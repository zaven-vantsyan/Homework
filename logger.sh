#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]})")" && pwd)"
source "$SCRIPT_DIR/config.sh"

log(){
    local level="$1"
    local message="$2"
    mkdir -p "$LOG_DIR"
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$level] $message" \
    >> "$LOG_DIR/system.log"
}