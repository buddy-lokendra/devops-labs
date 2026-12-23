#!/bin/bash
#=====================================================
# Script  : 04_heredoc.sh
# Purpose : Generate a multiline application config
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Application name likho: " app_name
read -r -p "Port number likho: " port

if [[ -z "$app_name" || ! "$port" =~ ^[0-9]{1,5}$ ]]; then
    echo "Error: app name aur valid port do."
    exit 1
fi

if (( 10#$port < 1 || 10#$port > 65535 )); then
    echo "Error: port 1 se 65535 ke beech hona chahiye."
    exit 1
fi

echo "===== Config Preview ====="

cat <<EOF
APP_NAME=$app_name
APP_ENV=development
PORT=$port
LOG_LEVEL=INFO
EOF
