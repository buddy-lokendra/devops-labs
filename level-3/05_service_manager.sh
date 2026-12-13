#!/bin/bash
#=====================================================
# Script  : 05_service_manager.sh
# Purpose : Check, start, or stop a Linux service
# Author  : Lokendra Pandit
#=====================================================

if ! command -v systemctl >/dev/null 2>&1; then
    echo "Error: systemctl is available nahi hai."
    exit 1
fi

read -r -p "Service ka naam likho (jaise ssh): " service

if [[ -z "$service" ]]; then
    echo "Error: service ka naam khaali nahi ho sakta."
    exit 1
fi

echo "1) Status"
echo "2) Start"
echo "3) Stop"
read -r -p "Option chuno (1-3): " choice

case "$choice" in
    1)
        systemctl status "$service" --no-pager
        ;;
    2)
        sudo systemctl start "$service" && echo "Service start ho gayi."
        ;;
    3)
        sudo systemctl stop "$service" && echo "Service stop ho gayi."
        ;;
    *)
        echo "Invalid option."
        exit 1
        ;;
esac
