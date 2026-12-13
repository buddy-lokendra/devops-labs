#!/bin/bash
#=====================================================
# Script  : 08_json_report.sh
# Purpose : Create a JSON report and read values with jq
# Author  : Lokendra Pandit
#=====================================================

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq install nahi hai."
    echo "Ubuntu/Debian par install: sudo apt install jq"
    exit 1
fi

report_file="system_report.json"
hostname_value=$(hostname)
date_value=$(date '+%Y-%m-%d %H:%M:%S')
user_value=$(whoami)

jq -n \
    --arg hostname "$hostname_value" \
    --arg date "$date_value" \
    --arg user "$user_value" \
    '{
        hostname: $hostname,
        date: $date,
        user: $user
    }' > "$report_file"

if [[ $? -ne 0 ]]; then
    echo "Error: JSON report nahi ban payi."
    exit 1
fi

echo "JSON report save hui: $report_file"
echo "Hostname: $(jq -r '.hostname' "$report_file")"
echo "User    : $(jq -r '.user' "$report_file")"
