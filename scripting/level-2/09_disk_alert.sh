#!/bin/bash
#=====================================================
# Script  : 09_disk_alert.sh
# Purpose : Alert when root disk usage reaches a limit
# Author  : Lokendra Pandit
#=====================================================

read -p "Alert limit percentage likho (jaise 80): " limit

if ! [[ "$limit" =~ ^[0-9]+$ ]] || (( limit < 1 || limit > 100 )); then
    echo "Error: 1 se 100 ke beech percentage likho."
    exit 1
fi

usage=$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')

echo "Root disk usage: ${usage}%"
echo "Alert limit: ${limit}%"

if (( usage >= limit )); then
    echo "ALERT: Disk usage limit tak pahunch gayi hai!"
else
    echo "Disk usage limit ke andar hai."
fi
