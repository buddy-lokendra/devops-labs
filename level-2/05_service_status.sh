#!/bin/bash
#=====================================================
# Script  : 05_service_status.sh
# Purpose : Check the status of a Linux service
# Author  : Lokendra Pandit
#=====================================================

read -p "Service ka naam likho (jaise ssh ya cron): " service

if systemctl is-active --quiet "$service"; then
    echo "Service '$service' active hai."
else
    echo "Service '$service' active nahi hai."
fi
