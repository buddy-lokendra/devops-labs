#!/bin/bash
#=====================================================
# Script  : 10_log_summary.sh
# Purpose : Count matching lines in a log file
# Author  : Lokendra Pandit
#=====================================================

read -p "Log file ka path likho: " file

if [[ ! -f "$file" ]]; then
    echo "Error: yeh file nahi mili."
    exit 1
fi

read -p "Kaunsa word ya phrase dhoondhna hai? " search_term

matches=$(grep -Fic -- "$search_term" "$file")

echo "Matching lines: $matches"
