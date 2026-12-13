#!/bin/bash
#=====================================================
# Script  : 10_daily_report.sh
# Purpose : Save a basic system report to a file
# Author  : Lokendra Pandit
#=====================================================

timestamp=$(date +%Y%m%d_%H%M%S)
report_file="daily_report_${timestamp}.txt"

{
    echo "===== Daily System Report ====="
    echo "Date     : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Hostname : $(hostname)"
    echo "User     : $(whoami)"
    echo
    echo "===== Uptime ====="
    uptime
    echo
    echo "===== Memory ====="
    free -h
    echo
    echo "===== Disk Usage ====="
    df -h /
} > "$report_file"

if [[ $? -eq 0 ]]; then
    echo "Report save ho gayi: $report_file"
else
    echo "Error: report file nahi ban payi."
    exit 1
fi
