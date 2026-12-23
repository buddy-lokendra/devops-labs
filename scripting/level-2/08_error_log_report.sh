#!/bin/bash
#=====================================================
# Script  : 08_error_log_report.sh
# Purpose : Find error lines in a log file
# Author  : Lokendra Pandit
#=====================================================

read -p "Log file ka path likho: " file

if [[ ! -f "$file" ]]; then
    echo "Error: file nahi mili."
    exit 1
fi

error_count=$(grep -ic "error" "$file")

echo "Total error lines: $error_count"
echo
echo "===== Error Lines ====="

grep -in "error" "$file"
