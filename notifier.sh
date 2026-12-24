#!/usr/bin/env bash

telegram_notify(){
    local title="$1"
    local message="$2"

    response=$(curl -s \
    -X POST \
    "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d chat_id="${CHAT_ID}" \
    --data-urlencode text="[$(hostname)]
    $title
    $message")
    
    if echo "$response" | grep -q '"ok":true'
    then
        log INFO "Telegram notification sent: $title"
    else
        log ERROR "Telegram failed: $response"
    fi
}

windows_notify(){
    local title="$1"
    local message="$2"
    powershell.exe -NoProfile -Command "
    Import-Module BurntToast
    New-BurntToastNotification -Text '$title','$message'
    " >/dev/null 2>&1
}

notify(){
    windows_notify "$1" "$2"
    telegram_notify "$1" "$2"
    log INFO "$1 - $2"
}