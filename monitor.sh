#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]})")" && pwd)"

source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/logger.sh"

while true
    do

    CPU=$(powershell.exe -NoProfile -Command "
    (Get-CimInstance Win32_Processor |
    Measure-Object -Property LoadPercentage -Average).Average
    " | tr -d '\r' | tail -1)

    RAM=$(powershell.exe -NoProfile -Command "
    \$os=Get-CimInstance Win32_OperatingSystem
    [math]::Round(
    (1-\$os.FreePhysicalMemory/\$os.TotalVisibleMemorySize)*100,
    2)
    " | tr -d '\r' | tail -1)

    echo "
    System monitor

    CPU:
    $CPU %
    RAM:
    $RAM %
    "

log INFO "Monitor CPU=$CPU RAM=$RAM"
sleep 60
done